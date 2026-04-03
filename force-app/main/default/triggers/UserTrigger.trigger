/**
 * @description       : 
 * @author            : 
 * @last modified on  : 2024-09-06
 * @last modified by  : chungwoo.lee@sobetec.com
**/
trigger UserTrigger on User (after insert, before update, after update) {
    TriggerManager.prepare()
    .bind(new UserTriggerHandler())
    .execute(); 
}