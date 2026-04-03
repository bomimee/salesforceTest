/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 07-31-2024
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   03-25-2024   geonsang.park@sobetec.com   Initial Version
**/
@isTest
public with sharing class SearchSmartBill_InfoController_TEST {
    @TestSetup
    static void makeData(){
        UTIL_TestDataFactory.setData();
        Test.setMock(HttpCalloutMock.class, new IF_SamrtBill_Mock());
    }

    @isTest
    static void unitTest(){        
        SearchSmartBill_InfoController_TEST.makeData();  
        List<Interface__c> ifList = [SELECT Id FROM Interface__c];
        Test.startTest();
        // Interface__c if = UTIL_TestDataFactory.createInterface('INF_SFDC_SB_0005',);
        SearchSmartBill_InfoController.mock = new IF_SamrtBill_Mock();
        SearchSmartBill_InfoController.CallSmartBill('2024-03-01','2024-03-31','AR');
        SearchSmartBill_InfoController.getData('AR','2024-03-01','2024-03-31');
        SearchSmartBill_InfoController.getRowsPerPageFromKey('Search');
        Billing__c bill = [SELECT Id ,Name FROM Billing__c LIMIT 1];
        BillingDetail__c bd = [SELECT Id ,Name FROM BillingDetail__c LIMIT 1];
        SearchSmartBill_InfoController.getSearchData('2024-03-01','2024-03-31',bill.Name,bd.Name,'123-45-67890','테스트주식회사','123-45-67890','테스트바이어주식회사','AR','그룹엠','수신미승인','name desc','영수');
        SmartBillDataBatchSchedule sbdbc = new SmartBillDataBatchSchedule();
        SchedulableContext SC;
        sbdbc.execute(SC);
        CreateBillingDetailSchedule cbd = new CreateBillingDetailSchedule();
        cbd.execute(SC);
        FeeOrderIOCreateSchedule fo = new FeeOrderIOCreateSchedule();
        fo.execute(SC);
        MyException.forCoverage();
        List<CronTrigger> ctList = [SELECT Id, CronJobDetail.Name, CronJobDetailId, NextFireTime, PreviousFireTime, State, StartTime, EndTime, CronExpression, TimeZoneSidKey, OwnerId, LastModifiedById, CreatedById, CreatedDate, TimesTriggered
                            FROM CronTrigger ];
        SearchSmartBill_InfoController.getBatchDate();
        SearchSmartBill_InfoController.getSortList();
        SearchSmartBill_InfoController.getUpdateDate();
        try {
            SearchSmartBill_InfoController.CallSmartBill(null, null, null);
        } catch (Exception e) {
            System.debug(e.getMessage());
        }
        Test.stopTest();
    }
}