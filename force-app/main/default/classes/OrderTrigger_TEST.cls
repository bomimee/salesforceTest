@isTest
public with sharing class OrderTrigger_TEST {
    @TestSetup
    static void makeData(){
        UTIL_TestDataFactory.setData();
    }

    @isTest
    static void testOrderTriggerHandler(){
        List<String> fieldList = new List<String>(Schema.getGlobalDescribe().get('Order__c').getDescribe().fields.getMap().keySet());
        String query = 'SELECT ' + String.join(fieldList, ',') + ' FROM Order__c ORDER BY CreatedDate DESC LIMIT 5';
        System.debug(query);
        List<Order__c> orderList = Database.query(query);

        Test.startTest();
        OrderTriggerHandler handler = new OrderTriggerHandler();
        handler.isExecuting = true;
        handler.operationType = TriggerOperation.BEFORE_INSERT;
        handler.onBeforeInsert(orderList);
        Test.stopTest();
        
    }
}