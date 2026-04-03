/* Test Code 위치 - IOPDFController_TEST */
public with sharing class IOInfoController {

    @AuraEnabled
    public static List<IO__c> getIoInfoByIoId(String ioId){

        List<IO__c> ioObjList = [
            SELECT Id, Name, Status__c, IO_Status__c
            FROM IO__c
            WHERE Id = :ioId
        ];
        return ioObjList;

    }
}