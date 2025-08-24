using LibraryService as service from '../../srv/library-service';
using from '../../db/schema';

annotate service.Books with @(
    UI.FieldGroup #GeneratedGroup : {
        $Type : 'UI.FieldGroupType',
        Data : [
            {
                $Type : 'UI.DataField',
                Label : '{i18n>Title}',
                Value : title,
            },
            {
                $Type : 'UI.DataField',
                Label : '{i18n>Author}',
                Value : author,
            },
            {
                $Type : 'UI.DataField',
                Label : '{i18n>Isbn}',
                Value : isbn,
            },
            {
                $Type : 'UI.DataField',
                Label : '{i18n>Genre}',
                Value : genre_code,
            },
            {
                $Type : 'UI.DataField',
                Label : '{i18n>PublicationYear}',
                Value : publicationYear,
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
            Label : '{i18n>Inventory}',
            ID : 'Inventory',
            Target : '@UI.FieldGroup#Inventory',
        },
        {
            $Type : 'UI.ReferenceFacet',
            Label : '{i18n>ActiveBorrowings}',
            ID : 'i18nActiveBorrowings',
            Target : 'activeBorrowings/@UI.LineItem#i18nActiveBorrowings',
        },
        {
            $Type : 'UI.ReferenceFacet',
            Label : '{i18n>PastBorrowings}',
            ID : 'i18nPastBorrowings',
            Target : 'pastBorrowings/@UI.LineItem#i18nPastBorrowings',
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
            @UI.Importance : #High,
        },
        {
            $Type : 'UI.DataField',
            Label : '{i18n>Isbn}',
            Value : isbn,
            @UI.Importance : #Low,
        },
        {
            $Type : 'UI.DataField',
            Label : '{i18n>Genre}',
            Value : genre_code,
            @UI.Importance : #High,
        },
        {
            $Type : 'UI.DataField',
            Label : '{i18n>PubYear}',
            Value : publicationYear,
            @UI.Importance : #Medium,
        },
        {
            $Type : 'UI.DataField',
            Value : isAvailable,
            Label : '{i18n>Available}',
            @UI.Importance : #High,
        },
        {
            $Type : 'UI.DataField',
            Value : availableCopies,
            @UI.Importance : #Low,
        },
        {
            $Type : 'UI.DataField',
            Value : borrowedCopies,
            Label : '{i18n>BorrowedCopies}',
            @UI.Importance : #Low,
        },
        {
            $Type : 'UI.DataFieldForAction',
            Action : 'LibraryService.Borrow',
            Label : '{i18n>Borrow}',
            Inline : true,
            @UI.Importance : #High
        },
        {
            $Type : 'UI.DataFieldForAction',
            Action : 'LibraryService.Return',
            Label : '{i18n>Return}',
            Inline : true,
            @UI.Importance : #High
        },
        {
            $Type : 'UI.DataField',
            Value : totalCopies,
            Label : '{i18n>TotalCopies}',
            @UI.Importance : #Low,
        },
    ],
    UI.HeaderInfo : {
        TypeName : '{i18n>Book}',
        TypeNamePlural : '{i18n>Books}',
        Title : {
            $Type : 'UI.DataField',
            Value : title,
        },
        Description : {
            $Type : 'UI.DataField',
            Value : author,
        },
        TypeImageUrl : 'sap-icon://course-book',
    },
    UI.SelectionFields : [
        title,
        author,
        isbn,
        genre.code,
    ],
    UI.FieldGroup #Inventory : {
        $Type : 'UI.FieldGroupType',
        Data : [
            {
                $Type : 'UI.DataField',
                Value : totalCopies,
                Label : '{i18n>TotalCopies}',
            },
            {
                $Type : 'UI.DataField',
                Value : availableCopies,
            },
            {
                $Type : 'UI.DataField',
                Value : borrowedCopies,
                Label : '{i18n>BorrowedCopies}',
            },
        ],
    },
    UI.SelectionPresentationVariant #tableView : {
        $Type : 'UI.SelectionPresentationVariantType',
        PresentationVariant : {
            $Type : 'UI.PresentationVariantType',
            Visualizations : [
                '@UI.LineItem',
            ],
        },
        SelectionVariant : {
            $Type : 'UI.SelectionVariantType',
            SelectOptions : [
            ],
        },
        Text : 'Table View',
    },

);

annotate service.Books with {
    title @Common.Label : '{i18n>Title}'
};

annotate service.Books with {
    author @Common.Label : '{i18n>Author}'
};

annotate service.Books with {
    isbn @Common.Label : '{i18n>Isbn}'
};

annotate service.Genres with {
    code @(
        Common.Label : '{i18n>Genre}',
        Common.Text : name,
        Common.Text.@UI.TextArrangement : #TextOnly,
        Common.ValueList : {
            $Type : 'Common.ValueListType',
            CollectionPath : 'Genres',
            Parameters : [
                {
                    $Type : 'Common.ValueListParameterInOut',
                    LocalDataProperty : code,
                    ValueListProperty : 'code',
                },
            ],
            Label : 'Genre',
        },
        Common.ValueListWithFixedValues : true,
    )
};

annotate service.Books with {
    availableCopies @Common.Label : '{i18n>AvailableCopies}'
};

annotate service.Books with {
    genre @(
        Common.Text : genre.name,
        Common.Text.@UI.TextArrangement : #TextOnly,
    )
};

// side effects
annotate service.Books with actions{
    @( Common.SideEffects: {
        TargetProperties : [ 'availableCopies', 'borrowedCopies', 'totalCopies']
    } )
    Borrow;

    @( Common.SideEffects: {
        TargetProperties : [ 'availableCopies', 'borrowedCopies', 'totalCopies']
    } )
    Return;
} ;

annotate service.ActiveBorrowings with @(
    UI.LineItem #i18nActiveBorrowings : [
        {
            $Type : 'UI.DataField',
            Value : user.fullName,
            Label : '{i18n>Patronname}',
            @UI.Importance : #High,
        },
        {
            $Type : 'UI.DataField',
            Value : borrowDate,
            Label : '{i18n>BorrowDate}',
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
            Value : status,
            Label : '{i18n>Status}',
            @UI.Importance : #Medium,
        },
    ]
);

annotate service.PastBorrowings with @(
    UI.LineItem #i18nPastBorrowings : [
        {
            $Type : 'UI.DataField',
            Value : user.fullName,
            Label : '{i18n>Patron1}',
            @UI.Importance : #High,
        },
        {
            $Type : 'UI.DataField',
            Value : borrowDate,
            Label : '{i18n>BorrowDate}',
            @UI.Importance : #High,
        },
        {
            $Type : 'UI.DataField',
            Value : returnDate,
            Label : '{i18n>ReturnDate}',
            @UI.Importance : #High,
        },
        {
            $Type : 'UI.DataField',
            Value : status,
            Label : '{i18n>Status}',
            @UI.Importance : #Medium,
        },
    ]
);

annotate service.ActiveBorrowings with {
    status @(
        Common.Text : statusText,
        Common.Text.@UI.TextArrangement : #TextOnly,
    )
};

annotate service.PastBorrowings with {
    status @(
        Common.Text : statusText,
        Common.Text.@UI.TextArrangement : #TextOnly,
    )
};

// hide create, edit and delete for Patron
annotate service.Books with @(
    UI.DeleteHidden : { $edmJson: { $Path: '/LibraryService.EntityContainer/FeatureControl/operationHidden' } },
    UI.CreateHidden : { $edmJson: { $Path: '/LibraryService.EntityContainer/FeatureControl/operationHidden' }},
    UI.UpdateHidden : { $edmJson: { $Path: '/LibraryService.EntityContainer/FeatureControl/operationHidden' } }
);



