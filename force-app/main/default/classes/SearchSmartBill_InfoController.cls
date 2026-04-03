/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 07-31-2024
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   03-08-2024   geonsang.park@sobetec.com   Initial Version
**/
public without sharing class SearchSmartBill_InfoController {    

    public static HttpCalloutMock mock = null;

    @AuraEnabled
    public static Object CallSmartBill(String startDate, String endDate, String searchType){
        return CallSmartBillAPI(startDate,endDate,searchType);
    }    
    
    public static Object CallSmartBillAPI(String startDate, String endDate, String searchType){
        MDSWrapper ifWrapper = new MDSWrapper();        
        ifWrapper.searchFromDate    = startDate;
        ifWrapper.searchToDate		= endDate;
        ifWrapper.reportTypeCode	= searchType;
        String interfaceId 								= 'INF_SFDC_MDS_0001';        
        String interfaceClassName 						= 'IF_MDS_Request';
        InterfaceCommonLog commonlog 					= new InterfaceCommonLog();
        InterfaceCommonLog.interfaceLog interfaceLog 	= new InterfaceCommonLog.interfaceLog(interfaceId, interfaceClassName);
        interfaceLog.requestTime 						= System.now();
                
        MDSResWrapper res 		= new MDSResWrapper();
		InterfaceCommonUtil.ResultMessage resultMssg 	= new InterfaceCommonUtil.ResultMessage();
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
            request.setBody(Json.serialize(ifWrapper));            
            
            HttpResponse response;
            
            interfaceLog.requestBody = Json.serialize(ifWrapper);
            
            if(Test.isRunningTest() && (mock!=null)){
                response = mock.respond(request);
            }else{
                response = http.send(request);            
            }
            if(response.getStatusCode() == 200){
                interfaceLog.responseBody   = response.getBody();
                
                interfaceLog.responseTime   = System.now();  
                system.debug(response.getBody());
                res							= (MDSResWrapper)Json.deserialize(response.getBody(), MDSResWrapper.class);
                Map<String, List<Map<String,String>>> result = res.ResultDataSet;
                List<Map<String, String>> tables = result.get(searchType);
                Set<String> conId = new Set<String>();
                for(Map<String, String> table : tables){
                    conId.add(table.get('ETC_PCS_NO'));
                }
                System.debug('conId ::: ' + conId);
                // 리스폰 받는 라벨과 오브젝트의 라벨이 동일하도록 오브젝트의 필드를 생성함.
                // 오브젝트의 필드, 라벨을 맵으로 담아놓고, 불필요한 값을 제거하기 위해 오브젝트의 라벨과 리스폰받은 값의 라벨과 같을 시 해당하는 라벨명과 ApiName을 새로운 맵에 담음
                if(tables.size() > 0){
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
                    List<SmartBill_Info__c> beforeSbiList = [SELECT Id, Name, BYR_COM_NAME__c, BYR_COM_REGNO__c, Billing_Detail__c, DIRECTION__c, DTI_WDAY__c, ETC_PCS_NO__c, ISSUE_ID__c,
                                                                    NTS_SEND_STATUS__c, DTI_WDAY_Change__c, SUP_COM_NAME__c, SUP_COM_REGNO__c, SUP_EMAIL__c, Billing_Detail_NO__c,
                                                                    SmartBill_Billing__c, REPORT_TYPE_CODE__c, IS_ARAP__c, PUBLISH_WDAY__c, APPROVAL_WDAY__c, SUP_BIZ_PLACE_CODE__c, 
                                                                    SUP_REP_NAME__c, BYR_BIZ_PLACE_CODE__c, BYR_REP_NAME__c, BYR_REP_NAME2__c, BRK_COM_REGNO__c, BRK_COM_NAME__c, 
                                                                    BRK_BIZ_PLACE_CODE__c, BRK_REP_NAME__c, TAX_TYPE__c, PURPOSE_CODE__c, DOC_STATUS__c, DESCRIPTION1__c, 
                                                                    DESCRIPTION2__c, DESCRIPTION3__c, VOL_NO__c, PAGE_NO__c, SERIAL_NO__c, ATTACHED_TRADE_DOC__c, PRINT_STATUS__c, 
                                                                    ATTACHED_FILE__c, MEMBER_TYPE__c, AMEND_REASON__c, NTS_PROCESS_STATUS__c, SUP_AMT__c, TOT_AMT__c, TAX_AMT__c 
                                                            FROM SmartBill_Info__c WHERE ETC_PCS_NO__c IN :conId];
                    // 리스폰 받은 리스트맵의 값을 순회하여 동일한 키값을 통해 ApiName과 Value값을 오브젝트를 생성 한 뒤 List에 담음
                    for(Map<String, String> table : tables){
                        SmartBill_Info__c sbi = new SmartBill_Info__c();
                        for(String key : fieldMap.keySet()){
                            sbi.put(fieldMap.get(key), table.get(key));
                        }
                        
                        for(SmartBill_Info__c existSbi : beforeSbiList){
                            if(existSbi.ISSUE_ID__c == sbi.ISSUE_ID__c){
                                sbi.Id = existSbi.Id;
                                break;
                            }
                        }
                        sbiList.add(sbi);
                    }
                    
                    List<SmartBill_Info__c> insertSbiList = new List<SmartBill_Info__c>();                    
                    Map<String, SmartBill_Billing__c> smartBillBillingMap = new Map<String, SmartBill_Billing__c>();
                    
                    // SmartBill_Billing__c에 있는 ConversationId를 키값으로 레코드를 담아놓음
                    for(SmartBill_Billing__c sb : [SELECT Id, ConversationId__c FROM SmartBill_Billing__c]) {
                        smartBillBillingMap.put(sb.ConversationId__c, sb);
                    }
                    Map<String, BillingDetail__c> billingDetailMap = new Map<String, BillingDetail__c>();
                    // 위와 마찬가지로 BillingDetail__c에 있는 승인번호(BillingNumber)를 키값으로 설정하고 레코드를 담아놓음(중복되더라도 결국 동일한 BillingDetail의 Id값만 필요하니 상관없음)
                    for(BillingDetail__c bd : [SELECT Id, ACBillingNumber__c, MCBillingNumber__c, GCBillingNumber__c, ACBillingNumberFinal__c, MCBillingNumberFinal__c, GCBillingNumberFinal__c FROM BillingDetail__c WHERE ACRequestDate__c != null OR GCRequestDate__c != null OR MCRequestDate__c != null]) {
                        billingDetailMap.put(bd.ACBillingNumber__c, bd);
                        billingDetailMap.put(bd.MCBillingNumber__c, bd);
                        billingDetailMap.put(bd.GCBillingNumber__c, bd);
                        billingDetailMap.put(bd.ACBillingNumberFinal__c, bd);
                        billingDetailMap.put(bd.MCBillingNumberFinal__c, bd);
                        billingDetailMap.put(bd.GCBillingNumberFinal__c, bd);
                    }
                    // 위에 SmartBill_Info를 담아놓은 리스트를 순회
                    for(SmartBill_Info__c sbi : sbiList) {
                        // BillingDetailMap에 있는 key값이 SmartBill_Info 오브젝트에 있는 ISSUE_ID값을 키값으로 확인하여 동일한 키값을 가지고 있으면
                        // BillingDetail.Id를 SmartBill_Info 오브젝트에 추가
                        if(!billingDetailMap.isEmpty()) {
                            if(billingDetailMap.containsKey(sbi.ISSUE_ID__c)) {
                                sbi.Billing_Detail__c = billingDetailMap.get(sbi.ISSUE_ID__c).Id;
                            }
                        }
                        // 위와 동일하게 SmartBill_Billing오브젝트의 Id값을 ConversationID를 키값으로 찾아와서 추가
                        if(!smartBillBillingMap.isEmpty()) {
                            if(smartBillBillingMap.containsKey(sbi.ETC_PCS_NO__c)) {
                                sbi.SmartBill_Billing__c = smartBillBillingMap.get(sbi.ETC_PCS_NO__c).Id;
                            }
                        }

                        insertSbiList.add(sbi);
                    }
                    
                    if(!insertSbiList.isEmpty()){
                        upsert insertSbiList;
                    }
                    
                }
            }else{
                res.ResultCode				= String.valueOf(response.getStatusCode());                
                res.ResultMessage			= response.getBody();
                System.debug(res);
            }            
        }catch(Exception e){
            res.ResultCode				= 'Error';
            res.ResultMessage			= e.getMessage();
            
            System.debug('Exception : ' + e.getMessage());
            resultMssg.setError('Error : ' + e.getMessage()  + ', line : ' + e.getLineNumber());     
            interfaceLog.ErrorText = new List<String>();
            interfaceLog.ErrorText.add('Error : ' + e.getMEssage()  + ', line : ' + e.getLineNumber());           
        }
        SmartBillDocStatusCheckBatch batch = new SmartBillDocStatusCheckBatch();
        Database.executeBatch(batch, 1);
        commonlog.insertLog(new List<InterfaceCommonLog.interfaceLog>{interfaceLog});
        System.debug(res);
        return JSON.deserializeUntyped(interfaceLog.responseBody);
    }

    @auraEnabled
    public static DateTime getUpdateDate(){
        String interfaceId 								= 'INF_SFDC_MDS_0001';        
        Interface_Log__c ifLog = [SELECT  Id,Name, CreatedDate, LastModifiedDate, SystemModstamp,  Interface__c, Status__c 
                                    FROM Interface_Log__c 
                                    WHERE Interface__r.Name =:interfaceId AND Status__c = 'Sucsess'
                                    ORDER BY CreatedDate DESC 
                                    LIMIT 1];
        System.debug('ifLog.CreatedDate ::: ' + ifLog.CreatedDate);
        return ifLog.CreatedDate;
    }

    @auraEnabled
    public static List<SmartBill_Info__c> getData(String searchType, String startDate, String endDate){
        // 
        List<SmartBill_Info__c> sbiList = [SELECT Id, Name, BYR_COM_NAME__c, BYR_COM_REGNO__c, TAX_AMT__c, TOT_AMT__c, SUP_AMT__c, Billing_Detail__c, DIRECTION__c, DTI_WDAY__c, ETC_PCS_NO__c, ISSUE_ID__c,
                                                NTS_SEND_STATUS__c, SUP_COM_NAME__c, SUP_COM_REGNO__c,  SmartBill_Billing__c, REPORT_TYPE_CODE__c, Billing_Detail__r.Name, Billing_Detail__r.Billing__r.Name,
                                                IS_ARAP__c, PUBLISH_WDAY__c, APPROVAL_WDAY__c, SUP_BIZ_PLACE_CODE__c, SUP_REP_NAME__c, BYR_BIZ_PLACE_CODE__c, BYR_REP_NAME__c,
                                                BYR_REP_NAME2__c, BRK_COM_REGNO__c, BRK_COM_NAME__c, BRK_BIZ_PLACE_CODE__c, BRK_REP_NAME__c, TAX_TYPE__c, PURPOSE_CODE__c, DOC_STATUS__c,
                                                DESCRIPTION1__c, DESCRIPTION2__c, DESCRIPTION3__c, VOL_NO__c, PAGE_NO__c, SERIAL_NO__c, ATTACHED_TRADE_DOC__c, PRINT_STATUS__c,
                                                ATTACHED_FILE__c, MEMBER_TYPE__c, AMEND_REASON__c, NTS_PROCESS_STATUS__c
                                            FROM SmartBill_Info__c
                                            WHERE REPORT_TYPE_CODE__c = :searchType AND (DTI_WDAY__c >= :startDate AND DTI_WDAY__c <= :endDate) AND (DOC_STATUS__c != '취소완료')
                                            ORDER BY DTI_WDAY__c DESC, PUBLISH_WDAY__c DESC, APPROVAL_WDAY__c DESC NULLS LAST];

        return sbiList;
    }

    @AuraEnabled
    public static Integer getRowsPerPageFromKey(String key) {
        return Commons.getRowsPerPageFromKey(key);
    }

    @auraEnabled
    public static List<SmartBill_Info__c> getSearchData(String startDate, String endDate, String searchBilling, String searchBillingDetail,
                                                        String supComRegNo, String supComName, String byrComRegNo, String byrComName, String searchType,
                                                        String trusteeName, String docStatus, String isOrderBy, String purposeCode){
                                                            
        List<SmartBill_Info__c> returnObjectList = new List<SmartBill_Info__c>();
        System.debug('startDate :: ' + startDate);
        System.debug('endDate :: ' + endDate);
        System.debug('searchBilling :: ' + searchBilling);
        System.debug('searchBillingDetail :: ' + searchBillingDetail);
        System.debug('supComRegNo :: ' + supComRegNo);
        System.debug('supComName :: ' + supComName);
        System.debug('byrComRegNo :: ' + byrComRegNo);
        System.debug('byrComName :: ' + byrComName);
        System.debug('searchType :: ' + searchType);
        System.debug('trusteeName :: ' + trusteeName);
        System.debug('docStatus :: ' + docStatus);
        System.debug('purposeCode :: ' + purposeCode);
        if(String.isNotBlank(isOrderBy)){
            isOrderBy = isOrderBy.removeEnd(', ');
        }

        String strSql = 'SELECT ';
        strSql += getBasicQuery();
        strSql += '\n FROM ';
        strSql += '\n SmartBill_Info__c ';
        strSql += getQueryCondition(startDate,endDate,searchBilling, searchBillingDetail, supComRegNo, supComName, byrComRegNo, byrComName, searchType, trusteeName, docStatus, purposeCode);
        if(String.isNotBlank(isOrderBy)){
            strSql += '\n ORDER BY ' + isOrderBy + ' NULLS LAST';
        }else{
            strSql += '\n ORDER BY DTI_WDAY__c DESC, PUBLISH_WDAY__c DESC, APPROVAL_WDAY__c DESC NULLS LAST' ;
        }        
        List<SmartBill_Info__c> sbiList = Database.query(strSql);
        System.debug('sbiList:::: ' + sbiList);
        return sbiList;

    }

    private static String getBasicQuery(){
        String strSql = '\n     Id, Name, ';
        // 
        strSql += '\n   BYR_COM_NAME__c, BYR_COM_REGNO__c, Billing_Detail__c, DIRECTION__c, DTI_WDAY__c, ETC_PCS_NO__c, ISSUE_ID__c, NTS_SEND_STATUS__c, ';    
        strSql += '\n   Billing_Detail__r.Billing__r.Name, Billing_Detail__r.Billing__c, Billing_Detail__r.Name, SUP_COM_NAME__c, SUP_COM_REGNO__c, ';
        strSql += '\n   SmartBill_Billing__r.billingType__c, BYR_REP_NAME__c, BYR_REP_NAME2__c, BRK_COM_REGNO__c, BRK_COM_NAME__c, BRK_BIZ_PLACE_CODE__c, ';
        strSql += '\n   APPROVAL_WDAY__c, SUP_BIZ_PLACE_CODE__c, SUP_REP_NAME__c, BYR_BIZ_PLACE_CODE__c, TAX_AMT__c, TOT_AMT__c, SUP_AMT__c,';
        strSql += '\n   BRK_REP_NAME__c, TAX_TYPE__c, PURPOSE_CODE__c, DOC_STATUS__c, DESCRIPTION1__c, DESCRIPTION2__c, DESCRIPTION3__c, ';
        strSql += '\n   SmartBill_Billing__c, REPORT_TYPE_CODE__c, IS_ARAP__c, PUBLISH_WDAY__c,';
        strSql += '\n   SERIAL_NO__c, ATTACHED_TRADE_DOC__c, PRINT_STATUS__c, ATTACHED_FILE__c, MEMBER_TYPE__c, AMEND_REASON__c, NTS_PROCESS_STATUS__c';

        return strSql;
    }

    private static String getQueryCondition(String startDate, String endDate, String searchBilling, String searchBillingDetail,
                                            String supComRegNo, String supComName, String byrComRegNo, String byrComName, String searchType,
                                            String trusteeName, String docStatus, String purposeCode){

        String strSqlWhere = '\nWHERE ISSUE_ID__c != null ';
        
        if(String.isNotBlank(startDate)){               
            strSqlWhere += '\n AND (DTI_WDAY__c >= :startDate)';
        }        

        if(String.isNotBlank(endDate)){            
            strSqlWhere += '\n AND (DTI_WDAY__c <= :endDate)';
        }

        if(String.isNotBlank(searchBilling)){
            strSqlWhere += '\n AND (Billing_Detail__r.Billing__r.Name Like \'%' + String.escapeSingleQuotes(searchBilling) + '%\')';
        }

        if(String.isNotBlank(searchBillingDetail)){
            strSqlWhere += '\n AND (Billing_Detail__r.Name Like \'%' + String.escapeSingleQuotes(searchBillingDetail) + '%\')';
        }

        if(String.isNotBlank(supComRegNo)){
            strSqlWhere += '\n AND (SUP_COM_REGNO__c Like \'%' + String.escapeSingleQuotes(supComRegNo) + '%\')';
        }

        if(String.isNotBlank(supComName)){
            strSqlWhere += '\n AND (SUP_COM_NAME__c Like \'%' + String.escapeSingleQuotes(supComName) + '%\')';
        }

        if(String.isNotBlank(byrComRegNo)){
            strSqlWhere += '\n AND (BYR_COM_REGNO__c Like \'%' + String.escapeSingleQuotes(byrComRegNo) + '%\')';
        }

        if(String.isNotBlank(byrComName)){
            strSqlWhere += '\n AND (BYR_COM_NAME__c Like \'%' + String.escapeSingleQuotes(byrComName) + '%\')';
        }

        if(String.isNotBlank(trusteeName)){
            strSqlWhere += '\n AND (BRK_COM_NAME__c Like \'%' + String.escapeSingleQuotes(trusteeName) + '%\')';
        }

        if(String.isNotBlank(searchType)){
            strSqlWhere += '\n AND (REPORT_TYPE_CODE__c = :searchType)';
        }

        if(String.isNotBlank(docStatus) && docStatus != 'All'){
            strSqlWhere += '\n AND (DOC_STATUS__c = :docStatus)';
        }
        if(String.isNotBlank(docStatus) && docStatus == 'All'){
            strSqlWhere += '\n AND (DOC_STATUS__c != \'취소완료\')';
        }

        if(String.isNotBlank(purposeCode) && purposeCode != 'All'){
            strSqlWhere += '\n AND (PURPOSE_CODE__c = :purposeCode)';
        }
        return strSqlWhere;
    }

    @auraEnabled
    public static String getBatchDate(){
        List<CronTrigger> ctList = [SELECT Id, CronJobDetail.Name, CronJobDetailId, NextFireTime, PreviousFireTime, State, StartTime, EndTime, CronExpression, TimeZoneSidKey, OwnerId, LastModifiedById, CreatedById, CreatedDate, TimesTriggered
                            FROM CronTrigger ];
        
        DateTime previousFireTime;
        DateTime nextFireTime;
        if(ctList.size() > 0){

            for(CronTrigger ct : ctList){
                if(ct.CronJobDetail.Name.contains('SmartBillDataBatch AR/AP')){
                    previousFireTime = ct.PreviousFireTime;
                    nextFireTime = ct.NextFireTime;
                }
            }
            System.debug('previousFireTime:: ' + previousFireTime);
            System.debug('nextFireTime :: ' + nextFireTime);
            if(!Test.isRunningTest()){
                if(previousFireTime != null){
                    return '배치시간 : ' + previousFireTime.format('yyyy-MM-dd HH:mm') + ' / 다음 배치시간 : ' + nextFireTime.format('yyyy-MM-dd HH:mm');
                }else{
                    if(nextFireTime != null){
                        return '배치시간 : ' + '첫 배치 시작 전 ' + ' / 다음 배치시간 : ' + nextFireTime.format('yyyy-MM-dd HH:mm');
                    }else{
                        return '배치시간 : ' + '배치 미등록 상태입니다.';
                    }
                }
            }else{
                return '배치시간 : ' + '첫 배치 시작 전 ';
            }
        }else{
            return null;
        }
    }

    @AuraEnabled
    public static List<SortWrapper> getSortList(){
        SortingList__mdt slList = [SELECT Label ,MDFSortingList__c, smartBillSortingList__c FROM SortingList__mdt WHERE Label ='FieldList'];
        List<String> sbSortList = new List<String>();
        String splitString = slList.smartBillSortingList__c;
        if(splitString != null && splitString != ''){
            sbSortList = splitString.split(',');
        }
        List<SortWrapper> swList = new List<SortWrapper>();
        Map<String, Schema.SObjectField> apiFieldMap = Schema.SmartBill_Info__c.SObjectType.getDescribe().fields.getMap();
        for(String apiName : apiFieldMap.keySet()){
            Schema.SobjectField fieldResult = apiFieldMap.get(apiName);
            for(String field : sbSortList){
                if(fieldResult.getDescribe().getName().equals(field)){
                    SortWrapper sw = new SortWrapper();
                    sw.Label = fieldResult.getDescribe().getLabel();
                    sw.Value = field;
                    swList.add(sw);
                }
            }
        }
        return swList;
    }

    public class SortWrapper{
        @AuraEnabled public String Label {get;set;}
        @AuraEnabled public String Value {get;set;}
    }

    public class MDSWrapper{
        public String  			searchFromDate 						{get; set;}
        public String  			searchToDate 						{get; set;}
        public String  			authToken 							{get; set;}
        public String  			reportTypeCode 						{get; set;}
        
        public MDSWrapper(){
            this.authToken = Label.MDSToken;
        }
    }

    public class MDSResWrapper{
        public String 				ResultCode								{get; set;}
        public String 				ResponseTime							{get; set;}
        public String 				ResultMessage							{get; set;}
        public String 				ReprotTypeCode							{get; set;}
        public List<SmartBill_Info__c> 				infoList				{get; set;}
        public Map<String, List<Map<String,String>>>	ResultDataSet		{get; set;}        
        public MDSResWrapper(){}
    }

    // public class MDSResDataWrapper{
    //     public List<Map<String, String>> AR  {get; set;}
    //     public List<Map<String, String>> AP  {get; set;}
    //     public List<Map<String, String>> BRK  {get; set;}
    //     public MDSResDataWrapper(){}
    // }
    
}