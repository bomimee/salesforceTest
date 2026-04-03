@isTest
public with sharing class MediaTrigger_TEST {
    @TestSetup
    static void makeData(){
        UTIL_TestDataFactory.setData();
    }

    @isTest
    static void testMediaTriggerHandler(){
        List<String> fieldList = new List<String>(Schema.getGlobalDescribe().get('Media__c').getDescribe().fields.getMap().keySet());
        String query = 'SELECT ' + String.join(fieldList, ',') + ' FROM Media__c ORDER BY CreatedDate DESC LIMIT 5';
        List<Media__c> mediaList = Database.query(query);
        Test.startTest();
        MediaTriggerHandler handler = new MediaTriggerHandler();
        handler.operationType = TriggerOperation.BEFORE_INSERT;
        mediaList[0].MediaType__c='';
        handler.onBeforeInsert(mediaList);


        
        List<Media__c> updateMediaList = new List<Media__c>();
        for(Media__c obj : mediaList){
            Media__c temObj = obj.clone(true,true,false,false);
            temObj.MediaType__c = 'SEO';
            updateMediaList.add(temObj);
        }
        updateMediaList[0].MediaType__c = 'Outdoor';
        updateMediaList[1].MediaType__c = null;
        handler.onBeforeUpdate(mediaList, updateMediaList, new Map<Id, Media__c>(mediaList), new Map<Id, Media__c>(updateMediaList));
        updateMediaList[0].MediaType__c = 'SEO';
        handler.onBeforeUpdate(mediaList, updateMediaList, new Map<Id, Media__c>(mediaList), new Map<Id, Media__c>(updateMediaList));
        





    }
}