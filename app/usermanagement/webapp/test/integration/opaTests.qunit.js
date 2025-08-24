sap.ui.require(
    [
        'sap/fe/test/JourneyRunner',
        'library/users/usermanagement/test/integration/FirstJourney',
		'library/users/usermanagement/test/integration/pages/UsersList',
		'library/users/usermanagement/test/integration/pages/UsersObjectPage'
    ],
    function(JourneyRunner, opaJourney, UsersList, UsersObjectPage) {
        'use strict';
        var JourneyRunner = new JourneyRunner({
            // start index.html in web folder
            launchUrl: sap.ui.require.toUrl('library/users/usermanagement') + '/index.html'
        });

       
        JourneyRunner.run(
            {
                pages: { 
					onTheUsersList: UsersList,
					onTheUsersObjectPage: UsersObjectPage
                }
            },
            opaJourney.run
        );
    }
);