@isTest
public with sharing class CampaignTrigger_TEST {
    @TestSetup
    static void makeData(){
        UTIL_TestDataFactory.setData();
    }

    @isTest
    static void testCampaignTriggerHandler() {
        List<String> fieldList = new List<String>(Schema.getGlobalDescribe().get('Campaign__c').getDescribe().fields.getMap().keySet());
        String query = 'SELECT ' + String.join(fieldList, ',') + ' FROM Campaign__c ORDER BY CreatedDate DESC LIMIT 5';
        System.debug(query);
        List<Campaign__c> campaignList = Database.query(query);

        Test.startTest();
        CampaignTriggerHandler handler = new CampaignTriggerHandler();
        handler.isExecuting = true;
        handler.operationType = TriggerOperation.BEFORE_INSERT;
        handler.onBeforeInsert(campaignList);
        Test.stopTest();
    }

}