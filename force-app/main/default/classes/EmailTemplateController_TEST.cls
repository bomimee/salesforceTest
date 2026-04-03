/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 10-17-2024
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   02-26-2024   geonsang.park@sobetec.com   Initial Version
**/
@isTest
public with sharing class EmailTemplateController_TEST {

    @TestSetup
    static void makeData(){
        UTIL_TestDataFactory.setData();
        setupFiles();
        setupFiles2();
    }

    static void setupFiles() {
        Estimate__c estimateObj = [SELECT Id, Campaign__r.Client__c FROM Estimate__c LIMIT 1];
        Billing__c billingObj = [SELECT Id, BillingClient__c FROM Billing__c LIMIT 1];
        List<Contact> contactList = new List<Contact>{
            new Contact(FirstName = '', LastName = '홍길동일', Client__c = estimateObj.Campaign__r.Client__c),
            new Contact(FirstName = '', LastName = '홍길동이', Client__c = billingObj.BillingClient__c)
        };
        insert contactList;
        // Create File [Start]
        ContentVersion cv = new ContentVersion(
            Title = 'Test Document Quotation',
            PathOnClient = 'TestDocumentQuotation.pdf',
            VersionData = Blob.valueOf('Test Contnet'),
            IsMajorVersion = true,
            From_RecordId_fileupload__c = estimateObj.Id,
            isAttachingEmail__c = true,
            Buyer__c = UserInfo.getUserId()
        );
        insert cv;
        List<ContentVersion> cvList = [SELECT Id, Title, ContentDocumentId, From_RecordId_fileupload__c FROM ContentVersion WHERE Id = :cv.Id LIMIT 1];
        List<ContentDocumentLink> cdlList = new List<ContentDocumentLink>{
            new ContentDocumentLink(
                LinkedEntityId = estimateObj.Id, ContentDocumentId = cvList[0].ContentDocumentId, shareType = 'V'
            ),
            new ContentDocumentLink(
                LinkedEntityId = billingObj.Id, ContentDocumentId = cvList[0].ContentDocumentId, shareType = 'V'
            )
        };
        insert cdlList;
    }
    static void setupFiles2() {
        IO__c ioObj = [SELECT Id, Vendor__c FROM IO__c LIMIT 1];
        IO_Generate__c ioGenerateObj = new IO_Generate__c(
            Master_File_Attach__c = true
        );
        insert ioGenerateObj;
        EmailTemplateController.getPDFContent(ioGenerateObj.Id,'GC_O_M');
        List<Contact> contactList = new List<Contact>{
            new Contact(FirstName = '', LastName = '홍길동삼', Vendor__c = ioObj.Vendor__c, Assign_Role__c = 'IO', Is_System__c = true, Email = 'gildong3@gmkr.com')
        };
        insert contactList;
        // Create File [Start]
        ContentVersion cv = new ContentVersion(
            Title = 'Test Document Insertion',
            PathOnClient = 'TestDocumentInsertion.pdf',
            VersionData = Blob.valueOf('Test Contnet'),
            IsMajorVersion = true,
            Buyer__c = UserInfo.getUserId()
        );
        insert cv;
        List<ContentVersion> cvList = [SELECT Id, Title, ContentDocumentId, From_RecordId_fileupload__c FROM ContentVersion WHERE Id = :cv.Id LIMIT 1];
        List<ContentDocumentLink> cdlList = new List<ContentDocumentLink>{
            new ContentDocumentLink(
                LinkedEntityId = ioGenerateObj.Id, ContentDocumentId = cvList[0].ContentDocumentId, shareType = 'V'
            )
        };
        insert cdlList;
    }

    @isTest
    static void testGetTemplate() {
        List<EmailTemplate> templateList = [SELECT DeveloperName FROM EmailTemplate];
        
        Test.startTest();
        EmailTemplateController.initData initData = EmailTemplateController.getTemplate(null, templateList[0].DeveloperName);
        initData = EmailTemplateController.getTemplate(null, 'NotExistsEmailTemplate');
        Test.stopTest();
    }

    @isTest
    static void testSendEmailForApproval() {
        Estimate__c estimateObj = [SELECT Id FROM Estimate__c LIMIT 1];
        Billing__c billingObj = [SELECT Id FROM Billing__c LIMIT 1];
        IO__c ioObj = [SELECT Id FROM IO__c LIMIT 1];

        Test.startTest();
        EmailTemplateController.sendEmailForApproval(estimateObj.Id, 'gildong.hong@testdeveloper.com', 'emailadmin@testdeveloper.com', 'Estimate_Approval', '', 'Estimate', 'QuotationPDF', '[TEST]Email Subject','');
        EmailTemplateController.sendEmailForApproval(billingObj.Id, 'gildong.hong@testdeveloper.com,sysadmin@testdeveloper.com', 'emailadmin@testdeveloper.com,developer@testdeveloper.com', 'Billing_Approval', '', 'Billing', 'QuotationPDF', null,'GC_O_M');
        EmailTemplateController.sendEmailForApproval(ioObj.Id, 'gildong.hong@testdeveloper.com', '', 'IO_Approval', '', 'IO', 'QuotationPDF', null,'');
        Test.stopTest();
    }

    @isTest
    static void testSavePreviewPDF() {
        Estimate__c estimateObj = [SELECT Id FROM Estimate__c LIMIT 1];
        Billing__c billingObj = [SELECT Id FROM Billing__c LIMIT 1];
        IO__c ioObj = [SELECT Id FROM IO__c LIMIT 1];
        
        Test.startTest();
        EmailTemplateController.savePreviewPDF(estimateObj.Id, 'QuotationPDF', 'Estimate','');
        EmailTemplateController.savePreviewPDF(billingObj.Id, 'QuotationPDF', 'Billing','GC_O_M');
        EmailTemplateController.savePreviewPDF(ioObj.Id, 'IOPDF', 'IO','');
        Test.stopTest();
    }

    @isTest
    static void testFile() {
        Estimate__c estimateObj = [SELECT Id, Campaign__r.Client__c FROM Estimate__c LIMIT 1];
        Billing__c billingObj = [SELECT Id, BillingClient__c,Campaign__c, Campaign__r.RecordType.Name FROM Billing__c LIMIT 1];

        Test.startTest();
        EmailTemplateController.getPDFContent(estimateObj.Id,'GC_O_M');
        // EmailTemplateController.getPDFContent(billingObj.Id,'GC_O_M');
        EmailTemplateController.checkType(billingObj.Id);
        EmailTemplateController.fileWrapper wrapper = new EmailTemplateController.fileWrapper('fileId', 'fileName', 'base64Data', 'contentType', 1, 'contentDocumentId');
        EmailTemplateController.chkRecordTypeBilling(billingObj.Id);
        Map<String, Object> fileMapOfEstimate = EmailTemplateController.getFileList(estimateObj.Id, 'Estimate', false);
        Map<String, Object> fileMapOfBilling = EmailTemplateController.getFileList(billingObj.Id, 'Billing', true);
        //String fileIdOfEstimate = EmailTemplateController.getFileId(estimateObj.Id, 'Estimate');
        Test.stopTest();
    }

    @isTest
    static void testFile2() {
        IO__c ioObj = [SELECT Id, Vendor__c FROM IO__c LIMIT 1];
        List<ContentVersion> cvList = [SELECT Id, Title, ContentDocumentId FROM ContentVersion ORDER BY CreatedDate DESC];
        List<ContentVersion> cvList2 = [SELECT Id, Title, ContentDocumentId FROM ContentVersion ORDER BY CreatedDate DESC LIMIT 1];
        List<String> docId = new List<String>();
        for(ContentVersion cv : cvList){
            docId.add(cv.ContentDocumentId);
        }
        List<String> docId2 = new List<String>();
        for(ContentVersion cv : cvList2){
            docId2.add(cv.ContentDocumentId);
        }
        Test.startTest();
        
    
        EmailTemplateController.updateFileFields(docId, ioObj.Id, 'IO');
        EmailTemplateController.updateFileFields(docId2, ioObj.Id, 'IO');
        Map<String, Object> fileMapOfIO = EmailTemplateController.getFileList(ioObj.Id, 'IO', false);
        //String fileIdOfIO = EmailTemplateController.getFileId(ioObj.Id, 'IO');
        Map<String, Object> deleteFileMap = EmailTemplateController.deleteContents('', '');
        deleteFileMap = EmailTemplateController.deleteContents('', cvList[0].ContentDocumentId);
        Test.stopTest();
    }


    @isTest
    static void testEtc() {
        Estimate__c estimateObj = [SELECT Id FROM Estimate__c LIMIT 1];
        Billing__c billingObj = [SELECT Id FROM Billing__c LIMIT 1];
        IO__c ioObj = [SELECT Id FROM IO__c LIMIT 1];

        Test.startTest();
        String testUpdateEmailHistory_1 = EmailTemplateController.updateEmailHistory(estimateObj.Id);
        String testUpdateEmailHistory_2 = EmailTemplateController.updateEmailHistory(billingObj.Id);
        String testUpdateEmailHistory_3 = EmailTemplateController.updateIOEmailHistory(ioObj.Id);

        String testCheckSendEmail_1 = EmailTemplateController.chkSendEmail(estimateObj.Id);
        String testCheckSendEmail_2 = EmailTemplateController.chkSendEmail(billingObj.Id);

        String testUnLockRecords_2 = EmailTemplateController.unlockRecords(estimateObj.Id, 'Estimate');
        String testUnLockRecords_3 = EmailTemplateController.unlockRecords(billingObj.Id, 'Billing');
        String testUnLockRecords_4 = EmailTemplateController.unlockRecords('unknown', 'Billing');
        String testUnLockRecords_1 = EmailTemplateController.unlockRecords(ioObj.Id, 'IO');

        List<Object> recordList = EmailTemplateController.returnRecordList(List<Account>.class, new List<SObject>());
 
        Test.stopTest();
    }

}