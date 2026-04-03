/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 02-25-2026
 * @last modified by  : JangJunHee
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   02-21-2024   geonsang.park@sobetec.com   Initial Version
**/
public with sharing class MediaPlanDetailTriggerHandler extends TriggerHandler {
    public MediaPlanDetailTriggerHandler() {
        System.debug(isExecuting +' :: isExecuting');
        if(isExecuting ==null) {
            isExecuting = true;
        }
    }

    public override void onBeforeInsert(List<sObject> news){
        // TODO : if plan detail booking month == plan end date month, then isLastMonth = true
        if (isExecuting){
            List<MediaPlanDetail__c> newPlanDetailList = (List<MediaPlanDetail__c>) news;
            Set<String> mediaPlanIds = new Set<String>();
            for(MediaPlanDetail__c detail : newPlanDetailList) { 
                mediaPlanIds.add(detail.MediaPlan__c);
                
                // 2023-10-14
                Integer bookingYear = Integer.valueOf(detail.BookingYear__c);
                Integer bookingMonth = Integer.valueOf(detail.BookingMonth__c);
                Integer billingYear = Integer.valueOf(detail.BillingYear__c);
                Integer billingMonth = Integer.valueOf(detail.BillingMonth__c);
                detail.BillingType__c = CommonUtils.getBillingType(bookingYear, bookingMonth, billingYear, billingMonth);
                detail.PlanAgencyCommission__c = detail.AgencyCommission__c;
            }

            List<MediaPlan__c> mpList = [SELECT Id, Name, StartDate__c, EndDate__c, Agency__c, Team__c, ClientName__c FROM MediaPlan__c  WHERE Id IN :mediaPlanIds];

            Map<String, MediaPlan__c> mpMap = new Map<String, MediaPlan__c>();
            for(MediaPlan__c mp : mpList){
                mpMap.put(mp.Id, mp);
            }
            
            // 아래 for문 추가 + Agency& Team for문 생성
            for(MediaPlanDetail__c mpd : newPlanDetailList){
                if(mpd.MediaPlan__c != null){
                    MediaPlan__c mp = mpMap.get(mpd.MediaPlan__c);
                    mpd.Agency__c = mp.Agency__c;
                    mpd.Team__c = mp.Team__c;
                    mpd.ClientName__c = mp.ClientName__c;
                    
                    if(mpd.BookingMonth__c == mp.EndDate__c.month()){
                        mpd.IsLastMonth__c = true;
                    }else{
                        mpd.IsLastMonth__c = false;
                    }
                }
            }
        }
    }

    public override void onAfterInsert(List<sObject> news){
        if (isExecuting){
            List<MediaPlanDetail__c> newPlanDetailList = (List<MediaPlanDetail__c>) news;
            Set<String> mediaPlanIds = new Set<String>();
            for(MediaPlanDetail__c detail : newPlanDetailList) { 
                mediaPlanIds.add(detail.MediaPlan__c);
            }

            List<MediaPlan__c> mediaPlanList = [SELECT id, name, ExistsPlanDetail__c FROM MediaPlan__c  WHERE Id IN :mediaPlanIds];
            for(MediaPlan__c mp : mediaPlanList) { 
                mp.ExistsPlanDetail__c = true;
            }

            update mediaPlanList;
        }
    }

    public override void onBeforeUpdate(List<sObject> olds, List<sObject> news, Map<Id, sObject> oldMap, Map<Id, sObject> newMap){

    }

    public override void onAfterUpdate(List<sObject> olds, List<sObject> news, Map<Id, sObject> oldMap, Map<Id, sObject> newMap){
        if (isExecuting) {
            List<MediaPlanDetail__c> newMpdList = (List<MediaPlanDetail__c>) news;

            // if change the booking month or billing month, modify billingdetail billingtype
            Set<Id> planDetailIdSet = new Set<Id>();
            for (MediaPlanDetail__c planDetail : newMpdList) {
                planDetailIdSet.add(planDetail.Id);
            }
            List<BillingDetail__c> billingDetailList = [ SELECT Id, BillingType__c, 
                                                                MediaPlanDetail__r.BookingMonth__c, MediaPlanDetail__r.BillingMonth__c,
                                                                MediaPlanDetail__r.BookingYear__c, MediaPlanDetail__r.BillingYear__c  
                                                         FROM BillingDetail__c WHERE MediaPlanDetail__c IN :planDetailIdSet ];

            List<BillingDetail__c> updateBillingDetailList = new List<BillingDetail__c>();

            for(BillingDetail__c billingDetail : billingDetailList){
                Integer bookingYear = Integer.valueOf(billingDetail.MediaPlanDetail__r.BookingYear__c);
                Integer bookingMonth = Integer.valueOf(billingDetail.MediaPlanDetail__r.BookingMonth__c);
                Integer billingYear = Integer.valueOf(billingDetail.MediaPlanDetail__r.BillingYear__c);
                Integer billingMonth = Integer.valueOf(billingDetail.MediaPlanDetail__r.BillingMonth__c);
                billingDetail.BillingType__c = CommonUtils.getBillingType(bookingYear, bookingMonth, billingYear, billingMonth);
                updateBillingDetailList.add(billingDetail);
            }
            update updateBillingDetailList;

            // 2023-11-16
            UpdateStatusWithoutSharingClass.updatePlanStatusCancel(newMpdList);

        }
    }

    public override void onBeforeDelete(List<sObject> olds, Map<Id, sObject> oldMap){

        //User loginUser = [SELECT Id, Name, ProfileId FROM User WHERE Id = :UserInfo.getUserId()];
        //profile adminProfile = [SELECT Id FROM profile WHERE Name IN ('System Administrator', '시스템 관리자')];
        if(!UTIL_CommonClass.hasCustomPermission('MediaPlanDetailPermisson') && !UTIL_CommonClass.hasCustomPermission('Campaign_Edit_Able_User_Set') && !Test.isRunningTest()) {
            for(MediaPlanDetail__c mediaPlanDetail : (List<MediaPlanDetail__c>) olds){
                mediaPlanDetail.addError('You can\'t delete this media plan Detail.');
            }
        }
        // if (loginUser.ProfileId != adminProfile.Id){
        //     for(MediaPlanDetail__c mediaPlanDetail : (List<MediaPlanDetail__c>) olds){
        //         mediaPlanDetail.addError('You can\'t delete this media plan Detail.');
        //     }
        // }
    }
}