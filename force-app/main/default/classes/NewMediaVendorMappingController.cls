/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 03-17-2025
 * @last modified by  : geonsang.park@sobetec.com
**/
public with sharing class NewMediaVendorMappingController {

    @auraEnabled
    public static String getInit(){
        String urlInstance=String.valueof(System.URL.getSalesforceBaseURL().gethost());
        String domain;
        if(urlInstance.contains('my') || urlInstance.contains('salesforce')) {
            if(urlInstance.contains('my')) {
                domain = urlInstance.replace('my', 'lightning');
            } else {
                domain = urlInstance;
            }
            if(domain.contains('salesforce')) {
                domain = domain.replace('salesforce', 'force');
            }
        }
        System.debug(domain);
        return domain;
    }
    
    @AuraEnabled
    public static List<fieldWrapper> getMediaTypeCode(){
        try {
            List<fieldWrapper> mediaTypeCodeList = new List<fieldWrapper>();
            SObjectField picklistUsingGlobal = SObjectType.MediaVendorMapping__C.fields.MediaTypeCode__c.getSObjectField();
            List<PicklistEntry> entries = picklistUsingGlobal.getDescribe().getPicklistValues();
            for(Schema.PicklistEntry entry : entries){
                fieldWrapper aw = new fieldWrapper(entry.getLabel(), entry.getValue());
                mediaTypeCodeList.add(aw);
            }
            return mediaTypeCodeList;
        } catch (Exception e) {
            System.debug('error : ' + e.getMessage() + ' , location : #NewMediaVendorMappingController.getMediaTypeCode() :: line number :: ' + e.getLineNumber());
            return new List<fieldWrapper>();
        }
    }

    @AuraEnabled
    public static void createMediaVendorMapping(String media, String vendor, String name, String mediaCode, Boolean skipMedia, Boolean closed,
                                                Date closeDate, String comment, String mediaTypeCode, String mediaCodeMDF, String mediaTypeCodeMDF){
        try {
            MediaVendorMapping__c mvm = new MediaVendorMapping__c();
            mvm.Name = name;
            mvm.MediaVendor__c = vendor;
            mvm.Media__c = media;
            mvm.MediaCode__c = mediaCode;
            mvm.IsSkipBuyingMedia__c = skipMedia;
            mvm.Closed__c = closed;
            mvm.InactiveEffectiveDate__c = closeDate;
            mvm.Comment__c = comment;
            mvm.MediaCodeMDF__c = mediaCodeMDF;
            mvm.MediaCode__c = mediaCode;
            mvm.MediaTypeCode__c = mediaTypeCode;
            mvm.MediaTypeCodeMDF__c = mediaTypeCodeMDF;

            insert mvm;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static Id createMediaCodeRecord(String name) {
        if(String.isBlank(name)){
            throw new AuraHandledException('Name is required.');
        }
        
        MediaCode__c newCode = new MediaCode__c(Name = name);
        insert newCode;
        return newCode.Id;
    }

    public class fieldWrapper{
        @AuraEnabled
        public String label{get;set;}
        @AuraEnabled
        public String value{get;set;}

        public fieldWrapper(){}
        public fieldWrapper(String label, String value){
            this.label = label;
            this.value = value;
        }
    }

}