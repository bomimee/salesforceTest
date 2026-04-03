/**
 * @description       :
 * @author            : GeonSang.Park@sobetec.com
 * @group             :
 * @last modified on  : 03-25-2024
 * @last modified by  : geonsang.park@sobetec.com
**/
@isTest
public with sharing class CampaignEditController_TEST {
    @TestSetup
    static void makeData(){
        UTIL_TestDataFactory.setData();
    }

    @isTest
    static void unitTest(){

        Test.startTest();

        Agency__c agency = UTIL_TestDataFactory.createAgency();
        insert agency;
        Client__c client = UTIL_TestDataFactory.createClient(agency.Id);
        insert client;
        User plannerUser = UTIL_TestDataFactory.createTestUser('Planner Profile');
        plannerUser.ManagerId = UserInfo.getUserId();
        insert plannerUser;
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
        insert io;
        Order__c orderUpdate = UTIL_TestDataFactory.createOrderWithMediaPlanDetailAndIO(orderCustom.Id, mediaPlanDetail.Id, io.Id);
        update orderUpdate;
        MediaPlanDetail__c mediaPlanDetailUpdate = UTIL_TestDataFactory.createMediaPlanDetailWithIO(mediaPlanDetail.Id, io.Id);
        update mediaPlanDetailUpdate;
        Billing__c billing = UTIL_TestDataFactory.createBilling(campaign.Id, client.Id, 10);
        billing.BillingClient__c = client.Id;
        billing.ForCurrency__c = true;
        insert billing;

        BillingDetail__c billingDetail = UTIL_TestDataFactory.createBillingDetail(billing.Id, mediaplan.Id, io.Id, mediaPlanDetail.Id, 'MINDSHARE');
        insert billingDetail;

        CampaignEditController.getCampaignRecordType();
        CampaignEditController.getUserOfSuperiorRole();
        CampaignEditController.getUserOfManager();
        CampaignEditController.getEstimateInfoAndRelsByCampId(campaign.Id);
        CampaignEditController.getEstimateInfoAndRelsByEstimateId(estimateWithPlans.Id);
        CampaignEditController.clientConfirmed(estimate);
        CampaignEditController.getClientInfo(client.Id);
        CampaignEditController.getClientInfo(UserInfo.getUserId()); // invalid clientId → Invalid__c=true
        CampaignEditController.chkSendEmail(estimate.Id);
        CampaignEditController.getApprovalHistoryInfos(estimate.Id);
        CampaignEditController.updPreparedBy(estimate.Id);
        CampaignEditController.checkCampaignName(client.Id, campaign.Name);
        System.runAs(plannerUser) {
            CampaignEditController.checkCampaignName(client.Id, campaign.Name);
        }
        CampaignEditController.getMyAgencyName();
        CampaignEditController.getMyAgencyNameNew();
        // CampaignEditController.checkFileUpload(estimate.Id);
        CampaignEditController.getRowsPerPageFromKey('MediaPlan');
        CampaignEditController.approval(estimateWithPlans.Id,'comment',UserInfo.getUserId());
        CampaignEditController.getEstimateHistoryInfo(estimate.Id);
        CampaignEditController.createEstimateHistory(estimate,true);

        CampaignEditController.getMediaNamesByEstimateId(null);
        CampaignEditController.getMediaNamesByEstimateId(estimateWithPlans.Id);

        String textData = '테스트 데이터 입니다.';
        Blob convertData = Blob.valueOf(textData);
        ContentVersion cv = new ContentVersion(Title = 'TestDoc', PathOnClient = 'TestDoc.pdf', VersionData = convertData);
        insert cv;
        cv = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id];
        CampaignEditController.deleteContents(cv.ContentDocumentId);
        Map<String, Object> deleteBlank = CampaignEditController.deleteContents('');
        System.assert(!'SUCCESS'.equals(deleteBlank.get('status')), 'Blank content should not return SUCCESS');


        Campaign__c campaign2 = UTIL_TestDataFactory.createCampaign('Campaign', client.Id, productCustom.Id, CurrencyCustom.Id);
        insert campaign2;
        Estimate__c nullEst = CampaignEditController.getEstimateInfoAndRelsByCampId(campaign2.Id);
        System.assert(nullEst == null, 'Campaign with no estimates should return null');

        Estimate__c estimate2 = UTIL_TestDataFactory.createEstimate(campaign2.Id);
        insert estimate2;
        CampaignEditController.delEstimate(estimate2);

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

        CampaignEditController.newCampaign(campaign);
        Estimate__c estimate = UTIL_TestDataFactory.createEstimate(campaign.Id);
        CampaignEditController.getApprovalCommentByPlanner(estimate.Id);


        Test.stopTest();
    }

    @isTest
    static void testCheckSisFileConditionsAndByEstimateId() {
        UTIL_TestDataFactory.setData();
        Agency__c agency = UTIL_TestDataFactory.createAgency();
        insert agency;
        Client__c client = UTIL_TestDataFactory.createClient(agency.Id);
        insert client;
        Product__c productCustom = UTIL_TestDataFactory.createProduct(client.Id);
        insert productCustom;
        Currency__c currencyCustom = UTIL_TestDataFactory.createCurrency();
        insert currencyCustom;
        Campaign__c campaign = UTIL_TestDataFactory.createCampaign('Campaign', client.Id, productCustom.Id, currencyCustom.Id);
        insert campaign;
        Estimate__c estimate = UTIL_TestDataFactory.createEstimate(campaign.Id);
        insert estimate;

        // SIS 적용 대상 미디어 (Media__c.Is_SIS_Media__c = true) 생성 → getSisAllowedMediaNames()에서 조회됨
        Media__c sisMedia = UTIL_TestDataFactory.createMedia('Outdoor');
        sisMedia.MasterMediaName__c = 'Flex-Advanced TV';
        sisMedia.Is_SIS_Media__c = true;
        insert sisMedia;

        Test.startTest();

        // checkSisFileConditions: no allowed media → valid=true (skip SIS check)
        Map<String, Object> noMedia = CampaignEditController.checkSisFileConditions('SIS_file.xlsx', client.Id, true, new List<String>());
        System.assert(Boolean.valueOf(noMedia.get('valid')), 'No allowed media should skip SIS and return valid=true');

        // checkSisFileConditions: with allowed media, blank fileName → invalid
        Map<String, Object> blankFile = CampaignEditController.checkSisFileConditions('', client.Id, true, new List<String>{ 'Flex-Advanced TV' });
        System.assert(!Boolean.valueOf(blankFile.get('valid')), 'Blank fileName with allowed media should be invalid');

        // checkSisFileConditions: with allowed media, no SIS in filename → invalid
        Map<String, Object> noSis = CampaignEditController.checkSisFileConditions('other_file.xlsx', client.Id, true, new List<String>{ 'Flex-Advanced TV' });
        System.assert(!Boolean.valueOf(noSis.get('valid')), 'Filename without SIS should be invalid');

        // checkSisFileConditions: with allowed media, not .xlsx → invalid
        Map<String, Object> notXlsx = CampaignEditController.checkSisFileConditions('SIS_file.pdf', client.Id, true, new List<String>{ 'Flex-Advanced TV' });
        System.assert(!Boolean.valueOf(notXlsx.get('valid')), 'Non-xlsx file should be invalid');

        // checkSisFileConditions: with allowed media, not Estimate → invalid
        Map<String, Object> notEst = CampaignEditController.checkSisFileConditions('SIS_file.xlsx', client.Id, false, new List<String>{ 'Flex-Advanced TV' });
        System.assert(!Boolean.valueOf(notEst.get('valid')), 'Invoice (not Estimate) should be invalid');

        // checkSisFileConditions: all conditions pass → valid
        Map<String, Object> ok = CampaignEditController.checkSisFileConditions('SIS_media_mix_202602.xlsx', client.Id, true, new List<String>{ 'Flex-Advanced TV' });
        System.assert(Boolean.valueOf(ok.get('valid')), 'Valid SIS file should pass');

        // checkSisFileConditionsByEstimateId: null estimateId
        Map<String, Object> nullEst = CampaignEditController.checkSisFileConditionsByEstimateId(null, 'Client Approval');
        System.assert(String.isNotBlank((String) nullEst.get('message')), 'Null estimateId should return message');

        // checkSisFileConditionsByEstimateId: valid estimateId (no SIS client → valid=true)
        Map<String, Object> byEst = CampaignEditController.checkSisFileConditionsByEstimateId(estimate.Id, 'Client Approval');
        System.assert(byEst.get('valid') != null, 'Should return valid key');

        // getMediaNamesByEstimateId: null
        List<String> namesNull = CampaignEditController.getMediaNamesByEstimateId(null);
        System.assert(namesNull != null && namesNull.isEmpty(), 'Null estimateId should return empty list');

        Test.stopTest();
    }

}