/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 06-17-2024
 * @last modified by  : geonsang.park@sobetec.com 
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   06-17-2024   geonsang.park@sobetec.com   Initial Version
**/
@isTest
public with sharing class MediaPlanWrapper_TEST {
    @TestSetup
    static void makeData(){
        //UTIL_TestDataFactory.setData();
    }
    @IsTest
    static void unitTest(){
        
        Test.startTest();
        
        MediaPlanWrapper.MediaPlanDetailForOrderWrapper wrapperForOrder= new MediaPlanWrapper.MediaPlanDetailForOrderWrapper();
        wrapperForOrder.ActualCost   = 1;
        wrapperForOrder.BillingMonth  = 1;
        wrapperForOrder.BillingYear  = 1;
        wrapperForOrder.BookingMonth = 1;
        wrapperForOrder.BookingYear  = 1;
        wrapperForOrder.StartDate       = system.today(); 
        wrapperForOrder.EndDate         = system.today(); 
        wrapperForOrder.MediaPlan      = 'Test Wrapper';    
        wrapperForOrder.PlanCost     = 1;
        wrapperForOrder.Description    = 'Test Wrapper';    
        wrapperForOrder.Vendor         = 'Test Wrapper';    
        wrapperForOrder.MediaType      = 'Test Wrapper';    
        wrapperForOrder.Campaign      = 'Test Wrapper';     
        wrapperForOrder.Agency       = 'Test Wrapper';      
        wrapperForOrder.MCAmount     = 1;
        wrapperForOrder.ACAmount     = 1;
        wrapperForOrder.ActualCostNet= 1;
        wrapperForOrder.ProratedACCost = 1;
        wrapperForOrder.ProratedCost = 1;

        MediaPlanWrapper.MediaPlanForOrderWrapper wrapper= new MediaPlanWrapper.MediaPlanForOrderWrapper();
        wrapper.name = 'Test Wrapper';
        wrapper.Id       = 'Test Wrapper';         
        wrapper.Name              = 'Test Wrapper';      
        wrapper.StartDate        = system.today();
        wrapper.EndDate      = system.today();       
        wrapper.Vendor        = 'Test Wrapper';          
        wrapper.TaxBillingType  = 'Test Wrapper';           
        wrapper.AC            = 1;   
        wrapper.MC               = 1;
        wrapper.AgencyCommission = 1;
        wrapper.MediaCommission  = 1;
        wrapper.ACType = 'On Gross';
        wrapper.IsMerged = true;
        //wrapper.planDetailList  = new List<MediaPlanDetailForOrderWrapper>{wrapperForOrder};
       
        
        Test.stopTest();
        
    }
}