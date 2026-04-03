/**
 * @description       :
 * @author            : geonsang.park@sobetec.com
 * @group             :
 * @last modified on  : 11-12-2024
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   04-03-2024   geonsang.park@sobetec.com   Initial Version
**/
public with sharing class Commons {
    private static Decimal exchangeCriteria = 100000.0;
     /**
     * Fetch picklist values
     *
     * @param  sObjName  Object Name
     * @param  fieldName Field Name
     * @return           Map<String, String> Picklist
     */
    public static List<String> fetchPicklist(String sObjName, String fieldName) {
        List<String> picklist = new List<String>();
        Schema.SObjectType sObjType = (Schema.SObjectType) Schema.getGlobalDescribe().get(sObjName);
        if (sObjType != null) {
            List<Schema.PicklistEntry> pickListEntires = new List<Schema.PicklistEntry>();
            Map<String, Schema.SObjectField> fieldmap = sObjType.getDescribe().fields.getMap();
            Schema.SObjectField f = (Schema.SObjectField) fieldmap.get(fieldName);
            if (f != null) {
                Schema.DescribeFieldResult r = f.getDescribe();
                if (r.getType() == Schema.DisplayType.Picklist || r.getType() == Schema.DisplayType.MultiPicklist) {
                    pickListEntires = r.getPicklistValues();
                }
            }

            for(Schema.PicklistEntry pick : pickListEntires){
                picklist.add(pick.getValue());
            }
        }
        return pickList;
    }

    /**
     * Fetch field list values
     *
     * @param  sObjName  Object Name
     * @param  fieldName Field Name
     * @return           Map<String, String> Picklist
     */
    public static List<String> fetchFieldsWithLayout(String sObjName, String layoutName){
        system.debug(sObjName);
        system.debug(layoutName);
        List<String> fieldList = new List<String>();
        List<String> args = new List<String> {sObjName, layoutName};
        String name = String.format('{0}-{1}', args);

        List<Metadata.Metadata> layouts = Metadata.Operations.retrieve(Metadata.MetadataType.Layout, new List<String> {name});
        Metadata.Layout layoutMd = (Metadata.Layout)layouts.get(0);
        for (Metadata.LayoutSection section : layoutMd.layoutSections) {
            for (Metadata.LayoutColumn column : section.layoutColumns) {
                if (column.layoutItems != null) {
                    for (Metadata.LayoutItem item : column.layoutItems) {
                        fieldList.add(item.field);
                    }
                }
            }
        }
        fieldList.sort();
        return fieldList;
    }

    /**
     * Edit Currency & Exchange Rate of Campaign
     *
     * @param campaignObj
     */
    public static void campaignAutoEdit(Campaign__c campaignObj, List<MediaPlan__c> mediaPlanList) {
        if (String.isBlank(campaignObj.OwnerId)) {
            campaignObj.OwnerId = UserInfo.getUserId();
        }

        // Currency & Exchange Rate
        if (campaignObj.Currency__c == null) {
            // get Local Currency
            List<Currency__c> currencyList = [SELECT Id FROM Currency__c WHERE IsLocalCurrency__c = true];
            if (!currencyList.isEmpty()) {
                campaignObj.Currency__c = currencyList[0].Id;
            }
        }
        campaignObj.CTC__c = 0;
        campaignObj.TotalMediaNet__c = 0;
        // CTC
        for (MediaPlan__c plan : mediaPlanList){
            if (plan.CTC__c == null){
                plan.CTC__c = 0;
            }
            campaignObj.CTC__c += plan.CTC__c;
        }

        if (campaignObj.CampaignBudget__c != null || campaignObj.CampaignBudget__c > 0){
            campaignObj.Balance__c = campaignObj.CampaignBudget__c - campaignObj.CTC__c;
        }
    }

    /**
     * get media type with Not Standard IO
     */
    public static List<String> getMediaTypeWithNotStandardIO() {
        Set<String> mediaTypeSet = new Set<String>(System.label.NotStandardIO.split(','));
        List<String> mediaTypeList = new List<String>();
        for (String s : mediaTypeSet){
            mediaTypeList.add(s);
        }
        return mediaTypeList;
    }

    /**
     * get Media Plan Field List to show
     */
    public static List<String> getMediaPlanFieldList() {
        Set<String> mediaPlanFieldSets = new Set<String>(System.label.MediaPlanFieldList.split(','));
        List<String> mediaPlanFieldList = new List<String>();
        for (String s : mediaPlanFieldSets){
            mediaPlanFieldList.add(s);
        }
        return mediaPlanFieldList;
    }

    /**
     * get IO Record Type
     */
    public static String getIOType(String mediaType){
        List<String> mediaTypeList = Commons.getMediaTypeWithNotStandardIO();
        if (! mediaTypeList.contains(mediaType)){
            if (mediaType.toLowerCase().contains('fee')){
                return 'Fee';
            }else if(mediaType.toLowerCase().contains('bidda') ||
                        mediaType.toLowerCase().contains('ecomm') ||
                        mediaType.toLowerCase().contains('search') ||
                        mediaType.toLowerCase().contains('seo') ||
                        mediaType.toLowerCase().contains('content')) {
                return 'Digital';
            }else if(mediaType == 'tv' || mediaType == 'radio') {
                return 'Standard';
            }
            return 'Standard';
        }else{
            return mediaType;
        }
    }

    /**
     * get sObject Record Type List With RecordType Name
     */
    @AuraEnabled
    public static List<RecordType> getSObjectRecordType(String sObjectName, String recordTypeName) {
        String strSql = 'SELECT Id, Name FROM RecordType ';
        strSql += '\n    WHERE SobjectType = :sObjectName AND IsActive = true ';
        if (String.isNotBlank(recordTypeName)) {
            strSql += '\n    AND Name = :recordTypeName ';
        }
        strSql += '\n    ORDER BY Name';

        List<RecordType> recordTypeList = Database.query(strSql);
        // List<RecordType> recordTypeList = [SELECT Id, Name FROM RecordType WHERE SobjectType = :sObject AND IsActive = true ORDER BY Name];
        return recordTypeList;
    }

    /**
     * get MediaType__c data
     */
    @AuraEnabled
    public static List<MediaType__C> getMediaType() {
        List<MediaType__C> mediaTypeList =
            [SELECT Id, Name, ViewType__c, ViewNumber__c, noMdfCreate__c
              FROM MediaType__C
              WHERE IsActive__c = True
              ORDER BY ViewType__c, ViewNumber__c];
        return mediaTypeList;
    }

    /**
     * get Agency__c data
     */
    @AuraEnabled
    public static List<Agency__c> getAgency() {
        List<Agency__c> agencyList =
            [SELECT Id, Name, AgencyCode__c
             FROM Agency__c
             ORDER BY AgencyCode__c ];
        return agencyList;
    }

    /**
     * get rows per page from key
     */
    public static Integer getRowsPerPageFromKey(String labelName) {
        Integer page = 20;

        switch on labelName {
            when 'CampaignList' {
                page = Integer.ValueOf(System.label.CampaignList_RowsPerPage);
            }
            when 'MediaPlan' {
                page = Integer.ValueOf(System.label.MediaPlan_RowsPerPage);
            }
            when 'Order'{
                page = Integer.ValueOf(System.label.Order_RowsPerPage);
            }
            when 'Search' {
                page = Integer.ValueOf(System.label.Search_RowsPerPage);
            }
            when 'MDF' {
                page = Integer.ValueOf(System.label.MDF_RowsPerPage);
            }
            when else {
                page = Integer.ValueOf(System.label.RowsPerPage);
            }
        }
        return page;
    }

    public static Map<String, MediaVendorMapping__c> getKOBACOMediaVendorMapping(){
        // Media_Code__c, 
        List<MediaVendorMapping__c> result =
            [SELECT Id, MediaVendor__r.Id, Media__r.Id, Media__r.MediaType__c,MediaCode__r.Name
                FROM MediaVendorMapping__c
            WHERE MediaVendor__r.Name like '%한국방송%'
            AND Media__r.MediaType__c IN ('TV','Radio')];
        if (result.size() == 0){
            throw new AuraHandledException('No KOBACO Data!');
        }

        String format = '{0}-{1}';
        Map<String, MediaVendorMapping__c> returMap = new Map<String, MediaVendorMapping__c>();
        for(MediaVendorMapping__c d :  result){
            String k = String.format(format, new List<String>{d.MediaVendor__r.Id, d.Media__r.MediaType__c});
            if(returMap.containsKey(k)) continue;
            returMap.put(k, d);
        }

        return returMap;
    }
}