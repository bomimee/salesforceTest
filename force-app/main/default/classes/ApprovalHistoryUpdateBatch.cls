public with sharing class ApprovalHistoryUpdateBatch
    implements Database.Batchable<SObject>, Database.Stateful {

    // 스케줄 작업명(크론 잡명) - finish에서 정리할 때 사용
    private String scheduledJobName;
    public Map<String, ApprovalHistory__c> historyMap = new Map<String, ApprovalHistory__c>();
    // 필요 시 where 조건/스코프 등을 더 확장 가능
    public ApprovalHistoryUpdateBatch(String scheduledJobName, Map<String, ApprovalHistory__c> historyMap) {
        this.scheduledJobName = scheduledJobName;
        this.historyMap = historyMap;
    }

    public Database.QueryLocator start(Database.BatchableContext bc) {
        // TODO: 조직의 ApprovalHistory__c 구조에 맞게 조정
        // 예: ProcessInstanceId__c(Text) 또는 ProcessInstanceId를 저장하는 필드가 있다고 가정
        List<String> ProcessInstanceIdList = new List<String>();
        ProcessInstanceIdList.addAll(historyMap.keySet());
        String soql =
                    'SELECT Id, ' +
                    '       ProcessInstance.ProcessDefinition.DeveloperName, ' +
                    '       ProcessInstanceId, ' +
                    '       ProcessInstance.Status, ' +
                    '       StepStatus, OriginalActor.Name, ' +
                    '       Actor.Name, Comments, StepNodeId, ' +
                    '       CreatedDate, CreatedById, SystemModstamp ' +
                    'FROM ProcessInstanceStep ' +
                    'WHERE ProcessInstanceId IN (\'' + String.join(processInstanceIdList, '\',\'') + '\') ' +
                    // 'AND ProcessInstance.Status = \'Started\' ' +
                    // 'AND ProcessInstance.ProcessDefinition.DeveloperName = \'OrderRequestReStart\' ' +
                    'ORDER BY CreatedDate DESC';
        System.debug(soql);
        return Database.getQueryLocator(soql);
    }

    public void execute(Database.BatchableContext bc, List<ProcessInstanceStep> scope) {
        // List<ProcessInstanceStep> stepList = (List<ProcessInstanceStep>) scope;
            historyMap = new Map<String, ApprovalHistory__c>();
            List<ApprovalHistory__c> updateList = new List<ApprovalHistory__c>();
            List<String> processInstanceIdList = new List<String>();

            for(ProcessInstanceStep step : scope) {
                processInstanceIdList.add(step.ProcessInstanceId);              
            }

            List<ApprovalHistory__c> historyList = [SELECT Id, ProcessInstanceId__c, Comment_Requester__c FROM ApprovalHistory__c WHERE ProcessInstanceId__c IN : processInstanceIdList AND Status__c = 'Started'];
            for(ApprovalHistory__c history : historyList){
                historyMap.put(history.ProcessInstanceId__c, history);
            }

            for(ProcessInstanceStep step : scope) {
                if(step.StepStatus == 'Started'){
                    ApprovalHistory__c history = historyMap.get(step.ProcessInstanceId);
                    history.Comment_Requester__c = step.Comments;                
                    history.isBatch__c = true;
                    updateList.add(history);
                }           
            }
                            
            if(updateList.size() > 0) update updateList;
    }

    public void finish(Database.BatchableContext bc) {
        // “삭제” 대신 “중단(abort)” 가능한 WAITING 스케줄이 남아있으면 정리
        if (String.isBlank(scheduledJobName)) return;

        List<CronTrigger> waiting = [
            SELECT Id, State, CronJobDetail.Name
            FROM CronTrigger
            WHERE CronJobDetail.Name = :scheduledJobName
            AND State = 'WAITING'
        ];

        for (CronTrigger ct : waiting) {
            try {
                System.abortJob(ct.Id); // WAITING만 abort 가능
            } catch (Exception e) {
                // 이미 실행/완료/중단 등 상태면 abort 실패 가능 → 무시
            }
        }
    }
}