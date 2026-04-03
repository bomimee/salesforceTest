public class CreateIOController {

    // @AuraEnabled
    // public static List<MediaPlan__c> getMediaPlanByOrderId(Id orderId) {
    //     // MediaPlanDetail : Order = 1 : 1
    //     MediaPlanDetail__c detail =  [SELECT MediaPlan__c FROM MediaPlanDetail__c WHERE Order__c = :orderId];
    //     String planId = detail.MediaPlan__c;

    //     String strPlanSql = 'SELECT ' + UTIL_CommonClass.getCustomFieldNames(MediaPlan__C.sObjectType, null);
    //     strPlanSql += ', Estimate__r.Name, Media__r.Name, Vendor__r.Name, MediaVendorMapping__r.Name';
    //     strPlanSql += ', Id, Name, RecordTypeId, CreatedDate';
    //     strPlanSql += ' FROM MediaPlan__c ';
    //     strPlanSql += ' WHERE Id = :planId ';
    //     strPlanSql += ' ORDER BY CreatedDate, Name ';
    //     return (List<MediaPlan__c>)Database.query(strPlanSql);
    // }

    @AuraEnabled
    public static MediaPlanDetail__c getMediaPlanDetailWithIO(String orderId) {
        // MediaPlanDetail : Order = 1 : 1
        MediaPlanDetail__c planDetail = [SELECT Id, Name, Order__C, IO__c FROM MediaPlanDetail__c WHERE Order__c = :orderId];
        return planDetail;
    }
    
    @AuraEnabled
    public static IO__c createIO(String strMediaPlanList, String orderId) {
        if (strMediaPlanList == null) {
            return null;
        }
        
        MediaPlanDetail__c planDetail = [SELECT Id, Name, MediaPlan__c, Vendor__c, Start_Date__c, End_Date__c, 
                                                PlanCost__c, ActualCost__c, BookingMonth__c, BillingMonth__c, BookingYear__c, 
                                                Cancel__c, Campaign__c, Description__c, Status__c, Media_Type__c,
                                                IO__c, Order__c, MediaPlan__r.Client__c,  Campaign__r.Product__c
                                        FROM MediaPlanDetail__c WHERE Order__c  = :orderId];

        if (planDetail.IO__c != null) {
            return new IO__c(Vendor__c = planDetail.Vendor__c, Vendor_Billing_No__c = 'The IO has been created');
        }
        Decimal vendorNetCount = CommonUtils.nullToZero(planDetail.ActualCost__c);
        system.debug(vendorNetCount);

        String ioRecordType = Commons.getIOType(planDetail.Media_Type__c);
        RecordType rType = [SELECT Id, Name FROM RecordType WHERE SobjectType = 'IO__c' AND Name = :ioRecordType LIMIT 1];
        User loginUser = [SELECT Id, Name FROM User WHERE Id = :UserInfo.getUserId()];

        IO__c ioObj = new IO__c(
            Client__c = planDetail.MediaPlan__r.Client__c,
            MediaPlanDetail__c = planDetail.Id,
            BookingYear__c = planDetail.BookingYear__c,
            BookingMonth__c = planDetail.BookingMonth__c,
            Order__c = planDetail.Order__c,
            Vendor__c = planDetail.Vendor__c,
            VendorNetCount__c = vendorNetCount,
            Campaign__c = planDetail.Campaign__c,
            StartDate__c =  planDetail.Start_Date__c,
            EndDate__c = planDetail.End_Date__c,
            Description__c = planDetail.Description__c,
            RecordTypeId = rType.Id,
            OwnerId = loginUser.Id,
            Product__c = planDetail.Campaign__r.Product__c
        );

        INSERT ioObj;

        system.debug(ioObj.Id);

        UpdateStatusWithoutSharingClass.updatePlanDetailStatus(planDetail, ioObj.Id, CommonConstants.MEDIA_PLAN_DETAIL_STATUS_IO_CREATED);

        // planDetail.IO__c = ioObj.Id;
        // planDetail.Status__c = CommonConstants.MEDIA_PLAN_DETAIL_STATUS_IO_CREATED;
        // UPDATE planDetail;

        // TODO : Order Status 변경
        Order__c orderObj = [SELECT Id, Status__c FROM Order__c WHERE Id = :orderId];
        orderObj.Status__c = CommonConstants.ORDER_STATUS_IO_CREATED;
        update orderObj;

        IO__c ioInfoObj = [SELECT Id,Name FROM IO__c WHERE Id = :ioObj.Id];
        return ioInfoObj;
        
    }

    @AuraEnabled
    public static List<String> fetchFieldsWithLayout(String sObjName, String layoutName) {
        return Commons.fetchFieldsWithLayout(sObjName, layoutName);
    }

    @AuraEnabled
    public static List<String> getMediaTypeWithNotStandardIO() {
        return Commons.getMediaTypeWithNotStandardIO();
    }

    @AuraEnabled
    public static List<MediaPlanDetail__c> getMediaPlanDetailList(Id orderId){
        List<MediaPlanDetail__c> mediaPlanDetailList = [
            SELECT
            Id, Name, Status__c, BookingYear__c, BookingMonth__c, BillingYear__c, BillingMonth__c,
            PlanCost__c, ActualCost__c, Description__c, Order__c, Order__r.Name, IO__c, IO__r.Name, PleaseConfirm__c,
            MediaPlan__r.Id, MediaPlan__r.Name, MediaPlan__r.MediaType__c, MediaPlan__r.MediaSubtype__c,
            MediaPlan__r.Media__r.Name, MediaPlan__r.Vendor__r.Name, MediaPlan__r.StartDate__c, MediaPlan__r.EndDate__c,
            MediaPlan__r.Status__c, MediaPlan__r.Estimate__c, MediaPlan__r.Estimate__r.Name, MediaPlan__r.GrossCost__c, MediaPlan__r.MC__c,
            MediaPlan__r.MediaNet__c, MediaPlan__r.ACType__c,MediaPlan__r.AgencyCommission__c, MediaPlan__r.AC__c,
            MediaPlan__r.CTC__c, MediaPlan__r.Description__c, MediaPlan__r.period__c, MediaPlan__r.Material__c,
            MediaPlan__r.UnitPrice__c, MediaPlan__r.Quantity__c,
            MediaPlan__r.Position__c, MediaPlan__r.MaterialForm__c, MediaPlan__r.Category__c, MediaPlan__r.Campaign__c, MediaPlan__r.Campaign__r.Name
            FROM
                MediaPlanDetail__c
            WHERE
                Order__c =:  orderId
            ];

        

        return mediaPlanDetailList;
    }

    // @AuraEnabled
    // public static List<MediaPlan__c> getEstimateInfoAndRelsByEstimateId(Id estimateId) {
    //     Estimate__c estimateObj = CampaignEditController.getEstimateInfoAndRelsByEstimateId(estimateId);
    //     List<MediaPlan__c> mediaPlanList = estimateObj.MediaPlan__r;
    //     if (mediaPlanList == null) {
    //         mediaPlanList = new List<MediaPlan__c>();
    //     }
    //     return mediaPlanList;
    // }

    // @AuraEnabled
    // public static List<MediaPlan__c> getMediaPlanInfoAndDetails(String strMediaPlanList,  String orderId) {
    //     return CampaignDetailController.getMediaPlanInfoAndDetails(strMediaPlanList, orderId);
    // }

    // @AuraEnabled
    // public static Estimate__c getEstimateInfo(Id estimateId) {
    //     Estimate__c estimateObj = [SELECT Status__c,Campaign__r.Cancel__c FROM Estimate__c WHERE Id = :estimateId];
    //     system.debug(estimateObj);
    //     return estimateObj;
    // }

    // @AuraEnabled
    // public static List<MediaPlan__c> reviseMediaPlanDetail(String strMediaPlanList, String orderId) {
    //     List<MediaPlan__c> mediaPlanList = CreateIOController.getMediaPlanInfoAndDetails(strMediaPlanList, orderId);

    //     // Assert.areEqual(mediaPlanList.size(), 1, 'The length of Media Plan List is not 1.');
    //     if (mediaPlanList.size() != 1 || mediaPlanList[0].MediaPlanDetail__r.size() != 1){
    //         throw new AuraHandledException('The length of Media Plan (Detail) List is not 1.');
    //     }
    //     else{
    //         MediaPlanDetail__c updateDetail = new MediaPlanDetail__c();
    //         for(MediaPlanDetail__c detailObj : mediaPlanList[0].MediaPlanDetail__r){
    //             updateDetail.Id = detailObj.Id;
    //             updateDetail.Status__c = CommonConstants.MEDIA_PLAN_DETAIL_STATUS_REVISING;
    //         }
    //         //system.debug(updateDetail);
    //         update updateDetail;
            
    //         Order__c updateOrder = new Order__c();
    //         updateOrder.Id = orderId;
    //         updateOrder.Status__c = CommonConstants.ORDER_STATUS_REQUEST_TO_REVISE;
    //         //system.debug(updateOrder);
    //         update updateOrder; 

    //         return CreateIOController.getMediaPlanInfoAndDetails(strMediaPlanList, orderId);
    //     }
    // }
   
    
}