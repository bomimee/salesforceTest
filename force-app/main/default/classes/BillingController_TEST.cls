/**
 * @description       :
 * @author            : geonsang.park@sobetec.com
 * @group             :
 * @last modified on  : 12-06-2024
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   02-26-2024   geonsang.park@sobetec.com   Initial Version
**/
@isTest
public with sharing class BillingController_TEST {
    @TestSetup
    static void makeData(){
        //UTIL_TestDataFactory.setData();
    }
    @IsTest
    static void unitTest(){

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
        insert mediaPlan;
        MediaPlan__c mediaPlan2 = UTIL_TestDataFactory.createMediaPlan('Outdoor', campaign.Id, client.Id, productCustom.Id, media.Id, mapping.Id);
        insert mediaPlan2;
        MediaPlan__c mergedMediaPlan = UTIL_TestDataFactory.createMediaPlanMerged('Outdoor', campaign.Id, client.Id, productCustom.Id, media.Id, mapping.Id);
        insert mergedMediaPlan;
        Estimate__c estimate = UTIL_TestDataFactory.createEstimate(campaign.Id);
        insert estimate;
        Estimate__c estimateWithPlans = UTIL_TestDataFactory.createEstimateWithPlans(campaign.Id, new List<Mediaplan__c>{mediaPlan,mergedMediaPlan});
        //insert estimateWithPlans;
        Order__c orderCustom = UTIL_TestDataFactory.createOrder(UserInfo.getUserId(), estimateWithPlans.Id);
        insert orderCustom;
        MediaPlanDetail__c mediaPlanDetail = UTIL_TestDataFactory.createMediaPlanDetail(mediaPlan.Id, orderCustom.Id, media.Id, vendor.Id, 'TV', campaign.Id, 'MINDSHARE');
        insert mediaPlanDetail;
        MediaPlanDetail__c mediaPlanDetail2 = UTIL_TestDataFactory.createMediaPlanDetail(mergedMediaPlan.Id, orderCustom.Id, media.Id, vendor.Id, 'TV', campaign.Id, 'MINDSHARE');
        insert mediaPlanDetail2;
        MediaPlanDetail__c mediaPlanDetail3 = UTIL_TestDataFactory.createMediaPlanDetail(mediaPlan2.Id, orderCustom.Id, media.Id, vendor.Id, 'TV', campaign.Id, 'MINDSHARE');
        insert mediaPlanDetail3;
        IO__c io = UTIL_TestDataFactory.createIO(client.Id, orderCustom.Id, productCustom.Id, vendor.Id, mediaPlanDetail.Id, campaign.Id);
        insert io;
        IO__c io2 = UTIL_TestDataFactory.createIO(client.Id, orderCustom.Id, productCustom.Id, vendor.Id, mediaPlanDetail2.Id, campaign.Id);
        insert io2;
        IO__c io3 = UTIL_TestDataFactory.createIO(client.Id, orderCustom.Id, productCustom.Id, vendor.Id, mediaPlanDetail3.Id, campaign.Id);
        insert io3;
        Order__c orderUpdate = UTIL_TestDataFactory.createOrderWithMediaPlanDetailAndIO(orderCustom.Id, mediaPlanDetail.Id, io.Id);
        update orderUpdate;
        MediaPlanDetail__c mediaPlanDetailUpdate = UTIL_TestDataFactory.createMediaPlanDetailWithIO(mediaPlanDetail.Id, io.Id);
        update mediaPlanDetailUpdate;
        Order__c orderUpdate2 = UTIL_TestDataFactory.createOrderWithMediaPlanDetailAndIO(orderCustom.Id, mediaPlanDetail2.Id, io2.Id);
        update orderUpdate2;
        Order__c orderUpdate3 = UTIL_TestDataFactory.createOrderWithMediaPlanDetailAndIO(orderCustom.Id, mediaPlanDetail3.Id, io3.Id);
        update orderUpdate3;
        MediaPlanDetail__c mediaPlanDetailUpdate2 = UTIL_TestDataFactory.createMediaPlanDetailWithIO(mediaPlanDetail2.Id, io2.Id);
        update mediaPlanDetailUpdate2;
        MediaPlanDetail__c mediaPlanDetailUpdate3 = UTIL_TestDataFactory.createMediaPlanDetailWithIO(mediaPlanDetail2.Id, io2.Id);
        update mediaPlanDetailUpdate3;
        Billing__c billingForSystem = UTIL_TestDataFactory.createBillingForSystem();
        insert billingForSystem;
        Billing__c BillingForSystemBilling = UTIL_TestDataFactory.createBillingForSystemBilling();
        insert BillingForSystemBilling;
        BillingDetail__c billingDetail = UTIL_TestDataFactory.createBillingDetail(billingForSystem.Id, mediaplan.Id, io.Id, mediaPlanDetail.Id, 'MINDSHARE');
        insert billingDetail;
        

        Billing__c billing = UTIL_TestDataFactory.createBilling(campaign.Id, client.Id, 10);
        billing.IsCanceled__c = true;
        insert billing;
        BillingDetail__c billingDetail4 = UTIL_TestDataFactory.createBillingDetail(billing.Id, mergedMediaPlan.Id, io2.Id, mediaPlanDetail2.Id, 'MINDSHARE');        
        billingDetail4.GCBillingType__c = 'ACBillingType__c';
        billingDetail4.Cost_Type__c = 'GC_O_M';
        billingDetail4.Cost_Type_Final__c = 'GC_O_M';
        billingDetail4.MC_Cost_Type__c = 'MC_O_M';
        billingDetail4.MC_Cost_Type_Final__c = 'MC_O_M';
        insert billingDetail4;
        BillingDetail__c billingDetail2 = UTIL_TestDataFactory.createBillingDetail(billing.Id, mediaplan.Id, io.Id, mediaPlanDetail.Id, 'MINDSHARE');
        billingDetail2.ACBillingType__c = 'ACBillingType__c';
        billingDetail2.MCBillingType__c = 'MCBillingType__c';
        billingDetail2.GCBillingType__c = 'GCBillingType__c';
        billingDetail2.AC_Cost_Type__c = 'GC_AC_T';
        billingDetail2.AC_Cost_Type_Final__c = 'GC_AC_T';
        
        billingDetail2.MC_Cost_Type__c = 'MC_O_M';
        billingDetail2.MC_Cost_Type_Final__c = 'MC_O_M';
        insert billingDetail2;

        BillingDetail__c billingDetail5 = UTIL_TestDataFactory.createBillingDetail(billing.Id, mediaplan2.Id, io3.Id, mediaPlanDetail3.Id, 'MINDSHARE');  
        billingDetail5.ACBillingType__c = 'ACBillingType__c';
        billingDetail5.AC_Cost_Type__c = 'GC_AC_T';
        insert billingDetail5;
        List<String> bdIds2 = new List<String>();
        bdIds2.add(billingDetail5.Id);
        BillingController.getBillingType(bdIds2);
        Billing__c billing2 = UTIL_TestDataFactory.createBilling(campaign.Id, client.Id, 10);
        billing2.Status__c = 'Manager Approval';
        insert billing2;
        BillingDetail__c billingDetail3 = UTIL_TestDataFactory.createBillingDetail(billing2.Id, mediaplan.Id, io.Id, mediaPlanDetail.Id, 'MINDSHARE');
        insert billingDetail3;

        Billing__c billing3 = UTIL_TestDataFactory.createBilling(campaign.Id, client.Id, 10);
        billing3.Status__c = 'Client Approval';
        insert billing3;

        Billing__c billing4 = UTIL_TestDataFactory.createBilling(campaign.Id, client.Id, 10);
        billing4.Status__c = 'Client Approval';
        insert billing4;

        List<Map<String, String>> fileMap = UTIL_TestDataFactory.createFiles(campaign.Id);
        BillingController.getSortList();
        BillingController.getIsEditUnable();
        BillingController.getAgencyList();
        BillingController.getBillingDetailsSort(billingForSystem.Id,'name desc');
        BillingController.getMediaPlans('1', '2023-10', 'All',
                            client.Id, estimate.Id, campaign.Id,  false,
                            media.Id, mapping.Id, 'Campaign', 'MINDSHARE','name asc');
        BillingController.getMyAgency();
        BillingController.getIOFiles(new List<BillingDetail__c>{billingDetail});
        BillingController.updateContentVersions(fileMap);
        BillingController.updateContentVersions(fileMap);
        
        BillingController.doDeleteDetails(new List<BillingDetail__c>{billingDetail});
        BillingController.doDeleteDetails(new List<BillingDetail__c>{billingDetail4});
        BillingController.deleteContents(campaign.Id, fileMap[0].get('documentId'));
        BillingController.isBuyer(billing.Id);
        List<BillingDetail__c> billingDetailList = [
            SELECT
                    id, name, StartDate__c, EndDate__c,
                    ActualCost__c, BillingCost__c,
                    Billing__c, Cancel__c, AgencyCommissionForActual__c, AgencyCommissionForBilling__c,
                    MediaCommissionForActual__c, MediaCommissionForBilling__c, MediaPlan__c,
                    InvoiceDescription__c, Status__c, IO__c, MediaPlanDetail__r.BillingMonth__c,MediaPlanDetail__r.BillingYear__c,
                    MediaPlanDetail__c, MediaPlanDetail__r.Name, MediaPlan__r.IsMerged__c,
            		ACBillingNumber__c, MCBillingNumber__c, GCBillingNumber__c, IsMerged__c,
                    ACBillingType__c, MCBillingType__c, GCBillingType__c, CreatedDate,
                    ACBillingTypeFinal__c, ACBillingNumberFinal__c, MCBillingTypeFinal__c, MCBillingNumberFinal__c, GCBillingTypeFinal__c, GCBillingNumberFinal__c, MediaPlan__r.Billed__c,
                    Agency__c, Team__c, BillingType__c, FM_Billed__c,
                    Credit_Note__c, Comment__c, 
                    Cost_Type__c, Cost_Type_Final__c, AC_Cost_Type__c, AC_Cost_Type_Final__c, MC_Cost_Type__c, MC_Cost_Type_Final__c,
                    FM_Vendor__c, Vendor_Name__c, MediaType__c, FM_Media__c, Media_Name__c , FM_Brand__c, Brand_Name__c, PO_Number__c,
                    MediaPlan__r.MC__c, MediaPlan__r.AC__c, MediaPlan__r.ACType__c,
                    Agency_commission_narration__c, Media_cost_narration__c, Billing_CTC__c,PlanCost__c
            FROM
                BillingDetail__c
            WHERE
                Billing__c = :billing.Id];
        List<String> bdIds = new List<String>();
        
        for(BillingDetail__c bd : billingDetailList){
            bdIds.add(bd.id);
        }
        List<BillingDetail__c> billingDetailList2 = [
            SELECT
                    id, name, StartDate__c, EndDate__c,
                    ActualCost__c, BillingCost__c,
                    Billing__c, Cancel__c, AgencyCommissionForActual__c, AgencyCommissionForBilling__c,
                    MediaCommissionForActual__c, MediaCommissionForBilling__c,MediaPlan__c,
                    InvoiceDescription__c, Status__c, IO__c,MediaPlanDetail__r.BillingMonth__c,MediaPlanDetail__r.BillingYear__c,
                    MediaPlanDetail__c, MediaPlanDetail__r.Name, MediaPlan__r.IsMerged__c,
                    ACBillingNumber__c, MCBillingNumber__c, GCBillingNumber__c,IsMerged__c,
                    ACBillingType__c, MCBillingType__c, GCBillingType__c, CreatedDate,
                    ACBillingTypeFinal__c, ACBillingNumberFinal__c, MCBillingTypeFinal__c, MCBillingNumberFinal__c, GCBillingTypeFinal__c, GCBillingNumberFinal__c, MediaPlan__r.Billed__c,
                    Agency__c, Team__c, BillingType__c, FM_Billed__c,
                    Credit_Note__c, Comment__c,
                    FM_Vendor__c, Vendor_Name__c, MediaType__c, FM_Media__c, Media_Name__c , FM_Brand__c, Brand_Name__c, PO_Number__c,
                    MediaPlan__r.MC__c, MediaPlan__r.AC__c, MediaPlan__r.ACType__c,
                    Agency_commission_narration__c, Media_cost_narration__c, Billing_CTC__c,PlanCost__c
            FROM
                BillingDetail__c
            ];
        BillingController.save(billingDetailList,
                                            '2023-10-31', 'All', '2023-10-31', 'Draft',
                                            client.Id, estimate.Id, campaign.Id,
                                            productCustom.Id, false, media.Id, mapping.Id, 'MINDSHARE');
        BillingController.save(billingDetailList2,
                                            '2023-10-31', 'All', '2023-10-31', 'Draft',
                                            client.Id, estimate.Id, campaign.Id,
                                            productCustom.Id, false, media.Id, mapping.Id, 'MINDSHARE');
        BillingController.newBilling(new List<BillingDetail__c>{billingDetail2},
                                            'All', '2023-10-31', 'Draft',
                                            client.Id, estimate.Id, campaign.Id,
                                            productCustom.Id, false, media.Id, mapping.Id, 'MINDSHARE');

        // List<EstimateBean> ebList = BillingController.checkBillingStatusById(new Set<Id>{billing.Id});
        // BillingController.checkStartDateUpd(new List<BillingDetail__c>{billingDetail});
        // BillingController.checkDraftByBillingDetail(new List<BillingDetail__c>{billingDetail});
        // BillingController.checkCostByBillingDetail(new List<BillingDetail__c>{billingDetail});
        BillingController.getBillingType(bdIds);
        
        BillingController.saveBillingDetails(new List<BillingDetail__c>{billingDetail}, billing.Id);
        BillingController.billingClientConfirmed(billing);
        BillingController.billingClientConfirmed(billing3);
        BillingController.isFinance(billing.Id);
        BillingController.isFinanceUser(billing.Id);
        BillingController.isPlanner(billing.Id);
        BillingController.billingClientRejected(billing);
        BillingController.billingClientRejected(billing4);
        BillingController.cancelBillingDetail(billingDetail.Id, 'Test');
        BillingController.CancelBilling(billing.Id, 'test');
        BillingController.getBillingAttachement(billing.Id);
        //MediaPlanDetailSumWrapper

        

        Test.stopTest();

    }
}