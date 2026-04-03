@isTest
public with sharing class EstimateTrigger_TEST {
    @TestSetup
    static void makeData(){
        UTIL_TestDataFactory.setData();
    }

    @isTest
    static void testEstimateTriggerHandler() {
        List<String> fieldList = new List<String>(Schema.getGlobalDescribe().get('Estimate__c').getDescribe().fields.getMap().keySet());
        String query = 'SELECT ' + String.join(fieldList, ',') + ' FROM Estimate__c ORDER BY CreatedDate DESC LIMIT 5';
        System.debug(query);
        List<Estimate__c> estimateList = Database.query(query);

        Test.startTest();
        EstimateTriggerHandler handler = new EstimateTriggerHandler();
        handler.isExecuting = true;
        handler.operationType = TriggerOperation.BEFORE_INSERT;
        handler.onBeforeInsert(estimateList);

        List<Estimate__c> updateEstimateList = new List<Estimate__c>();
        for (Estimate__c obj : estimateList) {
            Estimate__c tmpObj = obj.clone(true, true, false, false);
            tmpObj.Status__c = CommonConstants.ESTIMATE_STATUS_ORDER;
            updateEstimateList.add(tmpObj);
        }
        handler.operationType = TriggerOperation.BEFORE_UPDATE;
        handler.onBeforeUpdate(estimateList, updateEstimateList, new Map<Id, Estimate__c>(estimateList), new Map<Id, Estimate__c>(updateEstimateList));

        handler.operationType = TriggerOperation.AFTER_UPDATE;
        handler.onAfterUpdate(estimateList, updateEstimateList, new Map<Id, Estimate__c>(estimateList), new Map<Id, Estimate__c>(updateEstimateList));

        handler.operationType = TriggerOperation.BEFORE_DELETE;
        handler.onBeforeDelete(estimateList, new Map<Id, Estimate__c>(estimateList));
        Test.stopTest();
    }

}