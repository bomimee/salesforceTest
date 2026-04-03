public with sharing class ClientTriggerHandler extends TriggerHandler{
    
    public ClientTriggerHandler() {
        
    }
    
    public override void onBeforeInsert(List<sObject> news){		       
        if(isExecuting){	
            List<Client__c> cliList = (List<Client__c>) news;
            Set<String> agencyIds = new Set<String>();

            for(Client__c cli : cliList) {
                agencyIds.add(cli.AgencyMapping__c);
                
                // Zero Tax
                if(cli.Is_Zero_Tax__c || cli.Tax__c == '0'){
                    cli.Tax__c = '0';
                    cli.Is_Zero_Tax__c = true;
                }              
            }
            List<Agency__c> agencyList = [SELECT Id, Agency_Name_For_Sharing__c FROM Agency__c WHERE Id IN :agencyIds];
            Map<String, Agency__c> agencyMap = new Map<String, Agency__c>();
            for(Agency__c agency : agencyList){
                agencyMap.put(agency.Id, agency);
            }
            for(Client__c cli : cliList){
                if(cli.AgencyMapping__c != null){
                    Agency__c agency = agencyMap.get(cli.AgencyMapping__c);
                    cli.Agency_For_Sharing__c = agency.Agency_Name_For_Sharing__c;

                    // 2024-01-05 Agency 추가
                    cli.Agency__c = cli.Agency_For_Sharing__c;

                    // Team 필요 시, 추후 추가
                }
            }
        }
    }
    public override void onAfterInsert(List<sObject> news){		
        
    }

    //잠깐 주석 !
    public override void onBeforeUpdate(List<sObject> olds, List<sObject> news, Map<Id, sObject> oldMap, Map<Id, sObject> newMap){
        // 소연
        List<Client__c> cliList = (List<Client__c>)news;
        Set<String> agencyIds = new Set<String>();
        // User loginUser = [SELECT Id, Profile.Name FROM User WHERE Id =: UserInfo.getUserId()];

        for(Client__c obj : cliList){

            Client__c oldClient 	= (Client__c)oldMap.get(obj.Id);
            Client__c newClient		= (Client__c)newMap.get(obj.Id);
            
            // if(loginUser.Profile.Name.contains('Planner')) {
            //     if(oldClient.BillingSelectedFields__c == newClient.BillingSelectedFields__c) {
            //         obj.addError('You can not edit the record.');
            //     }
            //     else if(oldClient.QuotationSelectedFields__c == newClient.QuotationSelectedFields__c) {
            //         obj.addError('You can not edit the record.');
            //     }
            // }
            agencyIds.add(obj.AgencyMapping__c);
            
            // Check if AgencyMapping__c field is changed and not null
            if (newClient.AgencyMapping__c != oldClient.AgencyMapping__c) {
                newClient.Agency_For_Sharing__c = newClient.AgencyMapping__c;
            }

            if(newClient.Team__c != oldClient.Team__c){
                newClient.Team_For_Sharing__c = newClient.Team__c;
            }
            
            // Team 일시 주석 처리
            // Check if Team__c field is changed and not null
            // if (newClient.Team__c != null && newClient.Team__c != oldClient.Team__c) {
            //     newClient.Team_For_Sharing__c = newClient.Team__c;
            // }

            // Zero Tax
            if (newClient.Tax__c != oldClient.Tax__c){
                if(newClient.Tax__c == '0'){
                    newClient.Tax__c = '0';
                    newClient.Is_Zero_Tax__c = true;
                }else{
                    newClient.Is_Zero_Tax__c = false;
                }
            }

            // 추후 주석 제거
            /*String agency = obj.Team__c.split('_')[0];
            if( (obj.AgencyMapping__c == 'WAVEMAKER' && agency == 'WM') || (obj.AgencyMapping__c == 'ESSENCE' && agency == 'ES') 
               || (obj.AgencyMapping__c == 'MEDIACOM' && agency == 'MC') || (obj.AgencyMapping__c == 'MINDSHARE' && agency == 'MS')){
               }
            else{                   
                obj.addError('업데이트 실패');
            }*/
        }

        List<Agency__c> agencyList = [SELECT Id, Agency_Name_For_Sharing__c FROM Agency__c WHERE Id IN :agencyIds];
        Map<String, Agency__c> agencyMap = new Map<String, Agency__c>();
        
        for (Agency__c agency : agencyList) {
            agencyMap.put(agency.Id, agency);
        }

        for (Client__c obj : cliList) {
            if (obj.AgencyMapping__c != null) {
                Agency__c agency = agencyMap.get(obj.AgencyMapping__c);
                obj.Agency_For_Sharing__c = agency.Agency_Name_For_Sharing__c;
                
                // 2024-01-05 Agency 추가
                obj.Agency__c = obj.Agency_For_Sharing__c;

                // Team 필요 시, 추후 추가
            }
        }
    }
}