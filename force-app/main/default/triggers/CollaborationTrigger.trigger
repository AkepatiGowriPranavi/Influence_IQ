trigger CollaborationTrigger on Collaboration__c (before update) {
    CollaborationService.validateCompletion(
        Trigger.new,
        Trigger.oldMap
    );
}