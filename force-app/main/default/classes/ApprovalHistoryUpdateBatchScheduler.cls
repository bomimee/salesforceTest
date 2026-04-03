public class ApprovalHistoryUpdateBatchScheduler implements Schedulable {

    private Integer batchSize;
    private Map<String, ApprovalHistory__c> historyMap;

    public ApprovalHistoryUpdateBatchScheduler(
        Integer batchSize,
        Map<String, ApprovalHistory__c> historyMap
    ){
        this.batchSize = batchSize;
        this.historyMap = historyMap;
    }

    public void execute(SchedulableContext sc) {

        if(historyMap == null || historyMap.isEmpty()){
            System.debug('No history data to process.');
            return;
        }

        Database.executeBatch(
            new ApprovalHistoryUpdateBatch(sc.getTriggerId(), historyMap),
            batchSize
        );
    }

    /**
     * seconds 후 실행
     */
    public static String scheduleAfterSeconds(
        Integer seconds,
        Integer batchSize,
        Map<String, ApprovalHistory__c> historyMap
    ){

        // 현재 시간 + seconds
        Datetime runTime = System.now().addSeconds(seconds);

        String cron =
            runTime.second() + ' ' +
            runTime.minute() + ' ' +
            runTime.hour()   + ' ' +
            runTime.day()    + ' ' +
            runTime.month()  + ' ? ' +
            runTime.year();

        String jobName =
            'ApprovalHistoryUpdate_' +
            String.valueOf(Datetime.now().getTime());

        System.schedule(
            jobName,
            cron,
            new ApprovalHistoryUpdateBatchScheduler(batchSize, historyMap)
        );

        return jobName;
    }
}