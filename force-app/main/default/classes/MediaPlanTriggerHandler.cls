/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 06-17-2025
 * @last modified by  : geonsang.park@sobetec.com
**/
public with sharing class MediaPlanTriggerHandler extends TriggerHandler{
    private static final ApexErrorLogger LOGGER = new ApexErrorLogger();
    public MediaPlanTriggerHandler() {
        if(isExecuting ==null) isExecuting = true;
    }

    public override void onBeforeInsert(List<sObject> news){	
        if(isExecuting){
            //Agency & Team Get From Campaign
            List<MediaPlan__c> mpList = (List<MediaPlan__c>) news;
            Set<String> campaignIds = new Set<String>();
            for(MediaPlan__c mp : mpList) { 
                campaignIds.add(mp.Campaign__c);
            }
            List<Campaign__c> campList = [SELECT Id, Agency__c, Team__c, ClientName__c FROM Campaign__c WHERE Id IN :campaignIds];
            Map<String, Campaign__c> campaignMap = new Map<String, Campaign__c>();
            for(Campaign__c cam : campList) {
                campaignMap.put(cam.Id, cam);
            }
            for(MediaPlan__c mp : mpList) {
                if(mp.Campaign__c != null) {
                    Campaign__c cam = campaignMap.get(mp.Campaign__c);
                    mp.Agency__c = cam.Agency__c;
                    mp.Team__c = cam.Team__c;
                    mp.ClientName__c = cam.ClientName__c;
                }
            }

            //Media Plan 생성 시. AC&MC Masterdata 값 생성
            Set<String> mediaIds = new Set<String>();
            Set<String> vendorIds = new Set<String>();
            Set<String> clientIds = new Set<String>();
            Set<String> mediaTypeIds = new Set<String>();

            for(MediaPlan__c mediaPlanObj : mpList){
                mediaIds.add(mediaPlanObj.Media__c);
                vendorIds.add(mediaPlanObj.Vendor__c);
                clientIds.add(mediaPlanObj.Client__c);
                mediaTypeIds.add(mediaPlanObj.NewMediaType__c);
                // mediaTypeIds.add(mediaPlanObj.MediaType__c);
            }

            system.debug('mediaTypeIds : ' + mediaTypeIds);

            // TODO : Media Commission only TV, Cable TV, Radio
            List<String> MCMediaTypeList = new List<String>();
            MCMediaTypeList.add('Cable TV');
            MCMediaTypeList.add('TV');
            MCMediaTypeList.add('Radio');
            List<Media_Commission__c> MCList = [SELECT Id, Name, Media__c, Media_Type__c, Type__c, Rate__c, MediaVendorMapping__r.MediaVendor__c
                                                FROM Media_Commission__c 
                                                WHERE Media__c IN :mediaIds
                                                AND MediaVendorMapping__r.MediaVendor__c IN :vendorIds
                                                AND Media_Type__c IN :MCMediaTypeList];

            Map<String, Media_Commission__c> mcMap = new Map<String, Media_Commission__c>();
            for(Media_Commission__c mc : MCList){
                // 2023-10-18
                // String mcMapId = String.valueOf(mc.Media__c);
                // if (!mcMap.containsKey(mcMapId)){
                //     mcMap.put(mcMapId, mc);
                // }
                String mcMapId = String.valueOf(mc.Media__c) + String.valueOf(mc.MediaVendorMapping__r.MediaVendor__c);
                if (!mcMap.containsKey(mcMapId)){
                    mcMap.put(mcMapId, mc);
                }
            }

            //Agency Commission
            List<Agency_Commission__c> ACList = [SELECT Id, Name, Client__c, Media__c, MediaType__c, Type__c,
                                                        Rate__c, StartDate__c, EndDate__c, Agency__c, Team__c, Media__r.MediaType__c
                                                FROM Agency_Commission__c
                                                WHERE Client__c IN :clientIds
                                                AND MediaType__c IN :mediaTypeIds];
            // List<Agency_Commission__c> ACList = [SELECT Id, Name, Client__c, Media__c, MediaType__c, Type__c,
            //                                     Rate__c, StartDate__c, EndDate__c, Agency__c, Team__c, Media__r.MediaType__c
            //                                     FROM Agency_Commission__c
            //                                     WHERE Client__c IN :clientIds
            //                                     AND Media__c IN :mediaIds
            //                                     AND Media__r.MediaType__c IN :mediaTypeIds];

            system.debug('ACList : ' + ACList);

            Map<String, Agency_Commission__c> acMap = new Map<String, Agency_Commission__c>();
            for(Agency_Commission__c ac : ACList){
                // 2023-09-26
                String acMapId = String.valueOf(ac.Client__c) + '-' + String.valueOf(ac.MediaType__c);
                if (!acMap.containsKey(acMapId)){
                    acMap.put(acMapId, ac);
                }
                // String acMapId = String.valueOf(ac.Client__c) + String.valueOf(ac.Media__c) + String.valueOf(ac.Media__r.MediaType__c);
                // acMap.put(acMapId, ac);
            }

            for(MediaPlan__c mediaPlanObj : mpList){
                // 2023-10-06 (copy plan)
                // if (CommonUtils.nullToZero(mediaPlanObj.GrossCost__c) > 0 || CommonUtils.nullToZero(mediaPlanObj.AgencyCommission__c) > 0 ){
                //     continue;
                // }
                // 2025-06-17 음수 처리 위한 변경
                if (CommonUtils.nullToZero(mediaPlanObj.GrossCost__c) != 0 || CommonUtils.nullToZero(mediaPlanObj.AgencyCommission__c) != 0 ){
                    continue;
                }

                // 2023-10-18
                // String idForMC = String.valueOf(mediaPlanObj.Media__c);
                String idForMC = String.valueOf(mediaPlanObj.Media__c) + String.valueOf(mediaPlanObj.Vendor__c);
                // String idForAC = String.valueOf(mediaPlanObj.Client__c) + String.valueOf(mediaPlanObj.Media__c) + String.valueOf(mediaPlanObj.MediaType__c);
                String idForAC = String.valueOf(mediaPlanObj.Client__c) + '-' +String.valueOf(mediaPlanObj.NewMediaType__c);
                
                if (mcMap.size() > 0){
                    system.debug(mcMap.get(idForMC).Rate__c);
                    mediaPlanObj.MC__c = mcMap.get(idForMC).Rate__c;
                } else {
                    mediaPlanObj.MC__c = 0;
                }
                mediaPlanObj.MediaCommission__c = 0;

                if (acMap.size() > 0){
                    // 2023-09-26
                    if(String.isBlank(acMap.get(idForAC).Type__c) ||  acMap.get(idForAC).Type__c == 'Net'){
                        mediaPlanObj.ACType__c = CommonConstants.AC_TYPE_NET;
                    }else{
                        mediaPlanObj.ACType__c = CommonConstants.AC_TYPE_GROSS;
                    }
                    // mediaPlanObj.ACType__c = acMap.get(idForAC).Type__c;
                    mediaPlanObj.AC__c = acMap.get(idForAC).Rate__c;
                } else {
                    // mediaPlanObj.ACType__c = CommonConstants.AC_TYPE_NET;
                    mediaPlanObj.AC__c = 0;
                    // mediaPlanObj.AgencyCommission__c = 0;
                }
                // mediaPlanObj.AgencyCommission__c = 0;
                
                // agency Commission null check
                if (mediaPlanObj.AgencyCommission__c == null) {
                    mediaPlanObj.AgencyCommission__c = 0;
                }
                mediaPlanObj.PartnerType__c = CommonConstants.TYPE_NET;
                mediaPlanObj.OrderRequestCan__c = 'BeforeApprovalRequest';
                system.debug('mediaPlanObj : ' + mediaPlanObj);
            }


            //Media 선택 시, Media Type과 Media Sub Type 전달 (MediaType__c -> MediaTypeForSharing__c)
            // List<Media__c> mediaList = [SELECT Id, MediaType__c, MediaSubType__c
            //                             FROM Media__c WHERE Id IN :mediaIds];
            // Map<String, Media__c> mediaMap = new Map<String, Media__c>();
            // for(Media__c media : mediaList){
            //     mediaMap.put(media.Id, media);
            // }
            // for(MediaPlan__c mediaPlanObj : mpList){
            //     if(mediaPlanObj.Media__c != null){
            //         Media__c media = mediaMap.get(mediaPlanObj.Media__c);
            //         mediaPlanObj.MediaTypeForSharing__c = media.MediaType__c;
            //         mediaPlanObj.MediaSubType__c = media.MediaSubType__c;
            //     }
            // }

            //Media Plan 생성 시, Meida Plan Detail의 가장 첫번째 Status 반영
            // Set<String> mpIds = new Set<String>();
            // for(MediaPlan__c mediaPlanObj : mpList){
            //     //mpIds.add(mediaPlanObj.Id);
            // }
            // System.debug(mpList);
            // List<MediaPlanDetail__c> mdpList = [SELECT Id, Status__c FROM MediaPlanDetail__c WHERE MediaPlan__c IN :mpIds ];
            // System.debug(mdpList);
        }
    }
    public override void onAfterInsert(List<sObject> news){		
    }
    public override void onBeforeUpdate(List<sObject> olds, List<sObject> news, Map<Id, sObject> oldMap, Map<Id, sObject> newMap){
        try {
            Map<Id, MediaPlan__c> oldMediaPlanMap = (Map<Id, MediaPlan__c>) oldMap;

            for(MediaPlan__c mediaPlan : (List<MediaPlan__c>) news){
                String newEstimateId = String.valueOf(mediaPlan.Estimate__c);
                String oldEstimateId = oldMediaPlanMap.get(mediaPlan.Id).Estimate__c;
                String oldStatus = oldMediaPlanMap.get(mediaPlan.Id).Status__c;
                
                if(mediaPlan.Status__c != CommonConstants.MEDIA_PLAN_STATUS_CANCEL){
                    if (String.isEmpty(newEstimateId) && mediaPlan.Status__c != CommonConstants.MEDIA_PLAN_STATUS_CANCEL){
                        mediaPlan.Status__c = CommonConstants.MEDIA_PLAN_STATUS_DRAFT;
                    }else{
                        // if(oldStatus == CommonConstants.MEDIA_PLAN_STATUS_DRAFT && oldEstimateId != newEstimateId){
                        if(oldStatus == CommonConstants.MEDIA_PLAN_STATUS_DRAFT){
                            mediaPlan.Status__c = CommonConstants.MEDIA_PLAN_STATUS_ESTIMATE;
                        }
                    }
                }
            }    
        } catch (Exception e) {
            String log = ' Exception : ' + e.getStackTraceString() + '\n'
                       + ' Message : ' + e.getMessage();
                LOGGER.addLog('', 'MediaPlanTriggerHandler', 'onBeforeUpdate', 'Apex', log);
                LOGGER.insertLog();
        } 
        // Estimate 지정되면 Status 변경
        
    }
    public override void onAfterUpdate(List<sObject> olds, List<sObject> news, Map<Id, sObject> oldMap, Map<Id, sObject> newMap){		
        try {
            String recordId='';
            for(Id id:newMap.keySet()) {
                recordId = id;
                break;
            }
            if((String)newMap.get(recordId).get('IsApproval__c') =='true') {
                NotificationManager processCheck = new NotificationManager(recordId);
                System.debug(processCheck.isProcessCheck + ' :: processCheck.isProcessCheck');
                if(processCheck.isProcessCheck) {
                    orderRequestCancelStatusUpdate(oldMap, newMap);    
                }
            }
        } catch (Exception e) {
            String log = ' Exception : ' + e.getStackTraceString() + '\n'
                       + ' Message : ' + e.getMessage();
                LOGGER.addLog('', 'MediaPlanTriggerHandler', 'onAfterUpdate', 'Apex', log);
                LOGGER.insertLog();
        } 
        
    
    }

    public override void onBeforeDelete(List<sObject> olds, Map<Id, sObject> oldMap){
        User loginUser = [SELECT Id, Name, ProfileId FROM User WHERE Id = :UserInfo.getUserId()];
        profile adminProfile = [SELECT Id FROM profile WHERE Name IN ('System Administrator', '시스템 관리자')];

        // 시스템 관리자가 아니면 Media Plan은 Draft 상태만 삭제 가능하다
        if (loginUser.ProfileId != adminProfile.Id){
            for(MediaPlan__c mediaPlan : (List<MediaPlan__c>) olds){
                if (mediaPlan.CreatedById != loginUser.Id){
                    mediaPlan.addError('You can\'t delete this media plan.');
                }
                if (mediaPlan.Status__c != CommonConstants.MEDIA_PLAN_STATUS_DRAFT){
                    mediaPlan.addError('You can\'t delete this media plan.');
                }
            }
        }
    }

    // 승인 / 반려 시 노티 - after update
    private static void orderRequestCancelStatusUpdate(Map<Id, sObject> oldMap, Map<Id, sObject> newMap) {
        String recordId ='';
        String emailTemplate = '';
        for(Id id:newMap.keySet()) {
            recordId = id;
            break;
        }
        String mediaType =(String) newMap.get(recordId).get('NewMediaTypeId__c');
        System.debug(mediaType+' :: mediaType');
        MediaType__c mediaTypes = [SELECT Id,  IsActive__c, ViewType__c, ViewNumber__c, MediaTypeCode__c, noMdfCreate__c FROM MediaType__c WHERE Id =:mediaType];
        Boolean isMediaType = false;
        NotificationManager noti = new NotificationManager('OrderRequestByReStart', 'APPROVAL_OrderRequest_RESULT',recordId);
        System.debug(noti + ' :: noti');
        Map<String,String> notiMap = new Map<String,String>();
        Map<String,String> emailMap = new Map<String,String>();
        String approvalType = managerORBuyerApprovalMap(oldMap, newMap,recordId, noti);
        System.debug(noti.processInstanceStep.StepStatus + ' :: noti.processInstanceStep.StepStatus');
        System.debug(mediaTypes.MediaTypeCode__c + ' :: mediaTypes.MediaTypeCode__c');
        System.debug(mediaTypes.ViewType__c + ' :: mediaTypes.ViewType__c');

        if(oldMap.get(recordId).get('OrderRequestCan__c') =='ManagerApprovalInProgress' && newMap.get(recordId).get('OrderRequestNotiStatus__c') =='ApprovedManagerSendAlert') {
            if(mediaTypes.MediaTypeCode__c.contains('FEES_')) {// 바이어 승인이 필요한 경우 승인 프로세스
                // 관련정보 삭제
                orderRequestCancelDelete(recordId);
                // 바이어 스킵 히스토리 적재 
                orderRequestCancelHistory(recordId);
            } else {
                if(mediaTypes.ViewType__c !='Traditional') {
                    // 관련정보 삭제
                    orderRequestCancelDelete(recordId);
                    // 바이어 스킵 히스토리 적재 
                    orderRequestCancelHistory(recordId);
                } else {
                    submitForBuyerApproval(oldMap, newMap,recordId, approvalType,noti);    
                }                
            }    
        }else{
            orderRequestCancelHistory(recordId);
        }   
        // 바이어 승인완료 후 히스토리 적재 시 (IsApprover=false, OrderRequestNotiStatus__c 상태값 초기화),기존 데이터 삭제 
        if(oldMap.get(recordId).get('OrderRequestCan__c') =='BuyerApprovalInProgress' && newMap.get(recordId).get('OrderRequestNotiStatus__c') =='ApprovedBuyerSendAlert') {
            orderRequestCancelDelete(recordId);
            orderRequestCancelHistory(recordId);
        }
    }

    // 바이어 승인 요청    
    private static void submitForBuyerApproval(Map<Id, sObject> oldMap, Map<Id, sObject> newMap,String recordId, String approvalType,NotificationManager notis) {
        System.debug('submitForBuyerApproval ::: 시작');
        System.debug(newMap.get(recordId).get('OrderRequestCan__c') + ' :: CNA');
        System.debug(newMap.get(recordId).get('OrderRequestNotiStatus__c') + ' :: OrderRequestNotiStatus__c');
        // String managerComments = [ 
        //     SELECT Comments 
        //     FROM ProcessInstanceStep 
        //     WHERE StepStatus ='Started' 
        //     AND ProcessInstance.TargetObjectId =:recordId 
        //     AND ProcessInstance.ProcessDefinition.DeveloperName ='OrderRequestReStart'
        //     ORDER BY CreatedDate desc LIMIT 1
        // ].Comments;
        MediaPlan__c mediaPlan = (MediaPlan__c)newMap.get(recordId);
        List<Group> groupCheck = [SELECT Id, DeveloperName FROM Group WHERE DeveloperName =: recordId AND Type='Queue'];
        
        String groupId = '';
        if(groupCheck.size() > 0) {
            groupId = groupCheck[0].Id; 
        }
        // if(groupCheck.size() > 0) {
        //     Group approvalGroup = new Group();
        //     approvalGroup.Name          = mediaPlan.Name;
        //     approvalGroup.DeveloperName = mediaPlan.Id;
        //     approvalGroup.Type          = 'Queue';
        //     insert approvalGroup;    
        //     groupId = approvalGroup.Id;
        // } else {
        //     groupId = groupCheck[0].Id; 
        // }
        /*List<GroupMember> clearGroupMember = [SELECT Id FROM GroupMember WHERE GroupId=:this.approvalGroupId];
        delete clearGroupMember;*/
        
        // 바이어 승인 요청 큐어블
        set<String> userIds = getEmailList('BuyerApproval',recordId,notis,'Noti','Reqeust');
        List<String> emailList = new List<String>(getEmailList('BuyerApproval',recordId,notis,'Email','Reqeust'));
        System.debug(emailList + ' ::: emailList');
        System.debug(groupId + ' ::: groupId');
        System.debug(userIds + ' ::: userIds');
        System.enqueueJob(new GroupDMLQueueable(recordId,groupId,emailList,'OrderRequestReStart2',userIds,'delete',true));
       
    }

    // 승인 완료 및 반려 처리 후 메일
    private static String managerORBuyerApprovalMap(Map<Id, sObject> oldMap, Map<Id, sObject> newMap,String recordId, NotificationManager noti) {
        String approvalType = '';
        Map<String,String> notiMap = new Map<String,String>();
        Map<String,String> emailMap = new Map<String,String>();
        /**
         * Campaign: {Campaign}
            Media Plan: {MediaPlan}
            Order: {Order}
            IO: {IO}
            Buyer: {Buyer}
         */
        
        // 매니저 승인 진행중
        if(oldMap.get(recordId).get('OrderRequestCan__c') =='ManagerApprovalInProgress') {
            approvalType = 'ManagerApproval';
            // 승인 또는 반려
            if(newMap.get(recordId).get('OrderRequestCan__c') =='BeforeApprovalRequest' || newMap.get(recordId).get('OrderRequestNotiStatus__c') =='ApprovedManagerSendAlert') {
                //Order request cancellation request is '+noti.processInstanceStep.StepStatus+' by the manager'
                notiMap.put('title','The manager has '+ noti.processInstanceStep.StepStatus.toLowerCase() + ' the cancellation of the order request.');
                notiMap.put('body',(String) newMap.get(recordId).get('Name'));
                notiMap.put('recordId', (String) recordId);
                emailMap.put('subject', 'The manager has '+ noti.processInstanceStep.StepStatus.toLowerCase() + ' the cancellation of the order request.');
                String title =noti.processInstanceStep.Actor.Title ==null ? '': noti.processInstanceStep.Actor.Title;
                emailMap.put('Aproved', noti.processInstanceStep.Actor.Name);
                emailMap.put('Comments',noti.processInstanceStep.Comments ==null ? '' : noti.processInstanceStep.Comments);
                emailMap.put('Requestor',noti.processInstanceStep.ProcessInstance.SubmittedBy.Name);
                emailMap.put('Campaign', (String)newMap.get(recordId).get('CampaignName__c')); //CampaignName__c
                emailMap.put('MediaPlan', (String)newMap.get(recordId).get('Name')); //Name
                emailMap.put('BuyerOrManager', 'Manager: '+noti.processInstanceStep.Actor.Name);
                //UpdateStatusWithoutSharingClass.dmlQuery()
                List<Order__c> orderList = (List<Order__c>)UpdateStatusWithoutSharingClass.dmlQuery('SELECT Id, Name FROM Order__c WHERE MediaPlanDetail__r.MediaPlan__c=\''+recordId+'\'ORDER BY Name DESC');
                List<IO__c> ioList = (List<IO__c>)UpdateStatusWithoutSharingClass.dmlQuery('SELECT Id, Name FROM IO__c WHERE MediaPlanDetail__r.MediaPlan__c=\''+recordId+'\'ORDER BY Name DESC');
                String orderName = orderList.size() > 0 ? orderList[0].Name : '';
                String ioName = ioList.size() > 0 ? ioList[0].Name : '';
                emailMap.put('Order', orderName);
                emailMap.put('IO', ioName);
                //ProcessInstance.SubmittedBy.Name 
                //emailMap.put('Details',noti.processInstanceStep.Actor.Name + ' Order cancellation request is ' + noti.processInstanceStep.StepStatus);
                emailMap.put('URL', System.URL.getOrgDomainUrl().toExternalForm() + '/'+recordId);
            }
            
        }
        System.debug(noti.processInstanceStep.StepStatus + ' :: noti.processInstanceStep.StepStatus');
        // 매니저 바이어 반려 시 해당 큐 멤버 제거
        if(noti.processInstanceStep.StepStatus !='Approved') {
            List<Group> groupCheck = [SELECT Id, DeveloperName FROM Group WHERE DeveloperName =: recordId AND Type='Queue'];
            String groupId = '';
            if(groupCheck.size() > 0) {
                groupId = groupCheck[0].Id;
                System.enqueueJob(new GroupDMLQueueable(recordId,groupId,new set<String>(), 'delete'));
            } 
        }
        System.debug(oldMap.get(recordId).get('OrderRequestCan__c') + ' :: OrderRequestCan__c');
        // 바이어 승인 진행 중
        if(oldMap.get(recordId).get('OrderRequestCan__c') =='BuyerApprovalInProgress') {
            approvalType = 'BuyerApproval';
            // 바이어 승인 또는 반려
            if(newMap.get(recordId).get('OrderRequestCan__c') =='BeforeApprovalRequest' || newMap.get(recordId).get('OrderRequestNotiStatus__c') =='ApprovedBuyerSendAlert') {
                //Order request cancellation request is ' + noti.processInstanceStep.StepStatus +' by the Buyer
                notiMap.put('title','The buyer has ' + noti.processInstanceStep.StepStatus.toLowerCase() +' the cancellation of the order request.');
                
                notiMap.put('body',(String) newMap.get(recordId).get('Name'));
                notiMap.put('recordId', (String) recordId);
                emailMap.put('subject', 'The buyer has ' + noti.processInstanceStep.StepStatus.toLowerCase() +' the cancellation of the order request.');
                String title = noti.processInstanceStep.Actor.Title ==null ? '' : noti.processInstanceStep.Actor.Title;
                emailMap.put('Aproved', noti.processInstanceStep.Actor.Name);
                emailMap.put('Comments',noti.processInstanceStep.Comments ==null ? '' : noti.processInstanceStep.Comments);
                emailMap.put('Requestor',noti.processInstanceStep.ProcessInstance.SubmittedBy.Name);
                emailMap.put('Campaign', (String)newMap.get(recordId).get('CampaignName__c')); //CampaignName__c
                emailMap.put('MediaPlan', (String)newMap.get(recordId).get('Name')); //Name
                emailMap.put('BuyerOrManager', 'Manager: '+noti.processInstanceStep.Actor.Name);
                List<Order__c> orderList = (List<Order__c>)UpdateStatusWithoutSharingClass.dmlQuery('SELECT Id, Name FROM Order__c WHERE MediaPlanDetail__r.MediaPlan__c=\''+recordId+'\'ORDER BY Name DESC');
                List<IO__c> ioList = (List<IO__c>)UpdateStatusWithoutSharingClass.dmlQuery('SELECT Id, Name FROM IO__c WHERE MediaPlanDetail__r.MediaPlan__c=\''+recordId+'\'ORDER BY Name DESC');
                String orderName = orderList.size() > 0 ? orderList[0].Name : '';
                String ioName = ioList.size() > 0 ? ioList[0].Name : '';
                emailMap.put('Order', orderName);
                emailMap.put('IO', ioName);
                emailMap.put('URL', System.URL.getOrgDomainUrl().toExternalForm() + '/'+recordId);
            }
        }
        // 승인 완료 / 반려 처리 메일 및 노티
        //sendNotiWithEmailResult(approvalType, recordId,notiMap, emailMap,noti);
        set<String> recipientList = getEmailList(approvalType,recordId,noti, 'Email','ApproveType');
        set<String> userIds = getEmailList(approvalType,recordId,noti,'Noti','ApproveType');
        System.debug(userIds + ' :: userIds');
        System.debug(recipientList + ' :: recipientList');
        
        if(notiMap.size() > 0) {
            noti.approvalSendNotiResult(notiMap,userIds);//Result
        }
        if(emailMap.size() > 0) {
            
            noti.approvalSendEmailResult(emailMap,new List<String>(recipientList));
        }
        return approvalType;
    }
    
    // 히스토리 정보
    private static void orderRequestCancelHistory(String recordId) {
        set<String> instanceIds = new set<String>();
        List<ApprovalHistory__c> upsertList = new List<ApprovalHistory__c>();        

        String query = 'SELECT Id, ProcessDefinition.DeveloperName, '
                     + 'TargetObjectId, Status, CompletedDate, LastActorId, '
                     + 'LastActor.Name, SubmittedBy.Name, SubmittedById, CreatedDate '
                     + 'FROM ProcessInstance WHERE '
                     //+ 'Status=\'Approved\' AND '
                     + 'ProcessDefinition.DeveloperName IN(\'OrderRequestReStart2\',\'OrderRequestReStart\') '
                     + 'AND TargetObjectId =\''+recordId+'\' '
                     + 'ORDER BY CreatedDate DESC ';
        Map<String, ApprovalHistory__c> historyMap = new Map<String, ApprovalHistory__c>();
        List<ProcessInstance> instanceList = (List<ProcessInstance>)UpdateStatusWithoutSharingClass.dmlQuery(query);
        for(ProcessInstance ins : instanceList) {            
            instanceIds.add(ins.Id);
            ApprovalHistory__c dmlHistory = new ApprovalHistory__c();  
            dmlHistory.MediaPlan__c = recordId;
            dmlHistory.ProcessInstanceId__c     = ins.Id;
            dmlHistory.Requester__c             = ins.SubmittedById;
            dmlHistory.RequestDate__c           = ins.CreatedDate;
            dmlHistory.DeveloperName__c         = ins.ProcessDefinition.DeveloperName;
            dmlHistory.Status__c                = ins.Status;       
            
            historyMap.put(ins.Id, dmlHistory);

        }

        // 코멘트 추가
        List<ProcessInstanceStep> stepList = [
            SELECT Id, 
            ProcessInstanceId,
            ProcessInstance.SubmittedById,
            ProcessInstance.CreatedDate, 
            ProcessInstance.ProcessDefinition.DeveloperName,
            ProcessInstance.Status, 
            ProcessInstance.CompletedDate, 
            ProcessInstance.LastActorId, 
            StepStatus, OriginalActor.Name, 
            Actor.Name, Comments, StepNodeId, 
            CreatedDate, CreatedById, SystemModstamp 
            FROM ProcessInstanceStep 
            WHERE ProcessInstanceId IN:instanceIds 
            ORDER BY CreatedDate desc
        ];

        for(ProcessInstanceStep step : stepList) {
            ApprovalHistory__c dmlHistory = historyMap.get(step.ProcessInstanceId);                         
            dmlHistory.ProcessInstanceStep__c   = step.Id;
            if(step.ProcessInstance.ProcessDefinition.DeveloperName =='OrderRequestReStart') {                
                if(step.StepStatus == 'Approved' || step.StepStatus == 'Rejected'){
                    dmlHistory.ApprovalDateManager__c   = step.ProcessInstance.CompletedDate;
                    dmlHistory.ApproverManager__c       = step.ProcessInstance.LastActorId;                                
                    dmlHistory.Comment_Manager__c = step.Comments;
                }
                else{
                    dmlHistory.Comment_Requester__c = step.Comments;
                }        
            }
            if(step.ProcessInstance.ProcessDefinition.DeveloperName =='OrderRequestReStart2') {                
    
                if(step.StepStatus == 'Approved' || step.StepStatus == 'Rejected'){
                    dmlHistory.ApprovalDateBuyer__c     = step.ProcessInstance.CompletedDate;
                    dmlHistory.ApproverBuyer__c         = step.ProcessInstance.LastActorId;            
                    dmlHistory.Comment_Buyer__c = step.Comments;   
                }
                else{
                    dmlHistory.Comment_Requester__c = step.Comments;
                }
            }
            historyMap.put(dmlHistory.ProcessInstanceId__c, dmlHistory);           
        }

        if(historyMap != null && historyMap.values().size() > 0) UpdateStatusWithoutSharingClass.approvalHistoryUpsert(historyMap.values());
    }

    // 관련 정보 삭제
    private static void orderRequestCancelDelete(String recordId) {
        List<sObject> objList = new List<sObject>();
        // 퍼미션 셋에 할당 및 삭제 후 할당해제하기 위해 배치에서 실행
        String orderQuery = 'SELECT Id FROM Order__c WHERE MediaPlanDetail__r.MediaPlan__c =\''+recordId+'\'';
        String ioQuery = 'SELECT Id FROM IO__c WHERE MediaPlanDetail__r.MediaPlan__c =\''+recordId+'\'';
        String billingDetailQuery = 'SELECT Id FROM BillingDetail__c WHERE MediaPlanDetail__r.MediaPlan__c =\''+recordId+'\'';
        String mediaPlanDetailQuery = 'SELECT Id FROM MediaPlanDetail__c WHERE MediaPlan__c =\''+recordId+'\'';
        objList.addALL(updateStatusWithoutSharingClass.dmlQuery(orderQuery));
        objList.addALL(updateStatusWithoutSharingClass.dmlQuery(ioQuery));
        objList.addALL(updateStatusWithoutSharingClass.dmlQuery(billingDetailQuery));
        objList.addALL(updateStatusWithoutSharingClass.dmlQuery(mediaPlanDetailQuery));
        Database.executeBatch(new DMLBatchProcessing(objList,DMLBatchProcessing.DMLTYPE.DEL,'MediaPlanDetailPermisson'));

        
    }


    // // 승인 완료 및 반려 후 메일(Noti)
    // private static void sendNotiWithEmailResult(String approvalType, String recordId,Map<String, String> notiMap, Map<String, String> emailMap,NotificationManager noti) {
    //     set<String> recipientList = getEmailList(approvalType,recordId,noti);
    //     if(notiMap.size() > 0) {
    //         noti.approvalSendNotiResult(notiMap);//Result
    //     }
    //     if(emailMap.size() > 0) {
    //         noti.approvalSendEmailResult(emailMap,new List<String>(recipientList));
    //     }
    // }

    // // 최종적으로 완료 후 플래그값 변경
    // private static void isSendUpdate(String recordId) {
    //     Map<String,Object> dmlMap = new Map<String,Object>();
    //     dmlMap.put('IsApproval__c', 'false');
    //     // 트리거에서 작업할 경우 꼬일 수 있어 배치 또는 큐로 작업
    //     // 배치 또는 큐로 뺴서 IsApproval__c 처리 및 히스토리 적재 및 기존 데이터 제거
    //     //UpdateStatusWithoutSharingClass.dmlUpdate(recordId,dmlMap);
    //     // List<MediaPlan__c> mediaPlanList =[
    //     //     SELECT Id, IsApproval__c FROM MediaPlan__c WHERE Id =:recordId
    //     // ];
    //     // for(MediaPlan__c me : mediaPlanList) {
    //     //     me.IsApproval__c = 'false';
    //     // }
    //     // update mediaPlanList;
    // }
    
	// 메일 목록
    public static set<String> getEmailList(String approvalType,
            String recordId,
            NotificationManager noti, 
            String type
            ,String approveType) 
        {
        set<String> recipientList = new set<String>();
        // 매니저 승인이 아닌경우
        if(approvalType !='ManagerApproval') {
            MediaPlan__c meida = [SELECT Id, Name, OwnerId,Owner.Name FROM MediaPlan__c WHERE Id =: recordId];
            User mangerInfo = [SELECT Id, Name, ManagerId, Manager.Email,Email FROM User WHERE Id =:meida.OwnerId];
            List<User> buyerLIst =[SELECT Id, Name, UserName, Email,Profile.Name  FROM User 
                                        WHERE IsActive =true 
                                        AND Profile.Name ='Buyer Profile'
            ];
            for(User u : buyerLIst) {
                if(type != 'Email') {
                    recipientList.add(u.Id);
                } else {
                    recipientList.add(u.Email);
                }
            }
            if(type != 'Email') {
                if(approveType != 'Reqeust') {
                    recipientList.add(mangerInfo.ManagerId);
                    recipientList.add(mangerInfo.Id);
                }
            } else {     
                if(approveType != 'Reqeust') {
                    recipientList.add(mangerInfo.Manager.Email);
                    recipientList.add(mangerInfo.Email);
                }
            }
        } else {
            //List<User> recip = [SELECT Id, Name, FROM User WHERE ManagerId =:UserInfo.getUserId()];
            if(type != 'Email') {
                recipientList.add(noti.processInstanceStep.ProcessInstance.SubmittedById);
            } else {
                recipientList.add(noti.processInstanceStep.ProcessInstance.SubmittedBy.Email);
            }
            
        }
        return recipientList;
    }
}