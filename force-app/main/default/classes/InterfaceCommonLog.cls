/**
 * @description       : 
 * @author            : deokjun.kim@sobetec.com
 * @group             : 
 * @last modified on  : 01-30-2024
 * @last modified by  : deokjun.kim@sobetec.com
**/
public with sharing class InterfaceCommonLog {
    public class interfaceLogException extends Exception {}

    public class interfaceLog {
        @AuraEnabled public Interface__c            interfaceId         {get;set;}
        @AuraEnabled public Interface_Class__c      interfaceClass      {get;set;}
        @AuraEnabled public List<String>            errorText           {get;set;}
        @AuraEnabled public Integer                 exceutionTime       {get;set;}
        @AuraEnabled public String                  requestBody         {get;set;}
        @AuraEnabled public String                  requestHeader       {get;set;}
        @AuraEnabled public Integer                 requestSize         {get;set;}
        @AuraEnabled public Datetime                requestTime         {get;set;}        
        @AuraEnabled public String                  responseBody        {get;set;}
        @AuraEnabled public String                  responseHeader      {get;set;}
        @AuraEnabled public Integer                 responseSize        {get;set;}        
        @AuraEnabled public Datetime                responseTime        {get;set;}
        @AuraEnabled public String                  apexJobId           {get;set;}
        @AuraEnabled public String                  status              {get;set;}
        @AuraEnabled public Datetime                batchStartTime      {get;set;}
        @AuraEnabled public Datetime                batchEndTime        {get;set;}
        @AuraEnabled public String                  logText             {get;set;}
        @AuraEnabled public Decimal					dailySequance		{get;set;}
        @AuraEnabled public String					transID				{get;set;}
        @AuraEnabled public Datetime				reqeustDatetime		{get;set;}

        public interfaceLog(){}

        public interfaceLog(String interfaceName, String interfaceClassName){
            List<Interface__c> interfaceList = [SELECT Id FROM Interface__c WHERE Name = :interfaceName LIMIT 1];
            System.debug('interfaceName : ' + interfaceName);
            System.debug('interfaceList : ' + interfaceList);
            if(interfaceList.size() > 0){
                this.interfaceId = interfaceList[0];
            }
            else{
                throw new interfaceLogException('Record does not exist. (Interface__c.Name : ' + interfaceName + ') Create this record !!!');
            }

            List<Interface_Class__c> interfaceClassList = [SELECT Id FROM Interface_Class__c WHERE Name = :interfaceClassName LIMIT 1];
            
            if(interfaceClassList.size() > 0){
                this.interfaceClass = interfaceClassList[0];
            }
            else{
                throw new interfaceLogException('Record does not exist. (Interface_Class__c.Name : ' + interfaceClassName + ') Create this record !!!');
            }            

            this.status = 'SUCSESS';
        }

        public Interface_Log__c convertLog(){
            Interface_Log__c interface_log = new Interface_Log__c();
            interface_log.Interface__c          = this.interfaceId != null ? this.interfaceId.Id : null;
            interface_log.InterfaceClass__c     = this.interfaceClass != null ? this.interfaceClass.Id : null;            
            interface_log.ErrorText__c          = longTextSubString(JSON.serialize(this.errorText), 131072);
            if(interface_log.ErrorText__c != null && interface_log.ErrorText__c != 'null' && interface_log.ErrorText__c != '') this.status = 'ERROR';
            else interface_log.ErrorText__c = null;
            // interface_log.ExceptionTime__c      = this.exceutionTime;
            interface_log.RequestBody__c        = longTextSubString(this.requestBody, 131072);
            interface_log.RequestHeader__c      = longTextSubString(this.requestHeader, 32768);
            interface_log.RequestSize__c        = this.requestSize;
            interface_log.RequestTime__c        = this.requestTime;
            interface_log.ResponseBody__c       = longTextSubString(this.responseBody, 131072);
            interface_log.ResponseHeader__c     = longTextSubString(this.responseHeader, 32768);
            interface_log.ResponseSize__c       = this.responseSize;            
            interface_log.ResponseTime__c       = this.responseTime;            
            interface_log.Status__c             = this.status;
            interface_log.DailySequance__c		= this.dailySequance;
            interface_log.TransID__c 			= this.transID;
            interface_log.RequestDatetime__c	= this.reqeustDatetime;
            return interface_log;
        }

        private String longTextSubString(String value, Integer size){            
            if(value == null) return '';
            return value.length() > size ? value.subString(0, size) : value;
        }
    }

    public void insertLog(List<InterfaceCommonLog.interfaceLog> logList){
        System.debug('inestLog!!!');
        List<Interface_Log__c> insertLogList = new List<Interface_Log__c>();

        // apexJobMap
        List<String> apexJobIdList = new List<String>();

        for(InterfaceCommonLog.interfaceLog log : logList){
            apexJobIdList.add(log.apexJobId);
        }
        
        Map<Id, AsyncApexJob> apexJobMap = new Map<Id, AsyncApexJob>();        
        if(!apexJobIdList.isEmpty()) apexJobMap = new Map<Id, AsyncApexJob>([SELECT Id, ExtendedStatus FROM AsyncApexJob WHERE Id IN:apexJobIdList AND ExtendedStatus != null]);
        System.debug('apexJobMap : ' + apexJobMap);

        for(InterfaceCommonLog.interfaceLog log : logList){
            Interface_Log__c insertLog = log.convertLog();
            if(apexJobMap.get(log.apexJobId) != null){
                insertLog.ErrorText__c = log.longTextSubString(String.valueOf(apexJobMap.get(log.apexJobId).ExtendedStatus + insertLog.ErrorText__c), 131072);
            }            
            insertLogList.add(insertLog);
        }

        if(insertLogList.size() > 0) insert insertLogList;
    }


    
}