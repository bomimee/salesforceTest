/**
 * @description       : 
 * @author            : GeonSang.Park@sobetec.com
 * @group             : 
 * @last modified on  : 10-17-2024
 * @last modified by  : geonsang.park@sobetec.com
**/
@isTest
public with sharing class FeeBillingPDFController_TEST {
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
        billing.ForCurrency__c = true;
        insert billing;
        
        BillingDetail__c billingDetail = UTIL_TestDataFactory.createBillingDetail(billing.Id, mediaplan.Id, io.Id, mediaPlanDetail.Id, 'MINDSHARE');
        insert billingDetail;

        BillingDetail__c billingDetail2 = UTIL_TestDataFactory.createBillingDetail(billing.Id, mediaplan.Id, io.Id, mediaPlanDetail.Id, 'MINDSHARE');
        insert billingDetail2;
        billingDetail2.Credit_Note__c = true;
        billingDetail2.Credit_Note_Tax__c = true;
        update billingDetail2;

        FeeBillingPDFController.getInit(billing.Id);
        String selectedField = 'Media_Name__c,Vendor_Name__c,ACN__c,Period__c';
        // List<String> selectedFields = client.BillingSelectedFields__c.split(',');
        // String selectedField = 'MediaType__c,Media_Name__c,Vendor_Name__c,ACN__c,Period__c';
        // System.debug(selectedField);
        // FeeBillingPDFController.updateSelectedFields(selectedField, billing.Id);
        // FeeBillingPDFController.getAgencyOptions(billing.Id);
        // FeeBillingPDFController.getFieldsOptionByRec(billing.Id);

        Pagereference pageRef = Page.FeeBilling_PDF;
        Test.setCurrentPage(pageRef);
        pageRef.getParameters().put('Id', String.valueOf(billing.Id));

        billing.PDF_Field1__c = 'Client Contact';
        billing.PDF_Field2__c = 'Client Contact';
        billing.PDF_Field3__c = 'Client Contact';
        billing.PDF_Field4__c = 'Client Contact';
        billing.PDF_Field5__c = 'Client Contact';
        billing.PDF_Field6__c = 'Client Contact';
        billing.PDF_Field7__c = 'Client Contact';
        billing.PDF_Field8__c = 'Client Contact';
        update billing;

        ApexPages.StandardController sc = new ApexPages.StandardController(billing);
        FeeBillingPDFController testBillingPDF = new FeeBillingPDFController(sc);
        FeeBillingPDFController testBillingPDF2 = new FeeBillingPDFController();

        ApexPages.StandardController sc3 = new ApexPages.StandardController(billing);
        pageRef.getParameters().put('Type', 'AC_O_M');
        FeeBillingPDFController testBillingPDF4 = new FeeBillingPDFController(sc3);

        ApexPages.StandardController sc4 = new ApexPages.StandardController(billing);
        pageRef.getParameters().put('Type', 'AC_O_T');
        FeeBillingPDFController testBillingPDF5 = new FeeBillingPDFController(sc4);

        // Invoice Type G_AC_O_M        
        ApexPages.StandardController sc9 = new ApexPages.StandardController(billing);
        pageRef.getParameters().put('Type', 'G_AC_O_M');
        FeeBillingPDFController testBillingPDF10 = new FeeBillingPDFController(sc9);

        // Invoice Type G_AC_O_T
        ApexPages.StandardController sc10 = new ApexPages.StandardController(billing);
        pageRef.getParameters().put('Type', 'G_AC_O_T');
        FeeBillingPDFController testBillingPDF11 = new FeeBillingPDFController(sc10);

        Test.stopTest();
    }

}