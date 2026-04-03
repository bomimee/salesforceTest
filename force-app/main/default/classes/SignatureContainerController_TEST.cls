@isTest
private class SignatureContainerController_TEST {
    public static String PIType_Offer;
    public static String PIType_Contract;
    @testSetup 
    static void setup() {
      
    }
    
    @isTest
    static void unitTestCase01() {
        Employee__c emp = new Employee__c(Name='Test User');
        insert emp;
        
        String KEY_LOCATION_URL = 'Test';   
        SignatureContainerController.saveSignatureNew(KEY_LOCATION_URL, emp.id);
      
        
        Blob pdfContent = blob.valueOf('Unit.Test');
        ContentVersion PIContentVersion = new ContentVersion();
        PIContentVersion.Title = 'Signature';
        PIContentVersion.PathOnClient =  'test).pdf';
        PIContentVersion.VersionData = pdfContent;
        PIContentVersion.From_RecordId_fileupload__c = emp.Id;
        PIContentVersion.origin = 'H';
        insert PIContentVersion;
        ContentVersion getDocIdVersion = [SELECT Id, Title, ContentDocumentId 
                                          FROM ContentVersion WHERE Id = :PIContentVersion.Id LIMIT 1];
        
        ContentDocumentLink contentlink = new ContentDocumentLink();
        contentlink.LinkedEntityId = emp.Id;
        contentlink.contentdocumentid = getDocIdVersion.contentdocumentid;
        contentlink.ShareType = 'V';
        insert contentlink;

        SignatureContainerController.getSignature(emp.Id);
        SignatureContainerController.deleteSignFile(emp.Id);
    }
    
}