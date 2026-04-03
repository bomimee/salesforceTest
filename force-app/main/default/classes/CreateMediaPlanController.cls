/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 03-29-2024
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   03-28-2024   geonsang.park@sobetec.com   Initial Version
**/
public with sharing class CreateMediaPlanController {
    /**
     * Get Media Type values
     */
    @AuraEnabled
    public static List<MediaType__C> getAllMediaTypes() {
        return Commons.getMediaType();
    }

    /**
     * Get Media Type Metadata List
     */
    // @AuraEnabled
    // public static List<MediaViewType__mdt> getMediaTypeMeta(){
    //     List<MediaViewType__mdt> mdt = [SELECT DeveloperName, Label, ViewType__c FROM MediaViewType__mdt];
    //     return mdt;
    // }

    /**
     * Get picklist values
     *
     * @param  sObjName  Object Name
     * @param  fieldName Field Name
     * @return           List<String> Picklist
     */
    @AuraEnabled
    public static List<String> getPicklist(String sObjName, String fieldName) {
        return Commons.fetchPicklist(sObjName, fieldName);
    }

    /**
     * Get picklist values
     *
     * @param  sObjName   Object Name
     * @param  layoutName Layoug Name
     * @return            List<String> field list
     */
    @AuraEnabled
    public static List<String> fetchFieldsWithLayout(String sObjName, String layoutName) {
        return Commons.fetchFieldsWithLayout(sObjName, layoutName);
    }

    /**
     * Get campaign info
     */ 
    @AuraEnabled
    public static Campaign__c getCampaignInfo(String campaignId) {
        List<Campaign__c> campaignList = 
            [SELECT Id, Name, Agency__c, Product__c,
                    Client__c, Client__r.TaxType__c, Client__r.TradingType__c, 
                    Status__c, StartDate__c, EndDate__c, Team__c, Cancel__c
            FROM Campaign__c  WHERE Id = :campaignId];
        if (campaignList.isEmpty()) {
            return new Campaign__c(Cancel__c=true);
        }
        return campaignList[0];
    }

    /**
     * Insert into Media Plan
     */
    @AuraEnabled
    public static String newMediaPlan(MediaPlan__C mediaPlanObj){
        // MediaType__c & MediaSubtype__c
        MediaType__c mediaTypeRslt = [SELECT Id, Name FROM MediaType__c WHERE Id = :mediaPlanObj.NewMediaTypeId__c];
        MediaSubtype__c mediaSubtypeRslt = [SELECT Id, Name, MediaType__c FROM MediaSubtype__c WHERE Id = :mediaPlanObj.MediaSubtype__c];

        if (mediaTypeRslt != null && mediaSubtypeRslt != null){
            mediaPlanObj.NewMediaTypeId__c = mediaTypeRslt.Id;
            mediaPlanObj.NewMediaType__c = mediaTypeRslt.Name;
            mediaPlanObj.MediaType__c = mediaTypeRslt.Name;
            mediaPlanObj.MediaSubtype__c = mediaSubtypeRslt.Name;

            system.debug('1 - mediaPlanObj : ' + mediaPlanObj);

            String recordTypeName = mediaPlanObj.MediaType__c;
            // Set Media Plan RecordType
            if (mediaPlanObj.NewMediaType__c.toLowerCase().contains('fee')){
                recordTypeName = 'Fee';
            }else if(mediaPlanObj.NewMediaType__c.toLowerCase().contains('bidda') || 
                        mediaPlanObj.NewMediaType__c.toLowerCase().contains('ecomm') || 
                        mediaPlanObj.NewMediaType__c.toLowerCase().contains('search') || 
                        mediaPlanObj.NewMediaType__c.toLowerCase().contains('seo') || 
                        mediaPlanObj.NewMediaType__c.toLowerCase().contains('content')) {
                recordTypeName = 'Digital';
            }else if(mediaPlanObj.NewMediaType__c == 'tv' || mediaPlanObj.NewMediaType__c == 'radio') {
                recordTypeName = 'Standard';
            }
            else if(mediaPlanObj.NewMediaType__c == 'CATV - Prop Media' 
                    || mediaPlanObj.NewMediaType__c == 'Outdoor - Prop Media' 
                    || mediaPlanObj.NewMediaType__c == 'Programmatic' 
                    || mediaPlanObj.NewMediaType__c == 'Content - GOAT') {
                recordTypeName = 'Standard';
            }

            system.debug('2 - mediaPlanObj : ' + mediaPlanObj);

            List<RecordType> planRecordTypeList = Commons.getSObjectRecordType('MediaPlan__c', String.valueOf(recordTypeName));
            if (planRecordTypeList.size() == 1){
                mediaPlanObj.RecordTypeId = planRecordTypeList[0].Id;
            }else{
                // MediaType__c 없을 때, default Standard
                recordTypeName = 'Standard';
                planRecordTypeList = Commons.getSObjectRecordType('MediaPlan__c', String.valueOf(recordTypeName));
                mediaPlanObj.RecordTypeId = planRecordTypeList[0].Id;
            }
            system.debug('3 - mediaPlanObj : ' + mediaPlanObj);

            INSERT mediaPlanObj;
            return CommonConstants.SUCCESS;
        }
        return CommonConstants.FAIL;
    }

    @AuraEnabled
    public static List<String> getMediaTypeWithNotStandardIO() {
        return Commons.getMediaTypeWithNotStandardIO();
    }

    // @AuraEnabled
    // public static List<String> getMediaSubtypeWithMediaType_old(String mediaType) {
    //     List<String> returnSubTypeList = new List<String>();
    //     AggregateResult[] subTypesList = [SELECT MediaSubType__c FROM Media__c WHERE MediaType__c = :mediaType GROUP BY MediaSubType__c];

    //     for(AggregateResult mObj : subTypesList){
    //         String sub = String.valueOf(mObj.get('MediaSubType__c'));
    //         returnSubTypeList.add(sub);
    //     }
    //     return returnSubTypeList;
    // }

    @AuraEnabled
    public static List<MediaSubtype__c> getMediaSubtypeWithMediaType(String mediaTypeId) {
        List<MediaSubtype__c> subTypesList = [SELECT Id, Name FROM MediaSubtype__c 
                                            WHERE MediaType__c = :mediaTypeId
                                            ORDER BY Name];
        return subTypesList;
    }

}