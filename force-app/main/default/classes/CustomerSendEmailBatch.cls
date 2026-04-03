public class CustomerSendEmailBatch implements Database.Batchable<sObject>{ 
    List<BillingCreationLog__c> errorList;
    public CustomerSendEmailBatch() {
        errorList = new List<BillingCreationLog__c>();
    }
    public Database.QueryLocator start(Database.BatchableContext BC){
        String query = 'SELECT Id, ApprovalType__c, IsSend__c, RecordId__c, SObjectName__c FROM SendEmailLog__c WHERE IsSend__c = false Limit 10';
        return Database.getQueryLocator(query);
    }
    
    public void execute(Database.BatchableContext BC, List<SendEmailLog__c> scope){
        system.debug('scope.size :: ' + scope.size());
        if(scope.size() > 0) {
           for(SendEmailLog__c sel : scope) {
            if(sel.SObjectName__c == 'Estimate__c') {
                UpdateStatusWithoutSharingClass.estimateNotiFromClient(sel.RecordId__c, sel.ApprovalType__c);
            } else if (sel.SObjectName__c == 'IO__c') {
                UpdateStatusWithoutSharingClass.IONotiFromVendor(sel.RecordId__c, sel.ApprovalType__c);
            } else if (sel.SObjectName__c == 'Billing__c') {
                UpdateStatusWithoutSharingClass.BillingNotiFromClient(sel.RecordId__c, sel.ApprovalType__c);
            }
            sel.IsSend__c = true;
           }
           update scope;
        }
    }
    
    public void finish(Database.BatchableContext BC){
        if(errorList.size() > 0) {
            insert errorList;
        }
        if (!Test.isRunningTest()) {
            system.scheduleBatch(new CustomerSendEmailBatch(), 'CustomerSendEmailBatch', 1);
        }
    }
}