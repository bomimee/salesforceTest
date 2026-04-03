trigger MediaPlanTrigger on MediaPlan__c (before insert, before update, before delete, after insert, after update, after delete, after undelete) {
    TriggerManager.prepare()
    .bind(new MediaPlanTriggerHandler())
    .execute(); 
}