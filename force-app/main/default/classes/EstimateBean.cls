/**
 * Billing + Media Plan Object
 * 이름만 EstimateBean
 */
public class EstimateBean {

    @AuraEnabled
    public Integer index { set; get; }

    @AuraEnabled
    public Id eId { set; get; }

    @AuraEnabled
    public String name { set; get; }
    
    @AuraEnabled
    public Id campaignId { set; get; }
    
    @AuraEnabled
    public String campaignName { set; get; }
    
    @AuraEnabled
    public Id clientId { set; get; }
    
    @AuraEnabled
    public String clientName { set; get; }
    
    @AuraEnabled
    public Id productId { set; get; }
    
    @AuraEnabled
    public String productName { set; get; }
    
    // @AuraEnabled
    // public String planType { set; get; }
    
    @AuraEnabled
    public String currencyName { set; get; }
    
    @AuraEnabled
    public Decimal exchangeRate { set; get; }
    
    @AuraEnabled
    public String billingType { set; get; }
    
    @AuraEnabled
    public Decimal CTC { set; get; }

    @AuraEnabled
    public String CampaignRecordTypeName { set; get; }
    
    // @AuraEnabled
    // public Decimal remainingAmount { set; get; }
    
    @AuraEnabled
    public List<MediaPlan__c> mediaPlans { set; get; }
}