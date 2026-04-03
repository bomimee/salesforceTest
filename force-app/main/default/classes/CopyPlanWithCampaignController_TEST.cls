/**
 * @description       : 
 * @author            : JangJunHee
 * @group             : 
 * @last modified on  : 02-27-2026
 * @last modified by  : JangJunHee
**/
@isTest
public with sharing class CopyPlanWithCampaignController_TEST {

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

    @IsTest
    static void test_getMediaPlanList_success() {
        // Given
        List<Campaign__c> campaign = [
            SELECT Id, Name
            FROM Campaign__c
        ];

        // When
        Test.startTest();
        CopyPlanWithCampaignController.getMediaPlanList(campaign[0].Id);
        CopyPlanWithCampaignController.searchCampaignName(campaign[0].Name, campaign[0].Id);
        CopyPlanWithCampaignController.searchCampaignName('', campaign[0].Id);

        new CopyPlanWithCampaignController.resultWrapper();
        Test.stopTest();
    }

    // @IsTest
    // static void test_searchCampaignName_null_or_empty_filters_owner() {
    //     // OwnerId = 현재 유저만 조회하는 분기 검증
    //     // Given
    //     Map<String, Id> ids = createTestData(UserInfo.getUserId());

    //     // When (campaignName이 null인 경우)
    //     Test.startTest();
    //     CopyPlanWithCampaignController.ResultWrapper rwNull =
    //         CopyPlanWithCampaignController.searchCampaignName(null);
    //     Test.stopTest();

    //     // When (campaignName이 ''인 경우)
    //     Test.startTest();
    //     CopyPlanWithCampaignController.ResultWrapper rwEmpty =
    //         CopyPlanWithCampaignController.searchCampaignName('');
    //     Test.stopTest();
    // }

    // @IsTest
    // static void test_searchCampaignName_like_query() {
    //     // Given
    //     createTestData(UserInfo.getUserId());

    //     // When
    //     Test.startTest();
    //     CopyPlanWithCampaignController.ResultWrapper rw =
    //         CopyPlanWithCampaignController.searchCampaignName('Alpha');
    //     Test.stopTest();
    // }

    // @IsTest
    // static void test_saveSelectedCampaign_currently_noop_success() {
    //     // 현재 메서드는 내부 로직이 주석이라 예외 없이 성공(true) 반환하는지만 확인
    //     // Given
    //     Map<String, Id> ids = createTestData(UserInfo.getUserId());

    //     // recordId는 현재 사용되지 않으니 더미로 아무거나 넣되 null은 피함
    //     String dummyRecordId = (String) ids.get('c1');
    //     String campaignId = (String) ids.get('c2');

    //     // When
    //     Test.startTest();
    //     CopyPlanWithCampaignController.ResultWrapper rw =
    //         CopyPlanWithCampaignController.saveSelectedCampaign(dummyRecordId, campaignId);
    //     Test.stopTest();

    // }
}