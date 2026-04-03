/**
 * @description       :
 * @author            : GeonSang.Park@sobetec.com
 * @group             :
 * @last modified on  : 10-24-2024
 * @last modified by  : Geonsang.Park@UserSettingsUnder.SFDoc
**/
@isTest
public with sharing class BillingPDFController_TEST {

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
        List<Contact> contacUser = UTIL_TestDataFactory.createNumOfContacts(1);
        insert contacUser;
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
        Billing__c billing = UTIL_TestDataFactory.createBilling(campaign.Id, client.Id, 10);
        billing.BillingClient__c = client.Id;
        billing.ForCurrency__c = true;
        billing.PDF_Field1__c = 'PDF_Field1__c';
        billing.PDF_Field2__c = 'PDF_Field1__c';
        billing.PDF_Field3__c = 'PDF_Field1__c';
        billing.PDF_Field4__c = 'PDF_Field1__c';
        billing.PDF_Field5__c = 'PDF_Field1__c';
        billing.PDF_Field6__c = 'PDF_Field1__c';
        billing.PDF_Field7__c = 'PDF_Field1__c';
        billing.PDF_Field8__c = 'PDF_Field1__c';
        billing.PDF_Field_Value1__c = 'PDF_Field_Value1__c';
        billing.PDF_Field_Value2__c = 'PDF_Field_Value1__c';
        billing.PDF_Field_Value3__c = 'PDF_Field_Value1__c';
        billing.PDF_Field_Value4__c = 'PDF_Field_Value1__c';
        billing.PDF_Field_Value5__c = 'PDF_Field_Value1__c';
        billing.PDF_Field_Value6__c = 'PDF_Field_Value1__c';
        billing.PDF_Field_Value7__c = 'PDF_Field_Value1__c';
        billing.PDF_Field_Value8__c = 'PDF_Field_Value1__c';
        insert billing;

        BillingDetail__c billingDetail = UTIL_TestDataFactory.createBillingDetail(billing.Id, mediaplan.Id, io.Id, mediaPlanDetail.Id, 'MINDSHARE');
        BillingDetail__c billingDetail2 = UTIL_TestDataFactory.createBillingDetail(billing.Id, mediaplan.Id, io.Id, mediaPlanDetail.Id, 'MINDSHARE');
        insert billingDetail;
        insert billingDetail2;
        billingDetail2.Credit_Note__c = true;
        billingDetail2.Credit_Note_Tax__c = true;
        update billingDetail2;

        BillingPDFController.getInit(billing.Id);
        // List<String> selectedFields = client.BillingSelectedFields__c.split(',');
        String selectedField = 'Media_Name__c,Vendor_Name__c,ACN__c,Period__c';
        System.debug(selectedField);
        BillingPDFController.updateSelectedFields(selectedField, billing.Id);
        BillingPDFController.getAgencyOptions(billing.Id);
        BillingPDFController.getFieldsOptionByRec(billing.Id);
        BillingPDFController.isLVMHCheck(billing.Id);
        BillingPDFController.fetchLVMHProductOptions();
        BillingPDFController.getContactOptionByRec(billing.Id);
        BillingPDFController.updateSelectedContacts(contacUser[0].Id,billing.Id);
        BillingPDFController.updateInvoiceType(billing.Id,'GC_O_M');
        Pagereference pageRef = Page.Billing_PDF;
        Test.setCurrentPage(pageRef);
        pageRef.getParameters().put('Id', String.valueOf(billing.Id));
        // Invoice Type GC_O_M
        pageRef.getParameters().put('Type', 'GC_O_M');
        ApexPages.StandardController sc = new ApexPages.StandardController(billing);
        BillingPDFController testBillingPDF = new BillingPDFController(sc);
        BillingPDFController testBillingPDF2 = new BillingPDFController();

        billing.PDF_Field1__c = 'Client Contact';
        billing.PDF_Field2__c = 'Client Contact';
        billing.PDF_Field3__c = 'Client Contact';
        billing.PDF_Field4__c = 'Client Contact';
        billing.PDF_Field5__c = 'Client Contact';
        billing.PDF_Field6__c = 'Client Contact';
        billing.PDF_Field7__c = 'Client Contact';
        billing.PDF_Field8__c = 'Client Contact';
        update billing;
        // Invoice Type GC_O_T
        ApexPages.StandardController sc2 = new ApexPages.StandardController(billing);
        pageRef.getParameters().put('Type', 'GC_O_T');
        BillingPDFController testBillingPDF3 = new BillingPDFController(sc2);

        // Invoice Type AC_O_M
        ApexPages.StandardController sc3 = new ApexPages.StandardController(billing);
        pageRef.getParameters().put('Type', 'AC_O_M');
        BillingPDFController testBillingPDF4 = new BillingPDFController(sc3);

        // Invoice Type AC_O_T
        ApexPages.StandardController sc4 = new ApexPages.StandardController(billing);
        pageRef.getParameters().put('Type', 'AC_O_T');
        BillingPDFController testBillingPDF5 = new BillingPDFController(sc4);

        // Invoice Type GC_AC_M
        ApexPages.StandardController sc5 = new ApexPages.StandardController(billing);
        pageRef.getParameters().put('Type', 'GC_AC_M');
        BillingPDFController testBillingPDF6 = new BillingPDFController(sc5);

        // Invoice Type GC_M_AC_T
        ApexPages.StandardController sc6 = new ApexPages.StandardController(billing);
        pageRef.getParameters().put('Type', 'GC_M_AC_T');
        BillingPDFController testBillingPDF7 = new BillingPDFController(sc6);
        
        // Invoice Type G_GC_O_M        
        ApexPages.StandardController sc7 = new ApexPages.StandardController(billing);
        pageRef.getParameters().put('Type', 'G_GC_O_M');
        BillingPDFController testBillingPDF8 = new BillingPDFController(sc7);

        // Invoice Type G_GC_O_T                
        ApexPages.StandardController sc8 = new ApexPages.StandardController(billing);
        pageRef.getParameters().put('Type', 'G_GC_O_T');
        BillingPDFController testBillingPDF9 = new BillingPDFController(sc8);

        // Invoice Type G_AC_O_M        
        ApexPages.StandardController sc9 = new ApexPages.StandardController(billing);
        pageRef.getParameters().put('Type', 'G_AC_O_M');
        BillingPDFController testBillingPDF10 = new BillingPDFController(sc9);

        // Invoice Type G_AC_O_T
        ApexPages.StandardController sc10 = new ApexPages.StandardController(billing);
        pageRef.getParameters().put('Type', 'G_AC_O_T');
        BillingPDFController testBillingPDF11 = new BillingPDFController(sc10);

        // Invoice Type G_GC_AC_M
        ApexPages.StandardController sc11 = new ApexPages.StandardController(billing);
        pageRef.getParameters().put('Type', 'G_GC_AC_M');
        BillingPDFController testBillingPDF12 = new BillingPDFController(sc11);

        // Invoice Type CN_O_M
        ApexPages.StandardController sc12 = new ApexPages.StandardController(billing);
        pageRef.getParameters().put('Type', 'CN_O_M');
        BillingPDFController testBillingPDF13 = new BillingPDFController(sc12);

        // Invoice Type CN_O_T
        ApexPages.StandardController sc13 = new ApexPages.StandardController(billing);
        pageRef.getParameters().put('Type', 'CN_O_T');
        BillingPDFController testBillingPDF14 = new BillingPDFController(sc13);

        // Invoice Type G_CN_O_M
        ApexPages.StandardController sc14 = new ApexPages.StandardController(billing);
        pageRef.getParameters().put('Type', 'G_CN_O_M');
        BillingPDFController testBillingPDF15 = new BillingPDFController(sc14);

        // Invoice Type G_CN_O_T
        ApexPages.StandardController sc15 = new ApexPages.StandardController(billing);
        pageRef.getParameters().put('Type', 'G_CN_O_T');
        BillingPDFController testBillingPDF16 = new BillingPDFController(sc15);

        // Invoice Type GC_T_AC_T
        ApexPages.StandardController sc16 = new ApexPages.StandardController(billing);
        pageRef.getParameters().put('Type', 'GC_T_AC_T');
        BillingPDFController testBillingPDF17 = new BillingPDFController(sc16);
        
        Test.stopTest();


    }

}