/**
 * @description       : 
 * @author            : sangil.park@sobetec.com
 * @group             : 
 * @last modified on  : 08-01-2024
 * @last modified by  : geonsang.park@sobetec.com
**/
global without sharing class IF_SmartBill {
	
    /*
     * @Description
     * 	- 입력한 인증서 비밀번호
     * 
     * @Parameter
     *  - password : 인증서 비밀번호
     */ 
    public static String encrytCertKey(String password){       
        //Blob key 			= Blob.valueOf('sBcertNonStd');
        Blob targetBlob 	= Blob.valueof('sBcertNonStd');
        Blob data 			= Blob.valueOf('a5423458!!');
        return EncodingUtil.base64Encode(Crypto.encryptWithManagedIV('AES128',targetBlob, data));
    }
    
    /*
     * @Description
     * 	- 세금계산서 발행 취소
     * 
     * @Parameter
     *  - reqWrapper : IF Request Wrapper
     */ 
    public static IF_SmartBillWrapper.BillingResWrapper cancelBilling(IF_SmartBillWrapper.BillingCancelReqWrapper reqWrapper){
        IF_SmartBillWrapper.BillingResWrapper res 		= new IF_SmartBillWrapper.BillingResWrapper();
        String interfaceId 								= 'INF_SFDC_SB_0003';        
        String interfaceClassName 						= 'IF_SmartBill';
        InterfaceCommonLog commonlog 					= new InterfaceCommonLog();
        InterfaceCommonLog.interfaceLog interfaceLog 	= new InterfaceCommonLog.interfaceLog(interfaceId, interfaceClassName);
        interfaceLog.requestTime 						= System.now();        
        interfaceLog.transID							= reqWrapper.ConversationId[0];
		InterfaceCommonUtil.ResultMessage resultMssg 	= new InterfaceCommonUtil.ResultMessage();
        try{
            List<Interface__c> IfInfo = [SELECT Category__c, Description__c, EndpointURL__c, HttpMethod__c, IsActive__c, Requirement__c, System__c, Type__c
                                         FROM Interface__c
                                         WHERE Name =: interfaceId];
            
            if(ifInfo.size() > 0){
                Http http 									= new Http();
                HttpRequest request 						= new HttpRequest();
                
                request.setEndpoint(IfInfo[0].EndpointURL__c);
                request.setHeader('Content-Type', 'application/json');
                request.setHeader('Accept', 'application/json');
                request.setMethod('POST'); 
                request.setTimeout(120000);
                request.setBody(Json.serialize(reqWrapper));
                
                System.debug('Request Body : ' + Json.serialize(reqWrapper));
                
                interfaceLog.requestBody 	= Json.serialize(reqWrapper);
                
                HttpResponse response = http.send(request);
                System.debug('response.getStatusCode() : '  + response.getStatusCode());
                System.debug('response.getBody() : '  + response.getBody());
                
                if(response.getStatusCode() == 200){
                    interfaceLog.responseBody   = response.getBody();
                    //interfaceLog.responseHeader = response.headers.toString();
                    interfaceLog.responseTime   = System.now();   
                    
                    res							= (IF_SmartBillWrapper.BillingResWrapper)Json.deserialize(response.getBody(), IF_SmartBillWrapper.BillingResWrapper.class);
                }else{
                    res.ResultCode				= String.valueOf(response.getStatusCode());
                    res.ResultMessage			= response.getBody();
                }
            }
        }catch(Exception e){
            res.ResultCode				= 'Error';
            res.ResultMessage			= e.getMessage();
            
            System.debug('Exception : ' + e.getMessage());
            resultMssg.setError('Error : ' + e.getMessage()  + ', line : ' + e.getLineNumber());                
            interfaceLog.ErrorText = new List<String>();
            interfaceLog.ErrorText.add('Error : ' + e.getMEssage()  + ', line : ' + e.getLineNumber());
        }
        // commonlog.insertLog(new List<InterfaceCommonLog.interfaceLog>{interfaceLog});
        res.logData = interfaceLog;
        
        return res;
    }
    
    
    /*
     * @Description
     * 	- 세금계산서 발행
     * 
     * @Parameter
     *  - reqWrapper : IF Request Wrapper
     */ 
    public static IF_SmartBillWrapper.BillingResWrapper sendBilling(IF_SmartBillWrapper.BillingReqWrapper reqWrapper){
        IF_SmartBillWrapper.BillingResWrapper res 		= new IF_SmartBillWrapper.BillingResWrapper();
        String interfaceId 								= 'INF_SFDC_SB_0002';        
        String interfaceClassName 						= 'IF_SmartBill';
        InterfaceCommonLog commonlog 					= new InterfaceCommonLog();
        InterfaceCommonLog.interfaceLog interfaceLog 	= new InterfaceCommonLog.interfaceLog(interfaceId, interfaceClassName);
        interfaceLog.requestTime 						= System.now();        
        interfaceLog.transID							= reqWrapper.ConversationId[0];
        interfaceLog.dailySequance						= reqWrapper.SequanceNum;
        interfaceLog.reqeustDatetime					= reqWrapper.RequestDateTime;
		InterfaceCommonUtil.ResultMessage resultMssg 	= new InterfaceCommonUtil.ResultMessage();
        try{
            List<Interface__c> IfInfo = [SELECT Category__c, Description__c, EndpointURL__c, HttpMethod__c, IsActive__c, Requirement__c, System__c, Type__c
                                         FROM Interface__c
                                         WHERE Name =: interfaceId];
            if(ifInfo.size() > 0){
                Http http 									= new Http();
                HttpRequest request 						= new HttpRequest();
                
                request.setEndpoint(IfInfo[0].EndpointURL__c);
                request.setHeader('Content-Type', 'application/json');
                request.setHeader('Accept', 'application/json');
                request.setMethod('POST');
                request.setTimeout(120000);
                request.setBody(Json.serialize(reqWrapper));
                
                System.debug('Request Body : ' + Json.serialize(reqWrapper));
                
                interfaceLog.requestBody 	= Json.serialize(reqWrapper);
                
                HttpResponse response = http.send(request);
                System.debug('response.getStatusCode() : '  + response.getStatusCode());
                System.debug('response.getBody() : '  + response.getBody());
                
                if(response.getStatusCode() == 200){
                    interfaceLog.responseBody   = response.getBody();
                    //interfaceLog.responseHeader = response.headers.toString();
                    interfaceLog.responseTime   = System.now();   
                    
                    res							= (IF_SmartBillWrapper.BillingResWrapper)Json.deserialize(response.getBody(), IF_SmartBillWrapper.BillingResWrapper.class);
                }else{
                    res.ResultCode				= String.valueOf(response.getStatusCode());
                    res.ResultMessage			= response.getBody();
                }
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
        
        return res;
    }
    
        /*
     * @Description
     * 	- 세금계산서 재발행
     * 
     * @Parameter
     *  - reqWrapper : IF Request Wrapper
     */ 
    public static IF_SmartBillWrapper.BillingResWrapper reSendBilling(IF_SmartBillWrapper.BillingReqWrapper reqWrapper){
        IF_SmartBillWrapper.BillingResWrapper res 		= new IF_SmartBillWrapper.BillingResWrapper();
        String interfaceId 								= 'INF_SFDC_SB_0004';        
        String interfaceClassName 						= 'IF_SmartBill';
        InterfaceCommonLog commonlog 					= new InterfaceCommonLog();
        InterfaceCommonLog.interfaceLog interfaceLog 	= new InterfaceCommonLog.interfaceLog(interfaceId, interfaceClassName);
        interfaceLog.requestTime 						= System.now();        
        interfaceLog.transID							= reqWrapper.ConversationId[0];
        interfaceLog.dailySequance						= reqWrapper.SequanceNum;
		InterfaceCommonUtil.ResultMessage resultMssg 	= new InterfaceCommonUtil.ResultMessage();
        try{
            List<Interface__c> IfInfo = [SELECT Category__c, Description__c, EndpointURL__c, HttpMethod__c, IsActive__c, Requirement__c, System__c, Type__c
                                         FROM Interface__c
                                         WHERE Name =: interfaceId];
            if(ifInfo.size() > 0){
                Http http 									= new Http();
                HttpRequest request 						= new HttpRequest();
                
                request.setEndpoint(IfInfo[0].EndpointURL__c);
                request.setHeader('Content-Type', 'application/json');
                request.setHeader('Accept', 'application/json');
                request.setMethod('POST');
                request.setTimeout(120000);
                request.setBody(Json.serialize(reqWrapper));
                
                System.debug('Request Body : ' + Json.serialize(reqWrapper));
                
                interfaceLog.requestBody 	= Json.serialize(reqWrapper);
                
                HttpResponse response = http.send(request);
                System.debug('response.getStatusCode() : '  + response.getStatusCode());
                System.debug('response.getBody() : '  + response.getBody());
                
                if(response.getStatusCode() == 200){
                    interfaceLog.responseBody   = response.getBody();
                    //interfaceLog.responseHeader = response.headers.toString();
                    interfaceLog.responseTime   = System.now();   
                    
                    res							= (IF_SmartBillWrapper.BillingResWrapper)Json.deserialize(response.getBody(), IF_SmartBillWrapper.BillingResWrapper.class);
                }else{
                    res.ResultCode				= String.valueOf(response.getStatusCode());
                    res.ResultMessage			= response.getBody();
                }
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
        
        return res;
    }
    /*
     * @Description 
     * 	- 세금계산서 Preview 양식 Inbound Interface
     * 
     */ 
    public static IF_SmartBillWrapper.PreviewResWrapper getBillingPreview(){
        IF_SmartBillWrapper.PreviewResWrapper res		= new IF_SmartBillWrapper.PreviewResWrapper();
        String interfaceId 								= 'INF_SFDC_SB_0001';        
        String interfaceClassName 						= 'IF_SmartBill';
        InterfaceCommonLog commonlog 					= new InterfaceCommonLog();
        InterfaceCommonLog.interfaceLog interfaceLog 	= new InterfaceCommonLog.interfaceLog(interfaceId, interfaceClassName);
        interfaceLog.requestTime 						= System.now();        
		InterfaceCommonUtil.ResultMessage resultMssg 	= new InterfaceCommonUtil.ResultMessage();
        
        try{
            List<Interface__c> IfInfo = [SELECT Category__c, Description__c, EndpointURL__c, HttpMethod__c, IsActive__c, Requirement__c, System__c, Type__c
                                         FROM Interface__c
                                         WHERE Name =: interfaceId];
            if(ifInfo.size() > 0){
                Http http 									= new Http();
                HttpRequest request 						= new HttpRequest();
                IF_SmartBillWrapper.PreviewReqWrapper pw 	= new IF_SmartBillWrapper.PreviewReqWrapper();
                
                
                request.setEndpoint(IfInfo[0].EndpointURL__c);
                request.setHeader('Content-Type', 'application/json');
                request.setHeader('Accept', 'application/json');
                request.setMethod('POST');
                request.setTimeout(120000);
                request.setBody(Json.serialize(pw));
                System.debug('Request Body : ' + Json.serialize(pw));
                
                interfaceLog.requestBody 	= Json.serialize(pw);
                
                HttpResponse response = http.send(request);
                System.debug('response.getStatusCode() : '  + response.getStatusCode());
                System.debug('response.getBody() : '  + response.getBody());
                
                if(response.getStatusCode() == 200){
                    interfaceLog.responseBody   = response.getBody();
                    //interfaceLog.responseHeader = response.headers.toString();
                    interfaceLog.responseTime   = System.now();   
                    
                    res 						= (IF_SmartBillWrapper.PreviewResWrapper)Json.deserialize(response.getBody(), IF_SmartBillWrapper.PreviewResWrapper.Class);
                }else{
                    res.ResultCode				= String.valueOf(response.getStatusCode());
                    res.ResultMessage			= response.getBody();
                }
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
        
        return res;
        
    }
    
    /*
     * @Description
     * 	- Interface 참조키 생성을 위한 Sequance Number Getter
     * 
     * @Param
     * 	- interfaceID 	: Callout 할 IF ID
     *  - length	 	: Sequance Number 자리수
     * 
     */ 
    public static String getSequanceNumber(String interfaceID, Integer length, Datetime requestDatetime){
        String sqNumber = '';
        List<Interface_Log__c> ifLogs = [SELECT ID, DailySequance__c 
                                         FROM Interface_Log__c
                                         WHERE RequestDatetime__c >=: requestDatetime.addHours(-9)
                                         AND RequestDatetime__c <: requestDatetime.addDays(1).addHours(-9)
                                         AND Interface__r.Name =: interfaceID
                                         Order by DailySequance__c desc];
        
        System.debug(ifLogs.size());
        
        
        if(ifLogs.size() == 0){
            for(Integer i = 0; i < length - 1; i ++){
                sqNumber += '0';
            }
            sqNumber += '1';
        }else{
            for(Integer i = 0; i < length - String.valueOf(ifLogs[0].DailySequance__c +1).Length(); i ++){
                sqNumber += '0';
            }
            sqNumber += ifLogs[0].DailySequance__c == null ? '0' : String.valueOf(ifLogs[0].DailySequance__c + 1);
        }
        system.debug('sqNumber : ' + sqNumber);
        return sqNumber;
    }
    
    /*
     * @Description 
     * 	- IF Transaction ID 추출을 위한 Method
     * 
     * @Param
     * 	- Action : IF Short Desc
     */ 
    public static String getMessageId(String Action){
        return 'GROUPM-' + Action + '-' + generateRandomString(16 - Action.length());
    }
    
    /*
     * @Description 
     * 	- 난수 생성을 위한 Method
     * 
     * @Param
     * 	- len : 난수 길이
     */ 
    private static String generateRandomString(Integer len) {
        final String chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789abcdefghijklmnopqrstuvwxyz';
        String randStr = '';
        while (randStr.length() < len) {
            Integer idx = Math.mod(Math.abs(Crypto.getRandomInteger()), chars.length());
            randStr += chars.substring(idx, idx+1);
        }
        return randStr; 
    }






    // public static IF_SmartBillWrapper.TestResWrapper test(){
    //     InterfaceVariable__mdt gmInfo 	= [SELECT Id, DeveloperName, isSandbox__c, SmartBillDomain__c, GroupMBusinessNumber__c, GroupMName__c, GroupMIndustry__c, GroupMIndustryDetail__c, 
    //                                                SmartBillAuthToken__c, GroupMAddress__c, GroupMCertNumber__c, GroupMCode__c 
    //                                                FROM InterfaceVariable__mdt 
    //                                                WHERE isSandbox__c =: true LIMIT 1];

    //     IF_SmartBillWrapper.TestReqWrapper ifWrapper = new IF_SmartBillWrapper.TestReqWrapper(gmInfo.GroupMBusinessNumber__c);
    //     ifWrapper.AuthToken	        = gmInfo.SmartBillAuthToken__c;
    //     ifWrapper.SearchFromDate    = '2024-03-01';
    //     ifWrapper.SearchToDate		= '2024-03-31';
    //     ifWrapper.RepoTypeCode		= 'AR';
    //     IF_SmartBillWrapper.TestResWrapper res 		= new IF_SmartBillWrapper.TestResWrapper();
	// 	InterfaceCommonUtil.ResultMessage resultMssg 	= new InterfaceCommonUtil.ResultMessage();
    //     try{
    //         Http http 									= new Http();
    //         HttpRequest request 						= new HttpRequest();
            
    //         request.setEndpoint('http://demoapi.smartbill.co.kr/sb-api/request/');            
    //         request.setHeader('Content-Type', 'application/json');
    //         request.setHeader('Accept', 'application/json');
    //         request.setMethod('POST'); 
    //         request.setBody(Json.serialize(ifWrapper));
            
    //         HttpResponse response = http.send(request);
    //         if(response.getStatusCode() == 200){
    //             system.debug(response.getBody());
    //             res							= (IF_SmartBillWrapper.TestResWrapper)Json.deserialize(response.getBody(), IF_SmartBillWrapper.TestResWrapper.class);
    //             Map<String, List<Map<String,String>>>  result = res.ResultDataSet;
    //             List<Map<String, String>> tables = result.get('Table');
    //             System.debug(tables);
    //             System.debug(result);
    //             System.debug(tables[0].keySet());
    //             if(ifWrapper.RepoTypeCode == 'AR'){
    //                 System.debug('BYR_COM_NAME' + tables[0].get('BYR_COM_NAME'));
    //                 System.debug('BRK_COM_NAME' + tables[0].get('BRK_COM_NAME'));                    
    //                 System.debug('BYR_COM_REGNO' + tables[0].get('BYR_COM_REGNO'));
    //                 System.debug('DIRECTION' + tables[0].get('DIRECTION'));
    //                 System.debug('DTI_STATUS' + tables[0].get('DTI_STATUS'));
    //                 System.debug('DTI_TYPE' + tables[0].get('DTI_TYPE'));
    //                 System.debug('DTI_WDAY' + tables[0].get('DTI_WDAY'));
    //                 System.debug('ETC_PCS_NO' + tables[0].get('ETC_PCS_NO'));
    //                 System.debug('ISSUE_ID' + tables[0].get('ISSUE_ID'));
    //                 System.debug('NTS_SEND_STATUS' + tables[0].get('NTS_SEND_STATUS'));
    //                 System.debug('SUP_AMT' + tables[0].get('SUP_AMT'));
    //                 System.debug('SUP_EMAIL' + tables[0].get('SUP_EMAIL'));                    
    //                 System.debug('TOT_AMT' + tables[0].get('TOT_AMT'));
    //                 System.debug('TAX_AMT' + tables[0].get('TAX_AMT'));
    //                 System.debug('SUP_AMT' + tables[0].get('SUP_AMT'));
    //                 System.debug('ORI_ISSUE_ID' + tables[0].get('ORI_ISSUE_ID'));
    //                 System.debug('TAX_DEMAND' + tables[0].get('TAX_DEMAND'));
    //             }else{                    
    //                 System.debug('DIRECTION' + tables[0].get('DIRECTION'));
    //                 System.debug('DTI_STATUS' + tables[0].get('DTI_STATUS'));
    //                 System.debug('DTI_TYPE' + tables[0].get('DTI_TYPE'));
    //                 System.debug('DTI_WDAY' + tables[0].get('DTI_WDAY'));
    //                 System.debug('ETC_PCS_NO' + tables[0].get('ETC_PCS_NO'));
    //                 System.debug('ISSUE_ID' + tables[0].get('ISSUE_ID'));
    //                 System.debug('NTS_SEND_STATUS' + tables[0].get('NTS_SEND_STATUS'));
    //                 System.debug('SUP_AMT' + tables[0].get('SUP_AMT'));
    //                 System.debug('SUP_COM_NAME' + tables[0].get('SUP_COM_NAME'));
    //                 System.debug('SUP_COM_REGNO' + tables[0].get('SUP_COM_REGNO'));
    //                 System.debug('BYR_EMAIL' + tables[0].get('BYR_EMAIL'));                    
    //                 System.debug('TOT_AMT' + tables[0].get('TOT_AMT'));
    //                 System.debug('TAX_AMT' + tables[0].get('TAX_AMT'));
    //                 System.debug('SUP_AMT' + tables[0].get('SUP_AMT'));
    //                 System.debug('ORI_ISSUE_ID' + tables[0].get('ORI_ISSUE_ID'));
    //             }
                
    //         }else{
    //             res.ResultCode				= String.valueOf(response.getStatusCode());
    //             res.ResultMessage			= response.getBody();
    //         }
    //     }catch(Exception e){
    //         res.ResultCode				= 'Error';
    //         res.ResultMessage			= e.getMessage();
            
    //         System.debug('Exception : ' + e.getMessage());
    //         resultMssg.setError('Error : ' + e.getMessage()  + ', line : ' + e.getLineNumber());                
    //     }
        
    //     return res;
    // }
    
}