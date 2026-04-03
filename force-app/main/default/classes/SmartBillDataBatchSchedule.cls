/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 04-02-2024
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   03-22-2024   geonsang.park@sobetec.com   Initial Version
**/
global class SmartBillDataBatchSchedule implements Schedulable{
    // System.schedule('SmartBillDataBatch AR/AP', '0 30 * * * ?', new SmartBillDataBatchSchedule());
    global void execute(SchedulableContext SC){ 
        Database.executeBatch(new SmartBillDataBatch(), 500);
        Database.executeBatch(new SmartBillDataBRKBatch(), 500);
        Database.executeBatch(new SmartBillDataAPBatch(), 500);
    }
}