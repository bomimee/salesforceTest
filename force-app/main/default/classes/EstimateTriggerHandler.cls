public with sharing class EstimateTriggerHandler extends TriggerHandler{

    public EstimateTriggerHandler() {
    }

    public override void onBeforeInsert(List<sObject> news){
        List<Estimate__c> estList = (List<Estimate__c>) news;
        Set<String> campIds = new Set<String>();
        for(Estimate__c est : estList) {
            campIds.add(est.Campaign__c);
        }
        List<Campaign__c> campList = [SELECT Id, Agency__c, Team__c, ClientName__c, Client__r.Tax__c FROM Campaign__c WHERE Id IN :campIds];
        Map<String, Campaign__c> campMap = new Map<String, Campaign__c>();
        for(Campaign__c camp : campList) {
            campMap.put(camp.Id, camp);
        }

        for(Estimate__c est : estList) {
            if(est.Campaign__c != null) {
                Campaign__c camp = campMap.get(est.Campaign__c);
                est.Agency__c = camp.Agency__c;
                est.Team__c = camp.Team__c;
                est.ClientName__c = camp.ClientName__c;
                est.TaxRate__c = camp.Client__r.Tax__c;
                est.PDF_Logo__c = camp.Agency__c;
            }
        }
    }

    public override void onAfterInsert(List<sObject> news){
    }

    public override void onBeforeUpdate(List<sObject> olds, List<sObject> news, Map<Id, sObject> oldMap, Map<Id, sObject> newMap){
        if(isExecuting){
            List<Estimate__c> estList = (List<Estimate__c>) news;
            Estimate__c oldEstimateObj;
            for(Estimate__c est : estList) {
                oldEstimateObj = (Estimate__c)oldMap.get(est.Id);
                // 2023-09-11 기존 주석처리
                // if (oldEstimateObj.ConfirmedByForApproval__c != est.ConfirmedByForApproval__c) {
                //     est.ConfirmedBy__c = est.ConfirmedByForApproval__c;
                // }
                est.ConfirmedBy__c = est.ConfirmedByForApproval__c;
                List<Estimate__c> estLists = [SELECT Id FROM Estimate__c WHERE Id = :est.Id];
                if(estLists.size() > 0) {
                    for(Estimate__c changeEst : estLists) {
                        if(changeEst.Id != est.Id) {
                            est.addError('Estimate No is already exist.');
                        }
                    }
                    //
                }
            }
        }
    }

    public override void onAfterUpdate(List<sObject> olds, List<sObject> news, Map<Id, sObject> oldMap, Map<Id, sObject> newMap){
        Map<Id, Estimate__c> newEstimateMap = (Map<Id, Estimate__c>) newMap;
        List<MediaPlan__c> planList = [SELECT Id, Name, Status__c, Estimate__c FROM MediaPlan__c WHERE Estimate__c IN : newEstimateMap.keySet()];

        for(MediaPlan__c planObj : planList){
            if(planObj.Status__c != CommonConstants.MEDIA_PLAN_STATUS_CANCEL && planObj.Status__c != CommonConstants.MEDIA_PLAN_STATUS_REVISING
                && newEstimateMap.get(planObj.Estimate__c).Status__c == CommonConstants.ESTIMATE_STATUS_ORDER){
                system.debug('>>> Estimate Trigger Handler onAfterUpdate');
                planObj.Status__c = CommonConstants.MEDIA_PLAN_STATUS_IN_PROGRESS;
            }
        }
        update planList;
    }

    public override void onBeforeDelete(List<sObject> olds, Map<Id, sObject> oldMap){
        Map<Id, Estimate__c> oldEstimateMap = (Map<Id, Estimate__c>) oldMap;
        List<MediaPlan__c> planList = [SELECT Id, Name, Status__c FROM MediaPlan__c WHERE Estimate__c IN : oldEstimateMap.keySet()];

        User loginUser = [SELECT Id, Name, ProfileId FROM User WHERE Id = :UserInfo.getUserId()];
        profile adminProfile = [SELECT Id FROM profile WHERE Name IN ('System Administrator', '시스템 관리자')];

        // 시스템 관리자가 아니면 Estimate는 Draft 상태만 삭제 가능하다
        if (loginUser.ProfileId != adminProfile.Id){
            for(Estimate__c estimate : (List<Estimate__c>) olds){
                if (estimate.Status__c != CommonConstants.ESTIMATE_STATUS_CREATING_PLAN ){
                    estimate.addError('You can\'t delete this estimate.');
                }
            }
        }

        for(MediaPlan__c planObj : planList){
            planObj.Status__c = CommonConstants.MEDIA_PLAN_STATUS_DRAFT;
        }
        update planList;
    }
}