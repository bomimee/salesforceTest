@isTest
public with sharing class NotificationManager_TEST {
    @TestSetup
    static void makeData(){
        UTIL_TestDataFactory.setData();
    }

    @isTest
    static void testNotificationWithOrder() {
        Order__c orderObj = [SELECT Id, OwnerId FROM Order__c LIMIT 1];
        Test.startTest();
        NotificationManager.sendEmail('gildong1@gmkr.com', 'Order Request', orderObj.Id, 'Order', 'Order Request Comments');
        NotificationManager.sendEmail('gildong1@gmkr.com,gildong2@gmkr.com', 'Order Revision', orderObj.Id, 'Order', 'Order Revision Comments');
        NotificationManager.sendEmail('gildong1@gmkr.com', 'Order Canceled', orderObj.Id, 'Order', 'Order Canceled Comments');
        NotificationManager.sendEmail('gildong1@gmkr.com', 'Order Request(Revised)', orderObj.Id, 'Order', 'Order Request(Revised) Comments');
        NotificationManager.sendNotification(new List<String>{orderObj.OwnerId}, 'Order_To_Buyer', orderObj.Id, 'Order', 'Order_To_Buyer Comments');
        NotificationManager.sendNotification(new List<String>{orderObj.OwnerId}, 'Order_Revision_Request', orderObj.Id, 'Order', 'Order_Revision_Request Comments');
        NotificationManager.sendNotification(new List<String>{orderObj.OwnerId}, 'Order_Canceled_to_Planner', orderObj.Id, 'Order', 'Order_Canceled_to_Planner Comments');
        NotificationManager.sendNotification(new List<String>{orderObj.OwnerId}, 'Requested_Order_Revised', orderObj.Id, 'Order', 'Requested_Order_Revised Comments');
        Test.stopTest();
    }
    @isTest
    static void testNotificationWithEstimate() {
        Estimate__c estimateObj = [SELECT Id, Campaign__r.OwnerId, Campaign__r.Owner.Email FROM Estimate__c LIMIT 1];
        estimateObj.TotalAndTax__c = 7260000;
        update estimateObj;
        Test.startTest();
        NotificationManager.sendEmail('gildong1@gmkr.com', 'Client Approved(Estimate)', estimateObj.Id, 'Estimate', null);
        NotificationManager.sendEmail('gildong1@gmkr.com,gildong2@gmkr.com', 'Client Rejected(Estimate)', estimateObj.Id, 'Estimate', 'input comments');
        NotificationManager.sendNotification(new List<String>{estimateObj.Campaign__r.OwnerId}, 'Client_ApprovedEstimate', estimateObj.Id, 'Estimate', null);
        NotificationManager.sendNotification(new List<String>{estimateObj.Campaign__r.OwnerId}, 'Client_RejectedEstimate', estimateObj.Id, 'Estimate', 'input comments');
        Test.stopTest();
    }
    @isTest
    static void testNotificationWithBilling() {
        Billing__c billingObj = [SELECT Id, OwnerId FROM Billing__c LIMIT 1];
        Test.startTest();
        NotificationManager.sendEmail('gildong1@gmkr.com', 'Client Approved(Billing)', billingObj.Id, 'Billing', null);
        NotificationManager.sendEmail('gildong1@gmkr.com,gildong2@gmkr.com', 'Client Rejected(Billing)', billingObj.Id, 'Billing', 'comments');
        NotificationManager.sendNotification(new List<String>{billingObj.OwnerId}, 'Client_ApprovedBilling', billingObj.Id, 'Billing', null);
        NotificationManager.sendNotification(new List<String>{billingObj.OwnerId}, 'Client_RejectedBilling', billingObj.Id, 'Billing', 'comments');
        Test.stopTest();
    }
    @isTest
    static void testNotificationWithBillingDetail() {
        BillingDetail__c billingDetailObj = [SELECT Id, Billing__r.OwnerId FROM BillingDetail__c LIMIT 1];
        Test.startTest();
        NotificationManager.sendEmail('gildong1@gmkr.com', 'BillingDetail Canceled', billingDetailObj.Id, 'BillingDetail', 'input comments');
        NotificationManager.sendNotification(new List<String>{billingDetailObj.Billing__r.OwnerId}, 'BillingDetail_Canceled', billingDetailObj.Id, 'BillingDetail', 'input comments');
        Test.stopTest();
    }
    @isTest
    static void testNotificationWithIO() {
        IO__c ioObj = [SELECT Id, OwnerId FROM IO__c LIMIT 1];
        Vendor__c vendorObj = [SELECT Id FROM Vendor__c LIMIT 1];
        List<IO_Generate__c> ioGenerateList = new List<IO_Generate__c>{
            new IO_Generate__c(Master_File_Attach__c=true, Vendor__c=vendorObj.Id, Send_Date__c=Date.today()),
            new IO_Generate__c(Master_File_Attach__c=true, Vendor__c=vendorObj.Id, Send_Date__c=Date.today())
        };
        insert ioGenerateList;
        ioObj.IO_Generate__c = ioGenerateList[0].Id;
        update ioObj;

        Test.startTest();
        NotificationManager.sendEmail('gildong1@gmkr.com', 'Vendor Approved(IO)', ioGenerateList[0].Id, 'IO', 'input comments');
        NotificationManager.sendEmail('gildong1@gmkr.com', 'Vendor Rejected(IO)', ioGenerateList[1].Id, 'IO', 'comments');
        NotificationManager.sendEmail('gildong1@gmkr.com', 'IO Request(Revised)', ioObj.Id, 'IO', 'comments');
        NotificationManager.sendEmail('gildong1@gmkr.com', 'IO Canceled', ioObj.Id, 'IO', 'comments');
        NotificationManager.sendEmail('gildong1@gmkr.com', 'IO Revision', ioObj.Id, 'IO', 'comments');
        NotificationManager.sendNotification(new List<String>{ioObj.OwnerId}, 'Vendor_ApprovedIO', ioGenerateList[0].Id, 'IO', 'comments');
        NotificationManager.sendNotification(new List<String>{ioObj.OwnerId}, 'Vendor_RejectedIO', ioGenerateList[1].Id, 'IO', 'comments');
        NotificationManager.sendNotification(new List<String>{ioObj.OwnerId}, 'Requested_IO_revised', ioObj.Id, 'IO', 'comments');
        NotificationManager.sendNotification(new List<String>{ioObj.OwnerId}, 'IO_Canceled_to_Planner', ioObj.Id, 'IO', 'comments');
        NotificationManager.sendNotification(new List<String>{ioObj.OwnerId}, 'IO_Revision_Request', ioObj.Id, 'IO', 'comments');
        Test.stopTest();
    }
}