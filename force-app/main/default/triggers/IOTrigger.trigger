trigger IOTrigger on IO__c (before insert, after insert, before update) {
    TriggerManager.prepare()
        .bind(new IOTriggerHandler())
        .execute(); 
}