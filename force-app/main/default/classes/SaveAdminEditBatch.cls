/**
 * @description       : 
 * @author            : JangJunHee
 * @group             : 
 * @last modified on  : 02-20-2026
 * @last modified by  : JangJunHee
**/
global without sharing class SaveAdminEditBatch implements 
                    Database.Batchable<MediaPlan__c>,
                    Database.AllowsCallouts, 
                    Database.Stateful {
    global String                      campaignId = '';

    global List<MediaPlan__c>          mediaPlanList;
    global List<MediaPlanDetail__c>    existDetailList;
    global List<MediaPlanDetail__c>    detailListToCreate;
    global List<MediaPlanDetail__c>    deletedDetailList;
    global Map<String, Id>             recordTypeMap;
    
    global SaveAdminEditBatch(
        List<MediaPlan__c>          mediaPlanList,
        List<MediaPlanDetail__c>    existDetailList,
        List<MediaPlanDetail__c>    detailListToCreate,
        List<MediaPlanDetail__c>    deletedDetailList
    ) {
        if(mediaPlanList.size() > 0) {
            List<MediaPlan__c> mediaPlanListForId = [
                SELECT  Id, Campaign__c
                FROM    MediaPlan__c
                WHERE   Id =:mediaPlanList[0].Id
            ];

            this.campaignId   = mediaPlanListForId[0].Campaign__c;
        }

        this.mediaPlanList      = mediaPlanList      == null? new List<MediaPlan__c>()       : mediaPlanList;
        this.existDetailList    = existDetailList    == null? new List<MediaPlanDetail__c>() : existDetailList;
        this.detailListToCreate = detailListToCreate == null? new List<MediaPlanDetail__c>() : detailListToCreate;
        this.deletedDetailList  = deletedDetailList  == null? new List<MediaPlanDetail__c>() : deletedDetailList;

        List<RecordType> planRecordTypeList = Commons.getSObjectRecordType('MediaPlan__c',null);
        this.recordTypeMap = new Map<String, Id>();
        
        for(RecordType rt : planRecordTypeList){
            this.recordTypeMap.put(rt.Name, rt.Id);
        }

        System.debug('mediaPlanList ::: ' + mediaPlanList);
        System.debug('existDetailList ::: ' + existDetailList);
        System.debug('detailListToCreate ::: ' + detailListToCreate);
        System.debug('deletedDetailList ::: ' + deletedDetailList);
    }

    global Iterable<MediaPlan__c> start(Database.BatchableContext context){
        return this.mediaPlanList;
    }

    global void execute(Database.BatchableContext context, List<MediaPlan__c> scope) {
        System.SavePoint sp = Database.setSavepoint();

        System.debug('mediaPlanList ::: ' + this.mediaPlanList);
        System.debug('existDetailList ::: ' + this.existDetailList);
        System.debug('detailListToCreate ::: ' + this.detailListToCreate);
        System.debug('deletedDetailList ::: ' + this.deletedDetailList);
        
        MediaPlan__c mediaPlan = scope[0];

        // 0. mediaPlan 수정
        String recordTypeName = mediaPlan.MediaType__c;
        if (mediaPlan.NewMediaType__c.toLowerCase().contains('fee')){
            recordTypeName = 'Fee';
        }else if(mediaPlan.NewMediaType__c.toLowerCase().contains('bidda') ||
        mediaPlan.NewMediaType__c.toLowerCase().contains('ecomm') ||
        mediaPlan.NewMediaType__c.toLowerCase().contains('search') ||
        mediaPlan.NewMediaType__c.toLowerCase().contains('seo') ||
        mediaPlan.NewMediaType__c.toLowerCase().contains('content')) {
            recordTypeName = 'Digital';
        }else if(mediaPlan.NewMediaType__c == 'tv' || mediaPlan.NewMediaType__c == 'radio') {
            recordTypeName = 'Standard';
        }
        else if(mediaPlan.NewMediaType__c == 'CATV-WPP Media'
                || mediaPlan.NewMediaType__c == 'OOH-WPP Media'
                || mediaPlan.NewMediaType__c == 'Programmatic'
                || mediaPlan.NewMediaType__c == 'Content - GOAT'
                || mediaPlan.NewMediaType__c == 'Content-GOAT') {
            recordTypeName = 'Standard';
        }

        if(recordTypeName == null && recordTypeName == '' || recordTypeName == 'Non-Media'){
            // MediaType__c 없을 때, default Standard
            recordTypeName = 'Standard';
            mediaPlan.RecordTypeId = this.recordTypeMap.get(recordTypeName);
        }else{
            mediaPlan.RecordTypeId = this.recordTypeMap.get(recordTypeName);
        }


        System.debug('mediaPlan ::: ' + mediaPlan);
        List<MediaPlanDetail__c> existDetailList        = new List<MediaPlanDetail__c>();
        List<MediaPlanDetail__c> detailListToCreate     = new List<MediaPlanDetail__c>();
        List<MediaPlanDetail__c> deletedDetailList      = new List<MediaPlanDetail__c>();
        List<String> existDetailIdList          = new List<String>();
        List<String> deletedDetailIdList        = new List<String>();

        try {

            // 1. 이번 scope 에 해당하는 데이터들 가져오기
            for (MediaPlanDetail__c planDetail : this.existDetailList) {
                if(mediaPlan.id == planDetail.MediaPlan__c) {
                    existDetailList.add(planDetail);
                    existDetailIdList.add(planDetail.Id);
                }
            }
            for (MediaPlanDetail__c planDetail : this.detailListToCreate) { 
                if(mediaPlan.id == planDetail.MediaPlan__c) detailListToCreate.add(planDetail);
            }
            for (MediaPlanDetail__c planDetail : this.deletedDetailList) { 
                if(mediaPlan.id == planDetail.MediaPlan__c) {
                    deletedDetailList.add(planDetail);
                    deletedDetailIdList.add(planDetail.Id);
                }
            }

            System.debug('this.campaignId ::: ' + this.campaignId);

            System.debug('existDetailList ::: ' + existDetailList);
            System.debug('detailListToCreate ::: ' + detailListToCreate);
            System.debug('deletedDetailList ::: ' + deletedDetailList);
            System.debug('existDetailIdList ::: ' + existDetailIdList);
            System.debug('deletedDetailIdList ::: ' + deletedDetailIdList);

            // 2. 삭제해야될 Detail 존재 시 delete
            if(deletedDetailList.size() > 0){
                
                List<IO__c> ioList = [
                    SELECT Id
                    FROM IO__c
                    WHERE MediaPlanDetail__c IN :deletedDetailList
                ];
                List<Order__c> orderList = [
                    SELECT Id
                    FROM Order__c
                    WHERE MediaPlanDetail__c IN :deletedDetailList
                ];

                if (ioList.size() > 0) {
                    Database.delete(ioList);
                }
                if (orderList.size() > 0) {
                    Database.delete(orderList);
                }
                Database.delete(deletedDetailList);
            }

            // 3. 추가된 MediaPlanDetail 존재 시 insert
            if (detailListToCreate.size() > 0) {
                Database.insert(detailListToCreate);

                // 다른 Detail 에 Order 가 존재하면 필요한 데이터를 가져온다.
                String buyerId = null;
                String notiIds = null;
                Boolean invisible = false;
                if (existDetailList.size() > 0) {

                    List<MediaPlanDetail__c> remindMediaPlanDetailList = [
                        SELECT Id, Order__r.Buyerincharge__c, 
                            Order__r.SendNotificationsIds__c,
                            MediaVendorMapping__r.IsSkipBuying__c
                        FROM MediaPlanDetail__c
                        WHERE Id IN :existDetailIdList
                            AND Order__c != null
                    ];

                    if (remindMediaPlanDetailList.size() > 0) {
                        buyerId = remindMediaPlanDetailList[0].Order__r.Buyerincharge__c;
                        notiIds = remindMediaPlanDetailList[0].Order__r.SendNotificationsIds__c;
                        invisible = remindMediaPlanDetailList[0].MediaVendorMapping__r.IsSkipBuying__c;
                    }
                }

                Set<String> feeSet = new Set<String>(System.label.FeeMediaType.split(','));
                List<Order__c> insertOrderList = new List<Order__c>();
                Map<String, MediaPlanDetail__c> mediaPlanDetailForDetailId = new Map<String, MediaPlanDetail__c>();
                for (MediaPlanDetail__c detail : detailListToCreate) {
                    Order__c orderObj = new Order__c(MediaPlanDetail__c = detail.Id, Estimate__c = mediaPlan.Estimate__c);

                    if(orderObj != null){
                        if (String.isNotBlank(buyerId)) {
                            orderObj.Buyerincharge__c = buyerId;
                        }
                        if (String.isNotBlank(detail.Description__c)) {
                            orderObj.Comments__c = detail.Description__c;
                        }
                        if (String.isNotBlank(notiIds)){
                            orderObj.SendNotificationsIds__c = notiIds;                    
                        }
                        if (feeSet.contains(detail.Media_Type__c) || invisible){
                            orderObj.invisible__c = true;
                        }

                        orderObj.StartDate__c = detail.Start_Date__c;
                        orderObj.EndDate__c = detail.End_Date__c;
                        orderObj.Agency__c = detail.Agency__c;
                        insertOrderList.add(orderObj);
                        System.debug('orderObj ::: ' + orderObj);

                        mediaPlanDetailForDetailId.put(detail.Id, detail);
                    }
                }
                if(insertOrderList.size() > 0) Database.insert(insertOrderList);

                for (Order__c orderObj : insertOrderList) {
                    mediaPlanDetailForDetailId.get(orderObj.MediaPlanDetail__c).Order__c = orderObj.Id;
                }
                
                if(mediaPlanDetailForDetailId.keySet().size() > 0){
                    Database.update(mediaPlanDetailForDetailId.values());
                }
            }

            // 4. 변경된 plan, plan Detail 정보 변경 
            // 4-1. 연관된Estimate 정보 변경
            if (mediaPlan.Estimate__c != null) {
                UpdateStatusWithoutSharingClass.createEstimateHistory(mediaPlan.Estimate__c,false);

                Map<Id, List<MediaPlan__c>> estimateForTotalAmountMap = new Map<Id, List<MediaPlan__c>>();
                estimateForTotalAmountMap.put(mediaPlan.Estimate__c, new List<MediaPlan__c> {mediaPlan});

                Campaign__c campaignForEstimateUpdate = [
                    SELECT Currency__r.CurrencyDisplayUnit__c, ExchangeRate__c 
                    FROM Campaign__c 
                    WHERE Id = :this.campaignId
                ];

                CampaignDetailController.totalAutoEdit(
                    estimateForTotalAmountMap,
                    campaignForEstimateUpdate.ExchangeRate__c,
                    Integer.valueOf(campaignForEstimateUpdate.Currency__r.CurrencyDisplayUnit__c)
                );
            }

            // 4-2. 변경된 IO 정보 변경
            List<IO__c> IOListForUpdate                 = new List<IO__c>();
            Map<String, String> IOTypeForIOId           = new Map<String, String>();
            Map<String, String> recordTypeIdForIOType   = new Map<String, String>();
            Map<String, String> vendorIdForIOId         = new Map<String, String>();
            Map<String, Schema.RecordTypeInfo> ioRecordTypeInfoForName =
                Schema.SObjectType.IO__c.getRecordTypeInfosByName();
                
            for (MediaPlanDetail__c planDetail : existDetailList) {
                if (planDetail.IO__c != null && planDetail.MediaType__c != null) {

                    String IOType = Commons.getIOType(planDetail.MediaType__c);

                    IOTypeForIOId.put(planDetail.IO__c, IOType);

                    recordTypeIdForIOType.put(
                        IOType, 
                        ioRecordTypeInfoForName
                            .get(IOType)
                            .getRecordTypeId()
                    );

                    vendorIdForIOId.put(planDetail.IO__c, planDetail.Vendor__c);
                }
            }
            IOListForUpdate = [
                SELECT Id, Vendor__c, RecordTypeId
                FROM   IO__c
                WHERE  Id IN :vendorIdForIOId.keySet()
            ];
            if (IOListForUpdate.size() > 0) {
                for (IO__c io : IOListForUpdate) {
                    io.RecordTypeId = recordTypeIdForIOType.get(
                        IOTypeForIOId.get(io.Id)
                    );

                    if (vendorIdForIOId.get(io.Id) != null) {
                        io.Vendor__c = vendorIdForIOId.get(io.Id);
                    } else {
                        io.Vendor__c = null;
                    }

                    io.Product__c = mediaPlan.Product__c;
                }

                Database.update(IOListForUpdate);
            }
            
            // 4-3. mediaPlan 및 mediaPlan Detail 저장
            Database.update(mediaPlan);
            if (existDetailList.size() > 0) {
                Database.update(existDetailList);
            }

        } catch (Exception e) {
            System.debug('[' + e.getLineNumber() + '] ' + e.getMessage());
            Database.rollback(sp);
        }
    }


    global void finish(Database.BatchableContext context){
        System.debug('this.campaignId ::: ' + this.campaignId);
        Finish_Admin_Edit_Save__e platformEvent = new Finish_Admin_Edit_Save__e(
            RequestCampaignId__c = this.campaignId
        );
        EventBus.publish(platformEvent);
    }



            // // 해야 될거 전부 저장 주의 점 기간 변경 시 사라지거나 추가되는 
            // // plan detail, order, IO 가 있음
            // // 1. 먼저 변경이 되지 않는 (hasDetailAfterSendIO) 미디어 플랜들을 List 에서 제거 
            // // => javascript 에서 클리어

            // // 1. 삭제된 Detail 지우기
            // List<IO__c> ioList = [
            //     SELECT Id
            //     FROM IO__c
            //     WHERE MediaPlanDetail__c IN :deletedDetailList
            // ];
            // List<Order__c> orderList = [
            //     SELECT Id
            //     FROM Order__c
            //     WHERE MediaPlanDetail__c IN :deletedDetailList
            // ];
            // List<MediaPlanDetail__c> planDetailList = [
            //     SELECT Id
            //     FROM MediaPlanDetail__c
            //     WHERE Id IN :deletedDetailList
            // ];

            // if (ioList.size() > 0) {
            //     delete ioList;
            // }
            // if (orderList.size() > 0) {
            //     delete orderList;
            // }
            // if (planDetailList.size() > 0) {
            //     delete planDetailList;
            // }

            // // 2. 변경된 plan, plan detail update
            // update mediaPlan;
            
            // if (existDetailList.size() > 0) {
            //     update existDetailList; 
            // }
            // // 3. 변경된 plan 과 연동된 Estimate 변경

            // // 4. 변경된 plan detail 과 연동된 Order, IO 변경

            // // 5. 새로 생성된 plan detail insert
            // if (detailListToCreate.size() > 0) {
            //     insert detailListToCreate; 
            // }

            // // 6. 새로 생성된 plan detail 과 연동된 Order 생성

            
            // Map<String,Schema.RecordTypeInfo> ioRecordTypeInfoForName = Schema.SObjectType.IO__c.getRecordTypeInfosByName();
            

            // // IO Update 시 변경되어야 할 필드 목록
            // // Vendor__c
            // // ioRecordType = Commons.getIOType(planDetail.Media_Type__c);
            

            // // 3. 생성해야될 Plan Detail 생성

            // // 4. IO 생성 및 삭제 후 Detail 에 연결

            // // 5. Order 생성 및 삭제 후 Detail 에 연결

            // // 6. 삭제해야될 Plan Detail 삭제

            // // 7. Plan Detail 수정

            // // 8. Plan 수정

}