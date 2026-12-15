@IsTest
private class PerformanceServiceTest {

    @IsTest
    static void testEmptyCampaignIds() {

        Test.startTest();

        Map<Id, Decimal> result =
            PerformanceService.getRevenueByCampaign(
                new Set<Id>()
            );

        Test.stopTest();

        System.assertEquals(
            0,
            result.size(),
            'Empty campaign IDs should return an empty map.'
        );
    }

    @IsTest
    static void testNullCampaignIds() {

        Test.startTest();

        Map<Id, Decimal> result =
            PerformanceService.getRevenueByCampaign(null);

        Test.stopTest();

        System.assertEquals(
            0,
            result.size(),
            'Null campaign IDs should return an empty map.'
        );
    }

    @IsTest
    static void testRevenueByCampaign() {

        // Create Influencer
        Influencer__c influencer = new Influencer__c(
            Name = 'Test Influencer',
            Email__c = 'performance@example.com',
            Location__c = 'Hyderabad',
            Registration_Status__c = 'Approved',
            Verification_Status__c = 'Verified',
            Influencer_Score__c = 85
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

        // Create first Campaign
        Marketing_Campaign__c campaign1 =
            new Marketing_Campaign__c(
                Name = 'Campaign One',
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

        // Create second Campaign
        Marketing_Campaign__c campaign2 =
            new Marketing_Campaign__c(
                Name = 'Campaign Two',
                Brand__c = brand.Id,
                Product__c = 'Another Product',
                Campaign_Type__c = 'Brand Awareness',
                Target_Category__c = 'Beauty',
                Platform__c = 'Instagram',
                Budget__c = 15000,
                Start_Date__c = Date.today(),
                End_Date__c = Date.today().addDays(15),
                Campaign_Status__c = 'Planned'
            );

        insert new List<Marketing_Campaign__c>{
            campaign1, campaign2
        };

        // Create Collaborations for first Campaign
        Collaboration__c collab1 = new Collaboration__c(
            Influencer__c = influencer.Id,
            Marketing_Campaign__c = campaign1.Id,
            Proposed_Amount__c = 5000,
            Request_Date__c = Date.today(),
            Deliverables__c = 'Instagram reels',
            Expected_Posts__c = 2,
            Collaboration_Status__c = 'Accepted',
            Approval_Status__c = 'Approved'
        );

        Collaboration__c collab2 = new Collaboration__c(
            Influencer__c = influencer.Id,
            Marketing_Campaign__c = campaign1.Id,
            Proposed_Amount__c = 6000,
            Request_Date__c = Date.today(),
            Deliverables__c = 'Instagram stories',
            Expected_Posts__c = 3,
            Collaboration_Status__c = 'Accepted',
            Approval_Status__c = 'Approved'
        );

        insert new List<Collaboration__c>{
            collab1, collab2
        };

        // Create Performance records
        Performance__c performance1 = new Performance__c(
            Collaboration__c = collab1.Id,
            Performance_Date__c = Date.today(),
            Views__c = 1000,
            Likes__c = 100,
            Comments__c = 20,
            Shares__c = 10,
            Clicks__c = 50,
            Conversions__c = 5,
            Revenue_Generated__c = 1000
        );

        Performance__c performance2 = new Performance__c(
            Collaboration__c = collab2.Id,
            Performance_Date__c = Date.today(),
            Views__c = 2000,
            Likes__c = 200,
            Comments__c = 40,
            Shares__c = 20,
            Clicks__c = 100,
            Conversions__c = 10,
            Revenue_Generated__c = 2500
        );

        insert new List<Performance__c>{
            performance1, performance2
        };

        // Call PerformanceService
        Set<Id> campaignIds = new Set<Id>{
            campaign1.Id,
            campaign2.Id
        };

        Test.startTest();

        Map<Id, Decimal> result =
            PerformanceService.getRevenueByCampaign(
                campaignIds
            );

        Test.stopTest();

        // Verify total revenue
        System.assertEquals(
            1,
            result.size(),
            'Only campaigns with Performance records should appear.'
        );

        System.assertEquals(
            Decimal.valueOf('3500'),
            result.get(campaign1.Id),
            'Total revenue should be 3500.'
        );

        System.assertEquals(
            false,
            result.containsKey(campaign2.Id),
            'Campaign without Performance records should not appear.'
        );
    }
}