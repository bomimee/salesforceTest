/**
 * @description       :
 * @author            : GeonSang.Park@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 10-08-2024
 * @last modified by  : geonsang.park@sobetec.com
**/
public with sharing class MdfController {

    @AuraEnabled
    public static List<SObject> getMDF( String product,
                                        String client,
                                        String campaign,
                                        String estimate,
                                        String seaConAgencyType,
                                        String strMonth,
                                        String seaItemNo,
                                        String seaConSearchType,
                                        String seaDisplayType,
                                        String billingDetailStatus,
                                        String billedType,
                                        String searchBNO,
                                        String searchBDNO,
                                        String mediaType,
                                        String billingHold,
                                        String isOrderBy
                                        ) {
        Boolean canceled = billingDetailStatus == 'Cancelled' ? true: false;
        // 검색 조건(실행월)
        // Date monthFirstDate = null;
        // Date monthLastDate = null;
        Integer BillingYear = null;
        Integer BillingMonth = null;
        if(String.isNotBlank(isOrderBy)){
            if(isOrderBy.contains('BillingMonth__c desc,')){
                isOrderBy.replace('BillingMonth__c desc', 'BillingYear__c desc, BillingMonth__c desc,');
            }
            else if(isOrderBy.contains('BillingMonth__c asc,')){
                isOrderBy.replace('BillingMonth__c asc', 'BillingYear__c asc, BillingMonth__c asc,');
            }
            if(isOrderBy.contains('BookingMonth__c desc,')){
                isOrderBy.replace('BookingMonth__c desc', 'BookingYear__c desc, BookingMonth__c desc,');
            }
            else if(isOrderBy.contains('BookingMonth__c asc,')){
                isOrderBy.replace('BookingMonth__c asc', 'BookingYear__c asc, BookingMonth__c asc,');
            }
            isOrderBy = isOrderBy.removeEnd(', ');
        }
        System.debug(isOrderBy);
        if (String.isNotBlank(strMonth)) {
            Date monthDate = Date.valueOf(strMonth);
            BillingYear = monthDate.year();
            BillingMonth = monthDate.month();
            // monthFirstDate = Date.newinstance(monthDate.year(), monthDate.month(), 1);
            // monthLastDate = Date.newinstance(monthDate.year(), monthDate.month() + 1, 0);
        }
        List<SObject> returnObjectList = new List<SObject>();
        String strSql = 'SELECT';
        strSql += getBasicQuery();
        strSql += '\n FROM ';
        strSql += '\n     BillingDetail__c ';
        strSql += getQueryCondition(client, campaign, estimate, seaConAgencyType, strMonth, product, seaItemNo, seaConSearchType, seaDisplayType, billingDetailStatus, billedType, searchBNO, searchBDNO, mediaType, billingHold, isOrderBy);
        System.debug(strSql);
        List<BillingDetail__c> billingDetailList =  Database.query(strSql);
        for(BillingDetail__c billingDetailObj : billingDetailList){
            returnObjectList.add(billingDetailObj);
        }

        return returnObjectList;
    }

    private static String getBasicQuery(){
        String strSql = '\n   Id, Name, cancel__c, FM_Billed__c, Status__c, ';
        strSql += '\n       Billing__c, Billing__r.Name, Vendor_Name__c, ';
        strSql += '\n       MediaPlan__r.Client__c, MediaPlan__r.Client__r.Name, MediaPlan__r.Client__r.Client_Code__c, BillingClient__c, MediaPlan__r.Media__r.Media_Type__r.noMdfCreate__c, ';
        strSql += '\n       MediaPlan__r.Campaign__r.Name, MediaPlan__r.Campaign__r.Product__c, MediaPlan__r.Campaign__r.Product__r.name, ';
        strSql += '\n       MediaPlan__r.Campaign__r.RecordType.Name, ClientName__c, MediaPlan__r.Campaign__r.Disposed__c, Media_Comm_Refundable__c,';
        strSql += '\n       MediaPlan__r.Media__r.Name, MediaPlan__r.Name, ';
        strSql += '\n       BillingYear__c, BillingMonth__c, BookingYear__c, BookingMonth__c, StartDate__c, EndDate__c, ';
        strSql += '\n       BillingCost__c, ActualCost__c, FM_CampaignName__c, Media_Name_MSA__c, MediaType__c, Media_Name__c, ';
        strSql += '\n       AgencyCommissionForActual__c, AgencyCommissionForBilling__c, FM_Client__c,  ';
        strSql += '\n       MediaCommissionForActual__c, MediaCommissionForBilling__c, FM_Vendor__c, Vendor_Name_New__c,  ';
        strSql += '\n       LineCheck__c, ObjectName__c, Generated__c, MDFGeneratedDate__c, ';
        strSql += '\n       RecordTypeName__c, Agency__c, BillingType__c, BillingHold__c, ';
        strSql += '\n       MediaPlanDetail__r.Agency__c, MediaPlanDetail__r.Vendor__r.Vendor_Code__c, MediaPlanDetail__r.Vendor__r.Name, ';
        strSql += '\n       Credit_Note__c, IsMerged__c ';

        return strSql;
    }

    private static String getQueryCondition(String client,
                                            String campaign,
                                            String estimate,
                                            String seaConAgencyType,
                                            String strMonth,
                                            String product,
                                            String seaItemNo,
                                            String seaConSearchType,
                                            String seaDisplayType,
                                            String billingDetailStatus,
                                            String billedType,
                                            String searchBNO,
                                            String searchBDNO,
                                            String mediaType,
                                            String billingHold,
                                            String isOrderBy) {
        String strSqlWhere = '\nWHERE ';
        // strSqlWhere += '\n (Agency__c = :seaConAgencyType ) AND (Vendor_Name__c != null)';
        strSqlWhere += '\n (MediaPlanDetail__r.Agency__c = :seaConAgencyType ) AND (Vendor_Name__c != null) ';
        // AND (MediaPlan__r.Campaign__r.Disposed__c = false)

         if (String.isNotBlank(seaDisplayType) && seaDisplayType != 'All') {
            strSqlWhere += '\n   AND ( ';
            if (seaDisplayType == 'Sending') {
                strSqlWhere += '\n            Generated__c = false ';
            } else{
                strSqlWhere += '\n            Generated__c = true ';
            }
            strSqlWhere += '\n        ) ';
        }

        if(seaConSearchType != 'All'){ // seaConSearchType - All, Accrual, Billing, Prebill
            strSqlWhere += '\n AND (BillingType__c = :seaConSearchType )';
        }
        // client
        if (String.isNotBlank(client)) {
            strSqlWhere += '\n   AND (MediaPlan__r.Client__c = :client) ';
        }

        // campaign
        if (String.isNotBlank(campaign)) {
            strSqlWhere += '\n    AND (MediaPlan__r.Campaign__r.Name LIKE \'%' + String.escapeSingleQuotes(Campaign) + '%\')';
        }

        // Media type
        if(mediaType != 'All'){
            strSqlWhere += '\n AND (MediaType__c  = :mediaType )';
        }

        // startMonth
        if (String.isNotBlank(strMonth)) {
            // Date monthDate = Date.valueOf(strMonth);
            // Integer BillingYear = monthDate.year();
            // Integer BillingMonth = monthDate.month();
            // strSqlWhere += '\n AND (StartDate__c <= :monthLastDate AND EndDate__c >= :monthFirstDate) AND (StartDate__c != null) ';
            strSqlWhere += '\n AND (BillingYear__c = :BillingYear AND BillingMonth__c = :BillingMonth) ';
        }

        // Product
        if (String.isNotBlank(product)) {
            strSqlWhere += '\n    AND (MediaPlan__r.Campaign__r.Product__c = :product) ';
            // strSqlWhere += '\n    AND (MediaPlan__r.Campaign__r.Product__c = :product OR MediaPlan__r.EstimateHistory__r.Estimate__r.Campaign__r.Product__c = :product) ';
        }

        // Media Plan Name
        if (String.isNotBlank(seaItemNo)) {
            strSqlWhere += '\n    AND (MediaPlan__r.Name LIKE \'%' + String.escapeSingleQuotes(seaItemNo) + '%\')';
        }

        // Billing Detail No.
        if (String.isNotBlank(searchBDNO)) {
            strSqlWhere += '\n    AND (Name LIKE \'%' + String.escapeSingleQuotes(searchBDNO) + '%\')';
        }

        // Billing No.
        if (String.isNotBlank(searchBNO)) {
            strSqlWhere += '\n    AND (Billing__r.Name LIKE \'%' + String.escapeSingleQuotes(searchBNO) + '%\')';
        }

         // billingDetailStatus
        if (billingDetailStatus != 'All' && String.isNotBlank(billingDetailStatus)) {
            if (billingDetailStatus == 'Actualized'){
                strSqlWhere += '\n    AND Status__c = \'Actualized\'';
            }
            else if(billingDetailStatus == 'Billing Accepted'){
                strSqlWhere += '\n    AND Status__c = \'Billing Accepted\'';
            }
            else if(billingDetailStatus == 'Cancelled'){
                strSqlWhere += '\n    AND cancel__c = true';
            }
            else if(billingDetailStatus == 'Client Approval'){
                strSqlWhere += '\n    AND Status__c = \'Client Approval\'';
            }
            else if(billingDetailStatus == 'Finance Approval'){
                strSqlWhere += '\n    AND Status__c = \'Finance Approval\'';
            }
            else if(billingDetailStatus == 'Manager Approval'){
                strSqlWhere += '\n    AND Status__c = \'Manager Approval\'';
            }
            else{
                strSqlWhere += '\n    AND Status__c LIKE  \'%' + String.escapeSingleQuotes('Approval') + '%\'';
            }
        }else if(billingDetailStatus == 'All' && String.isNotBlank(billingDetailStatus)){
            strSqlWhere += '\n    AND (cancel__c = false OR ( Cancel__c = true AND Generated__c = true)) ';
        }



        // billed Type
        if (billedType != 'All' && String.isNotBlank(billedType)) {
            Boolean isBilled = billedType == 'Billed' ? true : false;
            strSqlWhere += '\n    AND FM_Billed__c = ' + isBilled;
        }

        // billingHold
        if (billingHold != 'All' && String.isNotBlank(billingHold)) {
            strSqlWhere += '\n    AND BillingHold__c = ' + billingHold;
        }

        // Media Type의 Is Not MDF Create 필드의 값이 False인 경우에만 쿼리
        strSqlWhere += '\n    AND MediaPlan__r.Media__r.Media_Type__r.noMdfCreate__c = false';

        //strSqlWhere += '\n    AND IsMerged__c = false ';
        strSqlWhere += '\n AND ((MediaPlan__r.IsMerged__c = true and IsMerged__c = true) OR (MediaPlan__r.IsMerged__c = false and IsMerged__c = false) OR (MediaPlan__r.IsMerged__c = true and IsMerged__c = false and Credit_Note__c = true))';
        if(String.isNotBlank(isOrderBy)){
            strSqlWhere += '\n ORDER BY ' + isOrderBy;
        }else{
            strSqlWhere += '\n ORDER BY Name, StartDate__c' ;
        }
        return strSqlWhere;
    }

    @AuraEnabled
    public static String generateCheck(String strId) {
        strId = strId.substringBeforeLast('_');
        List<Id> idList = strId.split('_');
        List<BillingDetail__c> billingDetailList = [
            SELECT
                Id,Name
            FROM
                BillingDetail__c
            WHERE
                Id = :idList
                AND Status__c != :CommonConstants.BILLING_STATUS_BILLING_ACCEPTED
        ];
        if (!billingDetailList.isEmpty()) {
            return 'Can not generated MDF of this Billing Detail[' + billingDetailList[0].Name + '], because start month has already changed.';
        }
        return '';
    }

    @AuraEnabled
    public static List<Agency__c> fetchAgencyList() {
        return Commons.getAgency();
        // return Commons.fetchPicklist('Client__c', 'Agency__c');
    }

    @AuraEnabled
    public static List<MediaType__C> fetchMediatypeList() {
        return Commons.getMediaType();

    }

    // 2023-11-22
    @AuraEnabled
    public static Integer getRowsPerPageFromKey(string key) {
        return Commons.getRowsPerPageFromKey(key);
    }

    @AuraEnabled
    public static List<SortWrapper> getSortList(){
        SortingList__mdt slList = [SELECT Label ,MDFSortingList__c FROM SortingList__mdt WHERE Label ='FieldList'];
        List<String> mdfSortList = new List<String>();
        String splitString = slList.MDFSortingList__c;
        if(splitString != null && splitString != ''){
            mdfSortList = splitString.split(',');
        }
        List<SortWrapper> swList = new List<SortWrapper>();
        Map<String, Schema.SObjectField> apiFieldMap = Schema.BillingDetail__c.SObjectType.getDescribe().fields.getMap();
        for(String apiName : apiFieldMap.keySet()){
            Schema.SobjectField fieldResult = apiFieldMap.get(apiName);
            for(String field : mdfSortList){
                if(fieldResult.getDescribe().getName().equals(field)){
                    SortWrapper sw = new SortWrapper();
                    sw.Label = fieldResult.getDescribe().getLabel();
                    sw.Value = field;
                    swList.add(sw);
                }
            }
        }
        return swList;
    }

    public class SortWrapper{
        @AuraEnabled public String Label {get;set;}
        @AuraEnabled public String Value {get;set;}
    }
}