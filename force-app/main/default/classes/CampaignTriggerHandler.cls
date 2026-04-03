public with sharing class CampaignTriggerHandler extends TriggerHandler{
    
    public CampaignTriggerHandler() {
        
    }
    
    public override void onBeforeInsert(List<sObject> news){		       
        List<Campaign__c> campList = (List<Campaign__c>) news;
        Set<String> clientIds = new Set<String>();
        for(Campaign__c camp : campList) {
            clientIds.add(camp.Client__c);

            // 2025-11-21 기존 주석 처리되어있었으나 케이스로 요청으로 주석 해제 00002221
            List<Campaign__c> campLists = [SELECT Id FROM Campaign__c WHERE Name = :camp.Name];
                if(campLists.size() > 0) {                 
                    camp.addError('Campaign Name is already exist.');
                }
            }
        List<Client__c> cliList = [SELECT Id, Agency_For_Sharing__c, Team_For_Sharing__c, Name FROM Client__c WHERE Id IN :clientIds];
        Map<String, Client__c> clientMap = new Map<String, Client__c>();
        for(Client__c cli : cliList) {
            clientMap.put(cli.Id, cli);
        }
        
        for(Campaign__c camp : campList) {
            if(camp.Client__c != null) {
                Client__c cli = clientMap.get(camp.Client__c);
                camp.Agency__c = cli.Agency_For_Sharing__c;
                camp.Team__c = cli.Team_For_Sharing__c;
                camp.ClientName__c = cli.Name;
            }
        }
    }
    // public override void onAfterInsert(List<sObject> news){		
        
    // }
    // public override void onBeforeUpdate(List<sObject> olds, List<sObject> news, Map<Id, sObject> oldMap, Map<Id, sObject> newMap){		
    //     List<Campaign__c> campList = (List<Campaign__c>) news;
    //     for(Campaign__c camp : campList) {
    //         List<Campaign__c> campLists = [SELECT Id FROM Campaign__c WHERE Name = :camp.Name];
    //         if(campLists.size() > 0) {
    //             for(Campaign__c camps : campLists) {
    //                 if(camps.Id != camps.Id) {
    //                     camp.addError('Campaign Name is already exist.');
    //                 }
    //             }
    //             //
    //         }
    //     }
        
    // }
    // public override void onAfterUpdate(List<sObject> olds, List<sObject> news, Map<Id, sObject> oldMap, Map<Id, sObject> newMap){		
        
    // }
}