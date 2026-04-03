/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 03-27-2024
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   03-27-2024   geonsang.park@sobetec.com   Initial Version
**/
public with sharing class OrderController {

    @AuraEnabled
    public static List<MediaPlanDetail__c> getMediaPlanDetailList(Id orderId){
        List<MediaPlanDetail__c> mediaPlanDetailList = [
            SELECT
            Id, Name, Status__c, BookingYear__c, BookingMonth__c, BillingYear__c, BillingMonth__c, MediaPlan__r.Campaign__r.RecordType.Name,
            PlanCost__c, ActualCost__c, Description__c, Order__c, Order__r.Name, IO__c, IO__r.Name, PleaseConfirm__c,
            MediaPlan__r.Id, MediaPlan__r.Name, MediaPlan__r.NewMediaType__c, MediaPlan__r.MediaSubtype__c, MediaPlan__r.PartnerType__c,
            MediaPlan__r.Media__r.Name, MediaPlan__r.Vendor__r.Name, MediaPlan__r.StartDate__c, MediaPlan__r.EndDate__c, MediaPlan__r.Partner__c,
            MediaPlan__r.Status__c, MediaPlan__r.Estimate__c, MediaPlan__r.Estimate__r.Name, MediaPlan__r.GrossCost__c, MediaPlan__r.MC__c,
            MediaPlan__r.MediaNet__c, MediaPlan__r.ACType__c,MediaPlan__r.AgencyCommission__c, MediaPlan__r.AC__c, MediaPlan__r.PartnerAmount__c,
            MediaPlan__r.CTC__c, MediaPlan__r.Description__c, MediaPlan__r.period__c,
            MediaPlan__r.Quantity__c, MediaPlan__r.MediaType__c, 
            MediaPlan__r.Position__c, MediaPlan__r.MaterialForm__c, MediaPlan__r.Category__c, MediaPlan__r.Campaign__c, MediaPlan__r.Campaign__r.Name, MediaPlan__r.MediaProduct__c, MediaPlan__r.DigitalMediaName__c, MediaPlan__r.DigitalChannel__c
            FROM
                MediaPlanDetail__c
            WHERE
                Order__c =:  orderId
            ];

        return mediaPlanDetailList;
    }

    @AuraEnabled
    public static String getMediaViewType(String mediaType){
        MediaType__c mt = [SELECT Id, Name, ViewType__c FROM MediaType__c WHERE Name =:mediaType LIMIT 1];
        return mt.ViewType__c;
    }

    @AuraEnabled
    public static List<String> getMediaTypeWithNotStandardIO() {
        return Commons.getMediaTypeWithNotStandardIO();
    }

    @AuraEnabled
    public static List<String> fetchFieldsWithLayout(String sObjName, String layoutName) {
        return Commons.fetchFieldsWithLayout(sObjName, layoutName);
    }

}