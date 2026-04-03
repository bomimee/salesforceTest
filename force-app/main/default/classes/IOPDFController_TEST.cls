/**
 * @description       :
 * @author            : GeonSang.Park@sobetec.com
 * @group             :
 * @last modified on  : 11-07-2023
 * @last modified by  : GeonSang.Park@sobetec.com
**/
@isTest
public with sharing class IOPDFController_TEST {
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

        IOPDFController.getInit(io.Id);

        List<String> selectedField = 'FM_ClientName__c,FM_ProductName__c,FM_Category__c,FM_CampaignName__c,FM_MediaName__c,FM_Product__c,FM_ActualCost__c,FM_BillingInputType__c,FM_Period__c'.split(',');

        IOPDFController.updateSelectedFields(io.Id, selectedField);
        IOPDFController.getFieldsOptionByRec(io.Id);
        IOPDFController.decimalAmountToString(100000);
        Pagereference pageRef = Page.IOPDF;
        Test.setCurrentPage(pageRef);
        pageRef.getParameters().put('Ids', String.valueOf(io.Id));
        ApexPages.StandardController sc = new ApexPages.StandardController(io);
        IOPDFController testBillingPDF = new IOPDFController(sc);

        IOInfoController.getIoInfoByIoId(io.Id);

        Test.stopTest();
    }

}