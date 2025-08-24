sap.ui.require(
    [
        'sap/fe/test/JourneyRunner',
        'com/library/bookcatalog/test/integration/FirstJourney',
		'com/library/bookcatalog/test/integration/pages/BooksList',
		'com/library/bookcatalog/test/integration/pages/BooksObjectPage'
    ],
    function(JourneyRunner, opaJourney, BooksList, BooksObjectPage) {
        'use strict';
        var JourneyRunner = new JourneyRunner({
            // start index.html in web folder
            launchUrl: sap.ui.require.toUrl('com/library/bookcatalog') + '/index.html'
        });

       
        JourneyRunner.run(
            {
                pages: { 
					onTheBooksList: BooksList,
					onTheBooksObjectPage: BooksObjectPage
                }
            },
            opaJourney.run
        );
    }
);