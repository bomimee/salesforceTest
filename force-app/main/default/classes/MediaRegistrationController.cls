/**
 * @description       :
 * @author            : geonsang.park@sobetec.com
 * @group             :
 * @last modified on  : 01-22-2025
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   03-04-2024   geonsang.park@sobetec.com   Initial Version
**/
public with sharing class MediaRegistrationController {


    
    @auraEnabled
    public static void createMediaRegistration(String requestName, String requestId, String agencyName, Date closeDate, Date regDate, String requestType,
                                String status, String chargePerson, Date modDate, String regMediaName, String mediaType,
                                String mediaTypeCode, String creditorRecordId, String creditorCode, String mediaRecordId,
                                String mediaCode, String mcPercent, String mrRemark, Boolean mediaSkip){
                                    
        List<MediaRegistration__c> mrList = new List<MediaRegistration__c>();
        List<MediaType__c> mediaTypeName = getMediaTypeData(mediaType);
        String vendorName = getRecordData(creditorRecordId, 'Vendor');
        String mediaName = getRecordData(mediaRecordId, 'Media');
        System.debug('mediaTypeName:::' + mediaTypeName);
        System.debug('vendorName:::' + vendorName);
        System.debug('mediaName:::' + mediaName);
        MediaRegistration__c mr = new MediaRegistration__c();
        mr.RequestName__c = requestName;
        mr.Agency__c = agencyName;
        mr.DueDate__c = closeDate;
        mr.RegistrationDate__c = regDate;
        mr.RequestType__c = requestType;
        mr.Status__c = status;
        mr.Manager__c = chargePerson;
        mr.User__c = requestId;
        mr.MediaSkip__c = mediaSkip;
        
        mr.ModificationDate__c = modDate;
        if(requestType == 'registration'){
            mr.MediaName__c = regMediaName;
            if(mediaTypeName != null){
                mr.Media_Type__c = mediaTypeName[0].Id;
                mr.MediaTypeName__c = mediaTypeName[0].Name;
            }
        }else{
            if(mediaName != null){
                mr.MediaName__c = mediaName;
            }
            if(mediaTypeName != null){
                mr.Media_Type__c = mediaTypeName[0].Id;
                mr.MediaTypeName__c = mediaTypeName[0].Name;
            }
            mr.MediaNameModify__c = regMediaName;
            mr.MediaCode__c = mediaCode;
        }
        mr.MediaTypeCode__c = mediaTypeCode;
        mr.CreditorCode__c = creditorCode;
        if(vendorName != null){
            mr.Creditor_Name__c = vendorName;
        }
        mr.MediaCommission__c = Decimal.valueOf(mcPercent);
        mr.Remarks__c = mrRemark;
        mrList.add(mr);
        if(mrList.size() > 0){
            insert mrList;
        }
    }

    @auraEnabled
    public static void updateMediaRegistration(String status, String regMediaName, String mediaType, String mediaTypeCode,
                                                String creditorRecordId, String creditorCode, String mediaRecordId, String mediaCode, String mcPercent, String mrRemark,
                                                String modifyMediaName, String recordId, String chargePerson, Boolean mediaSkip){

        List<MediaRegistration__c> mrList = [SELECT Id, Name, RecordTypeId, RequestName__c, DueDate__c, RequestType__c, Status__c, User__c, User__r.Name,
                                            MediaCode__c, MediaName__c, MediaTypeName__c, MediaTypeCode__c, CreditorCode__c, Media_Type__c, 
                                            Manager__c, MediaSkip__c,
                                            MediaCommission__c, 
                                            Remarks__c, RegistrationDate__c, ModificationDate__c,
                                            Agency__c, MediaNameModify__c, MediaTypeNameModify__c, MediaTypeCodeModify__c, CreditorNameModify__c,
                                            CreditorCodeModify__c, MediaommissionModify__c, Creditor_Name__c 
                                            FROM MediaRegistration__c 
                                            WHERE Id = :recordId LIMIT 1];
        
        List<MediaRegistration__c> updateMrList = new List<MediaRegistration__c>();
        List<MediaType__c> mediaTypeName = getMediaTypeData(mediaType);
        System.debug(creditorRecordId);
        if(mrList.size() > 0){
            mrList[0].Status__c = status;
            mrList[0].Media_Type__c = mediaType;
            mrList[0].MediaTypeName__c = mediaTypeName[0].Name;
            mrList[0].MediaTypeCode__c = mediaTypeCode;
            if(mrList[0].RequestType__c == 'registration'){
                mrList[0].MediaName__c = regMediaName;
            }else{
                mrList[0].MediaNameModify__c = modifyMediaName;
                mrList[0].MediaCode__c = mediaCode;
                mrList[0].MediaName__c = getRecordData(mediaRecordId, 'Media');                
            }
            mrList[0].CreditorCode__c = creditorCode;
            mrList[0].Manager__c = chargePerson;
            mrList[0].Creditor_Name__c = getRecordData(creditorRecordId, 'Vendor');
            mrList[0].MediaCommission__c = Decimal.valueOf(mcPercent);
            mrList[0].Remarks__c = mrRemark;
            mrList[0].MediaSkip__c = mediaSkip;
            updateMrList.add(mrList[0]);
        }
        System.debug(updateMrList);
        if(updateMrList.size() > 0){
            update updateMrList;
        }
                                                    
    }

    @auraEnabled
    public static String duplicateCheckMediaName(String mediaName, String mediaType, String vendorCode, String recordId){
        System.debug(vendorCode);
        List<MediaVendorMapping__c > mdList = [SELECT Media__r.name, Media__r.MasterMediaName__c,Media__r.Media_Type__r.name, media__r.Media_Type_Code__c, media__r.Closed__c, VendorCode__c 
                                                FROM MediaVendorMapping__c  
                                                WHERE VendorCode__c =:vendorCode AND media__r.Closed__c =false AND media__r.Media_Type__c =: mediaType];
        System.debug(mdList);
        List<MediaRegistration__c> mrList = new List<MediaRegistration__c>();
        if(recordId == null){
            mrList = [SELECT MediaName__c, Media_Type__c, Status__c FROM MediaRegistration__c WHERE Media_Type__c =: mediaType AND Status__c != 'reject'];
        }else{
            mrList = [SELECT Id, MediaName__c, Media_Type__c, Status__c FROM MediaRegistration__c WHERE Media_Type__c =: mediaType AND Status__c != 'reject' AND Id !=:recordId];
        }
        Integer mdChk = 0;
        Integer mrChk = 0;
        if(mdList.size() > 0){
            for(MediaVendorMapping__c media : mdList){
                if(media.Media__r.MasterMediaName__c == mediaName){
                    mdChk++;                      
                }
            }                
        }
        if(mrList.size() > 0){
            for(MediaRegistration__c mr : mrList){
                if(mr.MediaName__c == mediaName){
                    mrChk++;
                }
            }
        }
        if(mdChk > 0 && mrChk == 0){
            return 'MD';
        }else if( mdChk == 0 && mrChk > 0){
            return 'MR';
        }else{
            return 'SUCCESS';
        }
    }

    private static List<MediaType__c> getMediaTypeData(String recordId){
        
        List<MediaType__c> mtList = [SELECT Id, Name FROM MediaType__c WHERE Id =:recordId];
        if(mtList.size() > 0){
            return mtList;
        }else{
            return null;
        }
        
    }

    private static String getRecordData(String recordId, String type){
        if(type == 'Vendor'){
            List<MediaVendorMapping__c> vdList = [SELECT Id, Name FROM MediaVendorMapping__c WHERE Id =:recordId];
            if(vdList.size() > 0){
                return vdList[0].Name;
            }else{
                List<Vendor__c> vd = [SELECT Id, Name FROM Vendor__c WHERE Id =: recordId];
                return vd[0].Name;
            }
        }else{
            List<Media__c> mList = [SELECT Id, Name FROM Media__c WHERE Id =:recordId];
            if(mList.size() > 0){
                return mList[0].Name;
            }else{
                return null;
            }
        }
    }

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
    public static registrationWrapper getMediaRegistration(Id recordId){
        registrationWrapper resultRegistration = new registrationWrapper();
        MediaRegistration__c mediaRegist = [SELECT Id, Name, RecordTypeId, RequestName__c, DueDate__c, RequestType__c, Status__c, User__c, User__r.Name,
                                            MediaCode__c, MediaName__c, MediaTypeName__c, MediaTypeCode__c, CreditorCode__c, Media_Type__c, 
                                            Manager__c, MediaSkip__c,
                                            MediaCommission__c,
                                            Remarks__c, RegistrationDate__c, ModificationDate__c,
                                            Agency__c, MediaNameModify__c, MediaTypeNameModify__c, MediaTypeCodeModify__c, CreditorNameModify__c,
                                            CreditorCodeModify__c, MediaommissionModify__c, Creditor_Name__c FROM MediaRegistration__c WHERE Id = :recordId LIMIT 1];
        System.debug(mediaRegist);
        List<MediaVendorMapping__c > mvmList = new List<MediaVendorMapping__C>();
        if(mediaRegist.MediaCode__c != null){
            mvmList = [SELECT Id, Media__c, Media__r.Name, MediaCode__r.Name, VendorCode__c, MediaVendor__c, MediaVendor__r.name 
                        FROM MediaVendorMapping__c 
                        WHERE MediaCode__r.Name =: mediaRegist.MediaCode__c LIMIT 1];
        System.debug('mediacode ' + mvmList);
        }else{
            mvmList = [SELECT Id, Media__c, Media__r.Name, MediaCode__r.Name, VendorCode__c, MediaVendor__c, MediaVendor__r.name 
                        FROM MediaVendorMapping__c 
                        WHERE VendorCode__c =: mediaRegist.CreditorCode__c LIMIT 1];
            System.debug('vendorcode ' + mvmList);
        }
        System.debug(mvmList);
        resultRegistration.requestName = mediaRegist.User__r.Name;
        resultRegistration.requestId = mediaRegist.User__c;
        resultRegistration.requestType = mediaRegist.RequestType__c;
        resultRegistration.agencyName = mediaRegist.Agency__c;
        resultRegistration.status = mediaRegist.Status__c;
        resultRegistration.dueDate = mediaRegist.DueDate__c;
        resultRegistration.manager = mediaRegist.Manager__c;
        resultRegistration.registrationDate = mediaRegist.RegistrationDate__c;
        resultRegistration.modifcationDate = mediaRegist.ModificationDate__c;
        resultRegistration.mediaCode = mediaRegist.MediaCode__c;
        resultRegistration.mediaName = mediaRegist.MediaName__c;
        if(mvmList.size() == 1 && mediaRegist.MediaCode__c != null){
            resultRegistration.mediaId = mvmList[0].Media__c;
            resultRegistration.vendorId = mvmList[0].Id;
        }
        if(mvmList.size() == 1 && mediaRegist.MediaCode__c == null){
            resultRegistration.vendorId = mvmList[0].Id;
        }
        resultRegistration.mediaNameModified = mediaRegist.MediaNameModify__c;
        resultRegistration.mediaTypeName = mediaRegist.MediaTypeName__c;
        resultRegistration.mediaTypeId = mediaRegist.Media_Type__c;
        resultRegistration.mediaTypeCode = mediaRegist.MediaTypeCode__c;
        resultRegistration.creditorCode = mediaRegist.CreditorCode__c;        
        resultRegistration.creditorName = mediaRegist.Creditor_Name__c;
        resultRegistration.mediaCommission = mediaRegist.MediaCommission__c;
        resultRegistration.remarks = mediaRegist.Remarks__c;
        resultRegistration.mediaSkip = mediaRegist.MediaSkip__c;
        System.debug(resultRegistration);
        return resultRegistration;
    }

    /**
    * @description
    * @author geonsang.park@sobetec.com | 03-06-2024
    * @return List<fieldWrapper>
    **/
    @auraEnabled
    public static List<fieldWrapper> getAgencyOptions(){

        List<fieldWrapper> agencyList = new List<fieldWrapper>();
        SObjectField picklistUsingGlobal = SObjectType.Billing__c.fields.PDF_Logo__c.getSObjectField();
        List<PicklistEntry> entries = picklistUsingGlobal.getDescribe().getPicklistValues();

        for(Schema.PicklistEntry entry : entries){
            fieldWrapper aw = new fieldWrapper(entry.getLabel(), entry.getValue());
            agencyList.add(aw);
        }

        return agencyList;
    }

    /**
    * @description
    * @author geonsang.park@sobetec.com | 03-06-2024
    * @param String recordId
    * @param String callbackType
    * @return String
    **/
    @auraEnabled
    public static String getCallbackCode(String recordId, String callbackType){
        if(callbackType == 'MediaTypeCode'){
            List<MediaVendorMapping__c> mvmList = [SELECT Media__r.Media_Type_Code__c, MediaTypeCode__c FROM MediaVendorMapping__c WHERE Media__r.Media_Type_Code__c =:recordId];
            return mvmList[0].MediaTypeCode__c;
            // return 'MediaTypeCode';
        }else if(callbackType == 'VendorCode'){
            List<MediaVendorMapping__c> mvmList = [SELECT Id, VendorCode__c FROM MediaVendorMapping__c WHERE Id=:recordId];
            if(mvmList.size() > 0){
                return mvmList[0].VendorCode__c;
            }else{
                List<Vendor__c> vdList = [SELECT Id, Vendor_Code__c FROM Vendor__c WHERE Id=:recordId];
                return vdList[0].Vendor_Code__c;
            }
        }else if(callbackType == 'VendorSkip'){
            List<MediaVendorMapping__c> mvmList = [SELECT Id, IsSkipBuying__c FROM MediaVendorMapping__c WHERE Id=:recordId];
            if(mvmList.size() > 0){
                if(mvmList[0].IsSkipBuying__c){
                    return 'true';
                }else{
                    return 'false';
                }                
            }else{
                List<Vendor__c> vdList = [SELECT Id, IsSkipBuying__c FROM Vendor__c WHERE Id=:recordId];
                if(vdList[0].IsSkipBuying__c){
                    return 'true';
                }else{
                    return 'false';
                } 
            }
        }else{
            List<MediaVendorMapping__c> mvmList = [SELECT Id, Media__c, MediaCode__r.Name FROM MediaVendorMapping__c WHERE Media__c=:recordId];
            return mvmList[0].MediaCode__r.Name;
            // return 'media_code';
        }
    }

    /**
    * @description
    * @author geonsang.park@sobetec.com | 03-06-2024
    * @return List<MediaType__C>
    **/
    @AuraEnabled
    public static List<MediaType__C> fetchMediatypeList() {
        return Commons.getMediaType();

    }

    @auraEnabled
    public static fieldWrapper getLoginUserData(){
        List<User> userList = [SELECT Id, Name, Division FROM User WHERE Id =: UserInfo.getUserId() LIMIT 1];
        fieldWrapper fw = new fieldWrapper();
        if(userList.size() > 0){
            fw.label = userList[0].Name;
            fw.value = userList[0].Id;
            fw.type = userList[0].Division;
            return fw;
        }else {
            return null;
        }
    }

    public class fieldWrapper{
        @AuraEnabled
        public String label{get;set;}
        @AuraEnabled
        public String value{get;set;}
        @AuraEnabled
        public String type{get;set;}

        public fieldWrapper(){}
        public fieldWrapper(String label, String value){
            this.label = label;
            this.value = value;
        }
        public fieldWrapper(String label, String value, String type){
            this.label = label;
            this.value = value;
            this.type = type;
        }
    }

    public class registrationWrapper{
        @AuraEnabled
        public String requestName       {get;set;}
        @AuraEnabled
        public String requestType       {get;set;}
        @AuraEnabled
        public String agencyName        {get;set;}
        @AuraEnabled
        public String status            {get;set;}
        @AuraEnabled
        public Date dueDate             {get;set;}
        @AuraEnabled
        public String manager           {get;set;}
        @AuraEnabled
        public Date registrationDate    {get;set;}
        @AuraEnabled
        public Date modifcationDate     {get;set;}
        @AuraEnabled
        public String mediaCode         {get;set;}
        @AuraEnabled
        public String mediaName         {get;set;}
        @AuraEnabled
        public String mediaNameModified {get;set;}
        @AuraEnabled
        public String mediaTypeName     {get;set;}
        @AuraEnabled
        public String mediaTypeCode     {get;set;}
        @AuraEnabled
        public String creditorCode      {get;set;}        
        @AuraEnabled
        public String creditorName      {get;set;}
        @AuraEnabled
        public Decimal mediaCommission   {get;set;}
        @AuraEnabled
        public String remarks           {get;set;}
        @auraEnabled
        public String requestId {get;set;}
        @auraEnabled
        public String mediaTypeId {get;set;}
        @auraEnabled
        public String mediaId {get;set;}
        @auraEnabled
        public String vendorId {get;set;}
        @auraEnabled
        public Boolean mediaSkip {get;set;}
    }
}