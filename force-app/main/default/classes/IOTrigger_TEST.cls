@isTest
public with sharing class IOTrigger_TEST {
    @TestSetup
    static void makeData(){
        UTIL_TestDataFactory.setData();
    }

    @isTest
    static void testIOTriggerHandler() {
        // todo : 
        List<String> fieldList = new List<String> (Schema.getGlobalDescribe().get('IO__c').getDescribe().fields.getMap().keySet());
        String query = 'SELECT ' + String.join(fieldList, ', ') + ' FROM IO__c ORDER BY CreatedDate DESC LIMIT 5';
        system.debug(query);
        List<IO__c> ioList = Database.query(query);

        Test.startTest();
        IOTriggerHandler handler = new IOTriggerHandler();
        handler.isExecuting = true;
        // before insert
        handler.operationType = TriggerOperation.BEFORE_INSERT;
        handler.onBeforeInsert(ioList);

        List<IO__c> updatedIOList = new List<IO__c>();
        for(IO__c obj : ioList){
            IO__c cloned = obj.clone(true, true, false, false);
            cloned.Status__c = CommonConstants.IO_STATUS_UNDER_APPROVAL;
            updatedIOList.add(cloned);
        }

        // before update
        handler.operationType = TriggerOperation.BEFORE_UPDATE;
        handler.onBeforeUpdate(ioList, updatedIOList, new Map<Id, IO__c>(ioList), new Map<Id, IO__c>(updatedIOList));

        Test.stopTest();
    }
    
    
}