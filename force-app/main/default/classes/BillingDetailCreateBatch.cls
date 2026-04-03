/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 02-12-2025
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   02-27-2024   geonsang.park@sobetec.com   Initial Version
**/
public class BillingDetailCreateBatch implements Database.Batchable<sObject>{ 
    // BillingDetailCreateBatch batch = new BillingDetailCreateBatch();
    // Database.executeBatch(batch);
    List<BillingCreationLog__c> errorList;
    public BillingDetailCreateBatch() {
        errorList = new List<BillingCreationLog__c>();
    }
    public Database.QueryLocator start(Database.BatchableContext BC){
        String query = 'SELECT Id, MediaPlanDetail__c, Status__c, BillingDetailCreated__c FROM IO__c WHERE Status__c = \'Vendor Confirmed\' AND BillingDetailCreated__c = false';
        system.debug(query);
        return Database.getQueryLocator(query);
    }
    
    public void execute(Database.BatchableContext BC, List<IO__c> scope){
        system.debug(scope);
        if(scope.size() > 0) {
            Set<String> ioIdSet = new Set<String>();
            for(IO__c ioObj : scope){
                ioIdSet.add(ioObj.Id);
            }

            List<MediaPlanDetail__c> planDetailList = new List<MediaPlanDetail__c>();

            planDetailList = [SELECT
                                    Id, Name, 
                                    BookingYear__c, BookingMonth__c, 
                                    BillingYear__c, BillingMonth__c, 
                                    PlanCost__c, ActualCost__c, AgencyCommission__c, MediaCommission__c,
                                    Start_Date__c, End_Date__c, Cancel__c, 
                                    Description__c, Status__c, IsLastMonth__c, Media_Comm_Refundable__c,
                                    Campaign__c, 
                                    MediaPlan__c, 
                                    MediaPlan__r.Name, 
                                    MediaPlan__r.Estimate__c,
                                    MediaPlan__r.AC__c,
                                    MediaPlan__r.ACType__c,
                                    MediaPlan__r.AgencyCommission__c,
                                    MediaPlan__r.MC__c,
                                    MediaPlan__r.MediaCommission__c,
                                    MediaPlan__r.StartDate__c, 
                                    MediaPlan__r.EndDate__c,
                                    MediaPlan__r.Agency__c,
                                    MediaPlan__r.MediaType__c,
                                    MediaPlan__r.IsMerged__c,
                                    MediaPlan__r.Row_Order__c,
                                    MediaPlan__r.Description__c,
                                    IO__c, Clientname__c
                                FROM
                                    MediaPlanDetail__c
                                WHERE
                                    IO__c IN :ioIdSet
                                    AND Cancel__c = false
                                    AND MediaPlan__r.Estimate__c != null
                                ORDER BY
                                    CreatedDate, Name
                                ];

            if (planDetailList.size() == 0) {
                system.debug('Media Plan List Size is 0.');
                return;
            } else {
                //updateDetailStatus(scope);
                Billing__c billingForSystem = [SELECT Id, Name FROM Billing__c WHERE BillingForSystem__c = true AND RecordType.DeveloperName = 'Accrual' LIMIT 1];
                List<BillingDetail__c> billingDetailList =  editBillingDetailListForPlan(billingForSystem, planDetailList);

                Set<String> updateIOIds = new Set<String>();
                Set<String> successMPDIds = new Set<String>();
                Database.SaveResult[] results = Database.insert(billingDetailList, false);
                for(integer i = 0; i < results.size(); i ++) {  //for (Database.SaveResult result : results) {
                    Database.SaveResult result = results[i];
                    if (result.isSuccess()) {
                        //Successfully inserted
                        //Handle insertion
                        System.debug('Account Successfully inserted, Account Id is: ' + result.getId());
                        String MPDId = String.valueOf(billingDetailList[i].get('MediaPlanDetail__c'));
                        successMPDIds.add(MPDId);
                        String IOId = String.valueOf(billingDetailList[i].get('IO__c'));
                        updateIOIds.add(IOId);
                    }
                    else {
                        String ErrorMessage = '';
                        for(Database.Error error : result.getErrors()) {
                            ErrorMessage += error.getMessage();
                            System.debug('Error : ' + error.getMessage());
                        }
                        BillingCreationLog__c bcl = new BillingCreationLog__c();
                        bcl.MediaPlan_Detail__c  =  String.valueOf(billingDetailList[i].get('MediaPlanDetail__c'));
                        bcl.Error_Message__c = ErrorMessage;
                        errorList.add(bcl);
                    }
                }
                try {
                    if(successMPDIds.size() > 0) {
                        updateDetailStatus(successMPDIds);
                    }
                    List<IO__c> updateIOList = new List<IO__c>();
                    if(updateIOIds.size() > 0) {
                        for(IO__c io : scope) {
                            if(updateIOIds.contains(io.Id)) {
                                io.BillingDetailCreated__c = true;
                                updateIOList.add(io);
                            }
                        }
                    }
                    if(updateIOList.size() > 0) {
                        update updateIOList;
                    }
                } catch(exception e) {
                    BillingCreationLog__c bcl = new BillingCreationLog__c();
                    bcl.Error_Message__c = e.getMessage();
                    errorList.add(bcl);
                }
            }
        }
    }
    
    public void finish(Database.BatchableContext BC){
        if(errorList.size() > 0) {
            insert errorList;
        }
        if(! Test.isRunningTest()){
            // system.scheduleBatch(new BillingDetailCreateBatch(), 'BillingDetailCreateBatch', 5);
        }
    }

    public static List<BillingDetail__c> editBillingDetailListForPlan(Billing__c billingObj, List<MediaPlanDetail__c> planDetailList){
        List<BillingDetail__c> bililngDetailList = new List<BillingDetail__c>();

        Set<String> mpIds = new Set<String>();
        for (MediaPlanDetail__c planDetailObj : planDetailList){
            if (planDetailObj.MediaPlan__c != null){
                mpIds.add(planDetailObj.MediaPlan__c);
            }
        }

        List<BillingDetail__c> billingDetailList = [SELECT id, name, MediaPlan__c, MediaCommissionForPlan__c, MediaPlan__r.AgencyCommission__c, MediaPlan__r.MediaCommission__c, AgencyCommissionForActual__c, Media_Comm_Refundable__c,
                                                            ClientName__c
                                                    FROM BillingDetail__c
                                                    WHERE MediaPlan__c IN:mpIds];

        Map<String, List<BillingDetail__c>> bdMap = new Map<String, List<BillingDetail__c>>();
        for (BillingDetail__c bd : billingDetailList){
            if (bdMap.get(bd.MediaPlan__c) != null){
                List<BillingDetail__c> bdList = bdMap.get(bd.MediaPlan__c);
                bdList.add(bd);
                bdMap.put(bd.MediaPlan__c, bdList);
            } else{
                List<BillingDetail__c> bdList = new List<BillingDetail__c>();
                bdList.add(bd);
                bdMap.put(bd.MediaPlan__c, bdList);
            }
        }

        for (MediaPlanDetail__c planDetailObj : planDetailList){
            BillingDetail__c billingDetailObj = new BillingDetail__c();
            billingDetailObj.Billing__c = billingObj.Id;
            billingDetailObj.MediaPlan__c = planDetailObj.MediaPlan__c;
            billingDetailObj.MediaPlanDetail__c = planDetailObj.Id;
            billingDetailObj.StartDate__c = planDetailObj.Start_Date__c;
            billingDetailObj.EndDate__c = planDetailObj.End_Date__c;
            billingDetailObj.IO__c = planDetailObj.IO__c;
            billingDetailObj.Agency__c = planDetailObj.MediaPlan__r.Agency__c;
            billingDetailObj.Row_Order__c = planDetailObj.MediaPlan__r.Row_Order__c;
            billingDetailObj.InvoiceDescription__c = planDetailObj.MediaPlan__r.Description__c;
            billingDetailObj.Media_Comm_Refundable__c = planDetailObj.Media_Comm_Refundable__c;
            billingDetailObj.ClientName__c = planDetailObj.ClientName__c;

            
            // Plan Cost For Plan
            billingDetailObj.PlanCost__c = planDetailObj.PlanCost__c;

            // Check - Last Month
            if (planDetailObj.BookingMonth__c == planDetailObj.MediaPlan__r.EndDate__c.month() || planDetailObj.IsLastMonth__c){
                billingDetailObj.IsLastMonth__c = true;
            }

            if (planDetailObj.MediaPlan__r.MediaType__c.contains('Fee')){
                billingDetailObj.MediaCommissionForPlan__c = 0;
            } else{
                Decimal MCAmountForPlan = CommonUtils.nullToZero(planDetailObj.MediaCommission__c);
                billingDetailObj.MediaCommissionForPlan__c = MCAmountForPlan;
            }
            if (billingDetailObj.IsLastMonth__c){
                billingDetailObj = editBillingDetailForPlanForTheEnd(billingDetailObj, bdMap);
            }
            
            

            // plan = actual = billing (for the first)
            billingDetailObj.ActualCost__c = billingDetailObj.PlanCost__c;
            billingDetailObj.MediaCommissionForActual__c = billingDetailObj.MediaCommissionForPlan__c;
            billingDetailObj.AgencyCommissionForActual__c = planDetailObj.AgencyCommission__c;
            // .round(System.RoundingMode.HALF_EVEN);
            billingDetailObj.BillingCost__c = billingDetailObj.ActualCost__c;
            billingDetailObj.MediaCommissionForBilling__c = billingDetailObj.MediaCommissionForActual__c;
            billingDetailObj.AgencyCommissionForBilling__c = billingDetailObj.AgencyCommissionForActual__c;
            // billingDetailObj.AgencyCommission_ForBill__c = billingDetailObj.AgencyCommissionForActual__c;
            
            if(!planDetailObj.MediaPlan__r.IsMerged__c){
                billingDetailObj.New_Actual_Cost__c = billingDetailObj.ActualCost__c;
                billingDetailObj.New_AC_Amount_For_Actual__c = billingDetailObj.AgencyCommissionForActual__c;
                billingDetailObj.New_MC_Amount_For_Actual__c = billingDetailObj.MediaCommissionForActual__c;
            }

            // billing type
            billingDetailObj.BillingType__c = CommonUtils.getBillingType(Integer.valueOf(planDetailObj.BookingYear__c), Integer.valueOf(planDetailObj.BookingMonth__c), Integer.valueOf(planDetailObj.BookingYear__c), Integer.valueOf(planDetailObj.BillingMonth__c));
            bililngDetailList.add(billingDetailObj);
        }

        // 이주현 2024-02-25 (Merged Media Plan )
        List<MediaPlan__c> mpList = [SELECT Id, Name, MediaType__c, Client__c, Product__c, Media_Cost__c, StartDate__c, EndDate__c, Media__c, MediaVendorMapping__c, Vendor__c, MediaNet__c, MediaCommission__c, AgencyCommission__c, GrossCost__c, MC__c, FM_ClientDetail__c, InitGrossCost__c, Campaign__c, Agency__c, Team__c, Estimate__c, Status__c, CTC__c, Category__c, MediaSubtype__c, period__c, Media_Name__c, ClientName__c, NewMediaType__c, IsMerged__c, Media_Comm_Refundable__c
                                    FROM MediaPlan__c
                                     WHERE Id IN :mpIds AND GrossCost__c != null AND IsMerged__c = true];
        System.debug(' >> mpList : ' + mpList);

        if (mpList.size() == 0){
            return bililngDetailList;
        }

        Map<Id, MediaPlan__c> mpMap = new MAp<Id, MediaPlan__c>();
        for (MediaPlan__c mp : mpList){
            if (!mpMap.containsKey(mp.Id)){
                mpMap.put(mp.Id, mp);
            }
        }
        System.debug(' >> mpMap : ' + mpMap);

        List<MediaPlanDetail__c> mpdList = [SELECT Id, Name, SortNumber__c, MediaPlan__c, IO__c, ClientName__c,
                                            PlanCost__c, ActualCost__c, AgencyCommission__c, MediaCommission__c, Media_Comm_Refundable__c
                                         FROM MediaPlanDetail__c
                                         WHERE MediaPlan__c IN:mpIds AND SortNumber__c = 1
                                         ORDER BY SortNumber__c, Start_Date__c, MediaPlan__r.Name];
        System.debug(' >> mpdList : ' + mpdList);
        if (mpdList.size() == 0){
            return bililngDetailList;
        }

        Map<Id, MediaPlanDetail__c> mpdMap = new MAp<Id, MediaPlanDetail__c>();
        for (MediaPlanDetail__c mpd : mpdList){
            if (!mpdMap.containsKey(mpd.MediaPlan__c)){
                mpdMap.put(mpd.MediaPlan__c, mpd);
            }
        }
        System.debug(' >> mpdMap : ' + mpdMap);

        Map<Id, MergedBillingDetailWrapper> mbdMap = new MAp<Id, MergedBillingDetailWrapper>();
        for (BillingDetail__c bd : bililngDetailList){
            if(mpMap.containsKey(bd.MediaPlan__c)){
                MediaPlan__c mpObj = mpMap.get(bd.MediaPlan__c);
                if (mpObj.IsMerged__c){
                    MergedBillingDetailWrapper mbdWrapper;
                    if (!mbdMap.containsKey(bd.MediaPlan__c)){
                        MediaPlanDetail__c mpdObj = mpdMap.get(bd.MediaPlan__c);
                        mbdWrapper = new MergedBillingDetailWrapper();
                        mbdWrapper.MediaPlan = bd.MediaPlan__c;
                        mbdWrapper.MediaPlanDetail = mpdObj.Id;
                        mbdWrapper.StartDate = mpObj.StartDate__c;
                        mbdWrapper.EndDate = mpObj.EndDate__c;
                        mbdWrapper.Agency = mpObj.Agency__c;
                        mbdWrapper.IO = mpdObj.IO__c;
                        mbdWrapper.PlanCost = bd.PlanCost__c;
                        mbdWrapper.ActualCost = bd.ActualCost__c;
                        mbdWrapper.MediaCommissionForPlan = bd.MediaCommissionForPlan__c;
                        mbdWrapper.AgencyCommissionForActual = bd.AgencyCommissionForActual__c;
                        mbdWrapper.MediaCommissionForActual = bd.MediaCommissionForActual__c;
                        mbdWrapper.RowOrder = bd.Row_Order__c;
                        mbdWrapper.InvoiceRemark = bd.InvoiceDescription__c;
                        mbdWrapper.MediaCommRefundable = bd.Media_Comm_Refundable__c;
                        mbdWrapper.ClientName = mpdObj.ClientName__c;
                    } else{
                        mbdWrapper = mbdMap.get(bd.MediaPlan__c);
                        mbdWrapper.PlanCost += bd.PlanCost__c;
                        mbdWrapper.ActualCost += bd.PlanCost__c;
                        mbdWrapper.MediaCommissionForPlan += bd.MediaCommissionForPlan__c;
                        mbdWrapper.AgencyCommissionForActual += bd.AgencyCommissionForActual__c;
                        mbdWrapper.MediaCommissionForActual += bd.MediaCommissionForActual__c;
                        mbdWrapper.MediaCommRefundable += bd.Media_Comm_Refundable__c;
                    }
                    mbdMap.put(bd.MediaPlan__c, mbdWrapper);
                }
            }
        }

        for (Id key : mbdMap.keySet()){
            BillingDetail__c mergedBDObj = new BillingDetail__c();
            MergedBillingDetailWrapper mbdWrapper = mbdMap.get(key);
            mergedBDObj.Billing__c = billingObj.Id;
            mergedBDObj.MediaPlan__c = mbdWrapper.MediaPlan;
            mergedBDObj.MediaPlanDetail__c = mbdWrapper.MediaPlanDetail;
            mergedBDObj.StartDate__c = mbdWrapper.StartDate;
            mergedBDObj.EndDate__c = mbdWrapper.EndDate;
            mergedBDObj.IO__c = mbdWrapper.IO;
            mergedBDObj.ClientName__c = mbdWrapper.ClientName;
            mergedBDObj.Agency__c = mbdWrapper.Agency;
            mergedBDObj.PlanCost__c = mbdWrapper.PlanCost;
            mergedBDObj.MediaCommissionForPlan__c = mbdWrapper.MediaCommissionForPlan;
            mergedBDObj.MediaCommissionForActual__c = mbdWrapper.MediaCommissionForActual;
            mergedBDObj.ActualCost__c = mbdWrapper.ActualCost;
            mergedBDObj.AgencyCommissionForActual__c = mbdWrapper.AgencyCommissionForActual;
            mergedBDObj.BillingCost__c = mbdWrapper.ActualCost;
            mergedBDObj.MediaCommissionForBilling__c = mbdWrapper.MediaCommissionForActual;
            mergedBDObj.AgencyCommissionForBilling__c = mbdWrapper.AgencyCommissionForActual;
            mergedBDObj.BillingType__c = CommonConstants.BILLING_TYPE_BILLING;
            mergedBDObj.IsMerged__c  = true;
            mergedBDObj.New_AC_Amount_For_Actual__c = mbdWrapper.AgencyCommissionForActual;
            mergedBDObj.New_Actual_Cost__c = mbdWrapper.ActualCost;
            mergedBDObj.New_MC_Amount_For_Actual__c = mbdWrapper.MediaCommissionForActual;   
            mergedBDObj.Row_Order__c = mbdWrapper.RowOrder;      
            mergedBDObj.InvoiceDescription__c = mbdWrapper.InvoiceRemark;
            mergedBDObj.Media_Comm_Refundable__c = mbdWrapper.MediaCommRefundable;

            bililngDetailList.add(mergedBDObj);
        }

        return bililngDetailList;
    }

    public static BillingDetail__c editBillingDetailForPlanForTheEnd(BillingDetail__c billingDetailObj, Map<String, List<BillingDetail__c>> bdMap) {
        // get previous plan detail info
        if(bdMap.get(billingDetailObj.MediaPlan__c) != null) {
            List<BillingDetail__c> billingDetailList = bdMap.get(billingDetailObj.MediaPlan__c);
            if (billingDetailList.size() == 0){
                return billingDetailObj;
            }

            Decimal sumOfACForPlan = 0;
            Decimal sumOfMCForPlan = 0;
            Decimal planAC = CommonUtils.nullToZero(billingDetailList[0].MediaPlan__r.AgencyCommission__c);
            Decimal planMC = CommonUtils.nullToZero(billingDetailList[0].MediaPlan__r.MediaCommission__c);
            for(BillingDetail__c detail : billingDetailList){
                sumOfACForPlan += detail.AgencyCommissionForActual__c;
                if (planMC > 0){
                    sumOfMCForPlan += detail.MediaCommissionForPlan__c;
                }
            }

            billingDetailObj.AgencyCommissionForActual__c = planAC - sumOfACForPlan;
            billingDetailObj.MediaCommissionForPlan__c = planMC - sumOfMCForPlan;
            return billingDetailObj;
        } else {
            return billingDetailObj;
        }
    }

    public static void updateDetailStatus(Set<String> planDetailIdSet){
        List<MediaPlanDetail__c> detailList = [SELECT Id, Name, Status__c FROM MediaPlanDetail__c WHERE Id IN :planDetailIdSet];

        for(MediaPlanDetail__c detailObj : detailList){
            detailObj.Status__c = CommonConstants.MEDIA_PLAN_DETAIL_STATUS_EXECUTING;
        }
        
        update detailList;
    }

    public class MergedBillingDetailWrapper{
        @AuraEnabled public String 	    MediaPlan			        {get; set;}
        @AuraEnabled public String 	    MediaPlanDetail				{get; set;}
        @AuraEnabled public Date 	    StartDate					{get; set;}
        @AuraEnabled public Date 	    EndDate					    {get; set;}
        @AuraEnabled public String 	    Agency						{get; set;}
        @AuraEnabled public String 	    IO					        {get; set;}
        @AuraEnabled public String 	    InvoiceRemark				{get; set;}
        @AuraEnabled public String 	    ClientName  				{get; set;}
        @AuraEnabled public Decimal 	PlanCost					{get; set;}
        @AuraEnabled public Decimal 	ActualCost				    {get; set;}
        @AuraEnabled public Decimal 	MediaCommissionForPlan      {get; set;}
        @AuraEnabled public Decimal 	MediaCommissionForActual    {get; set;}
        @AuraEnabled public Decimal 	AgencyCommissionForActual   {get; set;}
        @AuraEnabled public Decimal     MediaCommRefundable         {get; set;}        
        @AuraEnabled public Decimal 	RowOrder                    {get; set;}
        public MergedBillingDetailWrapper (){}
    }
}