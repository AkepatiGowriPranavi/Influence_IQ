@IsTest
private class SocialMediaAccountTriggerTest {

    @TestSetup
    static void createTestData() {
      Influencer__c influencer = new Influencer__c(
    Name = 'Test Influencer',
    Email__c = 'testcreator@example.com',
    Location__c = 'Tirupati',
    Registration_status__c = 'Pending',
    Verification_status__c = 'Pending'
);

        insert influencer;
    }

    private static Social_Media_Account__c createAccount(Id influencerId) {
        return new Social_Media_Account__c(
            Name = 'Test Instagram',
            Influencer__c = influencerId,
            Platform__c = 'Instagram',
            Username__c = 'testcreator',
            Followers_Count__c = 50000,
            Engagement_Rate__c = 0.05
        );
    }

    @IsTest
    static void testInsertAccount() {
        Influencer__c influencer = [
            SELECT Id FROM Influencer__c LIMIT 1
        ];

        Test.startTest();
        insert createAccount(influencer.Id);
        Test.stopTest();

        Influencer__c result = [
            SELECT Influencer_Score__c
            FROM Influencer__c WHERE Id = :influencer.Id
        ];

        System.assertEquals(50, result.Influencer_Score__c);
    }

   
@IsTest
static void testUpdateAccount() {
    Influencer__c influencer = [
        SELECT Id FROM Influencer__c LIMIT 1
    ];

    Social_Media_Account__c account =
        createAccount(influencer.Id);
    insert account;

    Test.startTest();

    Social_Media_Account__c accountUpdate =
        new Social_Media_Account__c(
            Id = account.Id,
            Followers_Count__c = 100000
        );

    update accountUpdate;

    Test.stopTest();

    Influencer__c result = [
        SELECT Influencer_Score__c
        FROM Influencer__c
        WHERE Id = :influencer.Id
    ];

    System.assertEquals(70, result.Influencer_Score__c);
}


    @IsTest
    static void testDeleteAccount() {
        Influencer__c influencer = [
            SELECT Id FROM Influencer__c LIMIT 1
        ];

        Social_Media_Account__c account =
            createAccount(influencer.Id);
        insert account;

        Test.startTest();
        delete account;
        Test.stopTest();

        Influencer__c result = [
            SELECT Influencer_Score__c
            FROM Influencer__c WHERE Id = :influencer.Id
        ];

        System.assertEquals(0, result.Influencer_Score__c);
    }

    @IsTest
    static void testUndeleteAccount() {
        Influencer__c influencer = [
            SELECT Id FROM Influencer__c LIMIT 1
        ];

        Social_Media_Account__c account =
            createAccount(influencer.Id);
        insert account;
        delete account;

        Test.startTest();
        undelete account;
        Test.stopTest();

        Influencer__c result = [
            SELECT Influencer_Score__c
            FROM Influencer__c WHERE Id = :influencer.Id
        ];

        System.assertEquals(50, result.Influencer_Score__c);
    }
}