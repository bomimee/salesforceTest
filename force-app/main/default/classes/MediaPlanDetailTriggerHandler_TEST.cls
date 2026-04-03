@isTest
public with sharing class MediaPlanDetailTriggerHandler_TEST {
    
   
    @TestSetup
    static void makeData(){
        TriggerSetting__c setting = new TriggerSetting__c();
        setting.SetupOwnerId = UserInfo.getUserId();
        setting.IsActive__c = false;
        insert setting;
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
        MediaPlan__c mediaPlan = UTIL_TestDataFactory.createMediaPlan('Outdoor', campaign.Id, client.Id, productCustom.Id, media.Id, mapping.Id);
        insert mediaPlan;
        update setting;
        Estimate__c estimateWithPlans = UTIL_TestDataFactory.createEstimateWithPlans(campaign.Id, new List<Mediaplan__c>{mediaPlan});
        //insert estimateWithPlans;
        Order__c orderCustom = UTIL_TestDataFactory.createOrder(UserInfo.getUserId(), estimateWithPlans.Id);
        insert orderCustom;
        setting.IsActive__c = true;
        update setting;
    }

    @isTest
    static void test1() {
        List<MediaPlan__c> mediaPlan = [SELECT Id FROM MediaPlan__c LIMIT 1];
        List<Order__c> order = [SELECT Id FROM Order__c LIMIT 1];
        List<Media__c> media = [SELECT Id FROM Media__c LIMIT 1];
        List<Vendor__c> vendor = [SELECT Id FROM Vendor__c LIMIT 1];
        List<Campaign__c> campaign = [SELECT Id FROM Campaign__c LIMIT 1];
        MediaPlanDetail__c mediaPlanDetail = UTIL_TestDataFactory.createMediaPlanDetail(mediaPlan[0].Id, order[0].Id, media[0].Id, vendor[0].Id, 'TV', campaign[0].Id, 'MINDSHARE');
        
        Test.startTest();
        insert mediaPlanDetail;
        update mediaPlanDetail;
        delete mediaPlanDetail;
        
        Test.stopTest();
    }
}