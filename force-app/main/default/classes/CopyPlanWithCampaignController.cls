/**
 * @description       : 
 * @author            : JangJunHee
 * @group             : 
 * @last modified on  : 02-26-2026
 * @last modified by  : JangJunHee
**/
public with sharing class CopyPlanWithCampaignController {
    public CopyPlanWithCampaignController() {}

    public class ResultWrapper {
        @AuraEnabled public Boolean             isSuccess    {get; set;} // 성공 여부
        @AuraEnabled public String              errorMessage {get; set;} // 에러 메시지
        @AuraEnabled public Map<String, Object> resultMap    {get; set;} // 결과 데이터

        public resultWrapper() {
            this.isSuccess = true; // 기본값: 성공
            this.resultMap = new Map<String, Object>(); // 결과 데이터 저장용 Map
        }
    }

    // 2025.12.18 추가 campaign mediaPlan 가져오기
    @AuraEnabled
    public static List<MediaPlan__c> getMediaPlanList(String campaignId) {
        return [
            SELECT  
                Name, Client__c, Product__c, Media__c, MediaVendorMapping__c, Vendor__c, Campaign__c, MaterialForm__c,
                MediaType__c, StartDate__c, EndDate__c, Agency__c, Team__c, MediaSubtype__c, CTC__c, Quantity__c,
                NewMediaType__c, NewMediaTypeId__c, DigitalMediaName__c, MediaGross__c, MediaNet__c,
                MediaProduct__c, AgencyCommission__c, ACType__c, AC__c, Category__c, GrossCost__c,
                Partner__c, PartnerAmount__c, PartnerType__c, InitGrossCost__c,
                Position__c, TotalActualCost__c, DigitalChannel__c, Description__c, MediaCommission__c, MC__c, Media_Comm_Refundable__c,
                Product__r.Name, Media__r.Name, Vendor__r.Name, Status__c
            FROM    MediaPlan__c
            WHERE   Campaign__c = :campaignId
        ];
    }

    @AuraEnabled
    public static ResultWrapper searchCampaignName(String campaignName, String originCampaignId) {
        ResultWrapper result = new ResultWrapper();

        try {
            List<Campaign__c> campaigns = new List<Campaign__c>();
            // 1. Name으로 Campaign 레코드 조회
            if (campaignName == null || campaignName == '') {
                campaigns = [
                    SELECT  Id
                            , Name
                            , ClientName__c
                            , Product__r.Name
                            , StartDate__c
                            , EndDate__c
                            , Agency__c
                            , CTC__c
                            , CreatedDate
                            , Owner.Name
                    FROM Campaign__c
                    WHERE OwnerId = :UserInfo.getUserId()
                        AND IsDeleted = false
                        AND Id IN (
                                SELECT Campaign__c
                                FROM MediaPlan__c
                            )
                        AND Id != :originCampaignId
                    ORDER BY CreatedDate DESC
                    LIMIT 50000
                ];
            }else{
                campaigns = [
                    SELECT  Id
                            , Name
                            , ClientName__c
                            , Product__r.Name
                            , StartDate__c
                            , EndDate__c
                            , Agency__c
                            , CTC__c
                            , CreatedDate
                            , Owner.Name
                    FROM Campaign__c
                    WHERE Name LIKE :('%' + campaignName + '%')
                        AND IsDeleted = false
                        AND Id IN (
                                SELECT Campaign__c
                                FROM MediaPlan__c
                            )
                        AND Id != :originCampaignId
                    ORDER BY CreatedDate DESC
                    LIMIT 50000
                ];
            }

            // 2. 결과 맵에 데이터 저장
            result.resultMap.put('campaigns', campaigns);
        } catch (Exception e) {
            System.debug('Error : '         + e.getMessage());
            System.debug('Line Number : '   + e.getLineNumber());
            
            result.isSuccess    = false;
            result.errorMessage = e.getMessage();
        }

        return result;
    }

    // @AuraEnabled
    // public static ResultWrapper saveSelectedCampaign(String recordId, String campaignId) {
    //     ResultWrapper result = new ResultWrapper();
        
    //     try {
    //         // Asset currentDeployment = [
    //         //     SELECT  Id
    //         //             , ParentId
    //         //     FROM Asset
    //         //     WHERE Id = :recordId
    //         //     LIMIT 1
    //         // ];

    //         // Asset parentDeployment = [
    //         //     SELECT  Id
    //         //     FROM Asset
    //         //     WHERE Id = :parentDeploymentId
    //         //     LIMIT 1
    //         // ];

    //         // currentDeployment.ParentId = parentDeployment.Id;
    //         // update currentDeployment;
    //     } catch (Exception e) {
    //         System.debug('Error : '         + e.getMessage());
    //         System.debug('Line Number : '   + e.getLineNumber());
            
    //         result.isSuccess    = false;
    //         result.errorMessage = e.getMessage();
    //     }

    //     return result;
    // }

}