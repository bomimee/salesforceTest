/**
 * @description       :
 * @author            : geonsang.park@sobetec.com
 * @group             :
 * @last modified on  : 05-10-2024
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   05-10-2024   geonsang.park@sobetec.com   Initial Version
**/
@isTest
public with sharing class Common_UTIL_TEST {
    @TestSetup
    static void makeData(){
        //UTIL_TestDataFactory.setData();
    }
    @IsTest
    static void unitTest(){

        Test.startTest();
        Agency__c agency = UTIL_TestDataFactory.createAgency();
        insert agency;
        MediaType__c mediatype = new MediaType__c(Name='TV', ViewType__c='Traditional', ViewNumber__c=1);
        insert mediatype;
        Client__c client = UTIL_TestDataFactory.createClient(agency.Id);
        insert client;
        Product__c productCustom = UTIL_TestDataFactory.createProduct(client.Id);
        insert productCustom;
        Currency__c CurrencyCustom = UTIL_TestDataFactory.createCurrency();
        insert CurrencyCustom;
        Media__c media = UTIL_TestDataFactory.createMedia('Outdoor');
        insert media;
        Media__c media2 = new Media__c(Name='Media ' + mediatype.Name, MediaType__c=mediatype.Name, MasterMediaName__c='Media', Status__c='Approved');
        insert media2;
        Vendor__c vendor = UTIL_TestDataFactory.createVendor(false);
        insert vendor;
        Vendor__c createVendor = new Vendor__c(Name='한국방송', Vendor_Code__c='VCode', Status__c='Finance Approval', Business_Registration_No__c='Test001', Business_type__c='Test', Address__c='서울특별시 종로구 종로 1 (종로1가, 교보생명빌딩 11층)',
                                             IsSkipBuying__c=false, Person_in_charge_Name__c='TestUser', Person_in_charge_Email__c='Test@test.com');
        insert createVendor;
        MediaVendorMapping__c mapping = UTIL_TestDataFactory.createMediaVendorMapping(media.Id, vendor.Id);
        insert mapping;
        MediaVendorMapping__c mapping2 = UTIL_TestDataFactory.createMediaVendorMapping(media2.Id, createVendor.Id);
        insert mapping2;
        Campaign__c campaign = UTIL_TestDataFactory.createCampaign('Campaign', client.Id, productCustom.Id, CurrencyCustom.Id);
        insert campaign;
        MediaPlan__c mediaPlan = UTIL_TestDataFactory.createMediaPlan('Outdoor', campaign.Id, client.Id, productCustom.Id, media.Id, mapping.Id);
        insert mediaPlan;
        Estimate__c estimate = UTIL_TestDataFactory.createEstimate(campaign.Id);
        insert estimate;
        Estimate__c estimateWithPlans = UTIL_TestDataFactory.createEstimateWithPlans(campaign.Id, new List<Mediaplan__c>{mediaPlan});
        //insert estimateWithPlans;
        Order__c orderCustom = UTIL_TestDataFactory.createOrder(UserInfo.getUserId(), estimateWithPlans.Id);
        insert orderCustom;
        MediaPlanDetail__c mediaPlanDetail = UTIL_TestDataFactory.createMediaPlanDetail(mediaPlan.Id, orderCustom.Id, media.Id, vendor.Id, 'TV', campaign.Id, 'MINDSHARE');
        insert mediaPlanDetail;
        IO__c io = UTIL_TestDataFactory.createIO(client.Id, orderCustom.Id, productCustom.Id, vendor.Id, mediaPlanDetail.Id, campaign.Id);
        io.Status__c = CommonConstants.IO_STATUS_UNDER_APPROVAL;
        insert io;
        IO_Generate__c ioGenerateObj = new IO_Generate__c(Master_File_Attach__c = true);
        insert ioGenerateObj;
        io.IO_Generate__c = ioGenerateObj.Id;
        update io;
        Order__c orderUpdate = UTIL_TestDataFactory.createOrderWithMediaPlanDetailAndIO(orderCustom.Id, mediaPlanDetail.Id, io.Id);
        update orderUpdate;
        MediaPlanDetail__c mediaPlanDetailUpdate = UTIL_TestDataFactory.createMediaPlanDetailWithIO(mediaPlanDetail.Id, io.Id);
        update mediaPlanDetailUpdate;
        Billing__c billingForSystem = UTIL_TestDataFactory.createBillingForSystem();
        insert billingForSystem;
        Billing__c BillingForSystemBilling = UTIL_TestDataFactory.createBillingForSystemBilling();
        insert BillingForSystemBilling;
        BillingDetail__c billingDetail = UTIL_TestDataFactory.createBillingDetail(billingForSystem.Id, mediaplan.Id, io.Id, mediaPlanDetail.Id, 'MINDSHARE');
        insert billingDetail;

        Billing__c billing = UTIL_TestDataFactory.createBilling(campaign.Id, client.Id, 10);
        insert billing;
        BillingDetail__c billingDetail2 = UTIL_TestDataFactory.createBillingDetail(billing.Id, mediaplan.Id, io.Id, mediaPlanDetail.Id, 'MINDSHARE');
        insert billingDetail2;

        Billing__c billing2 = UTIL_TestDataFactory.createBilling(campaign.Id, client.Id, 10);
        billing2.Status__c = 'Manager Approval';
        insert billing2;
        BillingDetail__c billingDetail3 = UTIL_TestDataFactory.createBillingDetail(billing2.Id, mediaplan.Id, io.Id, mediaPlanDetail.Id, 'MINDSHARE');
        insert billingDetail3;

        List<Map<String, String>> fileMap = UTIL_TestDataFactory.createFiles(campaign.Id);


        UTIL_CommonClass uc = new UTIL_CommonClass();
        UTIL_CommonClass.getCustomFieldNames(Account.sObjectType, new Set<String>{'Name'});
        CommonUtils.getApprovalHistoryInfos(billing.Id);
        CommonUtils.nullToZero(10);
        CommonUtils.objToStr(null);
        CommonUtils.getMonthOfEndDay(system.today());
        CommonUtils.getBillingType(2023, 10, 2023, 11);
        CommonUtils.getExistingCampaignName(campaign.Id);
        CommonUtils.IsduplicatedCampaignName('Test');
        CommonUtils.IsAccessibleClient(client.Id, 'MINDSHARE');


        Commons.fetchPicklist('Order__c', 'Status__c');
        Commons.fetchFieldsWithLayout('Account', 'Account Layout');
        Commons.campaignAutoEdit(campaign, new List<MediaPlan__c>{mediaPlan});
        Commons.getMediaTypeWithNotStandardIO();
        Commons.getMediaPlanFieldList();
        Commons.getIOType('TV');
        Commons.getSObjectRecordType('Billing__c', 'Billing');
        Commons.getMediaType();
        Commons.getAgency();
        Commons.getRowsPerPageFromKey('CampaignList');
        Commons.getRowsPerPageFromKey('MediaPlan');
        Commons.getRowsPerPageFromKey('Order');
        Commons.getRowsPerPageFromKey('Search');
        Commons.getRowsPerPageFromKey('MDF');
        Commons.getRowsPerPageFromKey('PC');
        Commons.getKOBACOMediaVendorMapping();
        Test.stopTest();

    }
}