/**
 * @description       : 
 * @author            : JangJunHee
 * @group             : 
 * @last modified on  : 02-03-2026
 * @last modified by  : JangJunHee
**/
@IsTest
public class SearchOrderController_Test {

    @IsTest
    static void testGetMediaPlans_withOwnerAndMediaVendorFilter() {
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
        // MediaPlanDetail__c mediaPlanDetailUpdate = UTIL_TestDataFactory.createMediaPlanDetailWithIO(mediaPlanDetail.Id, io.Id);
        // update mediaPlanDetailUpdate;
        MediaPlanDetail__c mediaPlanDetails = [SELECT Id, Name FROM MediaPlanDetail__c WHERE Id = :mediaPlanDetail.Id];
        System.debug(mediaPlanDetails + ' :: mediaPlanDetail');
        Test.startTest();

        SearchOrderController.getMediaPlans(
            '2',                  // searchType != 'All' -> OwnerId 조건 추가
            null,                  // mediaPlanNo
            'ALL',                 // mediaPlanStatus
            mediaPlanDetails.Name,                  // mediaPlanDetailNo
            'ALL',                 // mediaPlanDetailStatus
            'Outdoor',              // mediaType
            '2025-12-30',                  // startDate
            '2025-12-30',                  // endDate
            campaign,                  // campaignObj
            mediaPlan,               // mediaPlanObj (Media/Vendor 필터용)
            ''
        );

        Test.stopTest();
    }
}