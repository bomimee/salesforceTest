/**
 * @description       : 
 * @author            : JangJunHee
 * @group             : 
 * @last modified on  : 02-03-2026
 * @last modified by  : JangJunHee
**/
public with sharing class SearchOrderController {
    public SearchOrderController() {}
    // wrapper class
    public class SearchCondition{
        @AuraEnabled public Boolean isExistDetailCondition {get;set;}

        @AuraEnabled public String searchType {get;set;}
        @AuraEnabled public String mediaPlanNo {get;set;}
        @AuraEnabled public String mediaPlanStatus {get;set;}
        @AuraEnabled public String mediaPlanDetailNo {get;set;}
        @AuraEnabled public String mediaPlanDetailStatus {get;set;}

        @AuraEnabled public String mediaType {get;set;}
        // @AuraEnabled public Date startDate {get;set;}
        // @AuraEnabled public Date endDate {get;set;}
        @AuraEnabled public String startDateS {get;set;}
        @AuraEnabled public String startDateE {get;set;}
        @AuraEnabled public String endDateS {get;set;}
        @AuraEnabled public String endDateE {get;set;}
        
        @AuraEnabled public Campaign__c campaignObj {get;set;}
        @AuraEnabled public MediaPlan__c mediaPlanObj {get;set;}

        public SearchCondition(
            String searchType, String mediaPlanNo, String mediaPlanStatus, String mediaPlanDetailNo,
            String mediaPlanDetailStatus, String mediaType, String startDate, String endDate,
            Campaign__c campaignObj, MediaPlan__c mediaPlanObj
        ){
            System.debug(mediaPlanDetailStatus + ' :: mediaPlanDetailStatus');
            if(String.isNotBlank(mediaPlanDetailNo) || mediaPlanDetailStatus !='All'){ //String.isNotBlank(mediaPlanDetailStatus)
                this.isExistDetailCondition = true;
            }else{
                this.isExistDetailCondition = false;
            }

            this.searchType = searchType;
            this.mediaPlanNo = mediaPlanNo;
            this.mediaPlanStatus = mediaPlanStatus;
            this.mediaPlanDetailNo = mediaPlanDetailNo;
            this.mediaPlanDetailStatus = mediaPlanDetailStatus;

            this.mediaType = mediaType;
            if (String.isNotBlank(startDate)) {
                Integer startYear = Integer.valueOf(startDate.substring(0, 4));
                Integer startMonth = Integer.valueOf(startDate.substring(5, 7));
                Date startDateTypeDateS = Date.newinstance(startYear, startMonth, 1);
                this.startDateS = 
                    startDateTypeDateS.year() + '-'
                    + String.valueOf(startDateTypeDateS.month()).leftPad(2, '0') + '-'
                    + String.valueOf(startDateTypeDateS.day()).leftPad(2, '0');
                Date startDateTypeDateE = Date.newinstance(startYear, startMonth + 1, 0);

                this.startDateE = 
                    startDateTypeDateE.year() + '-'
                    + String.valueOf(startDateTypeDateE.month()).leftPad(2, '0') + '-'
                    + String.valueOf(startDateTypeDateE.day()).leftPad(2, '0');
            }
            if (String.isNotBlank(endDate)) {
                Integer endYear = Integer.valueOf(endDate.substring(0, 4));
                Integer endMonth = Integer.valueOf(endDate.substring(5, 7));
                Date endDateTypeDateS = Date.newinstance(endYear, endMonth, 1);
                this.endDateS = 
                    endDateTypeDateS.year() + '-'
                    + String.valueOf(endDateTypeDateS.month()).leftPad(2, '0') + '-'
                    + String.valueOf(endDateTypeDateS.day()).leftPad(2, '0');

                Date endDateTypeDateE = Date.newinstance(endYear, endMonth + 1, 0);
                this.endDateE = 
                    endDateTypeDateE.year() + '-'
                    + String.valueOf(endDateTypeDateE.month()).leftPad(2, '0') + '-'
                    + String.valueOf(endDateTypeDateE.day()).leftPad(2, '0');
            }
            this.campaignObj = campaignObj;
            this.mediaPlanObj = mediaPlanObj;
        }
    }

    // main method
    @AuraEnabled
    public static List<MediaPlan__c> getMediaPlans(
        String searchType, String mediaPlanNo, String mediaPlanStatus, String mediaPlanDetailNo,
        String mediaPlanDetailStatus, String mediaType, String startDate, String endDate,
        Campaign__c campaignObj, MediaPlan__c mediaPlanObj, String isOrderBy
    ){
        List<MediaPlan__c> mediaPlanList = new List<MediaPlan__c>();
        try {
            SearchCondition sc = new SearchCondition(
                searchType, mediaPlanNo, mediaPlanStatus, mediaPlanDetailNo,
                mediaPlanDetailStatus, mediaType, startDate, endDate,
                campaignObj, mediaPlanObj
            );

            mediaPlanList = getMediaPlan(sc, isOrderBy);

        } catch (Exception e) {
            System.debug(e.getMessage() + ' getMessage');
            System.debug(e.getLineNumber() + ' getLineNumber ');
            System.debug(e.getStackTraceString()+ ' getStackTraceString ');
            throw new AuraHandledException(e.getMessage());
        }
        return mediaPlanList;
    }

    // util method
    public static List<MediaPlan__c> getMediaPlan(SearchCondition sc, String isOrderBy){
        List<MediaPlan__c> returnMediaPlanList = new List<MediaPlan__c>();
        System.debug(sc + ' Search !!');
        System.debug('sc.mediaPlanObj ::: ' + sc.mediaPlanObj);
        try {
            String returnQuery = '';
            String strSql = 'SELECT \n';
            strSql += '     Id, Name, Status__c, Cancel__c, StartDate__c, EndDate__c, MediaVendorMapping__r.IsSkipBuying__c, MediaVendorMapping__r.MediaVendor__r.IsSkipBuying__c, \n ';
            strSql += '     MediaType__c, MediaSubtype__c, NewMediaType__c, NewMediaTypeId__c, MediaProduct__c, Media_Comm_Refundable__c, Campaign__r.OwnerId, \n ';
            strSql += '     MediaGross__c, MC__c, MediaNet__c, ACType__c, AC__c, AgencyCommission__c, MediaCommission__c, GrossCost__c, \n ';
            strSql += '     IsRevising__c, EstimateStatus__c, CTC__c, Category__c, Position__c, Description__c, Media__c, Media__r.Name, \n ';
            strSql += '     MediaVendorMapping__c, MediaVendorMapping__r.Name, MediaVendorMapping__r.MediaVendor__c, MediaVendorMapping__r.Media__c, Media__r.MasterMediaName__c, \n ';
            strSql += '     Estimate__c, Estimate__r.Name, Estimate__r.Status__c, TaxBillingType__c, Media__r.Media_Type__r.ViewType__c, \n';
            strSql += '     IO__c, IO__r.Name, IO__r.IO_Status__c, InitGrossCost__c, IsMerged__c, Vendor__c, Vendor__r.Name, ExistsPlanDetail__c \n ';
            returnQuery = strSql;
            if(sc.isExistDetailCondition){
                strSql += '     ,( \n ';
                strSql += '         SELECT \n ';
                strSql += '             Id, Name \n ';
                strSql += '         FROM ';
                strSql += '             MediaPlanDetail__r ';
                strSql += '         WHERE Id !=null ';

                List<String> detailConditionList = new List<String>();
                if(String.isNotBlank(sc.mediaPlanDetailNo)) {
                    detailConditionList.add('Name LIKE \'%' + sc.mediaPlanDetailNo + '%\'');
                }
                if(String.isNotBlank(sc.mediaPlanDetailStatus)) {
                    if(sc.mediaPlanDetailStatus !='ALL') detailConditionList.add('Status__c = \'' + sc.mediaPlanDetailStatus + '\'');
                }

                if(detailConditionList.size() > 0){
                    strSql += ' AND ';
                    strSql += '         ' + String.join(detailConditionList, ' AND ') + ' \n ';
                } 
                strSql += ' ) ';
            }
            returnQuery += ' FROM MediaPlan__c\n ';
            strSql += ' FROM \n ';
            strSql += '     MediaPlan__c \n';
            strSql += ' WHERE \n';
            strSql += '     Campaign__c = ' +'\'' + sc.campaignObj.Id + '\'';

            List<String> conditionList = new List<String>();
            System.debug(sc.searchType+' :: sc.searchType');
            if(String.isNotBlank(sc.searchType) && sc.searchType != '2'){
                conditionList.add(' Campaign__r.OwnerId = \'' + System.UserInfo.getUserId() + '\'');
            }

            if(String.isNotBlank(sc.mediaPlanNo)) {
                conditionList.add(' Name =\'' + sc.mediaPlanNo+'\'');
            }
            if(String.isNotBlank(sc.mediaPlanStatus)) {
                System.debug(sc.mediaPlanStatus  +' :: sc.mediaPlanStatus');
                if(sc.mediaPlanStatus !='ALL') conditionList.add(' Status__c = \'' + sc.mediaPlanStatus + '\'');
            }
            // 2026.01.05 수정 후 : 기존 media type 구조에서 조건 변경으로 인해 media plan 에서 가져와야함
            if(String.isNotBlank(sc.mediaPlanObj.MediaType__c)) {
                conditionList.add(' MediaType__c =\'' + sc.mediaPlanObj.MediaType__c+'\'');
            }
            // 2026.01.05 수정 전 
            // if(String.isNotBlank(sc.mediaType)) {
            //     conditionList.add(' MediaType__c =\'' + sc.mediaType+'\'');
            // }
            if(sc.startDateS != null && sc.startDateE != null) {
                // conditionList.add(' StartDate__c = \''+sc.startDate+'\'');
                conditionList.add(' StartDate__c >= '+sc.startDateS);
                conditionList.add(' StartDate__c <= '+sc.startDateE);
            }
            if(sc.endDateS != null && sc.endDateE != null) {
                conditionList.add(' EndDate__c >='+ sc.endDateS);
                conditionList.add(' EndDate__c <='+ sc.endDateE);
            }
            if(sc.mediaPlanObj.Media__c !=null) {
                conditionList.add(' Media__c =\''+ sc.mediaPlanObj.Media__c+'\'');
            }
            if(sc.mediaPlanObj.Vendor__c !=null) {
                conditionList.add(' Vendor__c =\''+ sc.mediaPlanObj.Vendor__c+'\'');
            }
            System.debug(conditionList + ' :: conditionList');
            if(conditionList.size() > 0){
                strSql += ' AND';
                strSql += '         ' + String.join(conditionList, ' AND ') + ' \n ';
                System.debug(String.join(conditionList, ' AND ') +' test111');
            }

            if(isOrderBy != null && isOrderBy != ''){
                strSql += ' \n ORDER BY ' + isOrderBy;
                strSql = strSql.removeEnd(' , ');
            }

            System.debug('strSql ::: ' + strSql);//returnQuery
            set<String> mediaPlanIds = new set<String>();
            List<MediaPlan__c> mediaPlanList = new List<MediaPlan__c>();
            mediaPlanList = (List<MediaPlan__c>) Database.query(strSql);
            if(sc.mediaPlanDetailStatus != 'ALL' || String.isNotBlank(sc.mediaPlanDetailNo)) {
                for(MediaPlan__c mediaPlan : mediaPlanList){
                    if(mediaPlan.MediaPlanDetail__r.size() > 0){
                        mediaPlanIds.add(mediaPlan.Id);
                        //returnMediaPlanList.add(mediaPlan);
                    }
                }
                returnMediaPlanList = (List<MediaPlan__c>) Database.query(returnQuery + ' WHERE Id IN :mediaPlanIds');
            } else {
                returnMediaPlanList.addAll(mediaPlanList);
            }
            System.debug(mediaPlanIds +' :: mediaPlanIds');
            // if(sc.isExistDetailCondition){
            //     for(MediaPlan__c mediaPlan : mediaPlanList){
            //         if(mediaPlan.MediaPlanDetail__r.size() > 0){
            //             returnMediaPlanList.add(mediaPlan);
            //         }
            //     }
            // }else{
            //     returnMediaPlanList.addAll(mediaPlanList);
            // }
            
            System.debug( returnMediaPlanList + ' :: returnMediaPlanList');
            System.debug(sc.isExistDetailCondition + ' :: sc.isExistDetailCondition');
        } catch (Exception e) {
            System.debug(e.getMessage() + ' getMessage');
            System.debug(e.getLineNumber() + ' getLineNumber ');
            System.debug(e.getStackTraceString()+ ' getStackTraceString ');
            throw new AuraHandledException('exceptionText: ' + e.getMessage() + ' exceptionLine: ' + e.getLineNumber());
        }
        return returnMediaPlanList;
    }
}