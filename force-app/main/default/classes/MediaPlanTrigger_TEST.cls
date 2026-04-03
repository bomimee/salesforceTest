/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 02-26-2024
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   02-26-2024   geonsang.park@sobetec.com   Initial Version
**/
@isTest
public with sharing class MediaPlanTrigger_TEST {
    @TestSetup
    static void makeData(){
        UTIL_TestDataFactory.setData();
    }

    @isTest
    static void testMediaPlanTriggerHandler() {
        List<String> fieldList = new List<String>(Schema.getGlobalDescribe().get('MediaPlan__c').getDescribe().fields.getMap().keySet());
        String query = 'SELECT ' + String.join(fieldList, ',') + ' FROM MediaPlan__c ORDER BY CreatedDate DESC LIMIT 5';
        System.debug(query);
        List<MediaPlan__c> mediaPlanList = Database.query(query);

        Test.startTest();
        MediaPlanTriggerHandler handler = new MediaPlanTriggerHandler();
        handler.isExecuting = true;
        handler.operationType = TriggerOperation.BEFORE_INSERT;
        for (MediaPlan__c obj : mediaPlanList) {
            obj.GrossCost__c = null;
            obj.AgencyCommission__c = null;
        }
        handler.onBeforeInsert(mediaPlanList);

        List<MediaPlan__c> updateMediaPlanList = new List<MediaPlan__c>();
        for (MediaPlan__c obj : mediaPlanList) {
            MediaPlan__c tmpObj = obj.clone(true, true, false, false);
            tmpObj.Status__c = CommonConstants.MEDIA_PLAN_STATUS_IN_PROGRESS;
            updateMediaPlanList.add(tmpObj);
        }
        handler.operationType = TriggerOperation.BEFORE_UPDATE;
        handler.onAfterInsert(mediaPlanList);
        handler.onBeforeUpdate(mediaPlanList, updateMediaPlanList, new Map<Id, MediaPlan__c>(mediaPlanList), new Map<Id, MediaPlan__c>(updateMediaPlanList));
        handler.onAfterUpdate(mediaPlanList, updateMediaPlanList, new Map<Id, MediaPlan__c>(mediaPlanList), new Map<Id, MediaPlan__c>(updateMediaPlanList));
        handler.onBeforeDelete(mediaPlanList, new Map<Id, MediaPlan__c>(updateMediaPlanList));
        Test.stopTest();
    }

}