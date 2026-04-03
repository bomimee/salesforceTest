/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 03-18-2025
 * @last modified by  : geonsang.park@sobetec.com
**/
@isTest
public with sharing class NewMediaVendorMappingControllerTEST {
    @TestSetup
    static void makeData(){
        UTIL_TestDataFactory.setData();
    }

    @isTest
    static void unitTest(){
        TEST.startTest();
        NewMediaVendorMappingController.getInit();
        NewMediaVendorMappingController.getMediaTypeCode();
        NewMediaVendorMappingController.createMediaCodeRecord('TEST');
        String media;
        String vendor;
        String name;
        String mediaCode;
        Boolean skipMedia;
        Boolean closed;
        Date closeDate;
        String comment;
        String mediaTypeCode;
        String mediaCodeMDF;
        String mediaTypeCodeMDF;
        Media__c md = [SELECT Id, Name FROM Media__c LIMIT 1];
        media = md.Id;
        Vendor__c ven = [SELECT Id, Name FROM Vendor__c LIMIT 1];
        vendor = ven.Id;
        name = ven.Name;
        MediaCode__c mc = [SELECT Id, Name FROM MediaCode__c LIMIT 1];
        mediaCode = mc.Id;
        skipMedia = false;
        closed = false;
        closeDate = null;
        comment = 'TEST';
        mediaTypeCode = 'CATV-M';
        mediaCodeMDF = null;
        mediaTypeCodeMDF = null;
        NewMediaVendorMappingController.createMediaVendorMapping(media,vendor,name,mediaCode,skipMedia,closed,closeDate,comment,mediaTypeCode,mediaCodeMDF,mediaTypeCodeMDF);
        Test.stopTest();
    }
}