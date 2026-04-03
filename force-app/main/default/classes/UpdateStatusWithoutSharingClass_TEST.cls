/**
 * @description       :
 * @author            : geonsang.park@sobetec.com
 * @group             :
 * @last modified on  : 06-04-2024
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   02-26-2024   geonsang.park@sobetec.com   Initial Version
**/
@isTest
public with sharing class UpdateStatusWithoutSharingClass_TEST {
    @TestSetup
    static void makeData(){
        UTIL_TestDataFactory.setData();


    }

    @isTest
    static void estimateNotiFromClientTest(){
        Estimate__c estimate = [SELECT Id FROM Estimate__c LIMIT 1];

        Test.StartTest();
        UpdateStatusWithoutSharingClass.estimateNotiFromClient(estimate.Id, 'Client Approved');
        UpdateStatusWithoutSharingClass.estimateNotiFromClient(estimate.Id, 'Client Reject');
        Test.StopTest();
    }

    @isTest
    static void IONotiFromVendorTest(){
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
        IO_Generate__c ioGenerate = UTIL_TestDataFactory.createIOGenerate(vendor.Id);
        insert ioGenerate;
        MediaPlanDetail__c mediaPlanDetail = UTIL_TestDataFactory.createMediaPlanDetail(mediaPlan.Id, orderCustom.Id, media.Id, vendor.Id, 'TV', campaign.Id, 'MINDSHARE');
        insert mediaPlanDetail;
        IO__c io = UTIL_TestDataFactory.createIO(client.Id, orderCustom.Id, productCustom.Id, vendor.Id, mediaPlanDetail.Id, campaign.Id);
        io.IO_Generate__c = ioGenerate.Id;
        insert io;        

        Test.StartTest();
        UpdateStatusWithoutSharingClass.IONotiFromVendor(ioGenerate.Id, 'Vendor Approved');
        UpdateStatusWithoutSharingClass.IONotiFromVendor(ioGenerate.Id, 'Vendor Reject');
        Test.StopTest();
    }

    @isTest
    static void BillingNotiFromClientTest(){
        Billing__c bill = [SELECT Id FROM Billing__c LIMIT 1];

        Test.StartTest();
        UpdateStatusWithoutSharingClass.BillingNotiFromClient(bill.Id, 'Client Approved');
        UpdateStatusWithoutSharingClass.BillingNotiFromClient(bill.Id, 'Client Reject');
        Test.StopTest();
    }

    @isTest
    static void updateOrderStatusTest(){
        Order__c order = [SELECT Id FROM Order__c LIMIT 1];
        MediaPlanDetail__c mpd = [SELECT Id,Order__c,IO__c, Description__c FROM MediaPlanDetail__c LIMIT 1];

        Test.StartTest();
        UpdateStatusWithoutSharingClass.updateOrderStatus(mpd, CommonConstants.ORDER_STATUS_IO_CREATED);

        List<Order__c> orderList = [SELECT Id, Name, Status__c, Buyerincharge__c, Buyerincharge__r.Email FROM Order__c WHERE Id = :order.Id];
        orderList[0].Status__c = CommonConstants.IO_STATUS_REQUEST_TO_REVISE;
        update orderList;

        UpdateStatusWithoutSharingClass.updateOrderStatus(mpd, CommonConstants.ORDER_STATUS_REQUEST_TO_REVISE);
        Test.StopTest();
    }

    @isTest
    static void reviseConfirmNotificationTest(){
        MediaPlanDetail__c planDetail = [SELECT Id, Order__c, IO__c FROM MediaPlanDetail__c WHERE IO__c != null LIMIT 1];

        Test.StartTest();
        UpdateStatusWithoutSharingClass.reviseConfirmNotification(planDetail);

        planDetail.IO__c = null;
        UpdateStatusWithoutSharingClass.reviseConfirmNotification(planDetail);
        Test.StopTest();
    }

    @isTest
    static void updateIOStatusTest(){
        MediaPlanDetail__c planDetail = [SELECT Id, Order__c, IO__c, IO__r.Status__c, Description__c FROM MediaPlanDetail__c WHERE IO__c != null LIMIT 1];

        Test.StartTest();
        UpdateStatusWithoutSharingClass.updateIOStatus(planDetail, CommonConstants.IO_STATUS_VENDOR_CONFIRMED);

        List<IO__c> ioList = [SELECT Id, Name, Status__c, OwnerId, Owner.Email, Description__c FROM IO__c WHERE Id = :planDetail.IO__c];
        ioList[0].Status__c = CommonConstants.IO_STATUS_REQUEST_TO_REVISE;
        update ioList;

        UpdateStatusWithoutSharingClass.updateIOStatus(planDetail, CommonConstants.IO_STATUS_REQUEST_TO_REVISE);
        Test.StopTest();
    }

    @isTest
    static void doNewOrderTest(){
        List<MediaPlanDetail__c> planDetailList = [SELECT Id, Order__c, IO__c, Vendor__r.IsSkipBuying__c,
        MediaVendorMapping__r.IsSkipBuying__c, MediaVendorMapping__r.IsSkipBuyingMedia__c, MediaPlan__c, OwnerId,
        Media_Type__c, Description__c, Start_Date__c, End_Date__c, Agency__c , MediaPlan__r.Estimate__c FROM MediaPlanDetail__c];
        List<User> users = [SELECT id FROM User];
        List<String> userList = new List<String>();
        for(User u : users){
            userList.add(u.Id);
        }

        Test.StartTest();
        UpdateStatusWithoutSharingClass.doNewOrder(planDetailList, userList, null, 'Test');

        for(MediaPlanDetail__c detail : planDetailList){
            detail.Description__c = 'Desc';
            // detail.MediaVendorMapping__r.IsSkipBuyingMedia__c = true;
        }
        update planDetailList;
        UpdateStatusWithoutSharingClass.doNewOrder(planDetailList, userList, null, 'Test');


        Test.StopTest();
    }

    @isTest
    static void InternalResponseIOEmailHistoryTest(){
        Test.StartTest();
        Estimate__c estimate = [SELECT Id FROM Estimate__c LIMIT 1];
        String testUpdateEmailHistory_1 = UpdateStatusWithoutSharingClass.updateEmailHistory(estimate.Id);
        UpdateStatusWithoutSharingClass.InternalResponseIOEmailHistory(estimate.Id, 'Estimate__c');

        IO__c io = [SELECT Id FROM IO__c LIMIT 1];
        UpdateStatusWithoutSharingClass.InternalResponseIOEmailHistory(io.Id, 'IO__c');

        Billing__c billing = [SELECT Id FROM Billing__c LIMIT 1];
        UpdateStatusWithoutSharingClass.InternalResponseIOEmailHistory(billing.Id, 'Billing__c');
        Test.StopTest();
    }

    @isTest
    static void updatePlanDetailStatusTest(){
        MediaPlanDetail__c planDetail = [SELECT Id, Order__c, IO__c FROM MediaPlanDetail__c WHERE IO__c != null LIMIT 1];

        Test.StartTest();
        UpdateStatusWithoutSharingClass.updatePlanDetailStatus(planDetail, planDetail.IO__c, CommonConstants.IO_STATUS_VENDOR_CONFIRMED);
        List<MediaPlanDetail__c> newMpdList = new List<MediaPlanDetail__c>();
        newMpdList.add(planDetail);
        UpdateStatusWithoutSharingClass.updatePlanStatusCancel(newMpdList);
        Test.StopTest();
    }


    @isTest
    static void createEstimateHistoryTest(){
        Estimate__c estimate = [SELECT Id FROM Estimate__c LIMIT 1];

        Test.StartTest();
        UpdateStatusWithoutSharingClass.createEstimateHistory(estimate.Id, true);
        UpdateStatusWithoutSharingClass.createEstimateHistory(estimate.Id, false);
        Test.StopTest();
    }

    @isTest
    static void cancelProcessTest(){
        Test.StartTest();
        Order__c order = [SELECT Id FROM Order__c LIMIT 1];
        UpdateStatusWithoutSharingClass.cancelProcess(order.Id, 'Order__c', 'comments');

        IO__c io = [SELECT Id FROM IO__c LIMIT 1];
        String testUpdateEmailHistory_3 = UpdateStatusWithoutSharingClass.updateIOEmailHistory(io.Id);
        UpdateStatusWithoutSharingClass.cancelProcess(io.Id, 'IO__c', 'comments');

        BillingDetail__c billingDetail = [SELECT Id FROM BillingDetail__c LIMIT 1];
        UpdateStatusWithoutSharingClass.cancelProcess(billingDetail.Id, 'BillingDetail__c', 'comments');
        Test.StopTest();
    }

    @isTest
    static void PlanStatusCancelTest(){
        MediaPlan__c plan = [SELECT Id FROM MediaPlan__c LIMIT 1];

        Test.StartTest();
        UpdateStatusWithoutSharingClass.PlanStatusCancel(plan.Id);
        Test.StopTest();
    }

    @isTest
    static void PlanStatusCompleteTest(){
        Billing__c billing = [SELECT Id FROM Billing__c LIMIT 1];

        Test.StartTest();
        UpdateStatusWithoutSharingClass.PlanStatusComplete(billing.Id);
        Test.StopTest();
    }

    @isTest
    static void newMediaPlanDetailForFeeTest(){
        Campaign__c campaign = [SELECT Id FROM Campaign__c  LIMIT 1];
        Client__c client = [SELECT Id FROM Client__c  LIMIT 1];
        Media__c media = [SELECT Id FROM Media__c WHERE Name like '%Fee%' LIMIT 1];
        Vendor__c vendor = [SELECT Id FROM Vendor__c  LIMIT 1];

        MediaVendorMapping__c mapping = UTIL_TestDataFactory.createMediaVendorMapping(media.Id, vendor.Id);
         insert mapping;

        MediaPlan__c plan = new MediaPlan__c();
        plan.MediaType__c = 'Fee (unrelated to media type)';
        plan.NewMediaType__c = 'Fee (unrelated to media type)';
        plan.StartDate__c = system.today();
        plan.EndDate__c = system.today();
        plan.GrossCost__c = 100;
        plan.Media__c = media.Id;
        plan.Vendor__c = vendor.Id;
        plan.MediaVendorMapping__c = mapping.Id;
        plan.Client__c = client.Id;
        plan.Campaign__c = campaign.Id;


        Estimate__c estimate = [SELECT Id FROM Estimate__c LIMIT 1];
        plan.Estimate__c = estimate.Id;
        insert plan;

        Test.StartTest();
        UpdateStatusWithoutSharingClass.newMediaPlanDetailForFee(estimate.Id);

        plan.Status__c = CommonConstants.MEDIA_PLAN_STATUS_IN_PROGRESS;
        plan.NewMediaType__c = 'Fee (unrelated to media type)';
        update plan;

        UpdateStatusWithoutSharingClass.newMediaPlanDetailForFee(estimate.Id);


        Test.StopTest();
    }

    @isTest
    static void newOrderForDigitalTest(){
        List<MediaPlanDetail__c> planDetailList = [SELECT Id, MediaPlan__c, OwnerId, MediaPlan__r.Estimate__c, Description__c, Media_Type__c, Vendor__r.IsSkipBuying__c, Start_Date__c, End_Date__c, Agency__c, MediaVendorMapping__r.IsSkipBuying__c, MediaVendorMapping__r.IsSkipBuyingMedia__c FROM MediaPlanDetail__c];

        Test.StartTest();
        UpdateStatusWithoutSharingClass.newOrderForDigital(planDetailList);
        Test.StopTest();
    }

    @isTest
    static void createDigitalIOTest(){
        Test.StartTest();
        List<MediaPlanDetail__c> planDetailList = [SELECT Id, MediaPlan__c, MediaType__c, ActualCost__c, BookingYear__c, BookingMonth__c, Vendor__c,
                                                          Campaign__c, Start_Date__c, End_Date__c, Description__c, Campaign__r.Product__c, Agency__c,
                                                          Media_Type__c, Vendor__r.IsSkipBuying__c, Order__c, IO__c, MediaPlan__r.Client__c,
                                                          MediaVendorMapping__r.IsSkipBuying__c, MediaVendorMapping__r.IsSkipBuyingMedia__c, OwnerId
                                                    FROM MediaPlanDetail__c WHERE IO__c != null];
        UpdateStatusWithoutSharingClass.createDigitalIO(planDetailList);

        for(MediaPlanDetail__c detail : planDetailList){
            detail.IO__c = null;
        }
        update planDetailList;

        system.debug(planDetailList);
        UpdateStatusWithoutSharingClass.createDigitalIO(planDetailList);

        Test.StopTest();
    }

    @isTest
    static void newOrderForTVAndRadioTest(){
        List<MediaPlanDetail__c> planDetailList = [SELECT Id, OwnerId, MediaPlan__c, MediaPlan__r.Estimate__c, Description__c, Media_Type__c, Vendor__r.IsSkipBuying__c, Start_Date__c, End_Date__c, Agency__c, MediaVendorMapping__r.IsSkipBuying__c, MediaVendorMapping__r.IsSkipBuyingMedia__c FROM MediaPlanDetail__c];

        Test.StartTest();
        UpdateStatusWithoutSharingClass.newOrderForTVAndRadio(planDetailList, 'comments');
        Test.StopTest();
    }

    @isTest
    static void createTVAndRadioIOTest(){
        IO__c io = [SELECT id FROM IO__c LIMIT 1];
        List<MediaPlanDetail__c> planDetailList = [SELECT Id, OwnerId, MediaPlan__c, MediaPlan__r.Estimate__c, Description__c, BookingYear__c, BookingMonth__c,
                                                        Media_Type__c, Vendor__r.IsSkipBuying__c, ActualCost__c, MediaPlan__r.Client__c, Campaign__c,
                                                        Start_Date__c, End_Date__c, Agency__c, IO__c, Order__c, Campaign__r.Product__c,
                                                        MediaVendorMapping__r.IsSkipBuying__c, MediaVendorMapping__r.IsSkipBuyingMedia__c
                                                        FROM MediaPlanDetail__c LIMIT 1];
        System.debug('planDetailList ::: ' + planDetailList);
        Test.StartTest();
        User plannerUser = UTIL_TestDataFactory.createTestUser('Planner Profile');
        plannerUser.ManagerId = UserInfo.getUserId();
        insert plannerUser;
        
        for(MediaPlanDetail__c detail : planDetailList){
            detail.IO__c = null;
            System.debug(detail);
        }

        UpdateStatusWithoutSharingClass.createTVAndRadioIO(planDetailList, plannerUser.Id);

        Test.StopTest();
    }

    @isTest
    static void createEstimate_MediaPlanHistoryTest(){
		MediaPlan__c mediaPlan = [SELECT id, Estimate__c FROM MediaPlan__c WHERE Estimate__c != null LIMIT 1];
        Estimate__c estimate = [SELECT Id FROM Estimate__c WHERE Id = :mediaPlan.Estimate__c LIMIT 1];

        Test.StartTest();
        UpdateStatusWithoutSharingClass.createEstimate_MediaPlanHistory(estimate.Id);
        Test.StopTest();
    }

    @isTest
    static void upgradeEstimateVersionTest(){
        MediaPlan__c mediaPlan = [SELECT id, Estimate__c FROM MediaPlan__c WHERE Estimate__c != null LIMIT 1];
        Estimate__c estimate = [SELECT Id FROM Estimate__c WHERE Id = :mediaPlan.Estimate__c LIMIT 1];

        Test.StartTest();
        UpdateStatusWithoutSharingClass.upgradeEstimateVersion(estimate.Id);
        Test.StopTest();
    }

     @isTest
    static void unlockRecordsTest(){
        Test.StartTest();

        List<Estimate__c> estimateList = [SELECT id FROM Estimate__c];
        UpdateStatusWithoutSharingClass.unlockRecords(estimateList, 'Estimate__c');

        List<IO__c> ioList = [SELECT Id FROM IO__c];
        UpdateStatusWithoutSharingClass.unlockRecords(ioList, 'IO__c');

        List<BillingDetail__c> billingDetailList = [SELECT Id FROM BillingDetail__c];
        UpdateStatusWithoutSharingClass.unlockRecords(billingDetailList, 'BillingDetail__c');
        Test.StopTest();
    }

    @isTest
    static void updateMPDByBuyerTest(){
        List<MediaPlanDetail__c> MPDList = [SELECT id FROM MediaPlanDetail__c];

        Test.StartTest();
        UpdateStatusWithoutSharingClass.updateMPDByBuyer(MPDList);
        Test.StopTest();
    }

    @isTest
    static void updateLockedEstimateTest(){
        List<Estimate__c> estimateList = [SELECT id FROM Estimate__c];

        Test.StartTest();
        UpdateStatusWithoutSharingClass.updateLockedEstimate(estimateList);
        Test.StopTest();
    }


    @IsTest
    //Campaign__c campaign = [SELECT Id FROM Campaign__c  LIMIT 1];
    static void dmlTest(){
        Agency__c agency = UTIL_TestDataFactory.createAgency();
        insert agency;
        Map<String,Object> dmlField = new Map<String,Object>();
        dmlField.put('Name', 'test Nameaa');

        Map<String,Object> dmlField2 = new Map<String,Object>();
        dmlField2.put('Name', 'test Nameaa');

        List<Agency__c> insertList = new List<Agency__c>();
        insertList.add(new Agency__c(
            Name ='test aaaaa Ca'
        ));

        Test.StartTest();
        UpdateStatusWithoutSharingClass.dmlUpdate(agency.Id,dmlField);
        UpdateStatusWithoutSharingClass.dmlUpdate(New List<Agency__c>{agency});
        UpdateStatusWithoutSharingClass.dmlInsert(insertList);
        UpdateStatusWithoutSharingClass.dmlInsert('Agency__c',dmlField2);
        UpdateStatusWithoutSharingClass.dmlQuery('SELECT Id FROM Agency__c  LIMIT 1');
        UpdateStatusWithoutSharingClass.isLocked(agency.Id);
        UpdateStatusWithoutSharingClass.unlock(agency.Id);
        UpdateStatusWithoutSharingClass.dmlDelete('SELECT Id FROM Agency__c  LIMIT 1');
        Test.StopTest();
    }


}