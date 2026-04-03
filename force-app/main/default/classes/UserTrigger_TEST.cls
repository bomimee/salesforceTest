/**
 * @description       : 
 * @author            : 
 * @last modified on  : 2024-09-06
 * @last modified by  : chungwoo.lee@sobetec.com
**/
@isTest
public with sharing class UserTrigger_TEST {
    @TestSetup
    static void makeData(){
        // Create User
        List<User> userList = new List<User>();
        String profileName = 'Planner Profile';
        userList.add( UTIL_TestDataFactory.createTestUser(profileName) );
        userList.add( UTIL_TestDataFactory.createTestUser(profileName, 'CEO') );
        insert userList;

        
    }

    @isTest
    static void testUserTriggerHandler() {

        List<String> fieldList = new List<String>(Schema.getGlobalDescribe().get('User').getDescribe().fields.getMap().keySet());
        String query = 'SELECT ' + String.join(fieldList, ',') + ' FROM User ORDER BY CreatedDate DESC LIMIT 10';
        System.debug(query);
        List<User> userList = Database.query(query);

        List<Employee__c> empList = new List<Employee__c>();
        for (User user : userList) {
            Employee__c emp = new Employee__c();
            emp.User__c = user.Id;
            emp.Name = user.LastName; 

            insert emp;
        }

        Map<Id, sObject> oldMap = new Map<Id, sObject>();
        Map<Id, sObject> newMap = new Map<Id, sObject>();

        Test.startTest();
        UserTriggerHandler handler = new UserTriggerHandler();
        handler.isExecuting = true;
        handler.operationType = TriggerOperation.AFTER_INSERT;
        handler.onAfterInsert(userList);

        handler.onAfterUpdate(new List<sObject>(), userList, oldMap, newMap);
        Test.stopTest();
    }

}