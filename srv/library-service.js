const cds = require('@sap/cds');

class LibraryService extends cds.ApplicationService{
    init(){
        
        const { Books, Borrowings, Users, ActiveBorrowings, PastBorrowings, UserBorrowingHistory, FeatureControl, OverdueBorrowings } = this.entities();
        
        this.before('CREATE', Borrowings, async(req)=>{
            const result = await cds.read(Books, req.data.book_ID, bw => {
                bw.availableCopies
            });
            if(result.availableCopies <= 0 ){
                req.error('400', 'No copies are avaialble for the book');
            }else{
                let dueDate = new Date(req.data.borrowDate);
                dueDate.setDate(dueDate.getDate() + 14 );
                req.data.dueDate = dueDate.toISOString().slice(0,10);
            }
            return req;
        });

        this.before('UPDATE', Borrowings, async(req)=>{
            // required check for bookID or borrowingID
            if(!req.data.book_ID || !req.data.ID){
                req.error(400,`Book ID and borrowingID are required for borrowing update`);
            }
            // validate borrowingID
            const borrowing = cds.read(Borrowings, req.data.ID);
            if(!borrowing){
                req.error(404,`Borrowing record with ID ${borrowing.ID} not found.`);
            }
            // reject already returned borrowings
            if(borrowing.status === 2){
                req.error(400,`Borrowing ${req.data.ID} is already in returned status, further updates cannot be done!`);
            }

            //selected book must be referenced in borrowing
            if(borrowing.book_ID !== req.data.book_ID){
                req.error(400, `Selected borrowing record is not for book ${borrowing.book_ID}`);
            }
            // if return date is present, update status as returned
            if(req.data.returnDate != null && req.data.returnDate.length != 0){
                req.data.status = 2;
            }
            return req;
        });

        this.after('each', [ Borrowings, ActiveBorrowings, PastBorrowings, UserBorrowingHistory ], async(res)=>{
            switch (res.status) {
                case 1:
                    res.statusText = 'Borrowed';
                    break;
                case 2:
                    res.statusText = 'Returned';
                    break;
                case 3:
                    res.statusText = 'Overdue';
                    break;
                default:
                    break;
            }
            return res;
        });

        this.before('READ', UserBorrowingHistory, async(req)=>{
            // if user has staff role, full access
            if(req.user.is('Staff')){
                console.log(`User ${req.user.id} (Staff - scimID) is reading UserBorrowingHistory (full access).`);
            }else{
                // Get the scimID from the authenticated user context
                const loggedInUserScimID = req.user.id;

                if (!loggedInUserScimID) {
                    req.error(401, 'Unauthorized: User SCIM ID not found in session.');
                }

                let loggedInUser = null;
                try{
                    // Find the internal user ID (UUID) based on scimID ---
                    const result = await cds.read(Users)
                                   .columns('ID') // Select only the primary key 'ID'
                                   .where({ scimID: loggedInUserScimID });
                    loggedInUser = result[0];
                    console.log(`Logged in UserID : ${loggedInUse.ID}`);
                }catch(error){
                    req.reject(403, `Error retrieving internal user id ${error}`)
                }
                

                if (!loggedInUser || !loggedInUser.ID ) {
                    // If no user found with this scimID, or ID is missing
                    req.reject(403, `Forbidden: No user found for SCIM ID '${loggedInUserScimID}'.`);
                }

                const loggedInUserID = loggedInUser.ID;

                // Apply a filter to the query to restrict results to the logged-in user's internal ID.
                req.query.where({ userId : loggedInUserID }); 
                console.log(`User '${loggedInUserScimID}' (Patron - scimID) is reading their own UserBorrowingHistory for internal ID '${loggedInUserID}'.`);
            }
            return req;
        });

        this.after('each', Books, async(res, req)=>{
            const activeBorrowings  = await cds.read(ActiveBorrowings).where( { book_ID : res.ID });
            // calculate borrowed copies from active borrowings of the book
            res.borrowedCopies = activeBorrowings.length === 0  ? 0 : activeBorrowings.length;
            res.availableCopies = res.totalCopies - res.borrowedCopies;
            res.isAvailable = res.availableCopies === 0 ? false : true;
            // only staff can perform borrow and return actions
            if( req.user.is('Staff') ){
                res.canReturn = res.borrowedCopies > 0 ? true : false;
                res.canBorrow = res.availableCopies > 0 ? true : false; 
            }else{
                res.canBorrow = false;
                res.canReturn = false;
            }
            return res;
        })

        this.on('Borrow', Books, async(req)=>{
            const selectedBook = req.params[0].ID;
            const { patronID } = req.data;

            // required check for patron
            if(!patronID){
                req.reject(400, 'UserID is required!!');
            }

            // validate bookID
            const book = await cds.read(Books, selectedBook, bk=>{ bk.title, bk.availableCopies });
            if(!book){
                req.reject(400, `Selected Book with ID ${selectedBook} not found.`);
            }
            // check if book is available
            else if( book.availableCopies <= 0){
                req.reject(400, `No Copies available for ${book.title}`);
            }
            
            //validate user
            const patron = await cds.read(Users, patronID, usr=>{
                usr.ID, usr.fullName
            });
            if(!patron){
                req.reject(400, `User with ID ${patronID} not found`);
            }

            // check current borrowings of the user
            const userBorrowings = await cds.read(Borrowings, bw=>{
                bw.ID, bw.book_ID
            }).where({ user_ID : patronID, status : ( 1 || 3 ) });

            if(userBorrowings.length !== 0 ){
                if(userBorrowings.length >= 3){
                    req.reject(400, `User ${patron.fullName} have max active borrowings!`)
                }else{
                    const existingBorrowing = userBorrowings.find( bw=> bw.book_ID === selectedBook);
                    if(existingBorrowing){
                        req.error(400, `User already have a active borrowing for the selected Book!`);
                    }
                }
            }

            // perform borrowing transaction
            const borrowDate = new Date().toISOString().slice(0,10);
            let dueDate = new Date(borrowDate);
            dueDate.setDate(dueDate.getDate() + 14);
            dueDate.toISOString().slice(0,10);
             const newBorrowing = {
                ID : cds.utils.uuid(),
                book_ID : selectedBook,
                user_ID : patronID,
                borrowDate : borrowDate,
                dueDate : dueDate,
                status : 1
             }
            try{
                const result = await cds.create(Borrowings).entries(newBorrowing);
                console.log(`Book ${book.title} borrowed by ${patron.fullName}`);
                return { success : true, message : `${book.title} borrowed successfully by ${patron.fullName}` }
            }catch(error){
                console.log('Error occured during borrow action:', error);
                req.error(500, `Borrowing failed : ${error.message}`);
            }
        });

        this.on('Return', Books, async(req)=>{
            const selectedBook = req.params[0].ID;
            const { borrowingID } = req.data;
            
            // required check for borrowing
            if(!borrowingID ){
                req.error(400,'Borrowing record is required.')
            }
            
            const borrowing = await cds.read(Borrowings, borrowingID);
            // validate borrowingID
            if(!borrowing){
                req.reject(404, `Borrowing record with ID ${borrowingID} not found.`)
            }
            // selected book must be referenced in borrowing
            if( borrowing.book_ID !== selectedBook){
                req.error(400, `Selected Borrowing record is not for book ${selectedBook}`)
            }
            // reject if already returned
            if( borrowing.status === 2){
                req.error(400, `Borrowing record is already in returned status`);
            }

            // perform return transaction
            try{
                await cds.update(Borrowings, borrowingID).set({
                    returnDate : new Date().toISOString().slice(0,10),
                    book_ID : selectedBook,
                    status : 2
                });
                console.log(`Book ${selectedBook} returned successfully!`);
                return { success : true, message : `${selectedBook} returned successfully` }
            }catch(error){
                console.log("Error during return action:", error);
                req.error(500, `Return failed ${error.message}`);
            }

        });

        this.after('each',[ Users ], async(res)=>{
            switch (res.userRole) {
                case 1:
                    res.userRoleText = 'Patron'
                    break;
                case 2:
                    res.userRoleText = 'Staff'
                    break;
                default:
                    break;
            }
            return res;
        });

        this.on('READ', FeatureControl, async(req)=>{
            let operationHidden = true;
            if(req.user.is('Staff')){
                operationHidden = false;
            }

            return {
                operationHidden : operationHidden,
                operationAvailable : !operationHidden
            }
        });

        //update overdue status for borrowings that are overdue
        this.on('updateOverdueBorrowings', async(req)=>{
            console.log('----------update OverdueBorrowings action triggered-------------');

            // Identify overdue borrowings
            const overdueItems = await cds.read(OverdueBorrowings);
            if(overdueItems.length === 0){
                console.log('No overdue items found.');
                return { success: true, message: 'No overdue items found.' };
            }

            for( const item of overdueItems){
                //update overdue status
                const borrowingID = item.ID;
                await cds.update(Borrowings, borrowingID).set({ status : 3 });
                console.log(`Borrowing ID ${borrowingID} status updated to 'Overdue'.`);
            }
        })

        return super.init();
    }


}

module.exports = LibraryService;