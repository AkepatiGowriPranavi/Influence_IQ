@isTest
public class CollaborationTriggerTest {

    @testSetup
    static void createTestData() {

        // Create Influencer
        Influencer__c influencer = new Influencer__c(
            Name = 'Test Influencer',
            Email__c = 'test@example.com',
            Location__c = 'Hyderabad',
            Registration_Status__c = 'Approved',
            Verification_Status__c = 'Verified'
        );
        insert influencer;

        // Create Brand
        Brand__c brand = new Brand__c(
            Name = 'Test Brand',
            Industry__c = 'Beauty & Skincare',
            Email__c = 'brand@example.com',
            Contact_Person__c = 'Test Contact',
            Brand_Status__c = 'Pending'
        );
        insert brand;

        // Create Marketing Campaign
        Marketing_Campaign__c campaign = new Marketing_Campaign__c(
            Name = 'Test Campaign',
            Brand__c = brand.Id,
            Product__c = 'Test Product',
            Campaign_Type__c = 'Product Promotion',
            Target_Category__c = 'Beauty',
            Platform__c = 'Instagram',
            Budget__c = 10000,
            Start_Date__c = Date.today(),
            End_Date__c = Date.today().addDays(10),
            Campaign_Status__c = 'Planned'
        );
        insert campaign;

        // Create Collaboration
        Collaboration__c collab = new Collaboration__c(
            Influencer__c = influencer.Id,
            Marketing_Campaign__c = campaign.Id,
            Proposed_Amount__c = 5000,
            Request_Date__c = Date.today(),
            Deliverables__c = '2 Instagram reels and 3 promotional stories',
            Expected_Posts__c = 5,
            Collaboration_Status__c = 'In Progress',
            Approval_Status__c = 'Approved'
        );
        insert collab;
    }

    // Test 1: Completion should fail without Performance
    @isTest
    static void testCompletionWithoutPerformance() {

        Collaboration__c collab = [
            SELECT Id, Collaboration_Status__c
            FROM Collaboration__c
            LIMIT 1
        ];

        collab.Collaboration_Status__c = 'Completed';

        Test.startTest();
        Database.SaveResult result = Database.update(collab, false);
        Test.stopTest();

        System.assertEquals(
            false,
            result.isSuccess(),
            'Completion should fail without a Performance record.'
        );

        System.assert(
            result.getErrors()[0].getMessage().contains('Performance record'),
            'Expected Performance record validation error.'
        );
    }

    // Test 2: Completion should succeed with Performance
    @isTest
    static void testCompletionWithPerformance() {

        Collaboration__c collab = [
            SELECT Id, Collaboration_Status__c
            FROM Collaboration__c
            LIMIT 1
        ];

        Performance__c performance = new Performance__c(
            Collaboration__c = collab.Id,
            Performance_Date__c = Date.today(),
            Views__c = 1000,
            Likes__c = 100,
            Comments__c = 20,
            Shares__c = 10,
            Clicks__c = 50,
            Conversions__c = 5,
            Revenue_Generated__c = 2000
        );
        insert performance;

        collab.Collaboration_Status__c = 'Completed';

        Test.startTest();
        Database.SaveResult result = Database.update(collab, false);
        Test.stopTest();

        System.assertEquals(
            true,
            result.isSuccess(),
            'Completion should succeed when Performance exists.'
        );
    }
}