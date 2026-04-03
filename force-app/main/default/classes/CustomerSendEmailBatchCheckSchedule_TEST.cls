/**
 * @description       : 
 * @author            : JangJunHee
 * @group             : 
 * @last modified on  : 12-30-2025
 * @last modified by  : JangJunHee
**/
@isTest
global with sharing class CustomerSendEmailBatchCheckSchedule_TEST {
    
    @isTest
    global static void executeTest(){
        String cronExp = '0 52 * * * ?';
        String jobName = 'CustomerSendEmailBatch_TEST';

        System.schedule(
            jobName,
            cronExp,
            new CustomerSendEmailBatchCheckSchedule()
        );
    }
}