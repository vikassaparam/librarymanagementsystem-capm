using LibraryService as service from '../../srv/library-service';
annotate service.Users with @(
    UI.FieldGroup #GeneratedGroup : {
        $Type : 'UI.FieldGroupType',
        Data : [
            {
                $Type : 'UI.DataField',
                Label : '{i18n>FirstName}',
                Value : firstName,
            },
            {
                $Type : 'UI.DataField',
                Label : '{i18n>LastName}',
                Value : lastName,
            },
            {
                $Type : 'UI.DataField',
                Label : '{i18n>UserRole}',
                Value : userRole,
            },
            {
                $Type : 'UI.DataField',
                Label : '{i18n>Active}',
                Value : isActive,
            },
            {
                $Type : 'UI.DataField',
                Value : scimID,
                Label : '{i18n>ScimId}',
            },
        ],
    },
    UI.Facets : [
        {
            $Type : 'UI.ReferenceFacet',
            ID : 'GeneratedFacet1',
            Label : '{i18n>GeneralInformation}',
            Target : '@UI.FieldGroup#GeneratedGroup',
        },
        {
            $Type : 'UI.ReferenceFacet',
            Label : '{i18n>ContactDetails}',
            ID : 'ContactDetails',
            Target : '@UI.FieldGroup#ContactDetails',
        },
        {
            $Type : 'UI.ReferenceFacet',
            Label : '{i18n>BorrowingHistory}',
            ID : 'BorrowingHistory',
            Target : 'borrowings/@UI.LineItem#BorrowingHistory',
        },
    ],
    UI.LineItem : [
        {
            $Type : 'UI.DataField',
            Label : '{i18n>FirstName}',
            Value : firstName,
            @UI.Importance : #Medium,
        },
        {
            $Type : 'UI.DataField',
            Label : '{i18n>LastName}',
            Value : lastName,
            @UI.Importance : #High,
        },
        {
            $Type : 'UI.DataField',
            Label : '{i18n>Email}',
            Value : email,
            @UI.Importance : #Medium,
        },
        {
            $Type : 'UI.DataField',
            Label : '{i18n>PhoneNumber}',
            Value : phoneNumber,
            @UI.Importance : #Medium,
        },
        {
            $Type : 'UI.DataField',
            Label : '{i18n>UserRole}',
            Value : userRole,
            @UI.Importance : #High,
        },
        {
            $Type : 'UI.DataField',
            Value : isActive,
            Label : '{i18n>Active}',
            @UI.Importance : #High,
        },
    ],
    UI.SelectionFields : [
        fullName,
        email,
        userRole,
    ],
    UI.HeaderInfo : {
        TypeName : '{i18n>User}',
        TypeNamePlural : '{i18n>Users}',
        Title : {
            $Type : 'UI.DataField',
            Value : fullName,
        },
        Description : {
            $Type : 'UI.DataField',
            Value : userRole,
        },
        TypeImageUrl : 'sap-icon://account',
    },
    UI.Identification : [
        
    ],
    Communication.Contact #contact : {
        $Type : 'Communication.ContactType',
        fn : phoneNumber,
    },
    Communication.Contact #contact1 : {
        $Type : 'Communication.ContactType',
        fn : email,
    },
    UI.FieldGroup #ContactDetails : {
        $Type : 'UI.FieldGroupType',
        Data : [
            {
                $Type : 'UI.DataField',
                Value : phoneNumber,
                Label : '{i18n>PhoneNumber}',
            },
            {
                $Type : 'UI.DataField',
                Value : email,
            },
        ],
    },
);

annotate service.Users with {
    lastName @Common.Label : '{i18n>Name}'
};

annotate service.Users with {
    email @Common.Label : '{i18n>Email}'
};

annotate service.Users with {
    userRole @(
        Common.Label : '{i18n>UserRole}',
        Common.Text : userRoleText,
        Common.Text.@UI.TextArrangement : #TextLast,
        )
};

annotate service.Users with {
    fullName @Common.Label : '{i18n>Name}'
};

annotate service.UserBorrowingHistory with @(
    UI.LineItem #BorrowingHistory : [
        {
            $Type : 'UI.DataField',
            Value : title,
            Label : '{i18n>BookTitle}',
            @UI.Importance : #High,
        },
        {
            $Type : 'UI.DataField',
            Value : borrowDate,
            Label : '{i18n>BorrowDate}',
            @UI.Importance : #Medium,
        },
        {
            $Type : 'UI.DataField',
            Value : dueDate,
            Label : '{i18n>DueDate}',
            @UI.Importance : #Medium,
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
            Label : '{i18n>Status}',
            @UI.Importance : #High,
        },
    ]
);

annotate service.UserBorrowingHistory with {
    status @(
        Common.Text : statusText,
        Common.Text.@UI.TextArrangement : #TextFirst,
    )
};

