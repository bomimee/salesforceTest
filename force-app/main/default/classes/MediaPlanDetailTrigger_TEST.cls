@isTest
public with sharing class MediaPlanDetailTrigger_TEST {
    @TestSetup
    static void makeData(){
        UTIL_TestDataFactory.setData();
    }

    @isTest
    static void testMediaPlanDetailTriggerHandler() {
        List<String> fieldList = new List<String>(Schema.getGlobalDescribe().get('MediaPlanDetail__c').getDescribe().fields.getMap().keySet());
        String query = 'SELECT ' + String.join(fieldList, ',') + ' FROM MediaPlanDetail__c ORDER BY CreatedDate DESC LIMIT 5';
        System.debug(query);
        List<MediaPlanDetail__c> mediaPlanDetailList = Database.query(query);

        Test.startTest();
        MediaPlanDetailTriggerHandler handler = new MediaPlanDetailTriggerHandler();
        handler.isExecuting = true;
        handler.operationType = TriggerOperation.BEFORE_INSERT;
        handler.onBeforeInsert(mediaPlanDetailList);
        
        handler.operationType = TriggerOperation.AFTER_INSERT;
        handler.onAfterInsert(mediaPlanDetailList);

        List<MediaPlanDetail__c> updateMediaPlanDetailList = new List<MediaPlanDetail__c>();
        for (MediaPlanDetail__c obj : mediaPlanDetailList) {
            MediaPlanDetail__c tmpObj = obj.clone(true, true, false, false);
            updateMediaPlanDetailList.add(tmpObj);
        }
        handler.operationType = TriggerOperation.AFTER_UPDATE;
        handler.onAfterUpdate(mediaPlanDetailList, updateMediaPlanDetailList, new Map<Id, MediaPlanDetail__c>(mediaPlanDetailList), new Map<Id, MediaPlanDetail__c>(updateMediaPlanDetailList));

        handler.operationType = TriggerOperation.AFTER_DELETE;
        handler.onAfterdelete(mediaPlanDetailList, new Map<Id, MediaPlanDetail__c>(mediaPlanDetailList));
        
        handler.onBeforeDelete(mediaPlanDetailList, new Map<Id, MediaPlanDetail__c>(mediaPlanDetailList));
        Test.stopTest();
    }

}