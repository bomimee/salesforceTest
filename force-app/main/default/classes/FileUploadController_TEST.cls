@isTest
public with sharing class FileUploadController_TEST {
    @TestSetup
    static void makeData(){
        UTIL_TestDataFactory.setData();
    }

    @isTest
    static void testClientFile() {
        Client__c clientObj = [SELECT Id FROM Client__c LIMIT 1];

        ContentVersion cv = new ContentVersion(
            Title = '광고대행계약서',
            PathOnClient = '광고대행계약서.pdf',
            VersionData = Blob.valueOf('TEST CONTENT'),
            IsMajorVersion = true
        );
        insert cv;
        List<ContentVersion> cvList = [SELECT Id, Title, ContentDocumentId, From_RecordId_fileupload__c FROM ContentVersion WHERE Id = :cv.Id LIMIT 1];
        List<Map<String, String>> files = new List<Map<String, String>>();
        files.add(
            new Map<String, String>{
                'contentVersionId' => cvList[0].Id,
                'documentId' => cvList[0].ContentDocumentId,
                'name' => '광고대행계약서.pdf',
                'contentType' => 'PDF'
            }
        );

        Test.startTest();
        String resultOfSaveNewFiles = FileUploadController.saveNewFiles(files, clientObj.Id, null);
        CategoryFile__c categoryFileObj = [SELECT Id FROM CategoryFile__c LIMIT 1];
        String resultOfSaveDescription = FileUploadController.saveDescription(categoryFileObj.Id, 'add Description');
        String strAllFiled = FileUploadController.getAllFields('CategoryFile__c');
        FileUploadController.GetCategorysWrapper categoryWrap = FileUploadController.getCategorys(clientObj.Id);
        FileUploadController.fileWrapper tmpFileWrapper = new FileUploadController.fileWrapper(false, 0, 'category', 'icon', new List<FileUploadController.fileInfo>());
        Test.stopTest();
    }
    @isTest
    static void testVendorFile() {
        Vendor__c vendorObj = [SELECT Id FROM Vendor__c LIMIT 1];

        ContentVersion cv = new ContentVersion(
            Title = 'VendorFile',
            PathOnClient = 'VendorFile.pdf',
            VersionData = Blob.valueOf('TEST CONTENT'),
            IsMajorVersion = true
        );
        insert cv;
        List<ContentVersion> cvList = [SELECT Id, Title, ContentDocumentId, From_RecordId_fileupload__c FROM ContentVersion WHERE Id = :cv.Id LIMIT 1];
        List<Map<String, String>> files = new List<Map<String, String>>();
        files.add(
            new Map<String, String>{
                'contentVersionId' => cvList[0].Id,
                'documentId' => cvList[0].ContentDocumentId,
                'name' => 'VendorFile.pdf',
                'contentType' => 'PDF'
            }
        );

        Test.startTest();
        String resultOfSaveNewFiles = FileUploadController.saveNewFiles(files, vendorObj.Id, null);
        FileUploadController.GetCategorysWrapper categoryWrap = FileUploadController.getCategorys(vendorObj.Id);
        vendorObj.Expected_Transaction_Amount__c = 12000099;
        update vendorObj;
        categoryWrap = FileUploadController.getCategorys(vendorObj.Id);
        CategoryFile__c categoryFileObj = [SELECT Id FROM CategoryFile__c LIMIT 1];
        Map<String, Object> resultDelete = FileUploadController.deleteContent(categoryFileObj.Id, cvList[0].ContentDocumentId);
        Test.stopTest();
    }
}