/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 12-31-2024
 * @last modified by  : geonsang.park@sobetec.com
**/
@isTest
public with sharing class FileViwController_TEST {
    @TestSetup
    static void makeData(){
        UTIL_TestDataFactory.setData();
    }

    @isTest
    static void unitTest(){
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
        MediaPlan__c mediaPlan2 = UTIL_TestDataFactory.createMediaPlan('Outdoor', campaign.Id, client.Id, productCustom.Id, media.Id, mapping.Id);
        insert mediaPlan2;
        MediaPlan__c mergedMediaPlan = UTIL_TestDataFactory.createMediaPlanMerged('Outdoor', campaign.Id, client.Id, productCustom.Id, media.Id, mapping.Id);
        insert mergedMediaPlan;
        Estimate__c estimate = UTIL_TestDataFactory.createEstimate(campaign.Id);
        insert estimate;
        Estimate__c estimateWithPlans = UTIL_TestDataFactory.createEstimateWithPlans(campaign.Id, new List<Mediaplan__c>{mediaPlan,mergedMediaPlan});
        //insert estimateWithPlans;
        Order__c orderCustom = UTIL_TestDataFactory.createOrder(UserInfo.getUserId(), estimateWithPlans.Id);
        insert orderCustom;
        MediaPlanDetail__c mediaPlanDetail = UTIL_TestDataFactory.createMediaPlanDetail(mediaPlan.Id, orderCustom.Id, media.Id, vendor.Id, 'TV', campaign.Id, 'MINDSHARE');
        insert mediaPlanDetail;
        MediaPlanDetail__c mediaPlanDetail2 = UTIL_TestDataFactory.createMediaPlanDetail(mergedMediaPlan.Id, orderCustom.Id, media.Id, vendor.Id, 'TV', campaign.Id, 'MINDSHARE');
        insert mediaPlanDetail2;
        MediaPlanDetail__c mediaPlanDetail3 = UTIL_TestDataFactory.createMediaPlanDetail(mediaPlan2.Id, orderCustom.Id, media.Id, vendor.Id, 'TV', campaign.Id, 'MINDSHARE');
        insert mediaPlanDetail3;
        IO__c io = UTIL_TestDataFactory.createIO(client.Id, orderCustom.Id, productCustom.Id, vendor.Id, mediaPlanDetail.Id, campaign.Id);
        insert io;
        IO__c io2 = UTIL_TestDataFactory.createIO(client.Id, orderCustom.Id, productCustom.Id, vendor.Id, mediaPlanDetail2.Id, campaign.Id);
        insert io2;
        IO__c io3 = UTIL_TestDataFactory.createIO(client.Id, orderCustom.Id, productCustom.Id, vendor.Id, mediaPlanDetail3.Id, campaign.Id);
        insert io3;
        Order__c orderUpdate = UTIL_TestDataFactory.createOrderWithMediaPlanDetailAndIO(orderCustom.Id, mediaPlanDetail.Id, io.Id);
        update orderUpdate;
        MediaPlanDetail__c mediaPlanDetailUpdate = UTIL_TestDataFactory.createMediaPlanDetailWithIO(mediaPlanDetail.Id, io.Id);
        update mediaPlanDetailUpdate;
        Order__c orderUpdate2 = UTIL_TestDataFactory.createOrderWithMediaPlanDetailAndIO(orderCustom.Id, mediaPlanDetail2.Id, io2.Id);
        update orderUpdate2;
        Order__c orderUpdate3 = UTIL_TestDataFactory.createOrderWithMediaPlanDetailAndIO(orderCustom.Id, mediaPlanDetail3.Id, io3.Id);
        update orderUpdate3;
        MediaPlanDetail__c mediaPlanDetailUpdate2 = UTIL_TestDataFactory.createMediaPlanDetailWithIO(mediaPlanDetail2.Id, io2.Id);
        update mediaPlanDetailUpdate2;
        MediaPlanDetail__c mediaPlanDetailUpdate3 = UTIL_TestDataFactory.createMediaPlanDetailWithIO(mediaPlanDetail2.Id, io2.Id);
        update mediaPlanDetailUpdate3;
        Billing__c billingForSystem = UTIL_TestDataFactory.createBillingForSystem();
        insert billingForSystem;
        Billing__c BillingForSystemBilling = UTIL_TestDataFactory.createBillingForSystemBilling();
        insert BillingForSystemBilling;
        BillingDetail__c billingDetail = UTIL_TestDataFactory.createBillingDetail(billingForSystem.Id, mediaplan.Id, io.Id, mediaPlanDetail.Id, 'MINDSHARE');
        insert billingDetail;
        

        Billing__c billing = UTIL_TestDataFactory.createBilling(campaign.Id, client.Id, 10);
        billing.IsCanceled__c = true;
        insert billing;
        Billing__c billing2 = UTIL_TestDataFactory.createBilling(campaign.Id, client.Id, 10);
        billing.IsCanceled__c = true;
        insert billing2;
        List<Billing__c> bill = [SELECT Id FROM Billing__c];
        Set<String> billIds = new Set<String>();
        for(BIlling__c ids : bill){
            billIds.add(ids.Id);
        }
        List<BillingDetail__c> bdList = [SELECT id, name, MediaPlan__c, MediaPlan__r.Name, MediaPlanDetail__c, MediaPlanDetail__r.Name, IO__c, IO__r.Name, 
                                                MediaPlan__r.Estimate__c, MediaPlan__r.Estimate__r.Name, Billing__c, Billing__r.Name
                                         FROM  BillingDetail__c
                                         WHERE Billing__c IN :billIds];
        // BIlling Content
        ContentVersion billingCV = new ContentVersion(
            PathOnClient = 'TestDocument.txt',
            FirstPublishLocationId = bill[0].Id,
            VersionData = Blob.valueOf('aaaaaaaaaaaaaaaaaaaaa')
        );
        insert billingCV;
        ContentVersion billingCVList = [SELECT Id, Title, ContentDocumentId FROM ContentVersion WHERE Id = :billingCV.Id];
        ContentDocumentLink billingCDL = new ContentDocumentLink(
            LinkedEntityId = bill[1].Id,
            ContentDocumentId = billingCVList.ContentDocumentId
            );
        insert billingCDL;

        // IO Content
        ContentVersion ioCV = new ContentVersion(
            PathOnClient = 'TestDocument.txt',
            FirstPublishLocationId = bdList[0].IO__c,
            VersionData = Blob.valueOf('aaaaaaaaaaaaaaaaaaaaa')
        );
        insert ioCV;
        ContentVersion ioCVList = [SELECT Id, Title, ContentDocumentId FROM ContentVersion WHERE Id = :ioCV.Id];
        ContentDocumentLink ioCDL = new ContentDocumentLink(
            LinkedEntityId = bdList[1].IO__c,
            ContentDocumentId = ioCVList.ContentDocumentId
            );
        insert ioCDL;

        ContentVersion bdCV = new ContentVersion(
            PathOnClient = 'TestDocument.txt',
            FirstPublishLocationId = bdList[0].Id,
            VersionData = Blob.valueOf('aaaaaaaaaaaaaaaaaaaaa')
        );
        insert bdCV;
        ContentVersion bdCVList = [SELECT Id, Title, ContentDocumentId FROM ContentVersion WHERE Id = :bdCV.Id];
        ContentDocumentLink bdCDL = new ContentDocumentLink(
            LinkedEntityId = bdList[1].Id,
            ContentDocumentId = bdCVList.ContentDocumentId
            );
        insert bdCDL;

        ContentVersion mpCV = new ContentVersion(
            PathOnClient = 'TestDocument.txt',
            FirstPublishLocationId = bdList[0].MediaPlan__c,
            VersionData = Blob.valueOf('aaaaaaaaaaaaaaaaaaaaa')
        );
        insert mpCV;
        ContentVersion mpCVList = [SELECT Id, Title, ContentDocumentId FROM ContentVersion WHERE Id = :mpCV.Id];
        ContentDocumentLink mpCDL = new ContentDocumentLink(
            LinkedEntityId = bdList[1].MediaPlan__c,
            ContentDocumentId = mpCVList.ContentDocumentId
            );
        insert mpCDL;
        
        Test.startTest();        
        FileViewController.getRecord(bill[0].Id);
        Test.stopTest();
    }
}