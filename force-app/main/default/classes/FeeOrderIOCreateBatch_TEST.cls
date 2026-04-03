@isTest
public with sharing class FeeOrderIOCreateBatch_TEST {
    static List<MediaPlan__c> planList {get;set;}
    
    @TestSetup
    static void makeData(){
        UTIL_TestDataFactory.setData();

        planList = [SELECT Id, Name, Status__c, Agency__c,MediaType__c, Campaign__c, GrossCost__c, AgencyCommission__c, 
                            StartDate__c, EndDate__c, Campaign__r.RecordType.Name,
                            Media__c, Vendor__c, Vendor__r.Name, Vendor__r.IsSkipBuying__c, Estimate__r.Status__c, 
                            MediaVendorMapping__c, Estimate__c, NewMediaType__c, NewMediaTypeId__c, CreatedById
                    FROM MediaPlan__c];

        for(MediaPlan__c plan : planList){
            plan.Estimate__r.Status__c = 'Order';
            plan.ExistsPlanDetail__c = false;
            plan.NewMediaType__c = 'Fee (unrelated to media type)';
        }
    }

    @isTest
    static void batchStartTest() {
        FeeOrderIOCreateBatch_TEST.makeData();
        
        Test.StartTest();

        FeeOrderIOCreateBatch batch = new FeeOrderIOCreateBatch();
        Database.executeBatch(batch, 2);
        
        Test.StopTest();
    }
    
    @isTest
    static void newMediaPlanDetailForFeeTest(){
        FeeOrderIOCreateBatch_TEST.makeData();
        Test.StartTest();

        system.debug(FeeOrderIOCreateBatch_TEST.planList);
        FeeOrderIOCreateBatch.newMediaPlanDetailForFee(FeeOrderIOCreateBatch_TEST.planList);
        
        Test.StopTest();
    }

    @isTest
    static void updateMediaPlanTest(){
        FeeOrderIOCreateBatch_TEST.makeData();
        Test.StartTest();

        system.debug(FeeOrderIOCreateBatch_TEST.planList);
        List<MediaPlanDetail__c> insertedPlanDetailList = FeeOrderIOCreateBatch.newMediaPlanDetailForFee(FeeOrderIOCreateBatch_TEST.planList);
        FeeOrderIOCreateBatch.updateMediaPlan(insertedPlanDetailList);
        
        Test.StopTest();
    }
}