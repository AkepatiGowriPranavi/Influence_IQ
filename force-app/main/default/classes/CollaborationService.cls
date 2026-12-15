public with sharing class CollaborationService {

    public static void validateCompletion(
        List<Collaboration__c> collaborations,
        Map<Id, Collaboration__c> oldMap
    ) {

        Set<Id> collaborationIds = new Set<Id>();

        for (Collaboration__c collab : collaborations) {

            Collaboration__c oldCollab = oldMap.get(collab.Id);

            if (collab.Collaboration_Status__c == 'Completed'
                && oldCollab.Collaboration_Status__c != 'Completed') {

                collaborationIds.add(collab.Id);
            }
        }

        if (collaborationIds.isEmpty()) {
            return;
        }

        Set<Id> performanceCollaborationIds = new Set<Id>();

        for (Performance__c performance : [
            SELECT Collaboration__c
            FROM Performance__c
            WHERE Collaboration__c IN :collaborationIds
        ]) {
            performanceCollaborationIds.add(
                performance.Collaboration__c
            );
        }

        for (Collaboration__c collab : collaborations) {

            if (collaborationIds.contains(collab.Id)
                && !performanceCollaborationIds.contains(collab.Id)) {

                collab.addError(
                    'A collaboration cannot be completed without a Performance record.'
                );
            }
        }
    }
}