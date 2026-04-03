/**
 * Control Campaign & Billing Tab on the Campaign
 */
public with sharing class CampaignListController {

    @AuraEnabled
    public static Boolean getIsEditUnable() {
        Boolean retVal = false;
        User loginUser = [SELECT UserRole.Name FROM User WHERE Id = :UserInfo.getUserId()];

        // Uneditable roles
        Set<String> editUnableRoleSet = new Set<String>(System.label.EditUnableRoles.split(','));

        // Uneditable profile
        Id profileId = UserInfo.getProfileId();
        String profileName = [Select Id,Name from Profile where Id=:profileId].Name;
        profileName = profileName.substring(0,profileName.indexOf(' '));

        if (editUnableRoleSet.contains(profileName)){
            retVal = true;
        }

        return retVal;
    }

    /**
     * Get campaign list
     * 
     * @param  strMonth   
     * @param  endMonth     
     * @param  searchType    
     * @param  orderBy      
     * @param  client       
     * @param  product      
     * @param  campaignName       
     * @param  cancelType   
     * @param  serLimit     
     * @param  campaignOwner     
     * @param  recordType
     * @return              
     */
    @AuraEnabled
    public static List<Campaign__c> getCampaigns(String strMonth,
                                                 String endMonth,
                                                 String searchType,
                                                 String orderBy,
                                                 String client,
                                                 String product,
                                                 String campaignName,
                                                 String cancelType,
                                                 Integer serLimit,
                                                 String campaignOwner,
                                                 String recordType) {

        // 검색 조건(실행월)
        // only start date - campaign start month >= monthFirstDate
        // only end date - campaign end month <= monthLastDate
        // start date & end date - campaign start month >= monthFirstDate && campaign end month <= monthLastDate
        Date monthFirstDate = null;
        Date monthLastDate = null;
        Date SearchStrDate = null;
        Date SearchEndDate = null;
        if (String.isNotBlank(strMonth)) {
            Date monthDate = Date.valueOf(strMonth);
            // 검색조건 start date의 Month의 첫번째 날
            monthFirstDate = Date.newinstance(monthDate.year(), monthDate.month(), 1);
            // 검색조건 start date의 Month의 마지막 날
            // monthLastDate = Date.newinstance(monthDate.year(), monthDate.month() + 1, 0);

            // Date findEndDate = Date.valueOf(strMonth);
            // SearchEndDate = Date.newinstance(findEndDate.year(), findEndDate.month() + 1, 0);
        }
        System.debug(recordType);
        System.debug(orderBy);
        if (String.isNotBlank(endMonth)) {
            Date monthDate = Date.valueOf(endMonth);
            // 검색조건 end date의 Month의 마지막 날
            monthLastDate = Date.newinstance(monthDate.year(), monthDate.month() + 1, 0);

            // Date findStrhDate = Date.valueOf(endMonth);
            // SearchStrDate = Date.newinstance(findStrhDate.year(), findStrhDate.month() , 1);
        }

        List<Client__c> clientList = [SELECT Id FROM Client__c];

        String strSql = 'SELECT';
        strSql += '\n    Id,Name,Client__c,Client__r.Name,EndDate__c,StartDate__c,Cancel__c,RecordType.Name, Owner.Name, Disposed__c, Product__c, Product__r.Name,'; // 2025-11-20 : Product 추가
        strSql += '\n    (';
        strSql += '\n        SELECT';
        strSql += '\n            Id,Name,Media__r.Name,StartDate__c,EndDate__c, Status__c,TotalActualCost__c, Cancel__c, ExistsPlanDetail__c ';
        strSql += '\n            ,IO__c,Estimate__c,Estimate__r.Name,Estimate__r.EstimateCreated__c,Billed__c, Campaign__r.Id, Estimate__r.Status__c ,OrderRequestCan__c,IsApproval__c ';
        strSql += '\n        FROM';
        strSql += '\n            MediaPlans__r';
        strSql += '\n        ORDER BY';
        strSql += '\n            Estimate__c NULLS LAST,';
        strSql += '\n            CreatedDate, Name';
        strSql += '\n    ),';
        strSql += '\n   (';
        strSql += '\n        SELECT';
        strSql += '\n           Id, Name, PlanDetailStatus__c, Status__c, MediaPlan__r.name, MediaPlan__r.Id, Campaign__r.Id';
        strSql += '\n        FROM';
        strSql += '\n           MediaPlanDetail__r';
        strSql += '\n   )';
        strSql += '\nFROM';
        strSql += '\n    Campaign__c';
        strSql += getQueryCondition(strMonth, endMonth, searchType, client, product, campaignName, campaignOwner, cancelType, recordType);
        strSql += '\nORDER BY';
        strSql += getQueryOrderBy(orderBy);
        strSql += '\n    BuyingBriefNo__c';
        if (serLimit != null) {
            strSql += '\nLIMIT ' + serLimit;
        }        
        System.debug(strSql);
        List<Campaign__c> campaignList =  Database.query(strSql);

        List<Id> mediaPlanIdList = new List<Id>();

        for (Campaign__c campaignObj : campaignList) {
            for (MediaPlan__c mediaPlanObj : campaignObj.MediaPlans__r) {
                mediaPlanIdList.add(mediaPlanObj.Id);
            }
        }        
        return campaignList;
    }

    // @AuraEnabled
    // public static String xaxisCheck(String campaignId) {
    //     User loginUser = [SELECT UserRole.Name, Division FROM User WHERE Id = :UserInfo.getUserId()];
    //     List<Campaign__c> campaignList = [SELECT Agency__c FROM Campaign__c WHERE Id = :campaignId LIMIT 1];
    //     // 編集できないロールのセット
    //     Set<String> editUnableXARoleSet = new Set<String>{'XA_Planner','XA_Manager','XA_Associate Director',
    //                                                       'XA_Director','XA_Partner','XA_MD','XAXIS'};
    //     if (String.isNotBlank(loginUser.UserRole.Name) && editUnableXARoleSet.contains(loginUser.UserRole.Name)
    //         && !campaignList.isEmpty() && campaignList[0].Agency__c!='XAXIS') {
    //         System.debug(campaignList);
    //         return 'Xaxis';
    //     }
    //     return '';
    // }

    @AuraEnabled
    public static String authorityCheck(String campaignId) {
        List<Campaign__c> campaignList = [SELECT Client__c FROM Campaign__c WHERE Id = :campaignId];
        if (campaignList.isEmpty()) {
            return 'ERROR';
        }
        List<Client__c> clientList = [SELECT Id FROM Client__c WHERE Id = :campaignList[0].Client__c];
        if (clientList.isEmpty()) {
            return 'ERROR';
        }
        return 'SUCCESS';
    }

    @AuraEnabled(cacheable=true)
    public static Boolean isAdminUser() {
        Integer count = [
            SELECT id
            FROM user
            WHERE Profile.Name = 'System Administrator'
            AND id = :UserInfo.getUserId()
        ].size();
        return count > 0 ? true : false;
    }


    /**
     * Where Sql
     */
    private static String getQueryCondition(String strMonth, String endMonth, String searchType, String client, String product, String campaignName, String campaignOwner, String cancelType, String recordType) {
        String strSqlWhere = '\nWHERE';
        strSqlWhere += '\n    Client__c IN :clientList';

        if (String.isNotBlank(searchType) && searchType == C_SEARCH_TYPE_ONLY_MYSELF) {
            strSqlWhere += '\n    AND (OwnerId = \'' + System.UserInfo.getUserId() + '\')';
        }
        if (String.isNotBlank(strMonth) && String.isNotBlank(endMonth)) {
            strSqlWhere += '\n    AND (StartDate__c >= :monthFirstDate AND EndDate__c <= :monthLastDate)';
        } else if (String.isNotBlank(strMonth)) {
            // strSqlWhere += '\n    AND (StartDate__c >= :monthFirstDate AND EndDate__c <= :SearchEndDate)';
            strSqlWhere += '\n    AND (StartDate__c >= :monthFirstDate)';
        } else if (String.isNotBlank(endMonth)) {
            // strSqlWhere += '\n    AND (StartDate__c >= :SearchStrDate AND EndDate__c <= :monthLastDate)';
            strSqlWhere += '\n    AND (EndDate__c <= :monthLastDate)';
        }
        
        // campaign Type
        if(String.isNotBlank(recordType)){
            if(recordType == 'ALL'){
                strSqlWhere += '';
            }else{
                strSqlWhere += '\n    AND RecordType.Name =:recordType ';
            }            
        }
        // client
        if (String.isNotBlank(client)) {
            strSqlWhere += '\n    AND Client__c = :client';
        }
        // product
        if (String.isNotBlank(product)) {
            strSqlWhere += '\n    AND Product__c = :product';
        }
        // Name
        if (String.isNotBlank(campaignName)) {
            strSqlWhere += '\n    AND Name LIKE \'%' + String.escapeSingleQuotes(campaignName) + '%\'';
        }
        // Owner
        if (String.isNotBlank(campaignOwner)) {
            strSqlWhere += '\n    AND OwnerId = :campaignOwner';
        }
        // Is Cancelled
        if(cancelType == C_SEARCH_NOT_CANCEL) {
            strSqlWhere += '\n    AND Cancel__c = FALSE AND Disposed__c = FALSE ';
        } else if(cancelType == C_SEARCH_CANCELED) {
            strSqlWhere += '\n    AND Cancel__c = TRUE AND Disposed__c = FALSE ';
        } else if(cancelType == C_SEARCH_DISPOSED){
            strSqlWhere += '\n    AND Disposed__c = TRUE ';
        }
        return strSqlWhere;
    }

     /**
     * Order By Sql
     */
    private static String getQueryOrderBy(String orderBy) {
        String strSqlOrderBy = '';

        if (C_ORDERBY_RECENTLY_VIEWED == orderBy) {
            // 2023-11-10 수정
            // strSqlOrderBy += '\n    LastViewedDate desc NULLS LAST, StartDate__c,';
            strSqlOrderBy += '\n    LastViewedDate desc NULLS LAST,';
        } 
        // else if (C_ORDERBY_CLIENT == orderBy) {
        //     strSqlOrderBy += '\n    Client__r.Name,';
        // } 
        else if (C_ORDERBY_START == orderBy) {
            strSqlOrderBy += '\n    StartDate__c, Name,';
        } else if (C_ORDERBY_CAMPAIGN_NAME == orderBy) {
            strSqlOrderBy += '\n    Name,';
        }
        
        return strSqlOrderBy;
    }

    // seaConSearchType
    private static final String C_SEARCH_TYPE_ONLY_MYSELF = '1';
    private static final String C_SEARCH_TYPE_ALL = '2';

    // order by
    private static final String C_ORDERBY_RECENTLY_VIEWED = '1';
    private static final String C_ORDERBY_START = '2';
    private static final String C_ORDERBY_CAMPAIGN_NAME = '3';

    // campaignTypes
    // private static final String C_WHERE_RECORDNAME_CAMPAIGN = '1';
    // private static final String C_WHERE_RECORDNAME_FEE = '2';

    // cancel
    private static final String C_SEARCH_NOT_CANCEL = '1';
    private static final String C_SEARCH_CANCELED = '2';
    private static final String C_SEARCH_DISPOSED = '4';

    // 2023-11-22
    @AuraEnabled
    public static Integer getRowsPerPageFromKey(string key) {
        return Commons.getRowsPerPageFromKey(key);
    }
}