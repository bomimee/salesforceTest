/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 10-10-2025
 * @last modified by  : JangJunHee
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   04-03-2024   geonsang.park@sobetec.com   Initial Version
**/
@isTest
public with sharing class SmartBillDataBRKBatch_Test {
    @TestSetup
    static void makeData(){
        UTIL_TestDataFactory.setData();    
        Test.setMock(HttpCalloutMock.class, new IF_SamrtBill_Mock());
    }

    @isTest
    static void unitTest(){
        SmartBillDataBRKBatch_Test.makeData();        
        List<SmartBill_Info__c> sbiList = new List<SmartBill_Info__c>();
        
        List<BillingDetail__c> bdList = [SELECT Id FROM BillingDetail__c];
        for(BillingDetail__c bd : bdList){
            bd.ACBillingNumber__c = '2024032941000008000xp956';
            bd.MCBillingNumber__c = '202400010101010102';
            bd.GCBillingNumber__c = '202400010101010103';
            bd.ACBillingNumberFinal__c = '202400010101010101';
            bd.MCBillingNumberFinal__c = '202400010101010102';
            bd.GCBillingNumberFinal__c = '202400010101010103';
            bd.ACRequestDate__c = '2024-03-01';
            bd.GCRequestDate__c = '2024-03-02';
            bd.MCRequestDate__c = '2024-03-03';
        }
        update bdList;

        SmartBill_Billing__c sb = new SmartBill_Billing__c();
        sb.ConversationId__c = '20381435291028141612000148878738000';

        insert sb;

        Test.startTest();
        SmartBillDataBRKBatch.mock = new IF_SamrtBill_Mock();
        SmartBillDataBRKBatch batch = new SmartBillDataBRKBatch();
        Database.executeBatch(batch);
        // Database.BatchableContext BC;
        // batch.start(BC);

        // batch.execute(BC, sbiList);
        // batch.finish(BC);
        Test.stopTest();
    }
}