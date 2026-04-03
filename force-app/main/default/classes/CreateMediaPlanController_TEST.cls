@isTest
public with sharing class CreateMediaPlanController_TEST {
    @TestSetup
    static void makeData(){
        UTIL_TestDataFactory.setData();
    }

    @isTest
    static void getMediaSubtypeWithMediaTypeTest(){
        MediaType__c result = [SELECT Id FROM MediaType__c LIMIT 1];
        
        Test.StartTest();
        CreateMediaPlanController.getMediaSubtypeWithMediaType(result.Id);
        Test.StopTest();
    }

    @isTest
    static void getCampaignInfoTest(){
        Campaign__c result = [SELECT Id FROM Campaign__c LIMIT 1];
        
        Test.StartTest();
        CreateMediaPlanController.getCampaignInfo(result.Id);
        CreateMediaPlanController.getCampaignInfo('');
        Test.StopTest();
    }

    @isTest
    static void getAllMediaTypesTest(){
        Test.StartTest();
        CreateMediaPlanController.getAllMediaTypes();
        Test.StopTest();
    }

    @isTest
    static void getPicklistTest(){
        Test.StartTest();
        CreateMediaPlanController.getPicklist('MediaPlan__c', 'ACType__c');
        Test.StopTest();
    }
    
    @isTest
    static void getMediaTypeWithNotStandardIOTest(){
        Test.StartTest();
        CreateMediaPlanController.getMediaTypeWithNotStandardIO();
        Test.StopTest();
    }

    @isTest
    static void fetchFieldsWithLayoutTest(){
        Test.StartTest();
        CreateMediaPlanController.fetchFieldsWithLayout('MediaPlan__c', 'Standard');
        CreateMediaPlanController.fetchFieldsWithLayout('MediaPlan__c', 'All');
        Test.StopTest();
    }

    @isTest
    static void newMediaPlanTest(){
        Client__c client = [SELECT Id, Name FROM Client__c LIMIT 1];
        MediaType__c mediaType = [SELECT Id, Name FROM MediaType__c WHERE Name = 'Fee (unrelated to media type)' LIMIT 1];
        MediaSubtype__c mediaSubtype = [SELECT Id, Name FROM MediaSubtype__c WHERE MediaType__c = :mediaType.Id LIMIT 1];
        MediaPlan__c obj = new MediaPlan__c();
        obj.Client__c = client.Id;
        obj.NewMediaTypeId__c = mediaType.Id;
        obj.NewMediaType__c = mediaType.Name;
        obj.MediaSubtype__c = mediaSubtype.Id;
        obj.MediaType__c = mediaType.Name;
        obj.StartDate__c = System.today();
        obj.EndDate__c = System.today();
        
        Test.StartTest();
        CreateMediaPlanController.newMediaPlan(obj);
        
        mediaType = [SELECT Id, Name FROM MediaType__c WHERE Name = 'Search' LIMIT 1];
        mediaSubtype = [SELECT Id, Name FROM MediaSubtype__c WHERE MediaType__c = :mediaType.Id LIMIT 1];
        MediaPlan__c obj2 = new MediaPlan__c();
        obj2.Client__c = client.Id;
        obj2.NewMediaTypeId__c = mediaType.Id;
        obj2.NewMediaType__c = mediaType.Name;
        obj2.MediaSubtype__c = mediaSubtype.Id;
        obj2.MediaType__c = mediaType.Name;
        obj2.StartDate__c = System.today();
        obj2.EndDate__c = System.today();
        
        CreateMediaPlanController.newMediaPlan(obj2);

        mediaType = [SELECT Id, Name FROM MediaType__c WHERE Name = 'Content and Production' LIMIT 1];
        mediaSubtype = [SELECT Id, Name FROM MediaSubtype__c WHERE MediaType__c = :mediaType.Id LIMIT 1];
        MediaPlan__c obj3 = new MediaPlan__c();
        obj3.Client__c = client.Id;
        obj3.NewMediaTypeId__c = mediaType.Id;
        obj3.NewMediaType__c = mediaType.Name;
        obj3.MediaSubtype__c = mediaSubtype.Id;
        obj3.MediaType__c = mediaType.Name;
        obj3.StartDate__c = System.today();
        obj3.EndDate__c = System.today();
        
        CreateMediaPlanController.newMediaPlan(obj3);
        Test.StopTest();
    }
}