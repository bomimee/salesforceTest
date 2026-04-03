@IsTest
private class SubmitApprovalQueueable_TEST {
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
        mediaPlan.MC__c =1000;
        mediaPlan.AC__c = 1000;
        mediaPlan.MediaNet__c = 1000;
        mediaPlan.AgencyCommission__c= 100;
        insert mediaPlan;
        setting.IsActive__c = true;
        update setting;
    }

    // 테스트용 승인자 유저 생성
    private static User newUser(String alias){
        Profile p = [SELECT Id FROM Profile WHERE Name LIKE 'System Administrator' LIMIT 1];
        User u = new User(
            LastName = 'Approver',
            Alias = alias,
            Email = alias + '@test.com',
            Username = alias + DateTime.now().getTime() + '@test.com',
            TimeZoneSidKey = 'Asia/Seoul',
            LocaleSidKey = 'ko_KR',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'ko',
            ProfileId = p.Id
        );
        return u;
    }

    

    @IsTest
    static void submitApprovalQueueable_happyPath() {
        // --- 준비: 승인자 유저
        User approver = newUser('appr1');
        insert approver;

        MediaPlan__c mp = [SELECT Id FROM MediaPlan__c LIMIT 1];

        String PROCESS_DEV_NAME = 'OrderRequestReStart';

        Test.startTest();
        Approval.ProcessSubmitRequest subReq = new Approval.ProcessSubmitRequest();
        subReq.setObjectId(mp.Id);
        subReq.setProcessDefinitionNameOrId(PROCESS_DEV_NAME);
        subReq.setNextApproverIds(new List<Id>{ approver.Id });
        subReq.setComments('Manager first approval comment');
        Approval.ProcessResult subRes = Approval.process(subReq);
        System.assert(subRes.isSuccess(), '첫 제출 실패: ' + subRes.getInstanceStatus());

        Id wi = subRes.getNewWorkitemIds().isEmpty() ? null : subRes.getNewWorkitemIds()[0];
        System.assertNotEquals(null, wi, 'work item 없음');
        System.runAs(approver){
            Approval.ProcessWorkitemRequest wreq = new Approval.ProcessWorkitemRequest();
            wreq.setWorkitemId(wi);
            wreq.setAction('Approve');
            wreq.setComments('Approved by approver user');
            Approval.ProcessResult appRes = Approval.process(wreq);
            System.assert(appRes.isSuccess(), '승인 실패');
        }
        


        Set<String> notiUserIds = new Set<String>{ approver.Id };
        List<String> emails = new List<String>(); // 메일은 생략 가능(빈 리스트)

        Id jobId;
        
        jobId = System.enqueueJob(new SubmitApprovalQueueable(
            mp.Id,
            approver.Id,            
            emails,
            PROCESS_DEV_NAME,       
            notiUserIds
        ));
        Test.stopTest();

    }

}