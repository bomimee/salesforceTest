public with sharing class ApprovalController {
    private static final ApexErrorLogger LOGGER = new ApexErrorLogger();
    
    @AuraEnabled
    public static List<ProcessInstance> approval(String objId, String comments, String approverId) {
        
        try {
            Approval.ProcessSubmitRequest req = new Approval.ProcessSubmitRequest();
            // req.setProcessDefinitionNameOrId('OrderRequestReStart');
            req.setObjectId(objId);
            req.setComments(comments);
            system.debug('approverId : ' +  approverId);
            system.debug('req : ' +  req);
            if (String.isNotBlank(approverId)) {
            req.setNextApproverIds(new List<Id> {approverId});
            }
            Approval.ProcessResult processResult = Approval.process(req);
            system.debug('processResult : ' + processResult);
            if(processResult != null && processResult.isSuccess()) {
                system.debug(getApprovalHistoryInfos(objId));
                return getApprovalHistoryInfos(objId);
            }
        }catch(exception e) {
            system.debug(e.getMessage());
            system.debug(e.getStackTraceString());
        }
        return null;
    }

    /**
      * 
      * 
      * @param  objId 
      * @return 
      */
    @AuraEnabled
    public static List<ProcessInstance> getApprovalHistoryInfos(String objId) {
        List<ProcessInstance> processInstanceList = new List<ProcessInstance>();
        processInstanceList = [
            SELECT
                Id, Status, TargetObjectId,
                (
                    SELECT
                        Id, ProcessNode.Name, CreatedDate, StepStatus, ActorId, Actor.Name, Comments
                    FROM
                        StepsAndWorkitems
                    ORDER BY
                        SystemModstamp DESC, ProcessNode.Name NULLS LAST
                )
            FROM
                ProcessInstance
            WHERE
                TargetObjectId = :objId
            ORDER BY
            SystemModstamp DESC
        ];
        return processInstanceList;
    }

    @AuraEnabled
    public static Map<String,String> getStepId(String workItemId){
        try {
            Map<String,String> returnMap = new Map<String,String>();
            
            //processInstanceStep
            List<ProcessInstanceWorkitem> workItemList= [SELECT Id,ProcessInstance.TargetObjectId,ProcessInstanceId FROM ProcessInstanceWorkitem WHERE Id=:workItemId];
            System.debug(workItemList + ' :: workItemList');
            if(workItemList.size() >0) {
                ProcessInstanceStep step = [SELEcT Id, StepStatus,ProcessInstanceId,ProcessInstance.TargetObjectId
                    FROM ProcessInstanceStep 
                    WHERE ProcessInstance.TargetObjectId =:workItemList[0].ProcessInstance.TargetObjectId
                    AND ProcessInstanceId =:workItemList[0].ProcessInstanceId 
                    ORDER BY CreatedDate DESC LIMIT 1
                ];
                returnMap.put('TargetObjectId', step.ProcessInstance.TargetObjectId);
                returnMap.put('ProcessInstanceId', step.Id);
                // PushTopic pt = new PushTopic(); 
                // pt.Name = 'ProcessStepUpdates'; 
                // pt.Query = 'SELECT Id, OrderRequestNotiStatus__c  FROM MediaPlan__c '; 
                // pt.ApiVersion = 60.0; 
                // pt.NotifyForOperationCreate = false; 
                // pt.NotifyForOperationUpdate = true; 
                // pt.NotifyForOperationUndelete = false; 
                // pt.NotifyForOperationDelete = false; 
                // pt.NotifyForFields = 'Referenced'; 
                // insert pt;
            } 
            return returnMap;  
            
        } catch (Exception e) {
            String log = ' Exception : ' + e.getStackTraceString() + '\n'
                       + ' Message : ' + e.getMessage();
                LOGGER.addLog('', 'ApprovalController', 'init', 'Apex', log);
                LOGGER.insertLog();
            throw LOGGER.setMessageException(e.getMessage());
        }
    }

    // 승인요청창에서 승인자 목록
    @AuraEnabled
    public static List<Approver> confirmInit(String approvalType,String recordId){
        try {
            List<Approver> approvalList = getApproverList(approvalType,recordId);
            return approvalList;
        } catch (Exception e) {
            String log = ' Exception : ' + e.getStackTraceString() + '\n'
                       + ' Message : ' + e.getMessage();
                LOGGER.addLog('', 'ApprovalController', 'init', 'Apex', log);
                LOGGER.insertLog();
            throw LOGGER.setMessageException(e.getMessage());
        }
    }

    //APPROVAL_OrderRequest_RESULT	
    //APPROVAL_OrderRequest	
    // 승인 요청
    @AuraEnabled
    public static Boolean submitForManagerApproval(String comments, String recordId, List<String> approvalList){
        try {
            Boolean isProcess = getProcessCheck('OrderRequestReStart', recordId);
            if(isProcess) {
                throw LOGGER.setMessageException('이미 오더 Request 재시작 승인절차가 진행 중입니다.');
            } else {
                
                List<Group> groupCheck = [SELECT Id,Name, DeveloperName FROM Group WHERE DeveloperName =: recordId AND Type='Queue'];
                User user = [SELECT Id, Name, ManagerId FROM User WHERE Id=:UserInfo.getUserId()];
                System.debug(user + ' :: user');
                System.debug(groupCheck + ' :: groupCheck');
                Approval.ProcessSubmitRequest req = new Approval.ProcessSubmitRequest();
                req.setObjectId(recordId);
                req.setProcessDefinitionNameOrId('OrderRequestReStart');
                req.setComments(comments);
                req.setNextApproverIds(new List<Id>{groupCheck[0].Id});
                Approval.ProcessResult res = Approval.process(req);
                System.debug(groupCheck + ' :: groupCheck');
                System.debug(res + ' :: res');
                Boolean isRes = res.isSuccess();
                if(!isRes) throw LOGGER.setMessageException('승인절차에 실패했습니다.');
        
                // 승인 프로세스를 Queue에 할당 후 해당 플래너에 매니저에 재할당 해주기 위함. // 처음부터 매니저로 할당하면 시스템 메일도 같이 나가므로 그걸 방지하기 위함
                List<ProcessInstanceStep> processInstanceStep = [SELECT Id FROM ProcessInstanceStep WHERE ProcessInstanceId=:res.getInstanceId() ORDER BY CreatedDate desc];
                
                MediaPlan__c  mediaPlan = [
                   SELECT Id, Name, Campaign__r.Name,
                    Estimate__r.Name, Client__r.Name, Product__r.Name, 
                    Agency_Name__c,Estimate__r.PreparedBy__r.Name,Media__r.Name,
                    Owner.Name ,format(StartDate__c) StartDate__c, format(EndDate__c) EndDate__c,
                    Vendor__r.Name,GrossCost__c,MC__c,AC__c,FM_MediaNetAC__c,FM_TotalAndTax__c,CTC__c,FM_Total__c,
                    AgencyCommission__c,MediaNet__c
                    FROM MediaPlan__c 
                    WHERE Id =: recordId
                ];
                Map<String,String> notiMap = new Map<String,String>();
                notiMap.put('title','Order cancellation request is received');
                notiMap.put('body',mediaPlan.Name);
                notiMap.put('recordId',processInstanceStep[0].Id);
                NotificationManager noti = new NotificationManager('OrderRequestByReStart','APPROVAL_OrderRequestText');
                List<String> userList = new List<String>();
                userList.add(user.ManagerId);
                noti.approvalSendNoti(notiMap, userList);
                Map<String,String> emailMap = new Map<String,String>();
                emailMap.put('Subject',' Order cancellation request for ' + mediaPlan.Name);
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
                System.debug(mediaPlan.MC__c + ' :: mediaPlan.MC__c');
                System.debug(mc + ' ::: mc');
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
                emailMap.put('TotalClientCost',ctc);
                emailMap.put('TotalClientCostIncludingTax',String.valueOf(mediaPlan.FM_TotalAndTax__c));
                emailMap.put('PlannerComments','Planner’s Comment : ' + comments);
                emailMap.put('ManagerComments','');
                noti.approvalSendEmail(emailMap,approvalList,processInstanceStep[0].Id);
            }
            return isProcess;
        } catch (Exception e) {
            System.debug(e.getStackTraceString() + ' :: e.getStackTraceString()');
            System.debug(e.getLineNumber() + ' :: e.getLineNumber()');
            String log = ' Exception : ' + e.getStackTraceString() + '\n'
                       + ' Message : ' + e.getMessage();
                LOGGER.addLog('', 'ApprovalController', 'submitForManagerApproval', 'Apex', log);
                LOGGER.insertLog();
            throw LOGGER.setMessageException(e.getMessage());
        }
    }

    //System.DmlException: Insert failed. First exception on row 0; first error: MIXED_DML_OPERATION, 설정 개체의 DML 작업은 비설정 개체를 업데이트한 후에는 허용되지 않습니다. (반대의 경우도 마찬가지)
    // Group , Group Member 인설트 시 MIXED_DML_OPERATION 에러로 인해 분기처리
    @AuraEnabled
    public static void groupInsert(String recordId){
        try {
            List<Group> groupCheck = [SELECT Id, DeveloperName FROM Group WHERE DeveloperName =: recordId AND Type='Queue'];
            SYstem.debug(groupCheck + ' :: groupCheck');
            if(groupCheck.size() == 0) {
                MediaPlan__c mediaPlan = [SELECT Id, Name FROM MediaPlan__c WHERE Id =: recordId];
                System.debug(mediaPlan + ' :: mediaPlan');
                Map<String,Object> dmlfield = new Map<String,Object>();
                dmlfield.put('Name',mediaPlan.Name);
                dmlfield.put('DeveloperName', (String)mediaPlan.Id);
                dmlfield.put('Type', (String)'Queue');
                UpdateStatusWithoutSharingClass.dmlInsert('Group',dmlfield);   
            }
        } catch (Exception e) {
            String log = ' Exception : ' + e.getStackTraceString() + '\n'
                       + ' Message : ' + e.getMessage();
                LOGGER.addLog('', 'ApprovalController', 'groupInsert', 'Apex', log);
                LOGGER.insertLog();
            throw LOGGER.setMessageException(e.getMessage());
        }
    }
    
    @AuraEnabled
    public static void groupMemberInsert(String recordId){
        try {
            List<Group> groupCheckVal = [SELECT Id, DeveloperName FROM Group WHERE DeveloperName =: recordId AND Type='Queue'];
            System.debug(groupCheckVal + ' :: groupCheckVal');
            User user = [SELECT Id, Name, ManagerId FROM User WHERE Id=:UserInfo.getUserId()];
            List<GroupMember> groupMemberCheck = [SELECT Id FROM GroupMember WHERE UserOrGroupId=:User.ManagerId AND GroupId=:groupCheckVal[0].Id];
            if(groupMemberCheck.size() ==0) {delete groupMemberCheck;}
            Map<String,Object> dmlfield = new Map<String,Object>();
            dmlfield.put('UserOrGroupId', (String) user.ManagerId);
            dmlfield.put('GroupId', (String) groupCheckVal[0].Id);
            UpdateStatusWithoutSharingClass.dmlInsert('GroupMember',dmlfield);   
        } catch (Exception e) {
            String log = ' Exception : ' + e.getStackTraceString() + '\n'
                       + ' Message : ' + e.getMessage();
                LOGGER.addLog('', 'ApprovalController', 'groupInsert', 'Apex', log);
                LOGGER.insertLog();
            throw LOGGER.setMessageException(e.getMessage());
        }
    }

    @AuraEnabled
    public static string getUrl(String recordId){
        try {
            String url = '';
            List<ProcessInstanceStep> stepCheck = [SELECT Id, ProcessInstanceId,ProcessInstance.TargetObjectId 
                FROM ProcessInstanceStep 
                WHERE Id =:recordId
            ];
            System.debug(stepCheck +'::stepCheck');
            if(stepCheck.size() > 0) {
                List<ProcessInstanceStep> otherStepCheckList = [SELECT Id FROM ProcessInstanceStep WHERE ProcessInstance.TargetObjectId =: stepCheck[0].ProcessInstance.TargetObjectId ORDER By CreatedDate DESC LIMIT 1];//AND ProcessInstanceId=:stepCheck[0].ProcessInstanceId
                if(otherStepCheckList.size() >0) {
                    if(otherStepCheckList[0].Id != recordId) {
                        url = System.URL.getOrgDomainUrl().toExternalForm()+'/'+otherStepCheckList[0].Id;//workItemList[0].Id;
                    }
                }
                String objectName = Id.valueOf(stepCheck[0].ProcessInstance.TargetObjectId).getSObjectType().getDescribe().getName();
                System.debug(objectName +' :: objectName');
                
                if(objectName =='MediaPlan__c') {
                    List<ProcessInstanceWorkitem> workItemList= [SELECT Id FROM ProcessInstanceWorkitem WHERE ProcessInstanceId=:stepCheck[0].ProcessInstanceId];
                    System.debug(workItemList +' :: workItemList');
                    if(workItemList.size() >0) {
                        url = System.URL.getOrgDomainUrl().toExternalForm()+'/'+workItemList[0].Id;//workItemList[0].Id;
                    }
                }
            }
            return url;
        } catch (Exception e) {
            String log = ' Exception : ' + e.getStackTraceString() + '\n'
                       + ' Message : ' + e.getMessage();
                LOGGER.addLog('', 'ApprovalController', 'getUrl', 'Apex', log);
                LOGGER.insertLog();
            throw LOGGER.setMessageException(e.getMessage());
        }
    }

    @AuraEnabled
    public static String getWorkItemCheck(String recordId){
        try {
            String returnId = '';
            List<ProcessInstanceWorkitem> workItemList= [SELECT Id FROM ProcessInstanceWorkitem WHERE ProcessInstanceId=:recordId];
            if(workItemList.size() >0) {
                returnId = workItemList[0].Id;
            }
            return returnId;
        } catch (Exception e) {
            String log = ' Exception : ' + e.getStackTraceString() + '\n'
                       + ' Message : ' + e.getMessage();
                LOGGER.addLog('', 'ApprovalController', 'getUrl', 'Apex', log);
                LOGGER.insertLog();
            throw LOGGER.setMessageException(e.getMessage());
        }
    }

    @AuraEnabled
    public static List<Approver> setComments(String recordId){
        try {
            String objectName = Id.valueOf(recordId).getSObjectType().getDescribe().getName();
            String targetId = '';
            String instanceId ='';
            String currentApproval='';
            Boolean isReject = false;
            List<Approver> approverList = new List<Approver>();
            //ProcessInstanceWorkitem
            if(objectName =='ProcessInstanceWorkitem') {
                ProcessInstanceWorkitem workItem= [SELECT Id,ProcessInstanceId,ProcessInstance.TargetObjectId,ProcessInstance.ProcessDefinition.DeveloperName
                                                            FROM ProcessInstanceWorkitem 
                                                            WHERE Id =:recordId LIMIT 1
                ];
                targetId = workItem.ProcessInstance.TargetObjectId;
                currentApproval =  workItem.ProcessInstance.ProcessDefinition.DeveloperName;
            } else {
                ProcessInstanceStep step= [SELECT Id, ProcessInstanceId,ProcessInstance.TargetObjectId,StepStatus,ProcessInstance.ProcessDefinition.DeveloperName
                                                            FROM ProcessInstanceStep 
                                                            WHERE Id =:recordId LIMIT 1
                ];
                currentApproval = step.ProcessInstance.ProcessDefinition.DeveloperName;
                targetId = step.ProcessInstance.TargetObjectId;
            }
            System.debug('currentApproval' + currentApproval);
            System.debug('targetId' + targetId);
            // 플래너 ProcessInstance Id
            String query = 'SELECT Id, ProcessDefinition.DeveloperName, '
                     + 'TargetObjectId, Status, CompletedDate, LastActorId, '
                     + 'LastActor.Name, SubmittedBy.Name, SubmittedById, CreatedDate '
                     + 'FROM ProcessInstance ' 
                     + ' WHERE ProcessInstance.ProcessDefinition.DeveloperName  =\'OrderRequestReStart\' '
                     + ' AND TargetObjectId =\''+targetId+'\' '
                     + ' ORDER BY CreatedDate DESC LIMIT 1';
            set<String> instanceIds = new set<String>();
            List<ProcessInstance> instanceList = (List<ProcessInstance>)UpdateStatusWithoutSharingClass.dmlQuery(query);
            System.debug(instanceList + ' :: instanceList');
            if(instanceList.size() > 0) {
                instanceIds.add(instanceList[0].Id);
            }
            // 매니저 인스텐스 아이디
            String query2 = 'SELECT Id, ProcessDefinition.DeveloperName, '
                     + 'TargetObjectId, Status, CompletedDate, LastActorId, '
                     + 'LastActor.Name, SubmittedBy.Name, SubmittedById, CreatedDate '
                     + 'FROM ProcessInstance ' 
                     + ' WHERE ProcessInstance.ProcessDefinition.DeveloperName  =\'OrderRequestReStart2\' '
                     + ' AND TargetObjectId =\''+targetId+'\' '
                     + ' ORDER BY CreatedDate DESC LIMIT 1';
            List<ProcessInstance> instanceList2 = (List<ProcessInstance>)UpdateStatusWithoutSharingClass.dmlQuery(query2);
            if(instanceList2.size() > 0) {
                instanceIds.add(instanceList2[0].Id);
            }
            if(currentApproval =='OrderRequestReStart2') {
                // 바이어 인스텐스 아이디
                String query3 = 'SELECT Id, ProcessDefinition.DeveloperName, '
                        + 'TargetObjectId, Status, CompletedDate, LastActorId, '
                        + 'LastActor.Name, SubmittedBy.Name, SubmittedById, CreatedDate '
                        + 'FROM ProcessInstance ' 
                        + ' WHERE ProcessInstance.ProcessDefinition.DeveloperName  =\'OrderRequestReStart2\' '
                        + ' AND TargetObjectId =\''+targetId+'\' '
                        + ' ORDER BY CreatedDate DESC LIMIT 1';
                List<ProcessInstance> instanceList3 = (List<ProcessInstance>)UpdateStatusWithoutSharingClass.dmlQuery(query3);
                if(instanceList3.size() > 0) {
                    instanceIds.add(instanceList3[0].Id);
                }
            }
            System.debug(instanceIds + ' ::instanceIds');


            // 코멘트 추가
            List<ProcessInstanceStep> stepList = [
                SELECT Id, ProcessInstance.ProcessDefinition.DeveloperName, 
                StepStatus, OriginalActor.Name, ActorId,
                Actor.Name, Comments, StepNodeId, 
                CreatedDate, CreatedById, SystemModstamp, 
                format(CreatedDate) cred
                FROM ProcessInstanceStep 
                WHERE ProcessInstanceId IN:instanceIds //04gJO000000Ph1lYAC
                ORDER BY CreatedDate ASC
            ];
            Boolean isManagerCheck = false;
            System.debug(stepList + ' ::stepList');
            for(ProcessInstanceStep step : stepList) {
                if(step.ProcessInstance.ProcessDefinition.DeveloperName =='OrderRequestReStart') {
                    if(step.StepStatus == 'Rejected')   {
                        isManagerCheck = true;
                    } 
                }
            }
            for(ProcessInstanceStep step : stepList) {
                if(step.ProcessInstance.ProcessDefinition.DeveloperName =='OrderRequestReStart') {
                    //플래너 코멘트
                    if(step.StepStatus == 'Started')   {
                        Approver planner = new Approver();   
                        planner.Id = step.ActorId;
                        planner.Name = step.Actor.Name;
                        planner.Comments = step.Comments;
                        planner.ApproverDate = (String)step.get('cred');
                        planner.ApproverType = 'Planner';
                        planner.RecordUrl = URL.getSalesforceBaseUrl().toExternalForm() + '/' + planner.Id;
                        planner.targetObjectId = Id.valueOf(targetId).getSObjectType().getDescribe().getName();
                        approverList.add(planner);
                    }
                    // 매니저 코멘트
                    if(step.StepStatus == 'Approved' || step.StepStatus == 'Rejected')   {
                        Approver manager = new Approver();   
                        manager.Id = step.ActorId;
                        manager.Name = step.Actor.Name;
                        manager.Comments = step.Comments;
                        manager.ApproverDate = (String)step.get('cred');
                        manager.ApproverType = 'Manager';
                        manager.RecordUrl = URL.getSalesforceBaseUrl().toExternalForm() + '/' + manager.Id;
                        manager.targetObjectId = Id.valueOf(targetId).getSObjectType().getDescribe().getName();
                        //isManagerCheck = true;
                        approverList.add(manager);
                    }
                    
                }
                // 바이어 코멘트
                if(!isManagerCheck) {
                    if(step.ProcessInstance.ProcessDefinition.DeveloperName =='OrderRequestReStart2') {
                        if(step.StepStatus == 'Approved' || step.StepStatus == 'Rejected')   {
                            Approver buyer = new Approver();   
                            buyer.Id = step.ActorId;
                            buyer.Name = step.Actor.Name;
                            buyer.Comments = step.Comments;
                            buyer.ApproverDate = (String)step.get('cred');
                            buyer.ApproverType = 'Buyer';
                            buyer.RecordUrl = URL.getSalesforceBaseUrl().toExternalForm() + '/' + buyer.Id;
                            buyer.targetObjectId = Id.valueOf(targetId).getSObjectType().getDescribe().getName();
                            approverList.add(buyer);
                        }
                    }
                }
                
            }
            List<Approver> approverListSet = new List<Approver>();
            approverListSet = approverList;
            // if(!isManagerCheck) {
            //     for(Approver approve : approverList) {
            //         if(approve.ApproverType == 'Planner') {
            //             approverListSet.add(approve);
            //         }   
            //     }
            // } else {
                
            // }
            
            System.debug(approverListSet + ' :: approverListSet');
            return approverListSet;
        } catch (Exception e) {
            System.debug(e.getMessage()+' ::e.getMessage()');
            System.debug(e.getStackTraceString()+' ::e.getStackTraceString()');
            String log = ' Exception : ' + e.getStackTraceString() + '\n'
                       + ' Message : ' + e.getMessage();
                LOGGER.addLog('', 'ApprovalController', 'getUrl', 'Apex', log);
                LOGGER.insertLog();
            throw LOGGER.setMessageException(e.getMessage());
        }
    }

    @AuraEnabled // 메일로 컴포넌트 이동 후 승인/반려
    public static String emailByApproval(String approvalType,String recordId, String comment){
         try {
            System.debug(approvalType + ' :: approvalType');
            System.debug(recordId + ' :: recordId');
            System.debug(comment + ' :: comment');
            List<ProcessInstanceWorkitem> workItemList= [SELECT Id FROM ProcessInstanceWorkitem WHERE Id=:recordId];
            if(recordId !='') {
                if(workItemList.size() >0) {
                    Approval.ProcessWorkitemRequest req = new Approval.ProcessWorkitemRequest();
                    req.setComments(comment);
                    req.setAction(approvalType); // 'Approve' 또는 'Reject'
                    req.setWorkitemId(recordId);
                    // 승인 처리 실행
                    Approval.ProcessResult result = Approval.process(req);
                }
                
            } 
            return 'SUCCESS';
        } catch (Exception e) {
            String log = ' Exception : ' + e.getStackTraceString() + '\n'
                       + ' Message : ' + e.getMessage();
                LOGGER.addLog('', 'ApprovalController', 'getUrl', 'Apex', log);
                LOGGER.insertLog();
            throw LOGGER.setMessageException(e.getMessage());
        }
    }



    public static Boolean getProcessCheck(String processDevName, String recordId) {
        Id pdId = [
                SELECT Id
                FROM ProcessDefinition
                WHERE TableEnumOrId ='MediaPlan__c'
                AND DeveloperName = :processDevName
                LIMIT 1
        ].Id;

        Integer cnt = [
            SELECT COUNT()
            FROM ProcessInstance
            WHERE TargetObjectId = :recordId
            AND Status = 'Pending'
            AND ProcessDefinitionId = :pdId
        ];
        return cnt > 0 ? true : false;
    }

    
    
    public static List<Approver> getApproverList(String approvalType,String recordId) {
        List<Approver> approverList = new List<Approver>();
        set<String> userIds = new set<String>();
            if(approvalType =='Buyer') {
                List<IO__c> ioList = [
                    SELECT Id, Name, Order__r.Buyerincharge__c, 
                    Order__r.SendNotificationsIds__c 
                    FROM IO__c 
                    WHERE MediaPlanDetail__r.MediaPlan__c=:recordId 
                    AND Status__c='Vendor Confirmed'
                ];
                for(IO__c io : ioList) {
                   userIds.addAll(io.Order__r.SendNotificationsIds__c.split(','));
                }
            } else {
                User user = [SELECT Id,Name, ManagerId FROM User  WHERE Id=:UserInfo.getUserId()];
                userIds.add(user.ManagerId);
                if(String.isBlank(user.ManagerId)) {
                    throw LOGGER.setMessageException('Manager가 없어서 승인 절차를 진행할 수 없습니다.');
                }  
            }
            List<User> userList = [
                SELECT Id, Name, Email 
                FROM User 
                WHERE Id IN :userIds
            ];
            for(User u : userList) {
                approverList.add(new Approver(u));
            }
        return approverList;
    }

    public class Approver {
        @AuraEnabled public String Id {get;set;}
        @AuraEnabled public String Name {get;set;}
        @AuraEnabled public String Email {get;set;}
        @AuraEnabled public String Comments {get;set;}
        @AuraEnabled public String ApproverDate {get;set;}
        @AuraEnabled public String ApproverType {get;set;}
        @AuraEnabled public String RecordUrl {get;set;}
        @AuraEnabled public String targetObjectId {get;set;}
        public Approver() {}
        public Approver(User u) {
            this.Id = u.Id;
            this.Name = u.Name;
            this.Email = u.Email;
        }
    }


    //public static String checkForUnApproved(List<IO__c> ioList) {
        // TODO : 마저 해야함
        // List<String> messageList = new List<String>();
        // Set<String> checkClientSet = new Set<String>();
        // Set<String> checkMediaSet = new Set<String>();
        // Set<String> checkVendorSet = new Set<String>();
        // Set<String> checkMediaVendorMappingSet = new Set<String>();

        // Map<Id, MediaPlan__c> updateMediaPlanMap = new Map<Id, MediaPlan__c>();
        // for (IO__c ioObj : ioList) {
        //     MediaPlan__c mediaPlanObj = ioObj.MediaPlanDetail__r.MediaPlan__c;
        //     if (CommonConstants.CLIENT_STATUS_APPROVED_BY_FINANCE != ioObj.Client__r.Status__c) {
        //         if(! updateMediaPlanMap.containsKey(mediaPlanObj)){
        //             mediaPlanObj.IsDraft__c = true;
        //             updateMediaPlanMap.put(mediaPlanObj, mediaPlanObj);
        //             continue;
        //         }
        //     }
        //     if (CommonConstants.MEDIA_STATUS_APPROVED != planDetailObj.MediaPlan__r.Media__r.Status__c) {
        //         if (!checkMediaSet.contains(planDetailObj.MediaPlan__r.Media__r.Name)) {
        //             messageList.add('Media:'+ planDetailObj.MediaPlan__r.Media__r.Name);
        //             checkMediaSet.add(planDetailObj.MediaPlan__r.Media__r.Name);
        //         }
        //     }
        //     if (CommonConstants.VENDOR_STATUS_APPROVED_BY_FINANCE != planDetailObj.Vendor__r.Status__c) {
        //         if (!checkVendorSet.contains(planDetailObj.Vendor__r.Name)) {
        //             messageList.add('Vendor:'+ planDetailObj.Vendor__r.Name);
        //             checkVendorSet.add(planDetailObj.Vendor__r.Name);
        //         }
        //     }
            
        // }
        // if (messageList.isEmpty()) {
        //     system.debug('message empty');
        //     return '';
        // }
        // system.debug('message : ' + String.join(messageList, ' and ') + ' is Unapproved.');
        // return String.join(messageList, ' and ') + ' is Unapproved.';

    //     List<String> messageList = new List<String>();
    //     Set<String> checkClientSet = new Set<String>();
    //     Set<String> checkMediaSet = new Set<String>();
    //     Set<String> checkVendorSet = new Set<String>();
    //     Set<String> checkMediaVendorMappingSet = new Set<String>();
    //     for (IO__c ioObj : ioList) {
    //         system.debug(ioObj.Client__r.Name);
    //         system.debug(ioObj.Client__r.Status__c);
    //         if (CommonConstants.CLIENT_STATUS_APPROVED_BY_FINANCE != ioObj.Client__r.Status__c) {
    //             if (!checkClientSet.contains(ioObj.Client__r.Name)) {
    //                 messageList.add('Client:'+ ioObj.Client__r.Name);
    //                 checkClientSet.add(ioObj.Client__r.Name);
    //             }
    //         }
    //         for (MediaPlanDetail__c planDetailObj : ioObj.MediaPlanDetail__r) {
    //             // Not Check MediaVendorMapping__c Status
    //             system.debug(planDetailObj.MediaPlan__r.Media__r.Status__c);
    //             system.debug(planDetailObj.Vendor__r.Status__c);

    //             if (CommonConstants.MEDIA_STATUS_APPROVED != planDetailObj.MediaPlan__r.Media__r.Status__c) {
    //                 if (!checkMediaSet.contains(planDetailObj.MediaPlan__r.Media__r.Name)) {
    //                     messageList.add('Media:'+ planDetailObj.MediaPlan__r.Media__r.Name);
    //                     checkMediaSet.add(planDetailObj.MediaPlan__r.Media__r.Name);
    //                 }
    //             }
    //             if (CommonConstants.VENDOR_STATUS_APPROVED_BY_FINANCE != planDetailObj.Vendor__r.Status__c) {
    //                 if (!checkVendorSet.contains(planDetailObj.Vendor__r.Name)) {
    //                     messageList.add('Vendor:'+ planDetailObj.Vendor__r.Name);
    //                     checkVendorSet.add(planDetailObj.Vendor__r.Name);
    //                 }
    //             }
    //         }
    //     }
    //     if (messageList.isEmpty()) {
    //         system.debug('message empty');
    //         return '';
    //     }
    //     system.debug('message : ' + String.join(messageList, ' and ') + ' is Unapproved.');
    //     return String.join(messageList, ' and ') + ' is Unapproved.';
    // }

    //public static String checkForUnApprovedForBilling(List<BillingDetail__c> billingDetailList) {
        // TODO : 
        // Map<Name, List<String>> draftBillingDetailMap = new Map<Name, List<String>>();
        // List<String> messageList = new List<String>();
        // Set<String> checkClientSet = new Set<String>();
        // Set<String> checkMediaSet = new Set<String>();
        // Set<String> checkVendorSet = new Set<String>();
        // Set<String> checkMediaVendorMappingSet = new Set<String>();
        // for (BillingDetail__c billingDetailObj : billingDetailList) {
        //     system.debug(billingDetailObj.MediaPlan__r.Client__r.Name);
        //     system.debug(billingDetailObj.MediaPlan__r.Client__r.Status__c);
        //     if (CommonConstants.CLIENT_STATUS_APPROVED_BY_FINANCE != billingDetailObj.MediaPlan__r.Client__r.Status__c) {
        //         if (!checkClientSet.contains(billingDetailObj.MediaPlan__r.Client__r.Name)) {
        //             String msg = 'Client:'+ billingDetailObj.MediaPlan__r.Client__r.Name;
        //             checkClientSet.add(billingDetailObj.MediaPlan__r.Client__r.Name);
        //             if (draftBillingDetailMap.containsKey(billingDetailObj.Name)){
        //                 List<String> errorMsgList = draftBillingDetailMap.get(billingDetailObj.Name);
        //                 errorMsgList.add(msg);
        //             }else{
        //                 List<String> errorMsgList = new List<String>();
        //             }
        //             draftBillingDetailMap.put(billingDetailObj.Name, String.join(errorMsgList, ' '));
        //         }
        //     }
        //     for (MediaPlanDetail__c planDetailObj : billingDetailObj.MediaPlanDetail__r) {
        //         // Not Check MediaVendorMapping__c Status
        //         system.debug(planDetailObj.MediaPlan__r.Media__r.Status__c);
        //         system.debug(planDetailObj.Vendor__r.Status__c);

        //         if (CommonConstants.MEDIA_STATUS_APPROVED != planDetailObj.MediaPlan__r.Media__r.Status__c) {
        //             if (!checkMediaSet.contains(planDetailObj.MediaPlan__r.Media__r.Name)) {
        //                 messageList.add('Media:'+ planDetailObj.MediaPlan__r.Media__r.Name);
        //                 checkMediaSet.add(planDetailObj.MediaPlan__r.Media__r.Name);
        //             }
        //         }
        //         if (CommonConstants.VENDOR_STATUS_APPROVED_BY_FINANCE != planDetailObj.Vendor__r.Status__c) {
        //             if (!checkVendorSet.contains(planDetailObj.Vendor__r.Name)) {
        //                 messageList.add('Vendor:'+ planDetailObj.Vendor__r.Name);
        //                 checkVendorSet.add(planDetailObj.Vendor__r.Name);
        //             }
        //         }
        //     }
        // }
        // if (messageList.isEmpty()) {
        //     system.debug('message empty');
        //     return '';
        // }
        // system.debug('message : ' + String.join(messageList, ' and ') + ' is Unapproved.');
        // return String.join(messageList, ' and ') + ' is Unapproved.';
        //return 'TODO';
    //}
    
    
}