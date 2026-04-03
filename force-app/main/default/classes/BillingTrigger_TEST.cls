/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 01-23-2025
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   04-09-2024   geonsang.park@sobetec.com   Initial Version
**/
@isTest
public with sharing class BillingTrigger_TEST {
    @TestSetup
    static void makeData(){
        UTIL_TestDataFactory.setData();
        profile adminProfile = [SELECT Id, Name FROM profile WHERE Name IN ('System Administrator', '시스템 관리자')];
        UTIL_TestDataFactory.createTestUser('Planner Profile');
        
        
    }

    @isTest
    static void testBillingTriggerHandler() {
        List<String> fieldList = new List<String>(Schema.getGlobalDescribe().get('Billing__c').getDescribe().fields.getMap().keySet());
        String query = 'SELECT ' + String.join(fieldList, ',') + ' FROM Billing__c ORDER BY CreatedDate DESC LIMIT 5';
        System.debug(query);
        List<Billing__c> billingList = Database.query(query);
        
        Test.startTest();
        User user = [SELECT Id, Name, Profile.Name FROM User WHERE Profile.Name = 'Planner Profile' LIMIT 1];
        BillingTriggerHandler handler = new BillingTriggerHandler();
        handler.isExecuting = true;
        handler.operationType = TriggerOperation.BEFORE_INSERT;
        List<Billing__c> upBillingList = new List<Billing__c>();
        List<Billing__c> upBillingList2 = new List<Billing__c>();
        for(Billing__c obj : billingList){
            obj.Status__c = CommonConstants.BILLING_STATUS_REVIEWING_BILL;
            obj.EmailSent__c = false;
            upBillingList.add(obj);
        }
        handler.onBeforeInsert(upBillingList);


        List<Billing__c> updateBillingList = new List<Billing__c>();
        for (Billing__c obj : billingList) {
            Billing__c tmpObj = obj.clone(true, true, false, false);
            tmpObj.Status__c = CommonConstants.BILLING_STATUS_BILLING_ACCEPTED;
            tmpObj.EmailSent__c = true;
            updateBillingList.add(tmpObj);            
        }

        List<Billing__c> updateBillingList2 = new List<Billing__c>();
        for (Billing__c obj : billingList) {
            Billing__c tmpObj = obj.clone(true, true, false, false);
            tmpObj.Status__c = CommonConstants.BILLING_STATUS_REVIEWING_BILL;
            tmpObj.EmailSent__c = false;
            tmpObj.Invoice_Date__c = Date.today();
            tmpObj.Invoice_Title__c = 'title';
            updateBillingList2.add(tmpObj);
        }

        
        
        handler.operationType = TriggerOperation.BEFORE_UPDATE;
        handler.onBeforeUpdate(upBillingList, updateBillingList, new Map<Id, Billing__c>(upBillingList), new Map<Id, Billing__c>(updateBillingList));
        handler.onBeforeUpdate(upBillingList, updateBillingList, new Map<Id, Billing__c>(upBillingList), new Map<Id, Billing__c>(updateBillingList));
        
        handler.onBeforeUpdate(upBillingList, updateBillingList2, new Map<Id, Billing__c>(upBillingList), new Map<Id, Billing__c>(updateBillingList2));
        
        handler.operationType = TriggerOperation.AFTER_UPDATE;
        handler.onAfterUpdate(billingList, updateBillingList, new Map<Id, Billing__c>(billingList), new Map<Id, Billing__c>(updateBillingList));
        
        Test.stopTest();
    }

    @isTest
    static void testBillingTriggerHandler2(){
        List<String> fieldList = new List<String>(Schema.getGlobalDescribe().get('Billing__c').getDescribe().fields.getMap().keySet());
        String query = 'SELECT ' + String.join(fieldList, ',') + ' FROM Billing__c ORDER BY CreatedDate DESC LIMIT 5';
        System.debug(query);
        List<Billing__c> billingList = Database.query(query);
        
        Test.startTest();
        User user = [SELECT Id, Name, Profile.Name FROM User WHERE Profile.Name = 'Planner Profile' LIMIT 1];
        BillingTriggerHandler handler = new BillingTriggerHandler();
        handler.isExecuting = true;
        handler.operationType = TriggerOperation.BEFORE_INSERT;
        List<Billing__c> upBillingList2 = new List<Billing__c>();
        for(Billing__c obj : billingList){
            obj.Status__c = CommonConstants.BILLING_STATUS_ACTUALIZED;
            // obj.BillingYear__c = '2024';
            obj.BillingMonth__c = 9;
            upBillingList2.add(obj);
        }
        handler.onBeforeInsert(upBillingList2);

        List<Billing__c> updateBillingList3 = new List<Billing__c>();
        for(Billing__c obj : billingList){
            Billing__c tmpObj = obj.clone(true, true, false, false);
            tmpObj.Status__c = CommonConstants.BILLING_STATUS_ACTUALIZED;
            // obj.BillingYear__c = '2025';
            tmpObj.BillingMonth__c = 10;
            tmpObj.IsPDFType__c = 'GC_AC_M';
            updateBillingList3.add(tmpObj);
        }
        handler.operationType = TriggerOperation.AFTER_UPDATE;
        handler.onAfterUpdate(upBillingList2, updateBillingList3, new Map<Id, Billing__c>(upBillingList2), new Map<Id, Billing__c>(updateBillingList3));
        Test.stopTest();
    }

    @isTest
    static void testBillingTriggerHandler3(){
        List<String> fieldList = new List<String>(Schema.getGlobalDescribe().get('Billing__c').getDescribe().fields.getMap().keySet());
        String query = 'SELECT ' + String.join(fieldList, ',') + ' FROM Billing__c ORDER BY CreatedDate DESC LIMIT 5';
        System.debug(query);
        List<Billing__c> billingList = Database.query(query);
        
        Test.startTest();
        User user = [SELECT Id, Name, Profile.Name FROM User WHERE Profile.Name = 'Planner Profile' LIMIT 1];
        BillingTriggerHandler handler = new BillingTriggerHandler();
        handler.isExecuting = true;
        handler.operationType = TriggerOperation.BEFORE_INSERT;
        List<Billing__c> upBillingList2 = new List<Billing__c>();
        for(Billing__c obj : billingList){
            obj.Status__c = CommonConstants.BILLING_STATUS_ACTUALIZED;
            obj.BillingMonth__c = 9;
            upBillingList2.add(obj);
        }
        handler.onBeforeInsert(upBillingList2);

        List<Billing__c> updateBillingList3 = new List<Billing__c>();
        for(Billing__c obj : billingList){
            Billing__c tmpObj = obj.clone(true, true, false, false);
            tmpObj.Status__c = CommonConstants.BILLING_STATUS_ACTUALIZED;
            tmpObj.BillingYear__c = '2024';
            tmpObj.BillingMonth__c = 10;
            tmpObj.IsPDFType__c = 'GC_AC_M';
            updateBillingList3.add(tmpObj);
        }
        handler.operationType = TriggerOperation.AFTER_UPDATE;
        handler.onAfterUpdate(upBillingList2, updateBillingList3, new Map<Id, Billing__c>(upBillingList2), new Map<Id, Billing__c>(updateBillingList3));
        Test.stopTest();
    }

    // @isTest
    // static void testBillingTriggerHandler4(){
    //     List<String> fieldList = new List<String>(Schema.getGlobalDescribe().get('Billing__c').getDescribe().fields.getMap().keySet());
    //     String query = 'SELECT ' + String.join(fieldList, ',') + ' FROM Billing__c ORDER BY CreatedDate DESC LIMIT 5';
    //     System.debug(query);
    //     List<Billing__c> billingList = Database.query(query);
        
    //     Test.startTest();
    //     User user = [SELECT Id, Name, Profile.Name FROM User WHERE Profile.Name = 'Planner Profile' LIMIT 1];
    //     BillingTriggerHandler handler = new BillingTriggerHandler();
    //     handler.isExecuting = true;
    //     handler.operationType = TriggerOperation.BEFORE_INSERT;
    //     List<Billing__c> upBillingList2 = new List<Billing__c>();
    //     for(Billing__c obj : billingList){
    //         obj.Status__c = CommonConstants.BILLING_STATUS_REVIEWING_BILL;
    //         obj.IsCanceled__c = true;
    //         upBillingList2.add(obj);
    //     }
    //     handler.onBeforeInsert(upBillingList2);

    //     List<Billing__c> updateBillingList3 = new List<Billing__c>();
    //     for(Billing__c obj : billingList){
    //         Billing__c tmpObj = obj.clone(true, true, false, false);
    //         tmpObj.Status__c = CommonConstants.BILLING_STATUS_ACTUALIZED;                        
    //         updateBillingList3.add(tmpObj);
    //     }
    //     handler.operationType = TriggerOperation.AFTER_UPDATE;
    //     handler.onAfterUpdate(upBillingList2, updateBillingList3, new Map<Id, Billing__c>(upBillingList2), new Map<Id, Billing__c>(updateBillingList3));
    //     Test.stopTest();
    // }

    @isTest
    static void testBillingTriggerHandler5(){
        List<String> fieldList = new List<String>(Schema.getGlobalDescribe().get('Billing__c').getDescribe().fields.getMap().keySet());
        String query = 'SELECT ' + String.join(fieldList, ',') + ' FROM Billing__c ORDER BY CreatedDate DESC LIMIT 5';
        System.debug(query);
        List<Billing__c> billingList = Database.query(query);
        
        Test.startTest();
        User user = [SELECT Id, Name, Profile.Name FROM User WHERE Profile.Name = 'Planner Profile' LIMIT 1];
        BillingTriggerHandler handler = new BillingTriggerHandler();
        handler.isExecuting = true;
        handler.operationType = TriggerOperation.BEFORE_INSERT;
        List<Billing__c> upBillingList2 = new List<Billing__c>();
        for(Billing__c obj : billingList){
            obj.Status__c = CommonConstants.BILLING_STATUS_ACTUALIZED;
            obj.IsPDFType__c = null;
            upBillingList2.add(obj);
        }
        handler.onBeforeInsert(upBillingList2);

        List<Billing__c> updateBillingList3 = new List<Billing__c>();
        for(Billing__c obj : billingList){
            Billing__c tmpObj = obj.clone(true, true, false, false);
            tmpObj.Status__c = CommonConstants.BILLING_STATUS_CREATE_PLAN_REVIEW;                        
            updateBillingList3.add(tmpObj);
        }
        handler.operationType = TriggerOperation.AFTER_UPDATE;
        handler.onAfterUpdate(upBillingList2, updateBillingList3, new Map<Id, Billing__c>(upBillingList2), new Map<Id, Billing__c>(updateBillingList3));
        Test.stopTest();
    }

    @isTest
    static void testBillingTriggerHandler6() {
        List<String> fieldList = new List<String>(Schema.getGlobalDescribe().get('Billing__c').getDescribe().fields.getMap().keySet());
        String query = 'SELECT ' + String.join(fieldList, ',') + ' FROM Billing__c ORDER BY CreatedDate DESC LIMIT 5';
        System.debug(query);
        List<Billing__c> billingList = Database.query(query);
        
        Test.startTest();
        User user = [SELECT Id, Name, Profile.Name FROM User WHERE Profile.Name = 'Planner Profile' LIMIT 1];
        BillingTriggerHandler handler = new BillingTriggerHandler();
        handler.isExecuting = true;
        handler.operationType = TriggerOperation.BEFORE_INSERT;
        List<Billing__c> upBillingList = new List<Billing__c>();
        List<Billing__c> upBillingList2 = new List<Billing__c>();
        for(Billing__c obj : billingList){
            obj.Status__c = CommonConstants.BILLING_STATUS_ACTUALIZED;
            obj.EmailSent__c = false;
            upBillingList.add(obj);
        }
        handler.onBeforeInsert(upBillingList);


        List<Billing__c> updateBillingList = new List<Billing__c>();
        for (Billing__c obj : billingList) {
            Billing__c tmpObj = obj.clone(true, true, false, false);
            tmpObj.Status__c = CommonConstants.BILLING_STATUS_BILLING_ACCEPTED;
            tmpObj.EmailSent__c = true;
            updateBillingList.add(tmpObj);            
        }

        List<Billing__c> updateBillingList2 = new List<Billing__c>();
        for (Billing__c obj : billingList) {
            Billing__c tmpObj = obj.clone(true, true, false, false);
            tmpObj.Status__c = CommonConstants.BILLING_STATUS_CREATE_PLAN_REVIEW;
            tmpObj.EmailSent__c = false;
            tmpObj.Invoice_Date__c = Date.today();
            tmpObj.BillingYear__c = '2024';
            tmpObj.BillingMonth__c = 01;
            tmpObj.Invoice_Title__c = 'title';
            updateBillingList2.add(tmpObj);
        }

        
        
        handler.operationType = TriggerOperation.BEFORE_UPDATE;
        handler.onBeforeUpdate(upBillingList, updateBillingList, new Map<Id, Billing__c>(upBillingList), new Map<Id, Billing__c>(updateBillingList));
        handler.onBeforeUpdate(upBillingList, updateBillingList, new Map<Id, Billing__c>(upBillingList), new Map<Id, Billing__c>(updateBillingList));
        
        handler.onBeforeUpdate(upBillingList, updateBillingList2, new Map<Id, Billing__c>(upBillingList), new Map<Id, Billing__c>(updateBillingList2));
        
        handler.operationType = TriggerOperation.AFTER_UPDATE;
        handler.onAfterUpdate(billingList, updateBillingList, new Map<Id, Billing__c>(billingList), new Map<Id, Billing__c>(updateBillingList));
        
        Test.stopTest();
    }
}