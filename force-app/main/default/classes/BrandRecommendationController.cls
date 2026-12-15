public with sharing class BrandRecommendationController {
    @AuraEnabled(cacheable=true)
    public static List<Influencer__c> getRecommendedInfluencers(Id brandId) {
        if (brandId == null) {
            return new List<Influencer__c>();
        }

        Brand__c brand = [
            SELECT Name, Industry__c
            FROM Brand__c
            WHERE Id = :brandId
            LIMIT 1
        ];

        List<Influencer__c> allInfluencers = [
            SELECT Id, Name, Category__c, Influencer_Score__c
            FROM Influencer__c
            ORDER BY Influencer_Score__c DESC NULLS LAST
        ];

        List<Influencer__c> matches = new List<Influencer__c>();
        String industry = brand.Industry__c != null ? brand.Industry__c.trim().toLowerCase() : '';
        String brandName = brand.Name != null ? brand.Name.trim().toLowerCase() : '';

        for (Influencer__c inf : allInfluencers) {
            String cat = inf.Category__c != null ? inf.Category__c.trim().toLowerCase() : '';
            if (String.isNotBlank(cat)) {
                if ((String.isNotBlank(industry) && industry != 'other' && cat.contains(industry)) ||
                    (String.isNotBlank(brandName) && (cat.contains(brandName) || brandName.contains(cat)))) {
                    matches.add(inf);
                }
            }
        }

        return matches.isEmpty() ? allInfluencers : matches;
    }
}