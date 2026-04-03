/**
 * @description       : 
 * @author            : deokjun.kim@sobetec.com
 * @group             : 
 * @last modified on  : 02-26-2024
 * @last modified by  : geonsang.park@sobetec.com
**/
@isTest
public with sharing class IF_SmartBill_TEST {
    @TestSetup
    static void makeData(){
        UTIL_TestDataFactory.setData();    
    }

    @isTest
    public static void encrytCertKeyTest() {
        Test.StartTest();
        String password = '1234567890123456';
        // IF_SmartBill.encrytCertKey(password);        
        Test.StopTest();
    }

    @isTest
    public static void cancelBillingTest() {
        Test.StartTest();        
        // Test.setMock(HttpCalloutMock.class, new IF_SamrtBill_Mock());
        String SendComRegno;
        String ReceiveComRegno;
        IF_SmartBillWrapper.BillingCancelReqWrapper reqWrapper = new IF_SmartBillWrapper.BillingCancelReqWrapper(SendComRegno, ReceiveComRegno);
        reqWrapper.ConversationId = new List<String>{'ConversationId'};
        IF_SmartBill.cancelBilling(reqWrapper);        
        Test.StopTest();
    }

    @isTest
    public static void sendBillingTest() {
        Test.StartTest();
        // Test.setMock(HttpCalloutMock.class, new IF_SamrtBill_Mock());
        String SendComRegno = 'SendComRegno';
        String ReceiveComRegno = 'ReceiveComRegno';
        IF_SmartBillWrapper.BillingReqWrapper reqWrapper = new IF_SmartBillWrapper.BillingReqWrapper(SendComRegno, ReceiveComRegno,Datetime.now());        
        reqWrapper.ConversationId = new List<String>{'ConversationId'};
        IF_SmartBill.sendBilling(reqWrapper);        
        Test.StopTest();
    }

    @isTest
    public static void reSendBillingTest() {
        Test.StartTest();
        // Test.setMock(HttpCalloutMock.class, new IF_SamrtBill_Mock());
        String SendComRegno = 'SendComRegno';
        IF_SmartBillWrapper.BillingReqWrapper reqWrapper = new IF_SmartBillWrapper.BillingReqWrapper(SendComRegno);
        reqWrapper.ConversationId = new List<String>{'ConversationId'};
        IF_SmartBill.reSendBilling(reqWrapper);        
        Test.StopTest();
    }

    @isTest
    public static void getBillingPreviewTest() {
        Test.StartTest();        
        Test.setMock(HttpCalloutMock.class, new IF_SamrtBill_Mock());
        IF_SmartBill.getBillingPreview();        
        Test.StopTest();
    }

    @isTest
    public static void getSequanceNumberTest() {
        Test.StartTest();
        String interfaceID = 'interfaceID';
        Integer length = 0;
        IF_SmartBill.getSequanceNumber(interfaceID, length, Datetime.now());        
        Test.StopTest();
    }

    @isTest
    public static void getMessageIdTest() {
        Test.StartTest();
        String Action = 'Action';
        IF_SmartBill.getMessageId(Action);        
        Test.StopTest();
    }

}