@isTest
public with sharing class ApexErrorLogger_TEST {
    @TestSetup
    static void makeData(){
        
    }

    @isTest
    static void inserFailLog() {
        ApexErrorLogger logger = new ApexErrorLogger();
        logger.addLog('비동기Id', 'ApexErrorLogger_TEST', 'inserFailLog', 'BatchApex', 'log 사유');
        logger.insertLog();
    }

    @isTest
    static void inserAsync() {
        ApexErrorLogger logger = new ApexErrorLogger();
        ApexErrorLogger.logAsync('비동기Id', 'ApexErrorLogger_TEST', 'inserFailLog', 'BatchApex', 'log 사유');
    }
}