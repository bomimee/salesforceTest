/**
 * @description       : 
 * @author            : JangJunHee
 * @group             : 
 * @last modified on  : 02-02-2026
 * @last modified by  : JangJunHee
**/
@isTest
public with sharing class LookupFieldController_TEST {
    // @TestSetup
    // static void makeData(){
        
    // }
    
    @isTest(SeeAllData=true)
    static void testLookupAccountFiled(){
        Test.startTest();
        List<sObject> searchResultList = LookupFieldController.obtainObjectList(null, 'Account', '', '', '', '', '', '');
        SObject selectResult = LookupFieldController.obtainObjectById(searchResultList.get(0).Id, 'Account');
        SObject selectResultNotId = LookupFieldController.obtainObjectById('', 'Account');
        List<sObject> recnetResultList = LookupFieldController.showRecentViewed('Account', '', '', '', '', '', '');
        Test.stopTest();
    }

    @isTest(SeeAllData=true)
    static void testLookupVendorFiled() {
        UTIL_TestDataFactory.setData();
        String mediaId = [SELECT Id, Media__c FROM MediaVendorMapping__c ORDER BY CreatedDate Desc LIMIT 1].Media__c;
        
        Test.startTest();
        List<sObject> searchResultList = LookupFieldController.obtainObjectList('한국', 'Vendor__c', 'Media__c', mediaId, '', '', '', '');
        List<sObject> recnetResultList = LookupFieldController.showRecentViewed('MediaVendor__c', 'Media__c', mediaId, '', '', '', '');
        Test.stopTest();
    }

    @isTest
    static void testRunQuery() {
        Test.startTest();
        List<sObject> caseListLastViewd = LookupFieldController.runQuery('Case', '', true);
        List<sObject> accountList = LookupFieldController.runQuery('Account', 'searchkeyword', false);
        List<sObject> caseList = LookupFieldController.runQuery('Case', 'searchkeyword', false);
        List<sObject> userList = LookupFieldController.runQuery('User', 'searchkeyword', false);
        List<sObject> contactList = LookupFieldController.runQuery('Contact', 'searchkeyword', false);
        List<sObject> leadList = LookupFieldController.runQuery('Lead', 'searchkeyword', false);
        List<sObject> productList = LookupFieldController.runQuery('Product2', 'searchkeyword', false);
        List<sObject> contractList = LookupFieldController.runQuery('Contract', 'searchkeyword', false);
        List<sObject> orderList = LookupFieldController.runQuery('Order', 'searchkeyword', false);
        List<sObject> orderItemList = LookupFieldController.runQuery('OrderItem', 'searchkeyword', false);        
        Test.stopTest();
    }

    @isTest
    static void testGetInfoWrapper() {
        Test.startTest();
        LookupFieldController.InfoWrapper userInfo = LookupFieldController.getInfo('User');
        LookupFieldController.InfoWrapper OrderInfo = LookupFieldController.getInfo('Order');
        LookupFieldController.InfoWrapper SearchInfo = LookupFieldController.getInfo('Search');
        Test.stopTest();
    }
}