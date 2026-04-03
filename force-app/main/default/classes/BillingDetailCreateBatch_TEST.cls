/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 02-10-2025
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   02-27-2024   geonsang.park@sobetec.com   Initial Version
**/
@isTest
public with sharing class BillingDetailCreateBatch_TEST {
    static List<MediaPlanDetail__c> planDetailList {get;set;}
    static List<IO__c> IOList {get;set;}
    static Billing__c billingForSystem {get;set;}
    

    @TestSetup
    static void makeData(){
        UTIL_TestDataFactory.setData();

        billingForSystem = [SELECT Id, Name FROM Billing__c WHERE BillingForSystem__c = true AND RecordType.DeveloperName = 'Accrual' LIMIT 1];

        planDetailList = [
            SELECT
                Id, Name, 
                BookingYear__c, BookingMonth__c, BillingYear__c, BillingMonth__c, 
                PlanCost__c, ActualCost__c, AgencyCommission__c, 
                Start_Date__c, End_Date__c, Cancel__c, 
                Description__c, Status__c, IsLastMonth__c, ClientName__c,
                Campaign__c, IO__c, MediaPlan__r.IsMerged__c, Media_Comm_Refundable__c,
                MediaPlan__c, MediaPlan__r.Name, MediaPlan__r.Estimate__c, MediaPlan__r.AC__c,
                MediaPlan__r.ACType__c, MediaPlan__r.AgencyCommission__c, MediaPlan__r.Description__c,
                MediaPlan__r.MC__c, MediaPlan__r.MediaCommission__c, MediaCommission__c, MediaPlan__r.Row_Order__c,
                MediaPlan__r.StartDate__c,  MediaPlan__r.EndDate__c, MediaPlan__r.Agency__c, MediaPlan__r.MediaType__c
            FROM
                MediaPlanDetail__c
            WHERE
                Cancel__c = false
            ORDER BY
                CreatedDate, Name];
        
        IOList = [SELECT Id, MediaPlanDetail__c, Status__c, BillingDetailCreated__c FROM IO__c];
        for(IO__c io : IOList){
            io.Status__c = CommonConstants.IO_STATUS_VENDOR_CONFIRMED;
            io.BillingDetailCreated__c = false;
        }
        update IOList;
        system.debug(ioList);
    }

    // @isTest
    // static void batchStartTest() {
    //     BillingDetailCreateBatch_TEST.makeData();
        
    //     Test.StartTest();
    //     BillingDetailCreateBatch batch = new BillingDetailCreateBatch();
    //     Database.executeBatch(batch, 2);
        
    //     Test.StopTest();
    // }


    @isTest
    static void editBillingDetailListForPlanTest() {
        BillingDetailCreateBatch_TEST.makeData();

        Test.StartTest();
        BillingDetailCreateBatch.editBillingDetailListForPlan(billingForSystem, planDetailList);
        


        Set<String> mpIds = new Set<String>();
        for(MediaPlanDetail__c planDetailObj : BillingDetailCreateBatch_TEST.planDetailList){
            if(planDetailObj.MediaPlan__c != null) {
                mpIds.add(planDetailObj.MediaPlan__c);
            }
        }
        
        List<BillingDetail__c> billingDetailList = [SELECT 
                                                        id, name, MediaPlan__c, 
                                                        MediaCommissionForPlan__c, ClientName__c,
                                                        MediaPlan__r.AgencyCommission__c,
                                                        MediaPlan__r.MediaCommission__c, Media_Comm_Refundable__c,
                                                        AgencyCommissionForActual__c
                                                    FROM BillingDetail__c 
                                                    WHERE MediaPlan__c IN :mpIds];

         Map<String, List<BillingDetail__c>> bdMap = new Map<String, List<BillingDetail__c>>();
         for(BillingDetail__c bd : billingDetailList) {
            if(bdMap.get(bd.MediaPlan__c) != null) {
                List<BillingDetail__c> bdList = bdMap.get(bd.MediaPlan__c);
                bdList.add(bd);
                bdMap.put(bd.MediaPlan__c, bdList);
            } else {
                List<BillingDetail__c> bdList = new List<BillingDetail__c>();
                bdList.add(bd);
                bdMap.put(bd.MediaPlan__c, bdList);
            }
         }
        
        for(MediaPlanDetail__c planDetailObj : BillingDetailCreateBatch_TEST.planDetailList){
            BillingDetail__c billingDetailObj = new BillingDetail__c();
            billingDetailObj.Billing__c = billingForSystem.Id;
            billingDetailObj.MediaPlan__c = planDetailObj.MediaPlan__c;
            billingDetailObj.MediaPlanDetail__c = planDetailObj.Id;
            billingDetailObj.StartDate__c = planDetailObj.Start_Date__c;
            billingDetailObj.EndDate__c = planDetailObj.End_Date__c;
            billingDetailObj.IO__c = planDetailObj.IO__c;
            billingDetailObj.Agency__c = planDetailObj.MediaPlan__r.Agency__c;
            billingDetailObj.PlanCost__c = planDetailObj.PlanCost__c;

            if(planDetailObj.MediaPlan__r.MediaType__c.contains('Fee')) {
                billingDetailObj.MediaCommissionForPlan__c = 0;
            } else {
                // MC Amount For Plan
                Decimal MCAmountForPlan= 0;
                Decimal MCPercent = CommonUtils.nullToZero(planDetailObj.MediaPlan__r.MC__c) / 100;
                if (MCPercent > 0){
                    MCAmountForPlan = planDetailObj.PlanCost__c * MCPercent;
                    MCAmountForPlan = MCAmountForPlan.round(System.RoundingMode.HALF_EVEN);
                }
                billingDetailObj.MediaCommissionForPlan__c = MCAmountForPlan;
            }
            BillingDetailCreateBatch.editBillingDetailForPlanForTheEnd(billingDetailObj, bdMap);
        }
        Set<String> planDetailIdSet = new Set<String>();
        List<MediaPlanDetail__c> detailList = [SELECT Id FROM MediaPlanDetail__c];
        for(MediaPlanDetail__c obj : detailList){
            if(!planDetailIdSet.contains(obj.Id)){
                planDetailIdSet.add(obj.Id);
            }
        }

       
        BillingDetailCreateBatch.updateDetailStatus(planDetailIdSet);

        BillingDetailCreateBatch batch = new BillingDetailCreateBatch();
        Database.executeBatch(batch, 2);
        
 
        Test.StopTest();
    }


    // @isTest
    // static void editBillingDetailForPlanForTheEndTest() {
    //     BillingDetailCreateBatch_TEST.makeData();

    //     Set<String> mpIds = new Set<String>();
    //     for(MediaPlanDetail__c planDetailObj : BillingDetailCreateBatch_TEST.planDetailList){
    //         if(planDetailObj.MediaPlan__c != null) {
    //             mpIds.add(planDetailObj.MediaPlan__c);
    //         }
    //     }
        
    //     List<BillingDetail__c> billingDetailList = [SELECT 
    //                                                     id, name, MediaPlan__c, 
    //                                                     MediaCommissionForPlan__c,
    //                                                     MediaPlan__r.AgencyCommission__c,
    //                                                     MediaPlan__r.MediaCommission__c,
    //                                                     AgencyCommissionForActual__c
    //                                                 FROM BillingDetail__c 
    //                                                 WHERE MediaPlan__c IN :mpIds];

    //      Map<String, List<BillingDetail__c>> bdMap = new Map<String, List<BillingDetail__c>>();
    //      for(BillingDetail__c bd : billingDetailList) {
    //         if(bdMap.get(bd.MediaPlan__c) != null) {
    //             List<BillingDetail__c> bdList = bdMap.get(bd.MediaPlan__c);
    //             bdList.add(bd);
    //             bdMap.put(bd.MediaPlan__c, bdList);
    //         } else {
    //             List<BillingDetail__c> bdList = new List<BillingDetail__c>();
    //             bdList.add(bd);
    //             bdMap.put(bd.MediaPlan__c, bdList);
    //         }
    //      }
        
    //     for(MediaPlanDetail__c planDetailObj : BillingDetailCreateBatch_TEST.planDetailList){
    //         BillingDetail__c billingDetailObj = new BillingDetail__c();
    //         billingDetailObj.Billing__c = billingForSystem.Id;
    //         billingDetailObj.MediaPlan__c = planDetailObj.MediaPlan__c;
    //         billingDetailObj.MediaPlanDetail__c = planDetailObj.Id;
    //         billingDetailObj.StartDate__c = planDetailObj.Start_Date__c;
    //         billingDetailObj.EndDate__c = planDetailObj.End_Date__c;
    //         billingDetailObj.IO__c = planDetailObj.IO__c;
    //         billingDetailObj.Agency__c = planDetailObj.MediaPlan__r.Agency__c;
    //         billingDetailObj.PlanCost__c = planDetailObj.PlanCost__c;

    //         if(planDetailObj.MediaPlan__r.MediaType__c.contains('Fee')) {
    //             billingDetailObj.MediaCommissionForPlan__c = 0;
    //         } else {
    //             // MC Amount For Plan
    //             Decimal MCAmountForPlan= 0;
    //             Decimal MCPercent = CommonUtils.nullToZero(planDetailObj.MediaPlan__r.MC__c) / 100;
    //             if (MCPercent > 0){
    //                 MCAmountForPlan = planDetailObj.PlanCost__c * MCPercent;
    //                 MCAmountForPlan = MCAmountForPlan.round(System.RoundingMode.HALF_EVEN);
    //             }
    //             billingDetailObj.MediaCommissionForPlan__c = MCAmountForPlan;
    //         }

    //         Test.StartTest();
    //         BillingDetailCreateBatch.editBillingDetailForPlanForTheEnd(billingDetailObj, bdMap);
    //         Test.StopTest();
    //     }
    // }

    // @isTest
    // static void updateDetailStatusTest() {
    //     BillingDetailCreateBatch_TEST.makeData();
    //     Set<String> planDetailIdSet = new Set<String>();
    //     List<MediaPlanDetail__c> detailList = [SELECT Id FROM MediaPlanDetail__c];
    //     for(MediaPlanDetail__c obj : detailList){
    //         if(!planDetailIdSet.contains(obj.Id)){
    //             planDetailIdSet.add(obj.Id);
    //         }
    //     }

    //     Test.StartTest();
    //     BillingDetailCreateBatch.updateDetailStatus(planDetailIdSet);
    //     Test.StopTest();
    // }



}