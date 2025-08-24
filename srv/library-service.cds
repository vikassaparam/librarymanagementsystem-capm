using { library } from '../db/schema';
using {  } from '@sap/cds/common';

@requires : 'authenticated-user'
service LibraryService {

    entity Books @(restrict : [ { grant : 'READ', to : 'Patron'},
                                { grant : '*', to : 'Staff'}
     ] ) 
     as select from library.Books{
        *,
        activeBorrowings : Association to many ActiveBorrowings
            on activeBorrowings.book.ID = $self.ID @readonly,
        pastBorrowings : Association to many PastBorrowings
            on pastBorrowings.book.ID = $self.ID @readonly
    }

    actions {
        @Core.OperationAvailable: {$value: ( $self.canBorrow ) }
        action Borrow(
            book : $self, 
            @Common.Label : 'Patron'
            @Common.ValueList : {
                $Type : 'Common.ValueListType',
                CollectionPath : 'Users',
                Parameters :[ 
                    { $Type : 'Common.ValueListParameterDisplayOnly', ValueListProperty : 'fullName'},
                    { $Type : 'Common.ValueListParameterDisplayOnly', ValueListProperty : 'email'},
                    { $Type : 'Common.ValueListParameterOut', LocalDataProperty : patronID, ValueListProperty : 'ID'}
                ],
                SearchSupported : true
            }
            patronID : UUID ) 
            returns { success : Boolean; message : String };

        @Core.OperationAvailable: {$value: ( $self.canReturn) }
        action Return(
            book : $self,
            @Common.Label : 'Borrowing'
            @Common.ValueList : {
                $Type : 'Common.ValueListType',
                CollectionPath : 'BorrowingsVH',
                Parameters :[
                    { $Type : 'Common.ValueListParameterDisplayOnly', ValueListProperty : 'title', ![@title] : 'Title'},
                    { $Type : 'Common.ValueListParameterDisplayOnly', ValueListProperty : 'fullName'},
                    { $Type : 'Common.ValueListParameterDisplayOnly', ValueListProperty : 'borrowDate'},
                    { $Type : 'Common.ValueListParameterOut', LocalDataProperty : borrowingID, ValueListProperty: 'ID'},
                    { $Type : 'Common.ValueListParameterIn', ValueListProperty : 'book_ID', LocalDataProperty : book.ID }
                ],
                SearchSupported : true
            }
            borrowingID : UUID
                    ) returns { success : Boolean; message : String };
    };

    entity Users @(restrict : [{ grant : '*', to : 'Staff' }]) as projection on library.Users;

    @cds.redirection.target
    entity Borrowings @(restrict : [{grant : '*', to : 'Staff'},
                                    { grant : 'READ', to : 'Patron'}])as projection on library.Borrowings;
    
    @readonly
    entity BorrowingsVH as select from library.Borrowings{
        ID, book.title, book.ID as book_ID,
        user.fullName, borrowDate
    }where status = 1 or status = 3;

    @readonly
    view UserBorrowingHistory as select from library.UserBorrowingHistory;
    @readonly
    view OverdueBorrowings as select from library.OverdueBorrowings;

    @readonly
    view ActiveBorrowings as select from library.Borrowings
    where status = 1 or status = 3;

    @readonly
    view PastBorrowings as select from library.Borrowings
    where status = 2;

    @odata.singleton
    entity FeatureControl {
        operationHidden : Boolean;
        OperationAvailable : Boolean
    }
    
    @requires : [ 'Staff', 'Automation']
    action updateOverdueBorrowings() returns { success : Boolean ; message : String };
}

annotate LibraryService.Books with @odata.draft.enabled;
annotate LibraryService.Users with @odata.draft.enabled;









