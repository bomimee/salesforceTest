/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 11-20-2024
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   11-18-2024   geonsang.park@sobetec.com   Initial Version
**/
public with sharing class ReviseOrderIOController {

    @AuraEnabled
    public static String reviseMediaPlanDetailOrderIO(String mediaPlanId, String estimateId, String targetId, String target, String comments) {
        // insert into Estimate History & Media Plan History
        
        UpdateStatusWithoutSharingClass.createEstimate_MediaPlanHistory(estimateId);
        if(target.equals('Order')){
            ReviseOrderIOController.reviseMediaPlanDetailFromOrder(mediaPlanId, targetId, comments);
        }else{
            ReviseOrderIOController.reviseMediaPlanDetailFromIO(mediaPlanId, targetId, comments);
        }
        return 'SUCCESS';
    }

    @AuraEnabled
    public static List<MediaPlan__c> reviseMediaPlanDetailFromOrder(String mediaPlanId, String orderId, String comments) {
        List<MediaPlan__c> mediaPlanList = [
            SELECT Id, Name, StartDate__c, EndDate__c, Vendor__c, Vendor__r.Name, GrossCost__c, CTC__c,  IsRevising__c, EstimateStatus__c,
                    MediaNet__c,  Estimate__c, Estimate__r.Name, Estimate__r.Status__c, ExistsPlanDetail__c, OwnerId,
                    (
                        SELECT Id, Name, MediaPlan__c, ActualCost__c, Vendor__c,  Vendor__r.Name, Cancel__c, 
                                Description__c, Status__c, PreviousOrderId__c, Campaign__c,  BookingAmount__c, PlanCost__c,
                                PreviousIONo__c, IO__c, Order__c, IO__r.Name, Order__r.Name, CreatedDate,
                                BillingMonth__c, BookingMonth__c, BookingYear__c, BillingYear__c, PleaseConfirm__c
                        FROM MediaPlanDetail__r
                        WHERE Order__c = :orderId  
                        ORDER BY CreatedDate, BookingMonth__c
                    )
            FROM MediaPlan__c
            WHERE Id = :mediaPlanId];

        // Assert.areEqual(mediaPlanList.size(), 1, 'The length of Media Plan List is not 1.');
        if (mediaPlanList.size() != 1 || mediaPlanList[0].MediaPlanDetail__r.size() != 1){
            throw new AuraHandledException('The length of Media Plan (Detail) List is not 1.');
        }
        else{
            UpdateStatusWithoutSharingClass.updatePlanDetailStatus(mediaPlanList[0]);

            Order__c updateOrder = new Order__c();
            updateOrder.Id = orderId;
            updateOrder.Status__c = CommonConstants.ORDER_STATUS_REQUEST_TO_REVISE;
            update updateOrder;

            // Order__c ownerInfo = [SELECT Id, OwnerId, Owner.name, Owner.Email  FROM Order__c WHERE Id = :orderId];
            // String OwnerId = ownerInfo.OwnerId;
            // System.debug('EmailAddress: ' + EmailAddress);

            List<Order__c> ownerList = [SELECT Id, OwnerId, Owner.name, Owner.Email  FROM Order__c WHERE Id = :orderId];
            
            List<String> ownerIds = new List<String>();
            for(Order__c order : ownerList){
                ownerIds.add(order.OwnerId);
            }

            if(!Test.isRunningTest()){
                NotificationManager.sendEmail(ownerList[0].Owner.Email, 'Order Revision Request', orderId, 'Order', comments);
                NotificationManager.sendNotification(ownerIds, 'Order_Revision_Request', orderId, 'Order', comments);
            }
            Revise_History__c rh = new Revise_History__c();
            rh.Media_Plan__c = mediaPlanList[0].Id;
            rh.Media_Plan_Detail__c = mediaPlanList[0].MediaPlanDetail__r[0].Id;
            rh.Order__c = orderId;
            rh.Reviser__c = UserInfo.getUserId();
            rh.Revised_Date__c = DateTime.now();
            rh.Responder__c = mediaPlanList[0].OwnerId;
            insert rh;

            return mediaPlanList;
        }
    }

    @AuraEnabled
    public static List<MediaPlan__c> reviseMediaPlanDetailFromIO(String mediaPlanId, String ioId, String comments) {
        List<MediaPlan__c> mediaPlanList = [
            SELECT Id, Name, StartDate__c, EndDate__c, Vendor__c, Vendor__r.Name, GrossCost__c, CTC__c,  IsRevising__c, EstimateStatus__c, Campaign__r.OwnerId, Campaign__r.Owner.Email,
                    MediaNet__c,  Estimate__c, Estimate__r.Name, Estimate__r.Status__c, ExistsPlanDetail__c, OwnerId,
                    (
                        SELECT Id, Name, MediaPlan__c, ActualCost__c, Vendor__c,  Vendor__r.Name, Cancel__c, 
                                Description__c, Status__c, PreviousOrderId__c, Campaign__c,  BookingAmount__c, PlanCost__c,
                                PreviousIONo__c, IO__c, Order__c, IO__r.Name, Order__r.Name, CreatedDate,
                                BillingMonth__c, BookingMonth__c, BookingYear__c, BillingYear__c, PleaseConfirm__c
                        FROM MediaPlanDetail__r
                        WHERE IO__c = :ioId  
                        ORDER BY CreatedDate, BookingMonth__c
                    )
            FROM MediaPlan__c
            WHERE Id = :mediaPlanId];

        // Assert.areEqual(mediaPlanList.size(), 1, 'The length of Media Plan List is not 1.');
        if (mediaPlanList.size() != 1 || mediaPlanList[0].MediaPlanDetail__r.size() != 1){
            throw new AuraHandledException('The length of Media Plan (Detail) List is not 1.');
        }
        else{
            UpdateStatusWithoutSharingClass.updatePlanDetailStatus(mediaPlanList[0]);
            
            IO__c updateIO = new IO__c();
            updateIO.Id = ioId;
            updateIO.Status__c = CommonConstants.IO_STATUS_REQUEST_TO_REVISE;
            update updateIO; 

            List<String> ownerIds = new List<String>();
            ownerIds.add(mediaPlanList[0].Campaign__r.OwnerId);

            if(!Test.isRunningTest()){
                NotificationManager.sendEmail(mediaPlanList[0].Campaign__r.Owner.Email, 'IO Revision Request', ioId, 'IO', comments);
                NotificationManager.sendNotification(ownerIds, 'IO_Revision_Request', ioId, 'IO', comments);
            }
            Revise_History__c rh = new Revise_History__c();
            rh.Media_Plan__c = mediaPlanList[0].Id;
            rh.Media_Plan_Detail__c = mediaPlanList[0].MediaPlanDetail__r[0].Id;
            rh.IO__c = ioId;
            rh.Reviser__c = UserInfo.getUserId();
            rh.Revised_Date__c = DateTime.now(); 
            rh.Responder__c = mediaPlanList[0].OwnerId;
            insert rh;

            return mediaPlanList;
        }
    }


    @AuraEnabled
    public static List<Order__c> getOrderList(Id orderId){
        List<Order__c> orderList = [
            SELECT
                Id, Name, MediaPlanDetail__r.MediaPlan__c, Estimate__c, Estimate__r.Name
            FROM
                Order__c
            WHERE
                Id =:  orderId
            ];
        return orderList;
    }

}