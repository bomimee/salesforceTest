public with sharing class ApexErrorLogger {
    private List<ApexExceptionLog__c> logList {
        get {
            if(logList == null) logList = new List<ApexExceptionLog__c>();
            return logList;
        }
        set;
    }
    
    public ApexErrorLogger() {}
    /*
    * @ Method : addLog
    * @ Description : logList에 로그 정보 담기
    */
    public void addLog(String jobId,String apexClass, String methodName, String jobType, String log) {
        logList.add(new ApexExceptionLog__c(
            JobId__c = jobId,
            ApexClass__c = apexClass,
            methodName__c = methodName,
            JobType__c = jobType,
            Log__c = log
        ));
    }

    /*
    * @ Method : insertLog
    * @ Description : 로그 생성
    */
    public void insertLog() {
        if(logList.size() > 0) {
            insert logList;
            logList.clear();
        }
    }

    /*
    * @ Method : size
    * @ Description : 로그 사이즈 반환
    */
    public Integer size() {
        return logList.size();
    }
    
    /*
    * @ Method : logAsync
    * @ Description : 로그 생성
    */
    @future
    public static void logAsync(String jobId, String apexClass, String methodName, String jobType, String log) {
        ApexErrorLogger logger = new ApexErrorLogger();
        logger.addLog(jobId, apexClass, methodName, jobType, log);
        logger.insertLog();
    }

    public AuraHandledException setMessageException(string message) {
        AuraHandledException e = new AuraHandledException(message);
        e.setMessage(message);
        return e;
    }
}