public without sharing class IOFinishController {
    //Multi IO Vendor Confirm
    @AuraEnabled
    public static String multiFinish(List<IO__c> relatedIOList) {

        List<MediaPlanDetail__c> mediaPlanDetailToUpdate = new List<MediaPlanDetail__c>();
        String IOGId = '';
      
        for(IO__c ioObj : relatedIOList){

            if (ioObj.Status__c != CommonConstants.IO_STATUS_UNDER_APPROVAL) {
                return 'Status can only be ' + CommonConstants.IO_STATUS_UNDER_APPROVAL + '.';
            }
            if (ioObj.Campaign__r.Cancel__c) {
                return 'Campaign has already been canceled.';
            }
            if (ioObj.MediaPlanDetail__r.Cancel__c) {
                return 'Media Plan Detail has already been canceled.';
            }
            if (! ioObj.Myself__c) {
                List<UserRole> userRoleList = [SELECT Id,DeveloperName FROM UserRole WHERE Id = :UserInfo.getUserRoleId()];
                if (userRoleList.isEmpty() || ( !userRoleList[0].DeveloperName.contains('NEXUS') &&
                                                userRoleList[0].DeveloperName != 'SystemAdmin' &&
                                                userRoleList[0].DeveloperName != 'CEO' &&
                                                userRoleList[0].DeveloperName != 'CFO')) {
                    return 'Only owner and buyer can be used.';
                }
            }

            if (ioObj.MediaPlanDetail__c != null) {
                MediaPlanDetail__c mediaPlanDetail = new MediaPlanDetail__c(
                    Id = ioObj.MediaPlanDetail__c,
                    Status__c = CommonConstants.MEDIA_PLAN_DETAIL_STATUS_VENDOR_CONFIRMED 
                );
                mediaPlanDetailToUpdate.add(mediaPlanDetail);
            }

            User loginUser = [SELECT Id, Name FROM User WHERE Id = :UserInfo.getUserId()];

            ioObj.Status__c = CommonConstants.IO_STATUS_VENDOR_CONFIRMED;
            ioObj.Vendor_Approval__c = CommonConstants.FROM_INTERNAL_USER;
            ioObj.Approval_By_User__c = loginuser.Id;
            ioObj.Approval_Status__c = CommonConstants.APPROVED;
            ioObj.Approval_Date__c = Date.today();

            IOGId = ioObj.IO_Generate__c;
        }

        IO_Generate__c IOG = [SELECT Id, Confirmed__c,Client_Approval_Comment__c, Approval_User__c, Cancel__c, Approval_Date__c, Approval_From__c, Approval_Status__c FROM IO_Generate__c WHERE Id = :IOGId];
        IOG.Confirmed__c = true;
        IOG.Approval_Date__c = date.today();
        IOG.Approval_From__c = 'Interal User';
        IOG.Approval_User__c = UserInfo.getUserId();
        IOG.Approval_Status__c = 'Approved';
        update IOG;

        if (Approval.isLocked(relatedIOList[0].Id)) {
            UpdateStatusWithoutSharingClass.unlockRecords(relatedIOList, 'IO__c');
        }
        UpdateStatusWithoutSharingClass.InternalResponseIOEmailHistory(relatedIOList[0].Id, 'IO__c');

        UpdateStatusWithoutSharingClass.updateMPDByBuyer(mediaPlanDetailToUpdate);

        //UPDATE mediaPlanDetailToUpdate;
        UPDATE relatedIOList;

        //unlock
        //Approval.UnLockResult[] lrList = Approval.Unlock(relatedIOList, false);

        // if (IOFinishController.doBillingDetail(relatedIOList)){
        //     return 'SUCCESS';
        // }
        // return 'FAIL';
        return 'SUCCESS';
    }

    //Multi IO Vendor Rejected
    @AuraEnabled
    public static String multiRejected(List<IO__c> relatedIOList) {
        String IOGId = '';
        for(IO__c ioObj : relatedIOList){

            if (ioObj.Status__c != CommonConstants.IO_STATUS_UNDER_APPROVAL) {
                return 'Status can only be ' + CommonConstants.IO_STATUS_UNDER_APPROVAL + '.';
            }
            if (ioObj.Campaign__r.Cancel__c) {
                return 'Campaign has already been canceled.';
            }
            if (ioObj.MediaPlanDetail__r.Cancel__c) {
                return 'Media Plan Detail has already been canceled.';
            }
            if (! ioObj.Myself__c) {
                List<UserRole> userRoleList = [SELECT Id,DeveloperName FROM UserRole WHERE Id = :UserInfo.getUserRoleId()];
                if (userRoleList.isEmpty() || (!userRoleList[0].DeveloperName.contains('NEXUS') &&
                                                userRoleList[0].DeveloperName != 'SystemAdmin' &&
                                                userRoleList[0].DeveloperName != 'CEO' &&
                                                userRoleList[0].DeveloperName != 'CFO')) {
                    return 'Only owner and buyer can be used.';
                }
            }

            ioObj.Status__c = CommonConstants.IO_STATUS_DRAFT;
            ioObj.Approval_Status__c = CommonConstants.REJECTED;
            ioObj.Vendor_Approval__c = CommonConstants.FROM_INTERNAL_USER;
            ioObj.Approval_By_User__c = UserInfo.getUserId();
            ioObj.Approval_Date__c = Date.today();

            IOGId = ioObj.IO_Generate__c;
        }

        IO_Generate__c IOG = [SELECT Id, Confirmed__c,Client_Approval_Comment__c, Approval_User__c, Cancel__c, Approval_Date__c, Approval_From__c, Approval_Status__c FROM IO_Generate__c WHERE Id = :IOGId];
        IOG.Cancel__c = true;
        IOG.Approval_Date__c = date.today();
        IOG.Approval_From__c = 'Interal User';
        IOG.Approval_User__c = UserInfo.getUserId();
        IOG.Approval_Status__c = 'Rejected';
        update IOG;

        if (Approval.isLocked(relatedIOList[0].Id)) {
            UpdateStatusWithoutSharingClass.unlockRecords(relatedIOList, 'IO__c');
        }
        UpdateStatusWithoutSharingClass.updateIOEmailHistory(relatedIOList[0].Id);

        UPDATE relatedIOList;
        return 'SUCCESS';
    }

    //Multi IO Vendor Confirm
    @AuraEnabled
    public static List<IO__c> getRelatedIOList(Id ioGenerateId){
        List<IO__c> relatedIOList = [
            SELECT
                Id, Name, Status__c, SendDate__c, BookingMonth__c, IO_Generate__c, Approval_Date__c, Approval_Status__c,
                Myself__c, Vendor_Approval__c, Vendor__c, UnapprovedMaster__c, OwnerId, Approval_By_User__c,
                Campaign__r.Cancel__c,   
                Client__r.Name,
                Client__r.Status__c,
                Product__r.Name, 
                MediaPlanDetail__c, 
                MediaPlanDetail__r.Name, 
                MediaPlanDetail__r.Cancel__c,
                MediaPlanDetail__r.Vendor__r.Status__c,
                MediaPlanDetail__r.Vendor__r.Name,
                MediaPlanDetail__r.MediaPlan__r.Media__r.Status__c,
                MediaPlanDetail__r.MediaPlan__r.Media__r.Name,
                MediaPlanDetail__r.MediaPlan__r.Estimate__c,
                MediaPlanDetail__r.MediaPlan__r.Estimate__r.Name
            FROM
                IO__c
            WHERE
                IO_Generate__c =:  ioGenerateId
            ORDER BY Name, SendDate__c

            ];

        return relatedIOList;

    }

}