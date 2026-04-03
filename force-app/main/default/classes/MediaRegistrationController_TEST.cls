/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 11-13-2024
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   03-07-2024   geonsang.park@sobetec.com   Initial Version
**/
@istest
public with sharing class MediaRegistrationController_TEST {

    @TestSetup
    static void makeData(){
        UTIL_TestDataFactory.setData();
    }
    
    // @isTest
    // static void unitTest(){
    //     Test.startTest();
    //     User user = UTIL_TestDataFactory.createTestUser('Planner Profile');
    //     MediaType__c mediaType = UTIL_TestDataFactory.createMediaType('Outdoor', 'Trditional', 100);
    //     insert mediaType;
    //     Agency__c agency = UTIL_TestDataFactory.createAgency();
    //     insert agency;
    //     Client__c client = UTIL_TestDataFactory.createClient(agency.Id);
    //     insert client;
    //     Product__c productCustom = UTIL_TestDataFactory.createProduct(client.Id);
    //     insert productCustom;
    //     Currency__c CurrencyCustom = UTIL_TestDataFactory.createCurrency();
    //     insert CurrencyCustom;
    //     Media__c media = UTIL_TestDataFactory.createMedia('Outdoor');
    //     insert media;
    //     Vendor__c vendor = UTIL_TestDataFactory.createVendor(false);
    //     insert vendor;
    //     Media__c media2 = UTIL_TestDataFactory.createMedia('Outdoor');
    //     insert media2;
    //     Vendor__c vendor2 = UTIL_TestDataFactory.createVendor(false);
    //     insert vendor2;
    //     MediaVendorMapping__c mvm = UTIL_TestDataFactory.createMediaVendorMapping(media.Id, vendor.Id);        
    //     insert mvm;
    //     MediaVendorMapping__c mvm2 = UTIL_TestDataFactory.createMediaVendorMapping(media2.Id, vendor2.Id);        
    //     insert mvm2;
    //     List<MediaVendorMapping__c> mvmList = [SELECT Id FROM MediaVendorMapping__c];
    //     System.debug('MediaVendorMapping__c:::' + mvmList);
    //     MediaRegistration__c mr = new MediaRegistration__c();
    //     MediaRegistrationController.createMediaRegistration(user.Name, user.Id,'ESSENCEMEDIACOM', Date.valueOf('2024-03-01'), Date.valueOf('2024-03-01'), 'registration', 'register', 'FINANCE', Date.valueOf('2024-03-01'), 'KAKAO', 'Social Biddable', 'SM-M', vendor.Id, 'MOL041', media.Id, 'HKTV', '5', 'test');
    //     MediaRegistrationController.createMediaRegistration(user.Name, user.Id,'ESSENCEMEDIACOM', Date.valueOf('2024-03-01'), Date.valueOf('2024-03-01'), 'modify', 'reject', 'FINANCE', Date.valueOf('2024-03-01'), 'KAKAO', 'Social Biddable', 'SM-M', vendor.Id, 'MOL041', media.Id, 'HKTV', '5', 'test');
    //     MediaRegistrationController.getCallbackCode(media.Id, 'Media');
    //     System.debug('MediaVendorMapping__c:::' + mvmList);
    //     MediaRegistrationController.getCallbackCode(mediaType.Id, 'MediaTypeCode');
    //     System.debug('MediaVendorMapping__c:::' + mvmList);
    //     MediaRegistrationController.getCallbackCode(mvm.Id, 'VendorCode');
    //     System.debug('MediaVendorMapping__c:::' + mvmList);
    //     MediaRegistrationController.getAgencyOptions();
    //     MediaRegistrationController.getMediaRegistration(mr.Id);
    //     MediaRegistrationController.updateMediaRegistration('register', 'KAKAO', 'Social Biddable', 'SM-M', vendor.Id, 'MOL041', media.Id, 'HKTV','5','mrRemark','modifyMediaName', mr.Id);

    //     Test.stopTest();
    // }
    
    @isTest
    static void unitTest2(){
        Test.startTest();
        User user = UTIL_TestDataFactory.createTestUser('Planner Profile');
        MediaType__c mediaType = UTIL_TestDataFactory.createMediaType('Outdoor', 'Traditional', 100);
        insert mediaType;
        Agency__c agency = UTIL_TestDataFactory.createAgency();
        insert agency;
        Client__c client = UTIL_TestDataFactory.createClient(agency.Id);
        insert client;
        Product__c productCustom = UTIL_TestDataFactory.createProduct(client.Id);
        insert productCustom;
        Currency__c CurrencyCustom = UTIL_TestDataFactory.createCurrency();
        insert CurrencyCustom;
        Media__c media = UTIL_TestDataFactory.createMedia('Outdoor');
        media.Media_Type_Code__c = mediaType.Id;
        insert media;
        Vendor__c vendor = UTIL_TestDataFactory.createVendor(false);        
        insert vendor;
        Media__c media2 = UTIL_TestDataFactory.createMedia('Outdoor');
        media2.Media_Type_Code__c = mediaType.Id;
        insert media2;
        System.debug(media);
        System.debug(media2);
        Vendor__c vendor2 = UTIL_TestDataFactory.createVendor(false);
        insert vendor2;
        MediaCode__c mc = new MediaCode__c(Name='BADUKTVTEST');
        insert mc;
        MediaVendorMapping__c mvm = UTIL_TestDataFactory.createMediaVendorMapping(media.Id, vendor.Id);
        mvm.MediaTypeCode__c = 'CATV-M';
        
        insert mvm;
        MediaVendorMapping__c mvm2 = UTIL_TestDataFactory.createMediaVendorMapping(media2.Id, vendor2.Id);
        mvm2.MediaTypeCode__c = 'CATV-M';
        
        insert mvm2;
        List<MediaVendorMapping__c> mvmList = [SELECT Id,Media__r.Media_Type_Code__c, MediaTypeCode__c FROM MediaVendorMapping__c];
        System.debug('MediaVendorMapping__c:::' + mvmList);
        MediaRegistrationController.createMediaRegistration(user.Name, user.Id,'ESSENCEMEDIACOM', Date.valueOf('2024-03-01'), Date.valueOf('2024-03-01'), 'registration', 'register', 'FINANCE', Date.valueOf('2024-03-01'), 'KAKAO', 'Social Biddable', 'SM-M', vendor.Id, 'MOL041', media.Id, 'HKTV', '5', 'test',true);
        MediaRegistration__c mr = [select id from MediaRegistration__c];
        System.debug(mr);
        MediaRegistrationController.createMediaRegistration(user.Name, user.Id,'ESSENCEMEDIACOM', Date.valueOf('2024-03-01'), Date.valueOf('2024-03-01'), 'modify', 'reject', 'FINANCE', Date.valueOf('2024-03-01'), 'KAKAO', 'Social Biddable', 'SM-M', vendor.Id, 'MOL041', media.Id, 'HKTV', '5', 'test',true);
        MediaRegistrationController.getCallbackCode(mediaType.Id, 'MediaTypeCode');
        
        MediaRegistrationController.getCallbackCode(mvm.Id, 'VendorCode');
        MediaRegistrationController.getAgencyOptions();
        MediaRegistrationController.getInit();
        MediaRegistrationController.getLoginUserData();
        MediaRegistrationController.fetchMediatypeList();
        MediaRegistrationController.getMediaRegistration(mr.Id);
        MediaRegistrationController.duplicateCheckMediaName('KAKAO', mediaType.Id, vendor.Id, mr.Id);
        MediaRegistrationController.updateMediaRegistration('register', 'KAKAO', mediaType.Id, 'SM-M', vendor.Id, 'MOL041', media.Id, 'HKTV','5','mrRemark','modifyMediaName', mr.Id,'Finance',true);
        Test.stopTest();
    }

}