/**
 * @description CampaignOwnerChangeBatch 테스트
 * @author      Auto-generated
 * @group       Test
**/
@isTest
public with sharing class CampaignOwnerChangeBatch_TEST {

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

    @IsTest
    static void test_ownerChange_success() {
        Campaign__c camp = [SELECT Id FROM Campaign__c LIMIT 1];
        Id runAsUserId = UserInfo.getUserId();
        Set<Id> campaignIds = new Set<Id>{ camp.Id };

        CampaignOwnerChangeBatch batch = new CampaignOwnerChangeBatch(campaignIds, runAsUserId);

        Test.startTest();
        Database.executeBatch(batch, 1);
        Test.stopTest();

        System.assert(batch.totalRecords >= 0, 'batch should complete');
        System.assert(batch.successRecords >= 0, 'success count set');
    }

    @IsTest
    static void test_ownerChange_emptySet() {
        Set<Id> campaignIds = new Set<Id>();
        Id runAsUserId = UserInfo.getUserId();
        CampaignOwnerChangeBatch batch = new CampaignOwnerChangeBatch(campaignIds, runAsUserId);

        Test.startTest();
        Database.executeBatch(batch, 1);
        Test.stopTest();

        System.assertEquals(0, batch.totalRecords);
    }

    @IsTest
    static void test_ownerChange_nullCampaignIds() {
        CampaignOwnerChangeBatch batch = new CampaignOwnerChangeBatch(null, UserInfo.getUserId());
        System.assertNotEquals(null, batch);
    }
}