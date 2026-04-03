/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 12-04-2024
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   10-28-2024   geonsang.park@sobetec.com   Initial Version
**/
public class OrderRequestSendEmailBatch implements Database.Batchable<sObject>{
    List<BillingCreationLog__c> errorList;
    public OrderRequestSendEmailBatch() {
        errorList = new List<BillingCreationLog__c>();
    }
    public Database.QueryLocator start(Database.BatchableContext BC){
        String query = 'SELECT \n';
        query += 'Id, invisible__c,	IsSendEmail__c, MediaPlanDetail__c, MediaPlanDetail__r.OwnerId, EmailComments__c, Buyerincharge__c, SendNotificationsIds__c \n';
        query += 'FROM \n';
        query += 'Order__c \n';
        query += 'WHERE \n';
        query += 'invisible__c = false AND IsSendEmail__c = true LIMIT 10';
        System.debug('query ::: ' + query);
        return Database.getQueryLocator(query);
    }

    public void execute(Database.BatchableContext BC, List<Order__c> scope){
        system.debug('scope.size :: ' + scope.size());
        System.debug('scope ::: ' + JSON.serialize(scope));
        System.debug('scope ::: ' + scope);
        List<User> userList = [SELECT Id, Name, Email FROM User];
        Map<String, User> userMap = new Map<String, User>();
        for(User user : userList){
            userMap.put(user.Id, user);
        }
        if(scope.size() > 0) {
           for(Order__c order : scope) {
            List<String> notiIds = new List<String>();
            String checkIds = order.SendNotificationsIds__c;
            if(order.SendNotificationsIds__c != null && !checkIds.contains('null')){
                notiIds = order.SendNotificationsIds__c.split(',');
            }
            System.debug('notiIds ::: ' + notiIds);
            String buyerEmail = '';
            for(String notiId : notiIds){
                buyerEmail += userMap.get(notiId).Email + ',';
            }
            buyerEmail = buyerEmail.removeEnd(',');
            System.debug('buyerEmail ::: ' + buyerEmail);
            NotificationManager.sendEmail(buyerEmail, 'Order Request', order.Id, 'Order', order.EmailComments__c);
            NotificationManager.sendNotification(notiIds, 'Order_To_Buyer', order.Id, 'Order', order.EmailComments__c);
            order.IsSendEmail__c = false;
            System.debug('order ::; ' + order);
           }
           update scope;
        }
    }

    public void finish(Database.BatchableContext BC){
        if(errorList.size() > 0) {
            insert errorList;
        }    
        if (!Test.isRunningTest()) {
            system.scheduleBatch(new OrderRequestSendEmailBatch(), 'OrderRequestSendEmailBatch', 1);
        }
    }

}