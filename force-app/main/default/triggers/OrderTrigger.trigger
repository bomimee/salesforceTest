/**
 * @description       : 
 * @author            : yuhyun.park@sobetec.com
 * @group             : 
 * @last modified on  : 06-16-2023
 * @last modified by  : yuhyun.park@sobetec.com
**/
trigger OrderTrigger on Order__c (before insert, before update, before delete, after insert, after update, after delete, after undelete) {
    TriggerManager.prepare()
    .bind(new OrderTriggerHandler())
    .execute(); 
}