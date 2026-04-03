/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 12-30-2024
 * @last modified by  : geonsang.park@sobetec.com
**/
public with sharing class FileViewController {
    
    @AuraEnabled
    public static Map<String, List<DataWrapper>> getRecord(String recordId){
        
        Map<String, List<DataWrapper>> reMap = new Map<String, List<DataWrapper>>();        
        List<DataWrapper> mpDataWrapper = new List<DataWrapper>();
        List<DataWrapper> mpdDataWrapper = new List<DataWrapper>();
        List<DataWrapper> billDataWrapper = new List<DataWrapper>();        
        List<DataWrapper> ioDataWrapper = new List<DataWrapper>();
        List<DataWrapper> esDataWrapper = new List<DataWrapper>();

        List<BillingDetail__c> bdList = [SELECT id, name, MediaPlan__c, MediaPlan__r.Name, MediaPlanDetail__c, MediaPlanDetail__r.Name, IO__c, IO__r.Name, 
                                                MediaPlan__r.Estimate__c, MediaPlan__r.Estimate__r.Name, Billing__c, Billing__r.Name
                                         FROM  BillingDetail__c
                                         WHERE Billing__c =:recordId];

        System.debug('bdList ::: ' + bdList);
        if(bdList.size() > 0){            
            Set<String> mpIds = new Set<String>();
            Set<String> mpdIds = new Set<String>();
            Set<String> ioIds = new Set<String>();            
            Set<String> esIds = new Set<String>();
            Set<String> conIds = new Set<String>();
            for(BillingDetail__c bd : bdList){                
                mpIds.add(bd.MediaPlan__c);
                mpdIds.add(bd.MediaPlanDetail__c);
                ioIds.add(bd.IO__c);                
                esIds.add(bd.MediaPlan__r.Estimate__c);
            }
            List<ContentDocumentLink> mpLinkList = [SELECT Id, LinkedEntityId, ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId IN: mpIds];
            if(mpLinkList.size() > 0){
                for(ContentDocumentLink link : mpLinkList){
                    conIds.add(link.ContentDocumentId);
                }
            }
            List<ContentDocumentLink> mpdLinkList = [SELECT Id, LinkedEntityId, ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId IN: mpdIds];
            if(mpdLinkList.size() > 0){
                for(ContentDocumentLink link : mpdLinkList){
                    conIds.add(link.ContentDocumentId);
                }
            }
            List<ContentDocumentLink> ioLinkList = [SELECT Id, LinkedEntityId, ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId IN: ioIds];
            if(ioLinkList.size() > 0){
                for(ContentDocumentLink link : ioLinkList){
                    conIds.add(link.ContentDocumentId);
                }
            }            
            List<ContentDocumentLink> esLinkList = [SELECT Id, LinkedEntityId, ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId IN: esIds];
            if(esLinkList.size() > 0){
                for(ContentDocumentLink link : esLinkList){
                    conIds.add(link.ContentDocumentId);
                }
            }
            List<ContentDocumentLink> billLinkList = [SELECT Id, LinkedEntityId, ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId =: recordId];
            if(billLinkList.size() > 0){
                for(ContentDocumentLink link : billLinkList){
                    conIds.add(link.ContentDocumentId);
                }
            }


            List<ContentVersion> conList = [SELECT Id, ContentDocumentId, PathOnClient, FirstPublishLocationId, From_RecordId_fileupload__c FROM ContentVersion WHERE ContentDocumentId IN: conIds];
            
            System.debug('mplinkList ::: ' + mpLinkList);
            System.debug('mpdlinkList ::: ' + mpdLinkList);
            System.debug('billlinkList ::: ' + billLinkList);
            System.debug('iolinkList ::: ' + ioLinkList);
            System.debug('eslinkList ::: ' + esLinkList);            
            System.debug('conList ::: ' + conList);

            mpDataWrapper = createWrapper(bdList, conList, 'MediaPlan__c');
            ioDataWrapper = createWrapper(bdList, conList, 'IO__c');
            esDataWrapper = createWrapper(bdList, conList, 'Estimate__c');
            billDataWrapper = createWrapper(bdList, conList, 'Billing__c');
            mpdDataWrapper = createWrapper(bdList, conList, 'MediaPlanDetail__c');
        }

        if(mpDataWrapper.size() > 0) reMap.put('MediaPlan', mpDataWrapper);
        if(ioDataWrapper.size() > 0) reMap.put('IO', ioDataWrapper);
        if(esDataWrapper.size() > 0) reMap.put('Estimate', esDataWrapper);
        if(billDataWrapper.size() > 0) reMap.put('Billing', billDataWrapper);
        if(mpdDataWrapper.size() > 0) reMap.put('MediaPlanDetail', mpdDataWrapper);
        
        return reMap;

    }

    /**
    * @description 
    * @author geonsang.park@sobetec.com | 12-24-2024 
    * @param bdList 
    * @param conList 
    * @param objectApiName 
    * @return List<DataWrapper>     
    **/
    private static List<DataWrapper> createWrapper(List<BillingDetail__c> bdList , List<ContentVersion> conList, String objectApiName){
        
        List<DataWrapper> dataWrapper = new List<DataWrapper>();
        if(objectApiName == 'MediaPlanDetail__c' || objectApiName == 'IO__c'){
            for(BillingDetail__c bd : bdList){
                DataWrapper dw = new DataWrapper();
                if(objectApiName == 'MediaPlanDetail__c'){
                    dw.id = bd.MediaPlanDetail__c;
                    dw.name = bd.MediaPlanDetail__r.Name;
                }else if(objectApiName == 'IO__c'){
                    dw.id = bd.IO__c;
                    dw.name = bd.IO__r.Name;
                }
                dw.fileNameList = new List<String>();
                dw.documentIdList = new List<String>();
                dw.wrapper = new List<FileWrapper>();
                for(ContentVersion con : conList){
                    if(objectApiName == 'MediaPlanDetail__c'){
                        if(bd.MediaPlanDetail__c == con.FirstPublishLocationId || dw.id == con.From_RecordId_fileupload__c){
                            FileWrapper fw = new FileWrapper();
                            fw.label = con.PathOnClient;
                            fw.value = con.ContentDocumentId;
                            dw.fileNameList.add(con.PathOnClient);
                            dw.documentIdList.add(con.ContentDocumentId);
                            dw.wrapper.add(fw);
                        }
                    }else if(objectApiName == 'IO__c'){
                        if(bd.IO__c == con.FirstPublishLocationId || dw.id == con.From_RecordId_fileupload__c){                        
                            FileWrapper fw = new FileWrapper();
                            fw.label = con.PathOnClient;
                            fw.value = con.ContentDocumentId;
                            dw.fileNameList.add(con.PathOnClient);
                            dw.documentIdList.add(con.ContentDocumentId);
                            dw.wrapper.add(fw);
                        }
                    }
                }
                dataWrapper.add(dw);
            }
        }else if(objectApiName == 'Billing__c'){
            DataWrapper dw = new DataWrapper();
            dw.id = bdList[0].Billing__c;
            dw.name = bdList[0].Billing__r.Name;
            dw.fileNameList = new List<String>();
            dw.documentIdList = new List<String>();
            dw.wrapper = new List<FileWrapper>();
            for(ContentVersion con : conList){
                if(dw.id == con.FirstPublishLocationId || dw.id == con.From_RecordId_fileupload__c){
                    FileWrapper fw = new FileWrapper();
                    fw.label = con.PathOnClient;
                    fw.value = con.ContentDocumentId;
                    dw.fileNameList.add(con.PathOnClient);
                    dw.documentIdList.add(con.ContentDocumentId);
                    dw.wrapper.add(fw);
                }
            }
            dataWrapper.add(dw);
        }else{            
            Set<String> mpKey = new Set<String>();
            Set<String> estKey = new Set<String>();
            for(BillingDetail__c bd : bdList){
                mpKey.add(bd.MediaPlan__c);
                estKey.add(bd.MediaPlan__r.Estimate__c);
            }
            List<Estimate__c> estList = [SELECT Id, Name FROM Estimate__c WHERE Id IN :estKey];
            List<MediaPlan__c> mpList = [SELECT Id, Name FROM MediaPlan__c WHERE Id IN :mpKey];
            if(objectApiName == 'MediaPlan__c'){
                for(MediaPlan__c mp : mpList){
                    DataWrapper dw = new DataWrapper();
                    dw.id = mp.Id;
                    dw.name = mp.Name;
                    dw.fileNameList = new List<String>();
                    dw.documentIdList = new List<String>();
                    dw.wrapper = new List<FileWrapper>();
                    for(ContentVersion con : conList){
                        if(mp.Id == con.FirstPublishLocationId || dw.id == con.From_RecordId_fileupload__c){
                            FileWrapper fw = new FileWrapper();
                            fw.label = con.PathOnClient;
                            fw.value = con.ContentDocumentId;
                            dw.fileNameList.add(con.PathOnClient);
                            dw.documentIdList.add(con.ContentDocumentId);
                            dw.wrapper.add(fw);
                        }
                    }
                    dataWrapper.add(dw);
                }
            }else{
                for(Estimate__c est : estList){
                    DataWrapper dw = new DataWrapper();
                    dw.id = est.Id;
                    dw.name = est.Name;
                    dw.fileNameList = new List<String>();
                    dw.documentIdList = new List<String>();
                    dw.wrapper = new List<FileWrapper>();
                    for(ContentVersion con : conList){
                        if(est.Id == con.FirstPublishLocationId || dw.id == con.From_RecordId_fileupload__c){
                            FileWrapper fw = new FileWrapper();
                            fw.label = con.PathOnClient;
                            fw.value = con.ContentDocumentId;
                            dw.fileNameList.add(con.PathOnClient);
                            dw.documentIdList.add(con.ContentDocumentId);
                            dw.wrapper.add(fw);
                        }
                    }
                    dataWrapper.add(dw);
                }
            }
        }

        return dataWrapper;

    }

    public class DataWrapper{
        @AuraEnabled
        public String id{get;set;}
        @AuraEnabled
        public String name{get;set;}
        @AuraEnabled
        public List<String> fileNameList{get;set;}
        @AuraEnabled
        public List<String> documentIdList{get;set;}
        @AuraEnabled
        public List<FileWrapper> wrapper{get;set;}
    }

    public class FileWrapper{
        @AuraEnabled
        public String label{get;set;}
        @AuraEnabled
        public String value{get;set;}
    }

}