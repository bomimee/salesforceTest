/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 01-23-2025
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   04-08-2024   geonsang.park@sobetec.com   Initial Version
**/
public with sharing class BillingTriggerHandler extends TriggerHandler{
    public BillingTriggerHandler() {
    }

    public override void onBeforeInsert(List<sObject> news){
        if (isExecuting) {
            List<Billing__c> billingList = (List<Billing__c>) news;
            Set<String> clientIds = new Set<String>();
            for(Billing__c  billing : billingList) {
                if (billing.BillingClient__c != null){
                    clientIds.add(billing.BillingClient__c);
                }
            }
            // TODO : Client ??
            List<Contact> contactList = [SELECT Id, Client__c, Assign_Role__c
                                        FROM Contact
                                        WHERE Client__c IN :clientIds
                                        AND Assign_Role__c = 'Finance'];
            system.debug(contactList);
            Map<Id, Contact> contactMap = new Map<Id, Contact>();
            for(Contact c : contactList){
                contactMap.put(c.Client__c, c);
            }
            for(Billing__c b : billingList) {
                if (b.BillingClient__c != null){
                    Contact c = contactMap.get(b.BillingClient__c);
                    if (c != null){
                        b.Contact__c = c.Id;
                        system.debug(b);
                    }
                }
            }
        }
    }
    public override void onAfterUpdate(List<sObject> olds, List<sObject> news, Map<Id, sObject> oldMap, Map<Id, sObject> newMap){
        if (isExecuting) {
            List<Billing__c> billingList = (List<Billing__c>) news;
            // List<BillingDetail__c> bdList = [SELECT Id, Name, BillingCanceled__c, Billing__c FROM BillingDetail__c];
            // Map<Id, List<BillingDetail__c>> bdMap = new Map<Id, List<BillingDetail__c>>();
            // List<BillingDetail__c> updateBdList = new List<BillingDetail__c>();
            // for(BillingDetail__c bd : bdList){
            //     if (!bdMap.containsKey(bd.Billing__c)) {
            //         bdMap.put(bd.Billing__c, new List<BillingDetail__c>());
            //     }
            //     bdMap.get(bd.Billing__c).add(bd);
            // }
            for(Billing__c billing : billingList) {
                Billing__c oldBilling 	= (Billing__c)oldMap.get(billing.Id);
                // List<BillingDetail__c> newBdList = bdMap.get(billing.Id);
                if(billing.Status__c != oldBilling.Status__c && billing.Status__c == CommonConstants.BILLING_STATUS_BILLING_ACCEPTED) {
                    UpdateStatusWithoutSharingClass.PlanStatusComplete(billing.Id);
                }

                if(billing.Status__c == CommonConstants.BILLING_STATUS_CREATE_PLAN_REVIEW) {
                    if(billing.Campaign_Type__c == 'Campaign'){
                        if(billing.IsPDFType__c == null){
                            EmailTemplateController.savePreviewPDF(billing.Id, 'Billing_PDF', 'Billing','GC_AC_M');    
                        }else{
                            EmailTemplateController.savePreviewPDF(billing.Id, 'Billing_PDF', 'Billing',billing.IsPDFType__c);        
                        }
                    }else{
                        if(billing.IsPDFType__c == null){
                            EmailTemplateController.savePreviewPDF(billing.Id, 'FeeBilling_PDF', 'Billing','AC_O_M');    
                        }else{
                            EmailTemplateController.savePreviewPDF(billing.Id, 'FeeBilling_PDF', 'Billing',billing.IsPDFType__c);        
                        }
                    }
                }
                if(oldBilling.Status__c == CommonConstants.BILLING_STATUS_ACTUALIZED && billing.Status__c == CommonConstants.BILLING_STATUS_ACTUALIZED){
                    if(oldBilling.BillingMonth__c != billing.BillingMonth__c || oldBilling.BillingYear__c != billing.BillingYear__c){
                        if(oldBilling.BillingYear__c != billing.BillingYear__c){
                            Pattern yearPattern = Pattern.compile('^[0-9]{4}$');
                            Matcher mat = yearPattern.matcher(billing.BillingYear__c);
                            if(!mat.matches()){
                                billing.addError('You can only enter the year.');
                            }
                        }
                            updateBillingMonth(JSON.serialize(billing));
                    }                    
                }
                // if(oldBilling.Status__c == CommonConstants.BILLING_STATUS_REVIEWING_BILL && billing.Status__c == CommonConstants.BILLING_STATUS_ACTUALIZED){
                //     if(billing.IsCanceled__c){                        
                //         updateBillingDetail(JSON.serialize(bdMap),billing.Id);
                //     }
                // }
            }


            // User u = [SELECT Id, Profile.Name FROM User WHERE Id =: UserInfo.getUserId() ];
            // if(u.Profile.Name.contains('Finance')) {

            // }
        }
    }

    public override void onBeforeUpdate(List<sObject> olds, List<sObject> news, Map<Id, sObject> oldMap, Map<Id, sObject> newMap){
        if (isExecuting) {
            List<Billing__c> billingList = (List<Billing__c>) news;
            User loginUser = [SELECT Id, Name, ProfileId FROM User WHERE Id = :UserInfo.getUserId()];
            profile adminProfile = [SELECT Id FROM profile WHERE Name IN ('System Administrator', '시스템 관리자')];
            
            Set<String> allowedFields = new Set<String>{
                'PO_Number__c', 
                'TaxBillContactName1__c', 
                'TaxBillContactEmail1__c', 
                'TaxBillContactName2__c', 
                'TaxBillContactEmail2__c', 
                'Invoice_Date__c',
                'IsPDFType__c'
            };

            for(Billing__c billing : billingList) {
                
                Billing__c oldBilling 	= (Billing__c)oldMap.get(billing.Id);
                if(!oldBilling.BillingForSystem__c){
                    
                    if(!Test.isRunningTest()){
                        if(loginUser.ProfileId != adminProfile.Id){
                            validationCheck(oldBilling, billing, allowedFields);
                        }
                    }else{
                        validationCheck(oldBilling, billing, allowedFields);
                    }
                }
            }
        }
    }

public static void validationCheck(Billing__c oldBilling, Billing__c billing, Set<String> allowedFields){
    
    if(oldBilling.Status__c != CommonConstants.BILLING_STATUS_ACTUALIZED && billing.Status__c != CommonConstants.BILLING_STATUS_ACTUALIZED){
        if(oldBilling.Total_Tax__c != billing.Total_Tax__c){
            billing.addError('You cannot modify the status if it is not Actualized.');
        }
        if(oldBilling.BillingMonth__c != billing.BillingMonth__c){
            billing.addError('You cannot modify the status if it is not Actualized.');
        }
    }
    if ((oldBilling.Status__c == CommonConstants.BILLING_STATUS_CREATE_PLAN_REVIEW || 
             oldBilling.Status__c == CommonConstants.BILLING_STATUS_REVIEWING_BILL || 
             oldBilling.Status__c == CommonConstants.BILLING_STATUS_SEND_ACTUAL) ||
            (billing.Status__c == CommonConstants.BILLING_STATUS_CREATE_PLAN_REVIEW || 
             billing.Status__c == CommonConstants.BILLING_STATUS_REVIEWING_BILL || 
             billing.Status__c == CommonConstants.BILLING_STATUS_SEND_ACTUAL)) {
        if (oldBilling.BillingYear__c != billing.BillingYear__c) {
            billing.BillingYear__c.addError('You cannot modify the Billing Year when the status is not Actualized.');
        }
        
        if (oldBilling.BillingMonth__c != billing.BillingMonth__c) {
            billing.BillingMonth__c.addError('You cannot modify the Billing Month when the status is not Actualized.');
        }
    }
    if((oldBilling.Status__c != CommonConstants.BILLING_STATUS_ACTUALIZED && oldBilling.Status__c != CommonConstants.BILLING_STATUS_CREATE_PLAN_REVIEW) && 
        (billing.Status__c != CommonConstants.BILLING_STATUS_ACTUALIZED && billing.Status__c != CommonConstants.BILLING_STATUS_CREATE_PLAN_REVIEW)) {
            if(oldBilling.EmailSent__c != billing.EmailSent__c){
                System.debug('EmailSent Return');
                return;
            }
            if(oldBilling.Status__c == CommonConstants.BILLING_STATUS_REVIEWING_BILL && billing.Status__c == CommonConstants.BILLING_STATUS_REVIEWING_BILL){
                if (Approval.isLocked(billing)) {
                    UpdateStatusWithoutSharingClass.unlockRecords(new List<Billing__c>{billing}, 'Billing__c');
                }
                for (Schema.SObjectField field : Schema.SObjectType.Billing__c.fields.getMap().values()) {
                    String fieldName = field.getDescribe().getName();
                    
                    // 허용된 필드가 아닌 경우에만 검사.
                    if (!allowedFields.contains(fieldName)) {
                        Object oldValue = oldBilling.get(fieldName);
                        Object newValue = billing.get(fieldName);
                        
                        // 필드 값이 변경되었는지 확인.
                        if (oldValue != newValue) {
                            billing.addError('You cannot modify the field: ' + fieldName + ' when the status is Reviewing Bill.');
                            // Approval.lock(billing.Id);
                            break; // 오류 메시지를 추가한 후 더 이상 반복하지 않습니다.
                        }
                    }
                }                            
            }
            if(oldBilling.Status__c == CommonConstants.BILLING_STATUS_REVIEWING_BILL && billing.Status__c == CommonConstants.BILLING_STATUS_REVIEWING_BILL){
                if(oldBilling.PO_Number__c != billing.PO_Number__c || oldBilling.TaxBillContactName1__c != billing.TaxBillContactName1__c || 
                oldBilling.TaxBillContactEmail1__c != billing.TaxBillContactEmail1__c || oldBilling.TaxBillContactName2__c != billing.TaxBillContactName2__c || 
                oldBilling.TaxBillContactEmail2__c != billing.TaxBillContactEmail2__c || oldBilling.Invoice_Date__c != billing.Invoice_Date__c){
                    return;
                }
            }
            if((oldBilling.Status__c == CommonConstants.BILLING_STATUS_SEND_ACTUAL && billing.Status__c == CommonConstants.BILLING_STATUS_REVIEWING_BILL) ||
            (oldBilling.Status__c == CommonConstants.BILLING_STATUS_REVIEWING_BILL && billing.Status__c == CommonConstants.BILLING_STATUS_BILLING_ACCEPTED)) {
                System.debug('Status Return');
                return;
            }
            // else{
            //     System.debug('Status Condition Else');
            //     if(billing.IsPDFType__c)
            //     billing.addError('You cannot modify the status if it is not Actualized or Manager Approved.');
            // }                        
            if((oldBilling.Status__c != CommonConstants.BILLING_STATUS_SEND_ACTUAL && billing.Status__c != CommonConstants.BILLING_STATUS_REVIEWING_BILL) || 
            (oldBilling.Status__c != CommonConstants.BILLING_STATUS_REVIEWING_BILL && billing.Status__c != CommonConstants.BILLING_STATUS_BILLING_ACCEPTED)){
                if(oldBilling.IsPDFType__c != billing.IsPDFType__c){
                    return;
                }
                // else{
                //     billing.addError('You cannot modify the status if it is not Actualized or Manager Approved.');    
                // }
                // if(oldBilling.Status__c == CommonConstants.BILLING_STATUS_BILLING_ACCEPTED && billing.Status__c == CommonConstants.BILLING_STATUS_BILLING_ACCEPTED){
                //     return;
                // }else{
                //     billing.addError('You cannot modify the status if it is not Actualized or Manager Approved.');
                // }
            }
        }
        if(oldBilling.Status__c == CommonConstants.BILLING_STATUS_ACTUALIZED && billing.Status__c == CommonConstants.BILLING_STATUS_CREATE_PLAN_REVIEW){
            if(billing.Invoice_Date__c != null){
                Date invoiceDate = billing.Invoice_Date__c;
                Integer billingYear = Integer.valueOf(invoiceDate.year());
                Integer billingMonth = Integer.valueOf(invoiceDate.month());
                Integer billYear = Integer.valueOf(billing.BillingYear__c);
                if(billing.BillingMonth__c != billingMonth || billYear != billingYear){   
                    billing.addError('Invoice Date와 Billing Year/Billing Month가 일치하지 않아 승인 프로세스를 진행할 수 없습니다.');
                    return;
                }
            }
        }
    }
    

    @future
    public static void updateBillingMonth(String billing){
        Billing__c bill = (Billing__c) JSON.deserialize(billing, Billing__c.class);
        List<BillingDetail__c> bdList = [SELECT Id, Name, MediaPlanDetail__c, Billing__c FROM BillingDetail__c WHERE Billing__c =: bill.Id];
        System.debug('bdList ::: ' + bdList);
        Set<Id> mpdId = new Set<Id>();
        
        for(BillingDetail__c bd : bdList){
            mpdId.add(bd.MediaPlanDetail__c);
        }

        List<MediaPlanDetail__c> mpdList = [SELECT Id, Name, BillingMonth__c, BillingYear__c FROM MediaPlanDetail__c WHERE Id IN :mpdId];
        List<MediaPlanDetail__c> updateMpdList = new List<MediaPlanDetail__c>();        
        for(MediaPlanDetail__c mpd : mpdList){
            if(bill.BillingMonth__c != null){
                mpd.BillingMonth__c = bill.BillingMonth__c;
            }
            if(bill.BillingYear__c != null){
                mpd.BillingYear__c = Decimal.valueOf(bill.BillingYear__c);
            }
            
            updateMpdList.add(mpd);
        }
        update updateMpdList;
    }

    // @future
    // public static void updateBillingDetail(String jsonBdMap, String billingId){
    //     System.debug('jsonBdMap ::: ' + jsonBdMap);
    //     System.debug('billingId ::: ' + billingId);
    //     Map<String,List<BillingDetail__c>> bdMap = (Map<String,List<BillingDetail__c>>) JSON.deserialize(jsonBdMap, Map<String,List<BillingDetail__c>>.class);
    //     System.debug('bdMap ::: ' + bdMap);

    //     // update updateBdList;
    // }

}