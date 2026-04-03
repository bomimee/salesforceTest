/**
 * @description       :
 * @author            : deokjun.kim@sobetec.com
 * @group             :
 * @last modified on  : 11-13-2024
 * @last modified by  : geonsang.park@sobetec.com
**/
global without sharing class UTIL_TestDataFactory {
    /**
        Profile 가져오기
    */
    public static Profile getProfile(String profileName) {

        Profile pf = [SELECT Id FROM Profile WHERE Name = :profileName LIMIT 1];

        return pf;
    }

    /**
        User 생성
    */
    global static User createTestUser(String profileName) {

        Profile pf = getProfile(profileName);

        User u = new User(
            ProfileId = pf.Id
            , Alias = 'alias'
            , Username = 'test_gmkr@test.gmkr.com' + System.currentTimeMillis()
            , Email = 'test_gmkr@test.gmkr.com'
            , FirstName = 'test'
            , LastName = 'test'
            , LocaleSidKey = 'ko'
            , LanguageLocaleKey = 'en_US'
            , EmailEncodingKey = 'UTF-8'
            , TimeZoneSidKey = 'Asia/Seoul'
            , IsActive = true
            , FederationIdentifier = 'test' + System.currentTimeMillis()
        );

        return u;
    }

    /**
        User 생성 (User Name, Role 지정)
    */
    global static User createTestUser(String profileName, String roleName) {

        Profile pf = getProfile(profileName);
        List<UserRole> ur = [SELECT Id FROM UserRole WHERE DeveloperName LIKE :'%'+roleName+'%' LIMIT 1];

        User u = new User(
            ProfileId = pf.Id
            , Alias = 'alias'
            , Username = 'test_gmkr@test.gmkr.com' + System.currentTimeMillis()
            , Email = 'test_gmkr@test.gmkr.com'
            , FirstName = 'test'
            , LastName = 'test'
            , LocaleSidKey = 'ko'
            , LanguageLocaleKey = 'en_US'
            , EmailEncodingKey = 'UTF-8'
            , TimeZoneSidKey = 'Asia/Seoul'
            , UserRoleId = ur.size() > 0 ? ur[0].Id : null
            , IsActive = true
        );

        return u;
    }

        /**
        User 생성 (User Name, Role, FederationIdentifier 지정)
    */
    global static User createTestUser(String profileName, String roleName, String FederationIdentifier) {

        Profile pf = getProfile(profileName);
        List<UserRole> ur = [SELECT Id FROM UserRole WHERE DeveloperName LIKE :'%'+roleName+'%' LIMIT 1];

        User u = new User(
            ProfileId = pf.Id
            , Alias = 'alias'
            , Username = 'test_gmkr@test.gmkr.com' + System.currentTimeMillis()
            , Email = 'test_gmkr@test.gmkr.com'
            , FirstName = 'test'
            , LastName = 'test'
            , LocaleSidKey = 'ko'
            , LanguageLocaleKey = 'en_US'
            , EmailEncodingKey = 'UTF-8'
            , TimeZoneSidKey = 'Asia/Seoul'
            , UserRoleId = ur.size() > 0 ? ur[0].Id : null
            , IsActive = true
            , FederationIdentifier = FederationIdentifier
        );

        return u;
    }

    /*
     Community User 생성
	*/
    global static User CreateCommunityUser(String profileName, String contactId) {

        Profile pf = getProfile(profileName);

        User u = new User(
              ProfileId = pf.Id
            , Username = 'test_gmkr_' + System.currentTimeMillis() + '@test.gmkr.crm'
            , Email = 'test_gmkr@test.gmkr.com'
            , FirstName = 'test'
            , LastName = 'test'
            , CompanyName = 'CompanyName'
            , Title = 'title'
            , Alias = 'alias'
            , TimeZoneSidKey = 'Asia/Seoul'
            , EmailEncodingKey = 'UTF-8'
            , LanguageLocaleKey = 'en_US'
            , LocaleSidKey = 'en_US'
            , ContactId = contactId
            , IsActive = true
        );

        return u;

    }
    /**
        Account 생성
    */
    global static List<Account> createNumOfAccounts(Integer numOfAccounts) {
        List<Account> accList = new List<Account>();
        for(Integer i=0; i < numOfAccounts ; i++){
            accList.add(new Account(Name = 'test' + i, OwnerId = UserInfo.getUserId()));
        }

        return accList;
    }

    /**
        Contact 생성
    */
    global static List<Contact> createNumOfContacts(Integer numOfContacts) {
        List<Contact> conList = new List<Contact>();
        for(Integer i=0; i < numOfContacts ; i++) {
            conList.add(new Contact(FirstName = 'f_test'+i, LastName = 'l_test'+i));
        }

        return conList;
    }

    /**
        Account가 있는 Contact 생성
    */
    global static List<Contact> createNumOfContacts(Integer numOfContacts, String accountId) {
        List<Contact> conList = new List<Contact>();
        for(Integer i=0; i < numOfContacts ; i++) {
            conList.add(new Contact(FirstName = 'f_test'+i, LastName = 'l_test'+i, AccountId = accountId));
        }

        return conList;
    }

    /**
        Lead 생성
    */
    global static List<Lead> createNumOfLeads(Integer numOfLeads) {
        List<Lead> leadList = new List<Lead>();

        Schema.PicklistEntry[] pes = Schema.SObjectType.Lead.fields.Status.PicklistValues;
        for(Integer i=0; i < numOfLeads ; i++) {
            leadList.add(new Lead(Company = 'company'+i, Status = pes[0].getLabel(), LastName = 'l_test'+i));
        }

        return leadList;
    }

    /////////////////////////////////////////////////////////////////////////////////////////////////////////////////////// 데이터 생성 ///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

    /**
        Agency 생성
    */
    global static Agency__c createAgency() {
        Agency__c Agency = new Agency__c(Name='MINDSHARE', AgencyCode__c='MS');
        return Agency;
    }

    /**
        Client 생성
    */
    global static Client__c createClient(String AgencyId) {
        Client__c Client = new Client__c(Name='Test_Client', AgencyMapping__c=AgencyId, Status__c='Finance Approval', Client_Code__c='TC', Person_in_charge_Name__c='TestUser', Person_in_charge_Email__c='test@test.com', Opt_In__c=true, Tax__c='10');
        return Client;
    }

    /**
        Product 생성
    */
    global static Product__c createProduct(String ClientId) {
        Product__c ProductCusctom = new Product__c(Name='Test_Product', ProductGroup__c='PPD', ProductCode__c='KER', Client__c=ClientId);
        return ProductCusctom;
    }

    /**
        Currency 생성
    */
    global static Currency__c createCurrency() {
        Currency__c CurrencyCustom = new Currency__c(Name='KRW', Local_Name__c='KOREA', IsLocalCurrency__c=true, CurrencyDisplayUnit__c=0);
        return CurrencyCustom;
    }

    /**
        Media 생성
    */
    global static Media__c createMedia(String MediaType) {
        Media__c Media = new Media__c(Name='Media ' + MediaType, MediaType__c=MediaType, MasterMediaName__c='Media', Status__c='Approved');
        return Media;
    }

    /**
        Vendor 생성
    */
    global static Vendor__c createVendor(Boolean SkipBuying) {
        Vendor__c Vendor = new Vendor__c(Name='Vendor', Vendor_Code__c='VCode', Status__c='Finance Approval', Business_Registration_No__c='Test001', Business_type__c='Test', Address__c='서울특별시 종로구 종로 1 (종로1가, 교보생명빌딩 11층)',
                                             IsSkipBuying__c=SkipBuying, Person_in_charge_Name__c='TestUser', Person_in_charge_Email__c='Test@test.com');
        return Vendor;
    }

    /**
        MediaVendorMapping 생성
    */
    global static MediaVendorMapping__c createMediaVendorMapping(String MediaId, String VendorId) {
        MediaCode__c mc = new MediaCode__c(Name='BADUKTVTEST');
        insert mc;
        MediaVendorMapping__c VendorMapping =new MediaVendorMapping__c(Name='VendorMapping', Media__c=MediaId, MediaVendor__c=VendorId, MediaCode__c=mc.Id, MediaTypeCode__c='CATV-M');
        // 
        return VendorMapping;
    }

    /**
        Campaign 생성
    */
    global static Campaign__c createCampaign(String recordtypeName, String ClientId, String ProductId, String CurrencyId) {
        Map <String,Schema.RecordTypeInfo> recordTypesadjustment = Campaign__c.sObjectType.getDescribe().getRecordTypeInfosByName();
        Id RecTypeId = recordTypesadjustment.get(recordtypeName).getRecordTypeId();

        Campaign__c CampaignCustom = new Campaign__c(Name='Test_Campaign', Client__c=ClientId, Product__c=ProductId, RecordTypeId=RecTypeId, StartDate__c=system.today(), EndDate__c=system.today().addDays(10), Currency__c=CurrencyId, ExchangeRate__c=1);
        return CampaignCustom;
    }

    /**
        MediaPlan 생성
    */
    global static MediaPlan__c createMediaPlan(String recordtypeName, String CampaignId, String ClientId, String ProductId, String MediaId, String VendorMappingId) {
        Map <String,Schema.RecordTypeInfo> recordTypesadjustment = MediaPlan__c.sObjectType.getDescribe().getRecordTypeInfosByName();
        Id RecTypeId = recordTypesadjustment.get(recordtypeName).getRecordTypeId();

        MediaPlan__c MediaPlan = new MediaPlan__c(RecordTypeId=RecTypeId, Campaign__c=CampaignId, Client__c=ClientId, Product__c=ProductId, MediaType__c=recordtypeName, NewMediaType__c=recordtypeName, MediaSubtype__c=recordtypeName, Status__c='In Progress',
                                                    StartDate__c=system.today(), EndDate__c=system.today().addDays(10), GrossCost__c=15003456, MediaNet__c=123400, AC__c=3, AgencyCommission__c=1200, ACType__c='On Net', InitGrossCost__c=153456, CTC__c=123600, MediaCommission__c=1000);

        return MediaPlan;
    }

    /**
        MediaPlan 생성
    */
    global static MediaPlan__c createMediaPlanMerged(String recordtypeName, String CampaignId, String ClientId, String ProductId, String MediaId, String VendorMappingId) {
        Map <String,Schema.RecordTypeInfo> recordTypesadjustment = MediaPlan__c.sObjectType.getDescribe().getRecordTypeInfosByName();
        Id RecTypeId = recordTypesadjustment.get(recordtypeName).getRecordTypeId();

        MediaPlan__c MediaPlan = new MediaPlan__c(RecordTypeId=RecTypeId, Campaign__c=CampaignId, Client__c=ClientId, Product__c=ProductId, MediaType__c=recordtypeName, NewMediaType__c=recordtypeName, MediaSubtype__c=recordtypeName, Status__c='In Progress',
                                                    StartDate__c=system.today(), EndDate__c=system.today().addDays(10), GrossCost__c=123456, MediaNet__c=123400, AC__c=3, AgencyCommission__c=1200, ACType__c='On Net', InitGrossCost__c=123456, CTC__c=123600, MediaCommission__c=1000, IsMerged__c=true);

        return MediaPlan;
    }

    /**
        Estimate 생성
    */
    global static Estimate__c createEstimate(String CampaignId) {

        Estimate__c estimate = new Estimate__c(Campaign__c=CampaignId, Version__c=1, Status__c='Draft', TaxRate__c='10', TotalAndTax__c=1000);
        System.debug('estimate:::' + estimate);
        return estimate;
    }

    /**
        Estimate With Plans 생성
    */
    global static Estimate__c createEstimateWithPlans(String CampaignId, List<MediaPlan__c> MediaPlanList) {

        Estimate__c estimate = new Estimate__c(Campaign__c=CampaignId, Version__c=1, Status__c='Draft', TaxRate__c='10');
        Insert estimate;
        for(MediaPlan__c mediaPlan : MediaPlanList) {
            mediaPlan.Estimate__c=estimate.Id;
        }
        update MediaplanList;
        return estimate;
    }

    /**
        Order 생성
    */
    global static Order__c createOrder(String buyerId, String EstimateId) {

        Order__c orderCustom = new Order__c(Buyerincharge__c=buyerId, Estimate__c=EstimateId, StartDate__c=system.today(), EndDate__c=system.today().addDays(10), Status__c='Ordered to Buyer');
        return orderCustom;
    }

    /**
        Order With MediaPlanDetail & IO 생성
    */
    global static Order__c createOrderWithMediaPlanDetailAndIO(String OrderId, String MediaPlanDetailId, String IOId) {

        Order__c orderCustom = new Order__c(Id=OrderId, MediaPlanDetail__c=MediaPlanDetailId, IO__c=IOId, StartDate__c=system.today(), EndDate__c=system.today().addDays(10), Status__c='IO Created');
        return orderCustom;
    }

    /**
        MediaPlanDetail 생성
    */
    global static MediaPlanDetail__c createMediaPlanDetail(String planId, String orderId, String MediaId, String VendorId, String MediaType, String CampaignId, String AgencyName) {

        MediaPlanDetail__c planDetail = new MediaPlanDetail__c(MediaPlan__c=planId, Order__c=orderId, Media__c=MediaId, Vendor__c=VendorId, Media_Type__c=MediaType, Campaign__c=CampaignId, Agency__c=AgencyName,
                                                                BookingYear__c=system.now().year(), BookingMonth__c=system.now().Month(), BillingYear__c=system.now().year(), BillingMonth__c=system.now().Month(), Start_Date__c=system.today(), End_Date__c=system.today().addDays(10),
                                                                AgencyCommission__c=100000, MediaCommission__c=1000, PlanCost__c=100000, ActualCost__c=100000, SortNumber__c=1, Media_Comm_Refundable__c=0);
        return planDetail;
    }

    global static MediaPlanDetail__c createMediaPlanDetailWithIO(String planDetailId, String IOId) {

        MediaPlanDetail__c planDetail = new MediaPlanDetail__c(ID=planDetailId, IO__c=IOId);
        return planDetail;
    }

    /**
        IO 생성
    */
    global static IO__c createIO(String ClientId, String orderId, String ProductId, String VendorId, String MediaPlanDetailId, String CampaignId) {

        IO__c IO = new IO__c(Campaign__c=CampaignId, Client__c=ClientId, Vendor__c=VendorId, Product__c=ProductId, Order__c=orderId, MediaPlanDetail__c=MediaPlanDetailId, Status__c='Draft');
        return IO;
    }

    /**
        Billing for System (Accrual)생성
    */
    global static Billing__c createBillingForSystem() {
        Map <String,Schema.RecordTypeInfo> recordTypesadjustment = Billing__c.sObjectType.getDescribe().getRecordTypeInfosByName();
        Id RecTypeId = recordTypesadjustment.get('Accrual').getRecordTypeId();
        Billing__c billing = new Billing__c(BillingForSystem__c=true, recordTypeId=RecTypeId);
        return billing;
    }

    /**
        Billing for System (Billing)생성
    */
    global static Billing__c createBillingForSystemBilling() {
        Map <String,Schema.RecordTypeInfo> recordTypesadjustment = Billing__c.sObjectType.getDescribe().getRecordTypeInfosByName();
        Id RecTypeId = recordTypesadjustment.get('Billing').getRecordTypeId();
        Billing__c billing = new Billing__c(BillingForSystem__c=true, recordTypeId=RecTypeId);
        return billing;
    }




    /**
        BillingDetail 생성
    */
    global static BillingDetail__c createBillingDetail(String BillingId, String MediaPlanId, String IOId, String MediaPlanDetailId, String AgencyName) {

        BillingDetail__c billingDetail = new BillingDetail__c(Billing__c=BillingId, MediaPlan__c=MediaPlanId, MediaPlanDetail__c=MediaPlanDetailId, IO__c=IOId, Agency__c=AgencyName,
                            PlanCost__c=150000, MediaCommissionForPlan__c=200, ActualCost__c=100000, MediaCommissionForActual__c=200, AgencyCommissionForActual__c=300, BillingCost__c=100000, MediaCommissionForBilling__c=200, AgencyCommissionForBilling__c=300, BillingType__c='Billing');
        return billingDetail;
    }


     /**
        Billing 생성
    */
    global static Billing__c createBilling(String campaignId, String clientId, Integer selectMonth) {
        Map <String,Schema.RecordTypeInfo> recordTypesadjustment = Billing__c.sObjectType.getDescribe().getRecordTypeInfosByName();
        Id RecTypeId = recordTypesadjustment.get('Billing').getRecordTypeId();

        Billing__c billing = new Billing__c(BillingForSystem__c=false, recordTypeId=RecTypeId, Campaign__c=campaignId, BillingClient__c=clientId, BillingMonth__c=selectMonth, Status__c='Actualized');
        return billing;
    }

    /**
        contentVesion 생성
    */
    global static List<Map<String, String>> createFiles(String campaignId) {
        List<Map<String, String>> mapFiles = new List<Map<String, String>>();
        //Create contentVersion
        ContentVersion cv = new ContentVersion();
        cv.Title = 'Test Document';
        cv.PathOnClient = 'TestDocument.pdf';
        cv.VersionData = Blob.valueOf('Test Content');
        cv.IsMajorVersion = true;
        Insert cv;

        //Get Content Version
        List<ContentVersion> cvList = [SELECT Id, Title, ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id];
        System.assertEquals(cvList.size(), 1);
        system.debug('ContentVersionID : ' + cvList[0].Id);

        //create ContentDocumentLink  record
        ContentDocumentLink cdl = New ContentDocumentLink();
        cdl.LinkedEntityId = campaignId;
        cdl.ContentDocumentId = cvList[0].ContentDocumentId;
        cdl.shareType = 'V';
        insert cdl;

        Map<String, String> fileMap = new Map<String, String>();
        fileMap.put('contentVersionId', cvList[0].Id);
        fileMap.put('documentId', cvList[0].ContentDocumentId);
        fileMap.put('name', 'test');
        mapFiles.add(fileMap);
        return mapFiles;
    }


    /**
     * Interface 생성
     */
    global static Interface__c createInterface(String name, String endpointURL){
        Interface__c INF_SFDC_SB = new Interface__c(Name = name, EndpointURL__c = endpointURL);

        return INF_SFDC_SB;
    }

    /**
     * InterfaceClass 생성
     */
    global static Interface_Class__c createInterfaceClass(String name, Id interfaceId){
        Interface_Class__c interfaceClass = new Interface_Class__c(Name=name, Interface__c = interfaceId);

        return interfaceClass;
    }

    /**
        MediaType 생성
    */
    global static MediaType__c createMediaType(String name, String viewType, Integer ViewNumber) {
        MediaType__c Media = new MediaType__c(Name=name, ViewType__c=viewType, ViewNumber__c=ViewNumber);
        return Media;
    }

    /**
        MediaSubtype 생성
    */
    global static MediaSubtype__c createMediaSubtype(String name, String mediaTypeId, String MDFMediaType) {
        MediaSubtype__c Media = new MediaSubtype__c(Name=name, MediaType__c=mediaTypeId, MDFMediaType__c=MDFMediaType);
        return Media;
    }

    /**
        IO_Generate__c 생성
    */
    global static IO_Generate__c createIOGenerate(String vendor) {
        IO_Generate__c generate = new IO_Generate__c(Vendor__c=vendor, Send_Date__c=system.today());
        return generate;
    }

    global static void setData() {
         // 데이터 생성 //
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
         Media__c media2 = UTIL_TestDataFactory.createMedia('Fee (unrelated to media type)');
         insert media2;
         Media__c media3 = UTIL_TestDataFactory.createMedia('Content and Production');
         insert media3;
         Vendor__c vendor = UTIL_TestDataFactory.createVendor(false);
         insert vendor;
         MediaVendorMapping__c mapping = UTIL_TestDataFactory.createMediaVendorMapping(media.Id, vendor.Id);
         insert mapping;
         Campaign__c campaign = UTIL_TestDataFactory.createCampaign('Campaign', client.Id, productCustom.Id, CurrencyCustom.Id);
         insert campaign;

         MediaPlan__c mediaPlan = UTIL_TestDataFactory.createMediaPlan('Outdoor', campaign.Id, client.Id, productCustom.Id, media.Id, mapping.Id);
         insert mediaPlan;
         MediaPlan__c mediaPlan2 = UTIL_TestDataFactory.createMediaPlanMerged('Outdoor', campaign.Id, client.Id, productCustom.Id, media.Id, mapping.Id);
         insert mediaPlan2;

         Estimate__c estimate = UTIL_TestDataFactory.createEstimate(campaign.Id);
         insert estimate;
         Estimate__c estimateWithPlans = UTIL_TestDataFactory.createEstimateWithPlans(campaign.Id, new List<Mediaplan__c>{mediaPlan});
        //  insert estimateWithPlans;
         mediaPlan2.Estimate__c = estimateWithPlans.Id;
         update mediaPlan2;
         update estimateWithPlans;

         Order__c orderCustom = UTIL_TestDataFactory.createOrder(UserInfo.getUserId(), estimateWithPlans.Id);
         insert orderCustom;

         MediaPlanDetail__c mediaPlanDetail = UTIL_TestDataFactory.createMediaPlanDetail(mediaPlan.Id, orderCustom.Id, media.Id, vendor.Id, 'TV', campaign.Id, 'MINDSHARE');
         insert mediaPlanDetail;

         MediaPlanDetail__c mediaPlanDetail2 = UTIL_TestDataFactory.createMediaPlanDetail(mediaPlan2.Id, orderCustom.Id, media.Id, vendor.Id, 'Outdoor', campaign.Id, 'MINDSHARE');
         insert mediaPlanDetail2;
         MediaPlanDetail__c mediaPlanDetail3 = UTIL_TestDataFactory.createMediaPlanDetail(mediaPlan2.Id, orderCustom.Id, media.Id, vendor.Id, 'TV', campaign.Id, 'MINDSHARE');
         insert mediaPlanDetail3;


         IO__c io = UTIL_TestDataFactory.createIO(client.Id, orderCustom.Id, productCustom.Id, vendor.Id, mediaPlanDetail.Id, campaign.Id);
         insert io;
         Order__c orderUpdate = UTIL_TestDataFactory.createOrderWithMediaPlanDetailAndIO(orderCustom.Id, mediaPlanDetail.Id, io.Id);
         update orderUpdate;
         MediaPlanDetail__c mediaPlanDetailUpdate = UTIL_TestDataFactory.createMediaPlanDetailWithIO(mediaPlanDetail.Id, io.Id);
         update mediaPlanDetailUpdate;
         Billing__c billingForSystem = UTIL_TestDataFactory.createBillingForSystem();
         insert billingForSystem;
         Billing__c BillingForSystemBilling = UTIL_TestDataFactory.createBillingForSystemBilling();
         insert BillingForSystemBilling;

         Billing__c actualBilling = UTIL_TestDataFactory.createBilling(campaign.Id, client.Id, 10);
         insert actualBilling;
         BillingDetail__c billingDetail = UTIL_TestDataFactory.createBillingDetail(billingForSystem.Id, mediaplan.Id, io.Id, mediaPlanDetail.Id, 'MINDSHARE');
         insert billingDetail;

         MediaType__c mediaType = UTIL_TestDataFactory.createMediaType('Outdoor', 'Traditional', 100);
         insert mediaType;
         MediaSubtype__c  mediaSubtype = UTIL_TestDataFactory.createMediaSubtype('Outdoor', mediaType.Id, 'Outdoor');
         insert mediaSubtype;

         MediaType__c mediaTypeFee = UTIL_TestDataFactory.createMediaType('Fee (unrelated to media type)', 'Traditional', 101);
         insert mediaTypeFee;
         MediaSubtype__c  mediaSubtypeFee = UTIL_TestDataFactory.createMediaSubtype('Fees_Non-Specific', mediaTypeFee.Id, 'Fees_Non-Specific');
         insert mediaSubtypeFee;

         MediaType__c mediaTypeSearch = UTIL_TestDataFactory.createMediaType('Search', 'Digital', 100);
         insert mediaTypeSearch;
         MediaSubtype__c  mediaSubtypeSearch = UTIL_TestDataFactory.createMediaSubtype('SEM', mediaTypeSearch.Id, 'SEM');
         insert mediaSubtypeSearch;

         MediaType__c mediaTypeContent = UTIL_TestDataFactory.createMediaType('Content and Production', 'Digital', 100);
         insert mediaTypeContent;
         MediaSubtype__c  mediaSubtypeContent = UTIL_TestDataFactory.createMediaSubtype('Content and Production', mediaTypeContent.Id, 'Content and Production');
         insert mediaSubtypeContent;

         IO_Generate__c ioGenerate = UTIL_TestDataFactory.createIOGenerate(vendor.Id);
         insert ioGenerate;

         Interface__c interface_001 = createInterface('INF_SFDC_SB_0001', 'http://demoapi.smartbill.co.kr/sb-api/request/');
         Interface__c interface_002 = createInterface('INF_SFDC_SB_0002', 'http://demoapi.smartbill.co.kr/sb-api/request/');
         Interface__c interface_003 = createInterface('INF_SFDC_SB_0003', 'http://demoapi.smartbill.co.kr/sb-api/request/');
         Interface__c interface_004 = createInterface('INF_SFDC_SB_0004', 'http://demoapi.smartbill.co.kr/sb-api/request/');
         Interface__c interface_005 = createInterface('INF_SFDC_SB_0005', 'http://demoapi.smartbill.co.kr/sb-api/request/');
         interface_005.HttpMethod__c = 'POST';
         Interface__c interface_006 = createInterface('INF_SFDC_MDS_0001', 'http://mediasystem.groupm.co.kr/api/v1/report/');
         interface_006.HttpMethod__c = 'POST';
         
         List<Interface__c> interfaceList = new List<Interface__c>{interface_001, interface_002, interface_003, interface_004, interface_005, interface_006};

         insert interfaceList;

         Interface_Class__c ifc_0001 = createInterfaceClass('IF_SmartBill', interface_001.Id);
         Interface_Class__c ifc_0002 = createInterfaceClass('IF_SmartBill', interface_002.Id);
         Interface_Class__c ifc_0003 = createInterfaceClass('IF_SmartBill', interface_003.Id);
         Interface_Class__c ifc_0004 = createInterfaceClass('IF_SmartBill', interface_004.Id);
         Interface_Class__c ifc_0005 = createInterfaceClass('IF_SmartBill', interface_005.Id);
         Interface_Class__c ifc_0006 = createInterfaceClass('IF_MDS_Request', interface_006.Id);

         List<Interface_Class__c> interfaceClaseList = new List<Interface_Class__c>{ifc_0001, ifc_0002, ifc_0003, ifc_0004, ifc_0005, ifc_0006};

        insert interfaceClaseList;
    }





}