using LibraryService as service from '../../srv/library-service';
annotate service.UserBorrowingHistory with @(
    UI.FieldGroup #GeneratedGroup : {
        $Type : 'UI.FieldGroupType',
        Data : [
            {
                $Type : 'UI.DataField',
                Label : 'firstName',
                Value : firstName,
            },
            {
                $Type : 'UI.DataField',
                Label : 'lastName',
                Value : lastName,
            },
            {
                $Type : 'UI.DataField',
                Label : 'title',
                Value : title,
            },
            {
                $Type : 'UI.DataField',
                Label : 'author',
                Value : author,
            },
            {
                $Type : 'UI.DataField',
                Label : 'borrowDate',
                Value : borrowDate,
            },
            {
                $Type : 'UI.DataField',
                Label : 'dueDate',
                Value : dueDate,
            },
            {
                $Type : 'UI.DataField',
                Label : 'returnDate',
                Value : returnDate,
            },
            {
                $Type : 'UI.DataField',
                Label : 'status',
                Value : status,
            },
        ],
    },
    UI.Facets : [
        {
            $Type : 'UI.ReferenceFacet',
            ID : 'GeneratedFacet1',
            Label : 'General Information',
            Target : '@UI.FieldGroup#GeneratedGroup',
        },
    ],
    UI.LineItem : [
        {
            $Type : 'UI.DataField',
            Label : '{i18n>Title}',
            Value : title,
            @UI.Importance : #High,
        },
        {
            $Type : 'UI.DataField',
            Label : '{i18n>Author}',
            Value : author,
            @UI.Importance : #Medium,
        },
        {
            $Type : 'UI.DataField',
            Label : '{i18n>BorrowDate}',
            Value : borrowDate,
            @UI.Importance : #High,
        },
        {
            $Type : 'UI.DataField',
            Value : dueDate,
            Label : '{i18n>DueDate}',
            @UI.Importance : #High,
        },
        {
            $Type : 'UI.DataField',
            Value : returnDate,
            Label : '{i18n>ReturnDate}',
            @UI.Importance : #Medium,
        },
        {
            $Type : 'UI.DataField',
            Value : status,
            @UI.Importance : #High,
        },
        {
            $Type : 'UI.DataField',
            Value : fullName,
            Label : '{i18n>User}',
            @UI.Importance : #Low,
        },
    ],
    UI.SelectionFields : [
        title,
        status,
    ],
    UI.HeaderInfo : {
        TypeNamePlural : '{i18n>MyBorrowedBooks}',
        TypeName : '',
    },
);

annotate service.UserBorrowingHistory with {
    title @Common.Label : '{i18n>BookTitle}'
};

annotate service.UserBorrowingHistory with {
    status @Common.Label : '{i18n>Status}'
};

