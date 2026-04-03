public without sharing class GroupDMLQueueable implements Queueable {
    private ApexErrorLogger logger {
        get {
            if(logger == null) logger = new ApexErrorLogger();
            return logger;
        }
        set;
    }
    String recordId;
    String processDefinitionNameOrId;
    List<String> emailList;
    String approvalGroupId;
    set<String> userIds;
    String dmlType;
    Boolean isNextQueued = false;
    public GroupDMLQueueable() {}

    public GroupDMLQueueable(String recordId, String approvalGroupId, List<String> emailList, String processDefinitionNameOrId, set<String> userIds, String dmlType,Boolean isNextQueued) {
        this.recordId = recordId;
        this.approvalGroupId = approvalGroupId;
        this.emailList = emailList;
        this.processDefinitionNameOrId = processDefinitionNameOrId;
        this.userIds = userIds;
        this.dmlType = dmlType;
        this.isNextQueued = isNextQueued;
        //recordId,comments,groupId,emailList,'OrderRequestReStart2',userIds,'insert'
    }

    public GroupDMLQueueable(String recordId,String approvalGroupId, set<String> userIds, String dmlType) {
        this.recordId = recordId;
        this.approvalGroupId = approvalGroupId;
        this.userIds = userIds;
        this.dmlType = dmlType;
    }

    public void execute(QueueableContext qc){
         try {
            switch on dmlType {
                when 'insert' {
                    List<GroupMember> groupMember = new List<GroupMember>();
                    System.debug(userIds + ' :: userIds');
                    for(String us: userIds) {
                        groupMember.add(new GroupMember(
                            GroupId = approvalGroupId,
                            UserOrGroupId = us
                        ));
                    }
                    if(groupMember.size() > 0) insert groupMember;
                }
                when 'update' {
                    System.debug('Update Group Member');
                }
                when 'delete' {
                    List<GroupMember> clearGroupMember = [SELECT Id FROM GroupMember WHERE GroupId=:approvalGroupId];
                    delete clearGroupMember;
                }
            }
            if(isNextQueued) {
                System.enqueueJob(new SubmitApprovalQueueable(recordId, approvalGroupId, emailList, processDefinitionNameOrId, userIds));
            }
        } catch (Exception e) {
            system.debug(e.getMessage());
            system.debug(e.getStackTraceString());
            //Database.rollback(savepoint);
            String log = ' Exception : ' + e.getStackTraceString() + '\n'
                    + ' Message : ' + e.getMessage();
            logger.addLog(qc.getJobId() , 'SubmitApprovalQueueable', 'execute', 'Queueable', log);
            logger.insertLog();
        } 
        
    }
}