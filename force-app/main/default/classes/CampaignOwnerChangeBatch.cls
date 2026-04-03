public with sharing class CampaignOwnerChangeBatch implements Database.Batchable<SObject>, Database.Stateful {

    private Set<Id> campaignIds;
    private Id targetOwnerId;
    List<TriggerExceptionLog__c> exLogs = new List<TriggerExceptionLog__c>();

    // 결과 집계(상태 유지)
    public Integer totalRecords = 0;
    public Integer successRecords = 0;
    public Integer failRecords = 0;

    // 실패 로그 누적
    // public List<OwnerChange_Failure__c> failures = new List<OwnerChange_Failure__c>();

    public CampaignOwnerChangeBatch(Set<Id> campaignIds, Id targetOwnerId) {
        this.campaignIds = (campaignIds == null) ? new Set<Id>() : campaignIds;
        this.targetOwnerId = targetOwnerId;
    }

    public Database.QueryLocator start(Database.BatchableContext bc) {
        // Campaign 단위로 scope가 돌도록 Campaign을 기준으로 잡음
        return Database.getQueryLocator([
            SELECT Id, OwnerId
            FROM Campaign__c
            WHERE Id IN :campaignIds
        ]);
    }

    public void execute(Database.BatchableContext bc, List<Campaign__c> scope) {
        // 권장: scope=1
        // 그래도 방어적으로 작성
        Set<Id> scopeCampaignIds = new Set<Id>();
        for (Campaign__c c : scope) scopeCampaignIds.add(c.Id);

        // 1) 하위 트리 전부 조회
        List<Campaign__c> campaigns = [
            SELECT Id, OwnerId
            FROM Campaign__c
            WHERE Id IN :scopeCampaignIds
        ];

        List<MediaPlan__c> mediaPlans = [
            SELECT Id, OwnerId, Campaign__c
            FROM MediaPlan__c
            WHERE Campaign__c IN :scopeCampaignIds
        ];
        Set<Id> mpIds = new Set<Id>();
        for (MediaPlan__c mp : mediaPlans) mpIds.add(mp.Id);

        List<MediaPlanDetail__c> mpDetails = (mpIds.isEmpty()) ? new List<MediaPlanDetail__c>() : [
            SELECT Id, OwnerId, MediaPlan__c
            FROM MediaPlanDetail__c
            WHERE MediaPlan__c IN :mpIds
        ];
        Set<Id> mpdIds = new Set<Id>();
        for (MediaPlanDetail__c d : mpDetails) mpdIds.add(d.Id);

        List<BillingDetail__c> billingDetails = (mpdIds.isEmpty()) ? new List<BillingDetail__c>() : [
            SELECT Id, MediaPlanDetail__c, Billing__c, Billing__r.OwnerId
            FROM BillingDetail__c
            WHERE MediaPlanDetail__c IN :mpdIds
        ];

        List<IO__c> ios = (mpdIds.isEmpty()) ? new List<IO__c>() : [
            SELECT Id, OwnerId, MediaPlanDetail__c
            FROM IO__c
            WHERE MediaPlanDetail__c IN :mpdIds
        ];

        List<Order__c> orders = (mpdIds.isEmpty()) ? new List<Order__c>() : [
            SELECT Id, OwnerId, MediaPlanDetail__c
            FROM Order__c
            WHERE MediaPlanDetail__c IN :mpdIds
        ];

        // 2) Owner 세팅 (불필요 업데이트 방지)
        List<SObject> toUpdate = new List<SObject>();

        for (Campaign__c c : campaigns) {
            if (c.OwnerId != targetOwnerId) {
                c.OwnerId = targetOwnerId;
                toUpdate.add(c);
            }
        }
        for (MediaPlan__c mp : mediaPlans) {
            if (mp.OwnerId != targetOwnerId) {
                mp.OwnerId = targetOwnerId;
                toUpdate.add(mp);
            }
        }
        for (MediaPlanDetail__c d : mpDetails) {
            if (d.OwnerId != targetOwnerId) {
                d.OwnerId = targetOwnerId;
                toUpdate.add(d);
            }
        }

        Map<String, Billing__c> billingMap = new Map<String, Billing__c>();

        for (BillingDetail__c b : billingDetails) {
            if (b.Billing__r.OwnerId != targetOwnerId) {                
                billingMap.put(b.Billing__c, new Billing__c(Id = b.Billing__c, OwnerId = targetOwnerId));                
            }            
        }

        if(billingMap.values().size() > 0) toUpdate.addAll(billingMap.values());

        for (IO__c io : ios) {
            if (io.OwnerId != targetOwnerId) {
                io.OwnerId = targetOwnerId;
                toUpdate.add(io);
            }
        }
        for (Order__c ord : orders) {
            if (ord.OwnerId != targetOwnerId) {
                ord.OwnerId = targetOwnerId;
                toUpdate.add(ord);
            }
        }

        // 3) 업데이트 (부분 실패 수집)
        if (!toUpdate.isEmpty()) {
            totalRecords += toUpdate.size();

            Database.SaveResult[] srList = UpdateStatusWithoutSharingClass.ownerChangeUpdate(toUpdate);            
            for (Integer i = 0; i < srList.size(); i++) {
                System.debug(srList[i]);
                if (srList[i].isSuccess()) {
                    successRecords++;
                } else {
                    failRecords++;
                    TriggerExceptionLog__c exLog = new TriggerExceptionLog__c();
                    exLog.Message__c =  'CampaignOwnerChangeBatch : ' + srList[i];
                    exLogs.add(exLog);
                }
            }
        }
    }

    public void finish(Database.BatchableContext bc) {
        // if (!failures.isEmpty()) {
        //     // 실패 로그 저장(커스텀 오브젝트 필요)
        //     insert failures;
        // }
         // 1. Custom Notification 생성
        Messaging.CustomNotification notification =
            new Messaging.CustomNotification();

        notification.setTitle('Owner 변경 배치 완료');
        notification.setBody(
            'Campaign Owner 변경 배치가 완료되었습니다.\n'
            + '총 처리: ' + totalRecords + '건\n'
            + '성공: ' + successRecords + '건\n'
            + '실패: ' + failRecords + '건'
        );

        CustomNotificationType CustomNotificationType = [SELECT Id, DeveloperName 
            FROM CustomNotificationType 
            WHERE DeveloperName= 'Campagin_Owner_Change'
            LIMIT 1
        ];
        // 2. Custom Notification Type 지정
        notification.setNotificationTypeId(
            CustomNotificationType.Id
        );

        Map<String, Object> pageRef = new Map<String, Object>{
            'type' => 'standard__navItemPage',
            'attributes' => new Map<String, Object>{
                'apiName' => 'Campaign'
            }
        };

        notification.setTargetPageRef(JSON.serialize(pageRef));
        // 3. 수신자 지정 (배치 실행자)
        set<String> recipients = new set<String>{
            UserInfo.getUserId()
        };

        // 4. 타겟 레코드 (선택)
        // 클릭 시 이동할 레코드 (예: Campaign, 로그 오브젝트)
        // notification.setTargetId(null);

        // 5. 전송
        notification.send(recipients);
        System.debug('Total=' + totalRecords + ', Success=' + successRecords + ', Fail=' + failRecords);

        if(exLogs.size() > 0) insert exLogs;
    }
}