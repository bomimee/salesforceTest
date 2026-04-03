/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 05-28-2024
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   04-15-2024   geonsang.park@sobetec.com   Initial Version
**/
public with sharing class ExcelJSController {

    @AuraEnabled
    public static List<SObject> getObjectData(String objectName, String recordId, List<SObject> recordList){
        Campaign__c cam = [ SELECT   Id, Name, Client__c, Client__r.name, Product__c, Product__r.name, StartDate__c, EndDate__c, 
                                    Agency__c, CampaignBudget__c, CTC__c, Balance__c, Currency__c, Currency__r.name, ForeignCurrencyRate__c, Record_Type__c
                            FROM Campaign__c
                            WHERE Id = :recordId
                            ];
        String clientId = cam.Client__c;
        String camRecordType = cam.Record_Type__c;
        System.debug('Campaign ::: ' + cam);
        System.debug('recordList ::: ' + recordList);
        String strSql = 'SELECT \n ';
        if(objectName == 'MediaType'){
            strSql += ' Id, Name, ViewType__c, IsActive__c \n';
            strSql += ' FROM MediaType__c \n';
            if(camRecordType == 'Campaign'){
                strSql += ' WHERE IsActive__c != false';
            }else{                
                strSql += ' WHERE IsActive__c != false AND Name Like \'%'+'Fee'+'%\'';
            }
        }else if(objectName == 'Media'){
            Set<Id> mtIdSet = new Set<Id>();
            for(SObject mt : recordList){
                mtIdSet.add(mt.Id);
            }
            strSql += ' Id, Name, Closed__c, MasterMediaName__c, MediaType__c, Media_Type_Code__c, Media_Type__c, Status__c \n';
            strSql += ' FROM Media__c \n ';
            strSql += ' WHERE Media_Type__c IN :mtIdSet AND Closed__c = false \n ';
            strSql += ' ORDER BY Media_Type_Code__c desc';
        }else if(objectName == 'MediaVendor'){
            Set<Id> mediaIdSet = new Set<Id>();
            for(SObject media : recordList){
                mediaIdSet.add(media.Id);
            }
            strSql += ' Id, Name, Closed__c, Comment__c, MediaTypeCode__c, MediaVendor__c, Media_Code__c, Media__c, Status__c, MediaName__c, \n ';
            strSql += ' VendorCode__c, IsSkipBuyingMedia__c, IsSkipBuying__c, MediaCodeMDF__c, MediaTypeCodeMDF__c \n ';
            strSql += ' FROM MediaVendorMapping__c  \n ';
            strSql += ' WHERE Media__c IN :mediaIdSet AND Closed__c = false \n';
            strSql += ' ORDER By Media__c desc';
        }else if(objectName == 'AgencyCommission'){
            strSql += ' Id, Name, Client__c, Media__c, MediaType__c, Type__c, Rate__c, StartDate__c, EndDate__c, Agency__c, Team__c \n ';            
            strSql += ' FROM Agency_Commission__c  \n ';            
            strSql += ' WHERE Client__c = :clientId \n ';            
        }else if(objectName == 'MediaCommission'){
            strSql += ' Id, Name,  Media__c, Media_Type__c, Type__c, MediaVendorMapping__c, Rate__c, StartDate__c, EndDate__c \n ';            
            strSql += ' FROM Media_Commission__c   \n ';
        }else if(objectName == 'Subtype'){
            Set<Id> mIdSet = new Set<Id>();
            for(SObject mt : recordList){
                mIdSet.add(mt.Id);
            }
            strSql += ' Id, Name, MediaType__c, MDFMediaType__c \n ';
            strSql += ' FROM MediaSubtype__c    \n ';
            strSql += ' WHERE MediaType__c IN :mIdSet    \n ';
            strSql += ' ORDER BY MediaType__c desc    \n ';
        }
        System.debug('strSql::: ' + strSql);
        List<SObject> getObjData = Database.query(strSql);
        System.debug('getObjData::: ' + getObjData);
        return getObjData;
    }
    
    @AuraEnabled
    public static Campaign__c getCampaignData(String recordId){
        
        Campaign__c cam = [ SELECT   Id, Name, Client__c, Client__r.name, Product__c, Product__r.name, StartDate__c, EndDate__c, Client__r.TradingType__c,
                                    Agency__c, CampaignBudget__c, CTC__c, Balance__c, Currency__c, Currency__r.name, ForeignCurrencyRate__c
                            FROM Campaign__c
                            WHERE Id = :recordId
                            ];

        System.debug('Campaign ::: ' + cam);

        return cam;

    }
    
}