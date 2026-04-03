/**
 * @description       :
 * @author            : GeonSang.Park@sobetec.com
 * @group             :
 * @last modified on  : 03-19-2025
 * @last modified by  : geonsang.park@sobetec.com
**/
@isTest
public with sharing class CampaignDetailController_TEST {

    @TestSetup
    static void makeData(){
        // UTIL_TestDataFactory.setData();
    }

    @isTest
    static void unitTest(){
        
        Test.startTest();
        Agency__c agency = UTIL_TestDataFactory.createAgency();
        insert agency;
        Client__c client = UTIL_TestDataFactory.createClient(agency.Id);
        insert client;
        Employee__c employ = New Employee__c(Name='TestBuyer');
        insert employ;
        Product__c productCustom = UTIL_TestDataFactory.createProduct(client.Id);
        insert productCustom;
        Currency__c CurrencyCustom = UTIL_TestDataFactory.createCurrency();
        insert CurrencyCustom;
        Media__c media = UTIL_TestDataFactory.createMedia('Outdoor');
        insert media;
        MediaType__c mediaType = UTIL_TestDataFactory.createMediaType('Outdoor', 'Traditional', 100);
        insert mediaType;
        MediaSubtype__c  mediaSubtype = UTIL_TestDataFactory.createMediaSubtype('Outdoor', mediaType.Id, 'Outdoor');
        insert mediaSubtype;
        Vendor__c vendor = UTIL_TestDataFactory.createVendor(false);
        insert vendor;
        MediaVendorMapping__c mapping = UTIL_TestDataFactory.createMediaVendorMapping(media.Id, vendor.Id);
        insert mapping;
        Campaign__c campaign = UTIL_TestDataFactory.createCampaign('Campaign', client.Id, productCustom.Id, CurrencyCustom.Id);
        insert campaign;
        MediaPlan__c mediaPlan = UTIL_TestDataFactory.createMediaPlan('Outdoor', campaign.Id, client.Id, productCustom.Id, media.Id, mapping.Id);
        insert mediaPlan;
        MediaPlan__c mediaPlan2 = UTIL_TestDataFactory.createMediaPlan('Outdoor', campaign.Id, client.Id, productCustom.Id, media.Id, mapping.Id);
        insert mediaPlan2;
        
        Estimate__c estimate = UTIL_TestDataFactory.createEstimate(campaign.Id);
        estimate.EstimateByForeignCurrency__c = false;
        estimate.Comments__c = '';
        estimate.ShowTax__c = false;

        insert estimate;
        Estimate__c estimateWithPlans = UTIL_TestDataFactory.createEstimateWithPlans(campaign.Id, new List<Mediaplan__c>{mediaPlan,mediaPlan2});
        //insert estimateWithPlans;
        Order__c orderCustom = UTIL_TestDataFactory.createOrder(UserInfo.getUserId(), estimateWithPlans.Id);
        insert orderCustom;
        MediaPlanDetail__c mediaPlanDetail = UTIL_TestDataFactory.createMediaPlanDetail(mediaPlan.Id, orderCustom.Id, media.Id, vendor.Id, 'TV', campaign.Id, 'MINDSHARE');
        insert mediaPlanDetail;
        MediaPlanDetail__c mediaPlanDetail2 = UTIL_TestDataFactory.createMediaPlanDetail(mediaPlan2.Id, orderCustom.Id, media.Id, vendor.Id, 'TV', campaign.Id, 'MINDSHARE');
        insert mediaPlanDetail2;
        IO__c io = UTIL_TestDataFactory.createIO(client.Id, orderCustom.Id, productCustom.Id, vendor.Id, mediaPlanDetail.Id, campaign.Id);
        insert io;
        IO__c io2 = UTIL_TestDataFactory.createIO(client.Id, orderCustom.Id, productCustom.Id, vendor.Id, mediaPlanDetail2.Id, campaign.Id);
        insert io2;
        Order__c orderUpdate = UTIL_TestDataFactory.createOrderWithMediaPlanDetailAndIO(orderCustom.Id, mediaPlanDetail.Id, io.Id);
        update orderUpdate;
        Order__c orderUpdate2 = UTIL_TestDataFactory.createOrderWithMediaPlanDetailAndIO(orderCustom.Id, mediaPlanDetail2.Id, io.Id);
        update orderUpdate2;
        MediaPlanDetail__c mediaPlanDetailUpdate = UTIL_TestDataFactory.createMediaPlanDetailWithIO(mediaPlanDetail.Id, io.Id);
        update mediaPlanDetailUpdate;
        MediaPlanDetail__c mediaPlanDetailUpdate2 = UTIL_TestDataFactory.createMediaPlanDetailWithIO(mediaPlanDetail2.Id, io2.Id);
        update mediaPlanDetailUpdate2;
        CampaignDetailController.getSortList();
        String strSql = 'SELECT \nId, Name, MediaType__c, NewMediaType__c, Client__c, Product__c, \n';
        strSql += 'Description__c, StartDate__c, EndDate__c, Vendor__c, MediaNet__c, MediaGross__c, MC__c, OpenGrossCost__c, \n';
        strSql += 'ACType__c, AC__c, AgencyCommission__c, GrossCost__c, FM_ClientDetail__c, UnitPrice__c, Quantity__c, MediaProduct__c, \n';
        strSql += 'Position__c, MaterialForm__c, FM_ClientName__c, InitGrossCost__c, FM_MediaDetail__c, FM_MediaName__c, \n';
        strSql += 'Agency__c, Team__c, Estimate__c, Status__c, Media__r.Name, Cancel__c, Billed__c, IO__c, MediaSubtype__c, \n';
        strSql += 'EstimateHistory__c, IsChecked__c, Partner__c, Vendor__r.Name, MediaCommission__c, AddForBilling__c, \n';
        strSql += 'Material__c, IsRevising__c, EstimateStatus__c, TaxBillingType__c, MediaVendorMapping__r.Name, MediaVendorMapping__c, Category__c,\n ';
        strSql += 'MediaVendorMapping__r.Media__c, MediaVendorMapping__r.MediaVendor__c, NewMediaTypeId__c, CTC__c, IsMerged__c, \n';
        strSql += 'Estimate__r.Name, Estimate__r.Status__c, CreatedBy.id, Estimate__r.AgencyName__c, IO__r.IO_Status__c, IO__r.Name, \n';
        strSql += 'PartnerType__c, DigitalChannel__c, DigitalMediaName__c, ExistsPlanDetail__c, Media__r.MasterMediaName__c \n';
        strSql += 'FROM MediaPlan__c \n';
        strSql += 'ORDER BY Name Desc';
        List<MediaPlan__c> mpList = Database.query(strSql);        
        String outputMP = JSON.serialize(mpList);
        CampaignDetailController.createOrderLog(mpList);
        try{
            CampaignDetailController.createOrderLog(null);
        }catch(Exception e){
            System.debug(e.getMessage());
        }
        CampaignDetailController.getAllMappingCheck(outputMP);
        List<Map<String, Object>> mediaPlanDataList = new List<Map<String, Object>>();
        List<String> ownerIds = new List<String>();
        for(MediaPlan__c mp : mpList){
            Map<String, Object> mediaPlanData = new Map<String, Object>();
            mediaPlanData.put('MediaType__c',mp.MediaType__c);
            mediaPlanData.put('NewMediaType__c',mp.NewMediaType__c);            
            mediaPlanData.put('Client__c',mp.Client__c);
            mediaPlanData.put('StartDate__c', mp.StartDate__c);
            mediaPlanData.put('EndDate__c', mp.EndDate__c);
            ownerIds.add(mp.CreatedBy.id);
            mediaPlanDataList.add(mediaPlanData);
        }
        String outputJson = JSON.serialize(mediaPlanDataList);
        
        String mpdSql = 'SELECT \nId, Name, MediaPlan__c, ActualCost__c, FM_ActualCostNet__c, Vendor__c,  Vendor__r.Name, Cancel__c, PlanDetailStatus__c,  MediaType__c, ';
        mpdSql += '\n       Description__c, Status__c, PreviousOrderId__c, Campaign__c,  BookingAmount__c, PlanCost__c,  SortNumber__c, Start_Date__c, End_Date__c, ';
        mpdSql += '\n       PreviousIONo__c, IO__c, Order__c, IO__r.Name, IO__r.IO_Status__c, Order__r.Name, CreatedDate, IO__r.TaxBillingType__c, ';
        mpdSql += '\n       BillingMonth__c, BookingMonth__c, BookingYear__c, BillingYear__c, PleaseConfirm__c, AgencyCommission__c, MediaCommission__c, FM_MediaCommission__c ';
        mpdSql += '\n       FROM MediaPlanDetail__c      ';
        List<MediaPlanDetail__c> mpdList = Database.query(mpdSql);
        
        String outputMPD = JSON.serialize(mpdList);
        List<Map<String,Object>> planDetailMap = new List<Map<String,Object>>();
        List<Map<String,Object>> wrapList = new List<Map<String, Object>>();
        List<Map<String,Object>> wrapList2 = new List<Map<String, Object>>();
        //(List<Map<String, Object>>) JSON.deserializeUntyped(outputMP);
        for(MediaPlan__c mp : mpList){
            Map<String,Object> plan = new Map<String,Object>();
            Map<String,Object> planAdd = new Map<String,Object>();
            plan.put('Id', mp.Id);
            plan.put('Name', mp.Name);
            plan.put('StartDate', mp.StartDate__c);
            plan.put('EndDate', mp.EndDate__c);
            plan.put('Vendor', mp.Vendor__c);
            plan.put('TaxBillingType', mp.TaxBillingType__c == null ? 'Consignment' : mp.TaxBillingType__c);
            plan.put('ACType', mp.ACType__c);
            plan.put('AC', mp.AC__c);
            plan.put('MC', mp.MC__c);
            plan.put('AgencyCommission', mp.AgencyCommission__c);
            plan.put('MediaCommission', mp.MediaCommission__c);
            plan.put('IsMerged', true);
            planAdd.put('sobjectType','MediaPlan__c');
            planAdd.put('Campaign__c',campaign.Id);
            planAdd.put('Client__c',client.Id);
            planAdd.put('Product__c',campaign.Product__c);
            planAdd.put('Media__c',media.Id);
            planAdd.put('NewMediaTypeId__c',mediaType.Id);
            planAdd.put('MediaSubtype__c',mediaSubtype.Id);
            planAdd.put('Vendor__c',mp.Vendor__c);
            planAdd.put('MediaVendorMapping__c',mp.MediaVendorMapping__c);
            planAdd.put('StartDate__c',mp.StartDate__c);
            planAdd.put('EndDate__c',mp.EndDate__c);
            planAdd.put('Status__c','Draft');
            planAdd.put('Description__c',mp.Description__c);
            planAdd.put('Material__c','');
            planAdd.put('Quantity__c',mp.Quantity__c);
            planAdd.put('Position__c',mp.Position__c);
            planAdd.put('MaterialForm__c',mp.MaterialForm__c);
            planAdd.put('Category__c',mp.Category__c);
            planAdd.put('MediaProduct__c',mp.MediaProduct__c);
            planAdd.put('DigitalChannel__c',mp.DigitalChannel__c);
            planAdd.put('DigitalMediaName__c',mp.DigitalMediaName__c);
            planAdd.put('ACType__c',mp.ACType__c);
            planAdd.put('AC__c',mp.AC__c);
            planAdd.put('AgencyCommission__c',mp.AgencyCommission__c);
            planAdd.put('GrossCost__c',mp.GrossCost__c);
            planAdd.put('MC__c',mp.MC__c);
            planAdd.put('MediaNet__c',mp.MediaNet__c);
            planAdd.put('CTC__c',mp.CTC__c);
            
            for(MediaPlanDetail__c mpd : mpdList){
                Map<String,Object> newMap = new Map<String,Object>();
                newMap.put('ActualCost',mpd.ActualCost__c);
                newMap.put('BillingMonth',mpd.BillingMonth__c);
                newMap.put('BillingYear',mpd.BillingYear__c);
                newMap.put('BookingMonth',mpd.BookingMonth__c);
                newMap.put('BookingYear',mpd.BookingYear__c);
                newMap.put('StartDate',mpd.Start_Date__c);
                newMap.put('EndDate',mpd.End_Date__c);
                newMap.put('MediaPlan',mpd.MediaPlan__c);
                newMap.put('PlanCost',mpd.PlanCost__c);
                newMap.put('Description',mpd.Description__c);
                newMap.put('Vendor',mpd.Vendor__c);
                newMap.put('MediaType',mpd.MediaType__c);
                newMap.put('Campaign',mpd.Campaign__c);
                newMap.put('MCAmount',6000000);
                newMap.put('ACAmount',5000000);
                newMap.put('ActualCostNet',mpd.FM_ActualCostNet__c);
                planDetailMap.add(newMap);
            }
            plan.put('planDetailList', planDetailMap);
            wrapList.add(plan);
            wrapList2.add(planAdd);
        }

        CampaignDetailController.excelUploadForNewMediaPlan(campaign.Id, JSON.serialize(wrapList2));
        System.debug(planDetailMap);
        System.debug(wrapList);
        CampaignDetailController.getPicklist('Media__c', 'MediaType__c');
        CampaignDetailController.authorityCheck(campaign.Id);
        CampaignDetailController.getMediaType('MediaType__c', 'name');
        CampaignDetailController.save(campaign,outputMP,estimate,agency.Name,outputMPD);
        CampaignDetailController.deleteCampaign(campaign.Id);
        CampaignDetailController.createOrderCheck(mpList[0]);
        // CampaignDetailController.getCampaignInfoAndRels(campaign.Id);
        CampaignDetailController.getEstimateInfoAndRelsByCampIdSort(campaign.Id,'name asc');
        CampaignDetailController.getEstimateInfoAndRelsByEstimateIdSort(estimate.Id, 'name asc');
        CampaignDetailController.getEstimateInfosByCampId(campaign.Id);
        CampaignDetailController.getMediaPlanForOrderSort(campaign.Id,'name asc');
        CampaignDetailController.getMediaPlanForExcelUpload(orderCustom.Id);
        CampaignDetailController.getApprovalHistoryInfos(estimate.Id);
        CampaignDetailController.doNewEstimate(campaign, outputMP);
        CampaignDetailController.getCampaignData(campaign.Id);
        CampaignDetailController.newMediaPlanDetail(campaign.Id,JSON.serialize(wrapList),ownerIds,'');
        List<mediaPlanDetail__c> newMediaPlanDetails = [SELECT Id, Name, MediaPlan__c FROM MediaPlanDetail__c];
        CampaignDetailController.newMediaPlanDetail2(campaign.Id,newMediaPlanDetails);
        List<mediaPlanDetail__c> newMediaPlanDetails2 = [SELECT Id, OwnerId, Name, Media_Type__c, Cancel__c, MediaType__c, SortNumber__c,
        Start_Date__c, End_Date__c, Agency__c, PlanCost__c, ActualCost__c, ActualCostNet__c,
        BillingMonth__c, BookingMonth__c, BillingYear__c, Description__c, Status__c, PlanDetailStatus__c,
        MediaPlan__c, MediaPlan__r.Client__c, MediaPlan__r.Estimate__c, MediaPlan__r.Media__c,
        MediaPlan__r.ExistsPlanDetail__c, MediaPlan__r.GrossCost__c, MediaPlan__r.AgencyCommission__c, MediaPlan__r.InitGrossCost__c,
        Vendor__c, Vendor__r.Name, Vendor__r.IsSkipBuying__c,
        Order__c, MediaPlan__r.Media__r.Media_Type__r.ViewType__c,
        Campaign__c, Campaign__r.Product__c,
        MediaVendorMapping__r.IsSkipBuying__c, MediaVendorMapping__r.IsSkipBuyingMedia__c FROM MediaPlanDetail__c];
        CampaignDetailController.CreateOrder(campaign.Id,newMediaPlanDetails2,ownerIds,'');
        CampaignDetailController.getMediaPlanInfoAndDetails(outputMP,orderCustom.Id);
        CampaignDetailController.newMediaPlans(outputJson);
        CampaignDetailController.getIsEditUnable();
        CampaignDetailController.getPlanStatus();
        CampaignDetailController.getFeePlanStatus();
        CampaignDetailController.getDetailStatus();
        CampaignDetailController.getMediaTypeWithNotStandardIO();
        CampaignDetailController.fetchFieldsWithLayout('MediaPlan__c','All');


        CampaignDetailController.reviseOnlyMediaPlan(mediaPlan.Id);

        CampaignDetailController.reviseSaveMediaPlan(mediaPlan);

        CampaignDetailController.deleteMediaPlanList(outputMP);

        // CampaignDetailController.newMediaPlanDetailForExcelUpload(campaign.Id,JSON.serialize(wrapList),'comment',orderCustom.Id);

        CampaignDetailController.cancelMediaPlanDetail(mediaPlanDetail.Id);
        CampaignDetailController.userProfileBuyerCheck(UserInfo.getProfileId(), 2);
        CampaignDetailController.userProfileBuyerCheck(UserInfo.getProfileId(), 3);
        CampaignDetailController.userProfileBuyerCheck(UserInfo.getProfileId(), 4);


        Test.stopTest();

    }

    @isTest
    static void module_Test1(){
        Test.startTest();
        Agency__c agency = UTIL_TestDataFactory.createAgency();
        insert agency;
        Client__c client = UTIL_TestDataFactory.createClient(agency.Id);
        insert client;
        Product__c productCustom = UTIL_TestDataFactory.createProduct(client.Id);
        insert productCustom;
        Currency__c CurrencyCustom = UTIL_TestDataFactory.createCurrency();
        insert CurrencyCustom;
        Media__c media = UTIL_TestDataFactory.createMedia('Outdoor');
        insert media;
        Vendor__c vendor = UTIL_TestDataFactory.createVendor(false);
        insert vendor;
        MediaVendorMapping__c mapping = UTIL_TestDataFactory.createMediaVendorMapping(media.Id, vendor.Id);
        insert mapping;
        Campaign__c campaign = UTIL_TestDataFactory.createCampaign('Campaign', client.Id, productCustom.Id, CurrencyCustom.Id);

        CampaignDetailController.newCampaign(campaign);
        CampaignDetailController.getRowsPerPageFromKey('CampaignList');
        CampaignDetailController.getRowsPerPageFromKey('MediaPlan');
        CampaignDetailController.getRowsPerPageFromKey('Order');
        CampaignDetailController.getRowsPerPageFromKey('Search');
        CampaignDetailController.getRowsPerPageFromKey('MDF');
        CampaignDetailController.getRowsPerPageFromKey('Client');
        CampaignDetailController.disposedCampaign(campaign.Id);
        try {
            CampaignDetailController.disposedCampaign(null);
        } catch (Exception e) {
            System.debug(e.getMessage());
        }
        CampaignDetailController.cancelCampaign(campaign.Id);
        Test.stopTest();
    }

    @isTest
    static void module_Test(){
        Test.startTest();
        Agency__c agency = UTIL_TestDataFactory.createAgency();
        insert agency;
        Client__c client = UTIL_TestDataFactory.createClient(agency.Id);
        insert client;
        Product__c productCustom = UTIL_TestDataFactory.createProduct(client.Id);
        insert productCustom;
        Currency__c CurrencyCustom = UTIL_TestDataFactory.createCurrency();
        insert CurrencyCustom;
        Media__c media = UTIL_TestDataFactory.createMedia('Outdoor');
        insert media;
        Vendor__c vendor = UTIL_TestDataFactory.createVendor(false);
        insert vendor;
        MediaVendorMapping__c mapping = UTIL_TestDataFactory.createMediaVendorMapping(media.Id, vendor.Id);
        insert mapping;
        Campaign__c campaign = UTIL_TestDataFactory.createCampaign('Campaign', client.Id, productCustom.Id, CurrencyCustom.Id);
        insert campaign;
        MediaPlan__c mediaPlan = UTIL_TestDataFactory.createMediaPlan('Outdoor', campaign.Id, client.Id, productCustom.Id, media.Id, mapping.Id);
        mediaPlan.MC__c = 0;
        insert mediaPlan;
        Estimate__c estimate = UTIL_TestDataFactory.createEstimate(campaign.Id);
        estimate.EstimateByForeignCurrency__c = false;
        estimate.Comments__c = '';
        estimate.ShowTax__c = false;
        insert estimate;

        Estimate__c estimateWithPlans = UTIL_TestDataFactory.createEstimateWithPlans(campaign.Id, new List<Mediaplan__c>{mediaPlan});
        Order__c orderCustom = UTIL_TestDataFactory.createOrder(UserInfo.getUserId(), estimateWithPlans.Id);
        insert orderCustom;
        MediaPlanDetail__c mediaPlanDetail = UTIL_TestDataFactory.createMediaPlanDetail(mediaPlan.Id, orderCustom.Id, media.Id, vendor.Id, 'TV', campaign.Id, 'MINDSHARE');
        insert mediaPlanDetail;
        IO__c io = UTIL_TestDataFactory.createIO(client.Id, orderCustom.Id, productCustom.Id, vendor.Id, mediaPlanDetail.Id, campaign.Id);
        insert io;
        Order__c orderUpdate = UTIL_TestDataFactory.createOrderWithMediaPlanDetailAndIO(orderCustom.Id, mediaPlanDetail.Id, io.Id);
        update orderUpdate;
        MediaPlanDetail__c mediaPlanDetailUpdate = UTIL_TestDataFactory.createMediaPlanDetailWithIO(mediaPlanDetail.Id, io.Id);
        update mediaPlanDetailUpdate;

        CampaignDetailController.reviseSaveMediaPlanDetail(mediaPlanDetail);
        CampaignDetailController.cancelMediaPlanDetail(mediaPlanDetail.Id);
        
        Test.stopTest();
    }

    @isTest
    static void insertExcelRowFile_Test(){
        Test.startTest();
        Agency__c agency = UTIL_TestDataFactory.createAgency();
        insert agency;
        Client__c client = UTIL_TestDataFactory.createClient(agency.Id);
        insert client;
        Product__c productCustom = UTIL_TestDataFactory.createProduct(client.Id);
        insert productCustom;
        Currency__c CurrencyCustom = UTIL_TestDataFactory.createCurrency();
        insert CurrencyCustom;
        Media__c media = UTIL_TestDataFactory.createMedia('Outdoor');
        insert media;
        Vendor__c vendor = UTIL_TestDataFactory.createVendor(false);
        insert vendor;
        MediaVendorMapping__c mapping = UTIL_TestDataFactory.createMediaVendorMapping(media.Id, vendor.Id);
        insert mapping;
        Campaign__c campaign = UTIL_TestDataFactory.createCampaign('Campaign', client.Id, productCustom.Id, CurrencyCustom.Id);
        insert campaign;
        MediaPlan__c mediaPlan = UTIL_TestDataFactory.createMediaPlan('Outdoor', campaign.Id, client.Id, productCustom.Id, media.Id, mapping.Id);
        mediaPlan.MC__c = 0;
        insert mediaPlan;

        List<Map<String,Object>> JsonData = new List<Map<String, Object>>();
        Map<String,Object> JsonExcel = new Map<String,Object>();
        List<String> keyList = new List<String>{'No','코드','광고주','매체','편성명','신탁지사','영업국','품목명','소재명',
                                                '심의번호','초수',
                                                // '시작일','종료일',
                                                '회수','편성단가','방송금액','%','할인금액',
                                                '보상금액','청구금액','시급',
                                                // '거래시작일','거래종료일',
                                                '구분','요일','시작시간',
                                                '종료시간','중밴드 위치','공동/이월여부','보상구분','판매시장','판매경로',
                                                '방송지역','품목코드','대표소재코드','소재코드','청구지사','광고유형'
                                                // , '입력일자'
                                            };

        JsonExcel.put('No', 1);
        JsonExcel.put('코드', '10030300');
        JsonExcel.put('광고주', '구글코리아 유한회사');
        JsonExcel.put('매체', 'KBS-2TV');
        JsonExcel.put('편성명', '1박2일(일)');
        JsonExcel.put('신탁지사', '본사');
        JsonExcel.put('영업국', '영업1국');
        JsonExcel.put('품목명', '구글 창구캠페인');
        JsonExcel.put('소재명', '구글 창구캠페인');
        JsonExcel.put('심의번호', '23-TH-02-660');
        JsonExcel.put('초수', 30);
        JsonExcel.put('시작일', '23-03-19');
        JsonExcel.put('종료일', '23-03-19');
        JsonExcel.put('회수', 1);
        JsonExcel.put('편성단가', 22200000);
        JsonExcel.put('방송금액', 22200000);
        JsonExcel.put('%', '-32');
        JsonExcel.put('할인금액', -7155000);
        JsonExcel.put('보상금액', 0);
        JsonExcel.put('청구금액', 15045000);
        JsonExcel.put('시급', 'SA');
        JsonExcel.put('거래시작일', '23-03-19');
        JsonExcel.put('거래종료일', '23-03-19');
        JsonExcel.put('구분', '방송');
        JsonExcel.put('요일', '일');
        JsonExcel.put('시작시간', '18:15');
        JsonExcel.put('종료시간', '20:05');
        JsonExcel.put('중밴드 위치', '');
        JsonExcel.put('공동/이월여부', '');
        JsonExcel.put('보상구분', '');
        JsonExcel.put('판매시장', '정기물');
        JsonExcel.put('판매경로', '일반');
        JsonExcel.put('방송지역', '서울부산대구광주대전전주창원제주울산춘천청주강릉포항진주여수충주삼척원주안동목포');
        JsonExcel.put('품목코드', '00043');
        JsonExcel.put('대표소재코드', '001');
        JsonExcel.put('소재코드', '001');
        JsonExcel.put('청구지사', '본사');
        JsonExcel.put('광고유형', '프로그램');
        JsonExcel.put('입력일자', '2023-02-23');
        JsonData.add(JsonExcel);
        CampaignDetailController.insertExcelRowFile(JsonData, campaign.Id, mediaPlan.Id, client.Id, '한국방송광고진흥공사', keyList);
        CampaignDetailController.insertExcelRowFile(JsonData, campaign.Id, mediaPlan.Id, client.Id, '에스비에스', keyList);
        Test.stopTest();
    }

    @isTest
    static void unitTest2(){
        
        Test.startTest();
        Agency__c agency = UTIL_TestDataFactory.createAgency();
        insert agency;
        Client__c client = UTIL_TestDataFactory.createClient(agency.Id);
        insert client;
        Employee__c employ = New Employee__c(Name='TestBuyer');
        insert employ;
        Product__c productCustom = UTIL_TestDataFactory.createProduct(client.Id);
        insert productCustom;
        Currency__c CurrencyCustom = UTIL_TestDataFactory.createCurrency();
        insert CurrencyCustom;
        Media__c media = UTIL_TestDataFactory.createMedia('TV');
        insert media;
        MediaType__c mediaType = UTIL_TestDataFactory.createMediaType('TV', 'Traditional', 100);
        insert mediaType;
        MediaSubtype__c  mediaSubtype = UTIL_TestDataFactory.createMediaSubtype('TV', mediaType.Id, 'TV');
        insert mediaSubtype;
        Vendor__c vendor = new Vendor__c(Name='한국방송광고진흥공사', Vendor_Code__c='VCode', Status__c='Finance Approval', Business_Registration_No__c='Test001', Business_type__c='Test', Address__c='서울특별시 종로구 종로 1 (종로1가, 교보생명빌딩 11층)',
        IsSkipBuying__c=false, Person_in_charge_Name__c='TestUser', Person_in_charge_Email__c='Test@test.com');
        insert vendor;
        MediaVendorMapping__c mapping = UTIL_TestDataFactory.createMediaVendorMapping(media.Id, vendor.Id);
        insert mapping;
        Campaign__c campaign = UTIL_TestDataFactory.createCampaign('Campaign', client.Id, productCustom.Id, CurrencyCustom.Id);
        insert campaign;
        MediaPlan__c mediaPlan = UTIL_TestDataFactory.createMediaPlan('Outdoor', campaign.Id, client.Id, productCustom.Id, media.Id, mapping.Id);
        insert mediaPlan;
        MediaPlan__c mediaPlan2 = UTIL_TestDataFactory.createMediaPlan('Outdoor', campaign.Id, client.Id, productCustom.Id, media.Id, mapping.Id);
        insert mediaPlan2;
        
        Estimate__c estimate = UTIL_TestDataFactory.createEstimate(campaign.Id);
        estimate.EstimateByForeignCurrency__c = false;
        estimate.Comments__c = '';
        estimate.ShowTax__c = false;

        insert estimate;
        Estimate__c estimateWithPlans = UTIL_TestDataFactory.createEstimateWithPlans(campaign.Id, new List<Mediaplan__c>{mediaPlan,mediaPlan2});
        //insert estimateWithPlans;
        Order__c orderCustom = UTIL_TestDataFactory.createOrder(UserInfo.getUserId(), estimateWithPlans.Id);
        insert orderCustom;
        MediaPlanDetail__c mediaPlanDetail = UTIL_TestDataFactory.createMediaPlanDetail(mediaPlan.Id, orderCustom.Id, media.Id, vendor.Id, 'TV', campaign.Id, 'MINDSHARE');
        insert mediaPlanDetail;
        MediaPlanDetail__c mediaPlanDetail2 = UTIL_TestDataFactory.createMediaPlanDetail(mediaPlan2.Id, orderCustom.Id, media.Id, vendor.Id, 'TV', campaign.Id, 'MINDSHARE');
        insert mediaPlanDetail2;
        IO__c io = UTIL_TestDataFactory.createIO(client.Id, orderCustom.Id, productCustom.Id, vendor.Id, mediaPlanDetail.Id, campaign.Id);
        insert io;
        IO__c io2 = UTIL_TestDataFactory.createIO(client.Id, orderCustom.Id, productCustom.Id, vendor.Id, mediaPlanDetail2.Id, campaign.Id);
        insert io2;
        Order__c orderUpdate = UTIL_TestDataFactory.createOrderWithMediaPlanDetailAndIO(orderCustom.Id, mediaPlanDetail.Id, io.Id);
        update orderUpdate;
        Order__c orderUpdate2 = UTIL_TestDataFactory.createOrderWithMediaPlanDetailAndIO(orderCustom.Id, mediaPlanDetail2.Id, io.Id);
        update orderUpdate2;
        MediaPlanDetail__c mediaPlanDetailUpdate = UTIL_TestDataFactory.createMediaPlanDetailWithIO(mediaPlanDetail.Id, io.Id);
        update mediaPlanDetailUpdate;
        MediaPlanDetail__c mediaPlanDetailUpdate2 = UTIL_TestDataFactory.createMediaPlanDetailWithIO(mediaPlanDetail2.Id, io2.Id);
        update mediaPlanDetailUpdate2;
        CampaignDetailController.getSortList();
        String strSql = 'SELECT \nId, Name, MediaType__c, NewMediaType__c, Client__c, Product__c, \n';
        strSql += 'Description__c, StartDate__c, EndDate__c, Vendor__c, MediaNet__c, MediaGross__c, MC__c, OpenGrossCost__c, \n';
        strSql += 'ACType__c, AC__c, AgencyCommission__c, GrossCost__c, FM_ClientDetail__c, UnitPrice__c, Quantity__c, MediaProduct__c, \n';
        strSql += 'Position__c, MaterialForm__c, FM_ClientName__c, InitGrossCost__c, FM_MediaDetail__c, FM_MediaName__c, \n';
        strSql += 'Agency__c, Team__c, Estimate__c, Status__c, Media__r.Name, Cancel__c, Billed__c, IO__c, MediaSubtype__c, \n';
        strSql += 'EstimateHistory__c, IsChecked__c, Partner__c, Vendor__r.Name, MediaCommission__c, AddForBilling__c, \n';
        strSql += 'Material__c, IsRevising__c, EstimateStatus__c, TaxBillingType__c, MediaVendorMapping__r.Name, MediaVendorMapping__c, Category__c,\n ';
        strSql += 'MediaVendorMapping__r.Media__c, MediaVendorMapping__r.MediaVendor__c, NewMediaTypeId__c, CTC__c, \n';
        strSql += 'Estimate__r.Name, Estimate__r.Status__c, CreatedBy.id, Estimate__r.AgencyName__c, IO__r.IO_Status__c, IO__r.Name, \n';
        strSql += 'PartnerType__c, DigitalChannel__c, DigitalMediaName__c, ExistsPlanDetail__c, Media__r.MasterMediaName__c \n';
        strSql += 'FROM MediaPlan__c \n';
        strSql += 'ORDER BY Name Desc';
        List<MediaPlan__c> mpList = Database.query(strSql);        
        String outputMP = JSON.serialize(mpList);                
        List<Map<String, Object>> mediaPlanDataList = new List<Map<String, Object>>();
        List<String> ownerIds = new List<String>();
        for(MediaPlan__c mp : mpList){
            Map<String, Object> mediaPlanData = new Map<String, Object>();
            mediaPlanData.put('MediaType__c',mp.MediaType__c);
            mediaPlanData.put('NewMediaType__c',mp.NewMediaType__c);            
            mediaPlanData.put('Client__c',mp.Client__c);
            mediaPlanData.put('StartDate__c', mp.StartDate__c);
            mediaPlanData.put('EndDate__c', mp.EndDate__c);
            ownerIds.add(mp.CreatedBy.id);
            mediaPlanDataList.add(mediaPlanData);
        }
        String outputJson = JSON.serialize(mediaPlanDataList);
        
        String mpdSql = 'SELECT \nId, Name, MediaPlan__c, ActualCost__c, FM_ActualCostNet__c, Vendor__c,  Vendor__r.Name, Cancel__c, PlanDetailStatus__c,  MediaType__c, ';
        mpdSql += '\n       Description__c, Status__c, PreviousOrderId__c, Campaign__c,  BookingAmount__c, PlanCost__c,  SortNumber__c, Start_Date__c, End_Date__c, ';
        mpdSql += '\n       PreviousIONo__c, IO__c, Order__c, IO__r.Name, IO__r.IO_Status__c, Order__r.Name, CreatedDate, IO__r.TaxBillingType__c, ';
        mpdSql += '\n       BillingMonth__c, BookingMonth__c, BookingYear__c, BillingYear__c, PleaseConfirm__c, AgencyCommission__c, MediaCommission__c, FM_MediaCommission__c ';
        mpdSql += '\n       FROM MediaPlanDetail__c      ';
        List<MediaPlanDetail__c> mpdList = Database.query(mpdSql);
        
        String outputMPD = JSON.serialize(mpdList);
        List<Map<String,Object>> planDetailMap = new List<Map<String,Object>>();
        List<Map<String,Object>> wrapList = new List<Map<String, Object>>();
        List<Map<String,Object>> wrapList2 = new List<Map<String, Object>>();
        //(List<Map<String, Object>>) JSON.deserializeUntyped(outputMP);
        for(MediaPlan__c mp : mpList){
            Map<String,Object> plan = new Map<String,Object>();
            Map<String,Object> planAdd = new Map<String,Object>();
            plan.put('Id', mp.Id);
            plan.put('Name', mp.Name);
            plan.put('StartDate', mp.StartDate__c);
            plan.put('EndDate', mp.EndDate__c);
            plan.put('Vendor', mp.Vendor__c);
            plan.put('TaxBillingType', mp.TaxBillingType__c == null ? 'Consignment' : mp.TaxBillingType__c);
            plan.put('ACType', mp.ACType__c);
            plan.put('AC', mp.AC__c);
            plan.put('MC', mp.MC__c);
            plan.put('AgencyCommission', mp.AgencyCommission__c);
            plan.put('MediaCommission', mp.MediaCommission__c);
            plan.put('IsMerged', true);
            planAdd.put('sobjectType','MediaPlan__c');
            planAdd.put('Campaign__c',campaign.Id);
            planAdd.put('Client__c',client.Id);
            planAdd.put('Product__c',campaign.Product__c);
            planAdd.put('Media__c',media.Id);
            planAdd.put('NewMediaTypeId__c',mediaType.Id);
            planAdd.put('MediaSubtype__c',mediaSubtype.Id);
            planAdd.put('Vendor__c',mp.Vendor__c);
            planAdd.put('MediaVendorMapping__c',mp.MediaVendorMapping__c);
            planAdd.put('StartDate__c',mp.StartDate__c);
            planAdd.put('EndDate__c',mp.EndDate__c);
            planAdd.put('Status__c','Draft');
            planAdd.put('Description__c',mp.Description__c);
            planAdd.put('Material__c','');
            planAdd.put('Quantity__c',mp.Quantity__c);
            planAdd.put('Position__c',mp.Position__c);
            planAdd.put('MaterialForm__c',mp.MaterialForm__c);
            planAdd.put('Category__c',mp.Category__c);
            planAdd.put('MediaProduct__c',mp.MediaProduct__c);
            planAdd.put('DigitalChannel__c',mp.DigitalChannel__c);
            planAdd.put('DigitalMediaName__c',mp.DigitalMediaName__c);
            planAdd.put('ACType__c',mp.ACType__c);
            planAdd.put('AC__c',mp.AC__c);
            planAdd.put('AgencyCommission__c',mp.AgencyCommission__c);
            planAdd.put('GrossCost__c',mp.GrossCost__c);
            planAdd.put('MC__c',mp.MC__c);
            planAdd.put('MediaNet__c',mp.MediaNet__c);
            planAdd.put('CTC__c',mp.CTC__c);
            
            for(MediaPlanDetail__c mpd : mpdList){
                Map<String,Object> newMap = new Map<String,Object>();
                newMap.put('ActualCost',mpd.ActualCost__c);
                newMap.put('BillingMonth',mpd.BillingMonth__c);
                newMap.put('BillingYear',mpd.BillingYear__c);
                newMap.put('BookingMonth',mpd.BookingMonth__c);
                newMap.put('BookingYear',mpd.BookingYear__c);
                newMap.put('StartDate',mpd.Start_Date__c);
                newMap.put('EndDate',mpd.End_Date__c);
                newMap.put('MediaPlan',mpd.MediaPlan__c);
                newMap.put('PlanCost',mpd.PlanCost__c);
                newMap.put('Description',mpd.Description__c);
                newMap.put('Vendor',mpd.Vendor__c);
                newMap.put('MediaType',mpd.MediaType__c);
                newMap.put('Campaign',mpd.Campaign__c);
                newMap.put('MCAmount',6000000);
                newMap.put('ACAmount',5000000);
                newMap.put('ActualCostNet',mpd.FM_ActualCostNet__c);
                planDetailMap.add(newMap);
            }
            plan.put('planDetailList', planDetailMap);
            wrapList.add(plan);
            wrapList2.add(planAdd);
        }

        CampaignDetailController.newMediaPlanDetailForExcelUpload(campaign.Id,JSON.serialize(wrapList),'comment',orderCustom.Id);

        


        Test.stopTest();

    }

}