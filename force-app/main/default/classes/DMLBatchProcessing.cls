public without sharing class DMLBatchProcessing implements Database.Batchable<sObject> {
    private ApexErrorLogger logger {
        get {
            if(logger == null) logger = new ApexErrorLogger();
            return logger;
        }
        set;
    }
    public Enum DMLTYPE{
        ADD, DEL, MODIFY
    }
    public DMLTYPE type; //INSERT, DELETE, UPDATE
    public List<sObject> objectList;
    public String permissionSetName;
    public DMLBatchProcessing() {}
    public DMLBatchProcessing(List<sObject> objectList, DMLTYPE dmlType,String permissionSetName) {
        this.objectList         = objectList;
        this.type               = dmlType;
        this.permissionSetName = permissionSetName;
    }
    
    
    /*
    * @ Method : start
    * @ Description : 배치 시작
    */
    public Iterable<sObject> start(Database.BatchableContext context){
        try {
            if(permissionSetName !=null) permissionSet(DMLTYPE.ADD);
        } catch (Exception e) {
            system.debug(e.getMessage());
            system.debug(e.getStackTraceString());
            String log = ' Exception : ' + e.getStackTraceString() + '\n'
                    + ' Message : ' + e.getMessage();
            logger.addLog(context.getJobId() , 'DMLBatchProcessing', 'execute', 'BatchApex', log);
            logger.insertLog();
        }
        System.debug(this.permissionSetName + ' :: this.permissionSetName');
        System.debug(this.type  + ' :: this.type ');
        System.debug(objectList + ' ::: objectList');
        return this.objectList;
    }

    /*
    * @ Method : execute
    * @ Description : 배치 실행
    */
    public void execute(Database.BatchableContext context, List<sObject> scope) {
        try {
            switch on type {
                when  ADD {
                    insert objectList;
                }
                when  DEL {
                    delete objectList;
                }
                when  MODIFY {
                    update objectList;
                }
            }
        } catch (Exception e) {
            system.debug(e.getMessage());
            system.debug(e.getStackTraceString());
            String log = ' Exception : ' + e.getStackTraceString() + '\n'
                    + ' Message : ' + e.getMessage();
            logger.addLog(context.getJobId() , 'DMLBatchProcessing', 'execute', 'BatchApex', log);
            logger.insertLog();
        }
        
    }

    /*
    * @ Method : finish
    * @ Description : 배치 종료
    */
    public void finish(Database.BatchableContext context){
        try {
            if(permissionSetName !=null) permissionSet(DMLTYPE.DEL);    
        } catch (Exception e) {
            system.debug(e.getMessage());
            system.debug(e.getStackTraceString());
            String log = ' Exception : ' + e.getStackTraceString() + '\n'
                    + ' Message : ' + e.getMessage();
            logger.addLog(context.getJobId() , 'DMLBatchProcessing', 'execute', 'BatchApex', log);
            logger.insertLog();
        } 
        
    }

    private void permissionSet(DMLTYPE dmlType) {
        List<PermissionSetAssignment> existing = [
            SELECT Id FROM PermissionSetAssignment 
            WHERE AssigneeId = :UserInfo.getUserId() AND PermissionSet.Name = :this.permissionSetName
        ];
        List<PermissionSet> permissionSet =  [SELECT Id, Name FROM PermissionSet WHERE Name =:this.permissionSetName];
        if(permissionSet.size() > 0) {
            PermissionSetAssignment psa = new PermissionSetAssignment();
            psa.AssigneeId = UserInfo.getUserId();
            psa.PermissionSetId = permissionSet[0].Id;
            switch on dmlType {
                when  ADD {
                    if(existing.size() == 0) insert psa;
                }
                when  DEL {
                    delete existing;
                }
                // when  MODIFY {
                //     update existing;
                // }
            }
        }
        
    }

}