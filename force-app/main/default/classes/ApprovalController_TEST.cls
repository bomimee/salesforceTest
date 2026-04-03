@isTest
public with sharing class ApprovalController_TEST {
    static User plannerUser;
    static {
        plannerUser = UTIL_TestDataFactory.createTestUser('System Administrator');
        plannerUser.ManagerId = UserInfo.getUserId();
        insert plannerUser;
    }
    @TestSetup
    static void makeData(){
        // User planner = UTIL_TestDataFactory.createTestUser('Planner Profile');
        // planner.ManagerId = UserInfo.getUserId();
        // insert planner;
        // plannerUser = planner;
        
    }
    @IsTest
    static void unitTest(){
        Test.startTest();
        Agency__c agency = UTIL_TestDataFactory.createAgency();
        agency.OwnerId = plannerUser.Id;
        insert agency;
        Client__c client = UTIL_TestDataFactory.createClient(agency.Id);
        client.OwnerId = plannerUser.Id;
        insert client;
        Product__c productCustom = UTIL_TestDataFactory.createProduct(client.Id);
        //productCustom.OwnerId = plannerUser.Id;
        insert productCustom;
        Currency__c CurrencyCustom = UTIL_TestDataFactory.createCurrency();
        CurrencyCustom.OwnerId = plannerUser.Id;
        insert CurrencyCustom;
        Media__c media = UTIL_TestDataFactory.createMedia('Outdoor');
        media.OwnerId = plannerUser.Id;
        insert media;
        Media__c media2 = UTIL_TestDataFactory.createMedia('Fee (unrelated to media type)');
        media2.OwnerId = plannerUser.Id;
        insert media2;
        Vendor__c vendor = UTIL_TestDataFactory.createVendor(false);
        vendor.OwnerId = plannerUser.Id;
        insert vendor;
        MediaVendorMapping__c mapping = UTIL_TestDataFactory.createMediaVendorMapping(media.Id, vendor.Id);
        mapping.OwnerId = plannerUser.Id;
        insert mapping;
        Campaign__c campaign = UTIL_TestDataFactory.createCampaign('Campaign', client.Id, productCustom.Id, CurrencyCustom.Id);
        campaign.OwnerId = plannerUser.Id;
        insert campaign;
        MediaPlan__c mediaPlan = UTIL_TestDataFactory.createMediaPlan('Outdoor', campaign.Id, client.Id, productCustom.Id, media.Id, mapping.Id);
        mediaPlan.OwnerId = plannerUser.Id;
        mediaPlan.MC__c = 1000;
        mediaPlan.AC__c = 1000;
        mediaPlan.MediaNet__c = 1000;
        mediaPlan.AgencyCommission__c = 100;
        insert mediaPlan;
        MediaPlan__c mediaPlan2 = UTIL_TestDataFactory.createMediaPlan('Outdoor', campaign.Id, client.Id, productCustom.Id, media.Id, mapping.Id);
        mediaPlan2.OwnerId = plannerUser.Id;
        insert mediaPlan2;

        Map<String,Object> dmlfield = new Map<String,Object>();
        dmlfield.put('Name','MdPlan');
        dmlfield.put('DeveloperName', (String)mediaPlan.Id);
        dmlfield.put('Type', (String)'Queue');
        UpdateStatusWithoutSharingClass.dmlInsert('Group',dmlfield);  
        Estimate__c estimate = UTIL_TestDataFactory.createEstimate(campaign.Id);
        //estimate.OwnerId = plannerUser.Id;
        insert estimate;
        Estimate__c estimateWithPlans = UTIL_TestDataFactory.createEstimateWithPlans(campaign.Id, new List<Mediaplan__c>{mediaPlan});
        //estimateWithPlans.OwnerId = plannerUser.Id;
        //insert estimateWithPlans;
        Order__c orderCustom = UTIL_TestDataFactory.createOrder(UserInfo.getUserId(), estimateWithPlans.Id);
        orderCustom.OwnerId = plannerUser.Id;
        insert orderCustom;
        MediaPlanDetail__c mediaPlanDetail = UTIL_TestDataFactory.createMediaPlanDetail(mediaPlan.Id, orderCustom.Id, media.Id, vendor.Id, 'TV', campaign.Id, 'MINDSHARE');
        mediaPlanDetail.OwnerId = plannerUser.Id;
        insert mediaPlanDetail;
        IO__c io = UTIL_TestDataFactory.createIO(client.Id, orderCustom.Id, productCustom.Id, vendor.Id, mediaPlanDetail.Id, campaign.Id);
        io.OwnerId = plannerUser.Id;
        insert io;
        Order__c orderUpdate = UTIL_TestDataFactory.createOrderWithMediaPlanDetailAndIO(orderCustom.Id, mediaPlanDetail.Id, io.Id);
        orderUpdate.OwnerId = plannerUser.Id;
        update orderUpdate;
        MediaPlanDetail__c mediaPlanDetailUpdate = UTIL_TestDataFactory.createMediaPlanDetailWithIO(mediaPlanDetail.Id, io.Id);
        mediaPlanDetailUpdate.OwnerId = plannerUser.Id;
        update mediaPlanDetailUpdate;
        Billing__c billingForSystem = UTIL_TestDataFactory.createBillingForSystem();
        billingForSystem.OwnerId = plannerUser.Id;
        insert billingForSystem;
        Billing__c BillingForSystemBilling = UTIL_TestDataFactory.createBillingForSystemBilling();
        BillingForSystemBilling.OwnerId = plannerUser.Id;
        insert BillingForSystemBilling;
        BillingDetail__c billingDetail = UTIL_TestDataFactory.createBillingDetail(billingForSystem.Id, mediaplan.Id, io.Id, mediaPlanDetail.Id, 'MINDSHARE');
        //billingDetail.OwnerId = plannerUser.Id;
        insert billingDetail;
        Billing__c actualBilling = UTIL_TestDataFactory.createBilling(campaign.Id, client.Id, 10);
        //billingDetail.OwnerId = plannerUser.Id;
        insert actualBilling;
        System.debug(plannerUser + ' :: plannerUser');
        
        //  Approval Process 시작 요청
        Approval.ProcessSubmitRequest req = new Approval.ProcessSubmitRequest();
        req.setProcessDefinitionNameOrId('OrderRequestReStart');
        req.setObjectId(mediaPlan.Id);
        req.setComments('Submitting for approval');
        req.setNextApproverIds(new List<Id>{UserInfo.getUserId()});
        Approval.ProcessResult result = Approval.process(req);
        List<ProcessInstanceWorkitem> workItem = [
            SELECT Id, ProcessInstanceId, OriginalActorId, ActorId, ElapsedTimeInDays, 
            ElapsedTimeInHours, ElapsedTimeInMinutes, 
            CreatedDate, CreatedById, SystemModstamp 
            FROM ProcessInstanceWorkitem 
            WHERE ProcessInstanceId = :result.getInstanceId()
        ];
        System.debug(workItem +' :: workItem');
        ApprovalController.getStepId(workItem[0].Id);
        Approval.ProcessWorkitemRequest workitemReq = new Approval.ProcessWorkitemRequest();
        workitemReq.setComments('Approving in test');
        workitemReq.setAction('Approve');
        workitemReq.setWorkitemId(workItem[0].Id);
        Approval.ProcessResult workitemResult = Approval.process(workitemReq);
        
        //  Approval Process 시작 요청
        Approval.ProcessSubmitRequest req2 = new Approval.ProcessSubmitRequest();
        req2.setProcessDefinitionNameOrId('OrderRequestReStart2');
        req2.setObjectId(mediaPlan.Id);
        req2.setComments('Submitting for approval');
        req2.setNextApproverIds(new List<Id>{UserInfo.getUserId()});
        Approval.ProcessResult result2 = Approval.process(req2);
        List<ProcessInstanceWorkitem> workItem2 = [
            SELECT Id, ProcessInstanceId, OriginalActorId, ActorId, ElapsedTimeInDays, 
            ElapsedTimeInHours, ElapsedTimeInMinutes, 
            CreatedDate, CreatedById, SystemModstamp 
            FROM ProcessInstanceWorkitem 
            WHERE ProcessInstanceId = :result2.getInstanceId()
        ];
        System.debug(workItem2 +' :: workItem');
        Approval.ProcessWorkitemRequest workitemReq2 = new Approval.ProcessWorkitemRequest();
        workitemReq2.setComments('Approving in test');
        workitemReq2.setAction('Approve');
        workitemReq2.setWorkitemId(workItem2[0].Id);
        Approval.ProcessResult workitemResult2 = Approval.process(workitemReq2);

        
        
        System.runAs(plannerUser) {
            try {
                System.debug(actualBilling.Id + ' :: actualBilling.Id');
                System.debug(mediaPlan.Id + ' :: actualBilling.Id');
                ApprovalController.approval(estimateWithPlans.Id, 'comments', UserInfo.getUserId());
                ApprovalController.getApprovalHistoryInfos(actualBilling.Id);
                ApprovalController.confirmInit('Buyera',mediaPlan.Id);
                List<ApprovalController.Approver> approvalList = ApprovalController.getApproverList('Buyera',mediaPlan.Id);
                ApprovalController.submitForManagerApproval('comments',mediaPlan.Id,new List<String>{'test@test.com'});
                ApprovalController.groupInsert(mediaPlan2.Id);   
                ApprovalController.groupMemberInsert(mediaPlan.Id);  
                ProcessInstanceStep step = [SELECT Id, ProcessInstanceId,ProcessInstance.TargetObjectId,StepStatus,ProcessInstance.ProcessDefinition.DeveloperName
                                                            FROM ProcessInstanceStep LIMIT 1];
                
                ApprovalController.getUrl(step.Id);
                ApprovalController.getWorkItemCheck(mediaPlan.Id);
                try {
                    ProcessInstanceWorkitem work= [SELECT Id,ProcessInstanceId,ProcessInstance.TargetObjectId,ProcessInstance.ProcessDefinition.DeveloperName
                                                            FROM ProcessInstanceWorkitem  LIMIT 1];
                    ApprovalController.setComments(work.Id);
                    
                    ApprovalController.setComments(step.Id);
                } catch (Exception e) {
                    
                } 
                ApprovalController.emailByApproval('Approve',mediaPlan.Id,'comment');   
            } catch (Exception e) {
                
            } 
            try {
                ApprovalController.submitForManagerApproval('comments',UserInfo.getUserId(),new List<String>{'test@test.com'});
            } catch (Exception e) {
                
            } 
            try {
                ApprovalController.groupInsert(UserInfo.getUserId());   
            } catch (Exception e) {
                
            } 

            try {
                ApprovalController.groupMemberInsert(UserInfo.getUserId());
            } catch (Exception e) {
                
            } 
            try {
                ApprovalController.getUrl('tdociahiwoqeuioasudoiasdkljlkzs');
            } catch (Exception e) {
                
            }

            // } catch (Exception e) {
            //     System.debug(e.getMessage() + ' ;; get meesage');
            //     System.debug(e.getStackTraceString() + ' ;; get getStackTraceString');
            // } 
           
        }
        Test.stopTest();
        
    }
}