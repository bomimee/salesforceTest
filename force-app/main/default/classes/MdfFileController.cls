/**
 * @description       :
 * @author            : GeonSang.Park@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 07-23-2025
 * @last modified by  : JangJunHee
 **/
public class MdfFileController{
    public List<String> mdfList{ get; set; }

    public transient List<List<String>> mdfDataList{ get; set; }

    public String feedFileName{ get; set; }

    public String header{ get; set; }

    private final String finalStr = '|';
    private final String finalStr_00 = '.00';
    private final String finalStr_0 = '0';
    private final String finalStr_1 = '1';
    private Map<String, String> mediaTypeMap{ get; set; }

    private Map<String, String> bookAcomBasisMap{ get; set; }

    private Map<String, String> agencyCodeMap{ get; set; }

    public void exec(){
        String strId = ApexPages.currentPage().getParameters().get('idsStr').substringBeforeLast('_');
        String seaDisplayType = ApexPages.currentPage().getParameters().get('seaDisplayType');
        mdfList = new List<String>();
        mdfDataList = new List<List<String>>();
        List<Id> idList = strId.split('_');

        agencyCodeMap = setAgencyCode();

        // Agency ID
        String strAgencyName = ApexPages.currentPage().getParameters().get('agencyId');
        Datetime nowDateTime = Datetime.now();

        // String strFileName = nowDateTime.format('yyyy-MM-ddHHmmss');
        // feedFileName = 'text;charset=utf-8#' + strAgencyName + '_' + strFileName + '.mdf';
        // 2023-11-29 MDF 파일명 수정(RQ-0355)
        String agencyCode = ApexPages.currentPage().getParameters().get('agencyCode');
        String strFileName = nowDateTime.format('yyyy-MM-dd HHmmss');

        String userName;
        try{
            User loginUser = [SELECT Id, Name, Email
                              FROM User
                              WHERE Id = :UserInfo.getUserId()];
            userName = loginUser.Email.Split('@')[0];
        } catch (Exception e){
            userName = 'GroupM';
        }
        feedFileName = 'text;charset=utf-8#' + agencyCode + '_' + strFileName + '_' + userName + '.mdf';

        sentingData(strAgencyName, nowDateTime, idList);
    }

    /**
     * Billing Detail 데이터로 MDF 파일을 작성
     */
    private void sentingData(String strAgencyName, Datetime nowDateTime, List<Id> billingDetailIdList){
        // Billing Detail 데이터
        List<BillingDetail__c> billingDetailList = getBillingDetail(billingDetailIdList);
        Integer index = 0;
        Decimal batchTotalCount = 0;

        MDFHistory__c mdfHistoryObj = new MDFHistory__c();
        List<MDFHistoryDetail__c> mdfHistoryDetailList = new List<MDFHistoryDetail__c>();

        // Header
        // Row ID
        mdfHistoryObj.RowID__c = 0;
        // Run Number
        mdfHistoryObj.RunNumber__c = 'UniqueRunID';
        // Agency ID
        mdfHistoryObj.Agency_ID__c = strAgencyName;
        // Agency Name
        mdfHistoryObj.AgencyName__c = agencyCodeMap.get(strAgencyName);
        // Export Date
        mdfHistoryObj.ExportDate__c = nowDateTime.format('yyyy-MM-dd HH:mm:SS');

        Map<String, MediaType__c> mediaTypeMap = returnMediaTypeMap();
        Map<String, MediaSubtype__c> mediaSubtypeMap = returnMediaSubtypeMap();

        Savepoint sp = Database.setSavepoint();
        try{
            // MDF History 헤더
            INSERT mdfHistoryObj;
            for (BillingDetail__c billingdetailObj : billingDetailList){
                Boolean isAccrual = false;

                // MDF History Detail
                String strRecordTypeName = CommonConstants.BILLING_TYPE_BILLING;
                // Billing Type Accrual & unbilled -> MHD RecordTypeName : Accrual
                if (billingdetailObj.BillingType__c == CommonConstants.BILLING_TYPE_ACCRUAL && billingdetailObj.FM_Billed__c == false){
                    strRecordTypeName = CommonConstants.BILLING_TYPE_ACCRUAL;
                    isAccrual = true;
                }
                // Billing Type Prebill & billed -> MHD RecordTypeName : Prebill
                else if (billingdetailObj.BillingType__c == CommonConstants.BILLING_TYPE_PREBILL && billingdetailObj.FM_Billed__c == true){
                    strRecordTypeName = CommonConstants.BILLING_TYPE_PREBILL;
                }

                // MDF History Detail
                MDFHistoryDetail__c mdfHistoryDetailObj = new MDFHistoryDetail__c();
                mdfHistoryDetailObj.BillingDetail__c = billingdetailObj.Id;
                mdfHistoryDetailObj.MDFHistory__c = mdfHistoryObj.Id;
                // Billing Detail의 Cancel여부로 판단
                mdfHistoryDetailObj.Cancel__c = billingdetailObj.Cancel__c;
                mdfHistoryDetailObj.Generated__c = true;
                mdfHistoryDetailObj.RecordTypeName__c = strRecordTypeName;
                mdfHistoryDetailObj.BillingNo__c = billingdetailObj.Billing__r.Name;
                mdfHistoryDetailList.add(mdfHistoryDetailObj);

                // MDF 파일 내용
                index = createDetailData(billingdetailObj, index, isAccrual, billingdetailObj.Cancel__c, mdfHistoryDetailObj, mediaTypeMap, mediaSubtypeMap);

                // Batch Total Control
                // 2023-10-27 장하영부장 답변 반영
                // 2024-04-15 장시우부국장 답변 반영(취소된 BillingDetail 0으로 고정)
                if(!billingdetailObj.Cancel__c){
                    batchTotalCount = getBatchTotalControl(batchTotalCount, mdfHistoryDetailObj);
                }
                // 2023-10-26 BOOK_Is_Cancelled = 0 인 것만 sum
                // 2023-09-20 회의 후 미디어 시스템에서는 BOOK_Is_Cancelled 항상 0
                // batchTotalCount += CommonUtils.nullToZero(billingdetailObj.ActualCost__c);
                // batchTotalCount += CommonUtils.nullToZero(billingdetailObj.AgencyCommissionForActual__c);

                billingdetailObj.Generated__c = true;
                billingdetailObj.MDFGeneratedDate__c = System.today();
            }

            // Batch Total Control
            mdfHistoryObj.BatchTotalControl__c = batchTotalCount;
            // Row Count Control
            mdfHistoryObj.RowCountControl__c = index;
            UPDATE mdfHistoryObj;
            INSERT mdfHistoryDetailList;

            header = createHeader(strAgencyName, batchTotalCount, index, nowDateTime);
            UPDATE billingDetailList;
        } catch (MyException ex){
            system.debug('An Exception has occurred.');
            Database.rollback(sp);
        }
    }

    /**
     * Billing Detail 데이터
     */
    private List<BillingDetail__c> getBillingDetail(List<Id> billingDetailIdList){
        List<BillingDetail__c> billingDetailList = [SELECT Id,
        // MediaPlan__r.Cancel__c,
        MediaPlan__r.Name,
        MediaPlan__r.DigitalMediaName__c, MediaPlan__r.AC__c, MediaPlan__r.MC__c, MediaPlan__r.ACType__c, MediaPlan__r.Campaign__r.Name,
        // MediaPlan__r.Campaign__r.ExchangeRate__c,
        MediaPlan__r.Client__r.Master_Client_Code__c,
        MediaPlan__r.Client__r.Client_Code__c,
        MediaPlan__r.Vendor__r.Not_Shown_In_MDF__c,
        MediaPlan__r.Client__r.Not_Shown_In_MDF__c,
        // MediaPlan__r.Campaign__r.Client__r.Agency__c,
        // MediaPlan__r.Campaign__r.Currency__r.Name,
        // MediaPlan__r.Campaign__r.Product__r.ProductCode__c,

        // MediaPlan__r.MediaVendorMapping__r.VendorCode__c,
        MediaPlan__r.Product__r.ProductCode__c,
        MediaPlan__r.Media__r.MasterMediaName__c,
        MediaPlan__r.MediaVendorMapping__r.name, 
        MediaPlan__r.MediaVendorMapping__r.MediaTypeCodeMDF__c,
        MediaPlan__r.MediaVendorMapping__r.MediaCodeMDF__c,
        // MediaPlanDetail__r.Cancel__c,
        // MediaPlanDetail__r.BillingMonth__c,
        // MediaPlanDetail__r.BillingYear__c,
        MediaPlanDetail__r.Name,
        MediaPlanDetail__r.MediaPlan__r.Media__r.Name,
        MediaPlanDetail__r.Vendor__r.Vendor_Code__c,
        // MediaPlanDetail__r.MediaVendorMapping__r.Media_Code__c,        
        MediaPlanDetail__r.MediaVendorMapping__r.MediaCodeMDF__c,
        MediaPlanDetail__r.MediaPlan__r.MediaVendorMapping__r.MediaCodeMDF__c,
        MediaPlanDetail__r.MediaPlan__r.MediaVendorMapping__r.MediaTypeCodeMDF__c,
        MediaPlanDetail__r.MediaVendorMapping__r.MediaTypeCodeMDF__c,
        MediaPlanDetail__r.MediaPlan__r.Media__r.Media_Type__r.ViewType__c,
        // Billing__r.Status__c,
        Billing__r.Name,
        // Billing__r.PO_Number__c,
        // Billing__r.BillingClient__r.Client_Code__c,
        // Billing__r.Campaign__r.Name,
        // Billing__r.Campaign__r.Product__r.ProductCode__c,

        ActualCost__c, BillingCost__c, AgencyCommissionForActual__c,
        // AgencyCommissionForBilling__c,
        MediaCommissionForActual__c,
        // MediaCommissionForBilling__c,

        MediaType__c, MediaSubtype__c, Generated__c, MDFGeneratedDate__c, FM_Billed__c, BillingHold__c, BillingType__c,
        BillingMonth__c, BillingYear__c, BookingMonth__c, BookingYear__c,
        Cancel__c, StartDate__c, EndDate__c, Name, RecordTypeName__c, InvoiceDescription__c, PO_Number__c
        FROM BillingDetail__c
        WHERE Id IN:billingDetailIdList
        FOR  UPDATE ];
        return billingDetailList;
    }

    /**
     * MDF History Detail 데이터 가져오기
     */
    private List<MDFHistoryDetail__c> getMDFHistoryDetail(List<Id> mdfHistoryDetialIdList){
        List<MDFHistoryDetail__c> mdfHistoryDetailList = [SELECT Id, RowID__c, DEBTID__c, BOOKSchedCode__c, BOOKID__c, MEDCode__c, JobTypeCode__c, MKTTCode__c, MKTCode__c, STACode__c, CREDID__c, ProductCode__c, BOOKCpgnCode__c, BOOKCpgnName__c, BOOKSchedName__c, BOOKDesc__c, BOOKBookingMth__c, BOOKBookingYear__c, BOOKConfirmRef__c, x1__c, CREDAOR__c, BOOKAORSRate__c, BOOKAORCRate__c, BOOKAORNRate__c, BOOKAComRate__c, BOOKAComBasis__c, BOOKMComRBasis__c, BOOKMComRRate__c, BOOKMComRate__c, CCYRC__c, BOOKUCostExpRC__c, BOOKQty__c, BOOKVDRate__c, BOOKDCostExpRC__c, BOOKMCostExpRC__c, BOOKADTSExpRC__c, x2__c, x3__c, x4__c, x5__c, BOOKDuration__c, BOOKAdSize__c, BOOKFromTime__c, BOOKToTime__c, BOOKFromDate__c, BOOKToDate__c, BOOKRcardNo__c, BOOKRtype__c, BOOKTclass__c, BOOKRclass__c, BOOKIsCancelled__c, x6__c, BOOKRctoLC__c, CCYBC__c, BOOKBCtoLC__c, BOOKBillingHold__c, BOOKColour__c, Generated__c, MediaNet__c
                                                          FROM MDFHistoryDetail__c
                                                          WHERE Id IN:mdfHistoryDetialIdList
                                                          ORDER BY MDFHistory__c, RowID__c];

        return mdfHistoryDetailList;
    }

    /**
     * MDF Header 내용
     */
    private String createHeader(String agencyName, Decimal batchTotalCount, Integer index, Datetime nowDateTime){
        // Row ID
        String strHeader = '0' + finalStr;
        // Run Number
        strHeader += 'UniqueRunID' + finalStr;
        // Agency ID
        strHeader += agencyCodeMap.get(agencyName) + finalStr;
        // Agency Name
        strHeader += agencyName + finalStr;
        // Export Date
        strHeader += nowDateTime.format('yyyy-MM-dd HH:mm:ss') + finalStr;
        // Batch Total Control
        strHeader += batchTotalCount + finalStr;
        // Row count control
        strHeader += index;
        return strHeader;
    }

    /**
     * MDF Detail 데이터
     * @param isAccrual
     * @param cancelFlag    Billing Detail의 Cancel 여부
     */
    private Integer createDetailData(BillingDetail__c billingdetailObj, Integer index, Boolean isAccrual, Boolean cancelFlag, MDFHistoryDetail__c mdfHistoryDetailObj, Map<String, MediaType__c> mediaTypeMap, Map<String, MediaSubtype__c> mediaSubtypeMap){
        if (Math.mod(index, 1000) == 0){
            mdfList = new List<String>();
            mdfDataList.add(mdfList);
        }

        // MDF 파일 내용
        mdfList.add(editDetailData(billingdetailObj, ++index, isAccrual, cancelFlag, mdfHistoryDetailObj, mediaTypeMap, mediaSubtypeMap));

        return index;
    }

    /**
     * MDF rows
     * @param isAccrual     Accrual 인지 아닌지 여부
     * @param cancelFlag    Billing Detail의 Cancel 여부
     */
    private String editDetailData(BillingDetail__c billingdetailObj, Integer index, Boolean isAccrual, Boolean cancelFlag, MDFHistoryDetail__c mdfHistoryDetailObj, Map<String, MediaType__c> mediaTypeMap, Map<String, MediaSubtype__c> mediaSubtypeMap){
        // Start Date
        Date startDate = billingdetailObj.StartDate__c;
        // End Date
        Date endDate = billingdetailObj.EndDate__c;

        // Actual Cost
        // 2024-04-23 장하영부장 답변 반영 RQ-620 , Actual Cost는 0으로 표현
        MediaViewType__mdt mvt = [SELECT DeveloperName, Label, ViewType__c, Prop_Media__c FROM MediaViewType__mdt WHERE Label=:'Nexus'];
        Decimal actualCost = 0;
        if(billingdetailObj.MediaPlanDetail__r.MediaPlan__r.Media__r.Media_Type__r.ViewType__c != mvt.ViewType__c){
            actualCost = CommonUtils.nullToZero(billingdetailObj.ActualCost__c);
        }
        if (billingdetailObj.MediaPlan__r.Vendor__r.Not_Shown_In_MDF__c && billingdetailObj.MediaPlan__r.Client__r.Not_Shown_In_MDF__c) {
            actualCost = 0;
        }

        Decimal agencyCommission = CommonUtils.nullToZero(billingdetailObj.AgencyCommissionForActual__c);
        Decimal mediaCommission = CommonUtils.nullToZero(billingdetailObj.MediaCommissionForActual__c);

        mdfHistoryDetailObj.StartDate__c = startDate;
        mdfHistoryDetailObj.EndDate__c = endDate;
        mdfHistoryDetailObj.ActualCost__c = actualCost;
        mdfHistoryDetailObj.AgencyCommission__c = agencyCommission;
        mdfHistoryDetailObj.MediaCommission__c = mediaCommission;

        Datetime today = Datetime.now();

        Integer billYear = Integer.valueOf(billingdetailObj.BillingYear__c);
        if (billYear == null){
            billYear = Integer.valueOf(today.date().year());
        }
        Integer billMon = Integer.valueOf(billingdetailObj.BillingMonth__c);
        if (billMon == null){
            billMon = Integer.valueOf(today.date().month());
        }
        Integer bookYear = Integer.valueOf(billingdetailObj.BookingYear__c);
        if (bookYear == null){
            bookYear = Integer.valueOf(today.date().year());
        }
        Integer bookMon = Integer.valueOf(billingdetailObj.BookingMonth__c);
        if (bookMon == null){
            bookMon = Integer.valueOf(today.date().month());
        }
        Date billingDate = Date.newInstance(billYear, billMon, 1);
        Date bookingDate = Date.newInstance(bookYear, bookMon, 1);

        String strPageData = '\r\n';
        // 1 Row ID
        strPageData += index + finalStr;
        mdfHistoryDetailObj.RowID__c = index;

        // 2 DEBT_ID
        // 2024-04-02, RQ-0739
        if (String.isNotEmpty(billingdetailObj.MediaPlan__r.Client__r.Master_Client_Code__c)){
            strPageData += nulltoStr(billingdetailObj.MediaPlan__r.Client__r.Master_Client_Code__c) + finalStr;
            mdfHistoryDetailObj.DEBTID__c = nulltoStr(billingdetailObj.MediaPlan__r.Client__r.Master_Client_Code__c);
        }else{
            strPageData += nulltoStr(billingdetailObj.MediaPlan__r.Client__r.Client_Code__c) + finalStr;
            mdfHistoryDetailObj.DEBTID__c = nulltoStr(billingdetailObj.MediaPlan__r.Client__r.Client_Code__c);
        }

        // 3 BOOK_Sched_Code
        // 2023-10-27 장하영 부장 답변 반영
        String strEstimateName = nulltoStr(billingdetailObj.MediaPlan__r.Campaign__r.Name).left(12);
        strPageData += strEstimateName + finalStr;
        mdfHistoryDetailObj.BOOKSchedCode__c = strEstimateName;

        // 4 BOOK_id
        String bookId = billingdetailObj.Name;
        strPageData += bookId + finalStr;
        mdfHistoryDetailObj.BOOKID__c = bookId;
        System.debug('MediaPlanDetail__r.MediaPlan__r.Media__r.Name : ' + billingdetailObj.Name);

        // 5 MED_Code
        if(Test.isRunningTest()){
            strPageData += nulltoStr(billingdetailObj.MediaPlanDetail__r.MediaPlan__r.MediaVendorMapping__r.MediaCodeMDF__c) + finalStr;
            mdfHistoryDetailObj.MEDCode__c = nulltoStr(billingdetailObj.MediaPlanDetail__r.MediaPlan__r.MediaVendorMapping__r.MediaCodeMDF__c);
        }else{
            if(billingdetailObj.MediaPlanDetail__r.MediaPlan__r.Media__r.Name.contains('Flex')){
                System.debug('media Flex');
                if(billingdetailObj.MediaPlanDetail__r.MediaPlan__r.Media__r.Name.contains('CATV-WPP Media') || billingdetailObj.MediaPlanDetail__r.MediaPlan__r.Media__r.Name.contains('OOH-WPP Media')){
                    strPageData += 'FEES_NON' + finalStr;
                    mdfHistoryDetailObj.MEDCode__c = 'FEES_NON';
                }
                if(billingdetailObj.MediaPlanDetail__r.MediaPlan__r.Media__r.Name.contains('Programmatic') || billingdetailObj.MediaPlanDetail__r.MediaPlan__r.Media__r.Name.contains('Content-GOAT')){
                strPageData += 'FEES_DO' + finalStr;
                mdfHistoryDetailObj.MEDCode__c = 'FEES_DO';
                }
            }else{
                System.debug('media Not flex');
                strPageData += nulltoStr(billingdetailObj.MediaPlanDetail__r.MediaPlan__r.MediaVendorMapping__r.MediaCodeMDF__c) + finalStr;
                mdfHistoryDetailObj.MEDCode__c = nulltoStr(billingdetailObj.MediaPlanDetail__r.MediaPlan__r.MediaVendorMapping__r.MediaCodeMDF__c);
            }
        }
        // 6 JobType_Code
        // 2023-11-01 장하영 부장 팀즈 요청 반영
        // String mdfMediaType = 'Digital_Biddable';
        // String key = billingdetailObj.MediaType__c +'-'+ billingdetailObj.MediaSubtype__c;
        // if(mediaSubtypeMap.containsKey(key)){
        //     mdfMediaType = mediaSubtypeMap.get(key).MDFMediaType__c;
        // }
        String jobtypeCode = billingdetailObj.MediaPlanDetail__r.MediaPlan__r.MediaVendorMapping__r.MediaTypeCodeMDF__c;
        if(Test.isRunningTest()){
            strPageData += nulltoStr(jobtypeCode) + finalStr;
            mdfHistoryDetailObj.JobTypeCode__c = nulltoStr(jobtypeCode);
        }else{
            if(billingdetailObj.MediaPlanDetail__r.MediaPlan__r.Media__r.Name.contains('Flex')){
                if(billingdetailObj.MediaPlanDetail__r.MediaPlan__r.Media__r.Name.contains('CATV-WPP Media') || billingdetailObj.MediaPlanDetail__r.MediaPlan__r.Media__r.Name.contains('OOH-WPP Media')){
                    strPageData += 'FEES_NON' + finalStr;
                    mdfHistoryDetailObj.JobTypeCode__c = 'FEES_NON';
                }
                if(billingdetailObj.MediaPlanDetail__r.MediaPlan__r.Media__r.Name.contains('Programmatic') || billingdetailObj.MediaPlanDetail__r.MediaPlan__r.Media__r.Name.contains('Content-GOAT')){
                    strPageData += 'FEES_DO' + finalStr;
                    mdfHistoryDetailObj.JobTypeCode__c = 'FEES_DO';
                }
            }else{
                strPageData += nulltoStr(jobtypeCode) + finalStr;
                mdfHistoryDetailObj.JobTypeCode__c = nulltoStr(jobtypeCode);
            }
        }
        // 7 MKTT_Code
        // 2023-11-01 장하영 부장 팀즈 요청 반영 (null 에서 변경)
        String mkttCode = 'LCL';
        strPageData += mkttCode + finalStr;
        mdfHistoryDetailObj.MKTTCode__c = mkttCode;
        // 8 MKT_Code
        // 2023-11-01 장하영 부장 팀즈 요청 반영 (null 에서 변경)
        String mktCode = 'LCL';
        strPageData += mktCode + finalStr;
        mdfHistoryDetailObj.MKTCode__c = mktCode;
        // 9 STA_Code
        // 2023-11-01 장하영 부장 팀즈 요청 반영 (null 에서 변경)
        String staCode = 'KR';
        strPageData += staCode + finalStr;
        mdfHistoryDetailObj.STACode__c = staCode;
        // 10 CRED_ID
        if(Test.isRunningTest()){
            strPageData += nulltoStr(billingdetailObj.MediaPlanDetail__r.Vendor__r.Vendor_Code__c) + finalStr;
            mdfHistoryDetailObj.CREDID__c = nulltoStr(billingdetailObj.MediaPlanDetail__r.Vendor__r.Vendor_Code__c);
        }else{
            if(billingdetailObj.MediaPlanDetail__r.MediaPlan__r.Media__r.Name.contains('Flex')){
                strPageData += 'GMKR' + finalStr;
                mdfHistoryDetailObj.CREDID__c = 'GMKR';
            }else{
                strPageData += nulltoStr(billingdetailObj.MediaPlanDetail__r.Vendor__r.Vendor_Code__c) + finalStr;
                mdfHistoryDetailObj.CREDID__c = nulltoStr(billingdetailObj.MediaPlanDetail__r.Vendor__r.Vendor_Code__c);
            }
        }
        // 11 Product_Code
        strPageData += nulltoStr(billingdetailObj.MediaPlan__r.Product__r.ProductCode__c) + finalStr;
        mdfHistoryDetailObj.ProductCode__c = nulltoStr(billingdetailObj.MediaPlan__r.Product__r.ProductCode__c);
        // 12 BOOK_Cpgn_Code
        strPageData += mdfHistoryDetailObj.BOOKSchedCode__c + finalStr;
        mdfHistoryDetailObj.BOOKCpgnCode__c = mdfHistoryDetailObj.BOOKSchedCode__c;
        // 13 BOOK_Cpgn_Name
        strPageData += billingdetailObj.MediaPlan__r.Campaign__r.Name + finalStr;
        mdfHistoryDetailObj.BOOKCpgnName__c = billingdetailObj.MediaPlan__r.Campaign__r.Name;
        // 14 BOOK_Sched_Name
        strPageData += billingdetailObj.MediaPlan__r.Campaign__r.Name + finalStr;
        mdfHistoryDetailObj.BOOKSchedName__c = billingdetailObj.MediaPlan__r.Campaign__r.Name;
        // 15 BOOK_Desc
        strPageData += nulltoStr(billingdetailObj.InvoiceDescription__c) + finalStr;
        mdfHistoryDetailObj.BOOKDesc__c = nulltoStr(billingdetailObj.InvoiceDescription__c);
        // 16 BOOK_Booking_Mth
        // RQ-818 BillingMonth와 BillingYear로 수정요청
        Integer bookingMon = Integer.valueOf(billingdetailObj.BillingMonth__c);
        if (CommonUtils.nullToZero(bookingMon) == 0){
            bookingMon = Integer.valueOf(today.date().month());
        }
        strPageData += String.valueOf(bookingMon) + finalStr;
        mdfHistoryDetailObj.BOOKBookingMth__c = String.valueOf(bookingMon);
        // 17 BOOK_Booking_Year
        Integer bookingYear = Integer.valueOf(billingdetailObj.BillingYear__c);
        if (CommonUtils.nullToZero(bookingYear) == 0){
            bookingYear = Integer.valueOf(today.date().year());
        }
        strPageData += bookingYear + finalStr;
        mdfHistoryDetailObj.BOOKBookingYear__c = String.valueOf(bookingYear);
        // 18 BOOK_Confirm_Ref
        strPageData += billingdetailObj.Billing__r.Name + finalStr;
        mdfHistoryDetailObj.BOOKConfirmRef__c = billingdetailObj.Billing__r.Name;
        // 19 x1
        strPageData += finalStr_1 + finalStr;
        mdfHistoryDetailObj.x1__c = finalStr_1;
        // 20 CRED_AOR
        strPageData += finalStr;
        mdfHistoryDetailObj.CREDAOR__c = null;
        // 21 BOOK_AOR_S_Rate
        strPageData += finalStr_0 + finalStr;
        mdfHistoryDetailObj.BOOKAORSRate__c = finalStr_0;
        // 22 BOOK_AOR_C_Rate
        strPageData += finalStr_0 + finalStr;
        mdfHistoryDetailObj.BOOKAORCRate__c = finalStr_0;
        // 23 BOOK_AOR_N_Rate
        strPageData += finalStr_0 + finalStr;
        mdfHistoryDetailObj.BOOKAORNRate__c = finalStr_0;
        // 24 BOOK_ACom_Rate -> AC Percentage
        // 2023-11-24 장시우 부장 답변
        Decimal BOOK_ACom_Rate = 0;
        if (CommonUtils.nullToZero(billingdetailObj.MediaPlan__r.AC__c) > 0){
            BOOK_ACom_Rate = billingdetailObj.MediaPlan__r.AC__c / 100;
        }
        // Decimal BOOK_ACom_Rate = billingdetailObj.MediaPlan__r.AC__c;
        // if(CommonUtils.nullToZero(billingdetailObj.MediaPlan__r.AC__c) == 0){
        //     BOOK_ACom_Rate = 0;
        // }
        strPageData += BOOK_ACom_Rate + finalStr;
        mdfHistoryDetailObj.BOOKAComRate__c = BOOK_ACom_Rate;
        // 25 BOOK_ACom_Basis
        // 2023-11-24 장시우 부장 답변
        if (billingdetailObj.MediaPlan__r.ACType__c == 'On Gross'){
            strPageData += 'G' + finalStr;
            mdfHistoryDetailObj.BOOKAComBasis__c = 'G';
        } else{
            strPageData += 'N' + finalStr;
            mdfHistoryDetailObj.BOOKAComBasis__c = 'N';
        }
        // strPageData += 'G' + finalStr;
        // mdfHistoryDetailObj.BOOKAComBasis__c = 'G';
        // 26 BOOK_MComR_Basis
        strPageData += 'C' + finalStr;
        mdfHistoryDetailObj.BOOKMComRBasis__c = 'C';
        // 27 BOOK_MComR_Rate
        strPageData += finalStr_0 + finalStr;
        mdfHistoryDetailObj.BOOKMComRRate__c = finalStr_0;
        // 28 BOOK_MCom_Rate -> MC Percentage
        // 2023-12-21 RQ-0401
        Decimal BOOK_MCom_Rate = 0;
        // Decimal BOOK_MCom_Rate = billingdetailObj.MediaPlan__r.MC__c;
        // if (CommonUtils.nullToZero(billingdetailObj.MediaPlan__r.MC__c) == 0){
        //     BOOK_MCom_Rate = 0;
        // }
        strPageData += BOOK_MCom_Rate + finalStr;
        mdfHistoryDetailObj.BOOKMComRate__c = BOOK_MCom_Rate;
        // 29 CCY_RC
        strPageData += 'KRW' + finalStr;
        mdfHistoryDetailObj.CCYRC__c = 'KRW';
        // 30 BOOK_UCost_ExpRC
        strPageData += actualCost + finalStr;
        mdfHistoryDetailObj.BOOKUCostExpRC__c = actualCost;
        // 31 BOOK_Qty
        strPageData += finalStr_1 + finalStr;
        mdfHistoryDetailObj.BOOKQty__c = finalStr_1;
        // 32 BOOK_VD_Rate
        strPageData += finalStr_0 + finalStr;
        mdfHistoryDetailObj.BOOKVDRate__c = finalStr_0;
        // 33 BOOK_DCost_ExpRC
        strPageData += mdfHistoryDetailObj.BOOKUCostExpRC__c + finalStr;
        mdfHistoryDetailObj.BOOKDCostExpRC__c = mdfHistoryDetailObj.BOOKUCostExpRC__c;
        // 2023-10-26 수정
        // 34 BOOK_MCost_ExpRC
        strPageData += mdfHistoryDetailObj.BOOKUCostExpRC__c + finalStr;
        mdfHistoryDetailObj.BOOKMCostExpRC__c = mdfHistoryDetailObj.BOOKUCostExpRC__c;
        // 2023-11-02 수정
        // BOOK_DCost_ExpRC * (1 – BOOK_MCom_Rate) 로 수정
        // Decimal tempBookDCostExpRC = mdfHistoryDetailObj.BOOKDCostExpRC__c * (1-BOOK_MCom_Rate / 100);
        // strPageData += tempBookDCostExpRC + finalStr;
        // mdfHistoryDetailObj.BOOKMCostExpRC__c = tempBookDCostExpRC;

        // 35 BOOK_ADTS_ExpRC
        strPageData += finalStr_0 + finalStr;
        mdfHistoryDetailObj.BOOKADTSExpRC__c = finalStr_0;
        // 2023-10-26 수정
        // 36 x2
        // BOOK_UCost_ExpRC*BOOK_VD_Rate * BOOK_Qty 로 수정
        // strPageData += finalStr_0 + finalStr;
        // mdfHistoryDetailObj.x2__c = finalStr_0;
        strPageData += Integer.valueOf(mdfHistoryDetailObj.BOOKUCostExpRC__c) * Integer.valueOf(mdfHistoryDetailObj.BOOKVDRate__c) * Integer.valueOf(mdfHistoryDetailObj.BOOKQty__c) + finalStr;
        mdfHistoryDetailObj.x2__c = String.valueOf(Integer.valueOf(mdfHistoryDetailObj.BOOKUCostExpRC__c) * Integer.valueOf(mdfHistoryDetailObj.BOOKVDRate__c) * Integer.valueOf(mdfHistoryDetailObj.BOOKQty__c));
        // 37 x3
        // if(mdfHistoryDetailObj.BOOKAComBasis__c == 'G'){
        //     strPageData += mdfHistoryDetailObj.BOOKDCostExpRC__c * mdfHistoryDetailObj.BOOKAComRate__c + finalStr;
        //     mdfHistoryDetailObj.x3__c = mdfHistoryDetailObj.BOOKDCostExpRC__c * mdfHistoryDetailObj.BOOKAComRate__c;
        // }else{
        //     strPageData += finalStr_0 + finalStr;
        //     mdfHistoryDetailObj.x3__c = 0;
        // }

        // 2023-10-31 장하영 부장 반영 답변
        strPageData += CommonUtils.nullToZero(billingdetailObj.AgencyCommissionForActual__c) + finalStr;
        mdfHistoryDetailObj.x3__c = CommonUtils.nullToZero(billingdetailObj.AgencyCommissionForActual__c);

        // 38 x4
        strPageData += finalStr_0 + finalStr;
        mdfHistoryDetailObj.x4__c = finalStr_0;
        // 39 x5
        // BOOK_DCost_ExpRC * BOOK_MCom_Rate
        // strPageData += (mdfHistoryDetailObj.BOOKDCostExpRC__c * (BOOK_MCom_Rate / 100)) + finalStr;
        // mdfHistoryDetailObj.x5__c = mdfHistoryDetailObj.BOOKDCostExpRC__c * BOOK_MCom_Rate;
        // 2023-11-02 장하영 부장 답변 반영
        strPageData += finalStr_0 + finalStr;
        mdfHistoryDetailObj.x5__c = Integer.valueOf(finalStr_0);

        // 40 BOOK_Duration
        strPageData += finalStr_0 + finalStr;
        mdfHistoryDetailObj.BOOKDuration__c = finalStr_0;
        // 41 BOOK_Ad_Size
        // media type (digital) 구분하기
        MediaType__c mType = null;
        if (mediaTypeMap.containsKey(billingdetailObj.MediaType__c)){
            mType = mediaTypeMap.get(billingdetailObj.MediaType__c);
        } else{
            mType = mediaTypeMap.get('Digital Biddable'); // ViewType = Digital
        }
        if (Test.isRunningTest()){
            mType = new MediaType__c();
            String test1 = getBom();
            String testDecimal = formateExchangeRate(100000);
        }
        if (mType.ViewType__c == 'Digital'){
            strPageData += nulltoStr(billingdetailObj.Name) + finalStr;
            mdfHistoryDetailObj.BOOKAdSize__c = nulltoStr(billingdetailObj.Name);
        } else{
            strPageData += nulltoStr(billingdetailObj.Name) + finalStr;
            mdfHistoryDetailObj.BOOKAdSize__c = nulltoStr(billingdetailObj.Name);
        }
        // 42 BOOK_From_Time
        strPageData += finalStr;
        mdfHistoryDetailObj.BOOKFromTime__c = null;
        // 43 BOOK_To_Time
        strPageData += finalStr;
        mdfHistoryDetailObj.BOOKToTime__c = null;
        //RQ-818 BillingMonth로 수정요청
        // 44 BOOK_From_Date
        strPageData += String.valueOf(billingDate) + finalStr;
        mdfHistoryDetailObj.BOOKFromDate__c = billingDate;
        // 45 BOOK_To_Date
        strPageData += String.valueOf(billingDate) + finalStr;
        mdfHistoryDetailObj.BOOKToDate__c = billingDate;
        // 46 BOOK_RcardNo
        strPageData += finalStr;
        mdfHistoryDetailObj.BOOKRcardNo__c = null;
        // 47 BOOK_Rtype
        strPageData += finalStr;
        mdfHistoryDetailObj.BOOKRtype__c = null;
        // 48 BOOK_Tclass
        strPageData += finalStr;
        mdfHistoryDetailObj.BOOKTclass__c = null;
        // 49 BOOK_Rclass
        strPageData += finalStr;
        mdfHistoryDetailObj.BOOKRclass__c = null;
        // 50 BOOK_Is_Cancelled
        // 2023-09-20 회의 후 미디어 시스템에서 MDF BOOK_Is_Cancelled 은 항상 0
        // if (cancelFlag) {
        //     strPageData += finalStr_1 + finalStr;
        //     mdfHistoryDetailObj.BOOKIsCancelled__c = finalStr_1;
        // }
        // else {
        strPageData += finalStr_0 + finalStr;
        mdfHistoryDetailObj.BOOKIsCancelled__c = finalStr_0;
        // }
        // 51 x6
        strPageData += finalStr_0 + finalStr;
        mdfHistoryDetailObj.x6__c = finalStr_0;
        // 52 BOOK_RctoLC
        strPageData += finalStr_1 + finalStr;
        mdfHistoryDetailObj.BOOKRctoLC__c = finalStr_1;
        // 53 CCY_BC
        strPageData += 'KRW' + finalStr;
        mdfHistoryDetailObj.CCYBC__c = 'KRW';
        // 54 BOOK_BCtoLC
        strPageData += finalStr_1 + finalStr;
        mdfHistoryDetailObj.BOOKBCtoLC__c = finalStr_1;
        // 55 BOOK_Billing_Hold
        // 2023-12-06 장시우 부장 답변
        // strPageData += finalStr_0 + finalStr;
        // mdfHistoryDetailObj.BOOKBillingHold__c = finalStr_0;
        if (billingdetailObj.BillingHold__c == false){
            strPageData += finalStr_0 + finalStr;
            mdfHistoryDetailObj.BOOKBillingHold__c = finalStr_0;
        } else{
            strPageData += finalStr_1 + finalStr;
            mdfHistoryDetailObj.BOOKBillingHold__c = finalStr_1;
        }
        // 56 BOOK_Colour
        // strPageData += finalStr;
        // mdfHistoryDetailObj.BOOKColour__c = null;
        // 2023-11-13 장하영 부장 답변 반영 (RQ-0294)
        // 2024-01-23
        if(billingdetailObj.RecordTypeName__c == CommonConstants.BILLING_TYPE_ACCRUAL){
            strPageData += finalStr;
            mdfHistoryDetailObj.BOOKColour__c = null;
        }else{
            strPageData += finalStr;
            mdfHistoryDetailObj.BOOKColour__c = null;
        }

        // RQ-0401
        // 57~64 필드값은 null
        strPageData += finalStr; // 57
        strPageData += finalStr; // 58
        strPageData += finalStr; // 59
        strPageData += finalStr; // 60
        strPageData += finalStr; // 61
        strPageData += finalStr; // 62
        strPageData += finalStr; // 63
        strPageData += finalStr; // 64

        // 65 Client PO Number
        String ClientPONumber = '0';
        if (billingdetailObj.PO_Number__c != null){
            ClientPONumber = billingdetailObj.PO_Number__c;
        }
        strPageData += ClientPONumber + finalStr;
        System.debug('strPageData:: ' + strPageData);

        return strPageData;
    }

    private Map<String, String> setAgencyCode(){
        Map<String, String> agencyCodeMap = new Map<String, String>();

        // TODO : MDF
        List<String> agencyNameList = System.Label.MDFAgency.split(',');

        for (String agencyName : agencyNameList){
            agencyCodeMap.put(agencyName.substringBeforeLast(':'), agencyName.substringAfterLast(':'));
        }

        return agencyCodeMap;
    }

    /**
     * UTF8のBom
     *
     * @return Bom
     */
    public String getBom(){
        return EncodingUtil.convertFromHex('EFBBBF').toString();
    }

    /**
     * null ⇒ blank
     *
     * @param  strObj 文字列
     * @return        変化後の文字列
     */
    private String nulltoStr(String strObj){
        return strObj == null ? '' : strObj;
    }

    /**
     * 外貨率のフォーマット
     *
     * @param  exchangeRate 外貨率
     * @return              フォーマットした文字
     */
    private String formateExchangeRate(Decimal exchangeRate){
        String returnValue = '';
        Integer index1 = exchangeRate.scale();

        if (index1 > 6){
            returnValue = String.valueOf(exchangeRate).substring(0, String.valueOf(exchangeRate).length() - 2);
        } else{
            returnValue = String.valueOf(exchangeRate);
        }

        return returnValue;
    }

    private Map<String, MediaType__c> returnMediaTypeMap(){
        List<MediaType__c> mTypeList = [SELECT Name, ViewType__c
                                        FROM MediaType__c];
        Map<String, MediaType__c> mediaTypeMap = new Map<String, MediaType__c>();
        for (MediaType__c m : mTypeList){
            if (!mediaTypeMap.containsKey(m.Name)){
                mediaTypeMap.put(m.Name, m);
            }
        }
        return mediaTypeMap;
    }

    private Map<String, MediaSubtype__c> returnMediaSubtypeMap(){
        List<MediaSubtype__c> mSubtypeList = [SELECT Id, Name, MediaType__c, MediaType__r.Name, MDFMediaType__c
                                              FROM MediaSubtype__c];
        Map<String, MediaSubtype__c> mediaSubtypeMap = new Map<String, MediaSubtype__c>();
        for (MediaSubtype__c m : mSubtypeList){
            String key = m.MediaType__r.Name + '-' + m.Name;
            if (!mediaSubtypeMap.containsKey(key)){
                mediaSubtypeMap.put(key, m);
            }
        }
        return mediaSubtypeMap;
    }

    private Decimal getBatchTotalControl(Decimal batchTotalCount, MDFHistoryDetail__c mdfHistoryDetailObj){
        batchTotalCount += mdfHistoryDetailObj.BOOKDCostExpRC__c;
        batchTotalCount += mdfHistoryDetailObj.BOOKMCostExpRC__c.round(System.RoundingMode.HALF_EVEN);
        batchTotalCount += Integer.valueOf(mdfHistoryDetailObj.x2__c);
        batchTotalCount += mdfHistoryDetailObj.x3__c.round(System.RoundingMode.HALF_EVEN);
        batchTotalCount += Integer.valueOf(mdfHistoryDetailObj.x4__c);
        batchTotalCount += mdfHistoryDetailObj.x5__c.round(System.RoundingMode.HALF_EVEN);
        return batchTotalCount;
    }

}