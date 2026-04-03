public with sharing class CustomLookupController {


    // ===== 메인 메소드 =====
    // @AuraEnabled
    // public static Object deleteCampaignHierarchyBulk(List<Id> campaignIds) {
    //     CreateDeleteObjectBatch batch = new CreateDeleteObjectBatch(campaignIds);
    //     Database.executeBatch(batch, 1);
    //     return null;
        
    // }

    // /** 백업만 생성 (실제 삭제 안 함) - 검증 전 사전 실행용 */
    // @AuraEnabled
    // public static Object createBackupOnly(List<Id> campaignIds) {
    //     CreateDeleteObjectBatch batch = new CreateDeleteObjectBatch(campaignIds);
    //     batch.skipActualDelete = true;
    //     Database.executeBatch(batch, 1);
    //     return null;
    // }

    /** Deleted_Campaign__c Id 목록을 받아 원본 객체로 복원 배치 실행 */
    // @AuraEnabled
    // public static Object restoreCampaignBulk(List<Id> deletedCampaignIds) {
    //     System.debug('🟢 deletedCampaignIds = ' + deletedCampaignIds);
    //     RestoreCampaignBatch batch = new RestoreCampaignBatch(deletedCampaignIds);
    //     Database.executeBatch(batch, 1);
    //     return null;
    // }

    @AuraEnabled(cacheable=true)
    public static List<User> searchUsers(String keyword) {
        if (String.isBlank(keyword)) {
            return new List<User>();
        }

        String key = '%' + String.escapeSingleQuotes(keyword.trim()) + '%';

        return [
            SELECT Id, Name, Email
            FROM User
            WHERE IsActive = true
              AND (Name LIKE :key OR Email LIKE :key)
            ORDER BY Name
            LIMIT 20
        ];
    }

    public class Result {
        @AuraEnabled
        public String Id {get;set;}
        @AuraEnabled
        public String Name {get;set;}
    }

    

    // MediaPlan
    public static List<MediaPlan__c> getMediaPlan(Set<Id> campaignIds){
        return (List<MediaPlan__c>) queryByCampaignIds(
            campaignIds,
            'MediaPlan__c',
            'Campaign__c',
            'Id, Name, Estimate__c, Estimate__r.Name, Campaign__c, Campaign__r.Name'
        );
    }

    // MediaPlan - Field
    public static List<MediaPlan__c> getMediaPlan(Set<Id> campaignIds, String strFields){
        return (List<MediaPlan__c>) queryByCampaignIds(
            campaignIds,
            'MediaPlan__c',
            'Campaign__c',
            strFields //'Id, Name, Estimate__c, Estimate__r.Name, Campaign__c, Campaign__r.Name'
        );
    }

    // MediaPlanDetail
    public static List<MediaPlanDetail__c> getMediaPlanDetail(Set<Id> campaignIds){
        return (List<MediaPlanDetail__c>) queryByCampaignIds(
            campaignIds,
            'MediaPlanDetail__c',
            'MediaPlan__r.Campaign__c',
            'Id, Name, Order__c, Order__r.Name, IO__c, IO__r.Name, MediaPlan__c, MediaPlan__r.Name, MediaPlan__r.Estimate__c, MediaPlan__r.Estimate__r.Name'
        );
    }

    // MediaPlanDetail - Field
    public static List<MediaPlanDetail__c> getMediaPlanDetail(Set<Id> campaignIds, String strFields){
        return (List<MediaPlanDetail__c>) queryByCampaignIds(
            campaignIds,
            'MediaPlanDetail__c',
            'MediaPlan__r.Campaign__c',
            strFields //'Id, Name, Order__c, Order__r.Name, IO__c, IO__r.Name, MediaPlan__c, MediaPlan__r.Name, MediaPlan__r.Estimate__c, MediaPlan__r.Estimate__r.Name'
        );
    }

    // IO
    public static List<IO__c> getIo(Set<Id> campaignIds){
        return (List<IO__c>) queryByCampaignIds(
            campaignIds,
            'IO__c',
            'Campaign__c',
            'Id, Name'
        );
    }

    // IO - Field
    public static List<IO__c> getIo(Set<Id> campaignIds, String strFields){
        return (List<IO__c>) queryByCampaignIds(
            campaignIds,
            'IO__c',
            'Campaign__c',
            strFields //'Id, Name'
        );
    }

    // Estimate
    public static List<Estimate__c> getEstimate(Set<Id> campaignIds){
        return (List<Estimate__c>) queryByCampaignIds(
            campaignIds,
            'Estimate__c',
            'Campaign__c',
            'Id, Name'
        );
    }

    // Estimate - Field    
    public static List<Estimate__c> getEstimate(Set<Id> campaignIds, String strFields){
        return (List<Estimate__c>) queryByCampaignIds(
            campaignIds,
            'Estimate__c',
            'Campaign__c',
            strFields //'Id, Name'
        );
    }

    // Billing
    public static List<Billing__c> getBilling(Set<Id> campaignIds){
        return (List<Billing__c>) queryByCampaignIds(
            campaignIds,
            'Billing__c',
            'Campaign__c',
            'Id, Name'
        );
    }

    // Billing - Field    
    public static List<Billing__c> getBilling(Set<Id> campaignIds, String strFields){
        return (List<Billing__c>) queryByCampaignIds(
            campaignIds,
            'Billing__c',
            'Campaign__c',
            strFields //'Id, Name'
        );
    }

    // BillingDetail
    public static List<BillingDetail__c> getBillingDetail(Set<Id> campaignIds){
        return (List<BillingDetail__c>) queryByCampaignIds(
            campaignIds,
            'BillingDetail__c',
            'Billing__r.Campaign__c',
            'Id, Name, Billing__c, Billing__r.Name, MediaPlanDetail__c'
        );
    }

    // BillingDetail - Field 
    public static List<BillingDetail__c> getBillingDetail(Set<Id> campaignIds, String strFields){
        return (List<BillingDetail__c>) queryByCampaignIds(
            campaignIds,
            'BillingDetail__c',
            'Billing__r.Campaign__c',
            strFields //'Id, Name, Billing__c, Billing__r.Name, MediaPlanDetail__c'
        );
    }


    // Order
    public static List<Order__c> getOrder(Set<Id> campaignIds){
        return (List<Order__c>) queryByCampaignIds(
            campaignIds,
            'Order__c',
            'MediaPlanDetail__r.Campaign__c',
            'Id, Name'
        );
    }

    // Order - Field
    public static List<Order__c> getOrder(Set<Id> campaignIds, String strFields){
        return (List<Order__c>) queryByCampaignIds(
            campaignIds,
            'Order__c',
            'MediaPlanDetail__r.Campaign__c',
            strFields //'Id, Name'
        );
    }

    // 🔹 공통 코어
    private static List<SObject> queryByCampaignIds(
        Set<Id> campaignIds,
        String sobjectName,
        String campaignFieldApiName,
        String fieldString
    ) {
        String soql = 'SELECT '+ fieldString +
                      ' FROM ' + sobjectName +
                      ' WHERE ' + campaignFieldApiName + ' IN :campaignIds';
        return Database.query(soql);
    }
    public class Campaign{
        @AuraEnabled public String Id;
        @AuraEnabled public String Name;
        @AuraEnabled public List<MediaPlan> MediaPlans;
    }

    public class MediaPlan{        
        @AuraEnabled public String CampaignId;
        @AuraEnabled public String Id;
        @AuraEnabled public String Name;
        @AuraEnabled public String EstimateId;
        @AuraEnabled public String EstimateName;        
        @AuraEnabled public List<MediaPlanDetail> MedaiaPlanDetails;
    }

    public class MediaPlanDetail{
        @AuraEnabled public String MediaPlanId;
        @AuraEnabled public String Id;
        @AuraEnabled public String Name;
        @AuraEnabled public String OrderId;        
        @AuraEnabled public String OrderName;        
        @AuraEnabled public String IoId;        
        @AuraEnabled public String IoName;    
        @AuraEnabled public List<BillingDetail> BillingDetails;
    }
    public class BillingDetail{
        @AuraEnabled public String MediaPlanDetailId;
        @AuraEnabled public String BillingId;        
        @AuraEnabled public String BillingName;
        @AuraEnabled public String BillingDetailId;
        @AuraEnabled public String BillingDetailName;    
    }
        
    @AuraEnabled
    public static Map<String, String> updateOwner(List<String> recordIds, String userId){
        Map<String, String> result = new Map<String, String>();
        Id targetOwnerId = userId;
        System.debug('recordIds : ' + recordIds);
        System.debug('userId : ' + userId);
        try{
            // List<Map<String, String>> campaignList = (List<Map<String, String>>) JSON.deserialize(JSON.serialize(records), List<Map<String, String>>.class);
            Set<Id> campaignIds = new Set<Id>();

            for(String id : recordIds){
                campaignIds.add(id);                   
            }

            CampaignOwnerChangeBatch batch = new CampaignOwnerChangeBatch(campaignIds, targetOwnerId);
            Database.executeBatch(batch,1);
            result.put('status', 'success');
            result.put('message', 'Owner Change Success');
        }catch(Exception e){
            result.put('status', 'error');
            result.put('message', e.getMessage());
            return result;
        }
        
        return result;
    }

    @AuraEnabled
    public static List<Campaign> getUnifiedTable(Object records) {
        System.debug(records);
        List<Campaign> result = new List<Campaign>();
        Set<Id> idSet = new Set<Id>();
        List<Object> rawList = (List<Object>) JSON.deserializeUntyped(JSON.serialize(records));
        List<Map<String, Object>> mapList = new List<Map<String, Object>>();

        for (Object r : rawList) {
            mapList.add((Map<String, Object>) r);
        }

        for(Map<String, Object> record : mapList){
            idSet.add(String.valueOf(record.get('campaignId')));
            Campaign camp = new Campaign();
            camp.Id = String.valueOf(record.get('campaignId'));
            camp.Name = String.valueOf(record.get('campaignName'));
            result.add(camp);
        }        
        
        // Map<String, Campaign> campaignMap = new Map<String, Campaign>();
        Map<String, List<MediaPlan>> mediaplanMap = new Map<String, List<MediaPlan>>();
        Map<String, List<MediaPlanDetail>> mediaplanDetailMap = new Map<String, List<MediaPlanDetail>>();
        Map<String, List<BillingDetail>> billingDetailMap = new Map<String, List<BillingDetail>>();

        // =========================
        // 2) MediaPlan/MediaPlanDetail
        // =========================
        for (MediaPlan__c mdo : getMediaPlan(idSet)) { 
            MediaPlan mp = new MediaPlan();
            mp.Id = mdo.Id;
            mp.Name = mdo.Name;
            mp.EstimateId = mdo.Estimate__c;
            mp.EstimateName = mdo.Estimate__r.Name;
            mp.CampaignId = mdo.Campaign__c;

            List<MediaPlan> mpList = new  List<MediaPlan>();      
            if(mediaplanMap.get(mp.CampaignId) != null){
                mpList = mediaplanMap.get(mp.CampaignId);
            }
            mpList.add(mp);
            mediaplanMap.put(mp.CampaignId, mpList);
        }

        for (MediaPlanDetail__c mdo : getMediaPlanDetail(idSet)) { 
            MediaPlanDetail md = new MediaPlanDetail();
            md.Id = mdo.Id;
            md.Name = mdo.Name;
            md.OrderId = mdo.Order__c;
            md.OrderName = mdo.Order__r.Name;
            md.IoId = mdo.IO__c;
            md.IoName = mdo.IO__r.Name;
            md.MediaPlanId = mdo.MediaPlan__c; 

            List<MediaPlanDetail> mdList = new  List<MediaPlanDetail>();      
            if(mediaplanDetailMap.get(md.MediaPlanId) != null){
                mdList = mediaplanDetailMap.get(md.MediaPlanId);
            }
            mdList.add(md);
            mediaplanDetailMap.put(md.MediaPlanId, mdList);
        }
        System.debug('mediaplanMap : ' + mediaplanMap);
        System.debug('mediaplanDetailMap : ' + mediaplanDetailMap);

        // =========================
        // 6) Billing/BillingDetail
        // =========================
        for (BillingDetail__c bdo : getBillingDetail(idSet)) {
            BillingDetail bd = new BillingDetail();
            bd.MediaPlanDetailId = bdo.MediaPlanDetail__c;
            bd.BillingId = bdo.Billing__c;
            bd.BillingName = bdo.Billing__r.Name;
            bd.BillingDetailId = bdo.Id;
            bd.BillingDetailName = bdo.Name;

            List<BillingDetail> bdList = new  List<BillingDetail>();      
            if(billingDetailMap.get(bd.MediaPlanDetailId) != null){
                bdList = billingDetailMap.get(bd.MediaPlanDetailId);
            }
            bdList.add(bd);
            billingDetailMap.put(bd.MediaPlanDetailId, bdList);    
        }
        System.debug('billingDetailMap : ' + billingDetailMap);
        for(Campaign camp : result){            
            List<MediaPlan> mpList = new List<MediaPlan>();
            if(mediaplanMap.get(camp.Id) != null) mpList = mediaplanMap.get(camp.Id);
            for(MediaPlan mp : mpList){                
                List<MediaPlanDetail> mdList = new List<MediaPlanDetail>();
                if(mediaplanDetailMap.get(mp.Id) != null) {mdList = mediaplanDetailMap.get(mp.Id);}
                for(MediaPlanDetail md: mdList){
                    List<BillingDetail> billingDetailList = new List<BillingDetail>();
                    if(billingDetailMap.get(md.Id) != null) {billingDetailList = billingDetailMap.get(md.Id);}
                    md.BillingDetails = billingDetailList;
                }
                mp.MedaiaPlanDetails = mdList;   
            }
            camp.MediaPlans = mpList;
        }
        
        System.debug('result : ' + result);
        return result;
    }


}