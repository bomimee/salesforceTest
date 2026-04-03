/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 12-30-2024
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   03-27-2024   geonsang.park@sobetec.com   Initial Version
**/
public class ClientApprovalController{
    
    public String recId {get;set;}
    public String targetObj {get;set;}
    public String actionFor {get;set;}
    public String IEH_Id {get;set;}
    public Boolean hasResponse {get;set;}
    public String logo {get;set;}
    public Boolean isCancel {get;set;}
    public Integer countNum = 0;
    public String rejectedReason {get;set;}
    public String ApprovedComment {get;set;}
    
    public Boolean updatedRecord {get;set;}
    public Boolean progressingImpossible {get;set;}
    public Boolean isNotApprovalStatus {get;set;}
    public ClientApprovalController(ApexPages.StandardController controller) {
    }
    public ClientApprovalController() {
        recId = ApexPages.currentPage().getParameters().get('recId');
        targetObj = ApexPages.currentPage().getParameters().get('targetObj');
        //actionFor = ApexPages.currentPage().getParameters().get('actionFor');
        logo = ApexPages.currentPage().getParameters().get('logo');
        IEH_Id = ApexPages.currentPage().getParameters().get('IEH');
        updatedRecord = false;
        progressingImpossible = false;
        isNotApprovalStatus = false;
    } 
    public void checkHistory() {
        InboundEmailHistory__c IEH = [SELECT Id, Estimate__c, Send_Date__c, Internal_Response__c, HasReceived__c, Cancel__c, IPAddress__c, CreatedDate FROM InboundEmailHistory__c WHERE Id = :IEH_Id];
        if(IEH.HasReceived__c) {
            hasResponse = true;
        } else if(IEH.Cancel__c) {
            hasResponse = true;
        } else if(IEH.Internal_Response__c) {
            hasResponse = true;
        } else {
            hasResponse = false;
        }
    }


    public void saveApproveRec() {
        InboundEmailHistory__c IEH = [SELECT Id, Estimate__c, Send_Date__c, Internal_Response__c, HasReceived__c, Cancel__c, IPAddress__c, CreatedDate ,PDF_Type__c
                                        FROM InboundEmailHistory__c WHERE Id = :IEH_Id];     
        if(IEH.HasReceived__c) {
            hasResponse = true;
        } else {
            IEH.HasReceived__c = true;
            update IEH; 
            updatedRecord = true;  
            try {
                System.debug('targetObj::: ' + targetObj);
                if(targetObj == 'Estimate') {
                    Estimate__c obj = [SELECT Id, Client_Approval_Date__c, Client_Approval__c, Approval_Status__c, ClientRejectReason__c, Status__c, Campaign__r.Name, Campaign__r.RecordType.Name FROM Estimate__c WHERE Id = :recId];
                    Approval.UnLockResult[] lrList = Approval.Unlock(new List<Estimate__c>{obj}, false);
                    //Media Plan
                    List<MediaPlan__c> mediaPlansList = [SELECT Id, Status__c, Estimate__c FROM MediaPlan__c WHERE Estimate__c =:  obj.Id];
                    obj.Client_Approval__c = CommonConstants.FROM_CLIENT;
                    obj.Status__c = CommonConstants.ESTIMATE_STATUS_ORDER;
                    obj.EstimateCreatedDate__c = Date.today();
                    obj.Approval_Status__c = 'Approved';
                    obj.ApprovedComment__c = ApprovedComment;
                    obj.Client_Approval_Date__c = system.today();
                    update obj;
                    for(MediaPlan__c mp : mediaPlansList){
                        mp.Status__c = CommonConstants.MEDIA_PLAN_STATUS_IN_PROGRESS;
                        update mp;
                    }
                    SendEmailLog__c SendEmailLog = new SendEmailLog__c(RecordId__c=recId, ApprovalType__c='Client Approved', SObjectName__c='Estimate__c');
                    insert SendEmailLog;
                } else if(targetObj == 'IO') {
                    String approvalType = '';
                    //승인 거절 분기처리 필요
                    List<IO__c> ioList = [SELECT Id, Vendor_Approval__c, Approval_Status__c, Status__c, MediaPlanDetail__c, Approval_Date__c, Approval_Comment__c FROM IO__c WHERE IO_Generate__c = :recId];
                    IO_Generate__c IOG = [SELECT Id, Confirmed__c, Cancel__c, Approval_Date__c, Approval_From__c, Approval_Status__c, ApprovedComment__c, ClientRejectReason__c, Client_Approval_Comment__c FROM IO_Generate__c WHERE Id = :recId];
                    
                    Approval.UnLockResult[] lrList = Approval.Unlock(ioList, false);
                    for(IO__c io : ioList) {
                        io.Status__c = CommonConstants.IO_STATUS_VENDOR_CONFIRMED;
                        io.Approval_Status__c = CommonConstants.APPROVED;
                        io.Vendor_Approval__c = CommonConstants.FROM_VENDOR;
                        io.Approval_Date__c = date.today();
                        io.Approval_Comment__c = ApprovedComment;
                    }
                    update ioList;
                    approvalType = 'Vendor Approved';
                    SendEmailLog__c SendEmailLog = new SendEmailLog__c(RecordId__c=IOG.Id, ApprovalType__c=approvalType, SObjectName__c='IO__c');
                    insert SendEmailLog;
                    IOG.Confirmed__c = true;
                    IOG.Approval_Date__c = date.today();
                    IOG.Approval_From__c = 'Vendor';
                    IOG.Approval_Status__c = 'Approved';
                    IOG.Client_Approval_Comment__c = ApprovedComment;
                    IOG.ApprovedComment__c = ApprovedComment;
                    update IOG;
                } else if(targetObj == 'Billing') {
                    //승인 거절 분기처리 필요 
                    Billing__c obj = [SELECT Id, Status__c, ClientApprovalStatus__c,ClientRejectReason__c, ApprovalStatus__c, ConfirmedDate__c, Approval_From__c FROM Billing__c WHERE Id = :recId];
                    Approval.UnLockResult[] lrList = Approval.Unlock(new List<Billing__c>{obj}, false);
                    obj.Approval_From__c = CommonConstants.FROM_CLIENT;
                    obj.ConfirmedDate__c = date.today();
                    obj.Status__c = CommonConstants.BILLING_STATUS_REVIEWING_BILL;
                    obj.ClientApprovalStatus__c = CommonConstants.APPROVED;
                    obj.ApprovedComment__c = ApprovedComment;
                    update obj;
                    SendEmailLog__c SendEmailLog = new SendEmailLog__c(RecordId__c=obj.Id, ApprovalType__c='Client Approved', SObjectName__c='Billing__c',PDF_Type__c = IEH.PDF_Type__c);
                    insert SendEmailLog;
                }
            } catch (exception e) {
                System.debug('error'+ e.getMessage());
                EmailApprovalExceptionLog__c eaExc = new EmailApprovalExceptionLog__c();
                eaExc.Name = recId;
                eaExc.TargetObject__c = targetObj;
                eaExc.ConfirmedDate__c = system.today();
                eaExc.Comments__c = e.getMessage();
                insert eaExc;
            }
        }
    }

    public void saveRejectRec() {
        InboundEmailHistory__c IEH = [SELECT Id, Estimate__c, Send_Date__c, Internal_Response__c, HasReceived__c, Cancel__c, IPAddress__c, CreatedDate 
                                    FROM InboundEmailHistory__c WHERE Id = :IEH_Id];
        if(IEH.HasReceived__c) {
            hasResponse = true;
        } else {
            IEH.HasReceived__c = true;
            IEH.Cancel__c = true;
            update IEH; 
            updatedRecord = true;
            try {
                if(targetObj == 'Estimate') {
                    Estimate__c obj = [SELECT Id, Client_Approval_Date__c, Client_Approval__c, Approval_Status__c, ClientRejectReason__c, Status__c, Campaign__r.Name, Campaign__r.RecordType.Name FROM Estimate__c WHERE Id = :recId];
                    Approval.UnLockResult[] lrList = Approval.Unlock(new List<Estimate__c>{obj}, false);
                    obj.Client_Approval__c = CommonConstants.FROM_CLIENT;
                    obj.Approval_Status__c = 'Rejected';
                    // obj.EmailSent__c = false;
                    obj.Status__c = CommonConstants.ESTIMATE_STATUS_CREATING_PLAN;
                    obj.ClientRejectReason__c = rejectedReason;
                    obj.Client_Approval_Date__c = date.today();
                    update obj;
                    // 2023-09-05 
                    UpdateStatusWithoutSharingClass.createEstimateHistory(obj.Id, true);
                    SendEmailLog__c SendEmailLog = new SendEmailLog__c(RecordId__c=recId, ApprovalType__c='Client Reject', SObjectName__c='Estimate__c');
                    insert SendEmailLog;
                } else if(targetObj == 'IO') {
                    String approvalType = '';
                    //승인 거절 분기처리 필요
                    List<IO__c> ioList = [SELECT Id, Vendor_Approval__c, Approval_Status__c, Status__c, MediaPlanDetail__c, Approval_Date__c, Approval_Comment__c FROM IO__c WHERE IO_Generate__c = :recId];
                    IO_Generate__c IOG = [SELECT Id, Confirmed__c,Client_Approval_Comment__c, Cancel__c, Approval_Date__c, Approval_From__c, ClientRejectReason__c, Approval_Status__c FROM IO_Generate__c WHERE Id = :recId];
                    Approval.UnLockResult[] lrList = Approval.Unlock(ioList, false);
                    for(IO__c io : ioList) {
                        io.Status__c = CommonConstants.IO_STATUS_DRAFT;
                        io.Approval_Status__c = CommonConstants.REJECTED;
                        io.Vendor_Approval__c = CommonConstants.FROM_VENDOR;
                        io.Approval_Date__c = date.today();
                        io.Approval_Comment__c = rejectedReason;
                    }
                    update ioList;
                    approvalType = 'Vendor Reject';
                    SendEmailLog__c SendEmailLog = new SendEmailLog__c(RecordId__c=IOG.Id, ApprovalType__c=approvalType, SObjectName__c='IO__c');
                    insert SendEmailLog;
                    IOG.Cancel__c = true;
                    // IOG.Client_Approval_Comment__c = rejectedReason;
                    IOG.ClientRejectReason__c = rejectedReason;
                    IOG.Approval_Date__c = date.today();
                    IOG.Approval_From__c = 'Vendor';
                    IOG.Approval_Status__c = 'Rejected';
                    update IOG;
                } else if(targetObj == 'Billing') {
                    //승인 거절 분기처리 필요 
                    Billing__c obj = [SELECT Id, Status__c, ClientApprovalStatus__c,ClientRejectReason__c, EmailSent__c, ApprovalStatus__c, ConfirmedDate__c, Approval_From__c, Rejected_Date__c FROM Billing__c WHERE Id = :recId];
                    Approval.UnLockResult[] lrList = Approval.Unlock(new List<Billing__c>{obj}, false);
                    obj.ClientApprovalStatus__c = CommonConstants.REJECTED;
                    obj.Approval_From__c = CommonConstants.FROM_CLIENT;
                    obj.EmailSent__c = false;
                    obj.Status__c = CommonConstants.BILLING_STATUS_ACTUALIZED;
                    obj.ClientRejectReason__c = rejectedReason;
                    obj.Rejected_Date__c = date.today();
                    update obj;
                    SendEmailLog__c SendEmailLog = new SendEmailLog__c(RecordId__c=obj.Id, ApprovalType__c='Client Reject', SObjectName__c='Billing__c');
                    insert SendEmailLog;
                    
                }
            } catch (exception e) {
                EmailApprovalExceptionLog__c eaExc = new EmailApprovalExceptionLog__c();
                eaExc.Name = recId;
                eaExc.TargetObject__c = targetObj;
                eaExc.ConfirmedDate__c = system.today();
                eaExc.Comments__c = rejectedReason;
                insert eaExc;
            }
        }
    }
}