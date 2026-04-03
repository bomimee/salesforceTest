/**
 * @description       : 
 * @author            : deokjun.kim@sobetec.com
 * @group             : 
 * @last modified on  : 03-29-2023
 * @last modified by  : deokjun.kim@sobetec.com
**/
@isTest
public with sharing class InterfaceCommonUtil_TEST {
    @TestSetup
    static void setup(){
        Interface__c if_0004 = new Interface__c(Name='IF-0004');        
        Interface__c if_0005 = new Interface__c(Name='IF-0005');
        Interface__c if_0006 = new Interface__c(Name='IF-0006');

        List<Interface__c> interfaceList = new List<Interface__c>{if_0004, if_0005, if_0006};

        insert interfaceList;

        Interface_Class__c ifc_0004 = new Interface_Class__c(Name='IFC-0004', Interface__c = interfaceList[0].Id);        
        Interface_Class__c ifc_0005 = new Interface_Class__c(Name='IFC-0005', Interface__c = interfaceList[1].Id);
        Interface_Class__c ifc_0006 = new Interface_Class__c(Name='IFC-0006', Interface__c = interfaceList[2].Id);

        List<Interface_Class__c> interfaceClaseList = new List<Interface_Class__c>{ifc_0004, ifc_0005, ifc_0006};

        insert interfaceClaseList;
    }    

    @isTest
    static void parameterThree(){
        String interfaceId = [SELECT Id FROM Interface__c WHERE Name = 'IF-0004' Limit 1][0].Id;
        InterfaceCommonUtil.InterfaceController interfaceController = new InterfaceCommonUtil.InterfaceController('recordId', 'ObjectName', interfaceId);    
        interfaceController.convert();
    }  

    @isTest
    static void parameterFour(){
        InterfaceCommonUtil.InterfaceController interfaceController = new InterfaceCommonUtil.InterfaceController('recordId', 'ObjectName', 'IF-0004', TRUE);        
    }  

    @isTest
    static void getInterfaceId(){
        InterfaceCommonUtil.getInterfaceId('IF-0004');
    }  

    @isTest
    static void getInterfaceClass(){
        InterfaceCommonUtil.getInterfaceClass('IFC-0004');
    }
    @isTest
    static void datetimeToString(){
        InterfaceCommonUtil.datetimeToString(Datetime.now());
    }  

    @isTest
    static void datetToString(){
        InterfaceCommonUtil.datetToString(Date.today());
    }  

    @isTest
    static void StringToDate(){
        InterfaceCommonUtil.StringToDate('20230303');
    }  

    @isTest
    static void decimalCheck(){
        InterfaceCommonUtil.decimalCheck('615');
    }  

    @isTest
    static void ResultMessage(){
        InterfaceCommonUtil.ResultMessage resultMsg = new InterfaceCommonUtil.ResultMessage();
        resultMsg.setError('SET ERROR !!!');
        resultMsg.setId('SETID');
        resultMsg.setResultCode('SUC');
    }        

}