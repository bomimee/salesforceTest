/**
 * @description       :
 * @author            : GeonSang.Park@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 2024-09-27
 * @last modified by  : chungwoo.lee@sobetec.com
**/
public with sharing class CampaignEditController {

    @AuraEnabled
    public static List<RecordType> getCampaignRecordType() {
        List<RecordType> recordTypeList = [SELECT Id, Name FROM RecordType WHERE SobjectType = 'Campaign__c' And IsActive =true ORDER BY Name];
        return recordTypeList;
    }

    @AuraEnabled
    public static List<User> getUserOfSuperiorRole() {

        List<User> supUserList = new List<User>();
        User loginUser = [SELECT Id, Name, ManagerId FROM User WHERE Id = :UserInfo.getUserId()];
        //if(loginUser.ManagerId != null) supUserList.add(loginUser);
        Id roleId = UserInfo.getUserRoleId();
        if (String.isBlank(roleId)) {
            return supUserList;
        }

        Set<Id> supRoleSet = new Set<Id>();
        while (String.isNotBlank(roleId)) {
            UserRole userRoleObj = [SELECT ParentRoleId FROM UserRole WHERE Id = :roleId];
            if (String.isBlank(userRoleObj.ParentRoleId)) {
                break;
            }
            supRoleSet.add(userRoleObj.ParentRoleId);
            roleId = userRoleObj.ParentRoleId;
        }
        if (supRoleSet.isEmpty()) {
            return supUserList;
        }
        List<User> uperRoleList = [SELECT Id,Name FROM User WHERE UserRoleId IN :supRoleSet And IsActive =true];
        supUserList.addAll(uperRoleList);

        system.debug('supUserList : ' + supUserList.size());
        return supUserList;
    }

    @AuraEnabled
    public static List<User> getUserOfManager() {
        List<User> supUserList = new List<User>();
        User loginUser = [SELECT Id, Name, ManagerId, DelegatedApproverId FROM User WHERE Id = :UserInfo.getUserId()];
        // TODO : manager 없을 때
        if (String.isBlank(loginUser.ManagerId)) {
            return supUserList;
        }

        String managerId = '';
        if(CommonUtils.isAccessibleAllAgency()) managerId = loginUser.DelegatedApproverId;
        else managerId = loginUser.ManagerId;

        List<User> userList = [SELECT Id, Name FROM User WHERE Id = :managerId And IsActive = true];
        User managerList = new User();
        if(userList.size() > 0){
            managerList = userList[0];            
        }
        supUserList.add(managerList);

        system.debug('supUserList : ' + supUserList.size());
        return supUserList;
    }

    /**
     * Get client info
     */
    @AuraEnabled
    public static Client__c getClientInfo(String clientId) {
        List<Client__c> clientList = [SELECT Id, Name, Legal_Entity_Name_Korean__c, Legal_Entity_Name_English__c, Invalid__c FROM Client__c WHERE Id = :clientId];
        if (clientList.isEmpty()) {
            return new Client__c(Invalid__c=true);
        }
        return clientList[0];
    }

    /**
     * Insert into Campaign
     */
    @AuraEnabled
    public static String newCampaign(Campaign__c campaignObj) {
        //User loginUser = [SELECT Id,ManagerId FROM User WHERE Id = :UserInfo.getUserId()];
        // TODO : additional task
        try{
            List<MediaPlan__c> mediaPlanList = new List<MediaPlan__c>();
            Commons.campaignAutoEdit(campaignObj, mediaPlanList);

            INSERT campaignObj;

            Campaign__c obj = [SELECT Id, Name, RecordType.Name, RecordType.Id FROM Campaign__c WHERE Id = :campaignObj.Id];

            return obj.Id + '-' + obj.RecordType.Name;
        }catch(Exception e){
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static Estimate__c delEstimate(Estimate__c estimateObj) {
        // 見積履歴ある場合、削除できない
        // List<EstimateHistory__c> estimateHistoryList = [SELECT Id FROM EstimateHistory__c WHERE Estimate__c = :estimateObj.Id];
        // User loginUser = [SELECT Id, Name, ProfileId FROM User WHERE Id = :UserInfo.getUserId()];
        // profile adminProfile = [SELECT Id FROM profile WHERE Name IN ('System Administrator', '시스템 관리자')];
        // if (loginUser.ProfileId != adminProfile.Id){
        //     if (!estimateHistoryList.isEmpty()) {
        //         // 見積の名を貸して、エラーメーセッジを付ける
        //         return new Estimate__c(Name = 'It can not be deleted, because there is a history.');
        //     }
        // }

        DELETE estimateObj;

        return getEstimateInfoAndRelsByCampId(estimateObj.Campaign__c);
    }

    @AuraEnabled
    public static Estimate__c getEstimateInfoAndRelsByCampId(Id campId) {
        // 見積
        List<Estimate__c> estimateList = [SELECT Id FROM Estimate__c WHERE Campaign__c = :campId ORDER BY Name desc];
        if (estimateList.isEmpty()) {
            return null;
        }
        return getEstimateInfoAndRelsByEstimateId(estimateList[0].Id);
    }

    @AuraEnabled
    public static Estimate__c getEstimateInfoAndRelsByEstimateId(Id estimateId) {
        system.debug('getEstimateInfoAndRelsByEstimateId');
        Estimate__c estimateObj = [
            SELECT
                Id,Name,Campaign__c,Campaign__r.Client__c,Campaign__r.OwnerId,Campaign__r.Owner.Name,Status__c,Version__c,EstimateCreatedDate__c,EstimateCreated__c,Comments__c,PONo__c, ClientRejectReason__c, ApprovedComment__c,
                TotalMediaCost__c,TotalMediaNetCost__c,TotalACAmount__c,Total__c,TotalAndTax__c,TaxRate__c,PreparedBy__c,PreparedBy__r.Name, VAT__c,ClientName__c,CreatedDate,CreatedBy.Name,FM_CreatedDate__c,
                PreparedDate__c,ConfirmedDate__c,ShowTax__c,ConfirmedBy__c,ConfirmedBy__r.Name,Pattern__c, EmailSent__c, ManagerApprovalStatus__c, Employee__c, Employee__r.Name,
                AgencyName__c,Contact__c,Contact__r.Name,Client_Approval__c,Myself__c,Approval_Status__c, Client_Approval_By__c, Client_Approval_By__r.Name, Client_Approval_Date__c,
                PDF_Field1__c, PDF_Field_Value1__c, PDF_Field2__c, PDF_Field_Value2__c, PDF_Field3__c, PDF_Field_Value3__c, PDF_Field4__c, PDF_Field_Value4__c,
                PDF_Field5__c, PDF_Field_Value5__c, PDF_Field6__c, PDF_Field_Value6__c, PDF_Field7__c, PDF_Field_Value7__c, PDF_Field8__c, PDF_Field_Value8__c, Account_Contact_Email__c,EmailSentDate__c,EmailApprover__c,
                (
                    SELECT
                        Id,Name,Status__c,Cancel__c,MediaType__c,Media__c,Media__r.Name,MediaVendorMapping__c,NewMediaType__c, NewMediaTypeId__c, 
                        MediaVendorMapping__r.Name,MediaVendorMapping__r.MediaVendor__c,StartDate__c,EndDate__c,MediaVendorMapping__r.Media__c, Media__r.MasterMediaName__c, MediaProduct__c,
                        Estimate__c,Estimate__r.Name,Estimate__r.Status__c,Description__c, vendor__c, MediaVendorMapping__r.IsSkipBuying__c, MediaVendorMapping__r.MediaVendor__r.IsSkipBuying__c,
                        MediaGross__c,MC__c,MediaNet__c,ACType__c,AC__c, CTC__c, MediaSubtype__c, Media__r.Media_Type__r.ViewType__c, EstimateStatus__c,
                        AgencyCommission__c,GrossCost__c,Position__c, initGrossCost__c, MediaCommission__c, Row_Order__c, Media_Comm_Refundable__c
                    FROM
                        MediaPlan__r
                    ORDER BY
                        CreatedDate,Name
                ),
                (
                    SELECT
                        Id,Name,CreatedDate
                    FROM
                        Attachments
                    ORDER BY
                        CreatedDate desc
                ),
                (
                    SELECT
                        ContentDocumentId,
                        ContentDocument.LatestPublishedVersionId,
                        ContentDocument.LatestPublishedVersion.PathOnClient,
                        ContentDocument.LatestPublishedVersion.ContentModifiedDate
                    FROM
                        ContentDocumentLinks
                    ORDER BY
                        ContentDocument.LatestPublishedVersion.ContentModifiedDate
                )
            FROM
                Estimate__c
            WHERE
                Id = :estimateId
        ];
        return estimateObj;
    }

    @AuraEnabled
    public static Map<String,String> getApprovalCommentByPlanner(String estimateId){
        try {
            Map<String,String> returnMap = new Map<String,String>();
            returnMap.put('plannerComment', '');
            returnMap.put('managerComment', '');
            // Planner Commnet
            List<ProcessInstanceStep> plannerCommnets = [SELECT Id, ProcessInstanceId, StepStatus, 
                OriginalActorId, ActorId, Comments,CreatedDate
                FROM ProcessInstanceStep 
                WHERE ProcessInstance.TargetObjectId =:estimateId
                AND StepStatus = 'Started'
                ORDER BY CreatedDate desc LIMIT 1
            ];
            // Manager Comment
            List<ProcessInstanceStep> managerComments = [SELECT Id, ProcessInstanceId, StepStatus, 
                OriginalActorId, ActorId, Comments,CreatedDate
                FROM ProcessInstanceStep 
                WHERE ProcessInstance.TargetObjectId =:estimateId
                AND StepStatus IN('Approved','Rejected')
                ORDER BY CreatedDate desc LIMIT 1
            ];
            if(plannerCommnets.size() > 0) {
                returnMap.put('plannerComment', plannerCommnets[0].Comments);
                returnMap.put('plannerRequestDate', plannerCommnets[0].CreatedDate.format('yyyy-MM-dd'));
            }
            if(managerComments.size() > 0) {
                returnMap.put('managerComment', managerComments[0].Comments);
                returnMap.put('managerRequestDate', managerComments[0].CreatedDate.format('yyyy-MM-dd'));
            }
            System.debug(returnMap + ' :::returnMap');
            return returnMap;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static Estimate__c clientConfirmed(Estimate__c estimateObj){
        User loginUser = [SELECT Id, Name, ManagerId FROM User WHERE Id = :UserInfo.getUserId()];
        System.debug('>>>> ' + loginUser);

        System.debug('>>>> ' + estimateObj);
        //TODO : update 해야할 estimate필드
        List<Estimate__c> estList = [SELECT Id, Status__c, Client_Approval__c, Client_Approval_Date__c, Client_Approval_By__c, ApprovedComment__c, Client_Approval_By__r.Name,
                                        Myself__c, Approval_Status__c, Campaign__r.RecordType.Name,
                                        EstimateCreated__c, EstimateCreatedDate__c,EmailSentDate__c
                                FROM Estimate__c
                                WHERE Id =: estimateObj.Id LIMIT 1];
        System.debug('>>>> ' + estList);
        if (estList.size() > 0) {
            UpdateStatusWithoutSharingClass.unlockRecords(estList, 'Estimate__c');
            UpdateStatusWithoutSharingClass.InternalResponseIOEmailHistory(estimateObj.Id, 'Estimate__c');
        }

        if(estList != null && estList.size() > 0){
            System.debug('>>>> ' + estList[0]);
            estList[0].Status__c = CommonConstants.ESTIMATE_STATUS_ORDER;
            estList[0].Client_Approval__c = CommonConstants.FROM_INTERNAL_USER;
            estList[0].Client_Approval_By__c = UserInfo.getUserId();
            estList[0].Client_Approval_Date__c = Date.today();
            estList[0].Myself__c = true;
            estList[0].Approval_Status__c = CommonConstants.APPROVED;
            estList[0].EstimateCreatedDate__c = Date.today();
            estList[0].ApprovedComment__c = estimateObj.ApprovedComment__c;
            update estList;
            //est.Client_Confirmed_By__c = loginUser.Id;
        }
        CampaignEditController.updateInProgressMediaPlan(estimateObj.Id);
        List<Estimate__c> est2 = [SELECT Id, Status__c, Client_Approval__c, Client_Approval_Date__c, Client_Approval_By__c, ApprovedComment__c,
                                    Myself__c, Approval_Status__c, Campaign__r.RecordType.Name,
                                    EstimateCreated__c, EstimateCreatedDate__c,EmailSentDate__c
                            FROM Estimate__c
                            WHERE Id =: estimateObj.Id LIMIT 1];
        // 2023-09-08 If Fee Campaign
        // if (est.Campaign__r.RecordType.Name == CommonConstants.CAMPAIGN_RECORD_TYPE_FEE){
        //     List<MediaPlanDetail__c> planDetailList = UpdateStatusWithoutSharingClass.newMediaPlanDetailForFee(estimateId);
        //     system.debug(planDetailList);
        //     List<MediaPlanDetail__c> orderPlanDetailList = UpdateStatusWithoutSharingClass.newOrderForDigital(planDetailList);
        //     UpdateStatusWithoutSharingClass.createDigitalIO(orderPlanDetailList);
        // }
        if (est2.size() > 0) {
            return est2[0];
        } else {
            return null;
        }
    }


    @AuraEnabled
    public static String chkSendEmail(Id recordId) {
        String result = 'SUCCESS';
        String objName = recordId.getSObjectType().getDescribe().getName();
        String queryCondition = '';
        if(objName == 'Estimate__c') {
            queryCondition = ' AND Estimate__c = \'' + recordId + '\'';
        } else {
            //queryCondition = ' AND IO_Generate__c = \'' + recordId + '\'';
        }
        String sqlStr = 'SELECT Id, Billing__c, Estimate__c, IO_Generate__c, HasReceived__c FROM InboundEmailHistory__c WHERE Cancel__c = false';
        sqlStr += queryCondition;
        List<InboundEmailHistory__c> IEHList = new List<InboundEmailHistory__c>();
        IEHList = Database.query(sqlStr);

        //IEHList = [SELECT Id, Estimate__c, Send_Date__c, HasReceived__c FROM InboundEmailHistory__c WHERE Estimate__c = :estimateId];

        if(IEHList != null) {
            for(InboundEmailHistory__c IEH : IEHList) {
                if(!IEH.HasReceived__c) {
                    result = 'FAIL';
                } else {
                    result = 'Received';
                }
            }
        }
        return result;
    }

    @AuraEnabled
    public static Map<String, Object> deleteContents(String content) {
        Map<String, Object> result = new Map<String, Object>();

        if(String.isNotBlank(content)) {
            // content document 삭제여부 확인 필요.
            List<ContentDocument> contentList = [SELECT Id FROM ContentDocument WHERE Id = :content];
            if(contentList.size() > 0) {
                delete contentList;
                result.put('content', contentList[0]);
            }
            result.put('status', 'SUCCESS');
        } else {
            result.put('status', 'ERROR');
            result.put('status', 'content : ['+content+']');
        }
        return result;
    }


    @AuraEnabled
    public static List<ProcessInstance> getApprovalHistoryInfos(String objId) {
        return ApprovalController.getApprovalHistoryInfos(objId);
    }

    // @AuraEnabled
    // public static List<ProcessInstance> approval(String objId, String comments, String approverId) {
    //     return ApprovalController.approval(objId, comments, approverId);

    // }


    @AuraEnabled
    public static List<ProcessInstance> approval(String objId, String comments, String approverId) {
        Savepoint savepoint = Database.setSavepoint();
        try {
            // TODO : Media Plan Status : Revising -> Estimate
            Estimate__c estiObj = [SELECT Id, Name, (SELECT Id, Status__c FROM MediaPlan__r) FROM Estimate__c WHERE Id = :objId];
            List<MediaPlan__c> updatMediaPlanList = new List<MediaPlan__c>();
            for(MediaPlan__c m : estiObj.MediaPlan__r){
                if (m.Status__c == CommonConstants.MEDIA_PLAN_STATUS_IN_PROGRESS){
                    continue;
                }

                m.Status__c = CommonConstants.MEDIA_PLAN_STATUS_ESTIMATE;
                updatMediaPlanList.add(m);
            }
            update updatMediaPlanList;

            return ApprovalController.approval(objId, comments, approverId);
        } catch (exception e) {
            Database.rollback(savepoint);
            // throw e;
            throw new AuraHandledException('An error occurred during approval: ' + e);
        }
    }

    public static void updateInProgressMediaPlan(String estimateId){
        try{
            List<MediaPlan__c> updateMediaPlanList = new List<MediaPlan__c>();
            List<MediaPlan__c> mediaPlanList = [SELECT Id, Name, Status__c FROM MediaPlan__c WHERE Estimate__c = :estimateId];
            for(MediaPlan__c plan : mediaPlanList){
                plan.Status__c = CommonConstants.MEDIA_PLAN_STATUS_IN_PROGRESS;
                updateMediaPlanList.add(plan);
            }

            update updateMediaPlanList;
        }catch(Exception e){
            AuraHandledException ahe = new AuraHandledException(e.getMessage());
            ahe.setMessage(e.getMessage());
            throw ahe;
        }
    }

    @AuraEnabled
    public static Estimate__c updPreparedBy(String estimateId) {
        Savepoint savepoint = Database.setSavepoint();
        try{
            // Manager Approval modal에서 Send 클릭했을때
            Estimate__c updEstimateObj = new Estimate__c(Id = estimateId, PreparedBy__c = UserInfo.getUserId(), PreparedDate__c = system.today());
            UPDATE updEstimateObj;

            // Manager Approval 전송 시 자동 Estimate PDF 파일 저장
            EmailTemplateController.savePreviewPDF(estimateId, 'QuotationPDF', 'Estimate','');

            Estimate__c retEstimateObj = [SELECT Id, PreparedBy__c, PreparedBy__r.Name, Status__c FROM Estimate__c WHERE Id = :estimateId];
            return retEstimateObj;
        }catch(AuraHandledException e){
            Database.rollback(savepoint);
            system.debug(e.getMessage());
            return null;
        }
    }

    @AuraEnabled
    public static Estimate__c createEstimateHistory(Estimate__c estimateObj, Boolean isDraft) {
        // TODO : update reject
        CampaignEditController.updateRejectedEstimate(estimateObj);
        UpdateStatusWithoutSharingClass.updateEmailHistory(estimateObj.Id);
        return UpdateStatusWithoutSharingClass.createEstimateHistory(estimateObj.Id, isDraft);
    }

    @AuraEnabled
    public static void updateRejectedEstimate(Estimate__c estimateObj) {
        User loginUser = [SELECT Id, Name FROM User WHERE Id = :UserInfo.getUserId()];
        List<Estimate__c> estList = [SELECT Id, Name,
                                          Approval_Status__c, ApprovedComment__c,
                                          Client_Approval__c, Client_Approval_By__c,
                                          Client_Approval_Date__c, ClientRejectReason__c,
                                          EmailSent__c, Status__c,EmailSentDate__c
                                    FROM Estimate__c WHERE Id = :estimateObj.Id];
        UpdateStatusWithoutSharingClass.unlockRecords(estList, 'Estimate__c');
        if (estList.size() != 1){
            throw new AuraHandledException('Check this Estimate!');
        } else {
            Estimate__c estimateUpdateObj = estList[0];
            estimateUpdateObj.Approval_Status__c = CommonConstants.REJECTED;
            // estimateObj.ApprovedComment__c = ApprovedComment;
            estimateUpdateObj.Client_Approval__c = CommonConstants.FROM_INTERNAL_USER;
            estimateUpdateObj.Client_Approval_By__c = loginUser.Id;
            estimateUpdateObj.Client_Approval_Date__c = date.today();
            estimateUpdateObj.ClientRejectReason__c = estimateObj.ClientRejectReason__c;
            estimateUpdateObj.Status__c = CommonConstants.ESTIMATE_STATUS_CREATING_PLAN;
            UPDATE estimateUpdateObj;
        }
    }


    @AuraEnabled
    public static List<EstimateHistory__c> getEstimateHistoryInfo(Id estimateId) {
        List<EstimateHistory__c> estimateHistoryList = [
            SELECT
                Id,Name,Status__c,Version__c, EstimateCreatedDate__c,EstimateCreated__c,Comments__c,PONo__c,
                TotalMediaCost__c,TotalMediaNetCost__c,TotalACAmount__c,Total__c,TotalAndTax__c,TaxRate__c,PreparedBy__r.Name,PreparedDate__c,ConfirmedBy__r.Name, ApprovedComment__c, ClientRejectReason__c, Approval_Status__c, Client_Approval_By__c, Client_Approval_By__r.Name,
                Client_Approval_Date__c, ManagerApprovalStatus__c, EmailSent__c,Estimate__r.EmailSentDate__c,Estimate__r.FM_CreatedDate__c,VAT__c,
                ConfirmedDate__c,Pattern__c,ShowTax__c, Client_Approval__c,FM_CreatedDate__c,CreatedBy.Name,
                Estimate__r.ClientName__c,
                (
                    SELECT
                        Id, IsDeleted, Name, CreatedDate, CreatedById, LastModifiedDate, LastModifiedById, SystemModstamp,  NewMediaType__c, InitGrossCost__c,
                        LastActivityDate, LastViewedDate, LastReferencedDate, MediaType__c, MediaSubtype__c, Media__c, Media__r.Name, FM_MediaName__c, Media__r.MasterMediaName__c,
                        MediaVendorMapping__c, MediaVendorMapping__r.Name, FM_VendorName__c, StartDate__c, EndDate__c, Status__c, Estimate__c, GrossCost__c, MC__c,
                        MediaNet__c, ACType__c, AC__c, AgencyCommission__c, CTC__c, Description__c, EstimateHistory__c, Vendor__c, Vendor__r.Name, Estimate__r.Name, MediaPlan__r.MediaProduct__c
                    FROM
                        MediaPlanHistory__r
                    ORDER BY
                        CreatedDate,Name
                )
            FROM
                EstimateHistory__c
            WHERE
                Estimate__c = :estimateId
            ORDER BY
                Version__c DESC, CreatedDate DESC
        ];

        // EstimateHistoryBean estimateHistoryBean = new EstimateHistoryBean();
        // estimateHistoryBean.estimateHistoryList = estimateHistoryList;
        // estimateHistoryBean.mediaPlans = mediaPlans;
        return estimateHistoryList;
    }

    @AuraEnabled
    public static String checkCampaignName(String clientId, String name) {
        Boolean isCheckAgency = false;
        Boolean isAvailableDuplicate = false;

        if(CommonUtils.isAccessibleAllAgency()) return CommonUtils.IsduplicatedCampaignName(name);

        List<String> myAgency =  CampaignEditController.getMyAgencyNameNew();
        List<Agency__c> agencyList = Commons.getAgency();
        for(Agency__c a : agencyList){
            if (a.Name == myAgency[0]){
                isCheckAgency = true;
                if( myAgency[1].toUpperCase() == CommonConstants.TEAM_WHITE){
                    isAvailableDuplicate = true;
                }
                break;
            }
        }
        if (isCheckAgency &&
                CommonUtils.IsAccessibleClient(clientId, myAgency[0]) != CommonConstants.SUCCESS){
            return CommonConstants.FAIL;
        }
        if (isAvailableDuplicate){
            return CommonConstants.SUCCESS;
        }
        return CommonUtils.IsduplicatedCampaignName(name);
    }

    @AuraEnabled
    public static string getMyAgencyName(){
        List<User> supUserList = new List<User>();
        User loginUser = [SELECT Id, Name, Division FROM User WHERE Id = :UserInfo.getUserId()];
        return loginUser.Division;
    }

    @AuraEnabled
    public static List<String> getMyAgencyNameNew(){
        // TODO : 2024-01-04
        List<String> userData = new List<String>();
        User loginUser = [SELECT Id, Name, Division, UserRole.Name FROM User WHERE Id = :UserInfo.getUserId()];
        userData.add(loginUser.Division);
        userData.add(loginUser.UserRole.Name);
        return userData;
    }

    // 2023-11-21
    @AuraEnabled
    public static Integer getRowsPerPageFromKey(String key) {
        return Commons.getRowsPerPageFromKey(key);
    }

    // ========== SIS 파일 적용 체크 로직 ==========
    // 조건1: 파일명에 SIS 키워드 포함 (예: SIS_media mix_202602.xlsx)
    // 조건2: 파일형태 (.xlsx)
    // 조건3: 특정 광고주 (추후 업데이트 예정)
    // 조건4: Estimate만 적용 (Invoice 적용 안함)
    // 조건5: 특정 Media 선택 시에만 적용

    /** 조건5: SIS 적용 대상 Media Name (Media__c.Is_SIS_Media__c = true 인 레코드의 MasterMediaName__c 또는 Name) */
    private static Set<String> getSisAllowedMediaNames() {
        Set<String> names = new Set<String>();
        for (Media__c m : [SELECT Id, Name, MasterMediaName__c FROM Media__c WHERE Is_SIS_Media__c = true]) {
            String name = String.isNotBlank(m.MasterMediaName__c) ? m.MasterMediaName__c : m.Name;
            if (String.isNotBlank(name)) {
                names.add(name);
            }
        }
        return names;
    }

    /** 조건3: SIS 체크 대상 광고주 Id 목록 (Client__c.IsSISCheck__c = true, 비어있으면 전체 허용) */
    private static Set<Id> getSisAllowedClientIds() {
        Set<Id> ids = new Set<Id>();
        for (Client__c c : [SELECT Id FROM Client__c WHERE IsSISCheck__c = true]) {
            ids.add(c.Id);
        }
        return ids;
    }

    /**
     * SIS 파일 적용 여부 통합 체크
     * @param fileName 파일명 (예: SIS_media mix_202602.xlsx)
     * @param clientId Campaign의 Client__c Id (조건3 광고주 체크용)
     * @param isEstimate true=Estimate, false=Invoice (조건4: Estimate만 적용)
     * @param selectedMediaNames Estimate에 연결된 MediaPlan의 Media Name 목록 (조건5)
     * @return Map: 'valid'(Boolean), 'message'(String)
     */
    @AuraEnabled(cacheable=false)
    public static Map<String, Object> checkSisFileConditions(String fileName, Id clientId, Boolean isEstimate, List<String> selectedMediaNames) {
        Map<String, Object> result = new Map<String, Object>();
        result.put('valid', false);
        result.put('message', '');

        System.debug(LoggingLevel.DEBUG, '[checkSisFileConditions] INPUT: fileName=' + fileName + ', clientId=' + clientId + ', isEstimate=' + isEstimate + ', selectedMediaNames=' + selectedMediaNames);

        // 최우선 조건: SIS 체크 대상 광고주(IsSISCheck__c=true)가 아니면 SIS 로직 스킵 → 통과
        Set<Id> allowedClientIds = getSisAllowedClientIds();
        System.debug(LoggingLevel.DEBUG, '[checkSisFileConditions] allowedClientIds=' + allowedClientIds + ', clientId in allowed=' + (clientId != null && allowedClientIds.contains(clientId)));
        if (!allowedClientIds.isEmpty() && (clientId == null || !allowedClientIds.contains(clientId))) {
            System.debug(LoggingLevel.DEBUG, '[checkSisFileConditions] SKIP: not SIS check client → valid=true');
            result.put('valid', true);
            result.put('message', 'getSisAllowedClientIds');
            return result;
        }

        // 조건5: SIS 적용 Media가 없으면 SIS 로직 스킵 → 통과 (Media__c.Is_SIS_Media__c = true 기준)
        Set<String> allowedMediaNames = getSisAllowedMediaNames();
        Boolean hasAllowedMedia = false;
        if (selectedMediaNames != null && !selectedMediaNames.isEmpty()) {
            Integer rowIdx = 0;
            for (String mediaName : selectedMediaNames) {
                String trimmed = (mediaName != null) ? mediaName : '';
                System.debug(LoggingLevel.DEBUG, '[checkSisFileConditions] trimmed=' + trimmed);
                System.debug(LoggingLevel.DEBUG, '[checkSisFileConditions] allowedMediaNames=' + allowedMediaNames);
                System.debug(LoggingLevel.DEBUG, '[checkSisFileConditions] allowedMediaNames.contains(trimmed)=' + allowedMediaNames.contains(trimmed));
                Boolean isAllowed = String.isNotBlank(mediaName) && allowedMediaNames.contains(trimmed);
                System.debug(LoggingLevel.DEBUG, '[checkSisFileConditions] row[' + rowIdx + '] mediaName=' + mediaName + ', trimmed=' + trimmed + ', isAllowed=' + isAllowed);
                if (isAllowed) {
                    hasAllowedMedia = true;
                    break;
                }
                rowIdx++;
            }
        }
        System.debug(LoggingLevel.DEBUG, '[checkSisFileConditions] hasAllowedMedia=' + hasAllowedMedia);
        if (!hasAllowedMedia) {
            System.debug(LoggingLevel.DEBUG, '[checkSisFileConditions] SKIP: no allowed media → valid=true');
            result.put('valid', true);
            result.put('message', 'getSisAllowedMediaNames');
            return result;
        }

        if (String.isBlank(fileName)) {
            System.debug(LoggingLevel.DEBUG, '[checkSisFileConditions] FAIL: fileName is blank');
            result.put('message', 'SIS 문서가 누락되었습니다. 첨부파일 확인 후 승인을 진행하시기 바랍니다. 그리고 SIS 문서 및 관련 문의사항은 하기 담당자에게 문의 바랍니다. (wms_kr@wppmedia.com)');
            return result;
        }

        String fileNameLower = fileName.trim().toLowerCase();
        System.debug(LoggingLevel.DEBUG, '[checkSisFileConditions] fileNameLower=' + fileNameLower);

        // 조건1: 파일명에 SIS 키워드 포함
        Boolean hasSis = fileNameLower.contains('sis');
        System.debug(LoggingLevel.DEBUG, '[checkSisFileConditions] condition1 fileName contains SIS=' + hasSis);
        if (!hasSis) {
            System.debug(LoggingLevel.DEBUG, '[checkSisFileConditions] FAIL: no SIS in filename');
            result.put('message', 'SIS 문서가 누락되었습니다. 첨부파일 확인 후 승인을 진행하시기 바랍니다. 그리고 SIS 문서 및 관련 문의사항은 하기 담당자에게 문의 바랍니다. (wms_kr@wppmedia.com)');
            return result;
        }

        // 조건2: 파일형태 .xlsx
        Boolean isXlsx = fileNameLower.endsWith('.xlsx');
        System.debug(LoggingLevel.DEBUG, '[checkSisFileConditions] condition2 endsWith .xlsx=' + isXlsx);
        if (!isXlsx) {
            System.debug(LoggingLevel.DEBUG, '[checkSisFileConditions] FAIL: not .xlsx');
            result.put('message', 'SIS 문서가 누락되었습니다. 첨부파일 확인 후 승인을 진행하시기 바랍니다. 그리고 SIS 문서 및 관련 문의사항은 하기 담당자에게 문의 바랍니다. (wms_kr@wppmedia.com)');
            return result;
        }

        // 조건4: Estimate만 적용 (Invoice 적용 안함)
        System.debug(LoggingLevel.DEBUG, '[checkSisFileConditions] condition4 isEstimate=' + isEstimate);
        if (isEstimate != true) {
            System.debug(LoggingLevel.DEBUG, '[checkSisFileConditions] FAIL: not Estimate');
            result.put('message', 'SIS 문서가 누락되었습니다. 첨부파일 확인 후 승인을 진행하시기 바랍니다. 그리고 SIS 문서 및 관련 문의사항은 하기 담당자에게 문의 바랍니다. (wms_kr@wppmedia.com)');
            return result;
        }

        System.debug(LoggingLevel.DEBUG, '[checkSisFileConditions] SUCCESS: all conditions passed');
        result.put('valid', true);
        result.put('message', 'SIS 적용 조건을 모두 충족합니다.');
        return result;
    }

    /**
     * Estimate Id만으로 SIS 파일 적용 조건 체크 (sendBilling/openApproval 등에서 호출)
     * - Estimate에 연결된 ContentVersion(FirstPublishLocationId=estimateId) → ContentDocument의 Title, FileExtension으로 파일명 구성
     * - estimateId로 Campaign Client, Media Name 목록 조회 후 checkSisFileConditions 호출
     */
    @AuraEnabled(cacheable=false)
    public static Map<String, Object> checkSisFileConditionsByEstimateId(Id estimateId, String approvalType) {
        Map<String, Object> result = new Map<String, Object>();
        result.put('valid', true);
        result.put('message', '');
        if (estimateId == null) {
            result.put('message', 'Estimate Id가 없습니다.');
            return result;
        }
        List<Estimate__c> estList = [SELECT Id, Campaign__c, Campaign__r.Client__c FROM Estimate__c WHERE Id = :estimateId LIMIT 1];
        if (estList.isEmpty()) {
            result.put('message', 'Estimate를 찾을 수 없습니다.');
            return result;
        }
        Id clientId = estList[0].Campaign__r != null ? estList[0].Campaign__r.Client__c : null;
        List<String> selectedMediaNames = getMediaNamesByEstimateId(estimateId);

        // FirstPublishLocationId = Estimate 인 ContentVersion에서 ContentDocumentId 조회 후, ContentDocument의 Title, FileExtension으로 파일명 구성
        String fileName = getFileNameFromEstimateContent(estimateId, approvalType);
        return checkSisFileConditions(fileName, clientId, true, selectedMediaNames);
    }

    /**
     * Estimate에 연결된 파일(ContentVersion.FirstPublishLocationId = estimateId) 중
     * 조건: Title에 "SIS" 포함, FileExtension = xlsx 인 ContentDocument의 파일명 반환 (여러 개면 첫 번째 매칭 사용)
     */
    private static String getFileNameFromEstimateContent(Id estimateId, String approvalType) {
        List<ContentVersion> cvList = new List<ContentVersion>();
        if (approvalType == 'Client Approval') {
            cvList = [SELECT Id, Title, ContentDocumentId FROM ContentVersion WHERE FirstPublishLocationId = :estimateId AND ContentDocumentId != null];            
        } else if (approvalType == 'Send Email for approval') {
            cvList = [SELECT Id, Title, ContentDocumentId FROM ContentVersion WHERE From_RecordId_fileupload__c = :estimateId AND ContentDocumentId != null];
        }
        
        System.debug(LoggingLevel.DEBUG, '[getFileNameFromEstimateContent] cvList=' + cvList);
        if (cvList.isEmpty()) return '';
        Set<Id> cdIds = new Set<Id>();
        for (ContentVersion cv : cvList) {
            cdIds.add(cv.ContentDocumentId);
        }
        List<ContentDocument> cdList = [SELECT Id, Title, FileExtension FROM ContentDocument WHERE Id IN :cdIds];
        for (ContentDocument cd : cdList) {
            String title = String.isNotBlank(cd.Title) ? cd.Title.trim() : '';
            String ext = String.isNotBlank(cd.FileExtension) ? cd.FileExtension.trim().toLowerCase() : '';
            if (title.contains('SIS') && ext == 'xlsx') {
                if (ext.length() > 0 && !ext.startsWith('.')) ext = '.' + ext;
                return title + ext;
            }
        }
        return '';
    }

    /**
     * Estimate Id로 소속 MediaPlan의 Media Name 목록 조회 (checkSisFileConditions의 selectedMediaNames용)
     */
    @AuraEnabled(cacheable=true)
    public static List<String> getMediaNamesByEstimateId(Id estimateId) {
        List<String> mediaNames = new List<String>();
        if (estimateId == null) return mediaNames;
        for (MediaPlan__c mp : [SELECT Id, Media__r.Name, Media__r.MasterMediaName__c FROM MediaPlan__c WHERE Estimate__c = :estimateId AND Media__c != null]) {
            if (mp.Media__r == null) continue;
            String name = String.isNotBlank(mp.Media__r.MasterMediaName__c) ? mp.Media__r.MasterMediaName__c : mp.Media__r.Name;
            if (String.isNotBlank(name) && !mediaNames.contains(name)) {
                mediaNames.add(name);
            }
        }
        return mediaNames;
    }
}