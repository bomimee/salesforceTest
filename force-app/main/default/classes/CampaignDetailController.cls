/**
 * @description       :
 * @author            : Geonsang.Park@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 02-13-2026
 * @last modified by  : JangJunHee
**/

public with sharing class CampaignDetailController {

    // 2025.12.29 추가 edit campaign able user 여부 확인
    @AuraEnabled
    public static Boolean checkIsCampaignEditUser(){
        List<PermissionSetAssignment> psaList = new List<PermissionSetAssignment>();
        psaList = [
            SELECT AssigneeId
            FROM PermissionSetAssignment
            WHERE PermissionSet.Name = 'Campaign_Edit_Able_User_Set' 
                AND AssigneeId = :UserInfo.getUserId()
        ];

        if (psaList.size() > 0) {
            return true;
        }else{
            return false;
        }
    }


    // 2025.12.18 추가 campaign mediaPlan 가져오기
    @AuraEnabled
    public static List<MediaPlan__c> getMediaPlanList(String campaignId) {
        return [
            SELECT  
                Client__c, Product__c, Media__c, MediaVendorMapping__c, Vendor__c, Campaign__c, MaterialForm__c,
                MediaType__c, StartDate__c, EndDate__c, Agency__c, Team__c, MediaSubtype__c, CTC__c, Quantity__c,
                NewMediaType__c, NewMediaTypeId__c, DigitalMediaName__c, MediaGross__c, MediaNet__c,
                MediaProduct__c, AgencyCommission__c, ACType__c, AC__c, Category__c, GrossCost__c,
                Partner__c, PartnerAmount__c, PartnerType__c, InitGrossCost__c,
                Position__c, TotalActualCost__c, DigitalChannel__c, Description__c, MediaCommission__c, MC__c, Media_Comm_Refundable__c
            FROM    MediaPlan__c
            WHERE   Campaign__c = :campaignId
        ];
    }

    /**
     * Get picklist values
     */
    @AuraEnabled
    public static List<String> getPicklist(String sObjName, String fieldName) {
        return Commons.fetchPicklist(sObjName, fieldName);
    }

    @AuraEnabled
    public static String authorityCheck(String campaignId) {
        List<Campaign__c> campaignList = [SELECT Client__c FROM Campaign__c WHERE Id = :campaignId];
        if (campaignList.isEmpty()) {
            return 'ERROR';
        }
        List<Client__c> clientList = [SELECT Id FROM Client__c WHERE Id = :campaignList[0].Client__c];
        if (clientList.isEmpty()) {
            return 'ERROR';
        }
        return 'SUCCESS';
    }

    @AuraEnabled
    public static List<MediaType__C> getMediaType(String sObjName, String fieldName) {
        // 2023-10-04 삭제
        // List<AggregateResult> mt = [SELECT name FROM MediaType__c GROUP BY name ORDER BY name];
        // String mtName = '';
        // for(AggregateResult ar : mt){
        //     mtName += ar;
        // }
        // return mt;
        return Commons.getMediaType();
    }

    @AuraEnabled
    public static List<MediaSubtype__c> getMediaSubtypeWithMediaType(String mediaTypeName) {
        List<MediaSubtype__c> subTypesList = [SELECT Id, Name FROM MediaSubtype__c
                                            WHERE MediaType__r.Name = :mediaTypeName
                                            ORDER BY Name];
        return subTypesList;
    }

    @AuraEnabled
    public static List<String> getPlanStatus() {
        Schema.DescribeFieldResult planStatusList = MediaPlan__c.Status__c.getDescribe();
        List<Schema.PicklistEntry> planStatusValues = planStatusList.getPicklistValues();

        Schema.DescribeFieldResult detailStatusList = MediaPlanDetail__c.Status__c.getDescribe();
        List<Schema.PicklistEntry> detailStatusValues = detailStatusList.getPicklistValues();

        Set<String> uniqueStatusValues = new Set<String>();
        for (Schema.PicklistEntry planStatus : planStatusValues) {
            uniqueStatusValues.add(planStatus.getLabel());
        }
        for (Schema.PicklistEntry detailStatus : detailStatusValues) {
            uniqueStatusValues.add(detailStatus.getLabel());
        }
        List<String> uniqueStatusList = new List<String>(uniqueStatusValues);

        return uniqueStatusList;
    }

    @AuraEnabled
    public static List<String> getFeePlanStatus() {
        Schema.DescribeFieldResult planStatusList = MediaPlan__c.Status__c.getDescribe();
        List<Schema.PicklistEntry> planStatusValues = planStatusList.getPicklistValues();

        Set<String> feeStatus = new Set<String>();
        for (Schema.PicklistEntry planStatus : planStatusValues) {
            feeStatus.add(planStatus.getLabel());
        }
        List<String> feeStatusList = new List<String>(feeStatus);

        return feeStatusList;
    }

    @AuraEnabled
    public static List<String> getDetailStatus() {
        Schema.DescribeFieldResult detailStatusList = MediaPlanDetail__c.Status__c.getDescribe();
        List<Schema.PicklistEntry> detailStatusValues = detailStatusList.getPicklistValues();

        Set<String> uniqueStatusValues = new Set<String>();
        for (Schema.PicklistEntry detailStatus : detailStatusValues) {
            uniqueStatusValues.add(detailStatus.getLabel());
        }
        List<String> uniqueStatusList = new List<String>(uniqueStatusValues);

        return uniqueStatusList;
    }

    /**
     * Save
     */
    @AuraEnabled
    public static Campaign__c save(Campaign__c campaignObj, String strMediaPlanList, Estimate__c estimateObj, String strAgency, String strPlanDetailList){
        if (String.isNotEmpty(CommonUtils.getExistingCampaignName(campaignObj.Id)) &&
            CommonUtils.getExistingCampaignName(campaignObj.Id) != campaignObj.Name ){
            if (String.isEmpty(CommonUtils.IsduplicatedCampaignName(campaignObj.Name))) {
                throw new AuraHandledException('Campaign Name is duplicated.');
            }
        }

        List<String> availableChangePlanStatusList = new List<String>();
        availableChangePlanStatusList = new List<String> {
            CommonConstants.MEDIA_PLAN_STATUS_DRAFT,
            CommonConstants.MEDIA_PLAN_STATUS_ESTIMATE,
            CommonConstants.MEDIA_PLAN_STATUS_REVISING
        };

        List<MediaPlan__c> mediaPlanList = new List<MediaPlan__c>();
        List<MediaPlan__c> mediaPlanListSet = new List<MediaPlan__c>();
        if (String.isNotBlank(strMediaPlanList)) {
            mediaPlanListSet = (List<MediaPlan__c>) JSON.deserialize(strMediaPlanList, List<MediaPlan__c>.class);
            for(MediaPlan__c mediaPlan : mediaPlanListSet) {
                if(!Approval.isLocked(mediaPlan.Id)) {
                    mediaPlanList.add(mediaPlan);
                }
            }
        }
        
        // Update Campaign
        Commons.campaignAutoEdit(campaignObj, mediaPlanList);
        update campaignObj;

        // ---------------- Media Plan ----------------
        Map<Id, List<MediaPlan__c>> estimateForTotalAmountMap = new Map<Id, List<MediaPlan__c>>();

        // Existing Media Plan
        List<MediaPlan__c> existsMediaPlanList = [SELECT Id, Media__c, MediaType__c, MediaSubtype__c, Status__c FROM MediaPlan__c WHERE Campaign__c = :campaignObj.Id];
        Map<Id, MediaPlan__c> existsMediaPlanMap = new Map<Id, MediaPlan__c>(existsMediaPlanList);

        for (MediaPlan__c mediaPlanObj : mediaPlanList) {
            if (mediaPlanObj.Id != null) {
                // For updates, (Media__c, MediaType__c, Status_c) are not updated
                MediaPlan__c existsMediaPlanObj = existsMediaPlanMap.get(mediaPlanObj.Id);
                if (existsMediaPlanObj != null) {
                    mediaPlanObj.MediaType__c = existsMediaPlanObj.MediaType__c;
                    mediaPlanObj.MediaSubtype__c = existsMediaPlanObj.MediaSubtype__c;
                }

                // media plan gross cost = init gross cost, when only media plan status in ('Draft', 'Estimate', 'Revising')
                if (availableChangePlanStatusList.contains(mediaPlanObj.Status__c)){
                    // if ( CommonUtils.nullToZero(mediaPlanObj.GrossCost__c) == 0){
                    //     mediaPlanObj.InitGrossCost__c = mediaPlanObj.AgencyCommission__c;
                    // }else{
                    //     mediaPlanObj.InitGrossCost__c = mediaPlanObj.GrossCost__c;
                    // }
                    // 2023-11-21
                    mediaPlanObj.InitGrossCost__c = CommonUtils.nullToZero(mediaPlanObj.GrossCost__c) + CommonUtils.nullToZero(mediaPlanObj.AgencyCommission__c);
                }
            }
            mediaPlanObj.IsChecked__c = false;

            if (String.isNotBlank(mediaPlanObj.Estimate__c)
                && mediaPlanObj.Estimate__r.Status__c == CommonConstants.ESTIMATE_STATUS_CREATING_PLAN) {
                    if(mediaPlanObj.Status__c == CommonConstants.MEDIA_PLAN_STATUS_IN_PROGRESS){
                        continue;
                    }else{
                        mediaPlanObj.Status__c = CommonConstants.MEDIA_PLAN_STATUS_ESTIMATE;
                    }
            }

            // TODO : Set Estimate Total Amount
            if (String.isNotBlank(mediaPlanObj.Estimate__c)) {
                if (estimateForTotalAmountMap.containsKey(mediaPlanObj.Estimate__c)) {
                    estimateForTotalAmountMap.get(mediaPlanObj.Estimate__c).add(mediaPlanObj);
                } else {
                    estimateForTotalAmountMap.put(mediaPlanObj.Estimate__c, new List<MediaPlan__c> {mediaPlanObj});
                }
            }

            // if (!mediaPlanSet.contains(mediaPlanObj.MediaType__c)) {
            //     mediaPlanSet.add(mediaPlanObj.MediaType__c);
            // }
        }

        String errMsg = CampaignDetailController.setMatchVendorMapping(mediaPlanList);
        if (String.isNotBlank(errMsg)) {
            return new Campaign__c(Name=errMsg);
        }

        if (!mediaPlanList.isEmpty()) {
            UPDATE mediaPlanList;
        }
        // ---------------- Media Plan ----------------

        // ---------------- Media Plan Detail ----------------
        List<MediaPlan__c> tempPlanList = new List<MediaPlan__c>();
        List<MediaPlanDetail__c> planDetailList = new List<MediaPlanDetail__c>();
        if (String.isNotBlank(strPlanDetailList)) {
            planDetailList = (List<MediaPlanDetail__c>) JSON.deserialize(strPlanDetailList, List<MediaPlanDetail__c>.class);
        }
        if (!planDetailList.isEmpty()) {
            UPDATE planDetailList;
        }
        // ---------------- Media Plan Detail ----------------

        // ---------------- Estimate ----------------
        if (estimateObj != null && String.isNotBlank(estimateObj.Id)) {
            Estimate__c updEstimateObj = new Estimate__c(Id=estimateObj.Id);
            List<String> updEstimateFields = new List<String> {'Comments__c','ShowTax__c','TaxRate__c','PreparedBy__c','PreparedDate__c','Pattern__c', 
                                                                'PONo__c','Contact__c', 'TotalAndTax__c','Employee__c','VAT__c','PDF_Field1__c'
                                                                ,'PDF_Field2__c','PDF_Field3__c','PDF_Field4__c','PDF_Field5__c','PDF_Field6__c','PDF_Field7__c'
                                                                ,'PDF_Field8__c','PDF_Field_Value1__c' ,'PDF_Field_Value2__c','PDF_Field_Value3__c','PDF_Field_Value4__c'
                                                                ,'PDF_Field_Value5__c','PDF_Field_Value6__c','PDF_Field_Value7__c','PDF_Field_Value8__c'};
            for (String updEstimateField : updEstimateFields) {
                updEstimateObj.put(updEstimateField, estimateObj.get(updEstimateField));
            }
            if (estimateObj.Status__c == 'Client Approval') {
                updEstimateObj.ConfirmedDate__c = estimateObj.ConfirmedDate__c;
            }
            //UPDATE updEstimateObj;
            UpdateStatusWithoutSharingClass.updateLockedEstimate(new List<Estimate__c>{updEstimateObj});
        }

        Currency__c currencyObj = [SELECT CurrencyDisplayUnit__c FROM Currency__c WHERE Id = :campaignObj.Currency__c];
        Decimal totalCmpEstimateAmount = totalAutoEdit(estimateForTotalAmountMap, campaignObj.ExchangeRate__c, Integer.valueOf(currencyObj.CurrencyDisplayUnit__c));

        // latest campaign
        Campaign__c newestCampaign = getCampaignInfoAndRelsSort(campaignObj.Id,'');
        return newestCampaign;
    }

    @AuraEnabled
    public static String deleteCampaign(String campaignId) {
        List<MediaPlan__c> mediaPlanList = [SELECT Id FROM MediaPlan__c WHERE Campaign__c = :campaignId];
        if (!mediaPlanList.isEmpty()) {
            return 'Because there is related media plan, it can not be deleted.';
        }

        DELETE new Campaign__c(Id = campaignId);
        return 'SUCCESS';
    }

    /**
     * Campaign 관련 데이터 조회
     */
    // @AuraEnabled
    // public static Campaign__c getCampaignInfoAndRels(Id campaignId) {
    //     Campaign__c campaignObj = [
    //         SELECT
    //             Id,                     Name,
    //             RecordTypeId,           SelectedMediaType__c,
    //             Client__c,              Client__r.Name,
    //             Product__c,             Product__r.Name,
    //             Cancel__c,              RecordType.Name,
    //             BuyingBriefNo__c,       Status__c,
    //             CampaignBudget__c,      Currency__c,
    //             ExchangeRate__c,        ForeignCurrencyRate__c,
    //             StartDate__c,           EndDate__c,
    //             CTC__c,                 TotalMediaNet__c,
    //             Balance__c,             LoginUserRole__c,
    //             Agency__c,              Team__c,
    //             Currency__r.Name,       Client__r.Tax__c,
    //             OwnerId,                Client__r.QuotationSelectedFields__c,
    //             Client__r.TaxType__c,   Client__r.TradingType__c,
    //             Owner.Email,            Owner.Name,
    //         (
    //             SELECT
    //                 Id,                     Name,                   MediaType__c,           NewMediaType__c,
    //                 Client__c,              Product__c,             Description__c,         StartDate__c,
    //                 EndDate__c,             Media__c,               MediaVendorMapping__c,
    //                 Vendor__c,              MediaNet__c,            MediaGross__c,          MC__c,
    //                 ACType__c,              AC__c,                  AgencyCommission__c,    GrossCost__c,
    //                 FM_ClientDetail__c,     UnitPrice__c,           Quantity__c,            MediaProduct__c,
    //                 Position__c,            MaterialForm__c,        FM_ClientName__c,       InitGrossCost__c,
    //                 FM_MediaDetail__c,      FM_MediaName__c,        OpenGrossCost__c,       IsMerged__c,
    //                 FM_VendorDetail__c,     FM_VendorName__c,       Campaign__c,
    //                 Agency__c, Team__c,     Estimate__c,            Status__c,              Media__r.Name,
    //                 Cancel__c,              Billed__c,              IO__c,                  MediaSubtype__c,
    //                 EstimateHistory__c,     IsChecked__c,           Partner__c,             Vendor__r.Name,
    //                 MediaCommission__c,     AddForBilling__c,       PartnerAmount__c,
    //                 Material__c,            IsRevising__c,          EstimateStatus__c,      TaxBillingType__c,
    //                 MediaVendorMapping__r.Name,                     MediaVendorMapping__r.Media__c,
    //                 MediaVendorMapping__r.MediaVendor__c,           NewMediaTypeId__c,
    //                 Estimate__r.Name,       Estimate__r.Status__c,  Estimate__r.AgencyName__c, IO__r.IO_Status__c,
    //                 IO__r.Name,             CTC__c,                 Category__c,            PartnerType__c,
    //                 DigitalChannel__c,     DigitalMediaName__c,     ExistsPlanDetail__c,    Media__r.MasterMediaName__c
    //             FROM
    //                 MediaPlans__r
    //             ORDER BY
    //                 Name Desc
    //         )
    //         FROM
    //             Campaign__c
    //         WHERE
    //             Id = :campaignId
    //     ];
    //     return campaignObj;
    // }

    /**
     * Campaign 관련 데이터 조회
     */
    @AuraEnabled
    public static Campaign__c getCampaignInfoAndRelsSort(Id campaignId, String isOrderBy) {
        if(String.isNotBlank(isOrderBy)){
            isOrderBy = isOrderBy.removeEnd(', ');
        }
        String strSql = 'SELECT \n ';
        strSql += 'Id,Name,RecordTypeId,SelectedMediaType__c,Client__c,Client__r.Name,Product__c,Product__r.Name,Cancel__c,RecordType.Name, \n ';
        strSql += 'BuyingBriefNo__c,Status__c,CampaignBudget__c,Currency__c,ExchangeRate__c,ForeignCurrencyRate__c,StartDate__c,EndDate__c, \n ';
        strSql += 'CTC__c,TotalMediaNet__c,Balance__c,LoginUserRole__c,Agency__c,Team__c,Currency__r.Name,Client__r.Tax__c,OwnerId,Client__r.QuotationSelectedFields__c, \n ';
        strSql += 'Client__r.TaxType__c,Client__r.TradingType__c,Owner.Email,Owner.Name, Disposed__c, \n';
        strSql += '( \n ';
        strSql += ' SELECT \n ';
        strSql += '     Id,Name,MediaType__c,NewMediaType__c,Client__c,Product__c,Description__c,StartDate__c, Row_Order__c, \n ';
        strSql += '     EndDate__c,Media__c,MediaVendorMapping__c,Vendor__c,MediaNet__c,MediaGross__c,MC__c, Media__r.Media_Type__r.ViewType__c, \n ';
        strSql += '     ACType__c,AC__c,AgencyCommission__c,GrossCost__c,FM_ClientDetail__c,UnitPrice__c,Quantity__c,MediaProduct__c, \n ';
        strSql += '     Position__c,MaterialForm__c,FM_ClientName__c,InitGrossCost__c,FM_MediaDetail__c,FM_MediaName__c,OpenGrossCost__c,IsMerged__c,\n ';
        strSql += '     FM_VendorDetail__c,FM_VendorName__c,Campaign__c,Agency__c,Team__c,Estimate__c,Status__c,Media__r.Name, \n ';
        strSql += '     Cancel__c,Billed__c,IO__c,MediaSubtype__c,EstimateHistory__c,IsChecked__c,Partner__c,Vendor__r.Name, Media__r.MediaType__c, \n ';
        strSql += '     MediaCommission__c,AddForBilling__c,PartnerAmount__c,Material__c,IsRevising__c,EstimateStatus__c,TaxBillingType__c, \n ';
        strSql += '     MediaVendorMapping__r.Name,MediaVendorMapping__r.Media__c,MediaVendorMapping__r.MediaVendor__c,NewMediaTypeId__c, MediaVendorMapping__r.IsSkipBuying__c, MediaVendorMapping__r.MediaVendor__r.IsSkipBuying__c, \n ';
        strSql += '     Estimate__r.Name,Estimate__r.Status__c,Estimate__r.AgencyName__c,IO__r.IO_Status__c,IO__r.Name,CTC__c,Category__c,PartnerType__c, \n ';
        strSql += '     DigitalChannel__c,DigitalMediaName__c,ExistsPlanDetail__c,Media__r.MasterMediaName__c, Media_Comm_Refundable__c \n ';
        strSql += ' FROM \n ';
        strSql += '     MediaPlans__r \n ';
        if(String.isNotBlank(isOrderBy)){
            strSql += '\n ORDER BY ' + isOrderBy + '\n ';
        }else{
            strSql += '\n ORDER BY Name desc \n' ;
        }
        strSql += ') \n ';
        strSql += 'FROM \n';
        strSql += '    Campaign__c \n';
        strSql += 'WHERE \n ';
        strSql += '    Id = :campaignId';
        System.debug('strSql ::: ' + strSql);
        Campaign__c cmp = Database.Query(strSql);
        return cmp;
    }

    // @AuraEnabled
    // public static Estimate__c getEstimateInfoAndRelsByCampId(Id campaignId) {
    //     List<Estimate__c> estimateList = [SELECT Id FROM Estimate__c WHERE Campaign__c = :campaignId ORDER BY Name desc];
    //     if (estimateList.isEmpty()) {
    //         return null;
    //     }
    //     return getEstimateInfoAndRelsByEstimateId(estimateList[0].Id);
    // }

    @AuraEnabled
    public static Estimate__c getEstimateInfoAndRelsByCampIdSort(Id campaignId, String isOrderBy) {
        if(String.isEmpty(isOrderBy)){
            isOrderBy = '';
        }
        List<Estimate__c> estimateList = [SELECT Id FROM Estimate__c WHERE Campaign__c = :campaignId ORDER BY Name desc];
        if (estimateList.isEmpty()) {
            return null;
        }
        return getEstimateInfoAndRelsByEstimateIdSort(estimateList[0].Id, isOrderBy);

    }

    // @AuraEnabled
    // public static Estimate__c getEstimateInfoAndRelsByEstimateId(Id estimateId) {
    //     Estimate__c estimateObj = [
    //         SELECT
    //             Id,Name,Campaign__c,Campaign__r.Client__c,Campaign__r.OwnerId,Campaign__r.Owner.Name,Status__c,Version__c,EstimateCreatedDate__c,EstimateCreated__c,Comments__c,PONo__c,
    //             TotalMediaCost__c,TotalMediaNetCost__c,TotalACAmount__c,Total__c,TotalAndTax__c,TaxRate__c,PreparedBy__c,PreparedBy__r.Name, ClientRejectReason__c, ApprovedComment__c, ManagerApprovalStatus__c,
    //             PreparedDate__c,ConfirmedDate__c,ShowTax__c,ConfirmedBy__c,ConfirmedBy__r.Name,Pattern__c,
    //             Employee__c, Employee__r.Name,
    //             AgencyName__c,Contact__c,Contact__r.Name,Client_Approval__c,Myself__c,Approval_Status__c, EmailSent__c, Campaign__r.Client__r.QuotationSelectedFields__c,Client_Approval_By__c, Client_Approval_Date__c,
    //             (
    //                 SELECT
    //                     Id,Name,Status__c,Cancel__c,MediaType__c,Media__c,Media__r.Name,MediaVendorMapping__c,NewMediaType__c,NewMediaTypeId__c,
    //                     MediaVendorMapping__r.Name,MediaVendorMapping__r.MediaVendor__c,MediaVendorMapping__r.Media__c,StartDate__c,EndDate__c, Media__r.MasterMediaName__c,
    //                     Estimate__c,Estimate__r.Name,Estimate__r.Status__c,Description__c, InitGrossCost__c,
    //                     MediaGross__c,MC__c,MediaNet__c,ACType__c,AC__c,MediaSubtype__c, IsMerged__c, MediaProduct__c,
    //                     AgencyCommission__c,GrossCost__c,Position__c,ExistsPlanDetail__c, TaxBillingType__c,
    //                     MediaCommission__c,  IsRevising__c, EstimateStatus__c,
    //                     IO__c,IO__r.Name, CTC__c,Category__c, Vendor__c, Vendor__r.Name, IO__r.IO_Status__c
    //                 FROM
    //                     MediaPlan__r
    //                 ORDER BY
    //                     Name desc
    //             ),
    //             (
    //                 SELECT
    //                     Id,Name,CreatedDate
    //                 FROM
    //                     Attachments
    //                 ORDER BY
    //                     CreatedDate desc
    //             ),
    //             (
    //                 SELECT
    //                     ContentDocument.LatestPublishedVersionId,
    //                     ContentDocument.LatestPublishedVersion.PathOnClient,
    //                     ContentDocument.LatestPublishedVersion.ContentModifiedDate
    //                 FROM
    //                     ContentDocumentLinks
    //                 ORDER BY
    //                     ContentDocument.LatestPublishedVersion.ContentModifiedDate
    //             )
    //         FROM
    //             Estimate__c
    //         WHERE
    //             Id = :estimateId
    //     ];
    //     return estimateObj;
    // }

    @AuraEnabled
    public static Estimate__c getEstimateInfoAndRelsByEstimateIdSort(Id estimateId, String isOrderBy) {
        if(String.isNotBlank(isOrderBy)){
            isOrderBy = isOrderBy.removeEnd(', ');
        }
        String strSql = 'SELECT \n ';
        strSql += 'Id,Name,Campaign__c,Campaign__r.Client__c,Campaign__r.OwnerId,Campaign__r.Owner.Name,Status__c,Version__c,EstimateCreatedDate__c,EstimateCreated__c,Comments__c,PONo__c, \n ';
        strSql += 'TotalMediaCost__c,TotalMediaNetCost__c,TotalACAmount__c,Total__c,TotalAndTax__c,TaxRate__c,PreparedBy__c,PreparedBy__r.Name,ClientRejectReason__c,ApprovedComment__c,ManagerApprovalStatus__c, \n ';
        strSql += 'PreparedDate__c,ConfirmedDate__c,ShowTax__c,ConfirmedBy__c,ConfirmedBy__r.Name,Pattern__c,Employee__c,Employee__r.Name, VAT__c,CreatedDate,CreatedBy.Name,FM_CreatedDate__c, \n ';
        strSql += 'PDF_Field1__c, PDF_Field_Value1__c, PDF_Field2__c, PDF_Field_Value2__c, PDF_Field3__c, PDF_Field_Value3__c, PDF_Field4__c, PDF_Field_Value4__c, \n ';
        strSql += 'PDF_Field5__c, PDF_Field_Value5__c, PDF_Field6__c, PDF_Field_Value6__c, PDF_Field7__c, PDF_Field_Value7__c, PDF_Field8__c, PDF_Field_Value8__c,ClientName__c,  \n ';
        // Account_Contact_Email__c,Status__c 
        strSql += 'AgencyName__c,Contact__c,Contact__r.Name,Client_Approval__c,Client_Approval_By__r.Name,Myself__c,Approval_Status__c,EmailSent__c,Campaign__r.Client__r.QuotationSelectedFields__c,Client_Approval_By__c,Client_Approval_Date__c, \n';
        strSql += '(';
        strSql += ' SELECT';
        strSql += '     Id,Name,MediaType__c,NewMediaType__c,Client__c,Product__c,Description__c,StartDate__c, Row_Order__c, \n ';
        strSql += '     EndDate__c,Media__c,MediaVendorMapping__c,Vendor__c,MediaNet__c,MediaGross__c,MC__c,Media__r.Media_Type__r.ViewType__c, \n ';
        strSql += '     ACType__c,AC__c,AgencyCommission__c,GrossCost__c,FM_ClientDetail__c,UnitPrice__c,Quantity__c,MediaProduct__c, \n ';
        strSql += '     Position__c,MaterialForm__c,FM_ClientName__c,InitGrossCost__c,FM_MediaDetail__c,FM_MediaName__c,OpenGrossCost__c,IsMerged__c,\n ';
        strSql += '     FM_VendorDetail__c,FM_VendorName__c,Campaign__c,Agency__c,Team__c,Estimate__c,Status__c, Media__r.Name, Media_Comm_Refundable__c, \n ';
        strSql += '     Cancel__c,Billed__c,IO__c,MediaSubtype__c,EstimateHistory__c,IsChecked__c,Partner__c,Vendor__r.Name, Media__r.MediaType__c, \n ';
        strSql += '     MediaCommission__c,AddForBilling__c,PartnerAmount__c,Material__c,IsRevising__c,EstimateStatus__c,TaxBillingType__c, \n ';
        strSql += '     MediaVendorMapping__r.Name,MediaVendorMapping__r.Media__c,MediaVendorMapping__r.MediaVendor__c,NewMediaTypeId__c, \n ';
        strSql += '     Estimate__r.Name, Estimate__r.VAT__c, Estimate__r.Status__c,Estimate__r.AgencyName__c,IO__r.IO_Status__c,IO__r.Name,CTC__c,Category__c,PartnerType__c, \n ';
        strSql += '     DigitalChannel__c,DigitalMediaName__c,ExistsPlanDetail__c,Media__r.MasterMediaName__c, MediaVendorMapping__r.IsSkipBuying__c, MediaVendorMapping__r.MediaVendor__r.IsSkipBuying__c \n ';
        // strSql += '     Id,Name,Status__c,Cancel__c,MediaType__c,Media__c,Media__r.Name,MediaVendorMapping__c,NewMediaType__c,NewMediaTypeId__c, \n ';
        // strSql += '     MediaVendorMapping__r.Name,MediaVendorMapping__r.MediaVendor__c,MediaVendorMapping__r.Media__c,StartDate__c,EndDate__c, Media__r.MasterMediaName__c, \n';
        // strSql += '     Estimate__c,Estimate__r.Name,Estimate__r.Status__c,Description__c, InitGrossCost__c, \n';
        // strSql += '     MediaGross__c,MC__c,MediaNet__c,ACType__c,AC__c,MediaSubtype__c, IsMerged__c, MediaProduct__c, \n';
        // strSql += '     AgencyCommission__c,GrossCost__c,Position__c,ExistsPlanDetail__c, TaxBillingType__c, \n ';
        // strSql += '     MediaCommission__c,  IsRevising__c, EstimateStatus__c,IO__c,IO__r.Name, CTC__c,Category__c, Vendor__c, Vendor__r.Name, IO__r.IO_Status__c \n';
        strSql += ' FROM \n';
        strSql += '     MediaPlan__r \n';
        if(String.isNotBlank(isOrderBy)){
            strSql += '\n ORDER BY ' + isOrderBy + '\n ';
        }else{
            strSql += '\n ORDER BY Name desc \n' ;
        }
        strSql += '), \n';
        strSql += '( \n';
        strSql += ' SELECT \n';
        strSql += '     Id,Name,CreatedDate \n';
        strSql += ' FROM \n';
        strSql += '     Attachments \n';
        strSql += ' ORDER BY \n';
        strSql += '     CreatedDate desc \n';
        strSql += '), \n';
        strSql += '( \n';
        strSql += ' SELECT \n';
        strSql += '     ContentDocument.LatestPublishedVersionId,ContentDocument.LatestPublishedVersion.PathOnClient,ContentDocument.LatestPublishedVersion.ContentModifiedDate \n';
        strSql += ' FROM \n';
        strSql += '     ContentDocumentLinks \n';
        strSql += ' ORDER BY \n';
        strSql += '     ContentDocument.LatestPublishedVersion.ContentModifiedDate \n';
        strSql += ') \n';
        strSql += 'FROM \n';
        strSql += '    Estimate__c \n';
        strSql += 'WHERE \n';
        strSql += '    Id = :estimateId';
        System.debug('strSql ::: ' + strSql);
        Estimate__c est = Database.query(strSql);

        return est;
    }

    @AuraEnabled
    public static List<Estimate__c> getEstimateInfosByCampId(Id campId) {
        List<Estimate__c> estimateList = [
            SELECT
                Id,Name,CreatedDate,Status__c,Version__c,Total__c,TaxRate__c,TotalAndTax__c,PreparedBy__r.Name,TotalMediaCost__c, EmailSent__c, Campaign__r.Client__r.QuotationSelectedFields__c, Employee__c, Employee__r.Name,
                PreparedDate__c,ConfirmedDate__c,EstimateCreatedDate__c, Client_Approval__c,Myself__c,Approval_Status__c, ManagerApprovalStatus__c, Client_Approval_By__c, Client_Approval_Date__c, VAT__c,CreatedBy.Name, FM_CreatedDate__c
            FROM
                Estimate__c
            WHERE
                Campaign__c = :campId
            ORDER BY
                CreatedDate desc, Name desc
        ];
        return estimateList;
    }

    @AuraEnabled
    public static List<ProcessInstance> getApprovalHistoryInfos(String objId) {
        return ApprovalController.getApprovalHistoryInfos(objId);
    }

    @AuraEnabled
    public static String deleteMediaPlanList(String deleteMediaPlanListStr) {
        List<MediaPlan__c> deleteMediaPlanList = (List<MediaPlan__c>) JSON.deserialize(deleteMediaPlanListStr, List<MediaPlan__c>.class);
        DELETE deleteMediaPlanList;
        return 'SUCCESS';
    }

    @AuraEnabled
    public static Estimate__c doNewEstimate(Campaign__c campaignObj, String strMediaPlanList) {
        User loginUser = [SELECT Id, ManagerId FROM User WHERE Id = :UserInfo.getUserId()];
        String taxPercent = campaignObj.Client__r.Tax__c == null ? '0' : campaignObj.Client__r.Tax__c;

        Employee__c employeeInfo;
        try {
            employeeInfo = [SELECT Id, Name, Email__c, FM_IsActive__c FROM Employee__c WHERE Email__c =: campaignObj.Owner.Email AND Name =: campaignObj.Owner.Name AND FM_IsActive__c = true LIMIT 1];
        } catch (QueryException e) {
            employeeInfo = null;
        }

        Estimate__c estimateObj = new Estimate__c(Name = 'Free', Campaign__c = campaignObj.Id, Version__c = 1, TaxRate__c = taxPercent, Employee__c = employeeInfo != null ? employeeInfo.Id : null);
        if(campaignObj.Client__r.QuotationSelectedFields__c != '' && campaignObj.Client__r.QuotationSelectedFields__c != null) {
            estimateObj.SelectedFields__c = campaignObj.Client__r.QuotationSelectedFields__c;
        }
        INSERT estimateObj;

        Estimate__c updEstimateObj = [SELECT Id, TaxRate__c, Client__c, EstimateSubNo__c FROM Estimate__c WHERE Id = :estimateObj.Id];
        Decimal taxRate = 1 + (String.isNotBlank(updEstimateObj.TaxRate__c) ? Decimal.valueOf(updEstimateObj.TaxRate__c)/100 : 0);
        Decimal total = 0;
        Decimal totalAndTax = 0;
        List<MediaPlan__c> mediaPlanList = (List<MediaPlan__c>) JSON.deserialize(strMediaPlanList, List<MediaPlan__c>.class);
        System.debug('mediaPlanList:::' + mediaPlanList);
        for (MediaPlan__c mediaPlanObj : mediaPlanList) {
            mediaPlanObj.IsChecked__c = false;
            mediaPlanObj.Estimate__c = estimateObj.Id;
            mediaPlanObj.Status__c = CommonConstants.MEDIA_PLAN_STATUS_ESTIMATE;
            // if(CommonUtils.nullToZero(mediaPlanObj.GrossCost__c) == 0){
            //     mediaPlanObj.InitGrossCost__c = mediaPlanObj.AgencyCommission__c;
            // }else{
            //     mediaPlanObj.InitGrossCost__c = mediaPlanObj.GrossCost__c;
            // }
            // 2023-11-21
            mediaPlanObj.InitGrossCost__c = CommonUtils.nullToZero(mediaPlanObj.GrossCost__c) + CommonUtils.nullToZero(mediaPlanObj.AgencyCommission__c);
        }
        if (!mediaPlanList.isEmpty()) {
            UPDATE mediaPlanList;

            Map<Id, List<MediaPlan__c>> estimateForTotalAmountMap = new Map<Id, List<MediaPlan__c>>();
            estimateForTotalAmountMap.put(estimateObj.Id, mediaPlanList);
            Currency__c currencyObj = [SELECT CurrencyDisplayUnit__c FROM Currency__c WHERE Id = :campaignObj.Currency__c];
            Decimal totalCmpEstimateAmount = totalAutoEdit(estimateForTotalAmountMap, campaignObj.ExchangeRate__c, Integer.valueOf(currencyObj.CurrencyDisplayUnit__c));
            UPDATE campaignObj;
        }
        updEstimateObj.Name = updEstimateObj.Client__c.left(20) + '-' + updEstimateObj.EstimateSubNo__c;

        // 2023-09-11
        updEstimateObj.PreparedBy__c = UserInfo.getUserId();
        updEstimateObj.PreparedDate__c = system.today();

        UPDATE updEstimateObj;

        return getEstimateInfoAndRelsByEstimateIdSort(estimateObj.Id,'');
    }

    /**
     * Estimate 관련 Total 금액 자동 편집
     * 2023-09-11 수정
     */
    public static Decimal totalAutoEdit(Map<Id, List<MediaPlan__c>> estimateForTotalAmountMap, Decimal exchangeRate, Integer currencyDisplayUnit) {
        Decimal totalCmpEstimateAmount = 0;
        if (!estimateForTotalAmountMap.isEmpty()) {
            Set<Id> estimateIdSet = estimateForTotalAmountMap.keySet();
            Map<Id, Estimate__c> existsEstimateMap = new Map<Id, Estimate__c>([SELECT Id, TaxRate__c FROM Estimate__c WHERE Id IN :estimateIdSet]);
            List<Estimate__c> totalAmountEstimateList = new List<Estimate__c>();
            for (Id estimateId : estimateIdSet) {
                Estimate__c existsEstimateObj = existsEstimateMap.get(estimateId);
                Decimal taxRate = 1 + (String.isNotBlank(existsEstimateObj.TaxRate__c) ? Decimal.valueOf(existsEstimateObj.TaxRate__c)/100 : 0);
                
                // Media Plan List for that estimate
                List<MediaPlan__c> totalAmountMediaPlanList =  estimateForTotalAmountMap.get(estimateId);

                Decimal totalGrossCost = 0;
                Decimal totalMediaNetCost = 0;
                Decimal totalACAmount = 0;
                Decimal total = 0;
                Decimal totalAndTax = 0;

                Decimal agencyCommissionCountForForeignCurr = 0;
                Decimal totalAndTaxForForeignCurrency = 0;
                Decimal totalForForeignCurrency = 0;
                // Decimal mediaGrossCountForForeignCurrency = 0;
                // Decimal mediaNetCountForForeignCurrency = 0;

                for (MediaPlan__c totalAmountMediaPlanObj : totalAmountMediaPlanList) {
                    Decimal grossCost = CommonUtils.nullToZero(totalAmountMediaPlanObj.GrossCost__c);
                    Decimal mediaNetCost = CommonUtils.nullToZero(totalAmountMediaPlanObj.MediaNet__c);
                    // 2024-10-08 주석처리 추후 재배포 Decimal mediacommrefundable = CommonUtils.nullToZero(totalAmountMediaPlanObj.Media_Comm_Refundable__c);
                    Decimal ctc = CommonUtils.nullToZero(totalAmountMediaPlanObj.CTC__c);

                    totalGrossCost += grossCost;
                    totalMediaNetCost += mediaNetCost;
                    total += grossCost;
                    totalAndTax += (grossCost * taxRate).setScale(0, RoundingMode.HALF_UP);
                    // 2024-10-08 주석처리 추후 재배포
                    // total += mediacommrefundable + grossCost;
                    // totalAndTax += (mediacommrefundable + grossCost) * taxRate;

                    Decimal agencyCommission = CommonUtils.nullToZero(totalAmountMediaPlanObj.AgencyCommission__c);
                    totalACAmount += agencyCommission;
                    total += agencyCommission;
                    totalAndTax += (agencyCommission * taxRate).setScale(0, RoundingMode.HALF_UP);
                    agencyCommissionCountForForeignCurr += CommonUtils.nullToZero(totalAmountMediaPlanObj.AgencyCommission__c);

                    totalAndTaxForForeignCurrency += (CommonUtils.nullToZero(totalAmountMediaPlanObj.AgencyCommission__c) * taxRate + CommonUtils.nullToZero(totalAmountMediaPlanObj.GrossCost__c) * taxRate).round(System.RoundingMode.HALF_EVEN);
                    totalForForeignCurrency += CommonUtils.nullToZero(totalAmountMediaPlanObj.AgencyCommission__c) + CommonUtils.nullToZero(totalAmountMediaPlanObj.GrossCost__c);
                }
                // Estimate__c - TotalMediaCost__c : sum of gross cost & Total__c : sum of CTC
                System.debug('totalMediaNetCost:::' + totalMediaNetCost);
                totalAmountEstimateList.add(new Estimate__c(Id=estimateId, TotalMediaCost__c=totalGrossCost, TotalACAmount__c=totalACAmount,
                Total__c=total, TotalAndTax__c=totalAndTax, TotalMediaNetCost__c=totalMediaNetCost));

                totalCmpEstimateAmount += total;
            }
            //UPDATE totalAmountEstimateList;
            UpdateStatusWithoutSharingClass.updateLockedEstimate(totalAmountEstimateList);
        }
        return totalCmpEstimateAmount;
    }

    /**
     * New Order Check
     */
    @AuraEnabled
    public static String createOrderCheck(MediaPlan__c mediaPlan) {
        Id estimateId = mediaPlan.Estimate__c;

        Estimate__c estimateList = [
            SELECT
                Id, Name, AgencyName__c, Status__c, ManagerApprovalStatus__c,
                (SELECT Id FROM Attachments),
                (SELECT Id FROM ContentDocumentLinks)
            FROM
                Estimate__c
            WHERE
                Id = :estimateId
        ];
        return 'SUCCESS';
    }

    /**
     * Get Media Plan Detail Info with Media Plans
     */
    @AuraEnabled
    public static List<MediaPlan__c> getMediaPlanInfoAndDetails(String strMediaPlanList, String orderId){
        List<MediaPlan__c> mediaPlanList = new List<MediaPlan__c>();
        System.debug(strMediaPlanList + ' ::: strMediaPlanList');
        if (String.isNotBlank(strMediaPlanList)) {
            mediaPlanList = (List<MediaPlan__c>) JSON.deserialize(strMediaPlanList, List<MediaPlan__c>.class);
        }

        Set<Id> mediaPlanIdSet = new Set<Id>();
        for (MediaPlan__c mediaPlanObj : mediaPlanList) {
            if (mediaPlanObj.Id != null) {
                mediaPlanIdSet.add(mediaPlanObj.Id);
            }
        }

        String strSql = '\n   SELECT    ';
        strSql += '\n   Id, Name, StartDate__c, EndDate__c, Vendor__c, Vendor__r.Name, GrossCost__c, CTC__c,  IsRevising__c, EstimateStatus__c, TaxBillingType__c,  Media__r.MasterMediaName__c, Media__r.Media_Type__r.ViewType__c, Media_Comm_Refundable__c, MediaType__c, ';
        strSql += '\n   MediaNet__c, Estimate__c, Estimate__r.Name, Estimate__r.Status__c, ExistsPlanDetail__c, InitGrossCost__c, ACType__c, AC__c, MC__c, NewMediaType__c, NewMediaTypeId__c, IsMerged__c, MediaVendorMapping__r.IsSkipBuying__c, MediaVendorMapping__r.MediaVendor__r.IsSkipBuying__c,';
        strSql += '\n   ( ';
        strSql += '\n       SELECT Id, Name, MediaPlan__c, ActualCost__c, ActualCostNet__c, FM_ActualCostNet__c, Vendor__c,  Vendor__r.Name, Cancel__c, PlanDetailStatus__c,  MediaType__c, ';
        strSql += '\n       Description__c, Status__c, PreviousOrderId__c, Campaign__c,  BookingAmount__c, PlanCost__c,  SortNumber__c, TaxBillingType__c, ';
        strSql += '\n       PreviousIONo__c, IO__c, Order__c, IO__r.Name, IO__r.IO_Status__c, Order__r.Name, CreatedDate, IO__r.TaxBillingType__c, Media_Comm_Refundable__c, ';
        strSql += '\n       BillingMonth__c, BookingMonth__c, BookingYear__c, BillingYear__c, PleaseConfirm__c, AgencyCommission__c,PlanAgencyCommission__c, MediaCommission__c, FM_MediaCommission__c ';
        strSql += '\n       FROM MediaPlanDetail__r      ';
        if (String.isNotBlank(orderId)){
            strSql += '\n       WHERE Order__c = :orderId     ';
        }
        strSql += '\n   Order By name, CreatedDate, BookingMonth__c';
        strSql += '\n   ) ';
        strSql += '\n   FROM MediaPlan__c ';
        strSql += '\n   WHERE Id IN :mediaPlanIdSet ';
        System.debug(strSql  +' :: strSql');
        List<MediaPlan__c> planList =  Database.query(strSql);
        return planList;
    }

    /**
     * Insert Media Plan List into Media Plan
    */
    @AuraEnabled
    public static List<MediaPlan__c> newMediaPlans(String mediaPlanListStr){
        List<MediaPlan__c> mediaPlanList = new List<MediaPlan__c>();
        Set<Id> mediaTypeIds = new Set<Id>();
        Set<Id> mediaSubtypeIds = new Set<Id>();
        List<RecordType> planRecordTypeList = Commons.getSObjectRecordType('MediaPlan__c',null);
        
        if (String.isNotBlank(mediaPlanListStr)) {
            mediaPlanList = (List<MediaPlan__c>) JSON.deserialize(mediaPlanListStr, List<MediaPlan__c>.class);
        }
        Map<String, Id> recordTypeMap = new Map<String, Id>();
        
        for(RecordType rt : planRecordTypeList){
            recordTypeMap.put(rt.Name, rt.Id);
        }
        
        for(MediaPlan__c plan : mediaPlanList){
            MediaPlan__c mp = plan;
            mp.Status__c = CommonConstants.MEDIA_PLAN_STATUS_DRAFT;
            
            system.debug('1 - mp : ' + mp);

            String recordTypeName = mp.MediaType__c;
            // Set Media Plan RecordType
            if (mp.NewMediaType__c.toLowerCase().contains('fee')){
                recordTypeName = 'Fee';
            }else if(mp.NewMediaType__c.toLowerCase().contains('bidda') ||
            mp.NewMediaType__c.toLowerCase().contains('ecomm') ||
            mp.NewMediaType__c.toLowerCase().contains('search') ||
            mp.NewMediaType__c.toLowerCase().contains('seo') ||
            mp.NewMediaType__c.toLowerCase().contains('content')) {
                recordTypeName = 'Digital';
            }else if(mp.NewMediaType__c == 'tv' || mp.NewMediaType__c == 'radio') {
                recordTypeName = 'Standard';
            }
            else if(mp.NewMediaType__c == 'CATV-WPP Media'
                    || mp.NewMediaType__c == 'OOH-WPP Media'
                    || mp.NewMediaType__c == 'Programmatic'
                    || mp.NewMediaType__c == 'Content - GOAT'
                    || mp.NewMediaType__c == 'Content-GOAT') {
                recordTypeName = 'Standard';
            }
            

            system.debug('2 - mp : ' + mp);
            System.debug('recordTypeName :: ' + recordTypeName);
            System.debug('mp.NewMediaType__c :: ' + mp.NewMediaType__c);
            if(recordTypeName == null && recordTypeName == '' || recordTypeName == 'Non-Media'){
                // MediaType__c 없을 때, default Standard
                recordTypeName = 'Standard';
                mp.RecordTypeId = recordTypeMap.get(recordTypeName);
            }else{
                mp.RecordTypeId = recordTypeMap.get(recordTypeName);
            }
            system.debug('3 - mp : ' + mp);                
            
        }
        INSERT mediaPlanList;

        return mediaPlanList;
    }

    /**
     * Get Media Plan List For Order
     * condition 1 : Estimate Status : Order or Draft
     * condition 2 : Media plan status In progress
     */
    // @AuraEnabled
    // public static Campaign__c getMediaPlanForOrder(String campaignId) {
    //     Campaign__c campaignObj = [
    //         SELECT
    //             Id, Name, Currency__r.IsLocalCurrency__c, StartDate__c, EndDate__c, Client__r.TaxType__c,
    //             (
    //                 SELECT
    //                     Id, Name, Status__c, Cancel__c, StartDate__c, EndDate__c,
    //                     MediaType__c, MediaSubtype__c, NewMediaType__c, NewMediaTypeId__c, MediaProduct__c,
    //                     MediaGross__c, MC__c, MediaNet__c, ACType__c, AC__c, AgencyCommission__c, MediaCommission__c, GrossCost__c,
    //                     IsRevising__c, EstimateStatus__c, CTC__c, Category__c, Position__c, Description__c,
    //                     Media__c, Media__r.Name,
    //                     MediaVendorMapping__c, MediaVendorMapping__r.Name, MediaVendorMapping__r.MediaVendor__c, MediaVendorMapping__r.Media__c, Media__r.MasterMediaName__c,
    //                     Estimate__c, Estimate__r.Name, Estimate__r.Status__c, TaxBillingType__c,
    //                     IO__c, IO__r.Name, IO__r.IO_Status__c, InitGrossCost__c, IsMerged__c,
    //                     Vendor__c, Vendor__r.Name, ExistsPlanDetail__c
    //                 FROM
    //                     MediaPlans__r
    //                 WHERE
    //                     AddForBilling__c = false
    //                     AND (not NewMediaType__c  like '%Fee%')
    //                 // AND (Estimate__r.Status__c = 'Draft' OR Estimate__r.Status__c = 'Order')
    //                 AND Status__c = 'In Progress'
    //                 ORDER BY
    //                     CreatedDate desc, Name
    //             )
    //         FROM
    //             Campaign__c
    //         WHERE
    //             Id = :campaignId
    //     ];
    //     return campaignObj;
    // }

    /**
     * Get Media Plan List For Order
     * condition 1 : Estimate Status : Order or Draft
     * condition 2 : Media plan status In progress
     */
    @AuraEnabled
    public static Campaign__c getMediaPlanForOrderSort(String campaignId, String isOrderBy) {
        if(String.isNotBlank(isOrderBy)){
            isOrderBy = isOrderBy.removeEnd(', ');
        }
        String strSql = 'SELECT \n ';
        strSql += 'Id, Name, Currency__r.IsLocalCurrency__c, StartDate__c, EndDate__c, Client__r.TaxType__c, Disposed__c, \n ';
        strSql += '( \n ';
        strSql += ' SELECT \n';
        strSql += '     Id, Name, Status__c, Cancel__c, StartDate__c, EndDate__c, MediaVendorMapping__r.IsSkipBuying__c, MediaVendorMapping__r.MediaVendor__r.IsSkipBuying__c, \n ';
        strSql += '     MediaType__c, MediaSubtype__c, NewMediaType__c, NewMediaTypeId__c, MediaProduct__c, Media_Comm_Refundable__c, \n ';
        strSql += '     MediaGross__c, MC__c, MediaNet__c, ACType__c, AC__c, AgencyCommission__c, MediaCommission__c, GrossCost__c, \n ';
        strSql += '     IsRevising__c, EstimateStatus__c, CTC__c, Category__c, Position__c, Description__c, Media__c, Media__r.Name, \n ';
        strSql += '     MediaVendorMapping__c, MediaVendorMapping__r.Name, MediaVendorMapping__r.MediaVendor__c, MediaVendorMapping__r.Media__c, Media__r.MasterMediaName__c, \n ';
        strSql += '     Estimate__c, Estimate__r.Name, Estimate__r.Status__c, TaxBillingType__c, Media__r.Media_Type__r.ViewType__c, \n';
        strSql += '     IO__c, IO__r.Name, IO__r.IO_Status__c, InitGrossCost__c, IsMerged__c, Vendor__c, Vendor__r.Name, ExistsPlanDetail__c, OpenGrossCost__c \n ';
        strSql += ' FROM \n ';
        strSql += '     MediaPlans__r \n ';
        strSql += ' WHERE \n';
        strSql += '     AddForBilling__c = false AND Status__c = ' + '\'In Progress\'' + ' \n ';
        // strSql += '     AddForBilling__c = false AND (not NewMediaType__c  like \'%' + 'Fee' + '%\') AND Status__c = ' + '\'In Progress\'' + ' \n ';
        if(String.isNotBlank(isOrderBy)){
            strSql += ' ORDER BY ' + isOrderBy + '\n ';
        }else{
            strSql += ' ORDER BY CreatedDate desc, Name \n ' ;
        }
        strSql += ') \n';
        strSql += 'FROM \n';
        strSql += '    Campaign__c \n ';
        strSql += 'WHERE \n ';
        strSql += '    Id = :campaignId \n ';
        System.debug('strSql ::: ' + strSql);
        System.debug('campaignId ::: ' + campaignId);
        System.debug('isOrderBy ::: ' + isOrderBy);
        Campaign__c cmp = Database.query(strSql);

        return cmp;
    }

    /**
    * @description
    * @author GeonSang.Park@UserSettingsUnder.SFDoc | 09-22-2023
    * @param orderId
    * @return MediaPlan__c
    **/
    @AuraEnabled
    public static MediaPlan__c getMediaPlanForExcelUpload(String orderId) {
        Order__c getMediaPlanId = [
            SELECT Id, MediaPlanDetail__r.MediaPlan__r.Id
            FROM Order__c
            WHERE Id =: orderId
        ];

        Id mpId = getMediaPlanId.MediaPlanDetail__r.MediaPlan__r.Id;

        MediaPlan__c mp = [
            SELECT Id, Name, Status__c, Cancel__c, StartDate__c, EndDate__c, Client__r.Id, Client__r.name, Client__c,
                MediaType__c, MediaSubtype__c, NewMediaType__c, NewMediaTypeId__c,
                MediaGross__c, MC__c, MediaNet__c, ACType__c, AC__c, AgencyCommission__c, MediaCommission__c, GrossCost__c,
                IsRevising__c, EstimateStatus__c, CTC__c, Category__c, Position__c, Description__c,
                Media__c, Media__r.Name, Campaign__r.Name, Campaign__r.Id,
                MediaVendorMapping__c, MediaVendorMapping__r.Name, MediaVendorMapping__r.MediaVendor__c, MediaVendorMapping__r.Media__c,
                Estimate__c, Estimate__r.Name, Estimate__r.Status__c, TaxBillingType__c,
                IO__c, IO__r.Name, IO__r.IO_Status__c,
                Vendor__c, Vendor__r.Name, ExistsPlanDetail__c, Client__r.TaxType__c, CreatedById, CreatedBy.Name,
                (SELECT Id, BillingMonth__c, BillingYear__c
                FROM MediaPlanDetail__r)
            FROM
                MediaPlan__c
            WHERE
                Id =: mpId
                AND AddForBilling__c = false
                AND Status__c = 'In Progress'
            ORDER BY
                CreatedDate,Name
            ];

        return mp;
    }

    @AuraEnabled
    public static Campaign__c newMediaPlanDetailForExcelUpload(String campaignId, String strMediaPlanList, String commentDetail, String orderId){
        return UpdateStatusWithoutSharingClass.newMediaPlanDetailForExcelUpload(campaignId, strMediaPlanList, commentDetail, orderId);
    }

    // @AuraEnabled
    // public static Campaign__c newMediaPlanDetail(String campaignId, String strMediaPlanList, List<String> ownerIds, String commentDetail){
    //     List<MediaPlanWrapper.MediaPlanForOrderWrapper> mediaPlanList = new List<MediaPlanWrapper.MediaPlanForOrderWrapper>();
    //     List<MediaPlanDetail__c> newMediaPlanDetailList = new List<MediaPlanDetail__c>();

    //     if (String.isNotBlank(strMediaPlanList)) {
    //         mediaPlanList = (List<MediaPlanWrapper.MediaPlanForOrderWrapper>)JSON.deserialize(strMediaPlanList, List<MediaPlanWrapper.MediaPlanForOrderWrapper>.class);
    //     }

    //     List<MediaPlan__c> newMediaPlanList = new List<MediaPlan__c>();
    //     // generate newMediaPlanDetailList
    //     if (mediaPlanList.size() > 0){
    //         for (MediaPlanWrapper.MediaPlanForOrderWrapper plan : mediaPlanList){
    //             MediaPlan__c planObj = new MediaPlan__c(Id=plan.Id, TaxBillingType__c=plan.TaxBillingType, IsMerged__c=plan.IsMerged);
    //             Date planStartDate = plan.StartDate;
    //             Date planEndDate = plan.EndDate;
    //             newMediaPlanList.add(planObj);

    //             Integer sortNumber = 1;
    //             for(MediaPlanWrapper.MediaPlanDetailForOrderWrapper planDetail : plan.planDetailList){
    //                 planDetail.StartDate = null;
    //                 planDetail.EndDate  = null;

    //                 Integer bookingMonth = Integer.valueOf(planDetail.BookingMonth);
    //                 // Start Date
    //                 if (planStartDate.month() == bookingMonth){
    //                     planDetail.StartDate = planStartDate;
    //                 }else{
    //                     Integer numberOfDays = Date.daysInMonth(planDetail.BookingYear, bookingMonth);
    //                     Date firstDayOfMonth = Date.newInstance(planDetail.BookingYear, bookingMonth, 1);
    //                     planDetail.StartDate = firstDayOfMonth;
    //                 }
    //                 // End Date
    //                 if (planEndDate.month() == bookingMonth){
    //                     planDetail.EndDate = planEndDate;
    //                 }else{
    //                     Integer numberOfDays = Date.daysInMonth(planDetail.BookingYear, bookingMonth);
    //                     Date lastDayOfMonth = Date.newInstance(planDetail.BookingYear, bookingMonth, numberOfDays);
    //                     planDetail.EndDate = lastDayOfMonth;
    //                 }

    //                 MediaPlanDetail__c detail = new MediaPlanDetail__c( MediaPlan__c        = planDetail.MediaPlan,
    //                                                                     ActualCost__c       = planDetail.ActualCost,
    //                                                                     PlanCost__c         = planDetail.PlanCost,
    //                                                                     Prorated_Cost__c    = planDetail.ProratedCost,
    //                                                                     Prorated_AC_Cost__c = planDetail.ProratedACCost,
    //                                                                     BillingMonth__c     = planDetail.BillingMonth,
    //                                                                     BillingYear__c      = planDetail.BillingYear,
    //                                                                     BookingMonth__c     = planDetail.BookingMonth,
    //                                                                     BookingYear__c      = planDetail.BookingYear,
    //                                                                     Start_Date__c       = planDetail.StartDate,
    //                                                                     End_Date__c         = planDetail.EndDate,
    //                                                                     Description__c      = planDetail.Description,
    //                                                                     Vendor__c           = planDetail.Vendor,
    //                                                                     Media_Type__c       = planDetail.MediaType,
    //                                                                     Campaign__c         = planDetail.Campaign,
    //                                                                     AgencyCommission__c = planDetail.ACAmount,
    //                                                                     MediaCommission__c  = planDetail.MCAmount,
    //                                                                     SortNumber__c       = sortNumber,
    //                                                                     ActualCostNet__c    = planDetail.ActualCostNet,
    //                                                                     Media__c            = planDetail.Media,
    //                                                                     MediaVendorMapping__c = planDetail.MediaVendorMapping,
    //                                                                     Media_Comm_Refundable__c= planDetail.MediaCommRefundable
    //                                                                     );
    //                 // 2024-10-08 주석처리 추후 재배포 Media_Comm_Refundable__c= planDetail.MediaCommRefundable
    //                 newMediaPlanDetailList.add(detail);
    //                 System.debug('detail ::: ' + detail);
    //                 sortNumber++;
    //             }
    //             System.debug('plan Name : ' + plan.Name + 'newMediaPlanDetailList : ' + newMediaPlanDetailList);
    //         }
    //     }

    //     Savepoint sp = Database.setSavepoint();
    //     try{
    //         INSERT newMediaPlanDetailList;
    //         UPDATE newMediaPlanList;

    //         List<MediaPlanDetail__c> tempMediaPlanDetailList = [
    //             SELECT
    //                 Id, OwnerId, Name, Media_Type__c, Cancel__c, MediaType__c, SortNumber__c,
    //                 Start_Date__c, End_Date__c, Agency__c, PlanCost__c, ActualCost__c, ActualCostNet__c,
    //                 BillingMonth__c, BookingMonth__c, BillingYear__c, Description__c, Status__c, PlanDetailStatus__c,
    //                 MediaPlan__c, MediaPlan__r.Client__c, MediaPlan__r.Estimate__c, MediaPlan__r.Media__c,
    //                 MediaPlan__r.ExistsPlanDetail__c, MediaPlan__r.GrossCost__c, MediaPlan__r.AgencyCommission__c, MediaPlan__r.InitGrossCost__c,
    //                 Vendor__c, Vendor__r.Name, Vendor__r.IsSkipBuying__c,
    //                 Order__c, MediaPlan__r.Media__r.Media_Type__r.ViewType__c,
    //                 Campaign__c, Campaign__r.Product__c,
    //                 MediaVendorMapping__r.IsSkipBuying__c, MediaVendorMapping__r.IsSkipBuyingMedia__c
    //             FROM MediaPlanDetail__c
    //             WHERE
    //                 Id IN :newMediaPlanDetailList
    //         ];
    //         List<MediaPlanDetail__c> insertedMediaPlanDetailListForSkipBuying = new List<MediaPlanDetail__c>();
    //         List<MediaPlanDetail__c> insertedMediaPlanDetailList = new List<MediaPlanDetail__c>();
    //         for(MediaPlanDetail__c planDetail : tempMediaPlanDetailList){
    //             if (planDetail.MediaVendorMapping__r.IsSkipBuying__c ||
    //                 planDetail.MediaPlan__r.InitGrossCost__c == 0 ||
    //                 (planDetail.MediaPlan__r.GrossCost__c == 0 && planDetail.MediaPlan__r.AgencyCommission__c == 0) ||
    //                 (planDetail.MediaPlan__r.GrossCost__c == 0 && planDetail.MediaPlan__r.Media__r.Media_Type__r.ViewType__c == 'Traditional' && planDetail.MediaPlan__r.AgencyCommission__c != 0)){
    //                 insertedMediaPlanDetailListForSkipBuying.add(planDetail);
    //             }
    //             else{
    //                 insertedMediaPlanDetailList.add(planDetail);
    //             }
    //         }
    //         // Create Order & IO For Skip Buying
    //         if (insertedMediaPlanDetailListForSkipBuying.size() > 0){
    //             List<MediaPlanDetail__c> orderPlanDetailList = UpdateStatusWithoutSharingClass.newOrderForDigital(insertedMediaPlanDetailListForSkipBuying);
    //             UpdateStatusWithoutSharingClass.createDigitalIO(orderPlanDetailList);
    //         }

    //         // create order (exclude skip buying)
    //         return CampaignDetailController.createOrder(campaignId, insertedMediaPlanDetailList, ownerIds, commentDetail);
    //     }catch (Exception e){
    //         Media_Plan_Log__c mpl = new Media_Plan_Log__c();
    //         mpl.Name = 'Error Exception - RollBack';
    //         mpl.Campaign__c = campaignId;
    //         mpl.ErrorMessage__c = 'Error : ' + e.getMessage() + ' Line : ' + e.getLineNumber();
    //         mpl.Media_Plan__c = newMediaPlanList[0].Id;
    //         insert mpl;
    //         Database.rollback(sp);
    //     }
    //     return new Campaign__c();
    // }

    @AuraEnabled
    public static List<MediaPlanDetail__c> newMediaPlanDetail(String campaignId, String strMediaPlanList, List<String> ownerIds, String commentDetail){
        List<MediaPlanWrapper.MediaPlanForOrderWrapper> mediaPlanList = new List<MediaPlanWrapper.MediaPlanForOrderWrapper>();
        List<MediaPlanDetail__c> newMediaPlanDetailList = new List<MediaPlanDetail__c>();

        if (String.isNotBlank(strMediaPlanList)) {
            mediaPlanList = (List<MediaPlanWrapper.MediaPlanForOrderWrapper>)JSON.deserialize(strMediaPlanList, List<MediaPlanWrapper.MediaPlanForOrderWrapper>.class);
        }

        List<MediaPlan__c> newMediaPlanList = new List<MediaPlan__c>();
        // generate newMediaPlanDetailList
        if (mediaPlanList.size() > 0){
            for (MediaPlanWrapper.MediaPlanForOrderWrapper plan : mediaPlanList){
                MediaPlan__c planObj = new MediaPlan__c(Id=plan.Id, TaxBillingType__c=plan.TaxBillingType, IsMerged__c=plan.IsMerged);
                Date planStartDate = plan.StartDate;
                Date planEndDate = plan.EndDate;
                newMediaPlanList.add(planObj);

                Integer sortNumber = 1;
                for(MediaPlanWrapper.MediaPlanDetailForOrderWrapper planDetail : plan.planDetailList){
                    planDetail.StartDate = null;
                    planDetail.EndDate  = null;

                    Integer bookingMonth = Integer.valueOf(planDetail.BookingMonth);
                    // Start Date
                    if (planStartDate.month() == bookingMonth){
                        planDetail.StartDate = planStartDate;
                    }else{
                        Integer numberOfDays = Date.daysInMonth(planDetail.BookingYear, bookingMonth);
                        Date firstDayOfMonth = Date.newInstance(planDetail.BookingYear, bookingMonth, 1);
                        planDetail.StartDate = firstDayOfMonth;
                    }
                    // End Date
                    if (planEndDate.month() == bookingMonth){
                        planDetail.EndDate = planEndDate;
                    }else{
                        Integer numberOfDays = Date.daysInMonth(planDetail.BookingYear, bookingMonth);
                        Date lastDayOfMonth = Date.newInstance(planDetail.BookingYear, bookingMonth, numberOfDays);
                        planDetail.EndDate = lastDayOfMonth;
                    }

                    MediaPlanDetail__c detail = new MediaPlanDetail__c( MediaPlan__c            = planDetail.MediaPlan,
                                                                        ActualCost__c           = planDetail.ActualCost,
                                                                        PlanCost__c             = planDetail.PlanCost,
                                                                        Prorated_Cost__c        = planDetail.ProratedCost,
                                                                        Prorated_AC_Cost__c     = planDetail.ProratedACCost,
                                                                        BillingMonth__c         = planDetail.BillingMonth,
                                                                        BillingYear__c          = planDetail.BillingYear,
                                                                        BookingMonth__c         = planDetail.BookingMonth,
                                                                        BookingYear__c          = planDetail.BookingYear,
                                                                        Start_Date__c           = planDetail.StartDate,
                                                                        End_Date__c             = planDetail.EndDate,
                                                                        Description__c          = planDetail.Description,
                                                                        Vendor__c               = planDetail.Vendor,
                                                                        Media_Type__c           = planDetail.MediaType,
                                                                        Campaign__c             = planDetail.Campaign,
                                                                        AgencyCommission__c     = planDetail.ACAmount,
                                                                        PlanAgencyCommission__c = planDetail.ACAmount,
                                                                        MediaCommission__c  = planDetail.MCAmount,
                                                                        SortNumber__c       = sortNumber,
                                                                        ActualCostNet__c    = planDetail.ActualCostNet,
                                                                        Media__c            = planDetail.Media,
                                                                        MediaVendorMapping__c = planDetail.MediaVendorMapping,
                                                                        Media_Comm_Refundable__c= planDetail.MediaCommRefundable
                                                                        );
                    // 2024-10-08 주석처리 추후 재배포 Media_Comm_Refundable__c= planDetail.MediaCommRefundable
                    newMediaPlanDetailList.add(detail);
                    System.debug('detail ::: ' + detail);
                    sortNumber++;
                }
                System.debug('plan Name : ' + plan.Name + 'newMediaPlanDetailList : ' + newMediaPlanDetailList);
            }
        }

        
        try{
            //if(newMediaPlanList.size() > 0) Approval.UnLockResult[] unlookList2 = Approval.Unlock(newMediaPlanList, false);
            INSERT newMediaPlanDetailList;
            UPDATE newMediaPlanList;            
            
                        
            // Media_Plan_Log__c mpl = new Media_Plan_Log__c();
            // mpl.Name = 'Create Debug Method newMediaPlanDetail';
            // mpl.Campaign__c = campaignId;
            // mpl.ErrorMessage__c = 'Is Merged Check : ' + newMediaPlanList[0].IsMerged__c + ' Method Name : newMediaPlanDetail  ' + JSON.serialize(newMediaPlanList);
            // mpl.Media_Plan__c = newMediaPlanList[0].Id;
            // insert mpl;
            
            

            return newMediaPlanDetailList;
        }catch (Exception e){
            
            Media_Plan_Log__c mpl = new Media_Plan_Log__c();
            mpl.Name = 'Error Exception - RollBack';
            mpl.Campaign__c = campaignId;
            mpl.ErrorMessage__c = 'Error : ' + e.getMessage() + ' Line : ' + e.getLineNumber();
            mpl.Media_Plan__c = newMediaPlanList[0].Id;
            insert mpl;
            
        }
        return new List<MediaPlanDetail__c>();
    }

    @AuraEnabled
    public static List<MediaPlanDetail__c> newMediaPlanDetail2(String campaignId, List<MediaPlanDetail__c> newMediaPlanDetailList){
        
        try{            

            List<MediaPlanDetail__c> tempMediaPlanDetailList = [
                SELECT
                    Id, OwnerId, Name, Media_Type__c, Cancel__c, MediaType__c, SortNumber__c,
                    Start_Date__c, End_Date__c, Agency__c, PlanCost__c, ActualCost__c, ActualCostNet__c,
                    BillingMonth__c, BookingMonth__c, BillingYear__c, Description__c, Status__c, PlanDetailStatus__c,
                    MediaPlan__c, MediaPlan__r.Client__c, MediaPlan__r.Estimate__c, MediaPlan__r.Media__c,
                    MediaPlan__r.ExistsPlanDetail__c, MediaPlan__r.GrossCost__c, MediaPlan__r.AgencyCommission__c, MediaPlan__r.InitGrossCost__c,
                    Vendor__c, Vendor__r.Name, Vendor__r.IsSkipBuying__c, MediaPlan__r.IsMerged__c,
                    Order__c, MediaPlan__r.Media__r.Media_Type__r.ViewType__c,
                    Campaign__c, Campaign__r.Product__c,
                    MediaVendorMapping__r.IsSkipBuying__c, MediaVendorMapping__r.IsSkipBuyingMedia__c
                FROM MediaPlanDetail__c
                WHERE
                    Id IN :newMediaPlanDetailList
            ];
            List<MediaPlanDetail__c> insertedMediaPlanDetailListForSkipBuying = new List<MediaPlanDetail__c>();
            List<MediaPlanDetail__c> insertedMediaPlanDetailList = new List<MediaPlanDetail__c>();
            for(MediaPlanDetail__c planDetail : tempMediaPlanDetailList){
                if (planDetail.MediaVendorMapping__r.IsSkipBuying__c ||
                    planDetail.MediaPlan__r.InitGrossCost__c == 0 ||
                    (planDetail.MediaPlan__r.GrossCost__c == 0 && planDetail.MediaPlan__r.AgencyCommission__c == 0) ||
                    (planDetail.MediaPlan__r.GrossCost__c == 0 && planDetail.MediaPlan__r.Media__r.Media_Type__r.ViewType__c == 'Traditional' && planDetail.MediaPlan__r.AgencyCommission__c != 0)){
                    insertedMediaPlanDetailListForSkipBuying.add(planDetail);
                }
                else{
                    insertedMediaPlanDetailList.add(planDetail);
                }
            }
            // Create Order & IO For Skip Buying
            if (insertedMediaPlanDetailListForSkipBuying.size() > 0){
                List<MediaPlanDetail__c> orderPlanDetailList = UpdateStatusWithoutSharingClass.newOrderForDigital(insertedMediaPlanDetailListForSkipBuying);
                UpdateStatusWithoutSharingClass.createDigitalIO(orderPlanDetailList);
                
                // if(orderPlanDetailList.size() > 0){
                //     Media_Plan_Log__c mpl = new Media_Plan_Log__c();
                //     mpl.Name = 'Create Debug Method newMediaPlanDetail2 For Digital';
                //     mpl.Campaign__c = campaignId;
                //     // mpl.ErrorMessage__c =  JSON.serialize(orderPlanDetailList);
                //     mpl.Media_Plan__c = newMediaPlanDetailList[0].MediaPlan__c;
                //     insert mpl;
                // }
            }

            // create order (exclude skip buying)
            // return CampaignDetailController.createOrder(campaignId, insertedMediaPlanDetailList, ownerIds, commentDetail);
            
            // if(insertedMediaPlanDetailList.size() > 0){
            //     Media_Plan_Log__c mpl = new Media_Plan_Log__c();
            //     mpl.Name = 'Create Debug Method newMediaPlanDetail2 For Traditional';
            //     mpl.Campaign__c = campaignId;
            //     mpl.ErrorMessage__c =  JSON.serialize(insertedMediaPlanDetailList);
            //     mpl.Media_Plan__c = newMediaPlanDetailList[0].MediaPlan__c;
            //     insert mpl;
            // }
            
            
            
            return insertedMediaPlanDetailList;
        }catch (Exception e){
            Media_Plan_Log__c mpl = new Media_Plan_Log__c();
            mpl.Name = 'Error Exception - RollBack';
            mpl.Campaign__c = campaignId;
            mpl.ErrorMessage__c = 'Error : ' + e.getMessage() + ' Line : ' + e.getLineNumber();
            mpl.Media_Plan__c = newMediaPlanDetailList[0].MediaPlan__c;
            insert mpl;
            
        }
        return new List<MediaPlanDetail__c>();
    }

    

    @AuraEnabled
    public static Campaign__c createOrder(String campaignId, List<MediaPlanDetail__c> planDetailList, List<String> ownerIds, String comments){
        MediaPlan__c catchMP = new MediaPlan__c();
        try {
            List<MediaPlanDetail__c> getPlanDetailList = null;
            // List<Object> mstInfosForUnapproved = null;
            if (!planDetailList.isEmpty()) {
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

                List<MediaPlanDetail__c> forUpdatePlanDetailList = new List<MediaPlanDetail__c>();
                List<MediaPlan__c> forUpdatePlanList = new List<MediaPlan__c>();
                Map<String, MediaPlan__c> forUpdatePlanMap = new Map<String, MediaPlan__c>();

                for(MediaPlanDetail__c detailObj : planDetailList){
                    List<MediaPlanDetail__c> temp = new List<MediaPlanDetail__c>{detailObj};
                    List<MediaPlanDetail__c> updMediaPlanDetailList = UpdateStatusWithoutSharingClass.doNewOrder(temp, ownerIds, null, comments);

                    if (updMediaPlanDetailList != null){
                        // UPDATE updMediaPlanDetailList;
                        for(MediaPlanDetail__c detail : updMediaPlanDetailList){
                            forUpdatePlanDetailList.add(detail);
                        }
                    }

                    // update Media Plan
                    MediaPlan__c updMediaPlan = detailObj.MediaPlan__r;

                    if (forUpdatePlanMap.containsKey(updMediaPlan.Id)){
                        continue;
                    }else{
                        updMediaPlan.Status__c = CommonConstants.MEDIA_PLAN_STATUS_IN_PROGRESS;
                        // TODO : 2024-02-19 ExistsPlanDetail 확인
                        // updMediaPlan.ExistsPlanDetail__c = (updMediaPlan.ExistsPlanDetail__c) && detailListMap.get(detailObj.MediaPlan__c).size() > 0 ? true : false;
                        forUpdatePlanMap.put(updMediaPlan.Id, updMediaPlan);
                    }
                }
                UPDATE forUpdatePlanDetailList;

                for(MediaPlan__c p : forUpdatePlanMap.values()){
                    forUpdatePlanList.add(p);
                }
                catchMP = forUpdatePlanList[0];
                UPDATE forUpdatePlanList;
            
            
                // Media_Plan_Log__c mpl = new Media_Plan_Log__c();
                // mpl.Name = 'Create Debug Method createOrder';
                // mpl.Campaign__c = campaignId;
                // mpl.ErrorMessage__c = JSON.serialize(forUpdatePlanList) ;
                // mpl.Media_Plan__c = catchMP.Id;
                // insert mpl;
            
            
            }
            Campaign__c retCampaign = getMediaPlanForOrderSort(campaignId,'');
            return retCampaign;
        }catch(Exception e){
            Media_Plan_Log__c mpl = new Media_Plan_Log__c();
            mpl.Name = 'Error Exception - Create Order Catch';
            mpl.Campaign__c = campaignId;
            mpl.ErrorMessage__c = 'Error : ' + e.getMessage() + ' Line : ' + e.getLineNumber();
            mpl.Media_Plan__c = catchMP.Id;
            insert mpl;
            System.debug('Error : ' + e.getMessage() + ' Line Number : ' + e.getLineNumber());
        }
        return new Campaign__c();
    }

    @AuraEnabled
    public static Boolean getIsEditUnable(){
        return CampaignListController.getIsEditUnable();
    }

    @AuraEnabled
    public static List<String> getMediaTypeWithNotStandardIO() {
        return Commons.getMediaTypeWithNotStandardIO();
    }

    @AuraEnabled
    public static List<String> fetchFieldsWithLayout(String sObjName, String layoutName) {
        return Commons.fetchFieldsWithLayout(sObjName, layoutName);
    }

    @AuraEnabled
    public static MediaPlanDetail__c cancelMediaPlanDetail(String planDetailId){
        MediaPlanDetail__c[] planDetail = [SELECT Id, Cancel__c FROM MediaPlanDetail__c WHERE Id = :planDetailId LIMIT 1];

        if (planDetail.size() == 0) return null;

        planDetail[0].Cancel__c = true;
        update planDetail[0];

        // Update Order
        Order__c[] order = [SELECT Id, Name, Cancel__c FROM Order__c WHERE MediaPlanDetail__c = :planDetail[0].Id LIMIT 1];

        if (order.size() == 0) return null;

        order[0].Cancel__c = true;
        update order[0];

        planDetail = [SELECT
                        Id, Name, MediaPlan__c, BillingMonth__c, ActualCost__c, Vendor__c, Vendor__r.Name,
                        Cancel__c, Description__c, Status__c, PlanDetailStatus__c, PreviousOrderId__c, BookingMonth__c, BookingAmount__c, PlanCost__c,
                        PreviousIONo__c, IO__c, Order__c, IO__r.Name, Order__r.Name, IO__r.IO_Status__c
                    FROM MediaPlanDetail__c
                    WHERE Id = :planDetailId LIMIT 1];

        return planDetail[0];
    }

    /**
     * Check the media & vendor
     */
    public static String setMatchVendorMapping(List<MediaPlan__c> mediaPlanList) {
        List<MediaVendorMapping__c> mediaVendorMappingList = [SELECT Id, Media__c, MediaVendor__c, MediaCode__r.Name, MediaCode__c FROM MediaVendorMapping__c];
        // , Media_Code__c
        Map<Id, MediaVendorMapping__c> vendorMappingById = new Map<Id, MediaVendorMapping__c>(mediaVendorMappingList);
        Map<String, MediaVendorMapping__c> vendorMappingByMediaVendor = new Map<String, MediaVendorMapping__c>();

        for (MediaVendorMapping__c mediaVendorMappingObj : mediaVendorMappingList) {
            vendorMappingByMediaVendor.put(mediaVendorMappingObj.Media__c + '|' + mediaVendorMappingObj.MediaCode__r.Name + '|' +  mediaVendorMappingObj.MediaVendor__c, mediaVendorMappingObj);
            
        }

        for (MediaPlan__c mediaPlanObj : mediaPlanList) {
            if (String.isNotEmpty(mediaPlanObj.Media__c)
                && String.isNotEmpty(mediaPlanObj.MediaVendorMapping__c)
                && mediaPlanObj.Media__c != vendorMappingById.get(mediaPlanObj.MediaVendorMapping__c).Media__c) {
                MediaVendorMapping__c vendorMappingObj = vendorMappingById.get(mediaPlanObj.MediaVendorMapping__c);
                String key = mediaPlanObj.Media__c + '|' + vendorMappingObj.MediaCode__r.Name + '|' +  vendorMappingObj.MediaVendor__c;
                
                if (vendorMappingByMediaVendor.containsKey(key)) {
                    MediaVendorMapping__c matchVendorMappingObj = vendorMappingByMediaVendor.get(key);
                    mediaPlanObj.MediaVendorMapping__c = matchVendorMappingObj.Id;
                } else {
                    return '['+mediaPlanObj.Name + '] not match Media and Vendor';
                }
            }
        }
        return '';
    }

    @AuraEnabled
    public static String reviseOnlyMediaPlan(String mediaPlanId) {
        MediaPlan__c mediaPlan = [SELECT Id, Name, Status__c, Estimate__c, OwnerId FROM MediaPlan__c WHERE Id = :mediaPlanId];

        // Revise History 추적 관리 Method - 2024-02-27 주석처리
        //reviseHistoryInsert(mediaPlanId);

        UpdateStatusWithoutSharingClass.createEstimate_MediaPlanHistory(mediaPlan.Estimate__c);

        mediaPlan.Status__c = CommonConstants.MEDIA_PLAN_STATUS_REVISING;
        update mediaPlan;
        Revise_History__c rh = new Revise_History__c();
        rh.Media_Plan__c = mediaPlan.Id;
        rh.Reviser__c = UserInfo.getUserId();
        rh.Responder__c = mediaPlan.OwnerId;
        rh.Revised_Date__c = DateTime.now();
        insert rh;
        return 'SUCCESS';
    }

    // 2024-02-27 주석처리
    // @AuraEnabled
    // public static String reviseHistoryInsert(String mediaPlanId) {
    //     DateTime currentDateTime = DateTime.now();// 현재 날짜와 시간 가져오기
    //     Id currentUserId = UserInfo.getUserId(); // 현재 사용자의 Id
    //     String userName = UserInfo.getName(); // 현재 사용자의 이름
    //     String userEmail = UserInfo.getUserEmail(); // 현재 사용자의 이메일
    //     String profileId = UserInfo.getProfileId(); // 현재 사용자의 프로필 ID
    //     String profileName = [SELECT Name FROM Profile WHERE Id = :profileId].Name; // 현재 사용자의 프로필 이름

    //     if(profileName == 'Planner Profile' || profileName == 'Buyer Profile' || profileName == 'Planner Manager Profile') {
    //         Revise_History__c  reviseHisObj = new Revise_History__c();
    //         reviseHisObj.Reviser__c      = currentUserId;
    //         reviseHisObj.Revised_Date__c = currentDateTime;
    //         reviseHisObj.Media_Plan__c   = mediaPlanId;

    //         insert reviseHisObj;
    //     }
    //     return 'SUCCESS';
    // }

    @AuraEnabled
    public static String multiCheckCancel(List<Id> checkedMediaPlanList) {
        List<MediaPlan__c> statusMediaPlans = [SELECT Id, Name, Status__c FROM MediaPlan__c WHERE Id IN :checkedMediaPlanList];

        if (statusMediaPlans.isEmpty()) {
            return 'No records found with provided IDs.';
        }

        for (MediaPlan__c upMediaPlan : statusMediaPlans) {
            upMediaPlan.Status__c = 'Canceled';
            upMediaPlan.Cancel__c = true;
        }

        try {

            update statusMediaPlans;
            return 'SUCCESS';
        } catch (Exception e) {
            return 'An error occurred: ' + e.getMessage();
        }
    }

    @AuraEnabled
    public static Campaign__c reviseSaveMediaPlanDetail(MediaPlanDetail__c planDetailObj) {

        List<MediaPlanDetail__c> remainderPlanDetailList = [
            SELECT Id, Name, MediaPlan__c, Campaign__c, Vendor__c, IO__c, Order__c, PlanDetailStatus__c, SortNumber__c, ActualCostNet__c, FM_ActualCostNet__c,
                    BookingYear__c,  BookingMonth__c, BillingYear__c, BillingMonth__c, PlanCost__c, ActualCost__c, BillingCost__c
            FROM MediaPlanDetail__c
            WHERE MediaPlan__c = :planDetailObj.MediaPlan__c
            AND Id != :planDetailObj.Id];

        MediaPlan__c plan = [
            SELECT id, name, Campaign__c, Estimate__c, InitGrossCost__c, GrossCost__c, MediaNet__c, AC__c,
                    MC__c, ACType__c, AgencyCommission__c, MediaCommission__c, CTC__c, Media_Comm_Refundable__c
            FROM MediaPlan__c
            WHERE Id = :planDetailObj.MediaPlan__c];

        // Estimate version up
        UpdateStatusWithoutSharingClass.upgradeEstimateVersion(plan.Estimate__c);

        Decimal remainderActualCost = 0;
        for (MediaPlanDetail__c remainder : remainderPlanDetailList){
            remainderActualCost += remainder.ActualCost__c;
        }

        Boolean isOrderUpdated = UpdateStatusWithoutSharingClass.updateOrderStatus(planDetailObj, CommonConstants.ORDER_STATUS_ORDERED_TO_BUYER);
        if (isOrderUpdated){
            planDetailObj.Status__c = CommonConstants.MEDIA_PLAN_DETAIL_STATUS_ORDERED_TO_BUYER;
        }

        if (planDetailObj.IO__c != null){
            Boolean isIoUpdated = UpdateStatusWithoutSharingClass.updateIOStatus(planDetailObj, CommonConstants.IO_STATUS_DRAFT);
            if (isIoUpdated){
                planDetailObj.Status__c = CommonConstants.MEDIA_PLAN_DETAIL_STATUS_IO_CREATED;
            }
        }

        //2023-10-11
        List<MediaPlanDetail__c> nextPlanDetails = new List<MediaPlanDetail__c>();
        for(MediaPlanDetail__c detail : remainderPlanDetailList){
            if (detail.SortNumber__c == planDetailObj.SortNumber__c + 1){
                remainderActualCost = remainderActualCost - detail.ActualCost__c;
                Decimal nextActualCost = detail.ActualCost__c + (planDetailObj.PlanCost__c - planDetailObj.ActualCost__c);
                if (nextActualCost + planDetailObj.ActualCost__c +  remainderActualCost > plan.GrossCost__c){
                    detail.ActualCost__c = plan.GrossCost__c - planDetailObj.ActualCost__c -  remainderActualCost;
                }else{
                    detail.ActualCost__c = nextActualCost;
                }
                nextPlanDetails.add(detail);
                remainderActualCost = remainderActualCost + detail.ActualCost__c; // after
                break;
            }
        }
        if (nextPlanDetails.size() > 0) update nextPlanDetails;

        plan.GrossCost__c = remainderActualCost + planDetailObj.ActualCost__c;

        // Change Plan MC / Media Net / AC / CTC
        plan.MC__c = plan.MC__c == null ? 0 : plan.MC__c;
        plan.MediaCommission__c = plan.MC__c == 0 ? 0 : (plan.GrossCost__c * plan.MC__c / 100).round(System.RoundingMode.HALF_EVEN);
        plan.MediaNet__c = plan.MC__c == 0 ? plan.GrossCost__c : plan.GrossCost__c - plan.MediaCommission__c;
        if(plan.ACType__c ==  CommonConstants.AC_TYPE_NET){
            System.debug('plan.AC__c :: ' + plan.AC__c);
            plan.AC__c = plan.AC__C == null ? 0 : plan.AC__C;
            plan.AgencyCommission__c = (plan.MediaNet__c * plan.AC__c / 100).round(System.RoundingMode.HALF_EVEN);
        }else{
            System.debug('plan.AC__c :: ' + plan.AC__c);
            plan.AC__c = plan.AC__C == null ? 0 : plan.AC__C;
            plan.AgencyCommission__c = (plan.GrossCost__c * plan.AC__c / 100).round(System.RoundingMode.HALF_EVEN);
        }
        plan.CTC__c = plan.GrossCost__c + plan.AgencyCommission__c;
        plan.TaxBillingType__c = planDetailObj.TaxBillingType__c;
        update plan;

        planDetailObj.PleaseConfirm__c = true;
        update planDetailObj;

        UpdateStatusWithoutSharingClass.reviseConfirmNotification(planDetailObj);
        Campaign__c newestCampaign = getCampaignInfoAndRelsSort(plan.Campaign__c,'');

        Map<Id, List<MediaPlan__c>> estimateForTotalAmountMap = new Map<Id, List<MediaPlan__c>>();

        // get media plan list from target estimate
        List<MediaPlan__c> planList = [ SELECT Id, Name, Estimate__c, Estimate__r.Name, MediaNet__c,
                                               GrossCost__c, AgencyCommission__c, MediaCommission__c, CTC__c
                                        FROM MediaPlan__c
                                        WHERE Estimate__c  = :plan.Estimate__c];
        estimateForTotalAmountMap.put(plan.Estimate__c, planList);

        Currency__c currencyObj = [SELECT CurrencyDisplayUnit__c FROM Currency__c WHERE Id = :newestCampaign.Currency__c];
        CampaignDetailController.totalAutoEdit(estimateForTotalAmountMap, newestCampaign.ExchangeRate__c, Integer.valueOf(currencyObj.CurrencyDisplayUnit__c));
        update newestCampaign;

        newestCampaign = getCampaignInfoAndRelsSort(newestCampaign.Id,'');
        return newestCampaign;
    }

    @AuraEnabled
    public static Campaign__c reviseSaveMediaPlan(MediaPlan__c planObj) {
        MediaPlan__c plan = [
            SELECT id, name, Campaign__c, Estimate__c
            FROM MediaPlan__c
            WHERE Id = :planObj.Id];

        UpdateStatusWithoutSharingClass.upgradeEstimateVersion(plan.Estimate__c);
        // UpdateStatusWithoutSharingClass.createEstimateHistory(plan.Estimate__c, false);

        planObj.Status__c = CommonConstants.MEDIA_PLAN_STATUS_IN_PROGRESS;
        update planObj;

        Campaign__c newestCampaign = getCampaignInfoAndRelsSort(plan.Campaign__c,'');

        Map<Id, List<MediaPlan__c>> estimateForTotalAmountMap = new Map<Id, List<MediaPlan__c>>();
        List<MediaPlan__c> planList = [ SELECT Id, Name, Estimate__c, Estimate__r.Name, MediaNet__c, Media_Comm_Refundable__c,
                                               GrossCost__c, AgencyCommission__c, MediaCommission__c, CTC__c
                                        FROM MediaPlan__c
                                        WHERE Estimate__c  = :plan.Estimate__c];
        estimateForTotalAmountMap.put(plan.Estimate__c, planList);

        Currency__c currencyObj = [SELECT CurrencyDisplayUnit__c FROM Currency__c WHERE Id = :newestCampaign.Currency__c];
        CampaignDetailController.totalAutoEdit(estimateForTotalAmountMap, newestCampaign.ExchangeRate__c, Integer.valueOf(currencyObj.CurrencyDisplayUnit__c));
        update newestCampaign;

        newestCampaign = getCampaignInfoAndRelsSort(newestCampaign.Id,'');
        return newestCampaign;
    }

    @AuraEnabled
    public static String newCampaign(Campaign__c campaignObj) {
        return CampaignEditController.newCampaign(campaignObj);
    }

    @AuraEnabled
    public static Campaign__c cancelCampaign(String campaignId){
        Campaign__c campaignObj = [SELECT Id, Cancel__c FROM Campaign__c WHERE Id = :campaignId];
        campaignObj.Cancel__c = true;

        // check
        List<MediaPlan__c> planList = [SELECT id FROM MediaPlan__c WHERE Campaign__c = :campaignId AND Cancel__c = false];
        if(planList.size() > 0){
            throw new AuraHandledException('Uncancelled media plan exists.');
        }
        List<MediaPlanDetail__c> planDetailList = [SELECT id FROM MediaPlanDetail__c  WHERE Campaign__c = :campaignId AND Cancel__c = false];
        if(planDetailList.size() > 0){
            throw new AuraHandledException('Uncancelled media plan detail exists.');
        }
        List<Order__c> orderList = [SELECT id FROM Order__c WHERE CampaignCustomId__c = :campaignId AND Cancel__c = false];
        if(orderList.size() > 0){
            throw new AuraHandledException('Uncancelled order exists.');
        }
        List<IO__c> ioList = [SELECT id FROM IO__c WHERE Campaign__c = :campaignId AND Cancel__c = false];
        if(ioList.size() > 0){
            throw new AuraHandledException('Uncancelled IO exists.');
        }

        update campaignObj;
        return getCampaignInfoAndRelsSort(campaignId,'');
    }

    // @AuraEnabled
    // public static String checkCampaignName(String name) {
    //     return CommonUtils.IsduplicatedCampaignName(name);
    // }

    @AuraEnabled
    public static void insertExcelRowFile(List<Map<String,Object>> jsonData, Id campaign, Id mediaPlan, Id client, String vendorName,List<String> keyList ){
        try {
            List<Map<String,Object>> jsList = jsonData;

            String keys ='';

            for(String key : keyList ){
                if(!key.equals('No') && !key.equals('No.')){
                    if(key.equals('거래시작일') || key.equals('거래종료일') || key.equals('시작일') || key.equals('입력일자') || key.equals('종료일')){
                        keys += key + '(Text),';
                    }else{
                        keys += key + ',';
                    }
                }
            }
            List<String> resultKeyList = keys.split(',');
            Map<String,String> excelLabelMap = new Map<String,String>();
            Map<String,String> excelTypeMap = new Map<String,String>();
            Map<String, Schema.SObjectField> ktsfields = new Map<String, Schema.SObjectField>();
            if(vendorName != null && vendorName.contains('한국방송광고진흥공사')) {
                ktsfields = Schema.KOBACO_Trading_Statement__c.SObjectType.getDescribe().fields.getMap();
            }else{
                ktsfields = Schema.SBS_Trading_Statement__c.SObjectType.getDescribe().fields.getMap();
            }
            for(String realKey : ktsfields.keySet()){
                Schema.SObjectField fieldResult = ktsfields.get(realKey);
                for(String resultKey : resultKeyList){
                    if(resultKey.equals(fieldResult.getDescribe().getLabel())){
                        excelLabelMap.put(fieldResult.getDescribe().getLabel(), realKey);
                        excelTypeMap.put(fieldResult.getDescribe().getLabel(), fieldResult.getDescribe().getType()+'');
                    }
                }
            }

            if(jsList.size() > 0){
                if(vendorName != null && vendorName.contains('한국방송광고진흥공사')) {
                    List<KOBACO_Trading_Statement__c> ktsList = new List<KOBACO_Trading_Statement__c>();
                    for(Map<String,Object> jsonItem : jsList) {
                        if(jsonItem.get('광고주') != null && jsonItem.get('광고주') != ''){
                            KOBACO_Trading_Statement__c kts = new KOBACO_Trading_Statement__c();
                            for(String field : excelLabelMap.keySet()){
                                if(field.contains('(Text)')){
                                    String field2 = field.removeEnd('(Text)');
                                    if(excelTypeMap.get(field).equals('DOUBLE')){
                                        kts.put(excelLabelMap.get(field), Integer.valueOf(jsonItem.get(field2)));
                                    }else{
                                        kts.put(excelLabelMap.get(field), String.valueOf(jsonItem.get(field2)));
                                    }
                                }else {
                                    if(excelTypeMap.get(field).equals('DOUBLE')){
                                        kts.put(excelLabelMap.get(field), Integer.valueOf(jsonItem.get(field)));
                                    }else{
                                        kts.put(excelLabelMap.get(field), String.valueOf(jsonItem.get(field)));
                                    }
                                }
                            }
                            kts.Campaign__c = campaign;
                            kts.MediaPlan__c = mediaPlan;
                            kts.Client__c = client;
                            ktsList.add(kts);
                        }
                    }
                    if(!ktsList.isEmpty()) {
                        insert ktsList; // 레코드 삽입
                    }
                }else if(vendorName != null && vendorName.contains('에스비에스')) {
                    List<SBS_Trading_Statement__c> sbsList = new List<SBS_Trading_Statement__c>();
                    for(Map<String,Object> jsonItem : jsList) {
                        if(jsonItem.get('광고주') != null && jsonItem.get('광고주') != ''){
                            SBS_Trading_Statement__c sbs = new SBS_Trading_Statement__c();
                            for(String field : excelLabelMap.keySet()){
                                if(field.contains('(Text)')){
                                    String field2 = field.removeEnd('(Text)');
                                    if(excelTypeMap.get(field).equals('DOUBLE')){
                                        sbs.put(excelLabelMap.get(field), Integer.valueOf(jsonItem.get(field2)));
                                    }else{
                                        sbs.put(excelLabelMap.get(field), String.valueOf(jsonItem.get(field2)));
                                    }
                                }else{
                                    if(excelTypeMap.get(field).equals('DOUBLE')){
                                        sbs.put(excelLabelMap.get(field), Integer.valueOf(jsonItem.get(field)));
                                    }else{
                                        sbs.put(excelLabelMap.get(field), String.valueOf(jsonItem.get(field)));
                                    }
                                }
                            }
                            sbs.Campaign__c = campaign;
                            sbs.MediaPlan__c = mediaPlan;
                            sbs.Client__c = client;
                            sbsList.add(sbs);
                        }
                    }

                    if(!sbsList.isEmpty()) {
                        insert sbsList; // 레코드 삽입
                    }
                }
            }
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    // 2023-11-21
    @AuraEnabled
    public static Integer getRowsPerPageFromKey(String key) {
        return Commons.getRowsPerPageFromKey(key);
    }

    // 2023-11-21
    @AuraEnabled
    public static List<Vendor__c> getKOBACOVendor() {
        return [SELECT Id, Name FROM Vendor__c WHERE Name like '한국방송광고진흥공사%' OR Name = '(주)에스비에스엠앤씨'];
    }

    @auraEnabled
    public static Campaign__C getCampaignData(String recordId){
        Campaign__c cam = [ SELECT   Id, Name, Client__c, Client__r.name, Product__c, Product__r.name, StartDate__c, EndDate__c, Client__r.TradingType__c,
                                    Agency__c, CampaignBudget__c, CTC__c, Balance__c, Currency__c, Currency__r.name, ForeignCurrencyRate__c, Record_Type__c
                            FROM Campaign__c
                            WHERE Id = :recordId
                            ];

        return cam;
    }

    @AuraEnabled
    public static List<SortWrapper> getSortList(){
        SortingList__mdt slList = [SELECT Label ,MDFSortingList__c, MPSortingList__c FROM SortingList__mdt WHERE Label ='FieldList'];
        List<String> mpSortList = new List<String>();
        String splitString = slList.MPSortingList__c;
        if(splitString != null && splitString != ''){
            mpSortList = splitString.split(',');
        }
        List<SortWrapper> swList = new List<SortWrapper>();
        Map<String, Schema.SObjectField> apiFieldMap = Schema.MediaPlan__c.SObjectType.getDescribe().fields.getMap();
        for(String apiName : apiFieldMap.keySet()){
            Schema.SobjectField fieldResult = apiFieldMap.get(apiName);
            for(String field : mpSortList){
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

    @AuraEnabled
    public static Map<String, Integer> getAllMappingCheck(String mediaPlanListForOrder) {
        Map<String,Integer> resultMapping = new Map<String,Integer>();
        List<Object> jsonDataList = (List<Object>) JSON.deserializeUntyped(mediaPlanListForOrder);
        System.debug('jsonDataList:::' + jsonDataList);
        if (!jsonDataList.isEmpty()) {
            Set<Id> mediaIds = new Set<Id>();
            Set<Id> vendorIds = new Set<Id>();            
            for (Object obj : jsonDataList) {
                Map<String, Object> jsonData = (Map<String, Object>) obj;                
                Map<String, Object> mediaR_Id = (Map<String, Object>) jsonData.get('Media__r');
                Map<String, Object> vendorR_Id = (Map<String, Object>) jsonData.get('Vendor__r');

                if (mediaR_Id != null) {
                    String mediaId = (String) mediaR_Id.get('Id');
                    mediaIds.add(mediaId);
                }
                if (vendorR_Id != null) {
                    String vendorId = (String) vendorR_Id.get('Id');
                    vendorIds.add(vendorId);
                }                
            }
            // System.debug('mediaIds:::' + mediaIds);
            // System.debug('vendorIds:::' + vendorIds);
            if (!mediaIds.isEmpty()) {
                List<MediaVendorMapping__c> mediaMappingVendors = [SELECT Id, IsSkipBuying__c, MediaVendor__r.IsSkipBuying__c, Media__c FROM MediaVendorMapping__c WHERE Media__c IN :mediaIds AND MediaVendor__c = :vendorIds];
                Boolean allTrue = true;
                Boolean allFalse = true;
                                
                for (MediaVendorMapping__c mapping : mediaMappingVendors) {
                    String mediaId = mapping.Media__c;                
                    Boolean isSkipBuying = mapping.IsSkipBuying__c;
                    Boolean isVendorSkipBuying = mapping.MediaVendor__r.IsSkipBuying__c;                    
                             
                    if (isSkipBuying || isVendorSkipBuying) {
                        allFalse = false;
                    } else {
                        allTrue = false;
                    }
                }
                

                if (allTrue) {
                    resultMapping.put('case', 3);
                } else if (allFalse) {
                    resultMapping.put('case', 4);
                } else {
                    resultMapping.put('case', 2);
                }
            }
        }
        return resultMapping;
    }

    @AuraEnabled
    public static Boolean userProfileBuyerCheck(Id selectUserProfileId, Integer condition) {
        User getUser = [SELECT Id, ProfileId, profile.Name FROM USER WHERE ProfileId = :selectUserProfileId LIMIT 1];
        Boolean result = true;

        if (condition == 2 || condition == 4) {
            if (getUser.ProfileId == selectUserProfileId && getUser.profile.Name != 'Buyer Profile') {
                result = false;
            }
        }

        if (condition == 3) {
            if (getUser.ProfileId == selectUserProfileId && getUser.profile.Name != 'Planner Profile') {
                result = false;
            }
        }
        return result;
    }

    @auraEnabled
    public static void excelUploadForNewMediaPlan(String campaignId, String strMediaPlanList){
        System.debug('campaignId :: '+ campaignId);
        List<MediaPlan__c> jsonMediaPlanList = (List<MediaPlan__c>) JSON.deserialize(strMediaPlanList,List<MediaPlan__c>.class);        
        List<MediaPlan__c> mpList = new List<MediaPlan__c>();
        System.debug('jsonMediaPlanList :: '+ jsonMediaPlanList);
        Set<Id> mediaTypeIds = new Set<Id>();
        Set<Id> mediaSubtypeIds = new Set<Id>();

        for(MediaPlan__c obj : jsonMediaPlanList){
            mediaTypeIds.add(obj.NewMediaTypeId__c);
            mediaSubtypeIds.add(obj.MediaSubtype__c);
        }
        List<RecordType> planRecordTypeList = Commons.getSObjectRecordType('MediaPlan__c',null);
        System.debug('planRecordTypeList :: ' + planRecordTypeList);
        Map<String, Id> recordTypeMap = new Map<String, Id>();
        for(RecordType rt : planRecordTypeList){
            recordTypeMap.put(rt.Name, rt.Id);
        }
        
        Map<Id, MediaType__c> mediaTypeMap = new Map<Id, MediaType__c>([SELECT Id, Name FROM MediaType__c WHERE Id IN :mediaTypeIds]);
        Map<Id, MediaSubtype__c> mediaSubtypeMap = new Map<Id, MediaSubtype__c>([SELECT Id, Name, MediaType__c FROM MediaSubtype__c WHERE Id IN :mediaSubtypeIds]);
        for(MediaPlan__c obj : jsonMediaPlanList){
            System.debug('obj :: '+ obj);
            MediaPlan__c mp = obj;
            MediaType__c mediaTypeRslt = mediaTypeMap.get(mp.NewMediaTypeId__c);
            MediaSubtype__c mediaSubtypeRslt = mediaSubtypeMap.get(mp.MediaSubtype__c);
            if (mediaTypeRslt != null && mediaSubtypeRslt != null){
                mp.NewMediaTypeId__c = mediaTypeRslt.Id;
                mp.NewMediaType__c = mediaTypeRslt.Name;
                mp.MediaType__c = mediaTypeRslt.Name;
                mp.MediaSubtype__c = mediaSubtypeRslt.Name;

                system.debug('1 - mp : ' + mp);

                String recordTypeName = mp.MediaType__c;
                // Set Media Plan RecordType
                if (mp.NewMediaType__c.toLowerCase().contains('fee')){
                    recordTypeName = 'Fee';
                }else if(mp.NewMediaType__c.toLowerCase().contains('bidda') ||
                mp.NewMediaType__c.toLowerCase().contains('ecomm') ||
                mp.NewMediaType__c.toLowerCase().contains('search') ||
                mp.NewMediaType__c.toLowerCase().contains('seo') ||
                mp.NewMediaType__c.toLowerCase().contains('content')) {
                    recordTypeName = 'Digital';
                }else if(mp.NewMediaType__c == 'tv' || mp.NewMediaType__c == 'radio') {
                    recordTypeName = 'Standard';
                }
                else if(mp.NewMediaType__c == 'CATV-WPP Media'
                        || mp.NewMediaType__c == 'OOH-WPP Media'
                        || mp.NewMediaType__c == 'Programmatic'
                        || mp.NewMediaType__c == 'Content - GOAT'
                        || mp.NewMediaType__c == 'Content-GOAT') {
                    recordTypeName = 'Standard';
                }
                

                system.debug('2 - mp : ' + mp);
                System.debug('recordTypeName :: ' + recordTypeName);
                System.debug('mp.NewMediaType__c :: ' + mp.NewMediaType__c);
                if(recordTypeName == null && recordTypeName == '' || recordTypeName == 'Non-Media'){
                    // MediaType__c 없을 때, default Standard
                    recordTypeName = 'Standard';
                    mp.RecordTypeId = recordTypeMap.get(recordTypeName);
                }else{
                    mp.RecordTypeId = recordTypeMap.get(recordTypeName);
                }
                system.debug('3 - mp : ' + mp);
                mpList.add(mp);
            }
        }
        if(mpList.size() > 0){
            insert mpList;
        }
    }

    @AuraEnabled
    public static string disposedCampaign(String campaignId){
        try {
            Campaign__c cam = [SELECT Id, Name, Disposed__c FROM Campaign__c WHERE Id =:campaignId];
            if(cam.Disposed__c){
                return 'already Disposed';
            }else{
                cam.Name = '[폐기] ' + Cam.Name;
                cam.Disposed__c = true;
                update cam;
                return 'SUCCESS';
            }
        } catch (Exception e) {
            return 'Error : ' + e.getMessage() + ' line : ' + e.getLineNumber();
        }
    }

    @AuraEnabled
    public static String createOrderLog(List<MediaPlan__c> mpList){
        try {
            System.debug('mpList ::: ' + mpList);
            List<Media_Plan_Log__c> mpLogList = new List<Media_Plan_Log__c>();
            for(MediaPlan__c mp : mpList){
                Media_Plan_Log__c mpl = new Media_Plan_Log__c();
                mpl.Name = mp.Name + ' Log_' + String.valueOf(mp.IsMerged__c);
                mpl.Campaign__c = mp.Campaign__c;
                mpl.checkMerged__c = String.valueOf(mp.IsMerged__c);
                mpl.Media_Plan__c = mp.Id;
                mpLogList.add(mpl);
            }
            System.debug('mpLogList ::: ' + mpLogList);
            insert mpLogList;

            return 'Success';
        } catch (Exception e) {
            System.debug('Error : ' + e.getMessage() + ' line : ' + e.getLineNumber());
            return e.getMessage();
        }
    }

    @AuraEnabled
    public static Map<String, Object> saveAdminEdit(
            List<MediaPlan__c>          mediaPlanList,
            List<MediaPlanDetail__c>    existDetailList,
            List<MediaPlanDetail__c>    detailListToCreate,
            List<MediaPlanDetail__c>    deletedDetailList
        ){
        Map<String, Object> resMap = new Map<String, Object>();

        try {
            Database.executeBatch(new SaveAdminEditBatch(
                mediaPlanList,
                existDetailList,
                detailListToCreate,
                deletedDetailList
            ), 1);

            resMap.put('flag', 'successs');
        } catch (Exception e) {
            resMap.put('flag', 'fail');
            resMap.put('errorMessage', '[' + e.getLineNumber() + ']' + e.getMessage());
        }
        return resMap;
    }




    public class MediaPlanWrapper {
        public String  Id;
        public String  Name;

        public String  StartDate_c;   // "2025-12-01"
        public String  EndDate_c;     // "2026-01-31"

        public String  Vendor_c;

        public Decimal GrossCost_c;
        public Decimal CTC_c;

        public Boolean IsRevising_c;

        public String  EstimateStatus_c;
        public String  TaxBillingType_c;

        public String  Media_c;
        public Decimal MediaNet_c;

        public String  Estimate_c;

        public Boolean ExistsPlanDetail_c;
        public Decimal InitGrossCost_c;

        public String  ACType_c;
        public Decimal AC_c;
        public Decimal MC_c;

        public String  NewMediaType_c;
        public String  NewMediaTypeId_c;

        public Boolean IsMerged_c;

        public String  MediaVendorMapping_c;

        public List<MediaPlanDetailWrapper> MediaPlanDetail_r;

        public VendorWrapper Vendor_r;
        public MediaWrapper  Media_r;
        public EstimateWrapper Estimate_r;
        public MediaVendorMappingWrapper MediaVendorMapping_r;

        public List<Object> bookingMonthList; // because it can contain 12 and "01"

        public Boolean hasDetailAfterSendIO;
        public Boolean hasDetails;
    }

    public class MediaPlanDetailWrapper {
        public String  MediaPlan_c;
        public String  Id;
        public String  Name;

        public Decimal ActualCost_c;
        public Decimal ActualCostNet_c;
        public Decimal FM_ActualCostNet_c;

        public String  Vendor_c;

        public Boolean Cancel_c;

        public String  PlanDetailStatus_c;
        public String  MediaType_c;
        public String  Status_c;

        public String  Campaign_c;

        public Decimal PlanCost_c;

        public Integer SortNumber_c;

        public String  TaxBillingType_c;

        public String  IO_c;
        public String  Order_c;

        public String  CreatedDate; // "2026-01-13T00:17:41.000Z"

        public Decimal Media_Comm_Refundable_c;

        public Integer BillingMonth_c;
        public Integer BookingMonth_c;

        public Integer BookingYear_c;
        public Integer BillingYear_c;

        public Boolean PleaseConfirm_c;

        public Decimal AgencyCommission_c;
        public Decimal PlanAgencyCommission_c;

        public Decimal MediaCommission_c;
        public Decimal FM_MediaCommission_c;

        public VendorWrapper Vendor_r;
        public IOWrapper    IO_r;
        public OrderWrapper Order_r;

        public Boolean hasAfterSendIO;
    }

    // ---------- Nested "_r" wrappers ----------

    public class VendorWrapper {
        public String Name;
        public String Id;
    }

    public class IOWrapper {
        public String Name;
        public String IO_Status_c;
        public String TaxBillingType_c;
        public String Id;
    }

    public class OrderWrapper {
        public String Name;
        public String Id;
    }

    public class MediaWrapper {
        public String MasterMediaName_c;
        public String Media_Type_c;
        public String Id;
        public MediaTypeWrapper Media_Type_r;
    }

    public class MediaTypeWrapper {
        public String ViewType_c;
        public String Id;
    }

    public class EstimateWrapper {
        public String Name;
        public String Status_c;
        public String Id;
    }

    public class MediaVendorMappingWrapper {
        public Boolean IsSkipBuying_c;
        public String  MediaVendor_c;
        public String  Id;
        public MediaVendorWrapper MediaVendor_r;
    }

    public class MediaVendorWrapper {
        public Boolean IsSkipBuying_c;
        public String  Id;
    }


    public class SortWrapper{
        @AuraEnabled public String Label {get;set;}
        @AuraEnabled public String Value {get;set;}
    }

}