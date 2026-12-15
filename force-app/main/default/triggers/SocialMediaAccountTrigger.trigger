trigger SocialMediaAccountTrigger on Social_Media_Account__c (
    after insert,
    after update,
    after delete,
    after undelete
) {
    Set<Id> influencerIds = new Set<Id>();

    if (Trigger.isDelete) {
        for (Social_Media_Account__c account : Trigger.old) {
            if (account.Influencer__c != null) {
                influencerIds.add(account.Influencer__c);
            }
        }
    } else {
        for (Social_Media_Account__c account : Trigger.new) {
            if (account.Influencer__c != null) {
                influencerIds.add(account.Influencer__c);
            }
        }

        if (Trigger.isUpdate) {
            for (Social_Media_Account__c account : Trigger.old) {
                if (account.Influencer__c != null) {
                    influencerIds.add(account.Influencer__c);
                }
            }
        }
    }

    if (!influencerIds.isEmpty()) {
        Map<Id, Decimal> totalFollowers = new Map<Id, Decimal>();
        Map<Id, Decimal> weightedEngagement = new Map<Id, Decimal>();

        for (Social_Media_Account__c account : [
            SELECT Influencer__c, Followers_Count__c,
                   Engagement_Rate__c
            FROM Social_Media_Account__c
            WHERE Influencer__c IN :influencerIds
        ]) {
            Id influencerId = account.Influencer__c;

            Decimal followers = account.Followers_Count__c == null
                ? 0 : account.Followers_Count__c;

            Decimal engagement = account.Engagement_Rate__c == null
                ? 0 : account.Engagement_Rate__c;

            totalFollowers.put(
                influencerId,
                (totalFollowers.containsKey(influencerId)
                    ? totalFollowers.get(influencerId) : 0) + followers
            );

            weightedEngagement.put(
                influencerId,
                (weightedEngagement.containsKey(influencerId)
                    ? weightedEngagement.get(influencerId) : 0)
                    + (engagement * followers)
            );
        }

        List<Influencer__c> updates = new List<Influencer__c>();

        for (Influencer__c influencer : [
            SELECT Id FROM Influencer__c
            WHERE Id IN :influencerIds
        ]) {
            Decimal followers = totalFollowers.containsKey(influencer.Id)
                ? totalFollowers.get(influencer.Id) : 0;

            Decimal engagementPercent = followers > 0
                ? (weightedEngagement.get(influencer.Id) / followers) * 100
                : 0;

            influencer.Influencer_Score__c =
                InfluencerScoreCalculator.calculateScore(
                    followers,
                    engagementPercent
                );

            updates.add(influencer);
        }

        if (!updates.isEmpty()) {
            update updates;
        }
    }
}