/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 03-21-2024
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   03-20-2024   geonsang.park@sobetec.com   Initial Version
**/
public without sharing class NotificationManager {
    private static final ApexErrorLogger LOGGER = new ApexErrorLogger();
    private CustomNotificationType CustomNotificationType;
    private EmailTemplate emailTemplate;
    public ProcessInstanceStep processInstanceStep;
    public Boolean isProcessCheck = false;
    public NotificationManager() {}
    public NotificationManager(String recordId) {
        String query ='SELECT Id, ProcessInstanceId,StepStatus, ProcessInstance.TargetObjectId, ';
        query += 'ProcessInstance.SubmittedById, Comments, Actor.Name, Actor.Title, ';
        query += 'ProcessInstance.SubmittedBy.Email, ProcessInstance.SubmittedBy.Title, ';
        query += 'ProcessInstance.SubmittedBy.Name FROM ProcessInstanceStep ';
        query += 'WHERE ProcessInstance.TargetObjectId=\''+recordId+'\' ';
        query += 'AND StepStatus !=\'Started\' ';
        query += 'ORDER BY CreatedDate desc LIMIT 1 ';
        
        if(UpdateStatusWithoutSharingClass.dmlQuery(query).size() > 0) {
            isProcessCheck = true;
        } else {
            isProcessCheck = false;
        }
        
    }
    public NotificationManager(String notificationTypeName, string emailTemplateName) {
        this.CustomNotificationType = [SELECT Id, DeveloperName 
            FROM CustomNotificationType 
            WHERE DeveloperName= :NotificationTypeName
        ];
        this.emailTemplate = [SELECT ID, Name, HtmlValue, Subject,Body,DeveloperName, TemplateStyle, TemplateType FROM EmailTemplate WHERE DeveloperName =:emailTemplateName LIMIT 1];
    }
    public NotificationManager(String notificationTypeName, string emailTemplateName, String recordId) {
        this.CustomNotificationType = [SELECT Id, DeveloperName 
            FROM CustomNotificationType 
            WHERE DeveloperName= :NotificationTypeName
        ];
        this.emailTemplate = [SELECT ID, Name, HtmlValue, Subject,Body,DeveloperName, TemplateStyle, TemplateType FROM EmailTemplate WHERE DeveloperName =:emailTemplateName LIMIT 1];
        String query ='SELECT Id, ProcessInstanceId,StepStatus, ProcessInstance.TargetObjectId, ';
        query += 'ProcessInstance.SubmittedById, Comments, Actor.Name, Actor.Title, ';
        query += 'ProcessInstance.SubmittedBy.Email, ProcessInstance.SubmittedBy.Title, ';
        query += 'ProcessInstance.SubmittedBy.Name FROM ProcessInstanceStep ';
        query += 'WHERE ProcessInstance.TargetObjectId=\''+recordId+'\' ';
        query += 'AND StepStatus !=\'Started\' ';
        query += 'ORDER BY CreatedDate desc LIMIT 1 ';
        System.debug(query + ' :: query');
        System.debug(UpdateStatusWithoutSharingClass.dmlQuery(query) + ' :: UpdateStatusWithoutSharingClass.dmlQuery(query)');
        this.processInstanceStep = (processInstanceStep) UpdateStatusWithoutSharingClass.dmlQuery(query)[0];
        
    }

    // 승인요청 메일
    public Boolean approvalSendEmail(String title,String subject, String coments,List<String> recipientList,String recordId){
        try {
            List<OrgWideEmailAddress> owea = [SELECT Id, Address, DisplayName FROM OrgWideEmailAddress WHERE DisplayName='GMKR'];
            Messaging.SingleEmailMessage message = new Messaging.SingleEmailMessage();
            String htmlValues = emailTemplate.HtmlValue;
            htmlValues = htmlValues.replace('{Title}', title);
            htmlValues = htmlValues.replace('{url}', System.URL.getOrgDomainUrl().toExternalForm() +'/lightning/cmp/c__approvalPage?c__recordId='+recordId);
            htmlValues = htmlValues.replace('{coments}',coments );
            if(owea.size() >0) message.setOrgWideEmailAddressId(owea[0].Id);
            message.setSubject(subject);
            message.setHtmlBody(htmlValues);
            message.setToAddresses(recipientList);
            Messaging.SendEmailResult [] mrs = Messaging.sendEmail(new Messaging.SingleEmailMessage[] {message}); 
            System.debug(mrs + ' ::: mrs');
            return true;
            //APPROVAL_OrderRequest_RESULT_1755136060705	APPROVAL_OrderRequest_RESULT  : 승인 및 반려 완료 후
            //APPROVAL_OrderRequest_RESULT_1755137107652	APPROVAL_OrderRequest : 승인 요청 시 
        } catch (Exception e) {
            String log = ' Exception : ' + e.getStackTraceString() + '\n'
                       + ' Message : ' + e.getMessage();
                LOGGER.addLog('', 'NotificationManager', 'approvalSendEmail', 'Apex', log);
                LOGGER.insertLog();
            return false;
        }
    }

    public Boolean approvalSendEmail(Map<String,String> emailMap,List<String> recipientList,String recordId){//approvalType = Manager, Buyer
        try {
            /**
             * • Comments to Planner : {PlannerComments}
            • Comments to Manager : {ManagerComments}
            • Comments to Buyer : {BuyerComments}
            • Campaign: {Campaign}
            • Client: {Client}
            • Agency: {Agency}
            • Product: {Product}
            • Owner: {Owner}
            • MediaPlan: {MediaPlan}
            • Estimate: {Estimate}
            • Start Date: {StartDate}
            • End Date: {EndDate}
            • Media: {Media}
            • Vendor: {Vendor}
            • Gross Cost: {GrossCost}
            • MC%: {MC}
            • AC%: {AC}
            • Media Net AC: {MediaNetAC}
            • Client Total Cost: {ClientTotalCost}
            • Total Client Cost Including Tax: {TotalClientCostIncludingTax}
             */
            System.debug(emailMap + ' ::: emailMap');
            
            List<OrgWideEmailAddress> owea = [SELECT Id, Address, DisplayName FROM OrgWideEmailAddress WHERE DisplayName='GMKR'];
            Messaging.SingleEmailMessage message = new Messaging.SingleEmailMessage();
            String htmlValues = emailTemplate.HtmlValue;
            
            htmlValues = htmlValues.replace('{MediaPlanUrl}', System.URL.getOrgDomainUrl().toExternalForm() +'/lightning/r/ProcessInstanceStep/'+recordId+'/view');
            htmlValues = htmlValues.replace('{Campaign}', emailMap.get('Campaign'));
            htmlValues = htmlValues.replace('{Client}', emailMap.get('Client'));
            htmlValues = htmlValues.replace('{MediaPlan}', emailMap.get('MediaPlan'));
            htmlValues = htmlValues.replace('{Product}', emailMap.get('Product'));
            htmlValues = htmlValues.replace('{Agency}', emailMap.get('Agency'));
            htmlValues = htmlValues.replace('{Owner}', emailMap.get('Owner'));
            htmlValues = htmlValues.replace('{Estimate}', emailMap.get('Estimate'));
            htmlValues = htmlValues.replace('{StartDate}', emailMap.get('StartDate'));
            htmlValues = htmlValues.replace('{EndDate}', emailMap.get('EndDate'));
            htmlValues = htmlValues.replace('{Media}', emailMap.get('Media'));
            htmlValues = htmlValues.replace('{Vendor}', emailMap.get('Vendor'));
            htmlValues = htmlValues.replace('{GrossCost}', emailMap.get('GrossCost'));
            htmlValues = htmlValues.replace('{MC}', emailMap.get('MC'));
            htmlValues = htmlValues.replace('{AC}', emailMap.get('AC'));
            htmlValues = htmlValues.replace('{MediaNetAC}', emailMap.get('MediaNetAC'));
            htmlValues = htmlValues.replace('{MediaNetAC2}', emailMap.get('MediaNetAC2'));
            String totalClientCost = emailMap.get('TotalClientCost') == null ? '0' : emailMap.get('TotalClientCost');
            htmlValues = htmlValues.replace('{TotalClientCost}', totalClientCost);
            htmlValues = htmlValues.replace('{TotalClientCostIncludingTax}', emailMap.get('TotalClientCostIncludingTax'));
            htmlValues = htmlValues.replace('{ManagerComments}', emailMap.get('ManagerComments'));
            htmlValues = htmlValues.replace('{PlannerComments}', emailMap.get('PlannerComments'));

            if(owea.size() >0) message.setOrgWideEmailAddressId(owea[0].Id);
            message.setSubject(emailMap.get('Subject'));
            message.setHtmlBody(htmlValues);
            message.setToAddresses(recipientList);
            Messaging.SendEmailResult [] mrs = Messaging.sendEmail(new Messaging.SingleEmailMessage[] {message}); 
            System.debug(mrs + ' ::: mrs');
            return true;
            //APPROVAL_OrderRequest_RESULT_1755136060705	APPROVAL_OrderRequest_RESULT  : 승인 및 반려 완료 후
            //APPROVAL_OrderRequest_RESULT_1755137107652	APPROVAL_OrderRequest : 승인 요청 시 
        } catch (Exception e) {
            String log = ' Exception : ' + e.getStackTraceString() + '\n'
                       + ' Message : ' + e.getMessage();
                LOGGER.addLog('', 'NotificationManager', 'approvalSendEmail', 'Apex', log);
                LOGGER.insertLog();
            return false;
        }
    }


    // 승인/취소 완료 이메일
    public Boolean approvalSendEmailResult(Map<String,String> valueMap, List<String> recipientList){
        try {
            List<OrgWideEmailAddress> owea = [SELECT Id, Address, DisplayName FROM OrgWideEmailAddress WHERE DisplayName='GMKR'];
            Messaging.SingleEmailMessage message = new Messaging.SingleEmailMessage();
            String htmlValues = emailTemplate.HtmlValue;
            htmlValues = htmlValues.replace('{Aproved}', valueMap.get('Aproved'));
            htmlValues = htmlValues.replace('{Comments}', valueMap.get('Comments'));
            // htmlValues = htmlValues.replace('{Details}',valueMap.get('Details') );
            htmlValues = htmlValues.replace('{Requestor}',valueMap.get('Requestor') );
            htmlValues = htmlValues.replace('{Campaign}',valueMap.get('Campaign') );
            htmlValues = htmlValues.replace('{BuyerOrManager}',valueMap.get('BuyerOrManager') );
            htmlValues = htmlValues.replace('{MediaPlan}',valueMap.get('MediaPlan') );
            htmlValues = htmlValues.replace('{IO}',valueMap.get('IO') );
            htmlValues = htmlValues.replace('{Order}',valueMap.get('Order') );
            htmlValues = htmlValues.replace('{URL}', valueMap.get('URL'));
            if(owea.size() >0) message.setOrgWideEmailAddressId(owea[0].Id);
            message.setSubject(valueMap.get('subject'));
            message.setHtmlBody(htmlValues);
            message.setToAddresses(recipientList);
            Messaging.SendEmailResult [] mrs = Messaging.sendEmail(new Messaging.SingleEmailMessage[] {message}); 
            System.debug(mrs + ' ::: mrs');
            return true;
        } catch (Exception e) {
            String log = ' Exception : ' + e.getStackTraceString() + '\n'
                       + ' Message : ' + e.getMessage();
                LOGGER.addLog('', 'NotificationManager', 'approvalSendEmailResult', 'Apex', log);
                LOGGER.insertLog();
            return false;
        }
    }

    // 승인/취소 완료 노티
    public Boolean approvalSendNotiResult(Map<String,String> notiMap, set<String> userList){
        try {
            Messaging.CustomNotification notification = new Messaging.CustomNotification();
            notification.setTitle(notiMap.get('title'));
            notification.setBody(notiMap.get('body'));
            notification.setNotificationTypeId(this.CustomNotificationType.Id);
            notification.setTargetId(notiMap.get('recordId'));
            notification.send(userList);
            return true;
        } catch (Exception e) {
            String log = ' Exception : ' + e.getStackTraceString() + '\n'
                       + ' Message : ' + e.getMessage();
                LOGGER.addLog('', 'NotificationManager', 'approvalSendNoti', 'Apex', log);
                LOGGER.insertLog();
            return false;
        }
    }

    // 승인/취소 요청 노티
    public Boolean approvalSendNoti(Map<String,String> notiMap, List<String> userList){
        try {
            System.debug(notiMap +' :: notiMap');
            System.debug(userList +' :: userList');
            Messaging.CustomNotification notification = new Messaging.CustomNotification();
            notification.setTitle(notiMap.get('title'));
            notification.setBody(notiMap.get('body'));
            notification.setNotificationTypeId(this.CustomNotificationType.Id);
            notification.setTargetId(notiMap.get('recordId'));
            notification.send(new set<String>(userList));
            return true;
        } catch (Exception e) {
            String log = ' Exception : ' + e.getStackTraceString() + '\n'
                       + ' Message : ' + e.getMessage();
                LOGGER.addLog('', 'NotificationManager', 'approvalSendNoti', 'Apex', log);
                LOGGER.insertLog();
            return false;
        }
    }


    @AuraEnabled
    public static String sendEmail(String EmailAddress,String EmailSubject, String recordId, String sObjectName, String comments){
        system.debug('sendEmail');
        String result = '';
        try{
            String Description = '';
            String DataInfo = '';
            String baseUrl = URL.getSalesforceBaseUrl().toExternalForm(); 
            String recordURL = '';

            System.debug('recordId :: ' + recordId);
            if(sObjectName == 'Order' ) {

                if(EmailSubject.contains('Revision')){
                    Description = 'This Order has been Requested to be Revised. Please check it.';
                }else if(EmailSubject.contains('Canceled')){
                    Description = 'This Order has been Canceled. Please check it.';
                }else if(EmailSubject.contains('Order Request(Revised)')){
                    Description = 'This Order has been revised. Please reconfirm this Order';
                }else{
                    Description = 'There is an Order Request. Please check it.';
                }

                List<Order__c> orderDataInfo = [
                    SELECT Id, Name,
                        MediaPlanDetail__r.ActualCost__c,
                        MediaPlanDetail__r.Campaign__r.Name,
                        MediaPlanDetail__r.MediaPlan__r.Media__r.Name,
                        MediaPlanDetail__r.Vendor__r.Name,
                        MediaPlanDetail__r.BookingYear__c, 
                        MediaPlanDetail__r.BookingMonth__c,
                        MediaPlanDetail__r.BillingYear__c,
                        MediaPlanDetail__r.BillingMonth__c 
                    FROM Order__c
                    WHERE Id =: recordId 
                ];
                
                DataInfo =
                    'Order No.     : ' + orderDataInfo[0].Name + '<br/>' +
                    'Campaign Name : ' + orderDataInfo[0].MediaPlanDetail__r.Campaign__r.Name + '<br/>' +
                    'Media         : ' + orderDataInfo[0].MediaPlanDetail__r.MediaPlan__r.Media__r.Name + '<br/>' +
                    'Vendor        : ' + orderDataInfo[0].MediaPlanDetail__r.Vendor__r.Name + '<br/>' +
                    'Booking Year  : ' + orderDataInfo[0].MediaPlanDetail__r.BookingYear__c + '<br/>' +
                    'Booking Month : ' + orderDataInfo[0].MediaPlanDetail__r.BookingMonth__c + '<br/>' +
                    'Billing Year  : ' + orderDataInfo[0].MediaPlanDetail__r.BillingYear__c + '<br/>' +
                    'Billing Month : ' + orderDataInfo[0].MediaPlanDetail__r.BillingMonth__c + '<br/>' + 
                    'Gross Cost    : ' + (String.valueOf(orderDataInfo[0].MediaPlanDetail__r.ActualCost__c) == null ? '0' : String.valueOf(orderDataInfo[0].MediaPlanDetail__r.ActualCost__c).replaceAll('\\B(?=(\\d{3})+(?!\\d))', ',')) + '<br/>';
                if(comments != '' && comments != null) {
                    DataInfo += '<br/><br/>';
                    DataInfo += comments;
                }
                recordURL = baseUrl + '/' + recordId;
                System.debug('recordURL :: ' + recordURL);
                System.debug('orderDataInfo :: ' + orderDataInfo);

                //DataInfo = 'Campaign Name : ' + orderList[0].Campaign__r.Name + '<br/>' ;
            } else if(sObjectName == 'IO') {
                if(EmailSubject.contains('Revision')){
                    Description = 'This IO has been Requested to be Revised. Please check it.';
                }else if(EmailSubject.contains('Canceled')){
                    Description = 'This IO has been Canceled. Please check it.';
                }else if(EmailSubject.contains('IO Request(Revised)')){
                    Description = 'This IO has been revised. Please reconfirm this IO';
                }else if(EmailSubject.contains('Vendor Approved(IO)')){
                    Description = 'This IO has been Approved by the Vendor. Please check it.';
                }else if(EmailSubject.contains('Vendor Rejected(IO)')){
                    Description = 'This IO has been Rejected by the Vendor. Please check it.';
                }
                
                
                if(EmailSubject.contains('Vendor')) {
                    List<IO__c> IODataInfo = [ SELECT Id, Name,
                                                Order__r.MediaPlanDetail__r.MediaType__c,
                                                Order__r.MediaPlanDetail__r.ActualCost__c,
                                                Order__r.MediaPlanDetail__r.Campaign__r.Name,
                                                Order__r.MediaPlanDetail__r.MediaPlan__r.Media__r.Name,
                                                Order__r.MediaPlanDetail__r.Vendor__r.Name,
                                                Order__r.MediaPlanDetail__r.BookingYear__c, 
                                                Order__r.MediaPlanDetail__r.BookingMonth__c,
                                                Order__r.MediaPlanDetail__r.BillingYear__c,
                                                Order__r.MediaPlanDetail__r.BillingMonth__c 
                                            FROM IO__c
                                            WHERE IO_Generate__c =: recordId 
                                        ];
                    if(IODataInfo.size() == 0 ) {
                        IO_Generate__c IOG = [SELECT Id, OwnerId, Name, Vendor__c,Vendor__r.Name, Send_Date__c, Confirmed__c, IsSend__c, Master_File_Attach__c, Cancel__c, ClientRejectReason__c FROM IO_Generate__c WHERE Id = :recordId];
                        DataInfo =
                        'Vendor 취소 전 IO를 재발행 하여 IO정보를 읽어올 수 없습니다. ' + '\n' +
                        'Vendor        : ' + IOG.Vendor__r.Name + '\n' +
                        'Send Date     : ' + IOG.Send_Date__c.year() + '-' + IOG.Send_Date__c.month() + '-' + IOG.Send_Date__c.day();
                        if(comments != '' && comments != null) {
                            DataInfo += '<br/><br/>';
                            DataInfo += comments;
                        }
                        recordURL = baseUrl + '/' + recordId;
                    } else {
                        //String IOGId = [SELECT IO_Generate__c FROM IO__c WHERE Id = :recordId].IO_Generate__c;
                        Decimal tatalCost = 0;
                        for(IO__c io : IODataInfo) {
                            tatalCost += (Decimal)io.Order__r.MediaPlanDetail__r.ActualCost__c;
                        }
                        DataInfo =
                        'Vendor        : ' + IODataInfo[0].Order__r.MediaPlanDetail__r.Vendor__r.Name + '<br/>' +
                        'Media type    : ' + IODataInfo[0].Order__r.MediaPlanDetail__r.MediaType__c + '<br/>' +
                        'Booking Year  : ' + IODataInfo[0].Order__r.MediaPlanDetail__r.BookingYear__c + '<br/>' +
                        'Booking Month : ' + IODataInfo[0].Order__r.MediaPlanDetail__r.BookingMonth__c + '<br/>' +
                        'Billing Year  : ' + IODataInfo[0].Order__r.MediaPlanDetail__r.BillingYear__c + '<br/>' +
                        'Billing Month : ' + IODataInfo[0].Order__r.MediaPlanDetail__r.BillingMonth__c + '<br/>' + 
                        'Gross Cost    : ' + (String.valueOf(tatalCost) == null ? '0' : String.valueOf(tatalCost).replaceAll('\\B(?=(\\d{3})+(?!\\d))', ',')) + '<br/>';
                        if(comments != '' && comments != null) {
                            DataInfo += '<br/><br/>';
                            DataInfo += comments;
                        }
                        recordURL = baseUrl + '/' + recordId;
                      
                    }
                } else {
                    List<IO__c> IODataInfo = [ SELECT Id, Name,
                                                Order__r.MediaPlanDetail__r.MediaType__c,
                                                Order__r.MediaPlanDetail__r.ActualCost__c,
                                                Order__r.MediaPlanDetail__r.Campaign__r.Name,
                                                Order__r.MediaPlanDetail__r.MediaPlan__r.Media__r.Name,
                                                Order__r.MediaPlanDetail__r.Vendor__r.Name,
                                                Order__r.MediaPlanDetail__r.BookingYear__c, 
                                                Order__r.MediaPlanDetail__r.BookingMonth__c,
                                                Order__r.MediaPlanDetail__r.BillingYear__c,
                                                Order__r.MediaPlanDetail__r.BillingMonth__c,
                                                Campaign__c 
                                            FROM IO__c
                                            WHERE Id =: recordId 
                                        ];
                    DataInfo =
                    'IO No.     : ' + IODataInfo[0].Name + '<br/>' +
                    'Campaign Name : ' + IODataInfo[0].Order__r.MediaPlanDetail__r.Campaign__r.Name + '<br/>' +
                    'Media         : ' + IODataInfo[0].Order__r.MediaPlanDetail__r.MediaPlan__r.Media__r.Name + '<br/>' +
                    'Vendor        : ' + IODataInfo[0].Order__r.MediaPlanDetail__r.Vendor__r.Name + '<br/>' +
                    'Booking Year  : ' + IODataInfo[0].Order__r.MediaPlanDetail__r.BookingYear__c + '<br/>' +
                    'Booking Month : ' + IODataInfo[0].Order__r.MediaPlanDetail__r.BookingMonth__c + '<br/>' +
                    'Billing Year  : ' + IODataInfo[0].Order__r.MediaPlanDetail__r.BillingYear__c + '<br/>' +
                    'Billing Month : ' + IODataInfo[0].Order__r.MediaPlanDetail__r.BillingMonth__c + '<br/>' + 
                    'Gross Cost    : ' + (String.valueOf(IODataInfo[0].Order__r.MediaPlanDetail__r.ActualCost__c) == null ? '0' : String.valueOf(IODataInfo[0].Order__r.MediaPlanDetail__r.ActualCost__c).replaceAll('\\B(?=(\\d{3})+(?!\\d))', ',')) + '<br/>';
                    if(comments != '' && comments != null) {
                        DataInfo += '<br/><br/>';
                        DataInfo += comments;
                    }
                    //recordURL = baseUrl + '/' + recordId;
       
                    recordURL = baseUrl + '/one/one.app#/n/Campaign?c__CampaignId=' + IODataInfo[0].Campaign__c;
                    //https://groupmkoreainc--full.sandbox.lightning.force.com/one/one.app#/n/Campaign?c__CampaignId=a0J0T000004Riq7
                    
                    // if(EmailSubject.contains('Revision')){
                        
                    // }else if(EmailSubject.contains('Canceled')){
                       
                    // }else if(EmailSubject.contains('IO Request(Revised)')){

                    // }
                }
                

            } else if(sObjectName == 'Estimate'){
                if(EmailSubject.contains('Client Approved(Estimate)')){
                    Description = 'This Estimate has been Approved by the Client. Please check it.';
                }else if(EmailSubject.contains('Client Rejected(Estimate)')){
                    Description = 'This Estimate has been Rejected by the Client. Please check it.';
                }

                List<Estimate__c> estDataInfo = [
                    SELECT Id, Name,
                        Version__c, Campaign__r.Name, Client__c, Product__c, TotalAndTax__c
                    FROM Estimate__c
                    WHERE Id =: recordId
                ];

                DataInfo = 
                'Estimate No.        : ' + estDataInfo[0].Name + '<br/>' + 
                'Client              : ' + estDataInfo[0].Client__c + '<br/>' + 
                'Campaign Name       : ' + estDataInfo[0].Campaign__r.Name + '<br/>' +
                'Product             : ' + estDataInfo[0].Product__c + '<br/>' +
                'Total Including Tax : ' + (String.valueOf(estDataInfo[0].TotalAndTax__c) == null ? '0' : String.valueOf(estDataInfo[0].TotalAndTax__c).replaceAll('\\B(?=(\\d{3})+(?!\\d))', ',')) + '<br/>';
                if(comments != '' && comments != null) {
                    DataInfo += '<br/><br/>';
                    DataInfo += comments;
                }
                recordURL = baseUrl + '/' + recordId;
                System.debug('recordURL :: ' + recordURL);
                System.debug('estDataInfo :: ' + estDataInfo);

            } else if(sObjectName == 'Billing') {
                if(EmailSubject.contains('Client Approved(Billing)')){
                    Description = 'This Billing has been Approved by the Client. Please check it.';
                }else if(EmailSubject.contains('Client Rejected(Billing)')){
                    Description = 'This Billing has been Rejected by the Client. Please check it.';
                }

                Billing__c bill = [
                    SELECT Id, BillingClient__c, BillingClient__r.Name, BillingMonth__c, Campaign__c, Campaign__r.Name 
                    FROM Billing__c
                    WHERE Id =: recordId
                ];

                DataInfo = 
                'Client              : ' + bill.BillingClient__r.Name + '<br/>' + 
                'Campaign Name       : ' + bill.Campaign__r.Name + '<br/>' +
                'Billing Month       : ' + bill.BillingMonth__c + '<br/>';
                if(comments != '' && comments != null) {
                    DataInfo += '<br/><br/>';
                    DataInfo += comments;
                }
                recordURL = baseUrl + '/' + recordId;
            } else if(sObjectName == 'BillingDetail') {
                if(EmailSubject.contains('Canceled')){
                        Description = 'This BillingDetail has been Canceled. Please check it.';
                }

                BillingDetail__c billdetail = [
                    SELECT MediaPlanDetail__r.Campaign__r.Name, ClientName__c,BillingMonth__c, Month__c, BillingYear__c, ActualCost__c, 
                            BillingYearToShow__c, Media_Name__c, Vendor_Name__c, MediaCommissionForActual__c, AgencyCommissionForActual__c 
                    FROM BillingDetail__c
                    WHERE Id =: recordId
                ];

                DataInfo =
                'Campaign Name : ' + billdetail.MediaPlanDetail__r.Campaign__r.Name + '<br/>' +
                'Client        : ' + billdetail.ClientName__c + '<br/>' +
                'Media         : ' + billdetail.Media_Name__c + '<br/>' +
                'Vendor        : ' + billdetail.Vendor_Name__c + '<br/>' +
                'Billing Year  : ' + billdetail.BillingYear__c + '<br/>' +
                'Billing Month : ' + billdetail.BillingMonth__c + '<br/>' + 
                'Actual Cost   : ' + (String.valueOf(billdetail.ActualCost__c) == null ? '0' : String.valueOf(billdetail.ActualCost__c).replaceAll('\\B(?=(\\d{3})+(?!\\d))', ',')) + '<br/>' + 
                'Agency Comm   : ' + (String.valueOf(billdetail.AgencyCommissionForActual__c) == null ? '0' : String.valueOf(billdetail.AgencyCommissionForActual__c).replaceAll('\\B(?=(\\d{3})+(?!\\d))', ',')) + '<br/>' + 
                'Media  Comm   : ' + (String.valueOf(billdetail.MediaCommissionForActual__c) == null ? '0' : String.valueOf(billdetail.MediaCommissionForActual__c).replaceAll('\\B(?=(\\d{3})+(?!\\d))', ','))  + '<br/>';

                if(comments != '' && comments != null) {
                    DataInfo += '<br/><br/>';
                    DataInfo += comments;
                }
                recordURL = baseUrl + '/' + recordId;
            }
            List<EmailTemplate> emailTemplates = new List<EmailTemplate>();

            emailTemplates = [SELECT ID, Name, HtmlValue, Subject,Body,DeveloperName, TemplateStyle, TemplateType FROM EmailTemplate WHERE DeveloperName = 'Email_for_Action' LIMIT 1];
          
            List<OrgWideEmailAddress> owea = new List<OrgWideEmailAddress>();
            owea = [SELECT Id, Address, DisplayName FROM OrgWideEmailAddress WHERE DisplayName='GMKR'];
          
            if(emailTemplates != null) {
                
                String htmlValues = emailTemplates[0].HtmlValue;
                List<String> multiToAddress = new List<String>();
                if(EmailAddress.contains(',')) {
                    multiToAddress = EmailAddress.split(',');
                } else {
                    multiToAddress.add(EmailAddress);
                }
                //String emailsAddress = EmailAddress;
                htmlValues = htmlValues.replace('{!Title}', EmailSubject);
                htmlValues = htmlValues.replace('{!Description}', Description);
                htmlValues = htmlValues.replace('{!DataInfo}', DataInfo);
                htmlValues = htmlValues.replace('{!url}', recordURL);

                Messaging.SingleEmailMessage message = new Messaging.SingleEmailMessage();
                if(owea != null && owea.size() > 0) {
                    message.setOrgWideEmailAddressId(owea[0].Id);
                }
                // message.setSenderDisplayName('noreply@gmkr.com'); 

                message.toAddresses = multiToAddress;
                message.setSubject(EmailSubject);
                //EmailSubject 넣어주기
                message.setHtmlBody(htmlValues);

                Messaging.SingleEmailMessage[] messages =new List<Messaging.SingleEmailMessage> {message};

                //Messaging.SendEmailResult[] results = Messaging.sendEmail(messages);

                Messaging.SendEmailResult [] mrs = Messaging.sendEmail(new Messaging.SingleEmailMessage[] {message}); 
                system.debug('r[0].IsSuccess() : ' + mrs[0].IsSuccess());
                for (Messaging.SendEmailResult mr : mrs) {
                    if (mr.isSuccess()) {
                        system.debug('r[0].IsSuccess() : ' + mr.IsSuccess());
                        //Do something for success
                    }  else {
                        // Operation failed, so get all errors                
                        for(Messaging.SendEmailError err : mr.getErrors()) {
                            System.debug('The following error has occurred.');                    
                            System.debug(err.getStatusCode() + ': ' + err.getMessage());
                            System.debug('fields that affected this error: ' + err.getFields());
                        }
                    }
                    }
                result = 'SUCCESS';

            }
        }catch(Exception ex){
            system.debug('Error at linE'+ex.getLineNumber()+' Error is'+ex.getMessage());
            result = 'FAIL';
        }
        return result;

    }

    @AuraEnabled
    public static String sendNotification(List<String> targetUsers, String NotificationTypeName, String recordId, String sObjectName, String comments){
        system.debug('NotificationTypeName' + NotificationTypeName);
        String result = '';
        CustomNotificationType notificationType = [SELECT Id, DeveloperName 
        FROM CustomNotificationType 
        WHERE DeveloperName= :NotificationTypeName];

        String Description = '';
        String DataInfo = '';
        String baseUrl = URL.getSalesforceBaseUrl().toExternalForm();
        String recordURL = '';
        System.debug('recordId :: ' + recordId);
        if(sObjectName == 'Order') {
            if(NotificationTypeName.contains('Revision')){
                Description = 'This Order has been requested to be revised. Please check it.';
            }else if(NotificationTypeName.contains('Canceled')){
                Description = 'This Order has been Canceled. Please check it.';
            }else if(NotificationTypeName.contains('Requested_Order_Revised')){
                Description = 'This Order has been revised. Please confirm this Order';
            }else{
                Description = 'There is an Order Request. Please check it.';
            }
                
            List<Order__c> orderDataInfo = [
                SELECT Id, Name,
                    MediaPlanDetail__r.ActualCost__c,
                    MediaPlanDetail__r.Campaign__r.Name,
                    MediaPlanDetail__r.MediaPlan__r.Media__r.Name,
                    MediaPlanDetail__r.Vendor__r.Name,
                    MediaPlanDetail__r.BookingYear__c, 
                    MediaPlanDetail__r.BookingMonth__c,
                    MediaPlanDetail__r.BillingYear__c,
                    MediaPlanDetail__r.BillingMonth__c 
                FROM Order__c
                WHERE Id =: recordId 
            ];
            System.debug('orderDataInfo :: ' + orderDataInfo.size());
            
            DataInfo =
                'Order No.     : ' + orderDataInfo[0].Name + '\n' +
                'Campaign Name : ' + orderDataInfo[0].MediaPlanDetail__r.Campaign__r.Name + '\n' + 
                'Media         : ' + orderDataInfo[0].MediaPlanDetail__r.MediaPlan__r.Media__r.Name + '\n' +
                'Vendor        : ' + orderDataInfo[0].MediaPlanDetail__r.Vendor__r.Name + '\n' +
                'Booking Year  : ' + orderDataInfo[0].MediaPlanDetail__r.BookingYear__c + '\n' +
                'Booking Month : ' + orderDataInfo[0].MediaPlanDetail__r.BookingMonth__c + '\n' +
                'Billing Year  : ' + orderDataInfo[0].MediaPlanDetail__r.BillingYear__c + '\n' +
                'Billing Month : ' + orderDataInfo[0].MediaPlanDetail__r.BillingMonth__c + '\n' +
                'Gross Cost    : ' + (String.valueOf(orderDataInfo[0].MediaPlanDetail__r.ActualCost__c) == null ? '0' : String.valueOf(orderDataInfo[0].MediaPlanDetail__r.ActualCost__c).replaceAll('\\B(?=(\\d{3})+(?!\\d))', ',')) + '\n';
            if(comments != '' && comments != null) {
                DataInfo += '\n\n';
                DataInfo += comments;
            }
            recordURL = baseUrl + '/' + recordId;
            System.debug('recordURL :: ' + recordURL);
            System.debug('orderDataInfo :: ' + orderDataInfo);

            //DataInfo = 'Campaign Name : ' + orderList[0].Campaign__r.Name + '<br/>' ;
        } else if(sObjectName == 'IO') {
            if(NotificationTypeName.contains('Revision')){
                Description = 'This IO has been Requested to be Revised. Please check it.';
            }else if(NotificationTypeName.contains('Canceled')){
                Description = 'This IO has been Canceled. Please check it.';
            }else if(NotificationTypeName.contains('Requested_IO_revised')){
                Description = 'This IO has been revised. Please confirm this IO';
            }else if(NotificationTypeName.contains('Vendor_ApprovedIO')){
                Description = 'This IO has been Approved by the Vendor. Please check it.';
            }else if(NotificationTypeName.contains('Vendor_RejectedIO')){
                Description = 'This IO has been Rejected by the Vendor. Please check it.';
            }
            
            

            

            if(NotificationTypeName.contains('Vendor')) {
                List<IO__c> IODataInfo = [
                                            SELECT Id, Name,
                                                Order__r.MediaPlanDetail__r.MediaType__c,
                                                Order__r.MediaPlanDetail__r.ActualCost__c,
                                                Order__r.MediaPlanDetail__r.Campaign__r.Name,
                                                Order__r.MediaPlanDetail__r.MediaPlan__r.Media__r.Name,
                                                Order__r.MediaPlanDetail__r.Vendor__r.Name,
                                                Order__r.MediaPlanDetail__r.BookingYear__c, 
                                                Order__r.MediaPlanDetail__r.BookingMonth__c,
                                                Order__r.MediaPlanDetail__r.BillingYear__c,
                                                Order__r.MediaPlanDetail__r.BillingMonth__c 
                                            FROM IO__c
                                            WHERE IO_Generate__c =: recordId 
                                        ];
                if(IODataInfo.size() == 0 ) {
                    IO_Generate__c IOG = [SELECT Id, OwnerId, Name, Vendor__c,Vendor__r.Name, Send_Date__c, Confirmed__c, IsSend__c, Master_File_Attach__c, Cancel__c, ClientRejectReason__c FROM IO_Generate__c WHERE Id = :recordId];
                    DataInfo =
                    'Vendor 취소 전 IO를 재발행 하여 IO정보를 읽어올 수 없습니다. ' + '\n' + 
                    'Vendor        : ' + IOG.Vendor__r.Name + '\n' +
                    'Send Date     : ' + IOG.Send_Date__c.year() + '-' + IOG.Send_Date__c.month() + '-' + IOG.Send_Date__c.day();
                } else {
                    Decimal tatalCost = 0;
                    for(IO__c io : IODataInfo) {
                        tatalCost += (Decimal)io.Order__r.MediaPlanDetail__r.ActualCost__c;
                    }
                    DataInfo =
                    'Vendor        : ' + IODataInfo[0].Order__r.MediaPlanDetail__r.Vendor__r.Name + '\n' +
                    'Media type    : ' + IODataInfo[0].Order__r.MediaPlanDetail__r.MediaType__c + '\n' +
                    'Booking Year  : ' + IODataInfo[0].Order__r.MediaPlanDetail__r.BookingYear__c + '\n' +
                    'Booking Month : ' + IODataInfo[0].Order__r.MediaPlanDetail__r.BookingMonth__c + '\n' + 
                    'Billing Year  : ' + IODataInfo[0].Order__r.MediaPlanDetail__r.BillingYear__c + '\n' +
                    'Billing Month : ' + IODataInfo[0].Order__r.MediaPlanDetail__r.BillingMonth__c + '\n' + 
                    'Gross Cost    : ' + (String.valueOf(tatalCost) == null ? '0' : String.valueOf(tatalCost).replaceAll('\\B(?=(\\d{3})+(?!\\d))', ',')) + '\n';
                    if(comments != '' && comments != null) {
                        DataInfo += '\n\n';
                        DataInfo += comments;
                    }
                    recordURL = baseUrl + '/' + recordId;
                }                   
                //String IOGId = [SELECT IO_Generate__c FROM IO__c WHERE Id = :recordId].IO_Generate__c;
               
            } else {
                List<IO__c> IODataInfo = [
                                            SELECT Id, Name,
                                                Order__r.MediaPlanDetail__r.MediaType__c,
                                                Order__r.MediaPlanDetail__r.ActualCost__c,
                                                Order__r.MediaPlanDetail__r.Campaign__r.Name,
                                                Order__r.MediaPlanDetail__r.MediaPlan__r.Media__r.Name,
                                                Order__r.MediaPlanDetail__r.Vendor__r.Name,
                                                Order__r.MediaPlanDetail__r.BookingYear__c, 
                                                Order__r.MediaPlanDetail__r.BookingMonth__c,
                                                Order__r.MediaPlanDetail__r.BillingYear__c,
                                                Order__r.MediaPlanDetail__r.BillingMonth__c,
                                                Campaign__c 
                                            FROM IO__c
                                            WHERE Id =: recordId 
                                        ];
                                        
                DataInfo =
                'IO No.     : ' + IODataInfo[0].Name + '\n' +
                'Campaign Name : ' + IODataInfo[0].Order__r.MediaPlanDetail__r.Campaign__r.Name + '\n' +
                'Media         : ' + IODataInfo[0].Order__r.MediaPlanDetail__r.MediaPlan__r.Media__r.Name + '\n' +
                'Vendor        : ' + IODataInfo[0].Order__r.MediaPlanDetail__r.Vendor__r.Name + '\n' +
                'Booking Year  : ' + IODataInfo[0].Order__r.MediaPlanDetail__r.BookingYear__c + '\n' +
                'Booking Month : ' + IODataInfo[0].Order__r.MediaPlanDetail__r.BookingMonth__c + '\n' +
                'Billing Year  : ' + IODataInfo[0].Order__r.MediaPlanDetail__r.BillingYear__c + '\n' +
                'Billing Month : ' + IODataInfo[0].Order__r.MediaPlanDetail__r.BillingMonth__c + '\n' +
                'Gross Cost    : ' + (String.valueOf(IODataInfo[0].Order__r.MediaPlanDetail__r.ActualCost__c) == null ? '0' : String.valueOf(IODataInfo[0].Order__r.MediaPlanDetail__r.ActualCost__c).replaceAll('\\B(?=(\\d{3})+(?!\\d))', ',')) + '\n';
                if(comments != '' && comments != null) {
                    DataInfo += '\n\n';
                    DataInfo += comments;
                }
                //recordURL = baseUrl + '/' + recordId;
                recordURL = baseUrl + '/one/one.app#/n/Campaign?c__CampaignId=' + IODataInfo[0].Campaign__c;
            }

            
        } else if(sObjectName == 'Estimate'){
            if(NotificationTypeName.contains('Client_ApprovedEstimate')){
                Description = 'This Estimate has been Approved by the Client. Please check it.';
            }else if(NotificationTypeName.contains('Client_RejectedEstimate')){
                Description = 'This Estimate has been Rejected by the Client. Please check it.';
                
            }

            
                List<Estimate__c> estDataInfo = [
                    SELECT Id, Name,
                        Version__c, Campaign__r.Name, Client__c, Product__c, TotalAndTax__c
                    FROM Estimate__c
                    WHERE Id =: recordId
                ];

                DataInfo = 
                'Estimate No.        : ' + estDataInfo[0].Name + '\n' + 
                'Client              : ' + estDataInfo[0].Client__c + '\n' + 
                'Campaign Name       : ' + estDataInfo[0].Campaign__r.Name + '\n' +
                'Product             : ' + estDataInfo[0].Product__c + '\n' +
                'Total Including Tax : ' + (String.valueOf(estDataInfo[0].TotalAndTax__c) == null ? '0' : String.valueOf(estDataInfo[0].TotalAndTax__c).replaceAll('\\B(?=(\\d{3})+(?!\\d))', ',')) + '\n';
                if(comments != '' && comments != null) {
                    DataInfo += '\n\n';
                    DataInfo += comments;
                }
                recordURL = baseUrl + '/' + recordId;


        } else if(sObjectName == 'Billing') {
            if(NotificationTypeName.contains('Client_ApprovedBilling')){
                Description = 'This Billing has been Approved by the Client. Please check it.';
            }else if(NotificationTypeName.contains('Client_RejectedBilling')){
                Description = 'This Billing has been Rejected by the Client. Please check it.';
            }

            Billing__c bill = [
                SELECT Id, BillingClient__c, BillingClient__r.Name, BillingMonth__c, Campaign__c, Campaign__r.Name 
                FROM Billing__c
                WHERE Id =: recordId
            ];

            DataInfo = 
            'Client              : ' + bill.BillingClient__r.Name + '\n' + 
            'Campaign Name       : ' + bill.Campaign__r.Name + '\n' +
            'Billing Month       : ' + bill.BillingMonth__c + '\n';
            if(comments != '' && comments != null) {
                DataInfo += '\n\n';
                DataInfo += comments;
            }
            recordURL = baseUrl + '/' + recordId;
        } else if(sObjectName == 'BillingDetail') {
            if(NotificationTypeName.contains('Cancel')){
                Description = 'This BillingDetail has been Canceled. Please check it.';
            }

            BillingDetail__c billdetail = [
                SELECT MediaPlanDetail__r.Campaign__r.Name, ClientName__c,BillingMonth__c, Month__c, BillingYear__c, ActualCost__c, 
                        BillingYearToShow__c, Media_Name__c, Vendor_Name__c, MediaCommissionForActual__c, AgencyCommissionForActual__c 
                FROM BillingDetail__c
                WHERE Id =: recordId
            ];

            DataInfo =
            'Campaign Name : ' + billdetail.MediaPlanDetail__r.Campaign__r.Name + '\n' +
            'Client        : ' + billdetail.ClientName__c + '\n' +
            'Media         : ' + billdetail.Media_Name__c + '\n' +
            'Vendor        : ' + billdetail.Vendor_Name__c + '\n' +
            'Billing Year  : ' + billdetail.BillingYear__c + '\n' +
            'Billing Month : ' + billdetail.BillingMonth__c + '\n' + 
            'Actual Cost   : ' + (String.valueOf(billdetail.ActualCost__c) == null ? '0' : String.valueOf(billdetail.ActualCost__c).replaceAll('\\B(?=(\\d{3})+(?!\\d))', ',')) + '\n' + 
            'Agency Comm   : ' + (String.valueOf(billdetail.AgencyCommissionForActual__c) == null ? '0' : String.valueOf(billdetail.AgencyCommissionForActual__c).replaceAll('\\B(?=(\\d{3})+(?!\\d))', ',')) + '\n' + 
            'Media  Comm   : ' + (String.valueOf(billdetail.MediaCommissionForActual__c) == null ? '0' : String.valueOf(billdetail.MediaCommissionForActual__c).replaceAll('\\B(?=(\\d{3})+(?!\\d))', ','))  + '\n';

            if(comments != '' && comments != null) {
                DataInfo += '\n\n';
                DataInfo += comments;
            }
            recordURL = baseUrl + '/' + recordId;
        }

        // Create a new custom notification
        Messaging.CustomNotification notification = new Messaging.CustomNotification();

        // Set the contents for the notification
        notification.setTitle(Description);
        notification.setBody(DataInfo);

        // Set the notification type and target
        notification.setNotificationTypeId(notificationType.Id);
        notification.setTargetId(recordId);
        Set<String> recipientsIds = new Set<String>();

        for(String target : targetUsers) {
            recipientsIds.add(target);
        }
       
        // Actually send the notification
        try {
            notification.send(recipientsIds);
            result = 'SUCCESS';
        }
        catch (Exception e) {
            System.debug('Problem sending notification: ' + e.getMessage());
            result = 'FAIL';
        }
        return result;
        
    }


    // @AuraEnabled
    // public static String sendEmail(String EmailAddress,String EmailSubject, String recordId, String sObjectName){
    //     system.debug('sendEmail');
    //     String result = '';
    //     try{
    //         String Description = '';
    //         String DataInfo = '';
    //         String baseUrl = URL.getSalesforceBaseUrl().toExternalForm();
    //         String orderUrl = '';

    //         System.debug('recordId :: ' + recordId);
    //         if(sObjectName == 'Order') {
                
    //             List<Order__c> orderDataInfo = [
    //                 SELECT Id, Name,
    //                     MediaPlanDetail__r.ActualCost__c,
    //                     MediaPlanDetail__r.Campaign__r.Name,
    //                     MediaPlanDetail__r.MediaPlan__r.Media__r.Name,
    //                     MediaPlanDetail__r.Vendor__r.Name,
    //                     MediaPlanDetail__r.BookingYear__c, 
    //                     MediaPlanDetail__r.BookingMonth__c,
    //                     MediaPlanDetail__r.BillingYear__c,
    //                     MediaPlanDetail__r.BillingMonth__c 
    //                 FROM Order__c
    //                 WHERE Id =: recordId 
    //             ];

    //             Description = 'There is an Order Request. Please Check it.';
    //             DataInfo =
    //                 'Order No.     : ' + orderDataInfo[0].Name + '<br/>' +
    //                 'Gross Cost    : ' + orderDataInfo[0].MediaPlanDetail__r.ActualCost__c + '<br/>' +
    //                 'Campaign Name : ' + orderDataInfo[0].MediaPlanDetail__r.Campaign__r.Name + '<br/>' +
    //                 'Media         : ' + orderDataInfo[0].MediaPlanDetail__r.MediaPlan__r.Media__r.Name + '<br/>' +
    //                 'Vendor        : ' + orderDataInfo[0].MediaPlanDetail__r.Vendor__r.Name + '<br/>' +
    //                 'Booking Year  : ' + orderDataInfo[0].MediaPlanDetail__r.BookingYear__c + '<br/>' +
    //                 'Booking Month : ' + orderDataInfo[0].MediaPlanDetail__r.BookingMonth__c + '<br/>' +
    //                 'Billing Year  : ' + orderDataInfo[0].MediaPlanDetail__r.BillingYear__c + '<br/>' +
    //                 'Billing Month : ' + orderDataInfo[0].MediaPlanDetail__r.BillingMonth__c + '<br/>';

    //             orderUrl = baseUrl + '/' + recordId;
    //             System.debug('orderUrl :: ' + orderUrl);
    //             System.debug('orderDataInfo :: ' + orderDataInfo);

    //             //DataInfo = 'Campaign Name : ' + orderList[0].Campaign__r.Name + '<br/>' ;
    //         } else if(sObjectName == 'IO') {

    //         } else if(sObjectName == 'Estimate'){

    //         }
    //         List<EmailTemplate> emailTemplates = new List<EmailTemplate>();

    //         emailTemplates = [SELECT ID, Name, HtmlValue, Subject,Body,DeveloperName, TemplateStyle, TemplateType FROM EmailTemplate WHERE DeveloperName = 'Email_for_Action' LIMIT 1];
    //         if(emailTemplates != null) {
    //             String htmlValues = emailTemplates[0].HtmlValue;
    //             List<String> multiToAddress = new List<String>();
    //             if(EmailAddress.contains(',')) {
    //                 multiToAddress = EmailAddress.split(',');
    //             } else {
    //                 multiToAddress.add(EmailAddress);
    //             }
    //             //String emailsAddress = EmailAddress;
    //             htmlValues = htmlValues.replace('{!Title}', EmailSubject);
    //             htmlValues = htmlValues.replace('{!Description}', Description);
    //             htmlValues = htmlValues.replace('{!DataInfo}', DataInfo);
    //             htmlValues = htmlValues.replace('{!url}', orderUrl);

    //             Messaging.SingleEmailMessage message = new Messaging.SingleEmailMessage();

    //             message.toAddresses = multiToAddress;

    //             message.setSubject('Subject');

    //             message.setHtmlBody(htmlValues);

    //             Messaging.SingleEmailMessage[] messages =new List<Messaging.SingleEmailMessage> {message};

    //             Messaging.SendEmailResult[] results = Messaging.sendEmail(messages);

    //             result = 'SUCCESS';

    //         }
    //     }catch(Exception ex){
    //         system.debug('Error at linE'+ex.getLineNumber()+' Error is'+ex.getMessage());
    //         result = 'FAIL';
    //     }
    //     return result;

    // }

    // @AuraEnabled
    // public static String sendNotification(List<String> targetUsers, String NotificationTypeName, String recordId, String sObjectName){
    //     system.debug('NotificationTypeName' + NotificationTypeName);
    //     String result = '';
    //     CustomNotificationType notificationType = [SELECT Id, DeveloperName 
    //     FROM CustomNotificationType 
    //     WHERE DeveloperName= :NotificationTypeName];

    //     String Description = '';
    //     String DataInfo = '';
    //     String baseUrl = URL.getSalesforceBaseUrl().toExternalForm();
    //     String orderUrl = '';
    //     System.debug('recordId :: ' + recordId);
    //     if(sObjectName == 'Order') {
                
    //         List<Order__c> orderDataInfo = [
    //             SELECT Id, Name,
    //                 MediaPlanDetail__r.ActualCost__c,
    //                 MediaPlanDetail__r.Campaign__r.Name,
    //                 MediaPlanDetail__r.MediaPlan__r.Media__r.Name,
    //                 MediaPlanDetail__r.Vendor__r.Name,
    //                 MediaPlanDetail__r.BookingYear__c, 
    //                 MediaPlanDetail__r.BookingMonth__c,
    //                 MediaPlanDetail__r.BillingYear__c,
    //                 MediaPlanDetail__r.BillingMonth__c 
    //             FROM Order__c
    //             WHERE Id =: recordId 
    //         ];
    //         System.debug('orderDataInfo :: ' + orderDataInfo.size());
    //         Description = 'There is an Order Request. Please Check it.';
    //         DataInfo =
    //             'Order No.     : ' + orderDataInfo[0].Name + '\n' +
    //             'Campaign Name : ' + orderDataInfo[0].MediaPlanDetail__r.Campaign__r.Name + '\n' + 
    //             'Media         : ' + orderDataInfo[0].MediaPlanDetail__r.MediaPlan__r.Media__r.Name + '\n' +
    //             'Vendor        : ' + orderDataInfo[0].MediaPlanDetail__r.Vendor__r.Name + '\n' +
    //             'Booking Year  : ' + orderDataInfo[0].MediaPlanDetail__r.BookingYear__c + '\n' +
    //             'Booking Month : ' + orderDataInfo[0].MediaPlanDetail__r.BookingMonth__c + '\n' +
    //             'Billing Year  : ' + orderDataInfo[0].MediaPlanDetail__r.BillingYear__c + '\n' +
    //             'Billing Month : ' + orderDataInfo[0].MediaPlanDetail__r.BillingMonth__c + '\n' +
    //             'Gross Cost    : ' + orderDataInfo[0].MediaPlanDetail__r.ActualCost__c;

    //         orderUrl = baseUrl + '/' + recordId;
    //         System.debug('orderUrl :: ' + orderUrl);
    //         System.debug('orderDataInfo :: ' + orderDataInfo);

    //         //DataInfo = 'Campaign Name : ' + orderList[0].Campaign__r.Name + '<br/>' ;
    //     } else if(sObjectName == 'IO') {

    //     } else if(sObjectName == 'Estimate'){

    //     }

    //     // Create a new custom notification
    //     Messaging.CustomNotification notification = new Messaging.CustomNotification();

    //     // Set the contents for the notification
    //     notification.setTitle(Description);
    //     notification.setBody(DataInfo);

    //     // Set the notification type and target
    //     notification.setNotificationTypeId(notificationType.Id);
    //     notification.setTargetId(recordId);
    //     Set<String> recipientsIds = new Set<String>();

    //     for(String target : targetUsers) {
    //         recipientsIds.add(target);
    //     }
       
    //     // Actually send the notification
    //     try {
    //         notification.send(recipientsIds);
    //         result = 'SUCCESS';
    //     }
    //     catch (Exception e) {
    //         System.debug('Problem sending notification: ' + e.getMessage());
    //         result = 'FAIL';
    //     }
    //     return result;
        
    // }




   

}