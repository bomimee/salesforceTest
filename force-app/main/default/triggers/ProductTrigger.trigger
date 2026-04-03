/**
 * @description       : 
 * @author            : yuhyun.park@sobetec.com
 * @group             : 
 * @last modified on  : 05-19-2023
 * @last modified by  : yuhyun.park@sobetec.com
**/
trigger ProductTrigger on Product__c (before insert, before update, before delete, after insert, after update, after delete, after undelete) {
    /*TriggerManager.prepare()
    .bind(new ProductTriggerHandler())
    .execute();*/
}