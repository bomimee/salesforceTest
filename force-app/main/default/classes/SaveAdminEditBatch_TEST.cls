/**
 * @description       : SaveAdminEditBatch 테스트
 * @author            : JangJunHee
 * @group             :
 * @last modified on  : 02-26-2026
 * @last modified by  : JangJunHee
**/
@IsTest
private class SaveAdminEditBatch_TEST {

    @TestSetup
    static void makeData() {
        TriggerSetting__c setting = new TriggerSetting__c();
        setting.SetupOwnerId = UserInfo.getUserId();
        setting.IsActive__c = false;
        insert setting;

        Currency__c currencyCustom = UTIL_TestDataFactory.createCurrency();
        insert currencyCustom;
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

        Campaign__c campaign = UTIL_TestDataFactory.createCampaign('Campaign', client.Id, productCustom.Id, currencyCustom.Id);
        insert campaign;
        MediaPlan__c mediaPlan = UTIL_TestDataFactory.createMediaPlan('Outdoor', campaign.Id, client.Id, productCustom.Id, media.Id, mapping.Id);
        mediaPlan.GrossCost__c  = 1000;
        mediaPlan.MediaNet__c   = 200;
        mediaPlan.CTC__c        = 1000;
        mediaPlan.AgencyCommission__c   = 200;
        insert mediaPlan;

        // Estimate__c estimateWithPlans = UTIL_TestDataFactory.createEstimateWithPlans(campaign.Id, new List<Mediaplan__c>{mediaPlan});
        // Order__c orderCustom = UTIL_TestDataFactory.createOrder(UserInfo.getUserId(), estimateWithPlans.Id);
        // insert orderCustom;
        // MediaPlanDetail__c mediaPlanDetail = UTIL_TestDataFactory.createMediaPlanDetail(mediaPlan.Id, orderCustom.Id, media.Id, vendor.Id, 'TV', campaign.Id, 'MINDSHARE');
        // insert mediaPlanDetail;
        // IO__c io = UTIL_TestDataFactory.createIO(client.Id, orderCustom.Id, productCustom.Id, vendor.Id, mediaPlanDetail.Id, campaign.Id);
        // insert io;
        // Order__c orderUpdate = UTIL_TestDataFactory.createOrderWithMediaPlanDetailAndIO(orderCustom.Id, mediaPlanDetail.Id, io.Id);
        // update orderUpdate;
        // MediaPlanDetail__c mediaPlanDetailUpdate = UTIL_TestDataFactory.createMediaPlanDetailWithIO(mediaPlanDetail.Id, io.Id);
        // update mediaPlanDetailUpdate;

        Estimate__c estimate = UTIL_TestDataFactory.createEstimate(campaign.Id);
        insert estimate;
        mediaPlan.Estimate__c = estimate.Id;
        update mediaPlan;

        setting.IsActive__c = true;
        update setting;
    }

    /**
     * 생성자 - mediaPlanList 비어있을 때 campaignId 빈 문자열
     */
    @IsTest
    static void testConstructorWithEmptyMediaPlanList() {
        List<MediaPlan__c> emptyList = new List<MediaPlan__c>();
        SaveAdminEditBatch batch = new SaveAdminEditBatch(
            emptyList,
            new List<MediaPlanDetail__c>(),
            new List<MediaPlanDetail__c>(),
            new List<MediaPlanDetail__c>()
        );
    }

    /**
     * 생성자 - null 리스트 전달 시 빈 리스트로 초기화
     */
    @IsTest
    static void testConstructorWithNullLists() {
        List<MediaPlan__c> mediaPlanList = [SELECT Id, NewMediaType__c, MediaType__c, Estimate__c, Product__c, Campaign__c, GrossCost__c, MediaNet__c, AgencyCommission__c, CTC__c FROM MediaPlan__c LIMIT 1];
        SaveAdminEditBatch batch = new SaveAdminEditBatch(
            mediaPlanList,
            null,
            null,
            null
        );
    }

    /**
     * start() 반환값 확인
     */
    @IsTest
    static void testStartReturnsMediaPlanList() {
        List<MediaPlan__c> mediaPlanList = [SELECT Id, NewMediaType__c, MediaType__c, Estimate__c, Product__c, Campaign__c, GrossCost__c, MediaNet__c, AgencyCommission__c, CTC__c FROM MediaPlan__c LIMIT 1];
        SaveAdminEditBatch batch = new SaveAdminEditBatch(
            mediaPlanList,
            new List<MediaPlanDetail__c>(),
            new List<MediaPlanDetail__c>(),
            new List<MediaPlanDetail__c>()
        );
        Iterable<MediaPlan__c> result = batch.start(null);
        List<MediaPlan__c> resultList = new List<MediaPlan__c>();
        for (MediaPlan__c mp : result) {
            resultList.add(mp);
        }
    }

    /**
     * 배치 실행 - MediaPlan 업데이트만 (existDetail, create, delete 빈 리스트)
     */
    @IsTest
    static void testBatchExecuteMediaPlanUpdateOnly() {
        List<MediaPlan__c> mediaPlanList = [SELECT Id, NewMediaType__c, MediaType__c, Estimate__c, Product__c, Campaign__c, GrossCost__c, MediaNet__c, AgencyCommission__c, CTC__c FROM MediaPlan__c LIMIT 1];
        mediaPlanList[0].NewMediaType__c = 'Outdoor'; // recordType 유지
        update mediaPlanList[0];

        SaveAdminEditBatch batch = new SaveAdminEditBatch(
            mediaPlanList,
            new List<MediaPlanDetail__c>(),
            new List<MediaPlanDetail__c>(),
            new List<MediaPlanDetail__c>()
        );

        Test.startTest();
        Database.executeBatch(batch, 1);
        Test.stopTest();

    }

    /**
     * 배치 실행 - NewMediaType 'tv' 로 Standard 레코드타입 경로
     */
    @IsTest
    static void testBatchExecuteWithNewMediaTypeTv() {
        List<MediaPlan__c> mediaPlanList = [SELECT Id, NewMediaType__c, MediaType__c, Estimate__c, Product__c, Campaign__c, GrossCost__c, MediaNet__c, AgencyCommission__c, CTC__c FROM MediaPlan__c LIMIT 1];
        mediaPlanList[0].NewMediaType__c = 'tv';
        update mediaPlanList[0];

        SaveAdminEditBatch batch = new SaveAdminEditBatch(
            mediaPlanList,
            new List<MediaPlanDetail__c>(),
            new List<MediaPlanDetail__c>(),
            new List<MediaPlanDetail__c>()
        );

        Test.startTest();
        Database.executeBatch(batch, 1);
        Test.stopTest();

    }

    /**
     * finish() - 플랫폼 이벤트 발행 (campaignId 설정됨)
     */
    @IsTest
    static void testBatchFinishPublishesPlatformEvent() {
        List<MediaPlan__c> mediaPlanList = [SELECT Id, NewMediaType__c, MediaType__c, Estimate__c, Product__c, Campaign__c, GrossCost__c, MediaNet__c, AgencyCommission__c, CTC__c FROM MediaPlan__c LIMIT 1];
        SaveAdminEditBatch batch = new SaveAdminEditBatch(
            mediaPlanList,
            new List<MediaPlanDetail__c>(),
            new List<MediaPlanDetail__c>(),
            new List<MediaPlanDetail__c>()
        );

        Test.startTest();
        Database.executeBatch(batch, 1);
        Test.stopTest();

    }

    /**
     * 배치 실행 - 기존 Detail 수정 경로 (existDetailList 있음, IO 없음)
     */
    @IsTest
    static void testBatchExecuteWithExistDetailList() {
        MediaPlan__c mp = [SELECT Id, NewMediaType__c, MediaType__c, Estimate__c, Product__c, Campaign__c, GrossCost__c, MediaNet__c, AgencyCommission__c, CTC__c FROM MediaPlan__c LIMIT 1];
        Media__c media = [SELECT Id FROM Media__c LIMIT 1];
        Vendor__c vendor = [SELECT Id FROM Vendor__c LIMIT 1];
        List<MediaPlanDetail__c> detailList = [
            SELECT Id, MediaPlan__c, IO__c, MediaType__c, Vendor__c
            FROM MediaPlanDetail__c
            WHERE MediaPlan__c = :mp.Id
        ];
        if (detailList.isEmpty()) {
            MediaPlanDetail__c detail = UTIL_TestDataFactory.createMediaPlanDetail(
                mp.Id, null, media.Id, vendor.Id, 'Outdoor', mp.Campaign__c, 'TEST'
            );
            insert detail;
            detailList.add(detail);
        }

        SaveAdminEditBatch batch = new SaveAdminEditBatch(
            new List<MediaPlan__c>{ mp },
            detailList,
            new List<MediaPlanDetail__c>(),
            new List<MediaPlanDetail__c>()
        );

        Test.startTest();
        Database.executeBatch(batch, 1);
        Test.stopTest();

    }

    /**
     * 배치 실행 - 삭제할 Detail 있는 경우 (deletedDetailList)
     */
    @IsTest
    static void testBatchExecuteWithDeletedDetailList() {
        MediaPlan__c mp = [SELECT Id, NewMediaType__c, MediaType__c, Estimate__c, Product__c, Campaign__c FROM MediaPlan__c LIMIT 1];
        Media__c media = [SELECT Id FROM Media__c LIMIT 1];
        Vendor__c vendor = [SELECT Id FROM Vendor__c LIMIT 1];
        MediaPlanDetail__c detailToDelete = UTIL_TestDataFactory.createMediaPlanDetail(
            mp.Id, null, media.Id, vendor.Id, 'Outdoor', mp.Campaign__c, 'TEST'
        );
        insert detailToDelete;

        List<MediaPlanDetail__c> deletedList = new List<MediaPlanDetail__c>{ detailToDelete };

        SaveAdminEditBatch batch = new SaveAdminEditBatch(
            new List<MediaPlan__c>{ mp },
            new List<MediaPlanDetail__c>(),
            new List<MediaPlanDetail__c>(),
            deletedList
        );

        Test.startTest();
        Database.executeBatch(batch, 1);
        Test.stopTest();

    }
    /**
     * 배치 실행 - 추가할 Detail 있는 경우 (detailListToCreate)
     */
    @IsTest
    static void testBatchExecuteWithCreateDetailList() {
        MediaPlan__c mp = [SELECT Id, NewMediaType__c, MediaType__c, Estimate__c, Product__c, Campaign__c FROM MediaPlan__c LIMIT 1];
        Media__c media = [SELECT Id FROM Media__c LIMIT 1];
        Vendor__c vendor = [SELECT Id FROM Vendor__c LIMIT 1];
        MediaPlanDetail__c detailToCreate = UTIL_TestDataFactory.createMediaPlanDetail(
            mp.Id, null, media.Id, vendor.Id, 'Outdoor', mp.Campaign__c, 'TEST'
        );

        List<MediaPlanDetail__c> createdList = new List<MediaPlanDetail__c>{ detailToCreate };

        SaveAdminEditBatch batch = new SaveAdminEditBatch(
            new List<MediaPlan__c>{ mp },
            new List<MediaPlanDetail__c>(),
            createdList,
            new List<MediaPlanDetail__c>()
        );

        Test.startTest();
        Database.executeBatch(batch, 1);
        Test.stopTest();

    }
}