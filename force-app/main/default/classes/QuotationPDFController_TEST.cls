/**
 * @description       :
 * @author            : GeonSang.Park@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 06-27-2024
 * @last modified by  : geonsang.park@sobetec.com
**/
@isTest
public with sharing class QuotationPDFController_TEST {

    @TestSetup
    static void setUp(){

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

        Estimate__c est = [SELECT Id, Status__c, SelectedFields__c, Campaign__r.Client__c, PDF_Logo__c, Agency__c, ForCurrency__c, pageLayout__c FROM Estimate__c LIMIT 1];
        est.pageLayout__c = true;
        est.Agency__c = 'MINDSHARE';
        est.PDF_Field1__c = 'PDF_Field1__c';
        est.PDF_Field2__c = 'PDF_Field1__c';
        est.PDF_Field3__c = 'PDF_Field1__c';
        est.PDF_Field4__c = 'PDF_Field1__c';
        est.PDF_Field5__c = 'PDF_Field1__c';
        est.PDF_Field6__c = 'PDF_Field1__c';
        est.PDF_Field7__c = 'PDF_Field1__c';
        est.PDF_Field8__c = 'PDF_Field1__c';
        est.PDF_Field_Value1__c = 'PDF_Field_Value1__c';
        est.PDF_Field_Value2__c = 'PDF_Field_Value1__c';
        est.PDF_Field_Value3__c = 'PDF_Field_Value1__c';
        est.PDF_Field_Value4__c = 'PDF_Field_Value1__c';
        est.PDF_Field_Value5__c = 'PDF_Field_Value1__c';
        est.PDF_Field_Value6__c = 'PDF_Field_Value1__c';
        est.PDF_Field_Value7__c = 'PDF_Field_Value1__c';
        est.PDF_Field_Value8__c = 'PDF_Field_Value1__c';
        update est;

        QuotationPDFController.getInit(est.Id);

        MediaPlan__c plan = [
            SELECT Id, Estimate__c, name
            FROM MediaPlan__c
            LIMIT 1
        ];

        plan.Estimate__c = est.Id;

        update plan;

        new QuotationPDFController.planWrapper();
        new QuotationPDFController.planWrapper(plan,'2000000','');
        new QuotationPDFController.planWrapper(plan,'2000000','2000000','');
        new QuotationPDFController.planWrapper(plan,'2000000','200000','2000000','2000000','');
        new QuotationPDFController.fieldWrapper();
        new QuotationPDFController.fieldWrapper('label','value');

        List<QuotationPDFController.planWrapper> planList = new List<QuotationPDFController.planWrapper>();

        new QuotationPDFController.PDFDataWrapper(planList,'clientName','clientAddress','poNumber','contactName','2023-10-11','1000000');
        new QuotationPDFController.PDFDataWrapper(planList,'clientName','clientAddress','poNumber','contactName','2023-10-11','1000000','PDFLogo');
        new QuotationPDFController.PDFDataWrapper(planList,'clientName','clientAddress','poNumber','contactName','2023-10-11','1000000','PDFLogo','campaignName');

        List<String> selectedFields = est.SelectedFields__c.split(',');

        QuotationPDFController.getAgencyOptions();
        QuotationPDFController.updatePDFLogoData(est.Agency__c, est.Id);
        QuotationPDFController.updateCurrencySetup(est.Id,false);
        QuotationPDFController.updatePageLayoutSetup(est.Id,false);
        QuotationPDFController.getPiklistValues(est.Id);
        QuotationPDFController.updateSelectedFields(selectedFields,est.Id);
        QuotationPDFController.getSortValues(est.Id);
        QuotationPDFController.setPDFData(est.Id);
        QuotationPDFController.getContactOptionByRec(est.Id);
        QuotationPDFController.updateSelectedContacts('',est.Id);
        QuotationPDFController.updateSortFields(selectedFields,est.Id);

        Pagereference pageRef = Page.QuotationPDF;
        Test.setCurrentPage(pageRef);
        pageRef.getParameters().put('Id', String.valueOf(est.Id));
        ApexPages.StandardController sc = new ApexPages.StandardController(est);
        QuotationPDFController testQuote = new QuotationPDFController(sc);

        QuotationPDFController.isLVMHCheck(est.Id);
        QuotationPDFController.fetchLVMHProductOptions();
        QuotationPDFController.updateToLVMH(est.Id, 'LVMH', 'Address');

        QuotationPDFController.updateTitleSetup(est.Id, 'TEST-TEST');
        QuotationPDFController con = new QuotationPDFController();

        est.PDF_Field1__c = 'Client Contact';
        est.PDF_Field2__c = 'Client Contact';
        est.PDF_Field3__c = 'Client Contact';
        est.PDF_Field4__c = 'Client Contact';
        est.PDF_Field5__c = 'Client Contact';
        est.PDF_Field6__c = 'Client Contact';
        est.PDF_Field7__c = 'Client Contact';
        est.PDF_Field8__c = 'Client Contact';
        update est;
        ApexPages.StandardController sc2 = new ApexPages.StandardController(est);
        QuotationPDFController testQuote2 = new QuotationPDFController(sc2);
        Test.stopTest();
    }
}