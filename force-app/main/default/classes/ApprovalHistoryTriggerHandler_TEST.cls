@isTest
public without sharing class ApprovalHistoryTriggerHandler_TEST {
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
        setting.IsActive__c = true;
        update setting;
    }

    @isTest
    static void test1() {
        
        
        List<MediaPlan__c> MediaPlanList = [SELECT Id FROM MediaPlan__c LIMIT 1 ];
        MediaPlan__c mediaPlan = MediaPlanList[0];
        Test.startTest();
        ApexErrorLogger LOGGER = new ApexErrorLogger();
        ApprovalHistory__c history = new ApprovalHistory__c();
        history.MediaPlan__c = mediaPlan.Id;
        history.Status__c = 'Approved';
        insert history;
        update history;
        delete history;
        System.debug(history + ' :: history');
        Test.stopTest();
    }
}