/**
 * @description CustomLookupController 테스트
 * @author      Auto-generated
 * @group       Test
**/
@isTest
public with sharing class CustomLookupController_TEST {

    @TestSetup
    static void makeData() {
        TriggerSetting__c setting = new TriggerSetting__c();
        setting.SetupOwnerId = UserInfo.getUserId();
        setting.IsActive__c = false;
        insert setting;

        Currency__c currencyCustom = UTIL_TestDataFactory.createCurrency();
        insert currencyCustom;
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

        Campaign__c campaign = UTIL_TestDataFactory.createCampaign('Campaign', client.Id, productCustom.Id, currencyCustom.Id);
        insert campaign;
        MediaPlan__c mediaPlan = UTIL_TestDataFactory.createMediaPlan('Outdoor', campaign.Id, client.Id, productCustom.Id, media.Id, mapping.Id);
        insert mediaPlan;

        Estimate__c estimateWithPlans = UTIL_TestDataFactory.createEstimateWithPlans(campaign.Id, new List<MediaPlan__c>{ mediaPlan });
        Order__c orderCustom = UTIL_TestDataFactory.createOrder(UserInfo.getUserId(), estimateWithPlans.Id);
        insert orderCustom;

        setting.IsActive__c = true;
        update setting;

        MediaPlanDetail__c mediaPlanDetail = UTIL_TestDataFactory.createMediaPlanDetail(mediaPlan.Id, orderCustom.Id, media.Id, vendor.Id, 'TV', campaign.Id, 'MINDSHARE');
        insert mediaPlanDetail;
        IO__c io = UTIL_TestDataFactory.createIO(client.Id, orderCustom.Id, productCustom.Id, vendor.Id, mediaPlanDetail.Id, campaign.Id);
        insert io;

        Order__c orderUpdate = UTIL_TestDataFactory.createOrderWithMediaPlanDetailAndIO(orderCustom.Id, mediaPlanDetail.Id, io.Id);
        update orderUpdate;
        MediaPlanDetail__c mediaPlanDetailUpdate = UTIL_TestDataFactory.createMediaPlanDetailWithIO(mediaPlanDetail.Id, io.Id);
        update mediaPlanDetailUpdate;

        Billing__c actualBilling = UTIL_TestDataFactory.createBilling(campaign.Id, client.Id, 10);
        insert actualBilling;
        BillingDetail__c billingDetail = UTIL_TestDataFactory.createBillingDetail(actualBilling.Id, mediaPlan.Id, io.Id, mediaPlanDetail.Id, 'MINDSHARE');
        insert billingDetail;
    }

    // ----- searchUsers -----
    @IsTest
    static void test_searchUsers_blankReturnsEmpty() {
        Test.startTest();
        List<User> result = CustomLookupController.searchUsers('');
        Test.stopTest();
        System.assertEquals(0, result.size(), 'blank keyword should return empty list');
    }

    @IsTest
    static void test_searchUsers_nullReturnsEmpty() {
        Test.startTest();
        List<User> result = CustomLookupController.searchUsers(null);
        Test.stopTest();
        System.assertEquals(0, result.size(), 'null keyword should return empty list');
    }

    @IsTest
    static void test_searchUsers_validKeywordReturnsUsers() {
        User runAsUser = [SELECT Id, Name, Email FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
        String keyword = runAsUser.Name.substring(0, 1);
        Test.startTest();
        List<User> result = CustomLookupController.searchUsers(keyword);
        Test.stopTest();
        System.assertNotEquals(null, result, 'result should not be null');
        System.assert(result.size() <= 20, 'should return at most 20 users');
    }

    @IsTest
    static void test_searchUsers_sqlInjectionSafe() {
        Test.startTest();
        List<User> result = CustomLookupController.searchUsers('test\' OR \'1\'=\'1');
        Test.stopTest();
        System.assertNotEquals(null, result, 'should not throw on special chars');
    }

    // ----- updateOwner -----
    @IsTest
    static void test_updateOwner_success() {
        Campaign__c camp = [SELECT Id FROM Campaign__c LIMIT 1];
        Id runAsUserId = UserInfo.getUserId();

        Test.startTest();
        Map<String, String> result = CustomLookupController.updateOwner(
            new List<String>{ camp.Id },
            String.valueOf(runAsUserId)
        );
        Test.stopTest();

        System.assertEquals('success', result.get('status'), 'status should be success');
        System.assertEquals('Owner Change Success', result.get('message'), 'message should match');
    }

    @IsTest
    static void test_updateOwner_emptyList() {
        Id runAsUserId = UserInfo.getUserId();
        Test.startTest();
        Map<String, String> result = CustomLookupController.updateOwner(new List<String>(), String.valueOf(runAsUserId));
        Test.stopTest();
        System.assertEquals('success', result.get('status'), 'empty list should still run batch');
    }

    // ----- getUnifiedTable -----
    @IsTest
    static void test_getUnifiedTable_success() {
        Campaign__c camp = [SELECT Id, Name FROM Campaign__c LIMIT 1];
        List<Map<String, Object>> records = new List<Map<String, Object>>{
            new Map<String, Object>{
                'campaignId' => camp.Id,
                'campaignName' => camp.Name
            }
        };

        Test.startTest();
        List<CustomLookupController.Campaign> result = CustomLookupController.getUnifiedTable(records);
        Test.stopTest();

        System.assertNotEquals(null, result, 'result should not be null');
        System.assertEquals(1, result.size(), 'should return 1 campaign');
        System.assertEquals(camp.Id, result[0].Id, 'campaign id should match');
        System.assertEquals(camp.Name, result[0].Name, 'campaign name should match');
        System.assertNotEquals(null, result[0].MediaPlans, 'MediaPlans should be initialized');
    }

    @IsTest
    static void test_getUnifiedTable_emptyRecords() {
        List<Map<String, Object>> records = new List<Map<String, Object>>();

        Test.startTest();
        List<CustomLookupController.Campaign> result = CustomLookupController.getUnifiedTable(records);
        Test.stopTest();

        System.assertNotEquals(null, result, 'result should not be null');
        System.assertEquals(0, result.size(), 'should return empty list');
    }

    // ----- getMediaPlan, getMediaPlanDetail, getIo, getEstimate, getBilling, getBillingDetail, getOrder -----
    @IsTest
    static void test_queryMethods_coverage() {
        Campaign__c camp = [SELECT Id FROM Campaign__c LIMIT 1];
        Set<Id> campaignIds = new Set<Id>{ camp.Id };

        List<MediaPlan__c> mpList = CustomLookupController.getMediaPlan(campaignIds);
        System.assertNotEquals(null, mpList);
        System.assert(mpList.size() >= 1);

        List<MediaPlan__c> mpList2 = CustomLookupController.getMediaPlan(campaignIds, 'Id, Name, Campaign__c');
        System.assertNotEquals(null, mpList2);

        List<MediaPlanDetail__c> mpdList = CustomLookupController.getMediaPlanDetail(campaignIds);
        System.assertNotEquals(null, mpdList);

        List<MediaPlanDetail__c> mpdList2 = CustomLookupController.getMediaPlanDetail(campaignIds, 'Id, Name, MediaPlan__c');
        System.assertNotEquals(null, mpdList2);

        List<IO__c> ioList = CustomLookupController.getIo(campaignIds);
        System.assertNotEquals(null, ioList);

        List<IO__c> ioList2 = CustomLookupController.getIo(campaignIds, 'Id, Name');
        System.assertNotEquals(null, ioList2);

        List<Estimate__c> estList = CustomLookupController.getEstimate(campaignIds);
        System.assertNotEquals(null, estList);

        List<Estimate__c> estList2 = CustomLookupController.getEstimate(campaignIds, 'Id, Name');
        System.assertNotEquals(null, estList2);

        List<Billing__c> bilList = CustomLookupController.getBilling(campaignIds);
        System.assertNotEquals(null, bilList);

        List<Billing__c> bilList2 = CustomLookupController.getBilling(campaignIds, 'Id, Name');
        System.assertNotEquals(null, bilList2);

        List<BillingDetail__c> bdList = CustomLookupController.getBillingDetail(campaignIds);
        System.assertNotEquals(null, bdList);

        List<BillingDetail__c> bdList2 = CustomLookupController.getBillingDetail(campaignIds, 'Id, Name, Billing__c');
        System.assertNotEquals(null, bdList2);

        List<Order__c> orderList = CustomLookupController.getOrder(campaignIds);
        System.assertNotEquals(null, orderList);

        List<Order__c> orderList2 = CustomLookupController.getOrder(campaignIds, 'Id, Name');
        System.assertNotEquals(null, orderList2);
    }

    // ----- inner class Result -----
    @IsTest
    static void test_Result_innerClass() {
        CustomLookupController.Result r = new CustomLookupController.Result();
        r.Id = 'testId';
        r.Name = 'testName';
        System.assertEquals('testId', r.Id);
        System.assertEquals('testName', r.Name);
    }
}