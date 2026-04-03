public with sharing class CommonUtils {
    @AuraEnabled
    public static List<ProcessInstance> getApprovalHistoryInfos(String objId) {
        List<ProcessInstance> processInstanceList = [
            SELECT
                Id, Status, TargetObjectId,
                (
                    SELECT
                        Id, ProcessNode.Name, CreatedDate, StepStatus, ActorId, Actor.Name, Comments
                    FROM
                        StepsAndWorkitems
                    ORDER BY
                        SystemModstamp DESC, ProcessNode.Name NULLS LAST
                )
            FROM
                ProcessInstance
            WHERE
                TargetObjectId = :objId
            ORDER BY
                SystemModstamp DESC
        ];
        return processInstanceList;
    }

    public static Decimal nullToZero(Decimal fromDecObj) {
        return fromDecObj == null ? 0 : fromDecObj;
    }

    public static String objToStr(Object obj) {
        return obj == null ? '' : String.valueOf(obj);
    }

    public static Date getMonthOfEndDay(Date prmDate) {
        return prmDate != null ? Date.newInstance(prmDate.year(), prmDate.month() + 1 ,0) : null;
    }

    public static String getBillingType(Integer bookingYear, Integer bookingMonth, Integer billingYear, Integer billingMonth){
        String billingType = CommonConstants.BILLING_TYPE_BILLING;

        Date bookingDate = Date.newInstance(bookingYear, bookingMonth, 1);
        Date billingDate = Date.newInstance(billingYear, billingMonth, 1);

        if (bookingDate > billingDate){
            billingType = CommonConstants.BILLING_TYPE_PREBILL;
        }
        else if (bookingDate < billingDate){
            billingType = CommonConstants.BILLING_TYPE_ACCRUAL;
        }
        return billingType;
    }
    
    public static String getExistingCampaignName(String campaignId) {
        List<Campaign__c> camObj = [SELECT Name FROM Campaign__c WHERE Id = :campaignId];
        if (camObj.size() == 0){
            return null;
        }
        return camObj[0].Name;
    }

    public static String IsduplicatedCampaignName(String name) {
        List<Campaign__c> camObj = [SELECT Name FROM Campaign__c WHERE Name = :name];
        if (camObj.size() > 0){
            return null;
        }
        return CommonConstants.SUCCESS;
    }

    public static String IsAccessibleClient(String clientId, String agency) {
        List<Client__c> clientObj = [SELECT Id, Agency__c FROM Client__c WHERE Id = :clientId AND Agency__c = :agency];

        if (clientObj.size() == 0){
            return null;
        }
        return CommonConstants.SUCCESS;
    }

    public static Boolean isAccessibleAllAgency() {
        Boolean isAccessible = false;
        User loginUser = [SELECT Id, Name, Division, UserRole.Name FROM User WHERE Id = :UserInfo.getUserId()];
        if(loginUser.UserRole.Name == 'CEO') isAccessible = true;
        return isAccessible;
    }
    
}