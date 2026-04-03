/**
 * @description       :
 * @author            : GeonSang.Park@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 04-24-2024
 * @last modified by  : geonsang.park@sobetec.com
**/
@isTest
public with sharing class MdfController_TEST {

    @TestSetup
    static void makeData(){

    }

    @isTest
    static void unitTest(){
        Test.startTest();
        Agency__c agency = UTIL_TestDataFactory.createAgency();
        insert agency;
        Client__c client = UTIL_TestDataFactory.createClient(agency.Id);
        insert client;
        Product__c productCustom = UTIL_TestDataFactory.createProduct(client.Id);
        insert productCustom;
        Currency__c CurrencyCustom = UTIL_TestDataFactory.createCurrency();
        insert CurrencyCustom;
        Media__c media = UTIL_TestDataFactory.createMedia('Outdoor');
        insert media;
        Vendor__c vendor = UTIL_TestDataFactory.createVendor(false);
        insert vendor;
        MediaVendorMapping__c mapping = UTIL_TestDataFactory.createMediaVendorMapping(media.Id, vendor.Id);
        insert mapping;
        Campaign__c campaign = UTIL_TestDataFactory.createCampaign('Campaign', client.Id, productCustom.Id, CurrencyCustom.Id);
        insert campaign;
        MediaPlan__c mediaPlan = UTIL_TestDataFactory.createMediaPlan('Outdoor', campaign.Id, client.Id, productCustom.Id, media.Id, mapping.Id);
        insert mediaPlan;
        Estimate__c estimate = UTIL_TestDataFactory.createEstimate(campaign.Id);
        insert estimate;
        Estimate__c estimateWithPlans = UTIL_TestDataFactory.createEstimateWithPlans(campaign.Id, new List<Mediaplan__c>{mediaPlan});
        //insert estimateWithPlans;
        Order__c orderCustom = UTIL_TestDataFactory.createOrder(UserInfo.getUserId(), estimateWithPlans.Id);
        insert orderCustom;
        MediaPlanDetail__c mediaPlanDetail = UTIL_TestDataFactory.createMediaPlanDetail(mediaPlan.Id, orderCustom.Id, media.Id, vendor.Id, 'TV', campaign.Id, 'MINDSHARE');
        insert mediaPlanDetail;
        IO__c io = UTIL_TestDataFactory.createIO(client.Id, orderCustom.Id, productCustom.Id, vendor.Id, mediaPlanDetail.Id, campaign.Id);
        insert io;
        Order__c orderUpdate = UTIL_TestDataFactory.createOrderWithMediaPlanDetailAndIO(orderCustom.Id, mediaPlanDetail.Id, io.Id);
        update orderUpdate;
        MediaPlanDetail__c mediaPlanDetailUpdate = UTIL_TestDataFactory.createMediaPlanDetailWithIO(mediaPlanDetail.Id, io.Id);
        update mediaPlanDetailUpdate;
        Billing__c billingForSystem = UTIL_TestDataFactory.createBillingForSystem();
        insert billingForSystem;
        BillingDetail__c billingDetail = UTIL_TestDataFactory.createBillingDetail(billingForSystem.Id, mediaplan.Id, io.Id, mediaPlanDetail.Id, 'MINDSHARE');
        insert billingDetail;
        BillingDetail__c billingDetail2 = UTIL_TestDataFactory.createBillingDetail(billingForSystem.Id, mediaplan.Id, io.Id, mediaPlanDetail.Id, 'MINDSHARE');
        insert billingDetail2;

        MdfController.getMDF(productCustom.Id, client.Id, campaign.Name, estimate.Id, agency.Name, '2023-10-01', 'MP-2023090961', 'Accrual', 'Sending', 'Actualized', 'Billed', 'B-0000000001', 'BD-0000000001', 'All', 'true','Media_Name__c desc, Status__c asc');
        MdfController.getMDF(productCustom.Id, client.Id, campaign.Name, estimate.Id, agency.Name, '2023-10-01', 'MP-2023090961', 'Accrual', 'Sending', 'Under Approval', 'Billed', 'B-0000000001', 'BD-0000000001', 'All', 'true','');
        MdfController.getMDF(productCustom.Id, client.Id, campaign.Name, estimate.Id, agency.Name, '2023-10-01', 'MP-2023090961', 'Accrual', 'Sending', 'Client Approval', 'Billed', 'B-0000000001', 'BD-0000000001', 'All', 'true','');
        MdfController.getMDF(productCustom.Id, client.Id, campaign.Name, estimate.Id, agency.Name, '2023-10-01', 'MP-2023090961', 'Accrual', 'Sending', 'Finance Approval', 'Billed', 'B-0000000001', 'BD-0000000001', 'All', 'true','');
        MdfController.getMDF(productCustom.Id, client.Id, campaign.Name, estimate.Id, agency.Name, '2023-10-01', 'MP-2023090961', 'Accrual', 'Sending', 'Billing Accepted', 'Billed', 'B-0000000001', 'BD-0000000001', 'All', 'true','');
        MdfController.getMDF(productCustom.Id, client.Id, campaign.Name, estimate.Id, agency.Name, '2023-10-01', 'MP-2023090961', 'Accrual', 'Sending', 'Cancelled', 'Billed', 'B-0000000001', 'BD-0000000001', 'All', 'true','');
        MdfController.getMDF(productCustom.Id, client.Id, campaign.Name, estimate.Id, agency.Name, '2023-10-01', 'MP-2023090961', 'Accrual', 'All', 'All', 'All', 'B-0000000001', 'BD-0000000001', 'All', 'true','');
        MdfController.getMDF(productCustom.Id, client.Id, campaign.Name, estimate.Id, agency.Name, '2023-10-01', 'MP-2023090961', 'Billing', 'Sending', 'Actualized', 'Billed', 'B-0000000001', 'BD-0000000001', 'All', 'true','');
        MdfController.getMDF(productCustom.Id, client.Id, campaign.Name, estimate.Id, agency.Name, '2023-10-01', 'MP-2023090961', 'Billing', 'Sending', 'Under Approval', 'Unbilled', 'B-0000000001', 'BD-0000000001', 'All', 'true','');
        MdfController.getMDF(productCustom.Id, client.Id, campaign.Name, estimate.Id, agency.Name, '2023-10-01', 'MP-2023090961', 'Billing', 'ReGenerate', 'Under Approval', 'Unbilled', 'B-0000000001', 'BD-0000000001', 'All', 'true','');
        MdfController.getMDF(productCustom.Id, client.Id, campaign.Name, estimate.Id, agency.Name, '2023-10-01', 'MP-2023090961', 'Prebill', 'ReGenerate', 'Client Approval', 'All', 'B-0000000001', 'BD-0000000001', 'All', 'true','');
        MdfController.getMDF(productCustom.Id, client.Id, campaign.Name, estimate.Id, agency.Name, '2023-10-01', 'MP-2023090961', 'All', 'All', 'Actualized', 'All', '', '', 'All', 'true','');
        MdfController.getMDF(productCustom.Id, client.Id, campaign.Name, estimate.Id, agency.Name, '2023-10-01', 'MP-2023090961', 'All', 'All', 'Under Approval', 'All', '', '', 'All', 'true','');
        MdfController.getMDF(productCustom.Id, client.Id, campaign.Name, estimate.Id, agency.Name, '2023-10-01', 'MP-2023090961', 'All', 'All', 'Client Approval', 'All', '', '', 'All', 'true','');
        MdfController.getMDF(productCustom.Id, client.Id, campaign.Name, estimate.Id, agency.Name, '2023-10-01', 'MP-2023090961', 'All', 'All', 'Finance Approval', 'All', '', '', 'All', 'true','');
        MdfController.getMDF(productCustom.Id, client.Id, campaign.Name, estimate.Id, agency.Name, '2023-10-01', 'MP-2023090961', 'All', 'All', 'Billing Accepted', 'All', '', '', 'All', 'true','');
        MdfController.getSortList();
        MdfController.generateCheck(billingDetail.Id+'_'+billingDetail2.Id);

        Test.stopTest();
    }

}