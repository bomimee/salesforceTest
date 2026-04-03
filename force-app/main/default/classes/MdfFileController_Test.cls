/**
 * @description       : 
 * @author            : GeonSang.Park@sobetec.com
 * @group             : 
 * @last modified on  : 11-01-2023
 * @last modified by  : GeonSang.Park@sobetec.com
**/
@isTest
public with sharing class MdfFileController_Test {
    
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
        System.debug(mediaPlan.NewMediaType__c);
        Estimate__c estimate = UTIL_TestDataFactory.createEstimate(campaign.Id);
        insert estimate;
        Estimate__c estimateWithPlans = UTIL_TestDataFactory.createEstimateWithPlans(campaign.Id, new List<Mediaplan__c>{mediaPlan});
        //insert estimateWithPlans;
        Order__c orderCustom = UTIL_TestDataFactory.createOrder(UserInfo.getUserId(), estimateWithPlans.Id);
        insert orderCustom;
        System.debug(mediaPlan.Id);
        MediaPlanDetail__c mediaPlanDetail = UTIL_TestDataFactory.createMediaPlanDetail(mediaPlan.Id, orderCustom.Id, media.Id, vendor.Id, 'TV', campaign.Id, 'MINDSHARE');
        insert mediaPlanDetail;
        System.debug(mediaPlanDetail.MediaPlan__r.NewMediaType__c);
        System.debug(mediaPlanDetail);
        IO__c io = UTIL_TestDataFactory.createIO(client.Id, orderCustom.Id, productCustom.Id, vendor.Id, mediaPlanDetail.Id, campaign.Id);
        insert io;
        Order__c orderUpdate = UTIL_TestDataFactory.createOrderWithMediaPlanDetailAndIO(orderCustom.Id, mediaPlanDetail.Id, io.Id);
        update orderUpdate;
        MediaPlanDetail__c mediaPlanDetailUpdate = UTIL_TestDataFactory.createMediaPlanDetailWithIO(mediaPlanDetail.Id, io.Id);
        update mediaPlanDetailUpdate;
        Billing__c billingForSystem = UTIL_TestDataFactory.createBillingForSystem();
        insert billingForSystem;        
        BillingDetail__c billingDetail = UTIL_TestDataFactory.createBillingDetail(billingForSystem.Id, mediaplan.Id, io.Id, mediaPlanDetail.Id, 'ESSENCEMEDIACOM');        
        insert billingDetail;
        
        
        System.debug('billingDetail:::'+billingDetail);
        
        BillingDetail__c billingDetail2 = UTIL_TestDataFactory.createBillingDetail(billingForSystem.Id, mediaplan.Id, io.Id, mediaPlanDetail.Id, 'ESSENCEMEDIACOM');
        billingDetail2.BillingType__c = 'Accrual';
        
        insert billingDetail2;        
        
        BillingDetail__c billingDetail3 = UTIL_TestDataFactory.createBillingDetail(billingForSystem.Id, mediaplan.Id, io.Id, mediaPlanDetail.Id, 'ESSENCEMEDIACOM');
        billingDetail3.BillingType__c = 'Prebill';
        
        insert billingDetail3;        
        
        
        Pagereference pageRef = Page.MdfFilePage;
        Test.setCurrentPage(pageRef);
        pageRef.getParameters().put('idsStr', String.valueOf(billingDetail.Id));
        pageRef.getParameters().put('seaDisplayType', 'Sending');
        pageRef.getParameters().put('agencyId', 'ESSENCEMEDIACOM');        
        MdfFileController mdf = new MdfFileController();
        mdf.exec();
        
        Test.stopTest();
    }

}