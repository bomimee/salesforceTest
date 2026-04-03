/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 03-25-2024
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   03-25-2024   geonsang.park@sobetec.com   Initial Version
**/
@isTest
public with sharing class ClientApprovalController_TEST {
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

      
       
        /// Estimate
        InboundEmailHistory__c IEH = new InboundEmailHistory__c(Estimate__c=estimate.Id, Send_Date__c=system.today());
        insert IEH;
        Pagereference pageRef = Page.ClientEstimateApproval;
        Test.setCurrentPage(pageRef);
        pageRef.getParameters().put('recId', String.valueOf(estimate.Id));
        pageRef.getParameters().put('targetObj', 'Estimate');
        pageRef.getParameters().put('logo', '');
        pageRef.getParameters().put('IEH', IEH.Id);
        // ApexPages.StandardController sc = new ApexPages.StandardController(estimate);
        // ClientApprovalController ClientApprovalTest = new ClientApprovalController(sc);
        ClientApprovalController ClientApprovalTest = new ClientApprovalController();
        ClientApprovalTest.checkHistory();
        ClientApprovalTest.saveApproveRec();
        IEH.HasReceived__c = false;
        update IEH;
        ClientApprovalTest.saveRejectRec();

        /// IO
        InboundEmailHistory__c IEHIOG = new InboundEmailHistory__c(IO_Generate__c=ioGenerateObj.Id, Send_Date__c=system.today());
        insert IEHIOG;
        Pagereference pageRefIO = Page.ClientEstimateApproval;
        Test.setCurrentPage(pageRefIO);
        pageRefIO.getParameters().put('recId', String.valueOf(ioGenerateObj.Id));
        pageRefIO.getParameters().put('targetObj', 'IO');
        pageRefIO.getParameters().put('logo', '');
        pageRefIO.getParameters().put('IEH', IEHIOG.Id);
        ClientApprovalController ClientApprovalTest2 = new ClientApprovalController();
        ClientApprovalTest2.checkHistory();        
        ClientApprovalTest2.saveApproveRec();
        IEHIOG.HasReceived__c = false;
        update IEHIOG;
        ClientApprovalTest2.saveRejectRec();


         /// Billing
         InboundEmailHistory__c IEHBill = new InboundEmailHistory__c(Billing__c=billing.Id, Send_Date__c=system.today());
         insert IEHBill;
         Pagereference pageRefBill = Page.ClientEstimateApproval;
         Test.setCurrentPage(pageRefBill);
         pageRefBill.getParameters().put('recId', String.valueOf(billing.Id));
         pageRefBill.getParameters().put('targetObj', 'Billing');
         pageRefBill.getParameters().put('logo', '');
         pageRefBill.getParameters().put('IEH', IEHBill.Id);
         ClientApprovalController ClientApprovalTest3 = new ClientApprovalController();
         ClientApprovalTest3.checkHistory();
         ClientApprovalTest3.saveApproveRec();
         IEHBill.HasReceived__c = false;
         update IEHBill;
         ClientApprovalTest3.saveRejectRec();
 

        Test.stopTest();
        
    }
}