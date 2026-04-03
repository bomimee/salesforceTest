@isTest
public with sharing class CustomerSendEmailBatch_TEST {
    @TestSetup
    static void makeData(){
        UTIL_TestDataFactory.setData();
    }

    @isTest
    static void testExecuteBatch() {
        Estimate__c estimateObj = [SELECT Id FROM Estimate__c LIMIT 1];
        estimateObj.TotalAndTax__c = 7260000;
        update estimateObj;
        Billing__c billingObj = [SELECT Id FROM Billing__c LIMIT 1];
        IO__c ioObj = [SELECT Id FROM IO__c LIMIT 1];
        IO_Generate__c ioGenerateObj = new IO_Generate__c(
            Master_File_Attach__c = true
        );
        insert ioGenerateObj;
        ioObj.IO_Generate__c = ioGenerateObj.Id;
        update ioObj;
        List<SendEmailLog__c> sendEmailLogList = new List<SendEmailLog__c>{
            new SendEmailLog__c(RecordId__c = estimateObj.Id, ApprovalType__c = 'Client Approved', SObjectName__c='Estimate__c'),
            new SendEmailLog__c(RecordId__c = billingObj.Id, ApprovalType__c = 'Client Approved', SObjectName__c='Billing__c'),
            new SendEmailLog__c(RecordId__c = ioGenerateObj.Id, ApprovalType__c = 'Vendor Approved', SObjectName__c='IO__c')
        };
        insert sendEmailLogList;
        
        Test.startTest();
        Database.executeBatch(new CustomerSendEmailBatch(), 200);
        Test.stopTest();
    }
}