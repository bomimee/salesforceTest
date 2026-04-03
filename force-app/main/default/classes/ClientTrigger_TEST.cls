@isTest
public with sharing class ClientTrigger_TEST {
    @TestSetup
    static void makeData(){
        UTIL_TestDataFactory.setData();
    }

    @isTest
    static void testClientTriggerHandler() {
        List<String> fieldList = new List<String>(Schema.getGlobalDescribe().get('Client__c').getDescribe().fields.getMap().keySet());
        String query = 'SELECT ' + String.join(fieldList, ',') + ' FROM Client__c ORDER BY CreatedDate DESC LIMIT 5';
        System.debug(query);
        List<Client__c> clientList = Database.query(query);

        Test.startTest();
        ClientTriggerHandler handler = new ClientTriggerHandler();
        handler.isExecuting = true;
        handler.operationType = TriggerOperation.BEFORE_INSERT;
        for (Client__c obj : clientList) {
            obj.Tax__c = '10';
        }
        handler.onBeforeInsert(clientList);

        List<Client__c> updateClientList = new List<Client__c>();
        for (Client__c obj : clientList) {
            Client__c tmpObj = obj.clone(true, true, false, false);
            tmpObj.AgencyMapping__c = null;
            tmpObj.Team__c = 'EM_Google';
            tmpObj.Tax__c = '0';
            updateClientList.add(tmpObj);
        }
        handler.operationType = TriggerOperation.BEFORE_UPDATE;
        handler.onBeforeUpdate(clientList, updateClientList, new Map<Id, Client__c>(clientList), new Map<Id, Client__c>(updateClientList));

        Test.stopTest();
    }

}