namespace library;

using {
    cuid,
    sap.common.CodeList
} from '@sap/cds/common';

@assert.unique: {isbn: [isbn]}
entity Books: cuid{
    title           : String;
    author          : String;
    isbn            : String;
    genre           : Genre;
    publicationYear : String(4);
    totalCopies     : Integer;
    virtual borrowedCopies : Integer;
    virtual availableCopies : Integer;
    virtual isAvailable : Boolean;
    virtual canBorrow : Boolean;
    virtual canReturn : Boolean;
    borrowings : Association to many Borrowings on borrowings.book.ID = $self.ID;
}

@assert.unique: {email: [email, scimID]}
entity Users : cuid {
    firstName   : String;
    lastName    : String;
    email       : String;
    phoneNumber : String;
    scimID      : String;
    userRole    : roles @assert.range: [
        1,
        2
    ];
    isActive    : Boolean;
    fullName : String = firstName || ' ' || lastName;
    virtual userRoleText : String;
    borrowings: Association to many UserBorrowingHistory on borrowings.userId = $self.ID;
}

entity Borrowings : cuid {
    book       : Association to Books;
    user       : Association to Users;
    borrowDate : Date;
    dueDate    : Date; 
    returnDate : Date;
    status     : borrowingStatus default #Borrowed @assert.range: [1,3];
    virtual statusText : String(10);
}

// entity Notifications : cuid {
//     borrowing        : Association to one Borrowings;
//     notificationType : String;
//     sentDate         : DateTime;
//     recipientEmail   : String;
//     messageBody      : String;
//     status           : notificationStatus;
// }

View UserBorrowingHistory AS SELECT from Borrowings AS borrowing
LEFT JOIN Books as book on borrowing.book.ID = book.ID
LEFT JOIN Users as user on borrowing.user.ID = user.ID
{  key borrowing.ID, user.ID as userId, user.firstName, user.lastName, user.fullName, book.title, 
    book.author, borrowing.borrowDate, borrowing.dueDate,
    borrowing.returnDate, borrowing.status, borrowing.statusText  };

View OverdueBorrowings AS SELECT FROM Borrowings AS borrowing
left join Books as book on borrowing.book.ID = book.ID
left join Users as user on borrowing.user.ID = user.ID
{ key borrowing.ID, user.firstName, user.lastName, user.email, book.title, 
    book.author, borrowing.borrowDate, borrowing.dueDate }
where borrowing.status = #Borrowed and borrowing.dueDate < CURRENT_DATE;


type borrowingStatus : Integer enum {
    Borrowed = 1;
    Returned = 2;
    Overdue = 3;
}

type notificationStatus : Integer enum {
    sent = 1;
    failed = 2;
}

type roles              : Integer enum {
    Patron = 1;
    Staff = 2;
}

entity Genres : CodeList {
    key code : String(20);
}

type Genre              : Association to Genres;
