/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 03-31-2025
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   05-28-2024   geonsang.park@sobetec.com   Initial Version
**/
public class FeeOrderIOCreateBatch implements Database.Batchable<sObject>{
    private ApexErrorLogger logger {
        get {
            if(logger == null) logger = new ApexErrorLogger();
            return logger;
        }
        set;
    }
    

    public Database.QueryLocator start(Database.BatchableContext BC){
        String query = 'SELECT Id, Name, Status__c, Agency__c,MediaType__c, Campaign__c, GrossCost__c, AgencyCommission__c, StartDate__c, EndDate__c, Campaign__r.RecordType.Name, ';
        query += 'Media__c, Vendor__c, Vendor__r.Name, Vendor__r.IsSkipBuying__c, MediaVendorMapping__c, Estimate__c, NewMediaType__c, NewMediaTypeId__c, CreatedById ';
        query += 'FROM MediaPlan__c ';
        query += 'WHERE Estimate__r.Status__c = \'Order\' AND ExistsPlanDetail__c = false ';
        query += ' AND Campaign__r.RecordType.Name = \'Fee\'';
        //query += 'AND ( ';
        // query += '(Campaign__r.RecordType.Name = \'Fee\') ';
        // query += 'OR ';
        // query += '(Campaign__r.RecordType.Name = \'Campaign\' AND NewMediaType__c LIKE \'%Fee%\') ';
        // query += ')';
        system.debug(query);
        return Database.getQueryLocator(query);
    }
    
    public void execute(Database.BatchableContext BC, List<MediaPlan__c> scope){
        system.debug(scope.size());
        if(scope.size() > 0) {
            Savepoint savepoint = Database.setSavepoint();
            try {
                List<MediaPlanDetail__c> planDetailList = FeeOrderIOCreateBatch.newMediaPlanDetailForFee(scope);
                system.debug(planDetailList);
                List<MediaPlanDetail__c> orderPlanDetailList = UpdateStatusWithoutSharingClass.newOrderForDigital(planDetailList);
                UpdateStatusWithoutSharingClass.createDigitalIO(orderPlanDetailList);    
            } catch (Exception e) {
                system.debug(e.getMessage());
                system.debug(e.getStackTraceString());
                //Database.rollback(savepoint);
                String log = ' Exception : ' + e.getStackTraceString() + '\n'
                       + ' Message : ' + e.getMessage();
                logger.addLog(BC.getJobId() , 'FeeOrderIOCreateBatch', 'execute', 'BatchApex', log);
                logger.insertLog();
                
                // Add log
                // BillingCreationLog__c bcl = new BillingCreationLog__c();
                // bcl.Error_Message__c = e.getMessage();
                // insert bcl;
            }
        }
    }
    
    public void finish(Database.BatchableContext BC){
        if(! Test.isRunningTest()){
            // system.scheduleBatch(new FeeOrderIOCreateBatch(), 'FeeOrderIOCreateBatch', 5);
        }
    }

    /**
     * Create Media Plan Detail For Fee Campaign
     */
    public static List<MediaPlanDetail__c> newMediaPlanDetailForFee(List<MediaPlan__c> tempMediaPlanList){
        List<MediaPlan__c> mediaPlanList = new List<MediaPlan__c>();
        Set<String> feeSet = new Set<String>(System.label.FeeMediaType.split(','));
        for(MediaPlan__c plan : tempMediaPlanList){
            if (feeSet.contains(plan.NewMediaType__c)){
                mediaPlanList.add(plan);
            }
        }

        List<MediaPlanDetail__c> newMediaPlanDetailList = new List<MediaPlanDetail__c>();
        MediaPlanDetail__c planDetail;
        if (mediaPlanList.size() > 0){
            for (MediaPlan__c plan : mediaPlanList){
                Date planStartDate = plan.StartDate__c;
                Date planEndDate = plan.EndDate__c;
                Integer monthDiff = planStartDate.monthsBetween(planEndDate);
                Integer dayDiff = planStartDate.daysBetween(planEndDate) + 1;
                Decimal sumPlanCost = 0;

                Decimal oneDayAmount = 0;
                oneDayAmount = (plan.AgencyCommission__c/dayDiff).round(System.RoundingMode.HALF_EVEN);
                
                Integer sortNumber = 1;
                for(Integer m = 0; m < monthDiff + 1; m++ ){
                    Date currentDate = planStartDate.addMonths(m);
                    planDetail = new MediaPlanDetail__c();
                    planDetail.MediaPlan__c = plan.Id;
                    planDetail.BookingYear__c = currentDate.year();
                    planDetail.BookingMonth__c = currentDate.Month();
                    planDetail.BillingYear__c = planDetail.BookingYear__c;
                    planDetail.BillingMonth__c = planDetail.BookingMonth__c;
                    planDetail.Media__c = plan.Media__c;
                    planDetail.Vendor__c = plan.Vendor__c;
                    planDetail.MediaVendorMapping__c = plan.MediaVendorMapping__c;
                    planDetail.Media_Type__c = plan.MediaType__c;
                    planDetail.Campaign__c = plan.Campaign__c;
                    planDetail.Agency__c = plan.Agency__c;
                    planDetail.OwnerId = plan.CreatedById;

                    Integer bookingMonth = Integer.valueOf(planDetail.BookingMonth__c);
                    Integer BookingYear = Integer.valueOf(planDetail.BookingYear__c);
                    // // Start Date
                    // if (currentDate.month() == bookingMonth && planEndDate.year() == BookingYear){
                    //     Integer numberOfDays = Date.daysInMonth(currentDate.year(), bookingMonth);
                    //     Date firstDayOfMonth = Date.newInstance(currentDate.year(), bookingMonth, 1);
                    //     planDetail.Start_Date__c = planStartDate;
                    // }else if(currentDate.month() != bookingMonth){
                    //     Integer numberOfDays = Date.daysInMonth(currentDate.year(), bookingMonth);
                    //     Date firstDayOfMonth = Date.newInstance(currentDate.year(), bookingMonth, 1);
                    //     planDetail.Start_Date__c = firstDayOfMonth;
                    // }
                    // // End Date
                    // if (planEndDate.month() == bookingMonth && planEndDate.year() == BookingYear){
                    //     Integer numberOfDays = Date.daysInMonth(currentDate.year(), bookingMonth);
                    //     Date lastDayOfMonth = Date.newInstance(currentDate.year(), bookingMonth, numberOfDays);
                    //     planDetail.End_Date__c = lastDayOfMonth;
                    // }else if(planEndDate.month() != bookingMonth){
                    //     Integer numberOfDays = Date.daysInMonth(currentDate.year(), bookingMonth);
                    //     Date lastDayOfMonth = Date.newInstance(currentDate.year(), bookingMonth, numberOfDays);
                    //     planDetail.End_Date__c = lastDayOfMonth;
                    // }
                    // Start Date
                    if (currentDate.month() == planStartDate.month() && currentDate.year() == planStartDate.year()) {
                        planDetail.Start_Date__c = planStartDate; // 시작 달의 경우, planStartDate를 사용
                    } else {
                        planDetail.Start_Date__c = Date.newInstance(bookingYear, bookingMonth, 1); // 그 외의 경우, 해당 월의 첫날
                    }

                    // End Date
                    if (currentDate.month() == planEndDate.month() && currentDate.year() == planEndDate.year()) {
                        planDetail.End_Date__c = planEndDate; // 종료 달의 경우, planEndDate를 사용
                    } else {
                        Integer numberOfDays = Date.daysInMonth(bookingYear, bookingMonth);
                        planDetail.End_Date__c = Date.newInstance(bookingYear, bookingMonth, numberOfDays); // 그 외의 경우, 해당 월의 마지막 날
                    }
                    
                    // 일할 계산
                    Decimal tempPlanCost = 0;
                    if (currentDate.month() == planStartDate.month() && currentDate.year() == planStartDate.year()){ // Start Month
                        // Integer numberOfDays = Date.daysInMonth(currentDate.year(), currentDate.Month());
                        // Date lastDayOfMonth = Date.newInstance(currentDate.year(), currentDate.Month(), numberOfDays);
                        // Integer days = planDetail.Start_Date__c.daysBetween(lastDayOfMonth) + 1;
                        // tempPlanCost = days * oneDayAmount;
                        Integer days = planDetail.Start_Date__c.daysBetween(planDetail.End_Date__c) + 1;
                        tempPlanCost = days * oneDayAmount;
                    }
                    else if (currentDate.month() == planEndDate.month() && currentDate.year() == planEndDate.year()){ // End Month
                        // Integer days = planDetail.End_Date__c.day();
                        // tempPlanCost = days * oneDayAmount;
                        Integer days = planDetail.Start_Date__c.daysBetween(planDetail.End_Date__c) + 1;
                        tempPlanCost = days * oneDayAmount;
                    }else{
                        // Date newDate = currentDate.addMonths(m);
                        // Integer numberOfDays = Date.daysInMonth(newDate.year(), newDate.month());
                        // tempPlanCost = numberOfDays * oneDayAmount;
                        Integer numberOfDays = Date.daysInMonth(currentDate.year(), currentDate.month());
                        tempPlanCost = numberOfDays * oneDayAmount;
                    }

                    // planDetail.AgencyCommission__c = currentDate.addMonths(m).Month() == currentDate.Month() ? (plan.AgencyCommission__c-sumPlanCost) : tempPlanCost;
                    planDetail.AgencyCommission__c = (currentDate.month() == planEndDate.month() && currentDate.year() == planEndDate.year()) 
                        ? (plan.AgencyCommission__c - sumPlanCost) 
                        : tempPlanCost;
                    sumPlanCost += tempPlanCost;
                    planDetail.ActualCost__c = 0;
                    planDetail.SortNumber__c = sortNumber;
                    newMediaPlanDetailList.add(planDetail);
                    sortNumber++;
                }
            }
        }
        INSERT newMediaPlanDetailList;

        // Update Media Plan ExistsPlanDetail__c
        FeeOrderIOCreateBatch.updateMediaPlan(newMediaPlanDetailList);

        List<MediaPlanDetail__c> returnMediaPlanDetailList = [
            SELECT  Id, BookingMonth__c, Vendor__c, MediaPlan__r.Estimate__c, Agency__c, AgencyCommission__c, SortNumber__c,
                    MediaPlan__c, MediaPlan__r.Client__c, Order__c, ActualCost__c, MediaType__c, Media_Type__c, OwnerId, 
                    Campaign__c, Start_Date__c, End_Date__c, Description__c, Campaign__r.Product__c, Campaign__r.RecordType.Name,
                    Vendor__r.Name, Vendor__r.IsSkipBuying__c, MediaPlan__r.NewMediaType__c, MediaPlan__r.NewMediaTypeId__c, MediaVendorMapping__c,MediaVendorMapping__r.IsSkipBuying__c
            FROM MediaPlanDetail__c
            WHERE Id IN :newMediaPlanDetailList];

        return returnMediaPlanDetailList;
    }

    public static void updateMediaPlan(List<MediaPlanDetail__c> insertedPlanDetailList){
        Set<String> mediaPlanIdSet = new Set<String>();
        List<MediaPlan__c> updateMediaPlanList = new List<MediaPlan__c>();

        List<MediaPlanDetail__c> tempList = [SELECT MediaPlan__c FROM MediaPlanDetail__c WHERE Id IN :insertedPlanDetailList];
        for(MediaPlanDetail__c detail : tempList){
            if(!mediaPlanIdSet.contains(detail.MediaPlan__c)){
                mediaPlanIdSet.add(detail.MediaPlan__c);
            }
        }
        System.debug('>> update target media plan List : ' + mediaPlanIdSet);

        List<MediaPlan__c> mpList = [SELECT id, ExistsPlanDetail__c, (SELECT id FROM mediaplandetail__r) FROM MediaPlan__c WHERE Id IN :mediaPlanIdSet Limit 100];
        system.debug(mpList[0]);

        for(MediaPlan__c mp : mpList){
            if(!mp.ExistsPlanDetail__c && mp.mediaplandetail__r.size() > 0){
                mp.ExistsPlanDetail__c = true;
                updateMediaPlanList.add(mp);
            }
        }
        update updateMediaPlanList;
        System.debug('>> updated target media plan List : ' + updateMediaPlanList);
    }
}