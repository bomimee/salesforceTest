/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 10-10-2025
 * @last modified by  : JangJunHee
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   04-02-2024   geonsang.park@sobetec.com   Initial Version
**/
public with sharing class SmartBillDataBRKBatch implements Database.Batchable<Map<String,String>>, Database.AllowsCallouts {
    public static HttpCalloutMock mock = null;
    SearchSmartBill_InfoController.MDSWrapper ifWrapper = new SearchSmartBill_InfoController.MDSWrapper();        

    public List<Map<String, String>> start(Database.BatchableContext BC){
        DateTime today = System.now();        
        DateTime agoDate = today.addDays(1).addMonths(-1);
        String startDate = agoDate.format('yyyy-MM-dd');
        String endDate = today.format('yyyy-MM-dd');        
        
        this.ifWrapper.searchFromDate    = startDate;
        this.ifWrapper.searchToDate		= endDate;        
        String interfaceId 								= 'INF_SFDC_MDS_0001';        
        String interfaceClassName 						= 'IF_MDS_Request';
        InterfaceCommonLog commonlog 					= new InterfaceCommonLog();
        InterfaceCommonLog.interfaceLog interfaceLog 	= new InterfaceCommonLog.interfaceLog(interfaceId, interfaceClassName);
        interfaceLog.requestTime 						= System.now();
                
        SearchSmartBill_InfoController.MDSResWrapper res 		= new SearchSmartBill_InfoController.MDSResWrapper();
		InterfaceCommonUtil.ResultMessage resultMssg 	= new InterfaceCommonUtil.ResultMessage();

        List<Map<String, String>> tables = new List<Map<String, String>>();

        try{
            Http http 									= new Http();
            HttpRequest request 						= new HttpRequest();
            List<Interface__c> IfInfo = [SELECT Category__c, Description__c, EndpointURL__c, HttpMethod__c, IsActive__c, Requirement__c, System__c, Type__c
                                         FROM Interface__c
                                         WHERE Name =: interfaceId];

            request.setEndpoint(IfInfo[0].EndpointURL__c);            
            request.setHeader('Content-Type', 'application/json');
            request.setHeader('Accept', 'application/json');
            request.setMethod(IfInfo[0].HttpMethod__c);
            request.setBody(Json.serialize(this.ifWrapper));            
            
            HttpResponse response;
            
            interfaceLog.requestBody = Json.serialize(this.ifWrapper);
            
            if(Test.isRunningTest() && (mock!=null)){
                response = mock.respond(request);
            }else{
                response = http.send(request);            
            }
            if(response.getStatusCode() == 200){
                interfaceLog.responseBody   = response.getBody();

                interfaceLog.responseTime   = System.now();  
                system.debug(response.getBody());
                res							= (SearchSmartBill_InfoController.MDSResWrapper)Json.deserialize(response.getBody(), SearchSmartBill_InfoController.MDSResWrapper.class);
                Map<String, List<Map<String,String>>> result = res.ResultDataSet;
                tables                      = result.get('BRK');
            }

        }catch(Exception e){
            res.ResultCode				= 'Error';
            res.ResultMessage			= e.getMessage();
            
            System.debug('Exception : ' + e.getMessage());
            resultMssg.setError('Error : ' + e.getMessage()  + ', line : ' + e.getLineNumber());     
            interfaceLog.ErrorText = new List<String>();
            interfaceLog.ErrorText.add('Error : ' + e.getMEssage()  + ', line : ' + e.getLineNumber());           
        }
        commonlog.insertLog(new List<InterfaceCommonLog.interfaceLog>{interfaceLog});
        System.debug(res);

        return tables;
    }

    public void execute(Database.BatchableContext BC, List<Map<String,String>> scope){

        try{

            List<Map<String, String>> tables = scope;
            
            Map<String, Schema.SObjectField> apiFieldMap = Schema.SmartBill_Info__c.SObjectType.getDescribe().fields.getMap();
            Map<String, String> fieldMap = new Map<String, String>();
            for(String apiName : apiFieldMap.keySet()){
                Schema.SObjectField fieldResult = apiFieldMap.get(apiName);
                for(String field : tables[0].keySet()){
                    if(fieldResult.getDescribe().getLabel().equals(field)){
                        fieldMap.put(field, apiName);
                    }
                }
            }
            
            List<SmartBill_Info__c> sbiList = new List<SmartBill_Info__c>();                    
            for(Map<String, String> table : tables){
                SmartBill_Info__c sbi = new SmartBill_Info__c();
                for(String key : fieldMap.keySet()){
                    sbi.put(fieldMap.get(key), table.get(key));
                }                        
                sbiList.add(sbi);
            }

            List<String> issueIdList = new List<String>();
            List<String> conversationIdList = new List<String>();
            for (SmartBill_Info__c sbi : sbiList) {
                issueIdList.add(sbi.ISSUE_ID__c);
                conversationIdList.add(sbi.ETC_PCS_NO__c);
            }   
            
            List<SmartBill_Info__c> insertSbiList = new List<SmartBill_Info__c>();
            List<SmartBill_Info__c> newSbiList = new List<SmartBill_Info__c>();
            Map<String, SmartBill_Billing__c> smartBillBillingMap = new Map<String, SmartBill_Billing__c>();
            Map<String, SmartBill_Info__c> sbiDupListMap = new Map<String, SmartBill_Info__c>();
            for(SmartBill_Info__c sb : [
                SELECT Id, ISSUE_ID__c 
                FROM SmartBill_Info__c 
                WHERE ISSUE_ID__c IN : issueIdList
            ]) {
                sbiDupListMap.put(sb.ISSUE_ID__c, sb);
            }

            for(SmartBill_Billing__c sb : [
                SELECT Id, ConversationId__c 
                FROM SmartBill_Billing__c
                WHERE ConversationId__c IN : conversationIdList
            ]) {
                smartBillBillingMap.put(sb.ConversationId__c, sb);
            }

            Map<String, BillingDetail__c> billingDetailMap = new Map<String, BillingDetail__c>();
            for(BillingDetail__c bd : [
                SELECT Id, ACBillingNumber__c, MCBillingNumber__c, GCBillingNumber__c, ACBillingNumberFinal__c, MCBillingNumberFinal__c, GCBillingNumberFinal__c 
                FROM BillingDetail__c 
                WHERE (
                        ACRequestDate__c != null 
                        OR GCRequestDate__c != null 
                        OR MCRequestDate__c != null
                    )
                    AND (
                        ACBillingNumber__c IN : issueIdList
                        OR MCBillingNumber__c IN : issueIdList
                        OR GCBillingNumber__c IN : issueIdList
                        OR ACBillingNumberFinal__c IN : issueIdList
                        OR MCBillingNumberFinal__c IN : issueIdList
                        OR GCBillingNumberFinal__c IN : issueIdList
                    )
            ]) {
                billingDetailMap.put(bd.ACBillingNumber__c, bd);
                billingDetailMap.put(bd.MCBillingNumber__c, bd);
                billingDetailMap.put(bd.GCBillingNumber__c, bd);
                billingDetailMap.put(bd.ACBillingNumberFinal__c, bd);
                billingDetailMap.put(bd.MCBillingNumberFinal__c, bd);
                billingDetailMap.put(bd.GCBillingNumberFinal__c, bd);
            }

            for(SmartBill_Info__c sbi : sbiList) {
                if(!billingDetailMap.isEmpty()) {
                    if(billingDetailMap.containsKey(sbi.ISSUE_ID__c)) {
                        sbi.Billing_Detail__c = billingDetailMap.get(sbi.ISSUE_ID__c).Id;
                    }
                }
            
                if(!smartBillBillingMap.isEmpty()) {
                    if(smartBillBillingMap.containsKey(sbi.ETC_PCS_NO__c)) {
                        sbi.SmartBill_Billing__c = smartBillBillingMap.get(sbi.ETC_PCS_NO__c).Id;
                    }
                }

                if(!sbiDupListMap.isEmpty()){
                    if(!sbiDupListMap.containsKey(sbi.ISSUE_ID__c)){
                        insertSbiList.add(sbi);        
                    }
                }else{                            
                    newSbiList.add(sbi);                            
                }
            }
            
            if(!insertSbiList.isEmpty()){
                insert insertSbiList;
            }else{
                if(!newSbiList.isEmpty()){
                    insert newSbiList;
                }
            }
            
        }catch(Exception e){
            String interfaceId 								= 'INF_SFDC_MDS_0001';        
            String interfaceClassName 						= 'IF_MDS_Request';
            InterfaceCommonLog commonlog 					= new InterfaceCommonLog();

            InterfaceCommonLog.interfaceLog interfaceLog 	= new InterfaceCommonLog.interfaceLog(interfaceId, interfaceClassName);
            interfaceLog.requestTime 						= System.now();
            interfaceLog.requestBody                        = Json.serialize(this.ifWrapper);
            interfaceLog.responseBody                       = Json.serialize(scope);

            InterfaceCommonUtil.ResultMessage resultMssg 	= new InterfaceCommonUtil.ResultMessage();

            System.debug('Exception : ' + e.getMessage());
            resultMssg.setError('Error : ' + e.getMessage()  + ', line : ' + e.getLineNumber());     
            interfaceLog.ErrorText = new List<String>();
            interfaceLog.ErrorText.add('Error : ' + e.getMEssage()  + ', line : ' + e.getLineNumber());
            
            commonlog.insertLog(new List<InterfaceCommonLog.interfaceLog>{interfaceLog});
        }
    }

    public void finish(Database.BatchableContext BC){
        
    }
}