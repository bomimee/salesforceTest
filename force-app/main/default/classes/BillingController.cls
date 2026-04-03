/**
 * @description       :
 * @author            : deokjun.kim@sobetec.com
 * @group             :
 * @last modified on  : 02-05-2026
 * @last modified by  : JangJunHee
**/
public with sharing class BillingController {
    @AuraEnabled
    public static Boolean getIsEditUnable() {
        return CampaignListController.getIsEditUnable();
    }

    @AuraEnabled
    public static List<String> getAgencyList() {
        List<String> agencyList = Commons.fetchPicklist('Client__c', 'Agency__c');
        for (Integer i = (agencyList.size()-1); i>= 0 ; i--){
            String s = agencyList[i];
            if(s.contains('LATELIER')){
                agencyList.remove(i);
            }
        }
        //agencyList.remove('LATELIER');
        return agencyList;
    }


    // @AuraEnabled
    // public static List<BillingDetail__c> getBillingDetails(Id billingId) {
    //     List<BillingDetail__c> billingDetailList = [
    //         SELECT
    //                 id, name, StartDate__c, EndDate__c, FM_ActualCostNet__c,
    //                 ActualCost__c, BillingCost__c, PlanCost__c,
    //                 Billing__c, Credit_Note_Tax__c, IsMerged__c,
    //                 AgencyCommissionForActual__c, AgencyCommissionForBilling__c,
    //                 MediaCommissionForActual__c, MediaCommissionForBilling__c,
    //                 InvoiceDescription__c, Status__c, IO__c, MediaPlanDetail__r.Agency__c,
    //                 MediaPlanDetail__c, MediaPlanDetail__r.Name, MediaPlanDetail__r.Media_Name_MSA__c,
    //         		ACBillingNumber__c, MCBillingNumber__c, GCBillingNumber__c, BillDescription1__c, BillDescription2__c, BillDescription3__c, BillDescription4__c,
    //                 ACBillingType__c, MCBillingType__c, GCBillingType__c, CreatedDate,
    //                 ACBillingTypeFinal__c, ACBillingNumberFinal__c, MCBillingTypeFinal__c, MCBillingNumberFinal__c, GCBillingTypeFinal__c, GCBillingNumberFinal__c, MediaPlan__r.Billed__c, MediaPlan__r.Name,
    //                 Agency__c, Team__c, BillingType__c, FM_Billed__c, MediaPlan__r.IsMerged__c, Billing__r.Invoice_Date__c, Billing__r.BillingMonth__c,
    //                 Credit_Note__c, Comment__c, MediaPlan__r.AgencyCommission__c, MediaPlan__r.MediaCommission__c, MediaPlan__r.GrossCost__c,
    //                 FM_Vendor__c, Vendor_Name__c, MediaType__c, FM_Media__c, Media_Name__c , FM_Brand__c, Brand_Name__c, PO_Number__c,
    //                 MediaPlan__r.MC__c, MediaPlan__r.AC__c, MediaPlan__r.ACType__c, MediaPlan__r.Description__c,
    //                 Agency_commission_narration__c, Media_cost_narration__c, Billing_CTC__c, IsDigital__c, MediaPlanDetail__r.TaxBillingType__c,
    //                 MediaPlanDetail__r.Vendor__r.Vendor_Code__c, MediaPlanDetail__r.Vendor__r.Name
    //         FROM
    //             BillingDetail__c
    //         WHERE
    //             Billing__c = :billingId
    //         ORDER BY
    //         MediaPlan__r.Name ASC, IsMerged__c DESC, Credit_Note__c, BillingDetail__c.Name DESC, MediaType__c, Media_Name__c DESC, CreatedDate, StartDate__c, Name
    //     ];
    //     return billingDetailList;
    // }

    @AuraEnabled
    public static List<BillingDetail__c> getBillingDetailsSort(Id billingId, String isOrderBy) {
        if(String.isNotBlank(isOrderBy)){
            isOrderBy = isOrderBy.removeEnd(', ');
        }
        String creditFalseStrSql = 'SELECT \n ';
        creditFalseStrSql += 'id, name, StartDate__c, EndDate__c, FM_ActualCostNet__c,ActualCost__c, BillingCost__c, PlanCost__c,Billing__c, Credit_Note_Tax__c, IsMerged__c,Billing__r.RecordType.DeveloperName, \n';
        creditFalseStrSql += '     AgencyCommissionForActual__c,PlanAgencyCommission__c, AgencyCommissionForBilling__c,MediaCommissionForActual__c, MediaCommissionForBilling__c, \n';
        creditFalseStrSql += '     MediaPlanDetail__c, MediaPlanDetail__r.Name, MediaPlanDetail__r.Media_Name_MSA__c, MediaProduct__c, \n';
        creditFalseStrSql += '     ACBillingNumber__c, MCBillingNumber__c, GCBillingNumber__c, BillDescription1__c, BillDescription2__c, BillDescription3__c, BillDescription4__c, \n';
        creditFalseStrSql += '     ACBillingType__c, MCBillingType__c, GCBillingType__c, CreatedDate, Billing__r.BillingClient__r.OverActualCost__c, \n';
        creditFalseStrSql += '     InvoiceDescription__c, Status__c, IO__c, MediaPlanDetail__r.Agency__c, MediaPlan__r.Media_Comm_Refundable__c, Media_Comm_Refundable__c, New_Media_Comm_Refundable__c, \n';
        creditFalseStrSql += '     New_Actual_Cost__c, New_AC_Amount_For_Actual__c, New_MC_Amount_For_Actual__c, ClientName__c, \n';
        creditFalseStrSql += '     ACBillingTypeFinal__c, ACBillingNumberFinal__c, MCBillingTypeFinal__c, MCBillingNumberFinal__c, GCBillingTypeFinal__c, GCBillingNumberFinal__c, MediaPlan__r.Billed__c, MediaPlan__r.Name, \n';
        creditFalseStrSql += '     Agency__c, Team__c, BillingType__c, FM_Billed__c, MediaPlan__r.IsMerged__c, Billing__r.Invoice_Date__c, Billing__r.BillingMonth__c, \n';
        creditFalseStrSql += '     Credit_Note__c, Comment__c, MediaPlan__r.AgencyCommission__c, MediaPlan__r.MediaCommission__c, MediaPlan__r.GrossCost__c, \n';
        creditFalseStrSql += '     FM_Vendor__c, Vendor_Name__c, MediaType__c, FM_Media__c, Media_Name__c , FM_Brand__c, Brand_Name__c, PO_Number__c, \n';
        creditFalseStrSql += '     MediaPlan__r.Media__r.Media_Type__r.ViewType__c, Line_Number__c, PNG_Remark__c, \n';
        creditFalseStrSql += '     MediaPlan__r.MC__c, MediaPlan__r.AC__c, MediaPlan__r.ACType__c, MediaPlan__r.Description__c, MediaPlan__r.MediaSubtype__c, MediaPlan__r.MediaType__c, \n';
        creditFalseStrSql += '     Agency_commission_narration__c, Media_cost_narration__c, Billing_CTC__c, IsDigital__c, MediaPlanDetail__r.TaxBillingType__c, \n';
        creditFalseStrSql += '     MediaPlanDetail__r.Vendor__r.Vendor_Code__c, MediaPlanDetail__r.Vendor__r.Name, Row_Order__c \n';
        creditFalseStrSql += 'FROM \n';
        creditFalseStrSql += '     BillingDetail__c \n';
        creditFalseStrSql += 'WHERE \n';
        creditFalseStrSql += '     Billing__c = :billingId AND \n';
        creditFalseStrSql += 'Credit_Note__c = FALSE \n';
        if(String.isNotBlank(isOrderBy)){
            System.debug('isOrderBy:::' + isOrderBy);
            creditFalseStrSql += 'ORDER BY '+ isOrderBy;
        }else{
            creditFalseStrSql += 'ORDER BY MediaPlan__r.Name ASC, IsMerged__c DESC, Credit_Note__c, BillingDetail__c.Name DESC, MediaType__c, Media_Name__c DESC, CreatedDate, StartDate__c, Name ' ;
        }

        String creditTrueStrSql = 'SELECT \n ';
        creditTrueStrSql += 'id, name, StartDate__c, EndDate__c, FM_ActualCostNet__c,ActualCost__c, BillingCost__c, PlanCost__c,Billing__c, Credit_Note_Tax__c, IsMerged__c,Billing__r.RecordType.DeveloperName, \n';
        creditTrueStrSql += '     AgencyCommissionForActual__c,PlanAgencyCommission__c, AgencyCommissionForBilling__c,MediaCommissionForActual__c, MediaCommissionForBilling__c, \n';
        creditTrueStrSql += '     MediaPlanDetail__c, MediaPlanDetail__r.Name, MediaPlanDetail__r.Media_Name_MSA__c, MediaProduct__c, \n';
        creditTrueStrSql += '     ACBillingNumber__c, MCBillingNumber__c, GCBillingNumber__c, BillDescription1__c, BillDescription2__c, BillDescription3__c, BillDescription4__c, \n';
        creditTrueStrSql += '     ACBillingType__c, MCBillingType__c, GCBillingType__c, CreatedDate, Billing__r.BillingClient__r.OverActualCost__c, \n';
        creditTrueStrSql += '     InvoiceDescription__c, Status__c, IO__c, MediaPlanDetail__r.Agency__c, MediaPlan__r.Media_Comm_Refundable__c, Media_Comm_Refundable__c, New_Media_Comm_Refundable__c, \n';
        creditTrueStrSql += '     New_Actual_Cost__c, New_AC_Amount_For_Actual__c, New_MC_Amount_For_Actual__c, ClientName__c, \n';
        creditTrueStrSql += '     ACBillingTypeFinal__c, ACBillingNumberFinal__c, MCBillingTypeFinal__c, MCBillingNumberFinal__c, GCBillingTypeFinal__c, GCBillingNumberFinal__c, MediaPlan__r.Billed__c, MediaPlan__r.Name, \n';
        creditTrueStrSql += '     Agency__c, Team__c, BillingType__c, FM_Billed__c, MediaPlan__r.IsMerged__c, Billing__r.Invoice_Date__c, Billing__r.BillingMonth__c, \n';
        creditTrueStrSql += '     Credit_Note__c, Comment__c, MediaPlan__r.AgencyCommission__c, MediaPlan__r.MediaCommission__c, MediaPlan__r.GrossCost__c, \n';
        creditTrueStrSql += '     FM_Vendor__c, Vendor_Name__c, MediaType__c, FM_Media__c, Media_Name__c , FM_Brand__c, Brand_Name__c, PO_Number__c, \n';
        creditTrueStrSql += '     MediaPlan__r.Media__r.Media_Type__r.ViewType__c, Line_Number__c, PNG_Remark__c, \n';
        creditTrueStrSql += '     MediaPlan__r.MC__c, MediaPlan__r.AC__c, MediaPlan__r.ACType__c, MediaPlan__r.Description__c, MediaPlan__r.MediaSubtype__c, MediaPlan__r.MediaType__c, \n';
        creditTrueStrSql += '     Agency_commission_narration__c, Media_cost_narration__c, Billing_CTC__c, IsDigital__c, MediaPlanDetail__r.TaxBillingType__c, \n';
        creditTrueStrSql += '     MediaPlanDetail__r.Vendor__r.Vendor_Code__c, MediaPlanDetail__r.Vendor__r.Name, Row_Order__c \n';
        creditTrueStrSql += 'FROM \n';
        creditTrueStrSql += '     BillingDetail__c \n';
        creditTrueStrSql += 'WHERE \n';
        creditTrueStrSql += '     Billing__c = :billingId AND \n';
        creditTrueStrSql += 'Credit_Note__c = TRUE \n';
        if(String.isNotBlank(isOrderBy)){
            System.debug('isOrderBy:::' + isOrderBy);
            creditTrueStrSql += 'ORDER BY '+ isOrderBy;
        }else{
            creditTrueStrSql += 'ORDER BY MediaPlan__r.Name ASC, IsMerged__c DESC, Credit_Note__c, BillingDetail__c.Name DESC, MediaType__c, Media_Name__c DESC, CreatedDate, StartDate__c, Name ' ;
        }

        List<BillingDetail__c> billingDetailCreditFalseList = Database.query(creditFalsestrSql);
        List<BillingDetail__c> billingDetailCreditTrueList = Database.query(creditTrueStrSql);
        System.debug('billingDetailCreditFalseList query:::' + creditFalsestrSql);
        System.debug('billingDetailCreditTrueList query:::' + creditTrueStrSql);
        System.debug('billingDetailCreditFalseList SIZE:::' + billingDetailCreditFalseList.size());
        System.debug('billingDetailCreditTrueList SIZE:::' + billingDetailCreditTrueList.size());


        List<BillingDetail__c> resultSortList = new List<BillingDetail__c>();

        // MediaPlanDetail__r.Name을 기준으로 Billing Detail Map
        Map<String, List<BillingDetail__c>> falseDetailsMap = new Map<String, List<BillingDetail__c>>();
        for (BillingDetail__c falseDetail : billingDetailCreditFalseList) {
            String key = falseDetail.MediaPlanDetail__r.Name;
            if (!falseDetailsMap.containsKey(key)) {falseDetailsMap.put(key, new List<BillingDetail__c>());}
            falseDetailsMap.get(key).add(falseDetail);
        }

        // MediaPlanDetail__r.Name을 기준으로 Credit Note Map
        Map<String, List<BillingDetail__c>> trueDetailsMap = new Map<String, List<BillingDetail__c>>();
        for (BillingDetail__c trueDetail : billingDetailCreditTrueList) {
            String key = trueDetail.MediaPlanDetail__r.Name;
            if (!trueDetailsMap.containsKey(key)) {trueDetailsMap.put(key, new List<BillingDetail__c>());}
            trueDetailsMap.get(key).add(trueDetail);
        }

        // System.debug('falseDetailsMap :::' + JSON.serialize(falseDetailsMap));
        // System.debug('trueDetailsMap :::' + JSON.serialize(trueDetailsMap));
        for (String MediaPlanDetailName : falseDetailsMap.keySet()) {
            List<BillingDetail__c> falseDetail = falseDetailsMap.get(MediaPlanDetailName);
            resultSortList.addAll(falseDetail);

            if (trueDetailsMap.containsKey(MediaPlanDetailName)) {
                List<BillingDetail__c> trueDetail = trueDetailsMap.get(MediaPlanDetailName);
                resultSortList.addAll(trueDetail);
            }
        }

        System.debug('resultSortList:::' + JSON.serialize(resultSortList));
        System.debug('resultSortList SIZE:::' + resultSortList.size());
        return resultSortList;
    }

    @AuraEnabled
    public static Billing__c getBillingAttachement(Id billingId){
        Billing__c billingObj = [
            SELECT
                Id, OwnerId, Name, Agency__c, ApprovalStatus__c, Approval_From__c, ApprovedComment__c, BankInfo__c, BillingClient__c, BillingComment__c, BillingForSystem__c,
                BillingMonth__c, Campaign__c, ClientApprovalStatus__c, ClientName__c, ClientRejectReason__c, Comments__c, ConfirmedBy__c, ConfirmedDate__c, Contact__c, EmailSent__c,
                Estimate__c, Finance_User__c, ForCurrency__c, Invoice_Date__c, Invoice_Title__c, LoginUserRole__c, MediaType__c, Nameplate_Stamp__c, OwnerIsMyself__c, PDF_Logo__c,
                PO_Number__c, PaymentDate__c, PreparedBy__c, PreparedDate__c, Product__c, ReEstimateConfirmed__c, SelectedFields__c, ShowTax__c, Status__c, Team__c, BookingItemForBillingCount__c,
                PeriodFrom__c, PeriodTo__c, TotalAndTaxforForeignCurrency__c, TotalForForeignCurrency__c, Total_AC_Amount__c, Total_Gross_Cost__c, Total_MC_Amount__c, BillTo__c, CampaignId__c,
                Campaign_Owner__c, ConfirmedByName__c, EstimateCampaignName__c, EstimateClientName__c, EstimateDate__c, EstimateName__c, EstimateProductName__c, Go_to_Campaign__c, PONoOfEstiamte__c,
                PaymentDateOfClient__c, PreparedByName__c, ReEstimate__c, RecordTypeName__c, RemainingAmount__c, ShowTaxOfEstimate__c, Owner__c, PageLayout__c, feeSelectedFields__c, Rejected_Date__c,
                InvoiceClientName__c, InvoiceProduct__c, InvoiceAddress__c, Campaign_Type__c, Owner1__c, TaxBillContactEmail1__c, TaxBillContactEmail2__c, TaxBillContactName1__c, TaxBillContactName2__c, Employee__c,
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
                Billing__c
            WHERE
                Id = :billingId
            LIMIT 1
        ];
        return billingObj;
    }

    @AuraEnabled
    public static List<EstimateBean> getMediaPlans(String searchType, String billingMonth, String planStatus,
                                                   String client, String estimate, String campaign, Boolean billedDisplay,
                                                   String media, String mediaVendorMapping, String campaignName, String Agency, String isOrderBy) {
        List<String> planStatusList = new List<String>();
        if (planStatus == 'All') {
            planStatusList = new List<String> {
                CommonConstants.MEDIA_PLAN_STATUS_IN_PROGRESS,
                CommonConstants.MEDIA_PLAN_STATUS_COMPLETED
            };
        } else {
            planStatusList.add(planStatus);
        }
        if(String.isNotBlank(isOrderBy)){isOrderBy = isOrderBy.removeEnd(', ');}
        List<String> planDetailStatusList = new List<String> {
            CommonConstants.MEDIA_PLAN_DETAIL_STATUS_EXECUTING,
            CommonConstants.MEDIA_PLAN_DETAIL_STATUS_EXECUTING_COMPLETED,
            CommonConstants.MEDIA_PLAN_DETAIL_STATUS_BILLING,
            CommonConstants.MEDIA_PLAN_DETAIL_STATUS_BILLING_COMPLETED
        };

        // 검색조건 : media plan start date
        // Date monthFirstDate = null;
        // Date monthLastDate = null;
        // if (String.isNotBlank(strMonth)) {
        //     Date monthDate = Date.valueOf(strMonth);
        //     monthFirstDate = Date.newinstance(monthDate.year(), monthDate.month(), 1);
        //     monthLastDate = Date.newinstance(monthDate.year(), monthDate.month() + 1, 0);
        // }
        Integer month = 0;
        Integer year = 0;
        if (String.isNotBlank(billingMonth)) {
            String billingYearMonth = String.valueOf(billingMonth);
            List<String> billingMonthList = billingYearMonth.split('-');
            year = Integer.valueOf(billingMonthList[0]);
            month = Integer.valueOf(billingMonthList[1]);
            Date monthFirstDate = null;
            Date monthLastDate = null;

            Date monthDate = Date.today();
            monthFirstDate = Date.newinstance(monthDate.year(), monthDate.month(), 2);
            monthLastDate = Date.newinstance(monthDate.year(), monthDate.month() + 1, 0);
            // Date monthDate = Date.valueOf(billingMonth);
            // month = Integer.valueOf(monthDate.month());
            // year = Integer.valueOf(monthDate.year());

            // system.debug('billingMonth : ' + billingMonth);
            // List<String> billingMonthList = billingMonth.split('/');
            // month = Integer.valueOf(billingMonthList[0]);
            // year = Integer.valueOf(billingMonthList[1]);
        }

        if (String.isNotBlank(mediaVendorMapping)) {
            Set<Id> mediaVendorMappingIdSet = new Set<Id>();
            mediaVendorMappingIdSet = selectMediaVendorMappingId(mediaVendorMapping);
        }

        List<Client__c> clientList = (new ExecWithSharing()).getAccessEnableClients();

        String strSql = '\n   SELECT    ';
        strSql += '\n               Id, Name, ';
        strSql += '\n               Estimate__c, Estimate__r.Name, ';
        strSql += '\n               Campaign__c, Campaign__r.Name, Campaign__r.Currency__r.Name, Campaign__r.Cancel__c, Campaign__r.RecordType.Name,RecordType.Name, ';
        strSql += '\n               Campaign__r.Client__c, Campaign__r.ExchangeRate__c, Campaign__r.CTC__c, Campaign__r.OwnerId, Campaign__r.Disposed__c, ';
        strSql += '\n               Description__c, StartDate__c, EndDate__c, ';
        strSql += '\n               Client__c, Client__r.Name, Product__c, Product__r.Name, ';
        strSql += '\n               MediaType__c, MediaSubtype__c, Media__c, Media__r.Name, Media__r.Media_Type__r.ViewType__c,';
        strSql += '\n               MediaVendorMapping__c, MediaVendorMapping__r.MediaVendor__r.Name, ';
        strSql += '\n               Vendor__c, Vendor__r.Name, ';
        strSql += '\n               MediaNet__c, GrossCost__c, MC__c, MediaCommission__c, ACType__c, AC__c, AgencyCommission__c, CTC__c, ';
        strSql += '\n               UnitPrice__c, Quantity__c, Position__c, MaterialForm__c, Material__c, ';
        strSql += '\n               FM_ClientName__c, FM_MediaDetail__c, FM_MediaName__c, Media_Comm_Refundable__c,';
        strSql += '\n               FM_ClientDetail__c, FM_VendorDetail__c, FM_VendorName__c, Agency__c, Team__c, Status__c, ';
        strSql += '\n               Cancel__c, Billed__c, EstimateHistory__c, IsChecked__c, IsMerged__c,IsApproval__c,OrderRequestCan__c,  ';
        strSql += '\n               (';
        strSql += '\n                   SELECT   ';
        strSql += '\n                       Id, Name, StartDate__c, EndDate__c, Status__c, LineCheck__c, IO__c, BillingMonth__c, BillingYear__c, ';
        strSql += '\n                       ActualCost__c, PlanCost__c, BillingCost__c, BillingType__c, Credit_Note_Tax__c, ';
        strSql += '\n                       AgencyCommissionForBilling__c,PlanAgencyCommission__c, AgencyCommissionForActual__c, IsMerged__c, ';
        strSql += '\n                       MediaCommissionForPlan__c, MediaCommissionForActual__c, MediaCommissionForBilling__c, ';
        strSql += '\n                       Estimate__c, MediaType__c, Comment__c, InvoiceDescription__c, ItemForInvoiceDescription__c, ';
        strSql += '\n                       Cancel__c, AdeptSent__c, ExecutingSent__c, Billing__c, Billing__r.Name,  MediaPlan__r.Name, MediaPlan__r.Client__r.OverActualCost__c, ';
        strSql += '\n                       MediaPlan__c, MediaPlan__r.Campaign__c, MediaPlan__r.ACType__c, MediaPlan__r.AC__c, MediaPlan__r.Client__c, ';
        strSql += '\n                       MediaPlan__r.Estimate__r.Campaign__r.ExchangeRate__c, MediaPlan__r.Campaign__r.RecordType.Name, MediaPlan__r.IsMerged__c, ';
        strSql += '\n                       MediaPlan__r.GrossCost__c, MediaPlan__r.AgencyCommission__c, MediaPlan__r.MediaCommission__c, MediaPlan__r.Billed__c, MediaPlan__r.Description__c, ';
        strSql += '\n                       MediaPlanDetail__r.Id, MediaPlanDetail__r.Name, MediaPlanDetail__r.Cancel__c, Credit_Note__c,';
        strSql += '\n                       MediaPlanDetail__r.Vendor__r.Name, New_Actual_Cost__c, New_AC_Amount_For_Actual__c, New_MC_Amount_For_Actual__c, ';
        strSql += '\n                       MediaPlanDetail__r.Description__c, MediaPlanDetail__r.Status__c, MediaProduct__c, ';
        strSql += '\n                       MediaPlanDetail__r.BookingAmount__c, MediaPlanDetail__r.ActualCost__c, Media_Comm_Refundable__c, New_Media_Comm_Refundable__c, ';
        strSql += '\n                       MediaPlanDetail__r.BillingYear__c, MediaPlanDetail__r.BookingYear__c,  ';
        strSql += '\n                       MediaPlanDetail__r.BillingMonth__c, MediaPlanDetail__r.BookingMonth__c,  FM_Billed__c, ';
        strSql += '\n                       MediaPlanDetail__r.Start_Date__c, MediaPlanDetail__r.End_Date__c, Agency__c, Team__c,  FM_ActualCostNet__c, ';
        strSql += '\n                       MediaPlan__r.Agency__c, MediaPlan__r.Team__c, MediaPlan__r.ClientName__c, MediaPlan__r.Product__c,IsDigital__c,Billing__r.RecordType.DeveloperName       ';
        strSql += '\n                   FROM BillingDetails__r ';
        strSql += '\n                   WHERE mediaplandetail__r.Status__c IN :planDetailStatusList';
        if (String.isNotBlank(billingMonth)) {
                                strSql += '\n    AND MediaPlanDetail__r.BillingMonth__c = ' + month;
                                strSql += '\n    AND MediaPlanDetail__r.BillingYear__c = '  + year;
        }
        strSql += '\n                   ORDER BY IsMerged__c DESC, Credit_Note__c, MediaPlanDetail__r.BookingYear__c, MediaPlanDetail__r.BookingMonth__c, CreatedDate, Name ';
        strSql += '\n               )';
        strSql += '\n   FROM  ';
        strSql += '\n   MediaPlan__c ';
        strSql += getQueryCondition(planStatusList, searchType, client, estimate, campaign, billedDisplay, media, mediaVendorMapping, campaignName, Agency);
        if(String.isNotBlank(isOrderBy)){
            strSql += '\n ORDER BY ' + isOrderBy;
        }else{
            strSql += '\n ORDER BY Campaign__c, CreatedDate, Name ';
        }
        strSql += '\n LIMIT 50000';

        List<MediaPlan__c> mediaPlanList = Database.query(strSql);
        system.debug(strSql);
        System.debug('mediaPlanList::: line 167 : '+ mediaPlanList);
        return createBillingList(mediaPlanList);
    }


    @AuraEnabled
    public static List<fileInfoList> getIOFiles(List<BillingDetail__c> billingDetails){


        List<fileInfoList> fInfoList = new List<fileInfoList>();
        Set<String> bdIds = new Set<String>();
        if(billingDetails.size() > 0) {
            for(BillingDetail__c bd : billingDetails) {
                if(bd.IO__c != null) {
                    bdIds.add(bd.IO__c);
                }
            }
            Map<String, List<ContentDocumentLink>> cdlMap = new Map<String, List<ContentDocumentLink>>();
            List<ContentDocumentLink> cdAlllList = [SELECT ContentDocumentId, LinkedEntityId FROM ContentDocumentLink WHERE LinkedEntityId IN :bdIds];
            Set<String> documentIds = new Set<String>();
            for(ContentDocumentLink cdl : cdAlllList) {
                documentIds.add(cdl.contentDocumentId);
                if(cdlMap.get(cdl.LinkedEntityId) != null) {
                    List<ContentDocumentLink> getCdlList = cdlMap.get(cdl.LinkedEntityId);
                    getCdlList.add(cdl);
                    cdlMap.put(cdl.LinkedEntityId, getCdlList);
                } else {
                    List<ContentDocumentLink> setCdlList = new List<ContentDocumentLink>();
                    setCdlList.add(cdl);
                    cdlMap.put(cdl.LinkedEntityId, setCdlList);
                }
            }

            List<ContentVersion> cvLists = new List<ContentVersion>();
            // 2024-01-10
            // cvLists = [ SELECT id, Title, ContentSize, ContentDocumentId, FileExtension, CreatedDate
            //             FROM ContentVersion
            //             WHERE ContentDocumentId IN :documentIds AND Trading_statement__c = TRUE
            //         ];
            cvLists = [ SELECT id, Title, ContentSize, ContentDocumentId, FileExtension, CreatedDate
            FROM ContentVersion
            WHERE ContentDocumentId IN :documentIds];
            Map<String, ContentVersion> getDocs = new Map<String, ContentVersion>();
            if(cvLists != null) {
                for(ContentVersion cv : cvLists) {
                    getDocs.put(cv.ContentDocumentId, cv);
                }
            }
            Map<String, List<ContentVersion>> finalCV = new Map<String, List<ContentVersion>>();
            for(String key : cdlMap.keySet()) {
                List<ContentDocumentLink> getCdlList = cdlMap.get(key);
                List<ContentVersion> settingCV = new LIst<ContentVersion>();
                Set<String> cdIdSet = new Set<String>();
                for(ContentDocumentLink cdl : getCdlList) {

                    if(getDocs.get(cdl.ContentDocumentId) != null) {
                        ContentVersion cvByDoc = getDocs.get(cdl.ContentDocumentId);
                        settingCV.add(cvByDoc);
                    }
                }
                finalCV.put(key, settingCV);
            }

            for(BillingDetail__c bd : billingDetails) {
                if(bd.IO__c != null) {
                    List<ContentVersion> cvList = new List<ContentVersion>();
                    cvList = finalCV.get(bd.IO__c);
                    List<fileInfo> infoList = new List<fileInfo>();
                    if(cvList != null && cvList.size() != 0) {
                        for(ContentVersion cv : cvList) {
                            fileInfo fileInfo = new fileInfo(bd.Id, cv.Title, cv.contentdocumentId);
                            infoList.add(fileInfo);
                        }
                    } else {
                        fileInfo fileInfo = new fileInfo(bd.Id,'','');
                        infoList.add(fileInfo);
                    }
                    fileInfoList infoListById = new fileInfoList(bd.Id, infoList);
                    fInfoList.add(infoListById);
                    //fileInfoList.add(fileInfo);
                }
            }
        }
        return fInfoList;
    }

    @AuraEnabled
    public static void updateContentVersions(List<Map<String, String>> files){

        for(Map<String, String> f : files) {
            String contentId = f.get('contentVersionId');
            String documentId = f.get('documentId');
            String fileName = f.get('name');

            ContentVersion cv = [SELECT Id, Trading_statement__c FROM ContentVersion WHERE Id = :contentId];
            cv.Trading_statement__c = true;
            update cv;
        }
    }


    @AuraEnabled
    public static Map<String, Object> doDeleteDetails(List<BillingDetail__c> billingDetails) {
        System.debug('>>>> doDeleteDetails');
        Map<String, Object> result = new Map<String, Object>();
        List<BillingDetail__c> creditList = new List<BillingDetail__c>();
        List<BillingDetail__c> exceptList = new List<BillingDetail__c>();
        Set<Id> mpSet = new Set<Id>();
        // 2026.02.05 Billing Detail 삭제 시 Media Plan Detail 상태값 변경
        Set<Id> mediaPlanDetailIdSet = new Set<id>();
        // 2026.02.05 Billing Detail 삭제 시 Media Plan Detail 상태값 변경
    
        try {
            for(BillingDetail__c bd: billingdetails) {
                if(bd.Credit_Note__c) {
                    creditList.add(bd);
                } else {
                    exceptList.add(bd);
                }

                // 2026.02.05 Billing Detail 삭제 시 Media Plan Detail 상태값 변경
                mediaPlanDetailIdSet.add(bd.MediaPlanDetail__c);
                // 2026.02.05 Billing Detail 삭제 시 Media Plan Detail 상태값 변경
                
                if(bd.IsMerged__c){
                    if(!mpSet.contains(bd.MediaPlan__c)){mpSet.add(bd.MediaPlan__c);}
                }
            }
            System.debug('>>>> 1 exceptList' + exceptList);
            
            Billing__c cancelBilling = [SELECT Id, IsCanceled__c FROM Billing__c WHERE Id =: billingDetails[0].Billing__c];
            System.debug('cancelBilling ::: ' + cancelBilling);

            if(cancelBilling.IsCanceled__c){BillingController.CreateBillingHistory(billingDetails);}

            List<BillingDetail__c> bdListTemp = [SELECT Id, Name, Billing__c FROM BillingDetail__c WHERE MediaPlan__c IN :mpSet];
            System.debug('>>>> 1 bdListTemp' + bdListTemp);
            for(BillingDetail__c bd : bdListTemp){
                exceptList.add(bd);
            }
            System.debug('>>>> 2 exceptList' + exceptList);
            List<BillingDetail__c> exceptListNew = new List<BillingDetail__c>();
            Map<String, BillingDetail__c> exceptListMap = new Map<String, BillingDetail__c>();
            for(BillingDetail__c bd : exceptList){
                if(!exceptListMap.containsKey(bd.Id)){exceptListMap.put(bd.Id, bd);}
            }
            for(String bdId : exceptListMap.keySet()){
                exceptListNew.add(exceptListMap.get(bdId));
            }

            // 2026.02.05 Billing Detail 삭제 시 Media Plan Detail 상태값 변경
            List<MediaPlanDetail__c> planDetailList = new List<MediaPlanDetail__c>();

            if (mediaPlanDetailIdSet.size() > 0) {
                planDetailList = [
                    SELECT  Id, Status__c
                    FROM    MediaPlanDetail__c
                    WHERE   Id IN :mediaPlanDetailIdSet
                ];

                for (MediaPlanDetail__c planDetail : planDetailList) {
                    planDetail.Status__c = CommonConstants.MEDIA_PLAN_DETAIL_STATUS_EXECUTING;
                }
            }
            // 2026.02.05 Billing Detail 삭제 시 Media Plan Detail 상태값 변경

            if(creditList.size() > 0) delete creditList;
            if(exceptListNew.size() > 0) {
                Billing__c billingForSystem = [SELECT Id, Name FROM Billing__c WHERE BillingForSystem__c = true AND RecordType.DeveloperName = 'Accrual' LIMIT 1];
                for(BillingDetail__c bd : exceptListNew) {
                    bd.Billing__c = billingForSystem.Id;
                    if(cancelBilling.IsCanceled__c){
                        bd.ACBillingNumber__c = '';
                        bd.MCBillingNumber__c = '';
                        bd.GCBillingNumber__c = '';
                        bd.ACBillingNumberFinal__c = '';
                        bd.MCBillingNumberFinal__c = '';
                        bd.GCBillingNumberFinal__c = '';
                        bd.ACConversationID__c = '';
                        bd.MCConversationID__c = '';
                        bd.GCConversationID__c = '';
                        bd.ACConversationIDFinal__c = '';
                        bd.MCConversationIDFinal__c = '';
                        bd.GCConversationIDFinal__c = '';
                        bd.MinusConversationID__c = '';
                        bd.ACMinusConversationID__c = '';
                        bd.MCMinusConversationID__c = '';
                        bd.GCMinusConversationID__c = '';
                        bd.Cost_Type__c = '';
                        bd.Cost_Type_Final__c = '';
                        bd.AC_Cost_Type__c = '';
                        bd.AC_Cost_Type_Final__c = '';
                        bd.MC_Cost_Type__c = '';
                        bd.MC_Cost_Type_Final__c = '';
                    }
                }
                update exceptListNew;
            }
            // 2026.02.05 Billing Detail 삭제 시 Media Plan Detail 상태값 변경
            if (planDetailList.size() > 0) {
                Database.update(planDetailList);
            }
            // 2026.02.05 Billing Detail 삭제 시 Media Plan Detail 상태값 변경
            result.put('status', 'SUCCESS');
        } catch(exception e) {
            result.put('status', 'ERROR');
            result.put('message', e.getMessage());
            result.put('message', e.getStackTraceString());

        }
        return result;
    }

    @AuraEnabled
    public static Map<String, Object> deleteContents(String recordId, String content) {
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

    private static Set<Id> selectMediaVendorMappingId(String mediaVendorMapping) {
        List<MediaVendorMapping__c> mediaVendorMappingList =
            [
                SELECT Id
                FROM MediaVendorMapping__c
                WHERE MediaVendor__c = :mediaVendorMapping
            ];
        Set<Id> mediaVendorMappingIdSet = new Set<Id>();
        for(MediaVendorMapping__c mediaVendorMappingObj : mediaVendorMappingList) {
            mediaVendorMappingIdSet.add(mediaVendorMappingObj.Id);
        }
        return mediaVendorMappingIdSet;
    }

    private static final String C_SEARCH_TYPE_ONLY_MYSELF = '1';
    private static String getQueryCondition(List<String> planStatusList, String searchType,
                                            String client, String estimate, String campaign, boolean billedDisplay, String media,
                                            String mediaVendorMapping, String campaignName, String Agency) {

        String strSqlWhere = '\n WHERE';
        strSqlWhere += '\n    Cancel__c = false ';
        // AND Campaign__r.Disposed__c = false
        strSqlWhere += '\n    AND Estimate__c != null ';
        strSqlWhere += '\n    AND Campaign__r.Cancel__c = false ';
        strSqlWhere += '\n    AND Campaign__r.Client__c IN :clientList';
        strSqlWhere += '\n    AND Status__c IN :planStatusList';

         //검색조건 : media plan start date

         // Date monthFirstDate = null;
        // Date monthLastDate = null;
        // if (String.isNotBlank(strMonth)) {
        //     Date monthDate = Date.valueOf(strMonth);
        //     monthFirstDate = Date.newinstance(monthDate.year(), monthDate.month(), 1);
        //     monthLastDate = Date.newinstance(monthDate.year(), monthDate.month() + 1, 0);
        // }

        //if (String.isNotBlank(strMonth)) {
            // 2023-10-06 주석처리
            // strSqlWhere += '\n    AND (StartDate__c <= :monthLastDate AND EndDate__c >= :monthFirstDate)';
        //}

        if (String.isNotBlank(searchType) && searchType == C_SEARCH_TYPE_ONLY_MYSELF) {strSqlWhere += '\n    AND Campaign__r.OwnerId = \'' + System.UserInfo.getUserId() + '\'';}
        // client
        if (String.isNotBlank(client)) {strSqlWhere += '\n    AND Campaign__r.Client__c = :client';}
        // estimate
        if (String.isNotBlank(estimate)) {strSqlWhere += '\n    AND Estimate__c = :estimate';}
        // campaignName
        if (String.isNotBlank(campaignName)) {strSqlWhere += '\n    AND Estimate__r.Campaign__r.Name LIKE \'%'+ campaignName + '%\'';}
        // campaign
        if (String.isNotBlank(campaign)) {strSqlWhere += '\n    AND Campaign__c = :campaign';}
        // // Product
        // if (String.isNotBlank(product)) {
        //     system.debug('product : ' + product);
        //     strSqlWhere += '\n    AND Estimate__r.Campaign__r.Product__c = :product';
        // }
        // Billed display
        if (billedDisplay) {strSqlWhere += '\n    AND Billed__c = true';}
        // Media
        if (String.isNotBlank(media)) {strSqlWhere += '\n    AND Media__c = :media ';}
        // MediaVendorMapping
        if (String.isNotBlank(mediaVendorMapping)) {strSqlWhere += '\n    AND Vendor__c =:mediaVendorMapping ';}
        if (String.isNotBlank(Agency)) {
            if(Agency != 'All') {
                strSqlWhere += '\n    AND Agency__c = :Agency ';
            }
        }
        return strSqlWhere;
    }

    // TODO :
    private static List<EstimateBean> createBillingList(List<MediaPlan__c> mediaPlanList) {
        System.debug('mediaPlanList:::' + mediaPlanList);
        Billing__c accrualBillingForSystem = [SELECT Id FROM Billing__c WHERE BillingForSystem__c = true AND RecordType.DeveloperName = 'Accrual' LIMIT 1];
        System.debug('accrualBillingForSystem +::' + accrualBillingForSystem);
        Billing__c executingBillingForSystem = [SELECT Id FROM Billing__c WHERE BillingForSystem__c = true AND RecordType.DeveloperName = 'Billing' LIMIT 1];
        System.debug('executingBillingForSystem +::' + executingBillingForSystem);
        List<EstimateBean> estimateList = new List<EstimateBean>();

        Id pre_CampaignId;
        EstimateBean estimateObj;
        Integer indexNum = 0;

        for (MediaPlan__c mediaPlanObj : mediaPlanList) {
            // if no billingdetails, it is excluded from list
            if (mediaPlanObj.BillingDetails__r.size() == 0) continue;

            if (mediaPlanObj.Campaign__c != pre_CampaignId){
                pre_CampaignId = mediaPlanObj.Campaign__c;
                estimateObj = new EstimateBean();
                estimateObj.index = indexNum;
                // estimateObj.eId = mediaPlanObj.Estimate__c;
                estimateObj.name = mediaPlanObj.Estimate__r.Name;
                estimateObj.campaignId = mediaPlanObj.Campaign__c;
                estimateObj.campaignName = mediaPlanObj.Campaign__r.Name;
                estimateObj.clientId = mediaPlanObj.Client__c;
                estimateObj.clientName = mediaPlanObj.Client__r.Name;
                estimateObj.productId = mediaPlanObj.Product__c;
                estimateObj.productName = mediaPlanObj.Product__r.Name;
                estimateObj.currencyName = mediaPlanObj.Campaign__r.Currency__r.Name;
                estimateObj.exchangeRate = mediaPlanObj.Campaign__r.ExchangeRate__c;
                estimateObj.CTC = CommonUtils.nullToZero(mediaPlanObj.Campaign__r.CTC__c);
                estimateObj.CampaignRecordTypeName = mediaPlanObj.Campaign__r.RecordType.Name;
                // estimateObj.remainingAmount = estimateObj.total;
                estimateObj.mediaPlans = new List<MediaPlan__c> {mediaPlanObj};

                estimateList.add(estimateObj);
                indexNum++;
            } else {
                estimateObj.mediaPlans.add(mediaPlanObj);
            }
            for (BillingDetail__c billingDetailObj : mediaPlanObj.BillingDetails__r) {
                if (billingDetailObj.Billing__c == accrualBillingForSystem.Id || billingDetailObj.Billing__c == executingBillingForSystem.Id) {
                    billingDetailObj.Billing__c = null;
                    billingDetailObj.Billing__r = null;
                }
                // TODO : remainging Amount
                // if (!billingDetailObj.Cancel__c) {
                    // estimateObj.remainingAmount -= CommonUtils.nullToZero(billingDetailObj.BillingGrossCost__c);
                // }
            }
        }
        return estimateList;
    }

    /**
     * Create Billing Cmp -> save (all billing details save)
     * Billing Detail Cmp -> save (all billing details with same billing save)
     */
    @AuraEnabled
    public static List<EstimateBean> save(List<BillingDetail__c> billingDetailList,
                                            String strMonth, String searchType, String billingMonth, String planStatus,
                                            String client, String estimate, String campaign,
                                            String product, Boolean billedDisplay, String media, String mediaVendorMapping, String Agency) {

        Billing__c accrualBillingForSystem = [SELECT Id FROM Billing__c WHERE BillingForSystem__c = true AND RecordType.DeveloperName = 'Accrual' LIMIT 1];
        // Billing__c executingBillingForSystem = [SELECT Id FROM Billing__c WHERE BillingForSystem__c = true AND RecordType.DeveloperName = 'Billing' LIMIT 1];

        Savepoint sp = Database.setSavepoint();

        Set<Id> existsBillingIdSet = new Set<Id>();
        Set<Id> planDetailIdSet = new Set<Id>();
        List<BillingDetail__c> updateBillingDetailList = new List<BillingDetail__c>();
        List<BillingDetail__c> cancelBillingDetailList = new List<BillingDetail__c>();
        List<Id> existsBillingIdList = new List<Id>();
        //Actual Cost ,  AC Amount , MC Amount
        Map<String,Decimal> planCostMap = new Map<String,Decimal>();

        Map<String,Decimal> totalMap = new Map<String,Decimal>();
        Map<String,Boolean> mdeiaPlanByMerged = new Map<String,Boolean>();
        
        System.debug(billingDetailList + ' :: billingDetailList');
        // // 비율 계산
        // for (BillingDetail__c detail : billingDetailList) {
        //     if(detail.IsMerged__c) {
        //         Decimal totalPlanCost = detail.PlanCost__c == null ? 0 : detail.PlanCost__c;
        //         Decimal totalActualCost = detail.ActualCost__c == null ? 0 : detail.ActualCost__c;
        //         Decimal totalAC = detail.AgencyCommissionForActual__c == null ? 0 : detail.AgencyCommissionForActual__c; 
        //         Decimal totalMC = detail.MediaCommissionForActual__c == null ? 0 : detail.MediaCommissionForActual__c;
        //         totalMap.put(detail.MediaPlan__c + 'totalPlanCost',totalPlanCost);
        //         totalMap.put(detail.MediaPlan__c + 'totalActualCost',totalActualCost);
        //         totalMap.put(detail.MediaPlan__c + 'totalAC',totalAC);
        //         totalMap.put(detail.MediaPlan__c + 'totalMC',totalMC);
        //         mdeiaPlanByMerged.put(detail.MediaPlan__c,detail.IsMerged__c);
        //     } else {
        //         //System.debug(detail.PlanCost__c +' ::: detail.PlanCost__c');
        //         planCostMap.put(detail.Id,detail.PlanCost__c);
        //     }
        // }                   


        for (BillingDetail__c billingDetailObj : billingDetailList) {
            // if(mdeiaPlanByMerged.get(billingDetailObj.MediaPlan__c) !=null && mdeiaPlanByMerged.get(billingDetailObj.MediaPlan__c) && !billingDetailObj.IsMerged__c) {
            //     System.debug(totalMap.get(billingDetailObj.MediaPlan__c+'totalPlanCost') + ' 111111111111111');
            //     Decimal planRate                                    = totalMap.get(billingDetailObj.MediaPlan__c+'totalPlanCost') ==0? 0 : planCostMap.get(billingDetailObj.Id).divide(totalMap.get(billingDetailObj.MediaPlan__c+'totalPlanCost'), 8, System.RoundingMode.HALF_UP);
            //     System.debug(planRate + ' ::: planRate');
            //     Decimal actualCost                                  = (planRate * totalMap.get(billingDetailObj.MediaPlan__c +'totalActualCost')).setScale(0, System.RoundingMode.HALF_UP);
            //     Decimal aC                                          = (planRate * totalMap.get(billingDetailObj.MediaPlan__c + 'totalAC')).setScale(0, System.RoundingMode.HALF_UP);
            //     Decimal mC                                          = (planRate * totalMap.get(billingDetailObj.MediaPlan__c + 'totalMC')).setScale(0, System.RoundingMode.HALF_UP);
                
                
            //     billingDetailObj.ActualCost__c                      = actualCost;//(actualCost.divide(100, 0, System.RoundingMode.HALF_UP)) * 100;
            //     billingDetailObj.AgencyCommissionForActual__c       = aC;//(aC.divide(100, 0, System.RoundingMode.HALF_UP)) * 100;
            //     billingDetailObj.MediaCommissionForActual__c        = mC;//(mC.divide(100, 0, System.RoundingMode.HALF_UP)) * 100;

            //     // Decimal rounded1 = (val1.divide(100, 0, System.RoundingMode.HALF_UP)) * 100; // 500
            //     // Decimal rounded2 = (val2.divide(100, 0, System.RoundingMode.HALF_UP)) * 100; // 300

            // }
            

            existsBillingIdSet.add(billingDetailObj.Billing__c);
            // 새롭게 Cancel 처리된 billing detail
            if (billingDetailObj.Cancel__c && billingDetailObj.Status__c != 'Cancel') {
                // status change Cancel
                BillingDetail__c cancelBillingDetailObj = new BillingDetail__c(Id = billingDetailObj.Id, Cancel__c = true);
                cancelBillingDetailObj.Billing__c = accrualBillingForSystem.Id;
                cancelBillingDetailList.add(cancelBillingDetailObj);
            } else if (billingDetailObj.Status__c == CommonConstants.BILLING_DETAIL_STATUS_ACTUALIZED) {
                // 2023-11-13 삭제
                // billingDetailObj.BillingCost__c = billingDetailObj.ActualCost__c;
                // billingDetailObj.AgencyCommissionForBilling__c = billingDetailObj.AgencyCommissionForActual__c;
                // billingDetailObj.MediaCommissionForBilling__c = billingDetailObj.MediaCommissionForActual__c;

                // status actualized
                if (String.isNotBlank(billingDetailObj.Billing__c)) {
                    // exists particular billing
                    updateBillingDetailList.add(billingDetailObj);
                    planDetailIdSet.add(billingDetailObj.MediaPlanDetail__c);
                } else {
                    // not exists particular billing
                    billingDetailObj.Billing__c = accrualBillingForSystem.Id;
                    updateBillingDetailList.add(billingDetailObj);
                }
            }
        }

        List<EstimateBean> checkResult = checkCostByBillingDetail(updateBillingDetailList);
        if (checkResult != null) {return checkResult;}

        // List<EstimateBean> checkResult = checkBillingStatusByBillingDetail(updateBillingDetailList);
        // if (checkResult != null) {
        //     return checkResult;
        // }

        // checkResult = checkBillingStatusById(existsBillingIdSet);
        // if (checkResult != null) {
        //     return checkResult;
        // }

        BillingController.updateMediaPlanDetail(updateBillingDetailList);
        UPDATE updateBillingDetailList;

        // update next media plan details


        // checkResult = checkStartDateUpd(updateBillingDetailList);
        // if (checkResult != null) {
        //     Database.rollback(sp);
        //     return checkResult;
        // }

        if (!planDetailIdSet.isEmpty()) {updateStatus(planDetailIdSet);}

        return getMediaPlans(searchType, billingMonth, planStatus, client, estimate, campaign, billedDisplay, media, mediaVendorMapping,'', Agency,'');
    }

    /**
     * Request Billing
     */
    @AuraEnabled
    public static List<EstimateBean> newBilling(List<BillingDetail__c> billingDetailList, String searchType, String billingMonth,
                                                String planStatus, String client, String estimate, String campaign, String product,
                                                Boolean billedDisplay, String media, String mediaVendorMapping, String Agency) {

        List<Estimate__c> estimateAccountContacts = [SELECT Employee__c FROM Estimate__c WHERE Id = :billingDetailList[0].Estimate__c AND Employee__r.FM_IsActive__c = true];

        // 2024-02-23
        Set<Id> planIdSet = new Set<Id>();
        for (BillingDetail__c billingDetailObj : billingDetailList) {
            if (billingDetailObj.MediaPlan__r.IsMerged__c){
                if(!planIdSet.contains(billingDetailObj.MediaPlan__c)){planIdSet.add(billingDetailObj.MediaPlan__c);}
            }
        }
        System.debug('planIdSet : ' + planIdSet);

        List<BillingDetail__c> mergedBillingDetails = BillingController.fetchMergedBillingDetails(planIdSet);
        System.debug('mergedBillingDetails : ' + mergedBillingDetails);

        billingDetailList.addAll(mergedBillingDetails);
        System.debug('billingDetailList : ' + billingDetailList);
        // Cost Information에 적용할 total값 새로 작성
        // Decimal newTotalBillingCost = 0;
        // Decimal newTotalACAmount = 0;
        // Decimal newTotalMCAmount = 0;
        // Decimal newTotalAndTaxForForeignCurrency = 0;
        // Decimal newTotalForForeignCurrency = 0;

        // for(BillingDetail__c bd : billingDetailList){
        //     if((bd.MediaPlan__r.IsMerged__c && bd.IsMerged__c) || (!bd.MediaPlan__r.IsMerged__c && !bd.IsMerged__c)){
        //         newTotalACAmount += bd.AgencyCommissionForActual__c;
        //         newTotalBillingCost += bd.ActualCost__c;
        //         newTotalAndTaxForForeignCurrency += bd.GrossCostTax__c;
        //         newTotalForForeignCurrency += bd.GrossCostforForeignCurrency__c;
        //         newTotalMCAmount += bd.MediaCommissionForActual__c;
        //     }
        // }
        // remove duplicated items
        Map<String, BillingDetail__c> bdMap = new Map<String, BillingDetail__c>();
        for(BillingDetail__c bdItem : billingDetailList){
            if (!bdMap.containsKey(bdItem.Id)){
                bdMap.put(bdItem.Id, bdItem);
            }
        }
        System.debug('bdMap : ' + bdMap);
        // Map to List
        billingDetailList = new List<BillingDetail__c>();
        for (Id key : bdMap.keySet()) {
            billingDetailList.add(bdMap.get(key));
        }
        System.debug('billingDetailList : ' + billingDetailList);

        List<EstimateBean> checkResult = checkBillingStatusByBillingDetail(billingDetailList);
        if (checkResult != null) {return checkResult;}
        checkResult = checkStartDateUpd(billingDetailList);
        if (checkResult != null) {return checkResult;}

        Set<Id> mediaPlanDetailIdSet = new Set<Id>();
        Map<Id, Billing__c> billingMap = new Map<Id, Billing__c>();
        Map<Id, Set<String>> mediaTypeMap = new Map<Id, Set<String>>();

        for (BillingDetail__c billingDetailObj : billingDetailList) {
            if (!billingMap.containsKey(billingDetailObj.MediaPlan__r.Campaign__c)) {
                // TODO : Billing에 Client 엮어주기!
                system.debug(billingDetailObj.BillingMonth__c);
                billingMap.put(billingDetailObj.MediaPlan__r.Campaign__c,
                                new Billing__c(BillingClient__c=billingDetailObj.MediaPlan__r.Client__c,
                                               Estimate__c=billingDetailObj.Estimate__c,
                                               Employee__c=!estimateAccountContacts.isEmpty() ? estimateAccountContacts[0].Employee__c : null,
                                               Campaign__c=billingDetailObj.MediaPlan__r.Campaign__c,
                                               Agency__c=billingDetailObj.MediaPlan__r.Agency__c,
                                               PDF_Logo__c =billingDetailObj.MediaPlan__r.Agency__c,
                                               Team__c=billingDetailObj.MediaPlan__r.Team__c,
                                               ClientName__c=billingDetailObj.MediaPlan__r.ClientName__c,
                                               Product__c=billingDetailObj.MediaPlan__r.Product__c,
                                               Status__c=CommonConstants.BILLING_STATUS_ACTUALIZED,
                                               Nameplate_Stamp__c='GroupM_Kor',
                                               BillingMonth__c=billingDetailObj.BillingMonth__c,
                                               BillingYear__c=String.valueOf(billingDetailObj.MediaPlanDetail__r.BillingYear__c)));
            }
            mediaPlanDetailIdSet.add(billingDetailObj.MediaPlanDetail__c);
        }

        INSERT billingMap.values();

        // 2024-03-19
        Set<String> bdIds = new Set<String>();
        for(BillingDetail__c bd : billingDetailList) {
            bdIds.add(bd.id);
        }
        List<BillingDetail__c> bdObjList = [SELECT Id, MediaPlanDetail__r.Media_Name_MSA__c
                                        FROM BillingDetail__c
                                        WHERE Id IN :bdIds];
        Map<String, BillingDetail__c> bdMapTemp = new Map<String, BillingDetail__c>();
        for(BillingDetail__c bd : bdObjList) {
            bdMapTemp.put(bd.Id, bd);
        }

        List<BillingDetail__c> updBillingDetailList = new List<BillingDetail__c>();
        
        for (BillingDetail__c billingDetailObj : billingDetailList) {
            BillingDetail__c bdObj = bdMapTemp.get(billingDetailObj.Id);
            updBillingDetailList.add(new BillingDetail__c(Id = billingDetailObj.Id, Billing__c = billingMap.get(billingDetailObj.MediaPlan__r.Campaign__c).Id,
            Media_Name_MSA__c = bdObj.MediaPlanDetail__r.Media_Name_MSA__c));
        }
        UPDATE updBillingDetailList;
        System.debug(updBillingDetailList +' :: updBillingDetailList');
        if (!mediaPlanDetailIdSet.isEmpty()) {
            updateStatus(mediaPlanDetailIdSet);
        }
        return getMediaPlans(searchType, billingMonth, planStatus, client, estimate, campaign, billedDisplay, media, mediaVendorMapping,'', Agency,'');
    }

    /**
     * update media plan detil
     */
    private static void updateMediaPlanDetail(List<BillingDetail__c> billingDetailList){
        Map<Id, BillingDetail__c> pdbdMap = new Map<Id, BillingDetail__c>();
        // 2024-11-11 장시우부국장 요청
        // Merged 된 Billing Detail에 속한 모든 MediaPlanDetail의 정보를 수정 하기 위한 맵
        Map<Id, List<BillingDetail__c>> mergedMap = new Map<Id, List<BillingDetail__c>>();        
        for (BillingDetail__c billingDetailObj : billingDetailList) {
            // Merged와 Not Merged를 구분 하기 위해서 Media Plan의 Merged를 기준으로 각각 맵에 담음
            // Media Plan을 키 값으로 삼은 이유는 각 Media Plan이 Merge가 되어야 BIlling Detail도 Merge되기 때문
            if(billingDetailObj.MediaPlan__r.IsMerged__c){
                if(mergedMap.get(billingDetailObj.MediaPlan__c) == null){
                    List<BillingDetail__c> bdList = new List<BillingDetail__c>();
                    bdList.add(billingDetailObj);
                    mergedMap.put(billingDetailObj.MediaPlan__c, bdList);
                }else{
                    List<BillingDetail__c> bdList = mergedMap.get(billingDetailObj.MediaPlan__c);
                    bdList.add(billingDetailObj);
                    mergedMap.put(billingDetailObj.MediaPlan__c, bdList);
                }
            }else{
                pdbdMap.put(billingDetailObj.MediaPlanDetail__c, billingDetailObj);
            }
        }

        System.debug('mergedMap ::: ' + mergedMap);
        
        // Get Media Plan Details
        // Merged 된 Billing Detail은 기준을 Media Plan으로 삼음 
        // Media Plan Detail로 하면 같은 값을 가진 Billing Detail이 있기에 하나가 사라짐
        // 더 좋은 방법이 있을텐데 실력 이슈로 여기서 종료
        List<MediaPlanDetail__c> mergedPlanDetailList = [ SELECT Id, name, MediaPlan__c, BillingCost__c, ActualCost__c, AgencyCommission__c, BillingMonth__c, BillingYear__c
                                                    FROM MediaPlanDetail__c
                                                    WHERE MediaPlan__c in :mergedMap.keySet() ];

        Map<Id, List<MediaPlanDetail__c>> mergedPlanDetailMap = new Map<Id, List<MediaPlanDetail__c>>();
        // Merged된 Billing Detail의 Media Plan 값을 기준으로 Media Plan Detail도 List로 담음
        for(MediaPlanDetail__c mpd : mergedPlanDetailList){
            if(mergedPlanDetailMap.get(mpd.MediaPlan__c) == null){
                List<MediaPlanDetail__c> mpdList = new List<MediaPlanDetail__c>();
                mpdList.add(mpd);
                mergedPlanDetailMap.put(mpd.MediaPlan__c, mpdList);
            }else{
                List<MediaPlanDetail__c> mpdList = mergedPlanDetailMap.get(mpd.MediaPlan__c);
                mpdList.add(mpd);
                mergedPlanDetailMap.put(mpd.MediaPlan__c, mpdList);
            }
        }
        List<MediaPlanDetail__c> updatempdList = new List<MediaPlanDetail__c>();
        for(Id mpdKey : mergedPlanDetailMap.keySet()){
            // 아래 변수는 Billing Detail IsMerged 필드가 true인 MPD만 아래 값을 다 적용해서 업데이트 하고
            // none Merge Billing Detail은 Billing Month만 바뀌면 되기 때문
            Decimal billingMonth = 0;
            Decimal billingYear = 0;
            Decimal actualCost = 0;
            Decimal billingCost = 0;
            Decimal agencyCommission = 0;
            String mpdId = '';

            List<BillingDetail__c> bdList = mergedMap.get(mpdKey);
            List<MediaPlanDetail__c> mpdList = mergedPlanDetailMap.get(mpdKey);
            System.debug('bdList ::: ' + bdList);
            for(BillingDetail__c bd : bdList){
                System.debug('bd.IsMerged__c :::' + bd.IsMerged__c);
                if(bd.IsMerged__c){
                    mpdId = bd.MediaPlanDetail__c;
                    billingMonth = bd.MediaPlanDetail__r.BillingMonth__c;
                    billingYear = bd.MediaPlanDetail__r.BillingYear__c;
                    actualCost = bd.ActualCost__c;
                    billingCost = bd.BillingCost__c;
                    agencyCommission = bd.AgencyCommissionForActual__c;
                }
            }
            for(MediaPlanDetail__c mpd : mpdList){
                System.debug(mpd.Id);
                System.debug(mpdId);
                // Id를 기준으로 Media Plan Detail을 업데이트
                // 위에서 해당 Media Plan에서 Merge된 Billing Detail에 엮인 MPD를 찾아놓았기에 그 값을 매핑
                if(String.isNotEmpty(mpdId) && mpd.Id == mpdId){
                    mpd.ActualCost__c = actualCost;
                    mpd.BillingCost__c = billingCost;
                    mpd.AgencyCommission__c = agencyCommission;
                    mpd.BillingMonth__c = billingMonth;
                    mpd.BillingYear__c = billingYear;
                    updatempdList.add(mpd);
                }else{
                    mpd.BillingMonth__c = billingMonth;
                    updatempdList.add(mpd);
                }
            }
            System.debug('Media Plan Detail new ::: ' + updatempdList);
        }
        update updatempdList;

        // Get Media Plan Details
        List<MediaPlanDetail__c> planDetailList = [ SELECT id, name,  BillingCost__c, ActualCost__c, AgencyCommission__c, BillingMonth__c, BillingYear__c
                                                    FROM MediaPlanDetail__c
                                                    WHERE id in :pdbdMap.keySet() ];

        Map<Id, MediaPlanDetail__c> planDetailMap = new Map<Id, MediaPlanDetail__c>();
        for (MediaPlanDetail__c detailObj : planDetailList) {
            planDetailMap.put(detailObj.Id, detailObj);
        }

        

        for(Id planDetailId : planDetailMap.keySet()){
            BillingDetail__c billingDetailObj = pdbdMap.get(planDetailId);            
            MediaPlanDetail__c planDetailObj = planDetailMap.get(planDetailId);
            planDetailObj.ActualCost__c = billingDetailObj.ActualCost__c ;
            planDetailObj.BillingCost__c = billingDetailObj.BillingCost__c ;
            planDetailObj.AgencyCommission__c = billingDetailObj.AgencyCommissionForActual__c ;
            planDetailObj.BillingMonth__c = billingDetailObj.MediaPlanDetail__r.BillingMonth__c;
            planDetailObj.BillingYear__c = billingDetailObj.MediaPlanDetail__r.BillingYear__c;
        }

        UPDATE planDetailList;
    }

    /**
     * Check that the BillingDetail Status is not 'Actualized'
     */
    private static List<EstimateBean> checkBillingStatusByBillingDetail(List<BillingDetail__c> billingDetailList) {
        List<BillingDetail__c> errorList = [
            SELECT Name
            FROM BillingDetail__c
            WHERE Id IN :billingDetailList AND Status__c != 'Actualized'
            FOR UPDATE
        ];
        if (!errorList.isEmpty()) {
            EstimateBean errMsg = new EstimateBean();
            errMsg.name = 'The Status of Billing Detail[' + errorList[0].Name + '] is not "Actualized".';
            return new List<EstimateBean>{errMsg};
        }
        return null;
    }

    /**
     * Check that the Billing Status is not 'Actualized'
     */
    // private static List<EstimateBean> checkBillingStatusById(Set<Id> billingIdList) {
    //     List<Billing__c> errorList = [
    //         SELECT Name
    //         FROM Billing__c
    //         WHERE Id IN :billingIdList AND Status__c != 'Actualized'
    //         FOR UPDATE
    //     ];
    //     if (!errorList.isEmpty()) {
    //         EstimateBean errMsg = new EstimateBean();
    //         errMsg.name = 'The Billing[' + errorList[0].Name + '] can not be selected because the billing is also being approved or approved.';
    //         return new List<EstimateBean> {errMsg};
    //     }
    //     return null;
    // }

    /**
     * Cannot change date of BillingDetail because MDF created.
     */
    private static List<EstimateBean> checkStartDateUpd(List<BillingDetail__c> updBillingDetailList) {
        if (updBillingDetailList.isEmpty()) {
            return null;
        }
        List<MDFHistoryDetail__c> errorList = [
            SELECT
                BillingDetail__r.Name
            FROM
                MDFHistoryDetail__c
            WHERE
                BillingDetail__c IN :updBillingDetailList
                AND CheckForStartDate__c = false
        ];
        if (!errorList.isEmpty()) {
            EstimateBean errMsg = new EstimateBean();
            errMsg.name = 'Can not change the date of this Billing Detail[' + errorList[0].BillingDetail__r.Name + '], because created MDF.';
            return new List<EstimateBean> {errMsg};
        }
        return null;
    }

    /**
     * Check that Draft
     */
    // private static List<EstimateBean> checkDraftByBillingDetail(List<BillingDetail__c> billingDetailList) {
    //     //ApprovalController.checkForUnApprovedForBilling(billingDetailList);
    //     List<BillingDetail__c> errorList = [
    //         SELECT Name
    //         FROM BillingDetail__c
    //         WHERE Id IN :billingDetailList AND Status__c != 'Actualized'
    //         FOR UPDATE
    //     ];
    //     if (!errorList.isEmpty()) {
    //         EstimateBean errMsg = new EstimateBean();
    //         errMsg.name = 'The Status of Billing Detail[' + errorList[0].Name + '] is not "Actualized".';
    //         return new List<EstimateBean>{errMsg};
    //     }
    //     return null;
    // }

    /**
     * check - not greater Media Plan Cost
     */
    private static List<EstimateBean> checkCostByBillingDetail(List<BillingDetail__c> billingDetailList) {
        // modified Billing Detail
        List<BillingDetail__c> bdList = [
            SELECT Id, Name,
                    ActualCost__c, AgencyCommissionForActual__c, MediaCommissionForActual__c,PlanAgencyCommission__c,
                    MediaPlan__c, MediaPlan__r.Name, MediaPlan__r.GrossCost__c,
                    MediaPlan__r.AgencyCommission__c, MediaPlan__r.MediaCommission__c , MediaPlan__r.Media_Comm_Refundable__c, Media_Comm_Refundable__c, New_Media_Comm_Refundable__c
            FROM BillingDetail__c
            WHERE Id IN :billingDetailList AND Status__c = :CommonConstants.BILLING_DETAIL_STATUS_ACTUALIZED];

        // billing detail already requested billing
        Set<Id> mpSet = new Set<Id>();
        for(BillingDetail__c bd : bdList){
            mpSet.add(bd.MediaPlan__c);
        }
        system.debug(mpSet);
        List<BillingDetail__c> bdListTemp = [
            SELECT Id, Name, ActualCost__c, AgencyCommissionForActual__c, MediaCommissionForActual__c,PlanAgencyCommission__c,
                    MediaPlan__c, MediaPlan__r.Name, MediaPlan__r.GrossCost__c, Credit_Note__c,
                    MediaPlan__r.AgencyCommission__c, MediaPlan__r.MediaCommission__c, MediaPlan__r.Media_Comm_Refundable__c, Media_Comm_Refundable__c, New_Media_Comm_Refundable__c
            FROM BillingDetail__c
            WHERE MediaPlan__c IN :mpSet
            AND Id NOT IN :bdList
            AND Billing__c NOT IN (SELECT Id FROM Billing__c WHERE BillingForSystem__c = true AND RecordType.DeveloperName = 'Accrual')
            AND Cancel__c = false
        ];

        if (bdListTemp.size() == 0){return null;}

        // Sum Of ... (from not modified billing detail)
        Map<Id, List<BillingDetail__c>> planMap = new Map<Id, List<BillingDetail__c>>();
        List<BillingDetail__c> bdListForMap = bdListTemp;
        for (BillingDetail__c bdObj : bdListForMap) {
            List<BillingDetail__c> detailList;
            if(planMap.containsKey(bdObj.MediaPlan__C)){
                detailList = planMap.get(bdObj.MediaPlan__C);
            }else{
                detailList = new List<BillingDetail__c>();
            }
            detailList.add(bdObj);
            planMap.put(bdObj.MediaPlan__c, detailList);
        }
        system.debug(planMap);

        Map<Id, MediaPlanDetailSumWrapper> exceptSumWrapperMap = new Map<Id, MediaPlanDetailSumWrapper>();
        for(Id mediaPlan : planMap.keySet()){
            Integer sumOfActualCost = 0;
            Integer sumOfAC = 0;
            Integer sumOfMC = 0;
            Integer sumOfAgencyCommission = 0; // For Fee
            Integer planGrossCost = 0;
            Integer planAgencyCommission = 0;
            Integer planMediaCommission = 0;
            for(BillingDetail__c detail : planMap.get(mediaPlan)){
                if(!detail.Credit_Note__c){
                    sumOfActualCost += Integer.valueOf(CommonUtils.nullToZero(detail.ActualCost__c));
                    sumOfAC += Integer.valueOf(CommonUtils.nullToZero(detail.AgencyCommissionForActual__c));
                    sumOfMC += Integer.valueOf(CommonUtils.nullToZero(detail.MediaCommissionForActual__c));
                    sumOfAgencyCommission += Integer.valueOf(CommonUtils.nullToZero(detail.AgencyCommissionForActual__c));
                }
                    planGrossCost = Integer.valueOf(CommonUtils.nullToZero(detail.MediaPlan__r.GrossCost__c));
                    planAgencyCommission = Integer.valueOf(CommonUtils.nullToZero(detail.MediaPlan__r.AgencyCommission__c));
                    planMediaCommission = Integer.valueOf(CommonUtils.nullToZero(detail.MediaPlan__r.MediaCommission__c));
            }

            MediaPlanDetailSumWrapper w = new MediaPlanDetailSumWrapper(mediaPlan,
                                                                        sumOfActualCost, sumOfAC, sumOfMC, sumOfAgencyCommission,
                                                                        planGrossCost, planAgencyCommission, planMediaCommission);
            exceptSumWrapperMap.put(mediaPlan, w);
        }

        for (BillingDetail__c billingDetailObj : billingDetailList) {
            if (! exceptSumWrapperMap.containsKey(billingDetailObj.MediaPlan__c)){
                continue;
            }

            MediaPlanDetailSumWrapper w = exceptSumWrapperMap.get(billingDetailObj.MediaPlan__c);
            // Fee
            if (billingDetailObj.MediaType__c.contains('Fee')){
                if ( CommonUtils.nullToZero(w.sumOfAgencyCommission) + CommonUtils.nullToZero(billingDetailObj.AgencyCommissionForActual__c) > w.planAgencyCommission){
                    System.debug(CommonUtils.nullToZero(w.sumOfAgencyCommission));
                    System.debug(CommonUtils.nullToZero(billingDetailObj.AgencyCommissionForActual__c));
                    System.debug(CommonUtils.nullToZero(w.planAgencyCommission));
                    EstimateBean errMsg = new EstimateBean();
                    errMsg.name = 'The Sum of Agency Commission [' + billingDetailObj.Name + '] cannot be greater than the Media Plan Agency Commission.';
                    return new List<EstimateBean>{errMsg};
                }
            } else { // Not Fee
                system.debug(w.sumOfActualCost);
                system.debug(billingDetailObj.ActualCost__c);
                system.debug(w.planGrossCost);
                if ( CommonUtils.nullToZero(w.sumOfActualCost) + CommonUtils.nullToZero(billingDetailObj.ActualCost__c) > w.planGrossCost ){
                    EstimateBean errMsg = new EstimateBean();
                    errMsg.name = 'The Sum of Actual Cost [' + billingDetailObj.Name + '] cannot be greater than the Media Plan Gross Cost.';
                    return new List<EstimateBean>{errMsg};
                }
                if ( CommonUtils.nullToZero(w.sumOfACAmount) + CommonUtils.nullToZero(billingDetailObj.AgencyCommissionForActual__c) > w.planAgencyCommission ){
                    EstimateBean errMsg = new EstimateBean();
                    errMsg.name = 'The Sum of AC Amount [' + billingDetailObj.Name + '] cannot be greater than the Media Plan Agency Commission.';
                    return new List<EstimateBean>{errMsg};
                }
                // if ( CommonUtils.nullToZero(w.sumOfMCAmount) + CommonUtils.nullToZero(billingDetailObj.MediaCommissionForActual__c) > w.planMediaCommission ){
                //     EstimateBean errMsg = new EstimateBean();
                //     errMsg.name = 'The Sum of MC Amount [' + billingDetailObj.Name + '] cannot be greater than the Media Plan Media Commission.';
                //     return new List<EstimateBean>{errMsg};
                // }
            }

        }

        return null;
    }

     @AuraEnabled
    public static String saveBillingDetails(List<BillingDetail__c> billingDetailList, Id billingId) {
        Billing__c billingStatus = [SELECT Id, Status__c FROM Billing__c WHERE Id = :billingId];
        System.debug('billingDetailList :::' + JSON.serialize(billingDetailList));
        Savepoint sp = Database.setSavepoint();

        List<IO__c> ioList = new List<IO__c>();
        Map<Id, IO__c> ioMap = new Map<Id, IO__c>();


        for(BillingDetail__c bd : billingDetailList) {
            // 12 11
            if(bd.Credit_Note__c && bd.IO__c == null) {
                IO__c ioObj = new IO__c(Digital_Credit__c=true, Vendor__c=bd.FM_Vendor__c, Agency__c=bd.Agency__c);
                insert ioObj;
                bd.IO__c = ioObj.Id;                
            }

            if(bd.AgencyCommissionForActual__c == null) {bd.AgencyCommissionForActual__c = 0;}
            // New_Actual_Cost__c, New_AC_Amount_For_Actual__c, New_MC_Amount_For_Actual__c,
            if(bd.New_Actual_Cost__c == null){
                bd.New_Actual_Cost__c = 0;
            }
            if(bd.New_AC_Amount_For_Actual__c == null){
                bd.New_AC_Amount_For_Actual__c = 0;
            }
            if(bd.New_MC_Amount_For_Actual__c == null){
                bd.New_MC_Amount_For_Actual__c = 0;
            }
            if(bd.ActualCost__c == null) {
                bd.ActualCost__c = 0;
            }
            if(bd.MediaCommissionForActual__c == null) {
                bd.MediaCommissionForActual__c = 0;
            }
            if(bd.BillingCost__c == null) {
                bd.BillingCost__c = 0;
            }
            if(bd.AgencyCommissionForBilling__c == null) {
                bd.AgencyCommissionForBilling__c = 0;
            }
            if(bd.MediaCommissionForBilling__c == null) {
                bd.MediaCommissionForBilling__c = 0;
            }
        }


        insert ioList;
        upsert billingDetailList;

        // 2023-12-11
        /*List<BillingDetail__c> creditNotes = new List<BillingDetail__c>();
        for(String bdId : ioMap.keySet()){
            System.debug(creditNotes);
            for(BillingDetail__c bd : billingDetailList) {
                if (bd.Id == bdId){
                    IO__c io = ioMap.get(bdId);
                    bd.IO__c = io.Id;
                    creditNotes.add(bd);
                }
            }
        }
        update creditNotes;
        System.debug(creditNotes);*/

        List<EstimateBean> checkResult = checkStartDateUpd(billingDetailList);
        if (checkResult != null) {
            Database.rollback(sp);
            return checkResult[0].name;
        }

        return 'SUCCESS';
    }

    /**
     * Update Media Plan Detail Status & Campaign Status
     */
    private static void updateStatus(Set<Id> planDetailIdSet) {
        List<MediaPlanDetail__c > mediaPlanDetailList =
            [
                SELECT
                    id, Status__c,
                    Campaign__c, Campaign__r.Status__c,
                    MediaPlan__c, MediaPlan__r.Status__c, MediaPlan__r.AddForBilling__c
                FROM
                MediaPlanDetail__c
                WHERE
                    Id IN :planDetailIdSet
                AND
                    (
                        Status__c != :CommonConstants.MEDIA_PLAN_DETAIL_STATUS_BILLING
                        OR
                        Status__c != :CommonConstants.MEDIA_PLAN_DETAIL_STATUS_BILLING_COMPLETED
                    )
            ];

        Map<Id, Campaign__c> campaignMap = new Map<Id, Campaign__c>();
        List<MediaPlan__c> updateMediaPlanList = new List<MediaPlan__c>();
        List<MediaPlanDetail__c> updateMediaPlanDetailList = new List<MediaPlanDetail__c>();

        for (MediaPlanDetail__c planDetailObj : mediaPlanDetailList) {
            updateMediaPlanDetailList.add(new MediaPlanDetail__c(Id = planDetailObj.Id, Status__c = CommonConstants.MEDIA_PLAN_DETAIL_STATUS_BILLING));

            if (planDetailObj.Campaign__r.Status__c != CommonConstants.CAMPAIGN_STATUS_BILLING
                && !campaignMap.containsKey(planDetailObj.Campaign__c)) {
                campaignMap.put(planDetailObj.Campaign__c,
                    new Campaign__c(Id = planDetailObj.Campaign__c, Status__c = CommonConstants.CAMPAIGN_STATUS_BILLING ));
            }
        }
        if (!updateMediaPlanDetailList.isEmpty()) {
            UPDATE updateMediaPlanDetailList;
        }
        if (!campaignMap.isEmpty()) {
            UPDATE campaignMap.values();
        }
    }

    public class fileInfoList {
        @AuraEnabled
        public String detailId {get;set;}
        @AuraEnabled
        public List<fileInfo> fInfo {get;set;}

        public fileInfoList(String detailId, List<fileInfo> fInfo){
            this.detailId  = detailId;
            this.fInfo  = fInfo;
        }
    }

    public class fileInfo {
        @AuraEnabled
        public String detailId {get;set;}
        @AuraEnabled
        public String title {get;set;}
        @AuraEnabled
        public String documentId {get;set;}


        public fileInfo(String detailId, String title, String documentId){
            this.detailId  = detailId;
            this.title  = title;
            this.documentId  = documentId;
        }
    }

    private with sharing class ExecWithSharing {
        public List<Client__c> getAccessEnableClients() {
            return [SELECT Id, Name FROM Client__c];
        }
    }

    //Billing Client Confirmed
    @AuraEnabled
    public static String billingClientConfirmed(Billing__c billingObj){

        Billing__c updatedBillingObj = [SELECT Id, Status__c, Approval_From__c, ConfirmedBy__c, ConfirmedDate__c, ApprovedComment__c
                                FROM Billing__c
                                WHERE Id =: billingObj.Id];
        if(updatedBillingObj.Status__c == 'Client Approval'){
            if (Approval.isLocked(updatedBillingObj)) {UpdateStatusWithoutSharingClass.unlockRecords(new List<Billing__c>{updatedBillingObj}, 'Billing__c');}
            UpdateStatusWithoutSharingClass.updateEmailHistory(updatedBillingObj.Id);
            User loginUser = [SELECT Id, Name FROM User WHERE Id = :UserInfo.getUserId()];

            if(updatedBillingObj != null){
                updatedBillingObj.Status__c = CommonConstants.BILLING_STATUS_REVIEWING_BILL;
                updatedBillingObj.Approval_From__c = CommonConstants.FROM_INTERNAL_USER;
                updatedBillingObj.ConfirmedBy__c = loginUser.Id;
                updatedBillingObj.ConfirmedDate__c = Date.today();
                updatedBillingObj.ApprovedComment__c = billingObj.ApprovedComment__c;
            }

            UPDATE updatedBillingObj;
            // 24. 03. 20 Billing PDF 저장 시점 Manager Approval로 변경(BillingTriggerHandler)
            // EmailTemplateController.savePreviewPDF(updatedBillingObj.Id, 'Billing_PDF', 'Billing');
            // Approval Porcess 자동
        if(!Test.isRunningTest()){
            Approval.ProcessSubmitRequest req = new Approval.ProcessSubmitRequest();
            req.setComments('Client Confirm으로 승인된 Billing에서 승인요청이 왔습니다.');
            req.setObjectId(updatedBillingObj.Id);
            Approval.ProcessResult res = Approval.process(req);
            System.debug('req::: ' + req);
            System.debug('res::: ' + res);
            if(!res.isSuccess()){
                System.debug('Approval request failed : ' + res.getErrors()[0].getMessage());
            }
        }
        if (Approval.isLocked(updatedBillingObj)) { UpdateStatusWithoutSharingClass.unlockRecords(new List<Billing__c>{updatedBillingObj}, 'Billing__c');}
            return 'SUCCESS';
        }else{
            return 'Approved already';
        }
    }

    //Billing isFinance check
    @AuraEnabled
    public static Boolean isFinance(String billingId){
        Boolean isFinance = false;

        User u = [SELECT Id, Profile.Name, UserRole.Name FROM User WHERE Id = :UserInfo.getUserId()];

        if (u.Profile.Name.contains('Finance')) {isFinance = true;}

        if (u.Profile.Name.contains('System Administrator')) {
            isFinance = true;
        }

        if (u.Profile.Name.contains('시스템')) {isFinance = true;}
        return isFinance;
    }

     //Billing isFinance check
     @AuraEnabled
     public static Boolean isFinanceUser(String emptyStr){
         Boolean isFinance = false;

         User u = [SELECT Id, Profile.Name, UserRole.Name FROM User WHERE Id = :UserInfo.getUserId()];

         if (u.Profile.Name.contains('Finance')) {isFinance = true;}

         return isFinance;
     }
    //Billing isPlanner check
    @AuraEnabled
    public static Boolean isPlanner(String billingId){
        Boolean isPlanner = false;

        User u = [SELECT Id, Profile.Name, UserRole.Name FROM User WHERE Id = :UserInfo.getUserId()];

        if (u.Profile.Name.contains('Planner')) {isPlanner = true;}

        if (u.Profile.Name.contains('System Administrator')) {
            isPlanner = true;
        }

        if (u.Profile.Name.contains('시스템')) {isPlanner = true;}
        return isPlanner;
    }
    //Billing isBuyer check
    @AuraEnabled
    public static Boolean isBuyer(String billingId){
        Boolean isBuyer = false;

        User u = [SELECT Id, Profile.Name, UserRole.Name FROM User WHERE Id = :UserInfo.getUserId()];

        if (u.Profile.Name.contains('Buyer')) {isBuyer = true;}

        return isBuyer;
    }
    //Billing Client Rejected
    @AuraEnabled
    public static String billingClientRejected(Billing__c billingObj){

        Billing__c updateBillingObj = [SELECT Id, Status__c, Approval_From__c, ConfirmedBy__c, Rejected_Date__c, ClientRejectReason__c
                                FROM Billing__c
                                WHERE Id =: billingObj.Id];
        if(updateBillingObj.Status__c == 'Client Approval'){
            if (Approval.isLocked(updateBillingObj)) {
                UpdateStatusWithoutSharingClass.unlockRecords(new List<Billing__c>{updateBillingObj}, 'Billing__c');
            }
            UpdateStatusWithoutSharingClass.updateEmailHistory(updateBillingObj.Id);
            if(updateBillingObj != null){
                updateBillingObj.Status__c = CommonConstants.BILLING_STATUS_ACTUALIZED;
                updateBillingObj.Approval_From__c = CommonConstants.FROM_INTERNAL_USER;
                updateBillingObj.ConfirmedBy__c = UserInfo.getUserId();
                updateBillingObj.Rejected_Date__c = date.today();
                updateBillingObj.ClientRejectReason__c = billingObj.ClientRejectReason__c;
            }

            UPDATE updateBillingObj;
            return 'SUCCESS';
        }else{
            return 'Approved already';
        }
    }

    public static List<BillingDetail__c> fetchMergedBillingDetails(Set<Id> planIdSet){
        try {
            List<BillingDetail__c> billingDetailList = new List<BillingDetail__c>();
            billingDetailList = [
                SELECT
                        id, name, StartDate__c, EndDate__c, FM_ActualCostNet__c,
                        ActualCost__c, BillingCost__c, PlanCost__c,
                        Billing__c, Credit_Note_Tax__c, BillingYear__c,
                        AgencyCommissionForActual__c, AgencyCommissionForBilling__c,PlanAgencyCommission__c,
                        MediaCommissionForActual__c, MediaCommissionForBilling__c,
                        InvoiceDescription__c, Status__c, IO__c, New_Actual_Cost__c, New_AC_Amount_For_Actual__c, New_MC_Amount_For_Actual__c,
                        MediaPlanDetail__c, MediaPlanDetail__r.Name,
                        ACBillingNumber__c, MCBillingNumber__c, GCBillingNumber__c,
                        ACBillingType__c, MCBillingType__c, GCBillingType__c, CreatedDate,
                        ACBillingTypeFinal__c, ACBillingNumberFinal__c, MCBillingTypeFinal__c, MCBillingNumberFinal__c, GCBillingTypeFinal__c, GCBillingNumberFinal__c, MediaPlan__r.Billed__c,
                        Agency__c, Team__c, BillingType__c, FM_Billed__c, MediaPlan__r.IsMerged__c, MediaPlan__r.Media_Comm_Refundable__c, Media_Comm_Refundable__c, New_Media_Comm_Refundable__c,
                        Credit_Note__c, Comment__c, MediaPlan__r.Campaign__c, MediaProduct__c,
                        FM_Vendor__c, Vendor_Name__c, MediaType__c, FM_Media__c, Media_Name__c , FM_Brand__c, Brand_Name__c, PO_Number__c,
                        MediaPlan__r.MC__c, MediaPlan__r.AC__c, MediaPlan__r.ACType__c, MediaPlan__r.Description__c,
                        Agency_commission_narration__c, Media_cost_narration__c, Billing_CTC__c, IsDigital__c,
                        MediaPlanDetail__r.Vendor__r.Vendor_Code__c, MediaPlanDetail__r.Vendor__r.Name
                FROM
                    BillingDetail__c
                WHERE
                    MediaPlan__c IN :planIdSet
                ORDER BY
                    MediaType__c , Media_Name__c DESC, CreatedDate, StartDate__c, Name
            ];
            System.debug('billingDetailList' + billingDetailList);

            return billingDetailList;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static String getMyAgency(){
        List<String> plannerAgency = new List<String>();
        plannerAgency.add('ESSENCEMEDIACOM');
        plannerAgency.add('MINDSHARE');
        plannerAgency.add('WAVEMAKER');
        User loginUser = [SELECT Id, Name, Division FROM User WHERE Id = :UserInfo.getUserId()];
        if (!plannerAgency.contains(loginUser.Division)){
            return 'All';
        }
        return loginUser.Division;
    }


    //Cancel BillingDetail -> MediaPlan Detail Cancel
    @AuraEnabled
    public static Map<String, Object> cancelBillingDetail(String BillingDetailId, String cancelReason){
        Map<String, Object> resultMap = UpdateStatusWithoutSharingClass.cancelProcess(BillingDetailId, 'BillingDetail__c', cancelReason);

        return resultMap;

    }

    @AuraEnabled
    public static List<fieldWrapper> addWrapper(List<fieldWrapper> existingWrappers, fieldWrapper newWrapper) {
        // 중복 검사
        if (!existingWrappers.contains(newWrapper)) {
            existingWrappers.add(newWrapper);
        }
        return existingWrappers;
    }

    @auraEnabled
    public static List<fieldWrapper> getBillingType(List<String> bdIDS){
        List<fieldWrapper> fwList = new List<fieldWrapper>();
        List<BillingDetail__c> bdList = [SELECT Id, Name, GCBillingType__c, GCBillingTypeFinal__c, ACBillingType__c, ACBillingTypeFinal__c, MCBillingType__c, MCBillingTypeFinal__c, MediaPlan__r.Media_Comm_Refundable__c, Media_Comm_Refundable__c, New_Media_Comm_Refundable__c,
                                                ACBillingNumber__c, MCBillingNumber__c, GCBillingNumber__c, ACBillingNumberFinal__c,  MCBillingNumberFinal__c, GCBillingNumberFinal__c,
                                                Cost_Type__c, Cost_Type_Final__c, AC_Cost_Type__c, AC_Cost_Type_Final__c, MC_Cost_Type__c, MC_Cost_Type_Final__c
                                        FROM    BillingDetail__c
                                        WHERE   Id IN :bdIDS];
        if(bdList.size() > 0){
            String acCostType = bdList[0].AC_Cost_Type__c;
            String acCostTypeFinal = bdList[0].AC_Cost_Type_Final__c;
            String gcCostType = bdList[0].Cost_Type__c;
            String gcCostTypeFinal = bdList[0].Cost_Type_Final__c;
            if((bdList[0].ACBillingTypeFinal__c != null || bdList[0].ACBillingType__c != null)){
                if(String.isNotEmpty(acCostType) && String.isEmpty(acCostTypeFinal)){
                    fieldWrapper fw = new fieldWrapper();
                    if(acCostType == 'GC_AC_T' || acCostType == 'G_GC_AC_T' || acCostType == 'GC_M_AC_M' || acCostType == 'G_GC_M_AC_M' || acCostType == 'GC_T_AC_T'
                    || acCostType == 'G_GC_T_AC_T' || acCostType == 'GC_M_AC_T' || acCostType == 'G_GC_M_AC_T' || acCostType == 'GC_AC_CN_T' || acCostType == 'G_GC_AC_CN_T'
                    || acCostType == 'PNG'){
                        fw.label = bdList[0].ACBillingType__c + ' - Media Cost + Agency Commission';
                        fw.value = bdList[0].ACBillingNumber__c;
                        fwList = addWrapper(fwList, fw);
                    }else{
                        fw.label = bdList[0].ACBillingType__c + ' - Agency Commission';
                        fw.value = bdList[0].ACBillingNumber__c;
                        fwList = addWrapper(fwList, fw);
                    }
                }else if(String.isNotEmpty(acCostType) && String.isNotEmpty(acCostTypeFinal)){
                    fieldWrapper fw = new fieldWrapper();
                    if(acCostTypeFinal == 'GC_AC_T' || acCostTypeFinal == 'G_GC_AC_T' || acCostTypeFinal == 'GC_M_AC_M' || acCostTypeFinal == 'G_GC_M_AC_M' || acCostTypeFinal == 'GC_T_AC_T'
                    || acCostTypeFinal == 'G_GC_T_AC_T' || acCostTypeFinal == 'GC_M_AC_T' || acCostTypeFinal == 'G_GC_M_AC_T' || acCostTypeFinal == 'GC_AC_CN_T' || acCostTypeFinal == 'G_GC_AC_CN_T'
                    || acCostTypeFinal == 'PNG'){
                        fw.label = bdList[0].ACBillingTypeFinal__c + ' - Media Cost + Agency Commission';
                        fw.value = bdList[0].ACBillingNumberFinal__c;
                        fwList = addWrapper(fwList, fw);
                    }else{
                        fw.label = bdList[0].ACBillingTypeFinal__c + ' - Agency Commission';
                        fw.value = bdList[0].ACBillingNumberFinal__c;
                        fwList = addWrapper(fwList, fw);
                    }
                }else{
                    if(String.isNotEmpty(bdList[0].ACBillingNumber__c) && String.isEmpty(bdList[0].ACBillingNumberFinal__c)){
                        fieldWrapper fw = new fieldWrapper();
                        if((String.isNotEmpty(bdList[0].GCBillingNumber__c) && bdList[0].ACBillingNumber__c != bdList[0].GCBillingNumber__c)){
                            fw.label = bdList[0].ACBillingType__c + ' - Agency Commission';
                            fw.value = bdList[0].ACBillingNumber__c;
                            fwList = addWrapper(fwList, fw);
                        }
                        if((String.isNotEmpty(bdList[0].GCBillingNumber__c) && bdList[0].ACBillingNumber__c == bdList[0].GCBillingNumber__c)){
                            fw.label = bdList[0].ACBillingType__c + ' - Media Cost + Agency Commission';
                            fw.value = bdList[0].ACBillingNumber__c;
                            fwList = addWrapper(fwList, fw);
                        }
                    }else if(String.isNotEmpty(bdList[0].ACBillingNumber__c) && String.isNotEmpty(bdList[0].ACBillingNumberFinal__c)){
                        fieldWrapper fw = new fieldWrapper();
                        if((String.isNotEmpty(bdList[0].GCBillingNumberFinal__c) && bdList[0].ACBillingNumberFinal__c != bdList[0].GCBillingNumberFinal__c)){
                            fw.label = bdList[0].ACBillingTypeFinal__c + ' - Agency Commission';
                            fw.value = bdList[0].ACBillingNumberFinal__c;
                            fwList = addWrapper(fwList, fw);
                        }
                        if((String.isNotEmpty(bdList[0].GCBillingNumberFinal__c) && bdList[0].ACBillingNumberFinal__c == bdList[0].GCBillingNumberFinal__c)){
                            fw.label = bdList[0].ACBillingTypeFinal__c + ' - Media Cost + Agency Commission';
                            fw.value = bdList[0].ACBillingNumberFinal__c;
                            fwList = addWrapper(fwList, fw);
                        }
                    }
                }
            }
            if(bdList[0].MCBillingTypeFinal__c != null || bdList[0].MCBillingType__c != null){
                fieldWrapper fw = new fieldWrapper();
                // fw.label = bdList[0].MCBillingTypeFinal__c != null ? bdList[0].MCBillingTypeFinal__c :bdList[0].MCBillingType__c;
                fw.label = (bdList[0].MCBillingTypeFinal__c != null ? bdList[0].MCBillingTypeFinal__c :bdList[0].MCBillingType__c) + ' - Media Commission';
                fw.value = bdList[0].MCBillingNumberFinal__c != null ? bdList[0].MCBillingNumberFinal__c :bdList[0].MCBillingNumber__c;
                fwList = addWrapper(fwList, fw);
            }
            if((bdList[0].GCBillingTypeFinal__c != null || bdList[0].GCBillingType__c != null)){
                if(String.isNotEmpty(gcCostType) && String.isEmpty(gcCostTypeFinal)){
                    fieldWrapper fw = new fieldWrapper();
                    if(gcCostType == 'GC_AC_T' || gcCostType == 'G_GC_AC_T' || gcCostType == 'GC_M_AC_M' || gcCostType == 'G_GC_M_AC_M' || gcCostType == 'GC_T_AC_T'
                    || gcCostType == 'G_GC_T_AC_T' || gcCostType == 'GC_M_AC_T' || gcCostType == 'G_GC_M_AC_T' || gcCostType == 'GC_AC_CN_T' || gcCostType == 'G_GC_AC_CN_T'
                    || gcCostType == 'PNG'){
                        fw.label = bdList[0].GCBillingType__c + ' - Media Cost + Agency Commission';
                        fw.value = bdList[0].GCBillingNumber__c;
                        fwList = addWrapper(fwList, fw);
                    }else{
                        fw.label = bdList[0].GCBillingType__c + ' - Media Cost';
                        fw.value = bdList[0].GCBillingNumber__c;
                        fwList = addWrapper(fwList, fw);
                    }
                }else if(String.isNotEmpty(gcCostType) && String.isNotEmpty(gcCostTypeFinal)){
                    fieldWrapper fw = new fieldWrapper();
                    if(gcCostTypeFinal == 'GC_AC_T' || gcCostTypeFinal == 'G_GC_AC_T' || gcCostTypeFinal == 'GC_M_AC_M' || gcCostTypeFinal == 'G_GC_M_AC_M' || gcCostTypeFinal == 'GC_T_AC_T'
                    || gcCostTypeFinal == 'G_GC_T_AC_T' || gcCostTypeFinal == 'GC_M_AC_T' || gcCostTypeFinal == 'G_GC_M_AC_T' || gcCostTypeFinal == 'GC_AC_CN_T' || gcCostTypeFinal == 'G_GC_AC_CN_T'
                    || gcCostTypeFinal == 'PNG'){
                        fw.label = bdList[0].GCBillingTypeFinal__c + ' - Media Cost + Agency Commission';
                        fw.value = bdList[0].GCBillingNumberFinal__c;
                        fwList = addWrapper(fwList, fw);
                    }else{
                        fw.label = bdList[0].GCBillingTypeFinal__c + ' - Media Cost';
                        fw.value = bdList[0].GCBillingNumberFinal__c;
                        fwList = addWrapper(fwList, fw);
                    }
                }else{
                    if(String.isNotEmpty(bdList[0].GCBillingNumber__c) && String.isEmpty(bdList[0].GCBillingNumberFinal__c)){
                        fieldWrapper fw = new fieldWrapper();
                        if((String.isNotEmpty(bdList[0].ACBillingNumber__c) && bdList[0].ACBillingNumber__c != bdList[0].GCBillingNumber__c)){
                            fw.label = bdList[0].GCBillingType__c + ' - Media Cost';
                            fw.value = bdList[0].GCBillingNumber__c;
                            fwList = addWrapper(fwList, fw);
                        }
                        if((String.isNotEmpty(bdList[0].ACBillingNumber__c) && bdList[0].ACBillingNumber__c == bdList[0].GCBillingNumber__c)){
                            fw.label = bdList[0].GCBillingType__c + ' - Media Cost + Agency Commission';
                            fw.value = bdList[0].GCBillingNumber__c;
                            fwList = addWrapper(fwList, fw);
                        }
                    }else if(String.isNotEmpty(bdList[0].GCBillingNumber__c) && String.isNotEmpty(bdList[0].GCBillingNumberFinal__c)){
                        fieldWrapper fw = new fieldWrapper();
                        if((String.isNotEmpty(bdList[0].ACBillingNumberFinal__c) && bdList[0].ACBillingNumberFinal__c != bdList[0].GCBillingNumberFinal__c)){
                            fw.label = bdList[0].GCBillingTypeFinal__c + ' - Media Cost';
                            fw.value = bdList[0].GCBillingNumberFinal__c;
                            fwList = addWrapper(fwList, fw);
                        }
                        if((String.isNotEmpty(bdList[0].ACBillingNumberFinal__c) && bdList[0].ACBillingNumberFinal__c == bdList[0].GCBillingNumberFinal__c)){
                            fw.label = bdList[0].GCBillingTypeFinal__c + ' - Media Cost + Agency Commission';
                            fw.value = bdList[0].GCBillingNumberFinal__c;
                            fwList = addWrapper(fwList, fw);
                        }
                    }
                }
                
            }
        }



        System.debug('fwList ::: ' + fwList);
        if(fwList.size() > 0){
            return fwList;
        }else{
            return null;
        }
    }

    @AuraEnabled
    public static List<SortWrapper> getSortList(){
        SortingList__mdt slList = [SELECT Label ,MDFSortingList__c, BillingTabSortingList__c FROM SortingList__mdt WHERE Label ='FieldList'];
        List<String> mdfSortList = new List<String>();
        String splitString = slList.BillingTabSortingList__c;
        if(splitString != null && splitString != ''){
            mdfSortList = splitString.split(',');
        }
        List<SortWrapper> swList = new List<SortWrapper>();
        Map<String, Schema.SObjectField> apiFieldMap = Schema.BillingDetail__c.SObjectType.getDescribe().fields.getMap();
        for(String apiName : apiFieldMap.keySet()){
            Schema.SobjectField fieldResult = apiFieldMap.get(apiName);
            for(String field : mdfSortList){
                if(fieldResult.getDescribe().getName().equals(field)){
                    SortWrapper sw = new SortWrapper();
                    sw.Label = fieldResult.getDescribe().getLabel();
                    sw.Value = field;
                    swList.add(sw);
                }
            }
        }
        return swList;
    }

    @auraEnabled
    public static String CancelBilling(String recordId, String comment){
        Savepoint sp = Database.setSavepoint();
        try {
            Billing__c updatedBillingObj = [SELECT Id, Status__c, Approval_From__c, ConfirmedBy__c, ConfirmedDate__c, ApprovedComment__c, IsCanceled__c
                                FROM Billing__c
                                WHERE Id =: recordId];

            if (Approval.isLocked(updatedBillingObj)) {UpdateStatusWithoutSharingClass.unlockRecords(new List<Billing__c>{updatedBillingObj}, 'Billing__c');}
            UpdateStatusWithoutSharingClass.updateEmailHistory(updatedBillingObj.Id);
            User loginUser = [SELECT Id, Name FROM User WHERE Id = :UserInfo.getUserId()];

            if(updatedBillingObj != null){
                updatedBillingObj.Status__c = CommonConstants.BILLING_STATUS_REVIEWING_BILL;
                updatedBillingObj.Approval_From__c = CommonConstants.FROM_INTERNAL_USER;
                updatedBillingObj.ConfirmedBy__c = loginUser.Id;
                updatedBillingObj.ConfirmedDate__c = Date.today();
                updatedBillingObj.ApprovedComment__c = comment;
                updatedBillingObj.IsCanceled__c = true;
            }
            
            UPDATE updatedBillingObj;

            if(!Test.isRunningTest()){
                Approval.ProcessSubmitRequest req = new Approval.ProcessSubmitRequest();
                req.setComments('Billing Cancel 요청이 왔습니다. 승인페이지에서 Reject 버튼을 누르셔야 Cancel 처리 됩니다.');
                req.setObjectId(updatedBillingObj.Id);
                Approval.ProcessResult res = Approval.process(req);
                System.debug('req::: ' + req);
                System.debug('res::: ' + res);
                if(!res.isSuccess()){
                    System.debug('Approval request failed : ' + res.getErrors()[0].getMessage());
                }
            }
            if (Approval.isLocked(updatedBillingObj)) {UpdateStatusWithoutSharingClass.unlockRecords(new List<Billing__c>{updatedBillingObj}, 'Billing__c');}

            List<BillingDetail__c> bdList = [SELECT Id, Name, BillingCanceled__c, Billing__c FROM BillingDetail__c WHERE Billing__c =:updatedBillingObj.Id];
            System.debug('bdList ::: ' + JSON.serialize(bdList));
            List<BillingDetail__c> updateBdList = new List<BillingDetail__c>();
            for(BillingDetail__c bd : bdList){
                bd.BillingCanceled__c = true;
                updateBdList.add(bd);
            }
            System.debug('Update BD List ::: ' + JSON.serialize(updateBdList));
            update updateBdList;

            return 'Success';

        } catch (Exception e) {
            System.debug('error : ' + e.getMessage() + ' line : ' + e.getLineNumber());
            Database.rollback(sp);
            return 'Error_' + e.getMessage();
        }
    }

    private static void CreateBillingHistory(List<BillingDetail__c> billingDetails){
        Set<String> bdIds = new Set<String>();
        for(BillingDetail__c bd : billingDetails){
            bdIds.add(bd.Id);
        }
        System.debug('BD Ids ::: ' + bdIds);
        List<BillingDetail__c> newBdList = [SELECT Id, Name, ACBillingNumber__c, MCBillingNumber__c, GCBillingNumber__c, ACBillingNumberFinal__c,
                                            MCBillingNumberFinal__c, GCBillingNumberFinal__c, ACConversationID__c, MCConversationID__c, GCConversationID__c, 
                                            ACConversationIDFinal__c, GCConversationIDFinal__c, MCConversationIDFinal__c, AC_Cost_Type__c, AC_Cost_Type_Final__c, MC_Cost_Type__c, MC_Cost_Type_Final__c,
                                            MinusConversationID__c, ACMinusConversationID__c, MCMinusConversationID__c, GCMinusConversationID__c,
                                            Cost_Type__c, Cost_Type_Final__c, FM_CampaignName__c, billing__r.name, billing__r.IsCanceled__c, Credit_Note__c,
                                            New_Actual_Cost__c, ActualCost__c, New_AC_Amount_For_Actual__c, AgencyCommissionForActual__c,PlanAgencyCommission__c, New_MC_Amount_For_Actual__c, 
                                            MediaCommissionForActual__c
                                            FROM BillingDetail__c
                                            WHERE Id IN :bdIds];
        System.debug('new BD List ::: ' + newBdList);
        List<Billing_History__c> bhList = new List<Billing_History__c>();
        List<BillingDetail__c> updateBdList = new List<BillingDetail__c>();
        for(BillingDetail__c bd : newBdList){            
            Billing_History__c bh = new Billing_History__c();
            bh.Name = 'Billing Cancel_' + bd.Name + '_' + String.valueOf(date.today());
            bh.Billing__c = bd.Billing__c;
            bh.Billing_Detail__c = bd.Id;
            bh.Billing_Detail_NO__c = bd.Name;
            bh.Billing_No__c = bd.Billing__r.Name;
            bh.Campaign_Name__c = bd.FM_CampaignName__c;
            bh.Cost_Type__c = bd.Cost_Type__c;
            bh.Cost_Type_Final__c = bd.Cost_Type_Final__c;
            bh.AC_Cost_Type__c = bd.AC_Cost_Type__c;
            bh.AC_Cost_Type_Final__c = bd.AC_Cost_Type_Final__c;
            bh.MC_Cost_Type__c = bd.MC_Cost_Type__c;
            bh.MC_Cost_Type_Final__c = bd.MC_Cost_Type_Final__c;
            bh.isCreditNote__c = bd.Credit_Note__c;            
            bh.AC_Amount_For_Actual__c = (bd.New_AC_Amount_For_Actual__c != null && bd.New_AC_Amount_For_Actual__c != 0) ? bd.New_AC_Amount_For_Actual__c : bd.AgencyCommissionForActual__c;
            bh.Actual_Cost__c = (bd.New_Actual_Cost__c != null && bd.New_Actual_Cost__c != 0) ? bd.New_Actual_Cost__c : bd.ActualCost__c;
            bh.MC_Amount_For_Actual__c = (bd.New_MC_Amount_For_Actual__c != null && bd.New_MC_Amount_For_Actual__c != 0) ? bd.New_MC_Amount_For_Actual__c : bd.MediaCommissionForActual__c;
            bh.AC_Billing_Number__c = bd.ACBillingNumber__c;
            bh.AC_Billing_Number_Final__c =  bd.ACBillingNumberFinal__c;
            bh.ACConversationID_Final__c = bd.ACConversationIDFinal__c;
            bh.ACMinusConversationID__c = bd.ACMinusConversationID__c;
            bh.AC_Conversation_ID__c = bd.ACConversationID__c;
            bh.GC_Billing_Number__c = bd.GCBillingNumber__c;
            bh.GC_Billing_Number_Final__c = bd.GCBillingNumberFinal__c;
            bh.GCConversationID_Final__c = bd.GCConversationIDFinal__c;
            bh.GCMinusConversationID__c = bd.GCMinusConversationID__c;
            bh.GC_Conversation_ID__c = bd.GCConversationID__c;
            bh.MC_Billing_Number__c = bd.MCBillingNumber__c;
            bh.MC_Billing_Number_Final__c = bd.MCBillingNumberFinal__c;
            bh.MCConversationID_Final__c = bd.MCConversationIDFinal__c;
            bh.MCMinusConversationID__c = bd.MCMinusConversationID__c;
            bh.MC_Conversation_ID__c = bd.MCConversationID__c;
            bh.MinusConversationID__c = bd.MinusConversationID__c;
            System.debug('bh ::: ' + bh);
            bhList.add(bh);
        }
        insert bhList;

        // for(BillingDetail__c bd : newBdList){
        //     bd.ACBillingNumber__c = '';
        //     bd.MCBillingNumber__c = '';
        //     bd.GCBillingNumber__c = '';
        //     bd.ACBillingNumberFinal__c = '';
        //     bd.MCBillingNumberFinal__c = '';
        //     bd.GCBillingNumberFinal__c = '';
        //     bd.ACConversationID__c = '';
        //     bd.MCConversationID__c = '';
        //     bd.GCConversationID__c = '';
        //     bd.ACConversationIDFinal__c = '';
        //     bd.MCConversationIDFinal__c = '';
        //     bd.GCConversationIDFinal__c = '';
        //     bd.MinusConversationID__c = '';
        //     bd.ACMinusConversationID__c = '';
        //     bd.MCMinusConversationID__c = '';
        //     bd.GCMinusConversationID__c = '';
        //     bd.Cost_Type__c = '';
        //     bd.Cost_Type_Final__c = '';
        //     bd.AC_Cost_Type__c = '';
        //     bd.AC_Cost_Type_Final__c = '';
        //     bd.MC_Cost_Type__c = '';
        //     bd.MC_Cost_Type_Final__c = '';
        //     updateBdList.add(bd);
        // }

        // update updateBdList;
        
    }



    public class SortWrapper{
        @AuraEnabled public String Label {get;set;}
        @AuraEnabled public String Value {get;set;}
    }

    public class fieldWrapper{
        @auraEnabled public String label{get;set;}
        @auraEnabled public String value{get;set;}

        public Boolean equals(Object obj) {
            if (obj instanceof fieldWrapper) {
                fieldWrapper other = (fieldWrapper) obj;
                return this.label == other.label && this.value == other.value;
            }
            return false;
        }

        public Integer hashCode() {return (this.label + this.value).hashCode();}
    }

    public class MediaPlanDetailSumWrapper {
        @AuraEnabled
        public Id mediaPlanId {get;set;}

        @AuraEnabled
        public Decimal sumOfActualCost {get;set;}

        @AuraEnabled
        public Decimal sumOfACAmount {get;set;}

        @AuraEnabled
        public Decimal sumOfMCAmount {get;set;}

        @AuraEnabled
        public Decimal sumOfAgencyCommission {get;set;}

        @AuraEnabled
        public Decimal planGrossCost {get;set;}

        @AuraEnabled
        public Decimal planAgencyCommission {get;set;}

        @AuraEnabled
        public Decimal planMediaCommission {get;set;}

        public MediaPlanDetailSumWrapper(){}
        public MediaPlanDetailSumWrapper(Id mediaPlanId,
                                         Decimal sumOfActualCost, Decimal sumOfACAmount, Decimal sumOfMCAmount, Decimal sumOfAgencyCommission,
                                         Decimal planGrossCost, Decimal planAgencyCommission, Decimal planMediaCommission){
            this.mediaPlanId            = mediaPlanId;
            this.sumOfActualCost        = sumOfActualCost;
            this.sumOfACAmount          = sumOfACAmount;
            this.sumOfMCAmount          = sumOfMCAmount;
            this.sumOfAgencyCommission  = sumOfAgencyCommission;
            this.planGrossCost          = planGrossCost;
            this.planAgencyCommission   = planAgencyCommission;
            this.planMediaCommission    = planMediaCommission;
        }
    }
}