/**
 * @description       : 
 * @author            : JangJunHee
 * @group             : 
 * @last modified on  : 12-30-2025
 * @last modified by  : JangJunHee
**/
global with sharing class CustomerSendEmailBatchCheckSchedule implements Schedulable{
    global void execute(SchedulableContext SC){ 
        List<CronTrigger> hasScheduleList = [
            SELECT Id
            FROM CronTrigger
            WHERE CronJobDetail.Name = 'CustomerSendEmailBatch'
        ];
        if (hasScheduleList.size() == 0)  System.scheduleBatch(new CustomerSendEmailBatch(), 'CustomerSendEmailBatch', 1);    
    }
}