public with sharing class IOTriggerHandler extends TriggerHandler{
    
    public IOTriggerHandler() {
        
    }
    
    public override void onBeforeInsert(List<sObject> news){
        List<IO__c> ioList = (List<IO__c>) news;
        Set<String> orderIds = new Set<String>();
        SET<ID>	ioIDS = new SET<ID>();
        for(IO__c io : ioList) {
            orderIds.add(io.Order__c);
            ioIDS.add(io.ID);
        }
        List<Order__c> ordList = [SELECT Id, Agency__c, Team__c, ClientName__c, Search_Field_Vendor__c, Search_Field_Campaign__c FROM Order__c WHERE Id IN :orderIds];
        Map<String, Order__c> orderMap = new Map<String, Order__c>();
        for(Order__c ord : ordList) {
            orderMap.put(ord.Id, ord);
        }
        
        // IO 매체 카테고리 별 PDF Default Field Set 추가 - Sangil, Park. 2023-08-17
        Map<ID, String> mediaTypeMap 									= new Map<ID, String>();
        Map<String,IOMediaCategory__mdt> mediaCategoryMap				= new Map<String, IOMediaCategory__mdt>();
        
        List<IOMediaCategory__mdt> categoryList			= [SELECT Category__c, Select_Field__c, FieldLabel_ko__c, FieldLabel_en_US__c FROM IOMediaCategory__mdt];
        for(IOMediaCategory__mdt obj : categoryList){
            mediaCategoryMap.put(obj.Category__c, obj);
        }

        List<IO__c> tempIOList 							= [SELECT ID, MediaPlanDetail__r.Media_Type__c FROM IO__c WHERE ID IN: ioIDS];
        for(IO__c obj : tempIOList){
            if(String.isNotEmpty(obj.MediaPlanDetail__r.Media_Type__c)) mediaTypeMap.put(obj.ID, obj.MediaPlanDetail__r.Media_Type__c);
        }
                
        // 2023-11-06
        List<String> ioCategoryList = new List<String>();
        ioCategoryList.add('Magazine');
        ioCategoryList.add('Newspaper');
        ioCategoryList.add('Cable TV');
        ioCategoryList.add('Outdoor');
        
        for(IO__c io : ioList) {
            if(io.Order__c != null) {
                Order__c ord = orderMap.get(io.Order__c);
                io.Agency__c = ord.Agency__c;
                io.Team__c = ord.Team__c;
                io.ClientName__c = ord.ClientName__c;
                io.Search_Field_Vendor__c = ord.Search_Field_Vendor__c;

                // 2024-01-08
                io.Search_Field_Campaign__c = ord.Search_Field_Campaign__c;
            }
            
            // IO 매체 카테고리 별 PDF Default Field Set 추가 - Sangil, Park. 2023-08-17
            String mediaType = mediaTypeMap.get(io.ID);
            if(ioCategoryList.contains(mediaType)){ // if(String.isNotEmpty(mediaType)){
                io.SelectField__c		= mediaCategoryMap.get(mediaType).Select_Field__c;
                io.FieldLabel_ko__c		= mediaCategoryMap.get(mediaType).FieldLabel_ko__c;
                io.FieldLabel_en_US__c	= mediaCategoryMap.get(mediaType).FieldLabel_en_US__c;
            }else{
                io.SelectField__c		= mediaCategoryMap.get('Standard').Select_Field__c;
                io.FieldLabel_ko__c		= mediaCategoryMap.get('Standard').FieldLabel_ko__c;
                io.FieldLabel_en_US__c	= mediaCategoryMap.get('Standard').FieldLabel_en_US__c;
            } 
        }
    }
    
    public override void onBeforeUpdate(List<sObject> olds, List<sObject> news, Map<Id, sObject> oldMap, Map<Id, sObject> newMap){		
        if (isExecuting) {
            List<IO__c> ioList = (List<IO__c>) news;
            for(IO__c io : ioList) {
                IO__c oldIO = (IO__c)oldMap.get(io.Id);
                if(oldIO.Status__c != io.Status__c) {
                    io.Pre_Status__c = oldIO.Status__c;
                }
            }
        }
    }

}