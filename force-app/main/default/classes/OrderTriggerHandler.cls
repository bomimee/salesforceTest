public with sharing class OrderTriggerHandler extends TriggerHandler{

    public OrderTriggerHandler() {

    }
    
    public override void onBeforeInsert(List<sObject> news){
        
        if(isExecuting){
            List<Order__c> orderList = (List<Order__c>) news;
            Set<String> mpdIds = new Set<String>();
            for(Order__c order : orderList){
                mpdIds.add(order.MediaPlanDetail__c);
            }
            
            List<MediaPlanDetail__c> mpdList = [SELECT Id, Vendor__r.Name, MediaPlan__r.Agency__c, MediaPlan__r.Team__c, MediaPlan__r.ClientName__c, Campaign__r.Name FROM MediaPlanDetail__c WHERE Id IN: mpdIds];
            
            Map<String, MediaPlanDetail__c> mpdMap = new Map<String, MediaPlanDetail__c>();
            for(MediaPlanDetail__c mpd : mpdList){
                mpdMap.put(mpd.Id, mpd);
            }
            
            for(Order__c order : orderList){
                if(order.MediaPlanDetail__c != null){
                    MediaPlanDetail__c mpd = mpdMap.get(order.MediaPlanDetail__c);
                    order.Agency__c = mpd.MediaPlan__r.Agency__c;
                    order.Team__c = mpd.MediaPlan__r.Team__c;
                    order.ClientName__c = mpd.MediaPlan__r.ClientName__c;
                    order.Search_Field_Vendor__c = mpd.Vendor__r.Name;

                    // 2024-01-08
                    order.Search_Field_Campaign__c = mpd.Campaign__r.Name;
                }
            }
        }
    }
    
    
    // public override void onAfterInsert(List<sObject> news){
    //     if(isExecuting){
    //         List<Order__c> orderList = (List<Order__c>) news;
    //         // CustomNotificationType notificationType = [SELECT Id, DeveloperName 
    //         //                                             FROM CustomNotificationType 
    //         //                                             WHERE DeveloperName='Order_To_Buyer'];
    //         // Set<String> ordIds = new Set<String>();
    //         // for(Order__c ord : orderList) {

    //         // }
    //         // for(Order__c ord : orderList) {
    //         //     MediaPlan__c mp = [SELECT ]
                
    //         //     // Create a new custom notification
    //         //     Messaging.CustomNotification notification = new Messaging.CustomNotification();
                
    //         //     // Set the contents for the notification
    //         //     notification.setTitle('Order Request');
    //         //     notification.setBody('Please check the Order and do processing IO.');
                
    //         //     // Set the notification type and target
    //         //     notification.setNotificationTypeId(notificationType.Id);
    //         //     notification.setTargetId(ord.Id);
    //         //     Set<String> recipientsIds = new Set<String>();
    //         //     recipientsIds.add(ord.Buyerincharge__c);
    //         //     // Actually send the notification
    //         //     try {
    //         //         notification.send(recipientsIds);
    //         //     }
    //         //     catch (Exception e) {
    //         //         System.debug('Problem sending notification: ' + e.getMessage());
    //         //     }
    //         // }
            
    //     }
    // }
}