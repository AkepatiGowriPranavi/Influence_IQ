@IsTest
private class InfluencerLeaderBoardControllerTest {

    @IsTest
    static void testGetTopInfluencers() {

        List<Influencer__c> influencers =
            new List<Influencer__c>();

        for (Integer i = 1; i <= 12; i++) {

            influencers.add(new Influencer__c(
                Name = 'Test Influencer ' + i,
                Email__c = 'test' + i + '@example.com',
                Category__c = 'Beauty',
                Location__c = 'Hyderabad',
                Registration_Status__c = 'Approved',
                Verification_Status__c = 'Verified',
                Influencer_Score__c = i * 5
            ));
        }

        insert influencers;

        Test.startTest();

        List<Influencer__c> result =
            InfluencerLeaderBoardController.getTopInfluencers();

        Test.stopTest();

        System.assertEquals(
            10,
            result.size(),
            'Leaderboard should return only 10 influencers.'
        );

        System.assertEquals(
            60,
            result[0].Influencer_Score__c,
            'Highest scoring influencer should appear first.'
        );

        System.assertEquals(
            55,
            result[1].Influencer_Score__c,
            'Second highest scoring influencer should appear second.'
        );
    }
}