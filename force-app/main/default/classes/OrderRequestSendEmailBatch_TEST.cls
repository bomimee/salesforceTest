/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 10-31-2024
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   10-31-2024   geonsang.park@sobetec.com   Initial Version
**/
@isTest
public with sharing class OrderRequestSendEmailBatch_TEST {
    @TestSetup
    static void makeData(){
        UTIL_TestDataFactory.setData();
    }

    @isTest
    static void moduleTest(){
        List<Order__c> orderList = [SELECT Id, invisible__c,	IsSendEmail__c, MediaPlanDetail__c, MediaPlanDetail__r.OwnerId, EmailComments__c, Buyerincharge__c, SendNotificationsIds__c
                                    FROM Order__c];
        
        System.debug('orderList ::: ' + orderList);

        List<Order__c> newOrderList = new List<Order__c>();
        for(Order__c order : orderList){
            order.IsSendEmail__c = true;            
            newOrderList.add(order);
        }
        update newOrderList;

        Test.startTest();
        
        OrderRequestSendEmailBatch batch = new OrderRequestSendEmailBatch();
        Database.BatchableContext BC;
        batch.start(BC);

        batch.execute(BC, newOrderList);
        batch.finish(BC);
        Test.stopTest();
    }
}