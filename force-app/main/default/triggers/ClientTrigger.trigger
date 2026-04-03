trigger ClientTrigger on Client__c (before insert, before update, before delete, after insert, after update, after delete, after undelete) {
    TriggerManager.prepare()
    .bind(new ClientTriggerHandler())
    .execute();
}