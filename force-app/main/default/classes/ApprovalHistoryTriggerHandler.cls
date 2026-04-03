/**
 * @description       : 
 * @author            : JangJunHee
 * @group             : 
 * @last modified on  : 02-19-2026
 * @last modified by  : JangJunHee
**/
public with sharing class ApprovalHistoryTriggerHandler extends TriggerHandler{
    private static final ApexErrorLogger LOGGER = new ApexErrorLogger();
    public virtual class BaseException extends Exception {}
    public class OtherException extends BaseException {}

    public ApprovalHistoryTriggerHandler() {   
    }

    public override void onAfterInsert(List<sObject> news){
        try {            
                List<MediaPlan__c> mediaPlanList = new List<MediaPlan__c>();
                set<String> mediaPlanIds = new set<String>();
                Map<String,Object> dmlField = new Map<String,Object>();
                Map<String, ApprovalHistory__c> historyMap = new Map<String, ApprovalHistory__c>();
                for(ApprovalHistory__c history : (List<ApprovalHistory__c>)news) {
                    if(history.Status__c == 'Started' ){
                        historyMap.put(history.ProcessInstanceId__c, history);
                    }
                    if(history.Status__c != 'Approved') continue;
                    if(UpdateStatusWithoutSharingClass.isLocked(history.MediaPlan__c)){
                        UpdateStatusWithoutSharingClass.unlock(history.MediaPlan__c);
                    }   
                    mediaPlanIds.add(history.MediaPlan__c);
                    MediaPlan__c media = new MediaPlan__c();
                    media.Id = history.MediaPlan__c;
                    media.Status__c = 'In Progress';
                    media.AddForBilling__c = false;
                    media.ExistsPlanDetail__c = false;
                    media.IsMerged__c = false;
                    media.IsApproval__c = 'false';
                    media.OrderRequestNotiStatus__c = 'BeforeAlert';
                    media.OrderRequestCan__c = 'BeforeApprovalRequest';
                    media.TaxBillingType__c = '';
                    mediaPlanList.add(media);
                }                
                UpdateStatusWithoutSharingClass.dmlUpdate(mediaPlanList);
                System.debug('historyMap :::  ' + historyMap);
                // List<String> ProcessInstanceIdList = new List<String>();
                // ProcessInstanceIdList.addAll(historyMap.keySet());
                // System.debug('ProcessInstanceIdList :::  ' + ProcessInstanceIdList);   
                if(historyMap.size() > 0 ){
                    String jobName = ApprovalHistoryUpdateBatchScheduler.scheduleAfterSeconds(10, 200, historyMap);
                    System.debug('Scheduled Job Name = ' + jobName);
                }
                

                //List<MediaPlan__c> mediaPlanLists = [SELECT Id, Name FROM MediaPlan__c WHERE Id IN:mediaPlanIds];
                // set<String> mediaPlanNameSet = new set<String>();
                // for(MediaPlan__c media : mediaPlanLists) {
                //     mediaPlanNameSet.add(media.Name);
                // }
                // 승인 완료 후 큐 삭제
                String queQ = 'SELECT Id FROM Group WHERE Type = \'Queue\' AND DeveloperName IN ('+'\''+String.join(mediaPlanIds, '\',\'') + '\') ';
                //String idStr = '\'' + String.join(mediaPlanIds, '\',\'') + '\'';
                System.debug(queQ + ':::queQ');
                List<sObject> objectList = UpdateStatusWithoutSharingClass.dmlQuery(queQ);
                Database.executeBatch(new DMLBatchProcessing(objectList,DMLBatchProcessing.DMLTYPE.DEL,null));                     
        } catch (Exception e) {
            String log = ' Exception : ' + e.getStackTraceString() + '\n'
                       + ' Message : ' + e.getMessage();
                LOGGER.addLog('', 'ApprovalHistoryTriggerHandler', 'onAfterInsert', 'Apex', log);
                LOGGER.insertLog();
        } 
        
        
    }

    public override void onBeforeUpdate(List<sObject> olds, List<sObject> news, Map<Id, sObject> oldMap, Map<Id, sObject> newMap){
        // try{
            List<ApprovalHistory__c> historyList = (List<ApprovalHistory__c>) news;        
            User loginUser = [SELECT Id, Name, ProfileId FROM User WHERE Id = :UserInfo.getUserId()];
            profile adminProfile = [SELECT Id FROM profile WHERE Name IN ('System Administrator', '시스템 관리자')];
            if((loginUser.ProfileId != adminProfile.Id) || Test.isRunningTest()){
                for(ApprovalHistory__c history : historyList){
                    if(history.isBatch__c) {
                        history.isBatch__c = false;
                        continue;
                    }
                    
                    System.debug('history.Comment_Requester__c ::: ' + history.Comment_Requester__c);
                    System.debug('isBlank ::: ' + String.isBlank(history.Comment_Requester__c));
                    System.debug('isEmpty ::: ' + String.isEmpty(history.Comment_Requester__c));
                    if(!String.isBlank(history.Comment_Requester__c) && !String.isEmpty(history.Comment_Requester__c)) {
                        ApprovalHistory__c oldHistory = (ApprovalHistory__c)oldMap.get(history.Id);
                        System.debug('history ::: ' + history.Comment_Requester__c);
                        System.debug('oldHistory ::: ' + oldHistory.Comment_Requester__c);
                        if(history.Comment_Requester__c != oldHistory.Comment_Requester__c){
                            history.Comment_Requester__c = oldHistory.Comment_Requester__c;
                            history.addError('You can\'t update this ApprovalHistory.');
                            // throw new OtherException('This is bad');
                            
                        }   
                    }
                }
            }        
    }

    public override void onBeforeDelete(List<sObject> olds, Map<Id, sObject> oldMap){
        User loginUser = [SELECT Id, Name, ProfileId FROM User WHERE Id = :UserInfo.getUserId()];
        profile adminProfile = [SELECT Id FROM profile WHERE Name IN ('System Administrator', '시스템 관리자')];

        // 시스템 관리자가 아니면 Media Plan은 Draft 상태만 삭제 가능하다
        if (loginUser.ProfileId != adminProfile.Id){
            for(ApprovalHistory__c history : (List<ApprovalHistory__c>) olds){
                history.addError('You can\'t delete this ApprovalHistory.');
            }
        }
    }




}