@isTest
public with sharing class MediaPlanTriggerHandler_TEST {
    @TestSetup
    static void makeData(){
        // TriggerSetting__c setting = new TriggerSetting__c();
        // setting.SetupOwnerId = UserInfo.getUserId();
        // setting.IsActive__c = false;
        // insert setting;
        Currency__c CurrencyCustom = UTIL_TestDataFactory.createCurrency();
        insert CurrencyCustom;
        Agency__c agency = UTIL_TestDataFactory.createAgency();
        insert agency;
        Vendor__c vendor = UTIL_TestDataFactory.createVendor(false);
        insert vendor;
        Media__c media = UTIL_TestDataFactory.createMedia('Outdoor');
        insert media;
        MediaVendorMapping__c mapping = UTIL_TestDataFactory.createMediaVendorMapping(media.Id, vendor.Id);
        insert mapping;
        Client__c client = UTIL_TestDataFactory.createClient(agency.Id);
        insert client;
        Product__c productCustom = UTIL_TestDataFactory.createProduct(client.Id);
        insert productCustom;
        
        Campaign__c campaign = UTIL_TestDataFactory.createCampaign('Campaign', client.Id, productCustom.Id, CurrencyCustom.Id);
        insert campaign;
        MediaType__c mediaType = UTIL_TestDataFactory.createMediaType('Outdoor', 'Traditional', 6);
        mediaType.IsActive__c = true;
        mediaType.MediaTypeCode__c = 'OD-M';
        mediaType.noMdfCreate__c = false;
        insert mediaType;
        // setting.IsActive__c = true;
        // update setting;
        //SELECT Id, DeveloperName FROM Group WHERE DeveloperName =: recordId AND Type='Queue'
        MediaPlan__c mediaPlan = UTIL_TestDataFactory.createMediaPlan('Outdoor', campaign.Id, client.Id, productCustom.Id, media.Id, mapping.Id);
        mediaPlan.NewMediaTypeId__c = mediaType.Id;
        insert mediaPlan;
        Map<String,Object> dmlfield = new Map<String,Object>();
        dmlfield.put('Name','MdPlan');
        dmlfield.put('DeveloperName', (String)mediaPlan.Id);
        dmlfield.put('Type', (String)'Queue');
        UpdateStatusWithoutSharingClass.dmlInsert('Group',dmlfield);  

         // 2. Approval Process 시작 요청
        Approval.ProcessSubmitRequest req = new Approval.ProcessSubmitRequest();
        req.setProcessDefinitionNameOrId('OrderRequestReStart');
        req.setObjectId(mediaPlan.Id);
        req.setComments('Submitting for approval');
        req.setNextApproverIds(new List<Id>{UserInfo.getUserId()});
        Approval.ProcessResult result = Approval.process(req);
        List<ProcessInstanceWorkitem> workItem = [
            SELECT Id, ProcessInstanceId, OriginalActorId, ActorId, ElapsedTimeInDays, 
            ElapsedTimeInHours, ElapsedTimeInMinutes, 
            CreatedDate, CreatedById, SystemModstamp 
            FROM ProcessInstanceWorkitem 
            WHERE ProcessInstanceId = :result.getInstanceId()
        ];
        System.debug(workItem +' :: workItem');
        Approval.ProcessWorkitemRequest workitemReq = new Approval.ProcessWorkitemRequest();
        workitemReq.setComments('Approving in test');
        workitemReq.setAction('Approve');
        workitemReq.setWorkitemId(workItem[0].Id);
        Approval.ProcessResult workitemResult = Approval.process(workitemReq);

    }

    @isTest
    static void test1() {
        TriggerSetting__c setting = new TriggerSetting__c();
        setting.SetupOwnerId = UserInfo.getUserId();
        setting.IsActive__c = true;
        insert setting;
        List<Campaign__c> campaign = [SELECT Id FROM Campaign__c LIMIT 1];
        LIst<Client__c> client = [SELECT Id FROM Client__c LIMIT 1];
        LIst<Product__c> productCustom = [SELECT Id FROM Product__c LIMIT 1];
        LIst<Media__c> media = [SELECT Id FROM Media__c LIMIT 1];
        List<MediaVendorMapping__c> mapping = [SELECT Id FROM MediaVendorMapping__c LIMIT 1];
        MediaPlan__c mediaPlan = UTIL_TestDataFactory.createMediaPlan('Outdoor', campaign[0].Id, client[0].Id, productCustom[0].Id, media[0].Id, mapping[0].Id);
        insert mediaPlan;


        List<MediaPlan__c> MediaPlanList = [SELECT Id FROM MediaPlan__c LIMIT 1 ];
        
        Test.startTest();
        ApexErrorLogger LOGGER = new ApexErrorLogger();
        MediaPlanList[0].IsApproval__c = 'true';
        update MediaPlanList;
        MediaPlanList[0].OrderRequestCan__c = 'BuyerApprovalInProgress';
        update MediaPlanList;
        MediaPlanList[0].OrderRequestNotiStatus__c = 'ApprovedBuyerSendAlert';
        update MediaPlanList;
        delete mediaPlan;
        Test.stopTest();
    }
}