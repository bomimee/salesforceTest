@isTest
public with sharing class IOFinishController_TEST {
    @TestSetup
    static void makeData(){
        //UTIL_TestDataFactory.setData();
    }
    @IsTest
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
        io.Status__c = CommonConstants.IO_STATUS_UNDER_APPROVAL;
        insert io;
        IO_Generate__c ioGenerateObj = new IO_Generate__c(Master_File_Attach__c = true);
        insert ioGenerateObj;
        io.IO_Generate__c = ioGenerateObj.Id;
        update io;
        Order__c orderUpdate = UTIL_TestDataFactory.createOrderWithMediaPlanDetailAndIO(orderCustom.Id, mediaPlanDetail.Id, io.Id);
        update orderUpdate;
        MediaPlanDetail__c mediaPlanDetailUpdate = UTIL_TestDataFactory.createMediaPlanDetailWithIO(mediaPlanDetail.Id, io.Id);
        update mediaPlanDetailUpdate;
        Billing__c billingForSystem = UTIL_TestDataFactory.createBillingForSystem();
        insert billingForSystem;
        Billing__c BillingForSystemBilling = UTIL_TestDataFactory.createBillingForSystemBilling();
        insert BillingForSystemBilling;
        BillingDetail__c billingDetail = UTIL_TestDataFactory.createBillingDetail(billingForSystem.Id, mediaplan.Id, io.Id, mediaPlanDetail.Id, 'MINDSHARE');
        insert billingDetail;
        
        Billing__c billing = UTIL_TestDataFactory.createBilling(campaign.Id, client.Id, 10);
        insert billing;
        BillingDetail__c billingDetail2 = UTIL_TestDataFactory.createBillingDetail(billing.Id, mediaplan.Id, io.Id, mediaPlanDetail.Id, 'MINDSHARE');
        insert billingDetail2;

        Billing__c billing2 = UTIL_TestDataFactory.createBilling(campaign.Id, client.Id, 10);
        billing2.Status__c = 'Manager Approval';
        insert billing2;
        BillingDetail__c billingDetail3 = UTIL_TestDataFactory.createBillingDetail(billing2.Id, mediaplan.Id, io.Id, mediaPlanDetail.Id, 'MINDSHARE');
        insert billingDetail3;
            
        List<Map<String, String>> fileMap = UTIL_TestDataFactory.createFiles(campaign.Id);

        IOFinishController.multiFinish(new List<IO__c>{io});

        IO_Generate__c IOG = UTIL_TestDataFactory.createIOGenerate(vendor.Id);
        insert IOG;
        IO__c io2 = UTIL_TestDataFactory.createIO(client.Id, orderCustom.Id, productCustom.Id, vendor.Id, mediaPlanDetail.Id, campaign.Id);
        io2.Status__c = CommonConstants.IO_STATUS_UNDER_APPROVAL;
        io2.IO_Generate__c = IOG.Id;
        insert io2;
        IOFinishController.multiRejected(new List<IO__c>{io2});
        IOFinishController.getRelatedIOList(ioGenerateObj.Id);

        new MediaPlanWrapper.MediaPlanForOrderWrapper();
        new MediaPlanWrapper.MediaPlanDetailForOrderWrapper();
        
        Test.stopTest();
        
    }
}