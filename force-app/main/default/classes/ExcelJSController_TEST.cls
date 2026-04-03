/**
 * @description       : 
 * @author            : Geonsang.Park@UserSettingsUnder.SFDoc
 * @group             : 
 * @last modified on  : 05-29-2024
 * @last modified by  : geonsang.park@sobetec.com
**/
@isTest
public with sharing class ExcelJSController_TEST {
    @TestSetup
    static void makeData(){
        UTIL_TestDataFactory.setData();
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
        MediaType__c mt = [SELECT Id, Name FROM MediaType__c LIMIT 1];
        ExcelJSController.getObjectData('MediaType',campaign.Id, null);
        ExcelJSController.getObjectData('Media',campaign.Id,new List<SObject>{mt});
        ExcelJSController.getObjectData('MediaVendor',campaign.Id, new List<SObject>{media});
        ExcelJSController.getObjectData('AgencyCommission',campaign.Id,null);
        ExcelJSController.getObjectData('MediaCommission',campaign.Id,null);
        ExcelJSController.getObjectData('Subtype',campaign.Id,new List<SObject>{mt});
        ExcelJSController.getCampaignData(campaign.Id);
        Test.stopTest();
    }
}