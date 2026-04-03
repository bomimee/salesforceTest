/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 07-31-2024
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   07-25-2024   geonsang.park@sobetec.com   Initial Version
**/
@isTest
public with sharing class SmartBillDocStatusCheckBatch_Test {
    @TestSetup
    static void makeData(){
        UTIL_TestDataFactory.setData();
    }

    @isTest
    static void unitTest(){
        SmartBillDocStatusCheckBatch_Test.makeData();
        List<SmartBill_Info__c> sbiList = new List<SmartBill_Info__c>();        
        List<BillingDetail__c> bdList = [SELECT Id FROM BillingDetail__c];
        for(BillingDetail__c bd : bdList){
            SmartBill_Info__c sbi = new SmartBill_Info__c();
            bd.ACBillingNumber__c = '202400010101010101';
            bd.MCBillingNumber__c = '202400010101010102';
            bd.GCBillingNumber__c = '202400010101010103';
            bd.ACConversationID__c = '10786519492118632218202407090005006';
            bd.MCConversationID__c = '10786519492118632218202407090005006';
            bd.GCConversationID__c = '10786519492118632218202407090005006';
            bd.ACBillingNumberFinal__c = '202400010101010101';            
            bd.MCBillingNumberFinal__c = '202400010101010102';            
            bd.GCBillingNumberFinal__c = '202400010101010103';
            bd.ACRequestDate__c = '2024-03-01';
            bd.GCRequestDate__c = '2024-03-02';
            bd.MCRequestDate__c = '2024-03-03';
            sbi.Billing_Detail__c = bd.Id;
            sbi.ETC_PCS_NO__c = '10786519492118632218202407090005006';
            sbi.DOC_STATUS__c = '수신거부';
            sbiList.add(sbi);
        }
        insert sbiList;
        update bdList;

        System.debug('sbiList ::: ' + sbiList);
        System.debug('bdList ::: ' + bdList);
        
        Test.startTest();
        
        SmartBillDocStatusCheckBatch batch = new SmartBillDocStatusCheckBatch();
        Database.BatchableContext BC;
        batch.start(BC);
        batch.execute(BC, sbiList);
        batch.finish(BC);
        
        Test.stopTest();
    }
}