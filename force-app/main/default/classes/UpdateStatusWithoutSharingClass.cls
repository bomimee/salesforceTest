/**
 * @description       :
 * @author            : Geonsang.Park@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 03-20-2025
 * @last modified by  : geonsang.park@sobetec.com
**/

public without sharing class UpdateStatusWithoutSharingClass {
    public UpdateStatusWithoutSharingClass() {

    }

    public static void estimateNotiFromClient(String recordId, String answer){

        List<Estimate__c> estList = [SELECT Id, Name, PreparedBy__c, PreparedBy__r.Email, Campaign__r.Owner.Email, Campaign__r.OwnerId
                                    FROM Estimate__c
                                    WHERE Id =:recordId];
        List<String> ownerIds = new List<String>();
        for(Estimate__c est : estList){
            ownerIds.add(est.Campaign__r.OwnerId);
        }
        String comments = null;

        if (answer == 'Client Approved') {
            if(!Test.isRunningTest()){
                NotificationManager.sendEmail(estList[0].Campaign__r.Owner.Email, 'Client Approved(Estimate)', recordId, 'Estimate', comments);
                NotificationManager.sendNotification(ownerIds, 'Client_ApprovedEstimate', recordId, 'Estimate', comments);
            }
        }else{
            if(!Test.isRunningTest()){
                NotificationManager.sendEmail(estList[0].Campaign__r.Owner.Email, 'Client Rejected(Estimate)', recordId, 'Estimate', comments);
                NotificationManager.sendNotification(ownerIds, 'Client_RejectedEstimate', recordId, 'Estimate', comments);
            }
        }
    }

    public static void IONotiFromVendor(String recordId, String answer){

        IO__c io = [SELECT IO_Generate__c, MediaPlanDetail__r.Owner.name, MediaPlanDetail__r.Owner.Email, MediaPlanDetail__r.OwnerId
                    FROM IO__c
                    WHERE IO_Generate__c =:recordId LIMIT 1];

        IO_Generate__c IOG = [SELECT Id, OwnerId, Owner.Email
                                    FROM IO_Generate__c
                                    WHERE Id =:recordId];
        List<String> ownerIds = new List<String>();
        ownerIds.add(IOG.OwnerId);
        ownerIds.add(io.MediaPlanDetail__r.OwnerId);
        // for(IO__c io : ioList){
        //     ownerIds.add(io.OwnerId);
        // }
        String comments = null;
        String Emails = '';
        Emails += io.MediaPlanDetail__r.Owner.Email + ',';
        Emails += IOG.Owner.Email;
        if (answer == 'Vendor Approved') {
            if(!Test.isRunningTest()){
                NotificationManager.sendEmail(Emails, 'Vendor Approved(IO)', recordId, 'IO', comments);
                NotificationManager.sendNotification(ownerIds, 'Vendor_ApprovedIO', recordId, 'IO', comments);
            }
        }else{
            if(!Test.isRunningTest()){
                NotificationManager.sendEmail(Emails, 'Vendor Rejected(IO)', recordId, 'IO', comments);
                NotificationManager.sendNotification(ownerIds, 'Vendor_RejectedIO', recordId, 'IO', comments);
            }
        }
    }

    public static void BillingNotiFromClient(String recordId, String answer){
        Billing__c bill = [SELECT Id, OwnerId, Owner.Email
        FROM Billing__c
        WHERE Id =:recordId];
        List<String> ownerIds = new List<String>();
        ownerIds.add(bill.OwnerId);

        String comments = null;

        if (answer == 'Client Approved') {
            if(!Test.isRunningTest()){
                NotificationManager.sendEmail(bill.Owner.Email, 'Client Approved(Billing)', recordId, 'Billing', comments);
                NotificationManager.sendNotification(ownerIds, 'Client_ApprovedBilling', recordId, 'Billing', comments);
            }
        }else{
            if(!Test.isRunningTest()){
                NotificationManager.sendEmail(bill.Owner.Email, 'Client Rejected(Billing)', recordId, 'Billing', comments);
                NotificationManager.sendNotification(ownerIds, 'Client_RejectedBilling', recordId, 'Billing', comments);
            }
        }
    }


    public static Boolean updateOrderStatus(MediaPlanDetail__c planDetailObj, String status){
        Boolean isUpdated = false;

        List<Order__c> orderList = [SELECT Id, Name, Status__c, Buyerincharge__c, Buyerincharge__r.Email, Comments__c FROM Order__c WHERE Id = :planDetailObj.Order__c];
        system.debug('>>>>> orderList ' + orderList[0].Status__c);

        if(orderList[0].Status__c == CommonConstants.ORDER_STATUS_REQUEST_TO_REVISE){
            orderList[0].Status__c = status;
            orderList[0].Comments__c = planDetailObj.Description__c;
            update orderList;

            isUpdated = true;
        }
        return isUpdated;
    }

    public static void reviseConfirmNotification(MediaPlanDetail__c planDetailObj){
        try {
            String comments = '';
            if (planDetailObj.IO__c != null){

                List<IO__c> ioList = [SELECT Id, Name, Status__c, OwnerId, Owner.Email FROM IO__c WHERE Id = :planDetailObj.IO__c];
                List<String> ownerIds = new List<String>();
                for(IO__c ioObj : ioList){
                    ownerIds.add(ioObj.OwnerId);
                }

                if(!Test.isRunningTest()){
                    NotificationManager.sendEmail(ioList[0].Owner.Email, 'Requested IO revised', planDetailObj.IO__c, 'IO', comments);
                    NotificationManager.sendNotification(ownerIds, 'Requested_IO_revised', planDetailObj.IO__c, 'IO', comments);
                }
            } else {
                List<Order__c> orderList = [SELECT Id, Name, Status__c, Buyerincharge__c, Buyerincharge__r.Email FROM Order__c WHERE Id = :planDetailObj.Order__c];
                List<String> buyerIds = new List<String>();
                for(Order__c order : orderList){
                    buyerIds.add(order.Buyerincharge__c);
                }

                if(!Test.isRunningTest()){
                    NotificationManager.sendEmail(orderList[0].Buyerincharge__r.Email, 'Requested Order revised', planDetailObj.Order__c, 'Order', comments);
                    NotificationManager.sendNotification(buyerIds, 'Requested_Order_Revised', planDetailObj.Order__c, 'Order', comments);
                }
            }
        } catch(exception e) {
            system.debug(e.getMessage());
            system.debug(e.getLineNumber());
        }

    }

    public static Boolean updateIOStatus(MediaPlanDetail__c planDetailObj, String status){
        Boolean isUpdated = false;
        List<IO__c> ioList = [SELECT Id, Name, Status__c, OwnerId,Description__c, Owner.Email FROM IO__c WHERE Id = :planDetailObj.IO__c];
        if(ioList[0].Status__c == CommonConstants.IO_STATUS_REQUEST_TO_REVISE){
            ioList[0].Status__c = status;
            ioList[0].Description__c = planDetailObj.Description__c;
            update ioList;

            isUpdated = true;
        }
        return isUpdated;
    }

    public static List<MediaPlanDetail__c> doNewOrder(List<MediaPlanDetail__c> planDetailList, List<String> ownerIds, List<Object> mstInfosForUnapproved, String comments) {
        String notiIds = '';
        System.debug('ownerIds ::: ' + ownerIds);
        System.debug('ownerIds size ::: ' + ownerIds.size());
        if(ownerIds.size() > 0){
            for(String noti : ownerIds){
                if(noti != 'null' && noti != null){
                    notiIds += noti + ',';
                }
            }
            notiIds = notiIds.removeEnd(',');
            System.debug('notiIds ::: ' + notiIds);
        }
        List<User> userEmails = [SELECT Id, Name, Email FROM User WHERE Id IN: ownerIds];
        String buyerEmail = '';
        for(User userBuyer : userEmails) {
            buyerEmail += userBuyer.Email + ',';
        }
        buyerEmail = buyerEmail.removeEnd(',');
        List<String> buyerIds = new List<String>();
        List<Order__c> orderList = createOrderObj(planDetailList, ownerIds[0], notiIds);
        System.debug('orderList : ' + orderList);


        INSERT orderList;
        
        List<Order__c> newOrderList = new List<Order__c>();
        
        for(Order__c orderObj : orderList) {
            if (orderObj.MediaPlanDetail__r.Campaign__r.RecordType.Name != CommonConstants.CAMPAIGN_RECORD_TYPE_FEE){
                if(!orderObj.invisible__c) {
                    if(!Test.isRunningTest()){
                        orderObj.EmailComments__c = comments;
                        orderObj.IsSendEmail__c = true;
                        newOrderList.add(orderObj);
                        // NotificationManager.sendEmail(buyerEmail, 'Order Request', orderObj.Id, 'Order', comments);
                        // NotificationManager.sendNotification(ownerIds, 'Order_To_Buyer', orderObj.Id, 'Order', comments);
                    }
                }
            }
        }
        update newOrderList;

        // update order id from media plan detail
        List<MediaPlanDetail__c> updMediaPlanDetailList = new List<MediaPlanDetail__c>();
        for (MediaPlanDetail__c planDetailObj : planDetailList) {
            Order__c orderObj = new Order__c();
            for (Order__c order : orderList){
                if (order.MediaPlanDetail__c == planDetailObj.Id){
                    orderObj = order;
                    break;
                }
            }
            MediaPlanDetail__c updplanDetailObj = new MediaPlanDetail__c(Id = planDetailObj.Id, Order__c = orderObj.Id);
            updMediaPlanDetailList.add(updplanDetailObj);
        }

        if (updMediaPlanDetailList.size() > 0){
            return updMediaPlanDetailList;
        }
        else{
            return null;
        }
    }

    public static void updateLockedEstimate(List<Estimate__c> estimateList) {
        UPDATE estimateList;
    }

    public static void updatePlanDetailStatus(MediaPlanDetail__c planDetail, String ioId, String status) {
        planDetail.IO__c = ioId;
        planDetail.Status__c = status;
        UPDATE planDetail;
    }

    public static void updatePlanDetailStatus(MediaPlan__c mediaPlan) {
        MediaPlanDetail__c updateDetail = new MediaPlanDetail__c();
        for(MediaPlanDetail__c detailObj : mediaPlan.MediaPlanDetail__r){
            updateDetail.Id = detailObj.Id;
            updateDetail.Status__c = CommonConstants.MEDIA_PLAN_DETAIL_STATUS_REVISING;
        }
        update updateDetail;
    }

    // Create temporary Order Object
    private static List<Order__c> createOrderObj(List<MediaPlanDetail__c> planDetailList, String buyerId, String notiIds) {
        Set<String> feeSet = new Set<String>(System.label.FeeMediaType.split(','));
        List<Order__c> orders = new List<Order__c>();

        for (MediaPlanDetail__c detail : planDetailList){
            Order__c orderObj = new Order__c(MediaPlanDetail__c = detail.Id, Estimate__c = detail.MediaPlan__r.Estimate__c);

            if(orderObj != null){
                if (String.isNotBlank(buyerId)) {
                    orderObj.Buyerincharge__c = buyerId;
                }
                if (String.isNotBlank(detail.Description__c)) {
                    orderObj.Comments__c = detail.Description__c;
                }
                if (String.isNotBlank(notiIds)){
                    orderObj.SendNotificationsIds__c = notiIds;                    
                }
                // Media Type in ('Fee (unrelated to media type)','Fee (unrelated to digital media type)') OR Skip Buying
                if (feeSet.contains(detail.Media_Type__c) || detail.MediaVendorMapping__r.IsSkipBuying__c){
                    orderObj.invisible__c = true;
                }

                orderObj.StartDate__c = detail.Start_Date__c;
                orderObj.EndDate__c = detail.End_Date__c;
                orderObj.Agency__c = detail.Agency__c;
                orders.add(orderObj);
            }
        }
        return orders;
    }

    @AuraEnabled
    public static Estimate__c createEstimateHistory(String estimateId, Boolean isDraft) {
        String strEstimateSql = 'SELECT ' + UTIL_CommonClass.getCustomFieldNames(Estimate__c.sObjectType, null) + ',Id,Name,Campaign__r.Agency__c FROM ' + Estimate__c.sObjectType.getDescribe().getName();
        strEstimateSql += ' WHERE Id = \'' + estimateId + '\'';

        Estimate__c estimateObj = (Estimate__c)Database.query(strEstimateSql);
        EstimateHistory__c estimateHistoryObj = new EstimateHistory__c();
        Map<string,Sobjectfield> fieldMap = EstimateHistory__c.sObjectType.getDescribe().fields.getmap();
        for (String fieldName : fieldMap.keySet()) {
            
            if (fieldName.endsWith('__c') || fieldName == 'name') {
                if(!fieldMap.get(fieldName).getDescribe().isCalculated() ) {
                    if (fieldName == 'Agency__c') {
                    estimateHistoryObj.put(fieldName, estimateObj.Campaign__r.Agency__c);
                    } else if (fieldName == 'Estimate__c') {
                        estimateHistoryObj.put(fieldName, estimateObj.Id);
                    } else {
                        estimateHistoryObj.put(fieldName, estimateObj.get(fieldName));
                    }
                }
            }
        }
        INSERT estimateHistoryObj;

        MediaPlanHistory__c mediaPlanHistoryObj;
        List<MediaPlanHistory__c> mediaPlanHistoryObjList = new  List<MediaPlanHistory__c>();
        Map<string, Sobjectfield> mphfieldMap = MediaPlanHistory__c.sObjectType.getDescribe().fields.getmap();

        List<MediaPlan__c> mediaPlanList = [SELECT Id, Name, CreatedById, MediaType__c, MediaSubtype__c, Media__c, InitGrossCost__c,
                                                    FM_MediaName__c, MediaVendorMapping__c, FM_VendorName__c, StartDate__c, EndDate__c,
                                                    Status__c, Estimate__c, GrossCost__c, MC__c, MediaNet__c, ACType__c, AC__c, AgencyCommission__c,
                                                    CTC__c, Description__c, EstimateHistory__c, Vendor__c, NewMediaType__c, NewMediaTypeId__c
                                            FROM MediaPlan__c
                                            WHERE Estimate__c = :estimateId];

        for (MediaPlan__c mediaPlanObj : mediaPlanList) {
            mediaPlanHistoryObj = new MediaPlanHistory__c();
            for (String fName : mphfieldMap.keySet()) {
                if (fName.endsWith('__c') || fName == 'Name') {
                    if (fName.startsWith('fm_')) continue;

                    if (fName == 'MediaPlan__c' || fName == 'mediaplan__c'){
                        mediaPlanHistoryObj.put(fName, mediaPlanObj.Id);
                        continue;
                    }

                    if (fName == 'EstimateHistory__c'){ // MediaPlan__c Object에 Field있으나 null이기 때문에 예외로 분기하여 처리
                        mediaPlanHistoryObj.put('EstimateHistory__c', estimateHistoryObj.Id);
                        continue;
                    }

                    mediaPlanHistoryObj.put(fName, mediaPlanObj.get(fName));
                }
            }
            mediaPlanHistoryObjList.add(mediaPlanHistoryObj);
        }
        INSERT mediaPlanHistoryObjList;
        if (Approval.isLocked(estimateId)) {
            UpdateStatusWithoutSharingClass.unlockRecords(new List<Estimate__c>{estimateObj}, 'Estimate__c');
        }

        estimateObj.Version__c++;
        if(isDraft){
            estimateObj.Status__c = CommonConstants.ESTIMATE_STATUS_CREATING_PLAN;
            estimateObj.PreparedBy__c = null;
            estimateObj.PreparedDate__c = null;
            estimateObj.ConfirmedByForApproval__c = null;
            estimateObj.ConfirmedBy__c = null;
            estimateObj.ConfirmedDate__c = null;
            estimateObj.ManagerApprovalStatus__c = null;
            estimateObj.Client_Approval__c = null;
            estimateObj.Client_Approval_Date__c = null;
            estimateObj.Client_Approval_By__c = null;
            estimateObj.Myself__c = false;
            estimateObj.Approval_Status__c = null;
            estimateObj.EmailSent__c = false;
            estimateObj.ClientRejectReason__c = null;
            estimateObj.ApprovedComment__c = null;
            estimateObj.EstimateCreatedDate__c = null;
            
        }
        UPDATE estimateObj;

        return estimateObj;
    }

    @AuraEnabled
    public static Map<String, Object> cancelProcess(String recordId, String sObjectName, String comments){
        Savepoint savepoint = Database.setSavepoint();
        Map<String, Object> resultMap = new Map<String, Object>();
        String result = 'SUCCESS';
        String estimateId = '';
        String mediaPlanId = '';
        try {
            if(sObjectName == 'BillingDetail__c') {
                BillingDetail__c billingDetailObj = [SELECT Id, Cancel__c, IO__c, IO__r.Order__c, MediaPlanDetail__c, CancelReason__c
                                                    FROM BillingDetail__c
                                                    WHERE Id =: recordId];
                billingDetailObj.Cancel__c = true;
                billingDetailObj.CancelReason__c = comments;
                UPDATE billingDetailObj;

                IO__c ioObj = [SELECT Id, Cancel__c, CancelReason__c FROM IO__c WHERE Id =: billingDetailObj.IO__c];
                ioObj.Cancel__c = true;
                ioObj.CancelReason__c = comments;
                UPDATE ioObj;


                Order__c orderObj = [SELECT Id, Cancel__c, Buyerincharge__c, Buyerincharge__r.Email, CancelReason__c  FROM Order__c WHERE Id =: billingDetailObj.IO__r.Order__c];
                orderObj.Cancel__c = true;
                orderObj.CancelReason__c = comments;
                UPDATE orderObj;

                MediaPlanDetail__c mpdObj = [SELECT Id, Cancel__c, MediaPlan__r.Estimate__c, Mediaplan__c, OwnerId, Owner.Email, CancelReason__c FROM MediaPlanDetail__c WHERE Id =: billingDetailObj.MediaPlanDetail__c];
                mpdObj.Cancel__c = true;
                mpdObj.CancelReason__c = comments;
                mpdObj.Status__c = CommonConstants.MEDIA_PLAN_DETAIL_STATUS_CANCEL;
                UPDATE mpdObj;

                estimateId = mpdObj.MediaPlan__r.Estimate__c;
                mediaPlanId = mpdObj.Mediaplan__c;
                resultMap.put('data', billingDetailObj);

                List<String> ownerIds = new List<String>();
                ownerIds.add(mpdObj.OwnerId);
                ownerIds.add(orderObj.Buyerincharge__c);

                if(!Test.isRunningTest()){
                    if(orderObj.Buyerincharge__r.Email != mpdObj.Owner.Email){
                        NotificationManager.sendEmail(orderObj.Buyerincharge__r.Email, 'BillingDetail Canceled', recordId, 'BillingDetail', comments);
                        NotificationManager.sendEmail(mpdObj.Owner.Email, 'BillingDetail Canceled', recordId, 'BillingDetail', comments);
                    }else{
                        NotificationManager.sendEmail(orderObj.Buyerincharge__r.Email, 'BillingDetail Canceled', recordId, 'BillingDetail', comments);
                    }
                    NotificationManager.sendNotification(ownerIds, 'BillingDetail_Canceled', recordId, 'BillingDetail', comments);
                }

                Map<String, String>  mergedplanIdMap = new Map<String, String>();
                BillingDetail__c bdObj = [SELECT Id, Cancel__c, CancelReason__c, MediaPlan__c, MediaPlan__r.Id, MediaPlan__r.IsMerged__c FROM BillingDetail__c WHERE Id = :recordId];
                if(bdObj.Cancel__c && bdObj.MediaPlan__r.IsMerged__c){
                    if(!mergedplanIdMap.containsKey(bdObj.MediaPlan__r.Id)){
                        mergedplanIdMap.put(bdObj.MediaPlan__r.Id, bdObj.CancelReason__c);
                    }
                }
                


                UpdateStatusWithoutSharingClass.doAllCancel(mergedplanIdMap,comments);
            } else if(sObjectName == 'IO__c'){
                IO__c ioObj = [SELECT Id, Cancel__c, Order__c, MediaPlanDetail__c, MediaPlanDetail__r.OwnerId, MediaPlanDetail__r.Owner.Email, CancelReason__c  FROM IO__c WHERE Id =: recordId];
                ioObj.Cancel__c = true;
                ioObj.CancelReason__c = comments;
                UPDATE ioObj;

                List<String> ownerIds = new List<String>();
                ownerIds.add(ioObj.MediaPlanDetail__r.OwnerId);

                Order__c orderObj = [SELECT Id, Cancel__c, CancelReason__c FROM Order__c WHERE Id =: ioObj.Order__c];
                orderObj.Cancel__c = true;
                orderObj.CancelReason__c = comments;
                UPDATE orderObj;

                MediaPlanDetail__c mpdObj = [SELECT Id, Cancel__c, MediaPlan__r.Estimate__c, Mediaplan__c, CancelReason__c FROM MediaPlanDetail__c WHERE Id =: ioObj.MediaPlanDetail__c];
                mpdObj.Cancel__c = true;
                mpdObj.CancelReason__c = comments;
                mpdObj.Status__c = CommonConstants.MEDIA_PLAN_DETAIL_STATUS_CANCEL;
                UPDATE mpdObj;

                estimateId = mpdObj.MediaPlan__r.Estimate__c;
                mediaPlanId = mpdObj.Mediaplan__c;
                resultMap.put('data', ioObj);

                if(!Test.isRunningTest()){
                    NotificationManager.sendEmail(ioObj.MediaPlanDetail__r.Owner.Email, 'IO Canceled', recordId, 'IO', comments);
                    NotificationManager.sendNotification(ownerIds, 'IO_Canceled_to_Planner', recordId, 'IO', comments);
                }
            } else if(sObjectName == 'Order__c') {

                List<Order__c> orderList = [SELECT Id, Cancel__c, MediaPlanDetail__c, OwnerId, Owner.name, Owner.Email, Buyerincharge__c, Buyerincharge__r.Email, Reason_for_Revise_OR_Cancel__c, CancelReason__c FROM Order__c WHERE Id =: recordId];
                List<String> ownerIds = new List<String>();
                for(Order__c order : orderList){
                    ownerIds.add(order.OwnerId);
                    ownerIds.add(order.Buyerincharge__c);
                }
                orderList[0].Cancel__c = true;
                orderList[0].CancelReason__c = comments;
                //orderList[0].Reason_for_Revise_OR_Cancel__c = comments;
                UPDATE orderList;

                MediaPlanDetail__c mpdObj = [SELECT Id, Cancel__c, MediaPlan__r.Estimate__c, Mediaplan__c, CancelReason__c FROM MediaPlanDetail__c WHERE Id =: orderList[0].MediaPlanDetail__c];
                mpdObj.Cancel__c = true;
                mpdObj.CancelReason__c = comments;
                mpdObj.Status__c = CommonConstants.MEDIA_PLAN_DETAIL_STATUS_CANCEL;
                UPDATE mpdObj;

                estimateId = mpdObj.MediaPlan__r.Estimate__c;
                mediaPlanId = mpdObj.Mediaplan__c;
                resultMap.put('data', orderList[0]);

                if(!Test.isRunningTest()){
                    if(orderList[0].Owner.Email != orderList[0].Buyerincharge__r.Email){
                        NotificationManager.sendEmail(orderList[0].Owner.Email, 'Order Canceled', recordId, 'Order', comments);
                        NotificationManager.sendEmail(orderList[0].Buyerincharge__r.Email, 'Order Canceled', recordId, 'Order', comments);
                    }else{
                        NotificationManager.sendEmail(orderList[0].Owner.Email, 'Order Canceled', recordId, 'Order', comments);
                    }
                    NotificationManager.sendNotification(ownerIds, 'Order_Canceled_to_Planner', recordId, 'Order', comments);
                }
            }
            UpdateStatusWithoutSharingClass.createEstimateHistory(estimateId, false);
            UpdateStatusWithoutSharingClass.PlanStatusCancel(mediaPlanId);
        } catch(exception e) {
            result = 'ERROR';
            Database.rollback(savepoint);
        }
        resultMap.put('result', result);

        return resultMap;

    }


    @AuraEnabled
    public static void PlanStatusCancel(String mediaPlanId){
        try {
            List<MediaPlanDetail__c> mpdList = [SELECT Id, Status__c, PlanDetailStatus__c, Cancel__c, MediaPlan__c FROM MediaPlanDetail__c WHERE MediaPlan__c = :mediaplanId];
            Boolean isAllCanceled = true;
            for (MediaPlanDetail__c mpd : mpdList){
                if(!mpd.Cancel__c){
                    isAllCanceled = false;
                }
            }
            if(isAllCanceled){
                MediaPlan__c mp = [SELECT Id, Status__c, Estimate__c, Campaign__c, CTC__c FROM MediaPlan__c WHERE Id = :mediaPlanId];
                Campaign__c cam = [SELECT Id, CTC__c FROM Campaign__c WHERE Id = :mp.Campaign__c];
                mp.Status__c = CommonConstants.MEDIA_PLAN_STATUS_CANCEL;
                mp.Estimate__c = null;
                mp.Cancel__c = true;
                update mp;
                cam.CTC__c = (cam.CTC__c - mp.CTC__c);
                update cam;
            }
        } catch (exception e) {
            system.debug('exception : ' + e.getMessage());
        }
    }

    @AuraEnabled
    public static void PlanStatusComplete(String billingId){

        List<BillingDetail__c> bdList = [SELECT Id, MediaPlan__c, MediaPlanDetail__c FROM BillingDetail__c WHERE Billing__c =: billingId];

        Set<String> mediaPlanDetailIds = new Set<String>();
        Set<String> mediaPlanIds = new Set<String>();
        for (BillingDetail__c bd : bdList) {
            mediaPlanDetailIds.add(bd.MediaPlanDetail__c);
            mediaPlanIds.add(bd.MediaPlan__c);
        }

        List<MediaPlanDetail__c> mDetailList = [SELECT Id, Status__c, MediaPlan__c FROM MediaPlanDetail__c WHERE Id IN :mediaPlanDetailIds];

        for (MediaPlanDetail__c mDetail : mDetailList) {
            mDetail.Status__c = CommonConstants.MEDIA_PLAN_DETAIL_STATUS_BILLING_COMPLETED;
        }
        update mDetailList;

        List<MediaPlan__c> mpList = [SELECT Id, Status__c FROM MediaPlan__c WHERE Id IN :mediaplanIds];
        Map<String, MediaPlan__c> mpMap = new Map<String, MediaPlan__c>();
        for(Mediaplan__c mp : mpList) {
            mpMap.put(mp.Id, mp);
        }
        if(mediaplanIds != null){
            List<MediaPlanDetail__c> mpdList = [SELECT Id, Status__c, MediaPlan__c FROM MediaPlanDetail__c WHERE MediaPlan__c IN :mediaplanIds];
            Map<String, List<MediaPlanDetail__c>> mpdMap = new Map<String, List<MediaPlanDetail__c>>();
            for(MediaPlanDetail__c mpd : mpdList) {
                if(mpdMap.get(mpd.MediaPlan__c) == null) {
                    List<MediaPlanDetail__c> mpdListup = new List<MediaPlanDetail__c>();
                    mpdListup.add(mpd);
                    mpdMap.put(mpd.MediaPlan__c, mpdListup);
                } else {
                    List<MediaPlanDetail__c> mpdListup = mpdMap.get(mpd.MediaPlan__c);
                    mpdListup.add(mpd);
                    mpdMap.put(mpd.MediaPlan__c, mpdListup);
                }
            }
            List<MediaPlan__c> statusUpdateList = new List<Mediaplan__c>();
            for(String key : mpdMap.keySet()) {
                List<MediaPlanDetail__c> getMPDList = mpdMap.get(key);
                Boolean isAllCompleted = true;
                for (MediaPlanDetail__c mpd : getMPDList){
                    if(mpd.Status__c != CommonConstants.MEDIA_PLAN_DETAIL_STATUS_BILLING_COMPLETED){
                        isAllCompleted = false;
                    }
                }

                if(isAllCompleted){
                    MediaPlan__c mp = mpMap.get(key);
                    mp.Status__c = 'Completed';
                    statusUpdateList.add(mp);
                    update mp;
                }
            }
            if(statusUpdateList.size() > 0) {
                update statusUpdateList;
            }
        }
    }

    /**
     * Create Media Plan Detail For Fee Campaign
     */
    public static List<MediaPlanDetail__c> newMediaPlanDetailForFee(String estimateId){
        List<MediaPlan__c> mediaPlanList = new List<MediaPlan__c>();

        List<MediaPlan__c> tempMediaPlanList = [SELECT Id, Name, Status__c, Agency__c, NewMediaType__c,
                                                        MediaType__c, Campaign__c, GrossCost__c,
                                                        StartDate__c, EndDate__c,
                                                        Media__c, Vendor__c, MediaVendorMapping__c
                                                FROM MediaPlan__c
                                                WHERE Estimate__c = :estimateId];
        system.debug(tempMediaPlanList);

        Set<String> feeSet = new Set<String>(System.label.FeeMediaType.split(','));
        for(MediaPlan__c plan : tempMediaPlanList){
            if (plan.Status__c == CommonConstants.MEDIA_PLAN_STATUS_IN_PROGRESS && feeSet.contains(plan.NewMediaType__c)){
                mediaPlanList.add(plan);
            }
        }

        List<MediaPlanDetail__c> newMediaPlanDetailList = new List<MediaPlanDetail__c>();
        MediaPlanDetail__c planDetail;
        system.debug(mediaPlanList);
        if (mediaPlanList.size() > 0){
            for (MediaPlan__c plan : mediaPlanList){
                Date planStartDate = plan.StartDate__c;
                Date planEndDate = plan.EndDate__c;
                Integer monthDiff = planStartDate.monthsBetween(planEndDate);
                Integer dayDiff = planStartDate.daysBetween(planEndDate) + 1;
                Decimal sumPlanCost = 0;
                Decimal oneDayAmount = (plan.GrossCost__c/dayDiff).round(System.RoundingMode.HALF_EVEN);
                Integer sortNumber = 1;

                for(Integer m = 0; m < monthDiff + 1; m++ ){
                    planDetail = new MediaPlanDetail__c();
                    planDetail.MediaPlan__c = plan.Id;
                    planDetail.BookingYear__c = planStartDate.year();
                    planDetail.BookingMonth__c = planStartDate.addMonths(m).Month();
                    planDetail.BillingYear__c = planDetail.BookingYear__c;
                    planDetail.BillingMonth__c = planDetail.BookingMonth__c;
                    planDetail.Start_Date__c = planStartDate;
                    planDetail.End_Date__c = planEndDate;
                    planDetail.Media__c = plan.Media__c;
                    planDetail.Vendor__c = plan.Vendor__c;
                    planDetail.MediaVendorMapping__c = plan.MediaVendorMapping__c;
                    // planDetail.Media_Type__c = plan.MediaType__c;
                    planDetail.Campaign__c = plan.Campaign__c;
                    planDetail.Agency__c = plan.Agency__c;

                    // 일할 계산
                    Decimal tempPlanCost = 0;
                    if (m == 0){ // Start Month
                        Integer numberOfDays = Date.daysInMonth(planStartDate.year(), planStartDate.Month());
                        Date lastDayOfMonth = Date.newInstance(planStartDate.year(), planStartDate.Month(), numberOfDays);
                        Integer days = planDetail.Start_Date__c.daysBetween(lastDayOfMonth) + 1;
                        tempPlanCost = days * oneDayAmount;
                    }
                    else if (planEndDate.Month() == planStartDate.addMonths(m).Month()){ // End Month
                        Integer days = planDetail.End_Date__c.day();
                        tempPlanCost = days * oneDayAmount;
                    }else{
                        Date newDate = planStartDate.addMonths(m);
                        Integer numberOfDays = Date.daysInMonth(newDate.year(), newDate.month());
                        tempPlanCost = numberOfDays * oneDayAmount;
                    }
                    planDetail.PlanCost__c = planStartDate.addMonths(m).Month() == planEndDate.Month() ? (plan.GrossCost__c-sumPlanCost) : tempPlanCost;
                    sumPlanCost += tempPlanCost;
                    planDetail.ActualCost__c = planDetail.PlanCost__c;
                    planDetail.SortNumber__c = sortNumber;
                    newMediaPlanDetailList.add(planDetail);
                    sortNumber++;
                }
            }
        }
        INSERT newMediaPlanDetailList;

        List<MediaPlanDetail__c> returnMediaPlanDetailList = [
            SELECT  Id, BookingMonth__c, Agency__c, ActualCost__c, MediaType__c, Media_Type__c,
                    Start_Date__c, End_Date__c, Description__c,
                    MediaPlan__c, MediaPlan__r.Estimate__c, MediaPlan__r.Client__c,
                    Campaign__c, Campaign__r.Product__c, Campaign__r.RecordType.Name,
                    Vendor__c, Vendor__r.Name, Vendor__r.IsSkipBuying__c,
                    MediaVendorMapping__c, MediaVendorMapping__r.IsSkipBuying__c, MediaVendorMapping__r.IsSkipBuyingMedia__c,
                    Order__c
            FROM MediaPlanDetail__c
            WHERE Id IN :newMediaPlanDetailList];

        return returnMediaPlanDetailList;
    }

    /**
     * Create Order For Skip Buying
     */
    public static List<MediaPlanDetail__c> newOrderForDigital(List<MediaPlanDetail__c> planDetailList){
        if (! planDetailList.isEmpty()) {
            List<MediaPlanDetail__c> getPlanDetailList = null;
            Map<Id, List<MediaPlanDetail__c>> detailListMap = new Map<Id, List<MediaPlanDetail__c>>();

            for(MediaPlanDetail__c d : planDetailList){
                if(detailListMap.get(d.MediaPlan__c) != null){
                    getPlanDetailList = detailListMap.get(d.MediaPlan__c);
                }else{
                    getPlanDetailList = new List<MediaPlanDetail__c>();
                }
                getPlanDetailList.add(d);
                detailListMap.put(d.MediaPlan__c, getPlanDetailList);
            }

            // Plan Status__c & ExistsPlanDetail__c update
            List<MediaPlan__c> planList = new List<MediaPlan__c>();
            for(Id key: detailListMap.keySet()){
                List<MediaPlanDetail__c> dList = detailListMap.get(key);

                MediaPlan__c plan = new MediaPlan__c(Id=key);
                plan.Status__c = CommonConstants.MEDIA_PLAN_STATUS_IN_PROGRESS;
                plan.ExistsPlanDetail__c = true;
                planList.add(plan);
            }
            UPDATE planList;

            // Admin User
            // User user = [SELECT id, name FROM User WHERE ProfileId IN (SELECT id FROM profile WHERE Name IN ('System Administrator', '시스템 관리자')) LIMIT 1];
            // RQ-847 Planner로 변경요청
            List<String> userIds = new List<String>{planDetailList[0].OwnerId};
            System.debug('userIds ::: ' + userIds);

            List<MediaPlanDetail__c> updMediaPlanDetailList = UpdateStatusWithoutSharingClass.doNewOrder(planDetailList, userIds, null, null);
            update updMediaPlanDetailList;

            List<MediaPlanDetail__c> returnMediaPlanDetailList = [
                SELECT  Id, BookingMonth__c, BookingYear__c, Agency__c, AgencyCommission__c, ActualCost__c,
                        Media_Type__c, MediaType__c, Start_Date__c, End_Date__c, Description__c,
                        Campaign__c, Campaign__r.Product__c, Campaign__r.RecordType.Name,
                        Order__c, IO__c, MediaPlan__r.IsMerged__c, MediaPlan__r.ExistsPlanDetail__c,
                        MediaPlan__c, MediaPlan__r.Client__c,  MediaPlan__r.Estimate__c,
                        Vendor__c, Vendor__r.Name, Vendor__r.IsSkipBuying__c,
                        MediaVendorMapping__c, MediaVendorMapping__r.IsSkipBuying__c, MediaVendorMapping__r.IsSkipBuyingMedia__c, OwnerId
                FROM MediaPlanDetail__c
                WHERE Id IN :updMediaPlanDetailList];
            System.debug('where is order?? :: ' + returnMediaPlanDetailList[0].Order__c);            
            return returnMediaPlanDetailList;
        }
        return null;
    }

    /**
     * create IO For Digital Media Type
     */
    @AuraEnabled
    public static void createDigitalIO(List<MediaPlanDetail__c> mediaPlanDetailList) {
        if (mediaPlanDetailList.size() == 0) {
            return;
        }

        // Admin User
        User loginUser = [SELECT id, name FROM User WHERE ProfileId IN (SELECT id FROM profile WHERE Name IN ('System Administrator', '시스템 관리자')) LIMIT 1];
        // IO Record Type 'All'
        List<RecordType> rTypeList = [SELECT Id, Name FROM RecordType WHERE SobjectType = 'IO__c'];

        Set<String> feeSet = new Set<String>(System.label.FeeMediaType.split(','));
        List<IO__c> ioList = new List<IO__c>();
        List<Order__c> orderList = new List<Order__c>();
        for(MediaPlanDetail__c detail : mediaPlanDetailList){
            if (detail.IO__c != null) {
                continue;
            }

            String recordTypeId = rTypeList[0].Id;
            for(RecordType rType : rTypeList ){
                if(rType.Name ==  Commons.getIOType(detail.MediaType__c)){
                    recordTypeId = rType.Id;
                    break;
                }
            }

            Decimal vendorNetCount = CommonUtils.nullToZero(detail.ActualCost__c);
            IO__c ioObj = new IO__c (
                Client__c = detail.MediaPlan__r.Client__c,
                MediaPlanDetail__c = detail.Id,
                BookingYear__c = detail.BookingYear__c,
                BookingMonth__c = detail.BookingMonth__c,
                Order__c = detail.Order__c,
                Vendor__c = detail.Vendor__c,
                VendorNetCount__c = vendorNetCount,
                Campaign__c = detail.Campaign__c,
                StartDate__c =  detail.Start_Date__c,
                EndDate__c = detail.End_Date__c,
                Description__c = detail.Description__c,
                RecordTypeId = recordTypeId,
                // OwnerId = loginUser.Id,
                // RQ-847 Planner로 변경요청
                OwnerId = detail.OwnerId,
                Product__c = detail.Campaign__r.Product__c,
                Status__c = CommonConstants.IO_STATUS_VENDOR_CONFIRMED,
                Agency__c = detail.Agency__c
            );

            if (feeSet.contains(detail.Media_Type__c) || detail.MediaVendorMapping__r.IsSkipBuying__c ){
                ioObj.invisible__c = true;
            }

            ioList.add(ioObj);

            orderList.add(new Order__c(Id = detail.Order__c, Status__c = CommonConstants.ORDER_STATUS_IO_CREATED));
        }

        insert ioList;

        List<MediaPlanDetail__c> ioUpdateDetailList = new List<MediaPlanDetail__c>();
        for(IO__c io : ioList){
            MediaPlanDetail__c detail = new MediaPlanDetail__c(
                Id          =   io.MediaPlanDetail__c,
                IO__c       =   io.Id,
                Status__c   =   CommonConstants.MEDIA_PLAN_DETAIL_STATUS_IO_CREATED);
            ioUpdateDetailList.add(detail);
        }

        update ioUpdateDetailList;
        update orderList;
    }

    /**
    * @description
    * @author Geonsang.Park@UserSettingsUnder.SFDoc | 09-17-2023
    * @param planDetailList
    * @return List<MediaPlanDetail__c>
    * create IO For TV And Radio Media Type
    **/
    public static List<MediaPlanDetail__c> newOrderForTVAndRadio(List<MediaPlanDetail__c> planDetailList, String comments)
    {
        if (! planDetailList.isEmpty()) {
            List<MediaPlanDetail__c> getPlanDetailList = null;
            Map<Id, List<MediaPlanDetail__c>> detailListMap = new Map<Id, List<MediaPlanDetail__c>>();

            for(MediaPlanDetail__c d : planDetailList){
                if(detailListMap.get(d.MediaPlan__c) != null){
                    getPlanDetailList = detailListMap.get(d.MediaPlan__c);
                }else{
                    getPlanDetailList = new List<MediaPlanDetail__c>();
                }
                getPlanDetailList.add(d);
                detailListMap.put(d.MediaPlan__c, getPlanDetailList);
            }
            System.debug('getPlanDetailList:::'+getPlanDetailList);
            // Plan Status__c & ExistsPlanDetail__c update
            List<MediaPlan__c> planList = new List<MediaPlan__c>();
            for(Id key: detailListMap.keySet()){
                List<MediaPlanDetail__c> dList = detailListMap.get(key);

                MediaPlan__c plan = new MediaPlan__c(Id=key);
                plan.Status__c = CommonConstants.MEDIA_PLAN_STATUS_IN_PROGRESS;
                plan.ExistsPlanDetail__c = true;
                planList.add(plan);
            }
            System.debug('planList:::'+planList);
            UPDATE planList;

            // Admin User
            // User user = [SELECT id, name FROM User WHERE ProfileId IN (SELECT id FROM profile WHERE Name IN ('System Administrator', '시스템 관리자')) LIMIT 1];
            List<String> userIds = new List<String>{planList[0].OwnerId};

            List<MediaPlanDetail__c> updMediaPlanDetailList = UpdateStatusWithoutSharingClass.doNewOrder(planDetailList, userIds, null, comments);

            update updMediaPlanDetailList;

            List<MediaPlanDetail__c> returnMediaPlanDetailList = [
                SELECT  Id, BookingMonth__c, BookingYear__c, Vendor__c, MediaPlan__r.Estimate__c, IO__c, Agency__c,
                        MediaPlan__c, MediaPlan__r.Client__c, Order__c, ActualCost__c,
                        Campaign__c, Start_Date__c, End_Date__c, Description__c, Campaign__r.Product__c,
                        Media_Type__c, MediaType__c
                FROM MediaPlanDetail__c
                WHERE Id IN :updMediaPlanDetailList];

            return returnMediaPlanDetailList;
        }
        return null;
    }


    /**
    * @description
    * @author Geonsang.Park@UserSettingsUnder.SFDoc | 09-17-2023
    * @param mediaPlanDetailList
    * create IO For TV And Radio Media Type
    **/
    @AuraEnabled
    public static void createTVAndRadioIO(List<MediaPlanDetail__c> mediaPlanDetailList, Id buyerInChargeId) {
        System.debug('create TV And Radio Io');
        System.debug(mediaPlanDetailList.size());
        if (mediaPlanDetailList.size() == 0) {
            return;
        }

        // Admin User
        User loginUser = [SELECT id, name FROM User WHERE ProfileId IN (SELECT id FROM profile WHERE Name IN ('System Administrator', '시스템 관리자')) LIMIT 1];
        // IO Record Type 'TV'
        RecordType rType = [SELECT Id, Name FROM RecordType WHERE SobjectType = 'IO__c' AND Name = 'Standard' LIMIT 1];
        System.debug(mediaPlanDetailList);
        Set<String> feeSet = new Set<String>(System.label.FeeMediaType.split(','));

        List<IO__c> ioList = new List<IO__c>();
        List<Order__c> orderList = new List<Order__c>();
        for(MediaPlanDetail__c detail : mediaPlanDetailList){
            if (detail.IO__c != null) {
                continue;
            }

            Decimal vendorNetCount = CommonUtils.nullToZero(detail.ActualCost__c);
            IO__c ioObj = new IO__c (
                Client__c = detail.MediaPlan__r.Client__c,
                MediaPlanDetail__c = detail.Id,
                BookingYear__c = detail.BookingYear__c,
                BookingMonth__c = detail.BookingMonth__c,
                Order__c = detail.Order__c,
                Vendor__c = detail.Vendor__c,
                VendorNetCount__c = vendorNetCount,
                Campaign__c = detail.Campaign__c,
                StartDate__c =  detail.Start_Date__c,
                EndDate__c = detail.End_Date__c,
                Description__c = detail.Description__c,
                RecordTypeId = rType.Id,
                OwnerId = buyerInChargeId, // 2024-01-10 OwnerId = loginUser.Id,
                Product__c = detail.Campaign__r.Product__c,
                Status__c = CommonConstants.IO_STATUS_VENDOR_CONFIRMED,
                Agency__c = detail.Agency__c
            );

            
            if (detail.Media_Type__c == 'TV' || detail.Media_Type__c =='Radio'){
                ioObj.invisible__c = false; // 2024-03-08 RQ-0624 (true -> false)
            }

            ioList.add(ioObj);

            // 2024-01-04
            orderList.add(new Order__c(Id = detail.Order__c, Status__c = CommonConstants.ORDER_STATUS_IO_CREATED, Buyerincharge__c = buyerInChargeId));
        }

        insert ioList;

        List<MediaPlanDetail__c> ioUpdateDetailList = new List<MediaPlanDetail__c>();
        for(IO__c io : ioList){
            MediaPlanDetail__c detail = new MediaPlanDetail__c(
                Id          =   io.MediaPlanDetail__c,
                IO__c       =   io.Id,
                Status__c   =   CommonConstants.MEDIA_PLAN_DETAIL_STATUS_IO_CREATED);
            ioUpdateDetailList.add(detail);
        }
        
        update ioUpdateDetailList;
        update orderList;
    }

    // 2023-09-11
    @AuraEnabled
    public static Estimate__c createEstimate_MediaPlanHistory(String estimateId) {
        String strEstimateSql = 'SELECT ' + UTIL_CommonClass.getCustomFieldNames(Estimate__c.sObjectType, null) + ',Id,Name,Campaign__r.Agency__c FROM ' + Estimate__c.sObjectType.getDescribe().getName();
        strEstimateSql += ' WHERE Id = \'' + estimateId + '\'';

        Estimate__c estimateObj = (Estimate__c)Database.query(strEstimateSql);
        EstimateHistory__c estimateHistoryObj = new EstimateHistory__c();
        Map<string,Sobjectfield> fieldMap = EstimateHistory__c.sObjectType.getDescribe().fields.getmap();
        for (String fieldName : fieldMap.keySet()) {
            if (fieldName.endsWith('__c') || fieldName == 'name') {
                if(!fieldMap.get(fieldName).getDescribe().isCalculated() ) {
                    if (fieldName == 'Agency__c') {
                    estimateHistoryObj.put(fieldName, estimateObj.Campaign__r.Agency__c);
                    } else if (fieldName == 'Estimate__c') {
                        estimateHistoryObj.put(fieldName, estimateObj.Id);
                    } else {
                        estimateHistoryObj.put(fieldName, estimateObj.get(fieldName));
                    }
                }
            }
        }
        INSERT estimateHistoryObj;

        MediaPlanHistory__c mediaPlanHistoryObj;
        List<MediaPlanHistory__c> mediaPlanHistoryObjList = new  List<MediaPlanHistory__c>();
        Map<string, Sobjectfield> mphfieldMap = MediaPlanHistory__c.sObjectType.getDescribe().fields.getmap();

        // String strPlanSql = 'SELECT ' + UTIL_CommonClass.getCustomFieldNames(MediaPlanHistory__c.sObjectType, new Set<String>{'MediaPlanId__c', 'mediaplanid__c', 'FM_MediaName__c', 'FM_VendorName__c', 'EstimateHistory__c', 'MediaPlan__c', 'mediaplan__c'});
        // strPlanSql += ',Name,CreatedById FROM MediaPlan__c';
        // strPlanSql += ' WHERE Estimate__c = :estimateId';
        // system.debug(strPlanSql);
        // List<MediaPlan__c> mediaPlanList = (List<MediaPlan__c>)Database.query(strPlanSql);

        List<MediaPlan__c> mediaPlanList = [SELECT Id, Name, CreatedById, MediaType__c, MediaSubtype__c, Media__c, InitGrossCost__c,
                                                    FM_MediaName__c, MediaVendorMapping__c, FM_VendorName__c, StartDate__c, EndDate__c,
                                                    Status__c, Estimate__c, GrossCost__c, MC__c, MediaNet__c, ACType__c, AC__c, AgencyCommission__c,
                                                    CTC__c, Description__c, EstimateHistory__c, Vendor__c, NewMediaType__c, NewMediaTypeId__c
                                            FROM MediaPlan__c
                                            WHERE Estimate__c = :estimateId];

        for (MediaPlan__c mediaPlanObj : mediaPlanList) {
            mediaPlanHistoryObj = new MediaPlanHistory__c();
            for (String fName : mphfieldMap.keySet()) {
                if (fName.endsWith('__c') || fName == 'Name') {
                    if (fName.startsWith('fm_')) continue;

                    if (fName == 'MediaPlan__c' || fName == 'mediaplan__c'){
                        mediaPlanHistoryObj.put('MediaPlan__c', mediaPlanObj.Id);
                        continue;
                    }

                    if (fName == 'EstimateHistory__c'){ // MediaPlan__c Object에 Field있으나 null이기 때문에 예외로 분기하여 처리
                        mediaPlanHistoryObj.put('EstimateHistory__c', estimateHistoryObj.Id);
                        continue;
                    }

                    mediaPlanHistoryObj.put(fName, mediaPlanObj.get(fName));
                }
            }
            mediaPlanHistoryObjList.add(mediaPlanHistoryObj);
        }
        INSERT mediaPlanHistoryObjList;
        return estimateObj;
    }

    @AuraEnabled
    public static Estimate__c upgradeEstimateVersion(String estimateId) {
        // Current Estimate Version From Media Plan
        MediaPlan__c mediaPlanObj = [SELECT Id, Name, Estimate__c, Estimate__r.Name, Estimate__r.Version__c
                                     FROM MediaPlan__c
                                     WHERE Estimate__c = :estimateId LIMIT 1];

        if(Test.isRunningTest()){
            Estimate__c es = UpdateStatusWithoutSharingClass.createEstimateHistory(estimateId,true);
        }
        // last Estimate Version From Estimate History
        EstimateHistory__c estimateHistoryObj = [SELECT Id, Name, Version__c FROM EstimateHistory__c
                                                 WHERE Estimate__c = :estimateId
                                                 ORDER BY Version__c DESC
                                                 LIMIT 1];

        String strEstimateSql = 'SELECT ' + UTIL_CommonClass.getCustomFieldNames(Estimate__c.sObjectType, null) + ',Id,Name,Campaign__r.Agency__c FROM ' + Estimate__c.sObjectType.getDescribe().getName();
        strEstimateSql += ' WHERE Id = \'' + estimateId + '\'';
        Estimate__c estimateObj = (Estimate__c)Database.query(strEstimateSql);

        // upgrade estimate version
        if (mediaPlanObj.Estimate__r.Version__c == estimateHistoryObj.Version__c){
            estimateObj.Version__c++;
            UPDATE estimateObj;
        }
        return estimateObj;
    }

    @AuraEnabled
    public static void unlockRecords(List<Object> objList, String objName) {
        Approval.UnLockResult[] lrList;
        if(objName == 'Estimate__c') {
            List<Estimate__c> estList = (List<Estimate__c>)objList;
            lrList = Approval.Unlock(estList, false);
        } else if(objName == 'IO__c') {
            List<IO__c> ioList = (List<IO__c>)objList;
            lrList = Approval.Unlock(ioList, false);
        } else if(objName == 'Billing__c') {
            List<Billing__c> billingList = (List<Billing__c>)objList;
            lrList = Approval.Unlock(billingList, false);
        }
    }

    @AuraEnabled
    public static String updateIOEmailHistory(String recordId) {
        String result = 'SUCCESS';
        List<String> ids = new List<String>();
        if(recordId.contains(',')) {
            ids = recordId.split(',');
        } else {
            ids.add(recordId);
        }
        List<IO__c> IOList = [SELECT Id, IO_Generate__c FROM IO__c WHERE Id IN :ids];
        Set<String> IOGIds = new Set<String>();
        for(IO__c io : IOList) {
            if(io.IO_Generate__c != null) {
                IOGIds.add(io.IO_Generate__c);
                io.IO_Generate__c = null;
            }
        }
        List<InboundEmailHistory__c> IEHList = new List<InboundEmailHistory__c>();
        List<IO_Generate__c> IOGList = new List<IO_Generate__c>();
        if(IOGIds != null) {
            IEHList = [SELECT Id, IO_Generate__c, HasReceived__c FROM InboundEmailHistory__c WHERE Cancel__c = false AND IO_Generate__c IN :IOGIds];
            for(InboundEmailHistory__c IEH : IEHList) {
                IEH.Cancel__c = true;
            }
            IOGList = [SELECT  Id, Cancel__c FROM IO_Generate__c WHERE Id IN :IOGIds];
            for(IO_Generate__c IOG : IOGList) {
                IOG.Cancel__c = true;
            }
        }

        try {
            if(IEHList.size() > 0) update IEHList;
            if(IOList.size() > 0) update IOList;
            if(IOGList.size() > 0) update IOGList;
        } catch(exception e){
            result = 'Error';
        }
        return result;
    }


    @AuraEnabled
    public static String updateEmailHistory(Id recordId) {
        String result = 'SUCCESS';
        String objName = recordId.getSObjectType().getDescribe().getName();
        String queryCondition = '';
        if(objName == 'Estimate__c') {
            queryCondition = ' AND Estimate__c = \'' + recordId + '\'';
        } else {
            queryCondition = ' AND Billing__c = \'' + recordId + '\'';
        }
        String sqlStr = 'SELECT Id, Billing__c, Estimate__c, IO_Generate__c, Cancel__c FROM InboundEmailHistory__c WHERE Cancel__c = false';
        sqlStr += queryCondition;
        List<InboundEmailHistory__c> IEHList = new List<InboundEmailHistory__c>();
        system.debug(sqlStr);
        IEHList = Database.query(sqlStr);

        //IEHList = [SELECT Id, Estimate__c, Send_Date__c, HasReceived__c FROM InboundEmailHistory__c WHERE Estimate__c = :estimateId];

        if(IEHList != null) {
            for(InboundEmailHistory__c IEH : IEHList) {
                IEH.Cancel__c = true;
            }
        }
        try {
            if(IEHList.size() > 0) update IEHList;
        } catch(exception e){
            result = 'Error';
        }

        return result;
    }

    @AuraEnabled
    public static String InternalResponseIOEmailHistory(String recordId, String objName) {
        String result = 'SUCCESS';


        List<InboundEmailHistory__c> updateIEHList = new List<InboundEmailHistory__c>();
        if(objName == 'Estimate__c') {
            List<InboundEmailHistory__c> IEH = [SELECT Id, Estimate__c, Send_Date__c, HasReceived__c, Cancel__c, Internal_Response__c FROM InboundEmailHistory__c WHERE Estimate__c = :recordId AND Cancel__c = false];
            if(IEH.size() > 0) {
                IEH[0].Internal_Response__c = true;
                IEH[0].HasReceived__c = true;
                updateIEHList.add(IEH[0]);
            }
        } else if(objName == 'IO__c') {
            List<IO__c> IOList = [SELECT Id, IO_Generate__c FROM IO__c WHERE Id = :recordId];
            List<InboundEmailHistory__c> IEH = [SELECT Id, IO_Generate__c, HasReceived__c, Internal_Response__c FROM InboundEmailHistory__c WHERE Cancel__c = false AND IO_Generate__c = :IOList[0].IO_Generate__c AND Cancel__c = false LIMIT 1];
            if(IEH.size() > 0) {
                IEH[0].Internal_Response__c = true;
                IEH[0].HasReceived__c = true;
                updateIEHList.add(IEH[0]);
            }
        } else if(objName == 'Billing__c') {
            List<InboundEmailHistory__c> IEH = [SELECT Id, Estimate__c, Send_Date__c, HasReceived__c, Cancel__c, Internal_Response__c FROM InboundEmailHistory__c WHERE Billing__c = :recordId AND Cancel__c = false];
            if(IEH.size() > 0) {
                IEH[0].Internal_Response__c = true;
                IEH[0].HasReceived__c = true;
                updateIEHList.add(IEH[0]);
            }

        }

        try {
            if(updateIEHList.size() > 0) update updateIEHList;
        } catch(exception e){
            result = 'Error';
        }

        return result;
    }

    @AuraEnabled
    public static void updateMPDByBuyer(List<MediaPlanDetail__c> MPDList) {
        if(MPDList != null) {
            update MPDList;
        }
    }


    // 2023-09-26 이주현 - (TV, Radio) Buyer가 Media Plan & Detail 수정해야하므로
    // List<String> ownerIds 파라미터 삭제 (필요없음)
    public static Campaign__c newMediaPlanDetailForExcelUpload(String campaignId, String strMediaPlanList, String commentDetail, String orderId){
        Map<String, MediaVendorMapping__c> kobacoData = Commons.getKOBACOMediaVendorMapping();
        List<MediaPlanWrapper.MediaPlanForOrderWrapper> mediaPlanList = new List<MediaPlanWrapper.MediaPlanForOrderWrapper>();
        List<MediaPlanDetail__c> newMediaPlanDetailList = new List<MediaPlanDetail__c>();

        if (String.isNotBlank(strMediaPlanList)) {
            mediaPlanList = (List<MediaPlanWrapper.MediaPlanForOrderWrapper>)
            JSON.deserialize(strMediaPlanList, List<MediaPlanWrapper.MediaPlanForOrderWrapper>.class);
        }
        Order__c getMediaPlanDetailId = [
            SELECT Id, MediaPlanDetail__r.Id, Buyerincharge__c
            FROM Order__c
            WHERE Id =: orderId
        ];

        Id MediaPlanDetailId = getMediaPlanDetailId.MediaPlanDetail__r.Id;
        Id buyerInChargeId = getMediaPlanDetailId.Buyerincharge__c;
        MediaPlanDetail__c beforeMediaPlanDetail = [SELECT
                                                            Id, MediaPlan__c, ActualCost__c, PlanCost__c, BillingMonth__c, BillingYear__c,
                                                            BookingMonth__c, BookingYear__c, Start_Date__c, End_Date__c, Description__c,
                                                            MediaPlan__r.Client__c, Order__c, Agency__c, IO__c, MediaPlan__r.Estimate__c,
                                                            Campaign__c,  Campaign__r.Product__c, Media_Type__c, MediaType__c, Vendor__c,
                                                            Media_Comm_Refundable__c
                                                    FROM MediaPlanDetail__c
                                                    WHERE Id =: MediaPlanDetailId
                                                    ];

        List<MediaPlan__c> newMediaPlanList = new List<MediaPlan__c>();
        if (mediaPlanList.size() > 0){
            for (MediaPlanWrapper.MediaPlanForOrderWrapper plan : mediaPlanList){
                MediaPlan__c planObj = new MediaPlan__c(Id=plan.Id, TaxBillingType__c=plan.TaxBillingType);
                Date planStartDate = plan.StartDate;
                Date planEndDate = plan.EndDate;
                newMediaPlanList.add(planObj);

                String format = '{0}-{1}';
                String kobacoKey;
                Integer sortNumber = 1;
                for(MediaPlanWrapper.MediaPlanDetailForOrderWrapper planDetail : plan.planDetailList){
                    planDetail.StartDate = null;
                    planDetail.EndDate  = null;

                    Integer bookingMonth = Integer.valueOf(planDetail.BillingMonth);
                    // Start Date
                    if (planStartDate.month() == bookingMonth){
                        planDetail.StartDate = planStartDate;
                    }else{
                        Integer numberOfDays = Date.daysInMonth(planStartDate.year(), bookingMonth);
                        Date firstDayOfMonth = Date.newInstance(planStartDate.year(), bookingMonth, 1);
                        planDetail.StartDate = firstDayOfMonth;
                    }
                    // End Date
                    if (planEndDate.month() == bookingMonth){
                        planDetail.EndDate = planEndDate;
                    }else{
                        Integer numberOfDays = Date.daysInMonth(planStartDate.year(), bookingMonth);
                        Date lastDayOfMonth = Date.newInstance(planStartDate.year(), bookingMonth, numberOfDays);
                        planDetail.EndDate = lastDayOfMonth;
                    }
                    if(beforeMediaPlanDetail.Vendor__c == planDetail.Vendor ){
                        beforeMediaPlanDetail.MediaPlan__c=planDetail.MediaPlan;
                        beforeMediaPlanDetail.ActualCost__c=planDetail.ActualCost;
                        beforeMediaPlanDetail.PlanCost__c=planDetail.PlanCost;
                        beforeMediaPlanDetail.BillingMonth__c=planDetail.BillingMonth;
                        beforeMediaPlanDetail.BillingYear__c=planDetail.BillingYear;
                        beforeMediaPlanDetail.BookingMonth__c=planDetail.BookingMonth;
                        beforeMediaPlanDetail.BookingYear__c=planDetail.BookingYear;
                        beforeMediaPlanDetail.Start_Date__c=planDetail.StartDate;
                        beforeMediaPlanDetail.End_Date__c=planDetail.EndDate;
                        beforeMediaPlanDetail.Description__c=planDetail.Description;
                        beforeMediaPlanDetail.Vendor__c=planDetail.Vendor;
                        beforeMediaPlanDetail.Media_Type__c=planDetail.MediaType;
                        beforeMediaPlanDetail.Campaign__c=planDetail.Campaign;
                        beforeMediaPlanDetail.AgencyCommission__c = planDetail.ACAmount;
                        beforeMediaPlanDetail.MediaCommission__c  = planDetail.MCAmount;
                        beforeMediaPlanDetail.Media_Comm_Refundable__c = planDetail.MediaCommRefundable;

                        kobacoKey = String.format(format, new List<String>{beforeMediaPlanDetail.Vendor__c, beforeMediaPlanDetail.Media_Type__c});
                        if (kobacoData.containsKey(kobacoKey)) {
                            MediaVendorMapping__c mvMapping = kobacoData.get(kobacoKey);
                            beforeMediaPlanDetail.Media__c  = mvMapping.Media__r.Id;
                            beforeMediaPlanDetail.MediaVendorMapping__c  = mvMapping.Id;
                        }
                    }else{
                        MediaPlanDetail__c detail = new MediaPlanDetail__c( MediaPlan__c        = planDetail.MediaPlan,
                                                                            ActualCost__c       = planDetail.ActualCost,
                                                                            PlanCost__c         = planDetail.PlanCost,
                                                                            BillingMonth__c     = planDetail.BillingMonth,
                                                                            BillingYear__c      = planDetail.BillingYear,
                                                                            BookingMonth__c     = planDetail.BookingMonth,
                                                                            BookingYear__c      = planDetail.BookingYear,
                                                                            Start_Date__c       = planDetail.StartDate,
                                                                            End_Date__c         = planDetail.EndDate,
                                                                            Description__c      = planDetail.Description,
                                                                            Vendor__c           = planDetail.Vendor,
                                                                            Media_Type__c       = planDetail.MediaType,
                                                                            Campaign__c         = planDetail.Campaign,
                                                                            AgencyCommission__c = planDetail.ACAmount,
                                                                            MediaCommission__c  = planDetail.MCAmount,
                                                                            SortNumber__c       = sortNumber,
                                                                            OwnerId             = plan.CreatedById, // 2023-12-22 OwnerId 추가
                                                                            // ActualCostNet__c    = planDetail.ActualCostNet
                                                                            Media_Comm_Refundable__c= planDetail.MediaCommRefundable
                                                                            );

                        kobacoKey = String.format(format, new List<String>{detail.Vendor__c, detail.Media_Type__c});
                        if (kobacoData.containsKey(kobacoKey)) {
                            MediaVendorMapping__c mvMapping = kobacoData.get(kobacoKey);
                            detail.Media__c  = mvMapping.Media__r.Id;
                            detail.MediaVendorMapping__c  = mvMapping.Id;
                        }
                        newMediaPlanDetailList.add(detail);
                        sortNumber++;
                    }
                }
            }
        }
        Savepoint sp = Database.setSavepoint();

        try{
            System.debug('beforeMediaPlanDetail'+beforeMediaPlanDetail);
            System.debug('newMediaPlanDetailList'+newMediaPlanDetailList);
            System.debug('newMediaPlanList'+newMediaPlanList);
            UPDATE beforeMediaPlanDetail;
            INSERT newMediaPlanDetailList;
            UPDATE newMediaPlanList;

            List<MediaPlanDetail__c> tempMediaPlanDetailList = [
                SELECT
                    Id, OwnerId, Name, Media_Type__c, Cancel__c, MediaType__c, Start_Date__c, End_Date__c,
                    Agency__c, PlanCost__c, ActualCost__c, BookingYear__c, BillingMonth__c, BookingMonth__c, SortNumber__c,
                    Description__c, Status__c, PlanDetailStatus__c,
                    MediaPlan__c, MediaPlan__r.Client__c, MediaPlan__r.Estimate__c, MediaPlan__r.Media__c,
                    MediaPlan__r.PlanDetailsLength__c, MediaPlan__r.ExistsPlanDetail__c,
                    Vendor__c, Vendor__r.Name, Vendor__r.IsSkipBuying__c,
                    Order__c, Campaign__c, Campaign__r.Product__c, Media_Comm_Refundable__c,
                    MediaVendorMapping__c, MediaVendorMapping__r.IsSkipBuying__c, MediaVendorMapping__r.IsSkipBuyingMedia__c
                FROM MediaPlanDetail__c
                WHERE
                    Id IN :newMediaPlanDetailList
            ];
            System.debug('tempMediaPlanDetailList:::'+tempMediaPlanDetailList);
            // 2023-09-17 Split For TV And Radio Media Type
            List<MediaPlanDetail__c> insertedMediaPlanDetailListForTVAndRadio = new List<MediaPlanDetail__c>();

            // 2023-09-19 수정
            for(MediaPlanDetail__c planDetail : tempMediaPlanDetailList){
                if(planDetail.MediaType__c == 'TV' || planDetail.MediaType__c == 'Radio'){
                    insertedMediaPlanDetailListForTVAndRadio.add(planDetail);
                }
            }
            System.debug('insertedMediaPlanDetailListForTVAndRadio:::'+insertedMediaPlanDetailListForTVAndRadio);
            if(insertedMediaPlanDetailListForTVAndRadio.size() > 0){
                // Create Order & IO For TV And Radio
                List<MediaPlanDetail__c> orderPlanDetailList = UpdateStatusWithoutSharingClass.newOrderForTVAndRadio(insertedMediaPlanDetailListForTVAndRadio, commentDetail);
                orderPlanDetailList.add(beforeMediaPlanDetail);
                System.debug(orderPlanDetailList);
                UpdateStatusWithoutSharingClass.createTVAndRadioIO(orderPlanDetailList, buyerInChargeId);
            }
            System.debug('insertedMediaPlanDetailListForTVAndRadio:::'+insertedMediaPlanDetailListForTVAndRadio);
            if(insertedMediaPlanDetailListForTVAndRadio.size() == 0 && beforeMediaPlanDetail != null){
                List<MediaPlanDetail__c> orderPlanDetailList = new List<MediaPlanDetail__c>();
                orderPlanDetailList.add(beforeMediaPlanDetail);
                UpdateStatusWithoutSharingClass.createTVAndRadioIO(orderPlanDetailList, buyerInChargeId);
            }
            System.debug('insertedMediaPlanDetailListForTVAndRadio:::'+insertedMediaPlanDetailListForTVAndRadio);
        }catch (MyException ex){
            Database.rollback(sp);
        }
        return new Campaign__c();
    }

    @AuraEnabled
    public static void updatePlanStatusCancel(List<MediaPlanDetail__c> planDetailList){
        List<MediaPlanDetail__c> detailList = [SELECT Id, MediaPlan__c FROM MediaPlanDetail__c WHERE id IN :planDetailList];

        Set<String> mediaPlanIds = new Set<String>();
        for (MediaPlanDetail__c detail : detailList) {
            mediaPlanIds.add(detail.MediaPlan__c);
        }

        List<MediaPlanDetail__c> mDetailList = [SELECT Id, Status__c, MediaPlan__c FROM MediaPlanDetail__c WHERE MediaPlan__c IN :mediaPlanIds];
        for (MediaPlanDetail__c mDetail : mDetailList) {
            if(mDetail.Status__c != CommonConstants.MEDIA_PLAN_DETAIL_STATUS_CANCEL){
                mediaPlanIds.remove(mDetail.MediaPlan__c);
            }
        }

        List<MediaPlan__c> planList = [SELECT Id, Status__c FROM MediaPlan__c WHERE Id IN :mediaPlanIds];
        for(MediaPlan__c plan : planList){
            plan.Status__c = CommonConstants.MEDIA_PLAN_STATUS_CANCEL;
        }

        update planList;
    }

    @AuraEnabled
    public static void doAllCancel(Map<String, String> planIdMap, String comments){
        Set<Id> planIdSet = new Set<Id>();
        for(String mpId : planIdMap.keySet()){
            planIdSet.add(mpId);
        }
        // 다른 Biliing들도 전부 캔슬 처리 2025.09.01 다른 빌링도 캔슬처리 되도록 수정
        List<BillingDetail__c> billingList  = [SELECT Id, Estimate__c,MediaPlanDetail__c, MediaPlanDetail__r.IO__c,MediaPlanDetail__r.Order__c FROM BillingDetail__c WHERE MediaPlan__C IN : planIdSet];
        for(BillingDetail__c billing : billingList) {
            billing.Cancel__c = true;
            billing.CancelReason__c = comments;
        }
        update billingList;

        Map<String, String> planDetailIdMap = new Map<String, String>();
        List<MediaPlanDetail__c> planDetailList = [SELECT Id, Name, MediaPlan__c FROM MediaPlanDetail__c WHERE MediaPlan__c IN :planIdSet];
        for(MediaPlanDetail__c mpd : planDetailList){
            planDetailIdMap.put(mpd.Id, planIdMap.get(mpd.MediaPlan__c));
        }

        List<MediaPlanDetail__c> mediaPlanDetailsToUpdate = new List<MediaPlanDetail__c>();
        List<Order__c> ordersToUpdate = new List<Order__c>();
        List<IO__c> ioToUpdate = new List<IO__c>();

        List<MediaPlanDetail__c> mpDetailList = [SELECT Id, Status__c, Cancel__c, CancelReason__c, MediaPlan__r.Id
                                                FROM MediaPlanDetail__c
                                                WHERE MediaPlan__c IN :planIdSet];
        for(MediaPlanDetail__c mpd : mpDetailList){
            mpd.Cancel__c = true;
            mpd.CancelReason__c = planDetailIdMap.get(mpd.Id);
            mpd.Status__c = CommonConstants.MEDIA_PLAN_DETAIL_STATUS_CANCEL;
            mediaPlanDetailsToUpdate.add(mpd);
        }

        List<Order__c> orderList = [SELECT Id, Status__c, Cancel__c, CancelReason__c, MediaPlanDetail__c
                                    FROM Order__c
                                    WHERE MediaPlanDetail__c IN :planDetailIdMap.keySet()];
        for(Order__c order : orderList){
            order.Cancel__c = true;
            order.CancelReason__c = planDetailIdMap.get(order.MediaPlanDetail__c);
            ordersToUpdate.add(order);
        }

        List<IO__c> ioList = [SELECT Id, Cancel__c, CancelReason__c, MediaPlanDetail__c
                            FROM IO__c
                            WHERE MediaPlanDetail__c IN :planDetailIdMap.keySet()];
        for(IO__c io : ioList){
            io.Cancel__c = true;
            io.CancelReason__c = planDetailIdMap.get(io.MediaPlanDetail__c);
            ioToUpdate.add(io);
        }

        update mediaPlanDetailsToUpdate;
        update ordersToUpdate;
        update ioToUpdate;
    }
    public static void approvalHistoryUpsert(List<ApprovalHistory__c> appHList){

        if (appHList == null || appHList.isEmpty()) return;

        upsert appHList ProcessInstanceId__c;
    }

    // 단건업데이트
    public static void dmlUpdate(String recordId, Map<String,Object> dmlfield) {
        String objectName = Id.valueOf(recordId).getSObjectType().getDescribe().getName();
        Type t = Type.forName(objectName);
        sObject obj = (sObject) t.newInstance();
        obj.put('Id',recordId);
        for(String key :dmlfield.keySet()) {
            obj.put(key, dmlfield.get(key));
        }
        update obj;
    }

    // 단건업데이트
    public static void dmlInsert(String objectType, Map<String,Object> dmlfield) {
        Type t = Type.forName(objectType);
        sObject obj = (sObject) t.newInstance();
        //obj.put('Id',recordId);
        for(String key :dmlfield.keySet()) {
            obj.put(key, dmlfield.get(key));
        }
        insert obj;
    }
    // 여러건
    public static void dmlInsert(List<sObject> objList) {
        insert objList;
    }
    public static List<sObject> dmlUpdate(List<sObject> objList) {
        update objList;
        return objList;
    }

    public static List<sObject> dmlQuery(String query) {
        return database.query(query);
    }

    public static void dmlDelete(String query) {
       delete database.query(query);
    }

    public static Boolean isLocked(String recordId) {
        return Approval.isLocked(recordId);
    }

    public static Boolean unlock(String recordId) {
        return Approval.unlock(recordId).isSuccess();
    }

    public static Database.SaveResult[] ownerChangeUpdate(List<SObject> toUpdate){
        if(!toUpdate.isEmpty()) {
            return Database.update(toUpdate, false);   
        }

        return new Database.SaveResult[]{};
    }

}