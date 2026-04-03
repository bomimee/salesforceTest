/**
 * @description       :
 * @author            : JangJunHee
 * @group             :
 * @last modified on  : 11-19-2024
 * @last modified by  : geonsang.park@sobetec.com
**/
public with sharing class SearchForBuyerController {
    public SearchForBuyerController() {

    }

    @AuraEnabled
    public static List<String> getAgencyList() {
        List<String> result = Commons.fetchPicklist('Client__c', 'Agency__c');
        result.add(0, 'All');
        return result;
    }

    @AuraEnabled
    public static Map<String, Object> getSearchData(Integer year, Integer month, String SearchCampaignName, String mediaType, String vendorId, String range, String ioStatus, String clientId, String agency, String productId, String mediaId, String isOrderBy) {
        Integer numberOfDays;
        Date lastDayOfMonth;
        Date startDayOfMonth;
        if(String.isNotBlank(isOrderBy)){
            isOrderBy = isOrderBy.removeEnd(', ');
        }
        if(month == 99) {
            numberOfDays = Date.daysInMonth(year, 12);
            lastDayOfMonth = Date.newInstance(year, 12, numberOfDays);
            Integer startNumberOfDays = Date.daysInMonth(year, 1);
            Date startLastDayOfMonth = Date.newInstance(year, 1, startNumberOfDays);
            startDayOfMonth = startLastDayOfMonth.toStartOfMonth();
        } else {
            numberOfDays = Date.daysInMonth(year, month);
            lastDayOfMonth = Date.newInstance(year, month, numberOfDays);
            startDayOfMonth = lastDayOfMonth.toStartOfMonth();
        }
        System.debug(ioStatus);
        // get media plan list with conditions
        String strSql = '\n  SELECT    ';
        strSql += '             Id, Name, Status__c, Cancel__c,  \n';
        strSql += '             MediaType__c, MediaSubtype__c, Media__c, Media__r.Name, \n';
        strSql += '             StartDate__c, EndDate__c, Description__c, \n';
        strSql += '             MediaGross__c, MediaNet__c, GrossCost__c, TotalActualCost__c, \n';
        strSql += '             ACType__c, AC__c, AgencyCommission__c, MC__c, MediaCommission__c,  \n';
        strSql += '             Position__c, CTC__c, Category__c,  \n';
        strSql += '             Campaign__c, Campaign__r.Name, Campaign__r.Disposed__c, \n';
        strSql += '             Client__c, Client__r.Name, \n';
        strSql += '             Product__c, Product__r.Name, \n';
        strSql += '             MediaVendorMapping__c, MediaVendorMapping__r.Name, MediaVendorMapping__r.MediaVendor__c, \n';
        strSql += '             Vendor__c, Vendor__r.Name, \n';
        strSql += '             Agency_Name__c, \n';
        strSql += '             Estimate__c, Estimate__r.Name, Estimate__r.Status__c, \n';
        strSql += '             ( \n';
        strSql += '                 SELECT Id, PlanDetailStatus__c, IO__c, IO__r.Status__c, IO__r.IO_Status__c, IO__r.Pre_Status__c FROM MediaPlanDetail__r \n';
        if(ioStatus == 'All'){
            strSql += '                 WHERE IO__r.Cancel__c = false \n';
        }
        strSql += '             ) \n';
        strSql += '          FROM MediaPlan__c \n';
        strSql += '          WHERE StartDate__c >= :startDayOfMonth AND StartDate__c <= :lastDayofMonth \n';
        if(ioStatus == 'All'){
            strSql += ' AND Status__c != \'Canceled\'';
        }

        //strSql += '          AND Status__c = \'' + CommonConstants.MEDIA_PLAN_STATUS_IN_PROGRESS + '\'';
        if(mediaType != '' && mediaType == 'All') {
            //strSql += '      AND MediaType__c IN (\'Magazine\',\'Newspaper\',\'Outdoor\',\'Cable TV\')';
        } else if(mediaType != '' && mediaType != 'All') {
            strSql += '      AND MediaType__c = :mediaType   ';
        }
        if(vendorId != '' && vendorId != null) {
            // strSql += '      AND Vendor__c = :vendorId';
            strSql += '      AND MediaVendorMapping__c  = :vendorId';
        }
        if(clientId != '' && clientId != null) {
            strSql += '      AND Client__c = :clientId';
        }
        if(agency != 'ALL' && agency != null && agency != '') {
            strSql += '      AND Agency_Name__c = :agency';
        }
        if(productId != '' && productId != null) {
            strSql += '      AND Product__c = :productId';
        }
        if(mediaId != '' && mediaId != null) {
            strSql += '      AND Media__c = :mediaId';
        }
        system.debug('SearchCampaignName : ' + SearchCampaignName);
        if(SearchCampaignName != '' && SearchCampaignName != null) {
            strSql += '      AND Campaign__r.Name LIKE \'%' + SearchCampaignName + '%\'';

        }

        strSql += '      AND MediaVendorMapping__r.IsSkipBuying__c = false ';
        if(String.isNotBlank(isOrderBy)){
            strSql += '\n ORDER BY ' + isOrderBy + '\n ';
        }else{
            strSql += '\n ORDER BY Campaign__r.Name ASC ';
        }

        System.debug(strSql);
        List<MediaPlan__c> mediaPlanList =  Database.query(strSql);

        // range
        List<MediaPlan__c> returnList = new List<MediaPlan__c>();
        if(range == CommonConstants.SEARCH_RANGE_HAS_IO) {
            for(MediaPlan__c mp : mediaPlanList) {
                if(mp.MediaPlanDetail__r != null) {
                    for(MediaPlanDetail__c mpd : mp.MediaPlanDetail__r) {
                        if(mpd.IO__c != null) {
                            returnList.add(mp);
                            break;
                        }
                    }
                }
            }
        }  else {
            returnList = mediaPlanList;
        }

        if (ioStatus != 'All'){
            returnList = SearchForBuyerController.applyIOStatus(returnList, ioStatus);
        }

        Map<String, Object> result = new Map<String, Object>();
        // 2023-10-05
        // List<String> mediaTypes = SearchForBuyerController.getPickListValuesIntoList();
        List<String> mediaTypes = new List<String>();
        mediaTypes.add('All');
        List<MediaType__C> returnedMediaTypes = Commons.getMediaType();
        for(MediaType__c type : returnedMediaTypes){
            mediaTypes.add(type.Name);
        }
        // mediaTypes.sort();
        result.put('objList', returnList);
        result.put('mediaTypes', mediaTypes);
        return result;
    }

    /**
     * get Sub Query conditions (MediaPlanDetail__r)
     */
    private static List<MediaPlan__c> applyIOStatus(List<MediaPlan__c> mediaPlanList, String ioStatus) {
        system.debug(ioStatus);
        List<MediaPlan__c> returnList = new List<MediaPlan__c>();
        if(String.isNotEmpty(ioStatus)) {
            for(MediaPlan__c mp : mediaPlanList) {
                if(mp.MediaPlanDetail__r != null) {
                    for(MediaPlanDetail__c mpd : mp.MediaPlanDetail__r) {
                        if(mpd.IO__c != null) {
                            if(mpd.IO__r.IO_Status__c == ioStatus) {
                                returnList.add(mp);
                                break;
                            }
                        }
                    }
                }
            }
        } else {
            returnList = mediaPlanList;
        }
        return returnList;
    }

     /**
     * get Sub Query conditions (MediaPlanDetail__r)
     */
    private static String getSubQueryCondition(String ioStatus) {
        String strSqlWhere = '\n WHERE MediaPlan__c != null';

        String statusCondition = (ioStatus == CommonConstants.IO_STATUS_DRAFT) ? CommonConstants.IO_STATUS_DRAFT :
        (ioStatus == CommonConstants.IO_STATUS_UNDER_APPROVAL) ? CommonConstants.IO_STATUS_UNDER_APPROVAL :
        (ioStatus == CommonConstants.IO_STATUS_VENDOR_CONFIRMED) ? CommonConstants.IO_STATUS_VENDOR_CONFIRMED : CommonConstants.IO_STATUS_CANCEL;

        strSqlWhere += '\n    AND IO__r.IO_Status__c = \'' + statusCondition + '\'';
        system.debug(strSqlWhere);
        return strSqlWhere;
    }

    @AuraEnabled
    public static List<MediaPlan__c> getMediaPlanInfoAndDetails(List<MediaPlan__c> mediaPlanList, String ioStatus){
        Set<Id> mediaPlanIdSet = new Set<Id>();
        for (MediaPlan__c mediaPlanObj : mediaPlanList) {
            if (mediaPlanObj.Id != null) {
                mediaPlanIdSet.add(mediaPlanObj.Id);
            }
        }

        String strSql = '\n   SELECT    ';
        strSql += '\n   Id, Name, StartDate__c, EndDate__c, Vendor__c,   ';
        strSql += '\n   ( ';
        strSql += '\n       SELECT Id, Name, MediaPlan__c, BillingMonth__c, ActualCost__c, PlanCost__c, Vendor__c,  Cancel__c, IsDisable__c, IsChecked__c, PlanDetailStatus__c, ';
        strSql += '\n       Description__c, Status__c, BookingMonth__c, PreviousOrderId__c, Campaign__c, MediaType__c,     ';
        strSql += '\n       PreviousIONo__c, IO__c, IO__r.Name, IO__r.Status__c, IO__r.IO_Status__c, IO__r.Pre_Status__c, IO__r.IsDisable__c, IO__r.SendDate__c, Order__c, Order__r.Name, CreatedDate, IO__r.Description__c      ';
        strSql += '\n       FROM MediaPlanDetail__r      ';
        if(ioStatus != 'All') {
            strSql +=           getSubQueryCondition(ioStatus);
        }
        strSql += '\n   Order By CreatedDate, BookingMonth__c';
        strSql += '\n   ) ';
        strSql += '\n   FROM MediaPlan__c ';
        strSql += '\n   WHERE Id IN :mediaPlanIdSet ';
        strSql += '\n   Order By Id ';

        List<MediaPlan__c> planList =  Database.query(strSql);

        if (ioStatus != 'All'){
            planList = SearchForBuyerController.applyIOStatus(planList, ioStatus);
        }
        return planList;
    }

    @AuraEnabled
    public static String chkSendEmail(String recordIds) {
        String result = 'SUCCESS';
        List<String> ids = new List<String>();
        if(recordIds.contains(',')) {
            ids = recordIds.split(',');
        } else {
            ids.add(recordIds);
        }
       system.debug('ids : ' + ids);
        List<IO__c> IOList = [SELECT Id, IO_Generate__c FROM IO__c WHERE Id IN :ids];
        Set<String> IOGIds = new Set<String>();
        for(IO__c io : IOList) {
            if(io.IO_Generate__c != null) {
                IOGIds.add(io.IO_Generate__c);
            }
            system.debug('io : ' + io.IO_Generate__c);

        }
        if(IOGIds != null) {
            List<InboundEmailHistory__c> IEHList = [SELECT Id, IO_Generate__c, HasReceived__c FROM InboundEmailHistory__c WHERE Cancel__c = false AND IO_Generate__c IN :IOGIds];
            for(InboundEmailHistory__c IEH : IEHList) {
                if(!IEH.HasReceived__c) {
                    result = 'FAIL';
                }
            }
        }

        return result;
    }



    @AuraEnabled
    public static List<fileInfoList> getIOFiles(List<MediaPlanDetail__c> planDetails){
        //List<fileInfo> fileInfoList = new List<fileInfo>();
        List<fileInfoList> fInfoList = new List<fileInfoList>();
        Set<String> ioIds = new Set<String>();
        if(planDetails.size() > 0) {
            for(MediaPlanDetail__c mpd : planDetails) {
                if(mpd.IO__c != null) {
                    ioIds.add(mpd.IO__c);
                }
            }
            if (!ioIds.isEmpty()) {
                Map<String, List<ContentDocumentLink>> cdlMap = new Map<String, List<ContentDocumentLink>>();
                List<ContentDocumentLink> cdAlllList = [SELECT ContentDocumentId, LinkedEntityId FROM ContentDocumentLink WHERE LinkedEntityId IN :ioIds];
                Set<String> documentIds = new Set<String>();
                for(ContentDocumentLink cdl : cdAlllList) {
                    documentIds.add(cdl.contentDocumentId);
                    if(cdlMap.get(cdl.LinkedEntityId) != null) {
                        List<ContentDocumentLink> getCdlList = cdlMap.get(cdl.LinkedEntityId);
                        getCdlList.add(cdl);
                        cdlMap.put(cdl.LinkedEntityId, getCdlList);
                    } else {
                        List<ContentDocumentLink> setCdlList = new List<ContentDocumentLink>();
                        setCdlList.add(cdl);
                        cdlMap.put(cdl.LinkedEntityId, setCdlList);
                    }
                }
                List<ContentVersion> cvLists = new List<ContentVersion>();
                // 2024-01-10
                // cvLists = [ SELECT id, Title, ContentSize, ContentDocumentId, FileExtension, CreatedDate
                //             FROM ContentVersion
                //             WHERE ContentDocumentId IN :documentIds AND Trading_statement__c = TRUE
                //         ];
                cvLists = [ SELECT id, Title, ContentSize, ContentDocumentId, FileExtension, CreatedDate
                    FROM ContentVersion
                    WHERE ContentDocumentId IN :documentIds];
                Map<String, ContentVersion> getDocs = new Map<String, ContentVersion>();
                if(cvLists != null) {
                    for(ContentVersion cv : cvLists) {
                        getDocs.put(cv.ContentDocumentId, cv);
                    }
                }
                Map<String, List<ContentVersion>> finalCV = new Map<String, List<ContentVersion>>();
                for(String key : cdlMap.keySet()) {
                    List<ContentDocumentLink> getCdlList = cdlMap.get(key);
                    List<ContentVersion> settingCV = new LIst<ContentVersion>();
                    Set<String> cdIdSet = new Set<String>();
                    for(ContentDocumentLink cdl : getCdlList) {

                        if(getDocs.get(cdl.ContentDocumentId) != null) {
                            ContentVersion cvByDoc = getDocs.get(cdl.ContentDocumentId);
                            settingCV.add(cvByDoc);
                        }
                    }
                    finalCV.put(key, settingCV);
                }

                for(MediaPlanDetail__c mpd : planDetails) {
                    if(mpd.IO__c != null) {
                        //List<ContentDocumentLink> cdlList = [SELECT ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId = :mpd.IO__c];
                        List<ContentVersion> cvList = new List<ContentVersion>();
                        cvList = finalCV.get(mpd.IO__c);
                        List<fileInfo> infoList = new List<fileInfo>();
                        // 2024-01-09
                        if(cvList != null  && cvList.size() != 0) {
                            for(ContentVersion cv : cvList) {
                                fileInfo fileInfo = new fileInfo(mpd.Id, cv.Title, cv.contentdocumentId);
                                infoList.add(fileInfo);
                            }

                        } else {
                            fileInfo fileInfo = new fileInfo(mpd.Id,'','');
                            infoList.add(fileInfo);
                        }
                        fileInfoList infoListById = new fileInfoList(mpd.Id, infoList);
                        system.debug(mpd.id);
                        fInfoList.add(infoListById);
                    }
                }
            }
        }
        return fInfoList;
    }

    @AuraEnabled
    public static void updateContentVersion(List<Map<String, String>> files){
        for(Map<String, String> f : files) {
            String contentId = f.get('contentVersionId');
            String documentId = f.get('documentId');
            String fileName = f.get('name');

            ContentVersion cv = [SELECT Id, Trading_statement__c FROM ContentVersion WHERE Id = :contentId];
            cv.Trading_statement__c = true;
            update cv;
        }
    }

    @AuraEnabled
    public static Map<String, Object> deleteContent(String recordId, String content) {
        Map<String, Object> result = new Map<String, Object>();

        if(String.isNotBlank(content)) {
            // content document 삭제여부 확인 필요.
            List<ContentDocument> contentList = [SELECT Id FROM ContentDocument WHERE Id = :content];
            if(contentList.size() > 0) {
                delete contentList;
                result.put('content', contentList[0]);
            }
            result.put('status', 'SUCCESS');
        } else {
            result.put('status', 'ERROR');
            result.put('status', 'content : ['+content+']');
        }

        return result;
    }

    @AuraEnabled
    public static String saveDescription(String IOId, String description){
        String result = 'SUCCESS';
        try {
            IO__c io = [SELECT Id, Description__c FROM IO__c WHERE Id = :IOId];
            io.Description__c = description;
            update io;
        } catch (exception e) {
            result = e.getMessage();
        }
        return result;

    }


    @AuraEnabled
    public static String checkVendor(List<MediaPlanDetail__c> mediaPlanDetailList){
        String result = '';


        return result;

    }

    public static List<String> getPickListValuesIntoList(){
        List<String> pickListValuesList= new List<String>();
         Schema.DescribeFieldResult fieldResult = Media__c.MediaType__c.getDescribe();
         List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
         for( Schema.PicklistEntry pickListVal : ple){
             pickListValuesList.add(pickListVal.getLabel());
         }
         return pickListValuesList;
     }

    public class fileInfoList {
        @AuraEnabled
        public String detailId {get;set;}
        @AuraEnabled
        public List<fileInfo> fInfo {get;set;}

        public fileInfoList(String detailId, List<fileInfo> fInfo){
            this.detailId  = detailId;
            this.fInfo  = fInfo;
        }
    }
    public class fileInfo {
        @AuraEnabled
        public String detailId {get;set;}
        @AuraEnabled
        public String title {get;set;}
        @AuraEnabled
        public String documentId {get;set;}


        public fileInfo(String detailId, String title, String documentId){
            this.detailId  = detailId;
            this.title  = title;
            this.documentId  = documentId;
        }
    }

    // 2023-11-21
    @AuraEnabled
    public static Integer getRowsPerPageFromKey(String key) {
        return Commons.getRowsPerPageFromKey(key);
    }

    // 2024-01-09
    @AuraEnabled
    public static Integer getStartYear() {
        return CommonConstants.START_YEAR;
    }

    @AuraEnabled
    public static List<SortWrapper> getSortList(){
        SortingList__mdt slList = [SELECT Label ,MDFSortingList__c, MPSortingList__c, SearchForBuyerSortingList__c FROM SortingList__mdt WHERE Label ='FieldList'];
        List<String> mpSortList = new List<String>();
        String splitString = slList.SearchForBuyerSortingList__c;
        if(splitString != null && splitString != ''){
            mpSortList = splitString.split(',');
        }
        List<SortWrapper> swList = new List<SortWrapper>();
        Map<String, Schema.SObjectField> apiFieldMap = Schema.MediaPlan__c.SObjectType.getDescribe().fields.getMap();
        for(String apiName : apiFieldMap.keySet()){
            Schema.SobjectField fieldResult = apiFieldMap.get(apiName);
            for(String field : mpSortList){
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