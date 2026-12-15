public with sharing class InfluencerLeaderBoardController {
    @AuraEnabled(cacheable=true)
    public static List<Influencer__c> getTopInfluencers() {
        return [
            SELECT Id, Name, Category__c, Influencer_Score__c
            FROM Influencer__c
            WHERE Influencer_Score__c != null
            ORDER BY Influencer_Score__c DESC
            LIMIT 10
        ];
    }
}