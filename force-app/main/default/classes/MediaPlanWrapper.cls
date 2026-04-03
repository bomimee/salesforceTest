/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 10-17-2024
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   06-13-2024   geonsang.park@sobetec.com   Initial Version
**/
public class MediaPlanWrapper {

   public class MediaPlanForOrderWrapper {
    public String Id                {get;set;}
    public String Name              {get;set;}
    public Date StartDate           {get;set;}
    public Date EndDate             {get;set;}
    public String Vendor            {get;set;}
    public String TaxBillingType    {get;set;}
    public String ACType            {get;set;}
    public Decimal AC               {get;set;}
    public Decimal MC               {get;set;}
    public Decimal AgencyCommission {get;set;}
    public Decimal MediaCommission  {get;set;}
    public String CreatedById       {get;set;}
    public Boolean IsMerged       {get;set;}
    public List<MediaPlanDetailForOrderWrapper> planDetailList {get;set;}
   }

   public class MediaPlanDetailForOrderWrapper {
    public Decimal ActualCost        {get;set;}
    public Integer BillingMonth      {get;set;}
    public Integer BillingYear       {get;set;}
    public Integer BookingMonth      {get;set;}
    public Integer BookingYear       {get;set;}
    public Date StartDate            {get;set;}
    public Date EndDate              {get;set;}
    public String MediaPlan          {get;set;}
    public Decimal PlanCost          {get;set;}
    public Decimal MediaCommRefundable {get;set;}
    public Decimal ProratedCost      {get;set;}
    public Decimal ProratedACCost    {get;set;}
    public String Description        {get;set;}
    public String Vendor             {get;set;}
    public String MediaType          {get;set;}
    public String Campaign           {get;set;}
    public String Agency             {get;set;}
    public Decimal MCAmount          {get;set;}
    public Decimal ACAmount          {get;set;}
    public Decimal ActualCostNet     {get;set;}
    public String Media              {get;set;}
    public String MediaVendorMapping {get;set;}
   }
}