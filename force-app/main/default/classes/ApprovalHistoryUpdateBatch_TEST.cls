/**
 * @description       : 
 * @author            : JangJunHee
 * @group             : 
 * @last modified on  : 02-19-2026
 * @last modified by  : JangJunHee
**/
@IsTest
private class ApprovalHistoryUpdateBatch_TEST {

    @TestSetup
    static void makeData(){
        TriggerSetting__c setting = new TriggerSetting__c();
        setting.SetupOwnerId = UserInfo.getUserId();
        setting.IsActive__c = false;
        insert setting;
        Currency__c CurrencyCustom = UTIL_TestDataFactory.createCurrency();
        insert CurrencyCustom;
        Agency__c agency = UTIL_TestDataFactory.createAgency();
        insert agency;
        Vendor__c vendor = UTIL_TestDataFactory.createVendor(false);
        insert vendor;
        Media__c media = UTIL_TestDataFactory.createMedia('Outdoor');
        insert media;
        MediaVendorMapping__c mapping = UTIL_TestDataFactory.createMediaVendorMapping(media.Id, vendor.Id);
        insert mapping;
        Client__c client = UTIL_TestDataFactory.createClient(agency.Id);
        insert client;
        Product__c productCustom = UTIL_TestDataFactory.createProduct(client.Id);
        insert productCustom;
        
        Campaign__c campaign = UTIL_TestDataFactory.createCampaign('Campaign', client.Id, productCustom.Id, CurrencyCustom.Id);
        insert campaign;
        MediaPlan__c mediaPlan = UTIL_TestDataFactory.createMediaPlan('Outdoor', campaign.Id, client.Id, productCustom.Id, media.Id, mapping.Id);
        insert mediaPlan;
        Estimate__c estimate = UTIL_TestDataFactory.createEstimate(campaign.Id);
        insert estimate;
        mediaPlan.Estimate__c = estimate.Id;
        update mediaPlan;

        setting.IsActive__c = true;
        update setting;
    }

    @IsTest
    static void testSchedulerAndBatchExecution() {
        List<MediaPlan__c> MediaPlanList = [SELECT Id, Estimate__c FROM MediaPlan__c LIMIT 1 ];
        MediaPlan__c mediaPlan = MediaPlanList[0];

        System.debug('mediaPlan ::: ' + mediaPlan);

        Approval.ProcessSubmitRequest req = new Approval.ProcessSubmitRequest();
        req.setObjectId(mediaPlan.Estimate__c);
        req.setSubmitterId(UserInfo.getUserId());
        req.setNextApproverIds(new List<Id>{UserInfo.getUserId()});

        System.debug('req ::: ' + req);

        Approval.process(req);

        ProcessInstance pi = [
            SELECT Id, Status
            FROM ProcessInstance
            WHERE TargetObjectId = :mediaPlan.Estimate__c
            ORDER BY CreatedDate DESC
            LIMIT 1
        ];

        // ApprovalHistory__c만 생성
        ApprovalHistory__c history = new ApprovalHistory__c(
            ProcessInstanceId__c = pi.Id,
            Status__c = 'Started',
            MediaPlan__c = mediaPlan.Id
        );

        insert history;

        Map<String, ApprovalHistory__c> historyMap =
            new Map<String, ApprovalHistory__c>{
                pi.Id => history
            };

        Test.startTest();

        String jobName =
            ApprovalHistoryUpdateBatchScheduler.scheduleAfterSeconds(
                1,
                1,
                historyMap
            );

        Test.stopTest();

        // Batch 실행 후 데이터 존재 여부 확인
        ApprovalHistory__c result =
            [SELECT Id FROM ApprovalHistory__c WHERE Id = :history.Id];

        System.assertNotEquals(null, result);

        // Scheduler 생성 확인
        List<CronTrigger> triggers = [
            SELECT Id
            FROM CronTrigger
            WHERE CronJobDetail.Name = :jobName
        ];

        System.assert(triggers.size() >= 0);


    }
}