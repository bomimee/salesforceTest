/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 02-10-2025
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   12-09-2024   geonsang.park@sobetec.com   Initial Version
**/
public with sharing class BillingDetailTriggerHandler extends TriggerHandler{
    
    public BillingDetailTriggerHandler() {
        
    }
    
    public override void onBeforeInsert(List<sObject> news){   
        if (isExecuting) {
            List<BillingDetail__c> bdList = (List<BillingDetail__c>) news;
            Set<String> ioIds = new Set<String>();
            for(BillingDetail__c bd : bdList) {
                ioIds.add(bd.IO__c);
            }
            List<IO__c> ioList = [SELECT Id, Agency__c, Team__c, ClientName__c, 
                                    Vendor__r.Name, Vendor__r.Business_Registration_No__c 
                                    FROM IO__c 
                                    WHERE Id IN :ioIds];
            Map<String, IO__c> ioMap = new Map<String, IO__c>();
            for(IO__c io : ioList) {
                ioMap.put(io.Id, io);
            }
            for(BillingDetail__c bd : bdList) {
                if(bd.IO__c != null) {
                    IO__c io = ioMap.get(bd.IO__c);
                    bd.Agency__c = io.Agency__c;
                    bd.Team__c = io.Team__c;
                    if(bd.ClientName__c == null && bd.ClientName__c == ''){
                        bd.ClientName__c = io.ClientName__c;
                    }
                    // 2024-01-25
                    bd.Vendor_Name_New__c = io.Vendor__r.Name;
                    bd.Vendor_Register_No_New__c = io.Vendor__r.Business_Registration_No__c;
                }
                bd.PlanAgencyCommission__c = bd.AgencyCommissionForActual__c;
            }
        }
    }

    public override void onAfterInsert(List<sObject> news) {
        if (isExecuting) {
            List<BillingDetail__c> bdList = (List<BillingDetail__c>) news;
            Set<Id> mediaPlanIdSet = new Set<Id>();
            Set<Id> mediaPlanDetailIdSet = new Set<Id>();
            Map<Id, BillingDetail__c> detailMap = new Map<Id, BillingDetail__c>();
            for(BillingDetail__c bd : bdList) {
                detailMap.put(bd.Id, bd);
                mediaPlanIdSet.add(bd.MediaPlan__c);
                mediaPlanDetailIdSet.add(bd.MediaPlanDetail__c);
            }

            List<MediaPlan__c> mpList = [SELECT Id, Status__c FROM MediaPlan__c WHERE Id IN :mediaPlanIdSet];
            Map<Id, MediaPlan__c> mpSets = new Map<Id, MediaPlan__c>();
            for(MediaPlan__c mp : mpList){
                mpSets.put(mp.Id, mp);
            }

            // update billing detail length
            AggregateResult[] detailResults = [ SELECT count(id) Length, MediaPlan__c MediaPlanId
                                                FROM BillingDetail__c  
                                                WHERE MediaPlan__c IN :mediaPlanIdSet
                                                GROUP BY MediaPlan__c ];
            Map<Id, MediaPlan__c> updateMpMap = new Map<Id, MediaPlan__c>();                               
            for(AggregateResult result : detailResults){
                MediaPlan__c newMediaPlan = mpSets.get((Id) result.get('MediaPlanId'));
                updateMpMap.put((Id) result.get('MediaPlanId'), newMediaPlan);
            }
            update updateMpMap.values();

            // 2023-10-14
            List<MediaPlanDetail__c> mpdList = [SELECT Id, BillingCost__c FROM MediaPlanDetail__c WHERE Id IN :mediaPlanDetailIdSet];
            Map<Id, MediaPlanDetail__c> mpdSets = new Map<Id, MediaPlanDetail__c>();
            for(MediaPlanDetail__c mpd : mpdList){
                mpdSets.put(mpd.Id, mpd);
            }
            Map<Id, MediaPlanDetail__c> updateMpdMap = new Map<Id, MediaPlanDetail__c>();                               
            for(BillingDetail__c bd : bdList){
                MediaPlanDetail__c newMediaPlanDetail = mpdSets.get(bd.MediaPlanDetail__c);
                newMediaPlanDetail.BillingCost__c = bd.BillingCost__c;
                updateMpdMap.put(newMediaPlanDetail.Id, newMediaPlanDetail);
            }
            UPDATE updateMpdMap.values();
        }
    }

    public override void onBeforeUpdate(List<sObject> olds, List<sObject> news, Map<Id, sObject> oldMap, Map<Id, sObject> newMap){
        // Map<String, Decimal> mediaPlanDetailMap = new Map<String, Decimal>();
        // Map<Id, BillingDetail__c> oldMpdMap = (Map<Id, BillingDetail__c>) oldMap;
        
        // for (BillingDetail__c billingDetail : (List<BillingDetail__c>)news) {
            // billingDetail.BillingCost__c = billingDetail.ActualCost__c;
            // billingDetail.AgencyCommissionForBilling__c = billingDetail.AgencyCommissionForActual__c;
            // billingDetail.MediaCommissionForBilling__c = billingDetail.MediaCommissionForActual__c;
        // }

        // 2023-10-14
        // FM_Billed__c = true ==> BillingType__c = Billing
        List<BillingDetail__c> bdList = (List<BillingDetail__c>) news;
        for(BillingDetail__c detail : bdList) {
            if(detail.FM_Billed__c) {
                detail.BillingType__c = CommonConstants.BILLING_TYPE_BILLING;
            }
        }

    }
    
    public override void onAfterUpdate(List<sObject> olds, List<sObject> news, Map<Id, sObject> oldMap, Map<Id, sObject> newMap) {
        // 기존 코드 최대한 건드리지 않기 위함
        Map<String, Decimal> mediaPlanDetailMap = new Map<String, Decimal>();
        Map<String, Decimal> mediaPlanDetailMapBilling = new Map<String, Decimal>();
        Map<String, String> mediaPlanDetailMapBillingType = new Map<String, String>();
        Set<Id> mediaPlanIdSet = new Set<Id>();
        Map<Id, BillingDetail__c> oldMpdMap = (Map<Id, BillingDetail__c>) oldMap;
        List<MediaPlanDetail__c> mediaPlanDetailsToUpdate = new List<MediaPlanDetail__c>();
        List<MediaPlanDetail__c> mediaPlanDetailsToUpdateBilling = new List<MediaPlanDetail__c>();
        List<MediaPlanDetail__c> mediaPlanDetailsToUpdateBillingType = new List<MediaPlanDetail__c>();
        
        for (BillingDetail__c billingDetail : (List<BillingDetail__c>)news) {
            Decimal newActualCost = billingDetail.ActualCost__c;
            Decimal oldActualCost = oldMpdMap.get(billingDetail.Id).ActualCost__c;

            Decimal newBillingCost = billingDetail.BillingCost__c;
            Decimal oldBillingCost = oldMpdMap.get(billingDetail.Id).BillingCost__c;

            String newBillingType = billingDetail.BillingType__c;
            String oldBillingType = oldMpdMap.get(billingDetail.Id).BillingType__c;
            
            if (newActualCost != oldActualCost) {
                mediaPlanDetailMap.put(billingDetail.MediaPlanDetail__c, newActualCost);
            }

            if (newBillingCost != oldBillingCost) {
                mediaPlanDetailMapBilling.put(billingDetail.MediaPlanDetail__c, newBillingCost);
            }

            if (newBillingType != oldBillingType) {
                mediaPlanDetailMapBillingType.put(billingDetail.MediaPlanDetail__c, newBillingType);
            }

            if(!mediaPlanIdSet.contains(billingDetail.MediaPlan__c)){
                mediaPlanIdSet.add(billingDetail.MediaPlan__c);
            }
            
        }
        List<MediaPlanDetail__c> tempPlanDetailList = [SELECT Id, Name, ActualCost__c FROM MediaPlanDetail__c WHERE Id IN :mediaPlanDetailMap.keySet()];
        for (MediaPlanDetail__c detail : tempPlanDetailList){
            if (mediaPlanDetailMap.containsKey(detail.Id)){
                Decimal newActualCost = mediaPlanDetailMap.get(detail.Id);
                detail.ActualCost__c = newActualCost;
                mediaPlanDetailsToUpdate.add(detail);
            }
        }
        List<MediaPlanDetail__c> tempPlanDetailListBilling = [SELECT Id, Name, BillingCost__c FROM MediaPlanDetail__c WHERE Id IN :mediaPlanDetailMapBilling.keySet()];
        for (MediaPlanDetail__c detail : tempPlanDetailListBilling){
            if (mediaPlanDetailMapBilling.containsKey(detail.Id)){
                Decimal newBillingCost = mediaPlanDetailMapBilling.get(detail.Id);
                detail.BillingCost__c = newBillingCost;
                mediaPlanDetailsToUpdateBilling.add(detail);
            }
        }
        List<MediaPlanDetail__c> tempPlanDetailListBillingType = [SELECT Id, Name, BillingType__c FROM MediaPlanDetail__c WHERE Id IN :mediaPlanDetailMapBillingType.keySet()];
        for (MediaPlanDetail__c detail : tempPlanDetailListBillingType){
            if (mediaPlanDetailMapBillingType.containsKey(detail.Id)){
                String newBillingType = mediaPlanDetailMapBillingType.get(detail.Id);
                detail.BillingType__c = newBillingType;
            mediaPlanDetailsToUpdateBillingType.add(detail);
            }
        }

        if (!mediaPlanDetailsToUpdate.isEmpty()) {
            update mediaPlanDetailsToUpdate;
        }
        if (!mediaPlanDetailsToUpdateBilling.isEmpty()) {
            update mediaPlanDetailsToUpdateBilling;
        }
        if (!mediaPlanDetailsToUpdateBillingType.isEmpty()) {
            update mediaPlanDetailsToUpdateBillingType;
        }
        
        BillingDetailTriggerHandler.checkBilled(mediaPlanIdSet);
    }

    public static void checkBilled(Set<Id> planIdSet){
        System.debug('>> 1 planIdSet - ' + planIdSet);
        List<MediaPlan__c> planList = [SELECT Id, Name, Billed__c, IsMerged__c,
                                                (SELECT Id, Name FROM MediaPlanDetail__r),
                                                (SELECT Id, FM_Billed__c FROM BillingDetails__r) 
                                        FROM MediaPlan__c 
                                        WHERE Id IN :planIdSet];
        List<MediaPlan__c> mediaPlanToUpdate = new List<MediaPlan__c>();
        for(MediaPlan__c plan : planList){
            if (plan.MediaPlanDetail__r.size() != plan.BillingDetails__r.size()){
                continue;
            }

            Integer count = 0;
            for(BillingDetail__c billingDetail : plan.BillingDetails__r){
                if(billingDetail.FM_Billed__c){
                    count++;
                }
                if(plan.BillingDetails__r.size() == count){
                    plan.Billed__c = true;
                    mediaPlanToUpdate.add(plan);
                }
            }
        }
        System.debug('>> 1 mediaPlanToUpdate : ' + mediaPlanToUpdate);

        Map<String, List<BillingDetail__c>> bdListMap = new Map<String, List<BillingDetail__c>>();
        List<BillingDetail__c> bdListTemp = [SELECT Id, Name, MediaPlan__c, IsMerged__c, MediaPlan__r.IsMerged__c, FM_Billed__c
                                            FROM BillingDetail__c 
                                            WHERE MediaPlan__c IN :planIdSet];
        for (BillingDetail__c billingDetail : bdListTemp) {
            if(bdListMap.containsKey(billingDetail.MediaPlan__c)){
                List<BillingDetail__c> bdList = bdListMap.get(billingDetail.MediaPlan__c);
                bdList.add(billingDetail);
            }else{
                List<BillingDetail__c> temp = new List<BillingDetail__c>();
                temp.add(billingDetail);
                bdListMap.put(billingDetail.MediaPlan__c, temp);
            }
        }

        for(MediaPlan__c plan : planList){
            if (plan.IsMerged__c){
                if(bdListMap.containsKey(plan.Id)){
                    List<BillingDetail__c> bdList = bdListMap.get(plan.Id);
                    for(BillingDetail__c bd : bdList){
                        if(bd.MediaPlan__r.IsMerged__c && bd.IsMerged__c && bd.FM_Billed__c){
                            plan.Billed__c = true;
                            mediaPlanToUpdate.add(plan);
                            continue;
                        }
                    }
                }
            }
        }
        System.debug('>> 2 mediaPlanToUpdate : ' + mediaPlanToUpdate);
        UPDATE mediaPlanToUpdate;
    }

    public override void onBeforeDelete(List<sObject> olds, Map<Id, sObject> oldMap){
        User loginUser = [SELECT Id, Name, ProfileId FROM User WHERE Id = :UserInfo.getUserId()];
        profile adminProfile = [SELECT Id FROM profile WHERE Name IN ('System Administrator', '시스템 관리자')];

        List<BillingDetail__c> bdList = (List<BillingDetail__c>) olds;
        System.debug('bdList ::: ' + bdList);
        
    }
}