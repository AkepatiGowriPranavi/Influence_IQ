public with sharing class PerformanceService {

    public static Map<Id, Decimal> getRevenueByCampaign(
        Set<Id> campaignIds
    ) {

        Map<Id, Decimal> revenueMap = new Map<Id, Decimal>();

        if (campaignIds == null || campaignIds.isEmpty()) {
            return revenueMap;
        }

        for (AggregateResult result : [
            SELECT Collaboration__r.Marketing_Campaign__c campaignId,
                   SUM(Revenue_Generated__c) totalRevenue
            FROM Performance__c
            WHERE Collaboration__r.Marketing_Campaign__c
                  IN :campaignIds
            GROUP BY Collaboration__r.Marketing_Campaign__c
        ]) {

            revenueMap.put(
                (Id) result.get('campaignId'),
                (Decimal) result.get('totalRevenue')
            );
        }

        return revenueMap;
    }
}