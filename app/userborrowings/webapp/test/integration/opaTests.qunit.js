sap.ui.require(
    [
        'sap/fe/test/JourneyRunner',
        'library/userborrowings/userborrowings/test/integration/FirstJourney',
		'library/userborrowings/userborrowings/test/integration/pages/UserBorrowingHistoryList',
		'library/userborrowings/userborrowings/test/integration/pages/UserBorrowingHistoryObjectPage'
    ],
    function(JourneyRunner, opaJourney, UserBorrowingHistoryList, UserBorrowingHistoryObjectPage) {
        'use strict';
        var JourneyRunner = new JourneyRunner({
            // start index.html in web folder
            launchUrl: sap.ui.require.toUrl('library/userborrowings/userborrowings') + '/index.html'
        });

       
        JourneyRunner.run(
            {
                pages: { 
					onTheUserBorrowingHistoryList: UserBorrowingHistoryList,
					onTheUserBorrowingHistoryObjectPage: UserBorrowingHistoryObjectPage
                }
            },
            opaJourney.run
        );
    }
);