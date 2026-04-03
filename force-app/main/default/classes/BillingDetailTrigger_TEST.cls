@isTest
public with sharing class BillingDetailTrigger_TEST {
    @TestSetup
    static void makeData(){
        UTIL_TestDataFactory.setData();
    }

    @isTest
    static void testBillingDetailTriggerHandler() {
        List<String> fieldList = new List<String>(Schema.getGlobalDescribe().get('BillingDetail__c').getDescribe().fields.getMap().keySet());
        String query = 'SELECT ' + String.join(fieldList, ',') + ' FROM BillingDetail__c ORDER BY CreatedDate DESC LIMIT 5';
        System.debug(query);
        List<BillingDetail__c> billingDetailList = Database.query(query);

        Test.startTest();
        BillingDetailTriggerHandler handler = new BillingDetailTriggerHandler();
        handler.isExecuting = true;
        handler.operationType = TriggerOperation.BEFORE_INSERT;
        handler.onBeforeInsert(billingDetailList);
        
        handler.operationType = TriggerOperation.AFTER_INSERT;
        handler.onAfterInsert(billingDetailList);

        for(BillingDetail__c obj : billingDetailList) {
            System.debug(obj.ActualCost__c);
        }

        List<BillingDetail__c> updateBillingDetailList = new List<BillingDetail__c>();
        for (BillingDetail__c obj : billingDetailList) {
            BillingDetail__c tmpObj = obj.clone(true, true, false, false);
            tmpObj.ActualCost__c = 23354817;
            tmpObj.BillingCost__c = 23354817;
            tmpObj.BillingType__c = 'Accrual';
            updateBillingDetailList.add(tmpObj);
        }
        handler.operationType = TriggerOperation.BEFORE_UPDATE;
        handler.onBeforeUpdate(billingDetailList, updateBillingDetailList, new Map<Id, BillingDetail__c>(billingDetailList), new Map<Id, BillingDetail__c>(updateBillingDetailList));

        handler.operationType = TriggerOperation.AFTER_UPDATE;
        handler.onAfterUpdate(billingDetailList, updateBillingDetailList, new Map<Id, BillingDetail__c>(billingDetailList), new Map<Id, BillingDetail__c>(updateBillingDetailList));

        for(BillingDetail__c obj : billingDetailList) {
            System.debug(obj.ActualCost__c);
        }
        for(BillingDetail__c obj : updateBillingDetailList) {
            System.debug(obj.ActualCost__c);
        }

        Test.stopTest();
    }

}