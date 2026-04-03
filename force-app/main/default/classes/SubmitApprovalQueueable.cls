public without sharing class SubmitApprovalQueueable implements Queueable {
    private ApexErrorLogger logger {
        get {
            if(logger == null) logger = new ApexErrorLogger();
            return logger;
        }
        set;
    }
    String recordId;
    String approvalGroupId;
    List<String> emailList;
    set<String> userIds;
    String processDefinitionNameOrId;
    public SubmitApprovalQueueable() {
        
    }
    

    public SubmitApprovalQueueable(String recordId, String approvalGroupId,List<String> emailList,String processDefinitionNameOrId,set<String> userIds) {
        this.recordId = recordId;    
        this.approvalGroupId = approvalGroupId;
        this.emailList = emailList;
        this.processDefinitionNameOrId = processDefinitionNameOrId;
        this.userIds = userIds;
        // 요청 전 그룹멤버 초기화
    }

    public void execute(QueueableContext qc){
         try {
            String query = 'SELECT Id, ProcessDefinition.DeveloperName, '
                    + 'TargetObjectId, Status, CompletedDate, LastActorId, '
                    + 'LastActor.Name, SubmittedBy.Name, SubmittedById, CreatedDate '
                    + 'FROM ProcessInstance WHERE Status=\'Approved\' '
                    + 'AND ProcessDefinition.DeveloperName IN(\'OrderRequestReStart\') '
                    + 'AND TargetObjectId =\''+recordId+'\' '
                    + 'ORDER BY CreatedDate DESC LIMIT 1';

            List<ProcessInstance> instanceList = (List<ProcessInstance>)UpdateStatusWithoutSharingClass.dmlQuery(query);
            List<ProcessInstanceStep> stepList = [
                SELECT Id, ProcessInstance.ProcessDefinition.DeveloperName, 
                StepStatus, OriginalActor.Name, 
                Actor.Name, Comments, StepNodeId, 
                CreatedDate, CreatedById, SystemModstamp 
                FROM ProcessInstanceStep 
                WHERE ProcessInstanceId =:instanceList[0].Id
                ORDER BY CreatedDate desc
            ];
            String managerComments= '';
            String plannerComments= '';
            for(ProcessInstanceStep step : stepList) {
                if(step.StepStatus == 'Approved') {
                    managerComments = step.Comments;
                }
                if(step.StepStatus == 'Started') {
                    plannerComments = step.Comments;
                }
            }
               
            Approval.ProcessSubmitRequest req = new Approval.ProcessSubmitRequest();
            req.setObjectId(recordId);
            req.setProcessDefinitionNameOrId(this.processDefinitionNameOrId);
            req.setComments(managerComments);    
            
            req.setNextApproverIds(new List<Id>{approvalGroupId});
            Approval.ProcessResult res = Approval.process(req);    
            Boolean isRes = res.isSuccess();
            List<ProcessInstanceStep> processStep = [SELECT Id FROM ProcessInstanceStep WHERE ProcessInstanceId =:res.getInstanceId()];
            String processStepId = '';
            if(processStep.size() > 0) processStepId=processStep[0].Id;
            NotificationManager noti = new NotificationManager('OrderRequestByReStart','APPROVAL_OrderRequestText');
            Map<String,String> notiMap = new Map<String,String>();
            MediaPlan__c  mediaPlan = [
                   SELECT Id, Name, Campaign__r.Name,
                    Estimate__r.Name, Client__r.Name, Product__r.Name, 
                    Agency_Name__c,Estimate__r.PreparedBy__r.Name,Media__r.Name,
                    Owner.Name ,format(StartDate__c) StartDate__c, format(EndDate__c) EndDate__c,
                    Vendor__r.Name,GrossCost__c,MC__c,AC__c,FM_MediaNetAC__c,FM_TotalAndTax__c,CTC__c,
                    AgencyCommission__c,MediaNet__c,FM_Total__c
                    FROM MediaPlan__c 
                    WHERE Id =: recordId
            ];
            notiMap.put('title','Order cancellation request is approved.');
            notiMap.put('body',mediaPlan.Name);
            notiMap.put('recordId',processStepId);
            noti.approvalSendNoti(notiMap, new List<String>(this.userIds));
            
            Map<String,String> emailMap = new Map<String,String>();
            emailMap.put('Subject','Order cancellation request for '+mediaPlan.Name);
            emailMap.put('Campaign',mediaPlan.Campaign__r.Name);                
            emailMap.put('Client',mediaPlan.Client__r.Name);
            emailMap.put('MediaPlan',mediaPlan.Name);
            emailMap.put('Product',mediaPlan.Product__r.Name);
            emailMap.put('Agency',mediaPlan.Agency_Name__c);
            emailMap.put('Owner',mediaPlan.Owner.Name);
            emailMap.put('Estimate',mediaPlan.Estimate__r.Name);
            emailMap.put('StartDate',(String)mediaPlan.get('StartDate__c'));
            emailMap.put('EndDate',(String)mediaPlan.get('EndDate__c'));
            emailMap.put('Media',mediaPlan.Media__r.Name);
            emailMap.put('Vendor',mediaPlan.Vendor__r.Name);
            emailMap.put('GrossCost',String.valueOf(mediaPlan.GrossCost__c));
            String mc =  mediaPlan.MC__c.format();
            emailMap.put('MC',mc);
            emailMap.put('AC',String.valueOf(mediaPlan.AC__c));
            String mediaPlanNet = '';
            Decimal mediaNet = mediaPlan.MediaNet__c ==null ? 0 : mediaPlan.MediaNet__c;
            Decimal agencyCommission = mediaPlan.AgencyCommission__c ==null ? 0 : mediaPlan.AgencyCommission__c;
            mediaPlanNet = 'On Net : ₩' + mediaNet;
            String mediaPlanNet2 = '';
            mediaPlanNet2 = 'AC : ₩' + agencyCommission;
            emailMap.put('MediaNetAC',mediaPlanNet);
            emailMap.put('MediaNetAC2',mediaPlanNet2);
            String ctc = String.valueOf(mediaPlan.FM_Total__c) == null ? '0' : String.valueOf(mediaPlan.FM_Total__c);
            emailMap.put('TotalClientCost',String.valueOf(ctc));
            emailMap.put('TotalClientCostIncludingTax',String.valueOf(mediaPlan.FM_TotalAndTax__c));
            String plannerCommentsSet = plannerComments ==null ? '' : plannerComments;
            emailMap.put('PlannerComments','Planner’s Comment : '+ plannerCommentsSet);
            String managerCommentsSet = managerComments ==null ? '' : managerComments;
            emailMap.put('ManagerComments','Manager’s Comment : '+ managerCommentsSet);
            noti.approvalSendEmail(emailMap,emailList,processStepId);
            
            // 승인 요청 후 그룹에 할당
            System.enqueueJob(new GroupDMLQueueable(recordId,approvalGroupId, this.userIds, 'insert'));
            
        } catch (Exception e) {
            system.debug(e.getMessage());
                system.debug(e.getStackTraceString());
                //Database.rollback(savepoint);
                String log = ' Exception : ' + e.getStackTraceString() + '\n'
                       + ' Message : ' + e.getMessage();
                logger.addLog(qc.getJobId() , 'SubmitApprovalQueueable', 'execute', 'Queueable', log);
                logger.insertLog();
        } 
        
    }
}