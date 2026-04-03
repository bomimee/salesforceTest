/**
 * @description       : 
 * @author            : deokjun.kim@sobetec.com
 * @group             : 
 * @last modified on  : 03-29-2023
 * @last modified by  : deokjun.kim@sobetec.com
**/
@isTest
public with sharing class InterfaceCommonLog_TEST {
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
    static void noParameter(){
        InterfaceCommonLog.interfaceLog interfaceLog = new InterfaceCommonLog.interfaceLog();        

        // etc
        interfaceLog.exceutionTime = 100;
        interfaceLog.batchStartTime = System.now();
        interfaceLog.batchEndTime = System.now();
        interfaceLog.logText = 'log Text';
    }

    @isTest
    static void parameter(){
        InterfaceCommonLog commonLog = new InterfaceCommonLog();         

        InterfaceCommonLog.interfaceLog interfaceLog = new InterfaceCommonLog.interfaceLog('IF-0004', 'IFC-0004');        
               
        commonlog.insertLog(new List<InterfaceCommonLog.interfaceLog>{interfaceLog});  
    }    

    @isTest
    static void parameterError(){
        InterfaceCommonLog commonLog = new InterfaceCommonLog();         

        InterfaceCommonLog.interfaceLog interfaceLog = new InterfaceCommonLog.interfaceLog('IF-0004', 'IFC-0004');        
        interfaceLog.ErrorText = new List<String>();
        interfaceLog.ErrorText.add('Is Test Code Error TEST!!!');

        commonlog.insertLog(new List<InterfaceCommonLog.interfaceLog>{interfaceLog});  
    }      
}