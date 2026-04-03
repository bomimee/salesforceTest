@isTest
public with sharing class EstimateBean_TEST {
    @TestSetup
    static void makeData(){
        //UTIL_TestDataFactory.setData();
    }
    @IsTest
    static void unitTest(){
        
        Test.startTest();
        Agency__c agency = UTIL_TestDataFactory.createAgency();
        insert agency;
        EstimateBean EstimateBean = new EstimateBean();
        EstimateBean.index = 1;
        EstimateBean.eId = agency.Id;
        EstimateBean.name = 'test';
        EstimateBean.campaignId = agency.Id;
        EstimateBean.campaignName = 'test';
        EstimateBean.clientId = agency.Id;
        EstimateBean.clientName = 'test';
        EstimateBean.productId = agency.Id;
        EstimateBean.productName = 'test';
        
        //
        // EstimateBean.planType = 'test'
        EstimateBean.currencyName = 'test';
        EstimateBean.exchangeRate = 1;
        EstimateBean.billingType = 'test';
        EstimateBean.CTC = 1;
        EstimateBean.CampaignRecordTypeName = 'test';
         //public List<MediaPlan__c> mediaPlans = 'test' 
        Test.stopTest();
        
    }
}