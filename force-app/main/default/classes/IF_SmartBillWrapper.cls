/**
 * @description       : 
 * @author            : sangil.park@sobetec.com
 * @group             : 
 * @last modified on  : 07-01-2025
 * @last modified by  : geonsang.park@sobetec.com
**/
public class IF_SmartBillWrapper {
    
    /*
     * @Description 
     * 	- 세금계산서 발행 IF 위한 Response Wrapper
     * 
     * @Variable
     * 	- MessageId 		: Transaction IDF
     *  - Signal			: 실행 Method 명
     *  - ConversationId 	: 요청 한 스마트빌 식별자
     *  - ResponseTime 		: 응답 시간
     *  - ResultCode		: 결과 코드 30000 => 정상
     *  - ResultMessage 	: 결과 처리 메세지
     */
    public class BillingResWrapper{
        public String 		MessageId 				{get; set;}
        public String 		Signal	 				{get; set;}
        public List<String> ConversationId			{get; set;}
        public String 		ResponseTime 			{get; set;}
        public String 		ResultCode 				{get; set;}
        public String 		ResultMessage			{get; set;}
        public InterfaceCommonLog.interfaceLog       logData       {get; set;}
        
        public BillingResWrapper(){}
    }
    
    /*
     * @Description
     * 	- 세금계산서 발행 IF Rest Wrapper
     * 
     * @Variable
     * 	- MessageId 		: Transaction ID
     *  - Signal			: 실행 Method 명 (고정)
     *  - RequestTime 		: 요청 시간
     *  - SendComRegno		: 송신 사업자번호	
     *  - ReceiveComRegno	: 수신 사업자번호
     *  - AuthToken			: 인증토큰
     *  - ServiceCode		: 서비스코드 고정 (DTI)
     *  - SystemType		: 시스템타입 고정 (OAPI)
     *  - ConversationId	: 참조번호 
     *  - SMTPEmail  		: 유통용 이메일 주소(옵션)
     *  - CertPassword		: 인증서 비밀번호
     *  - UnSignedXML		: 세금계산서 원본 XML
     *  - SystemId			: 수신시스템ID
     *  - PlatformCode		: 플랫폼 코드
     */ 
    public class  BillingReqWrapper{
        public String		MessageId 			{get; set;}
        public String		Signal		 		{get; set;}
        public String		RequestTime 		{get; set;}
        public String		SendComRegno 		{get; set;}
        public String		ReceiveComRegno 	{get; set;}
        public String		AuthToken 			{get; set;}
        public String		ServiceCode 		{get; set;}
        public String		SystemType 			{get; set;}
        public List<String>	ConversationId 		{get; set;}
        public String		SMTPEmail		 	{get; set;}
        public String		CertPassword 		{get; set;}
        public String		SignedXML			{get; set;}
        public String		SystemId 			{get; set;}
        public String		PlatformCode 		{get; set;}
        public Decimal		SequanceNum			{get; set;} 
        public String 		SequanceNum_STR		{get; set;}
        public String		StatusSignal		{get; set;}
        public List<String>	Email				{get; set;}
        public Datetime	    RequestDateTime		{get; set;}
		
        public BillingReqWrapper(String SendComRegno, String ReceiveComRegno, Datetime requestDatetime){
            this.SequanceNum_STR	= IF_SmartBill.getSequanceNumber('INF_SFDC_SB_0002', 4, requestDatetime);
            this.MessageId			= IF_SmartBill.getMessageId('ARISSUE');
            this.Signal				= 'ARISSUE';
            this.RequestTime		= Datetime.now().format('yyyyMMddHHmmss');
            this.SendComRegno		= SendComRegno;
            this.ReceiveComRegno 	= ReceiveComRegno;
            this.AuthToken 			= '';
            this.ServiceCode		= 'DTI';
            this.SystemType			= 'OAPI';
            this.ConversationId		= new List<String>{SendComRegno + ReceiveComRegno.replaceAll('-','') + requestDatetime.format('yyyyMMdd') + this.SequanceNum_STR +  '006'};
            this.SMTPEmail			= '';
            this.CertPassword		= '';
            this.SignedXML			= '';
            this.SystemId			= 'GroupM';
            this.PlatformCode		= '';
            this.SequanceNum		= Decimal.valueOf(this.SequanceNum_STR);
            this.RequestDateTime    = requestDatetime;
        }         
        public BillingReqWrapper(String SendComRegno){
            // this.SequanceNum_STR	= IF_SmartBill.getSequanceNumber('INF_SFDC_SB_0004', 4);
            this.MessageId			= IF_SmartBill.getMessageId('SENDMAIL');
            this.Signal				= 'SENDMAIL';
            this.RequestTime		= Datetime.now().format('yyyyMMddHHmmss');
            this.SendComRegno		= SendComRegno;            
            this.AuthToken 			= '';
            this.ServiceCode		= 'DTI';
            this.SystemType			= 'OAPI';
            this.ConversationId		= new List<String>();
            this.StatusSignal		= 'ARISSUE';            
            this.Email				= new List<String>();
            this.SystemId			= 'GroupM';
            this.PlatformCode		= '';
            // this.SequanceNum		= Decimal.valueOf(this.SequanceNum_STR);
        } 
    }
    
	/*
     * @Description
     * 	- 세금계산서 발행 IF XML Wrapper
     * 
     * @Variable
     * 	- ExchangedDocument_IssueDateTime 									: 세금계산서 발행 일시
     *  - ReferencedDocument_ID 											: 사업자 관리번호
     *  - TaxInvoiceDocument_IssueID										: 세금계산서 승인 번호
     *  - TaxInvoiceDocument_TypeCode										: 세금계산서종류
     * 		세금계산서 분류(2자리) : 01(세금계산서), 02(수정세금계산서), 03(계산서), 04(수정계산서)
     *      세금계산서 종류(2자리) : 01(일반), 02(영세율), 03(일반 위수탁), 04(수입), 05(영세율 위수탁)
     *  - TaxInvoiceDocument_DescriptionText 								: 비고 정보  <DescriptionText>비고 테스트1</DescriptionText>
     *  - TaxInvoiceDocument_IssueDateTime									: 세금계산서 작성일자
     * 	- TaxInvoiceDocument_AmendmentStatusCode							: 세금계산서 수정사유 코드
     *  - TaxInvoiceDocument_PurposeCode									: 영수 청구 구분 (01 : 영수, 02 : 청구)
     * 	- TaxInvoiceDocument_OriginalIssueID								: 당초 승인번호
     * 	- InvoicerParty_ID													: 공급자 사업자 등록번호
     * 	- InvoicerParty_TypeCode											: 공급업체의 업태
     * 	- InvoicerParty_NameText											: 공급업체 사업체명
     * 	- InvoicerParty_ClassificationCode									: 공급업체의 업종
     * 	- InvoicerParty_SpecifiedPerson_NameText							: 공급업체 대표자명
     * 	- InvoicerParty_DefinedContact_DepartmentNameText					: 공급업체 담당부서
     * 	- InvoicerParty_DefinedContact_PersonNameText						: 공급업체 담당자 명
     * 	- InvoicerParty_DefinedContact_TelephoneCommunication				: 공급업체 담당자 전화번호
     * 	- InvoicerParty_DefinedContact_URICommunication						: 공급업체 담당자 이메일
     * 	- InvoicerParty_SpecifiedAddress_LineOneText						: 공급업체의 주소
     * 	- InvoiceeParty_ID													: 공급받는자 사업자등록번호
     * 	- InvoiceeParty_TypeCode											: 공급받는자 업태
     * 	- InvoiceeParty_NameText											: 공급받는자 사업체명
     * 	- InvoiceeParty_ClassificationCode									: 공급받는자 업종
     * 	- InvoiceeParty_SpecifiedOrganization_BusinessTypeCode				: 공급받는자 사업자등록번호 구분코드 (01 : 사업자등록번호, 02 : 주민등록번호, 03 : 외국인)
     * 	- InvoiceeParty_SpecifiedPerson_NameText							: 공급받는자 대표자명
     * 	- InvoiceeParty_PrimaryDefinedContact_DepartmentNameText			: 공급받는자 담당부서
     * 	- InvoiceeParty_PrimaryDefinedContact_PersonNameText				: 공급받는자 담당자명
     * 	- InvoiceeParty_PrimaryDefinedContact_TelephoneCommunication		: 공급받는자 담당자 전화번호
     * 	- InvoiceeParty_PrimaryDefinedContact_URICommunication				: 공급받는자 담당자 이메일
     * 	- InvoiceeParty_SpecifiedAddress_LineOneText						: 공급받는자 주소
     * 	- SpecifiedPaymentMeans												: 결제정보 (4회까지 반복)
     *  - SpecifiedMonetarySummation_ChargeTotalAmount						: 총 공급가액 합계
     *  - SpecifiedMonetarySummation_TaxTotalAmount							: 총 세액 합계
     *  - SpecifiedMonetarySummation_GrandTotalAmount						: 총액(공급가액+세액)
     *  - TaxInvoiceTradeLineItem											: 상품정보 (99회까지 반복)
                     	 <TaxInvoiceTradeLineItem>
                        <SequenceNumeric>#TaxInvoiceTradeLineItem_SequenceNumeric</SequenceNumeric>
                        <DescriptionText>#TaxInvoiceTradeLineItem_DescriptionText</DescriptionText>
                        <InvoiceAmount>#TaxInvoiceTradeLineItem_InvoiceAmount</InvoiceAmount>
                        <ChargeableUnitQuantity>#TaxInvoiceTradeLineItem_ChargeableUnitQuantity</ChargeableUnitQuantity>
                        <InformationText>#TaxInvoiceTradeLineItem_InformationText</InformationText>
                        <NameText>#TaxInvoiceTradeLineItem_NameText</NameText>
                        <PurchaseExpiryDateTime>#TaxInvoiceTradeLineItem_PurchaseExpiryDateTime</PurchaseExpiryDateTime>
                        <TotalTax>
                        <CalculatedAmount>#TaxInvoiceTradeLineItem_TotalTax_CalculatedAmount</CalculatedAmount>
                        </TotalTax>
                        <UnitPrice>
                        <UnitAmount>#TaxInvoiceTradeLineItem_UnitPrice_UnitAmount</UnitAmount>
                        </UnitPrice>
                        </TaxInvoiceTradeLineItem>
     *  - BrokerParty_ID													: 수탁사업자 사업자 번호
     *  - BrokerParty_TypeCode												: 수탁사업자 업태
     *  - BrokerParty_NameText												: 수탁사업자 상호
     *  - BrokerParty_ClassificationCode									: 수탁사업자 업종
     *  - BrokerParty_SpecifiedOrganization_TaxRegistrationID				: 수탁사업자 종사업자번호
     *  - BrokerParty_SpecifiedPerson_NameText								: 수탁사업자 대표자성명
     *  - BrokerParty_DefinedContact_DepartmentNameText						: 수탁사업자 담당부서명
     *  - BrokerParty_DefinedContact_PersonNameText							: 수탁사업자 담당자 명
     *  - BrokerParty_DefinedContact_TelephoneCommunication					: 수탁사업자 담당자 전화번호
     *  - BrokerParty_DefinedContact_URICommunication						: 수탁사업자 담당자 이메일
     *  - BrokerParty_SpecifiedAddress_LineOneText							: 수탁사업자 주소
     */ 
    public class BillingXmlWrapper{
        public String ExchangedDocument_IssueDateTime 									{get; set;}   
        public String ReferencedDocument_ID												{get; set;}
        public String TaxInvoiceDocument_IssueID 										{get; set;}
        public String TaxInvoiceDocument_TypeCode										{get; set;}
        public String TaxInvoiceDocument_DescriptionText								{get; set;}
        public String TaxInvoiceDocument_IssueDateTime									{get; set;}
        public String TaxInvoiceDocument_AmendmentStatusCode							{get; set;}
        public String TaxInvoiceDocument_PurposeCode									{get; set;}
        public String TaxInvoiceDocument_OriginalIssueID								{get; set;}
        public String InvoicerParty_ID													{get; set;}
        public String InvoicerParty_TypeCode											{get; set;}
        public String InvoicerParty_NameText											{get; set;}
        public String InvoicerParty_ClassificationCode									{get; set;}
        public String InvoicerParty_SpecifiedPerson_NameText							{get; set;}
        public String InvoicerParty_DefinedContact_DepartmentNameText					{get; set;}
        public String InvoicerParty_DefinedContact_PersonNameText						{get; set;}
        public String InvoicerParty_DefinedContact_TelephoneCommunication 				{get; set;}   
        public String InvoicerParty_DefinedContact_URICommunication						{get; set;}
        public String InvoicerParty_SpecifiedAddress_LineOneText 						{get; set;}
        public String InvoicerParty_SpecifiedOrganization_TaxRegistrationID				{get; set;}
        public String InvoiceeParty_ID													{get; set;}
        public String InvoiceeParty_TypeCode											{get; set;}
        public String InvoiceeParty_NameText											{get; set;}
        public String InvoiceeParty_ClassificationCode									{get; set;}
        public String InvoiceeParty_SpecifiedOrganization_BusinessTypeCode				{get; set;}
        public String InvoiceeParty_SpecifiedPerson_NameText							{get; set;}
        public String InvoiceeParty_PrimaryDefinedContact_DepartmentNameText			{get; set;}
        public String InvoiceeParty_PrimaryDefinedContact_PersonNameText				{get; set;}
        public String InvoiceeParty_PrimaryDefinedContact_TelephoneCommunication		{get; set;}
        public String InvoiceeParty_PrimaryDefinedContact_URICommunication				{get; set;}
        public String InvoiceeParty_SecondaryDefinedContact_DepartmentNameText			{get; set;}
        public String InvoiceeParty_SecondaryDefinedContact_PersonNameText				{get; set;}
        public String InvoiceeParty_SpecifiedOrganization_TaxRegistrationID				{get; set;}
        public String InvoiceeParty_SecondaryDefinedContact_TelephoneCommunication		{get; set;}
        public String InvoiceeParty_SecondaryDefinedContact_URICommunication				{get; set;}
        public String InvoiceeParty_SpecifiedAddress_LineOneText						{get; set;}
        public String SpecifiedPaymentMeans												{get; set;}
        public String SpecifiedMonetarySummation_ChargeTotalAmount						{get; set;}
        public String SpecifiedMonetarySummation_TaxTotalAmount							{get; set;}
        public String SpecifiedMonetarySummation_GrandTotalAmount						{get; set;}
        public String TaxInvoiceTradeLineItem											{get; set;}
        public String BrokerParty_ID													{get; set;}
        public String BrokerParty_TypeCode												{get; set;}
        public String BrokerParty_NameText												{get; set;}
        public String BrokerParty_ClassificationCode									{get; set;}
        public String BrokerParty_SpecifiedOrganization_TaxRegistrationID				{get; set;}
        public String BrokerParty_SpecifiedPerson_NameText								{get; set;}
        public String BrokerParty_DefinedContact_DepartmentNameText						{get; set;}
        public String BrokerParty_DefinedContact_PersonNameText							{get; set;}
        public String BrokerParty_DefinedContact_TelephoneCommunication					{get; set;}
        public String BrokerParty_DefinedContact_URICommunication						{get; set;}
        public String BrokerParty_SpecifiedAddress_LineOneText							{get; set;}
        
        // Wrapper Constructor , 일반 세금계산서는 위수탁 정보가 없어서 Init 안함.
        public BillingXmlWrapper(){
            this.ExchangedDocument_IssueDateTime 										= '';
            this.ReferencedDocument_ID			 										= '';
            this.TaxInvoiceDocument_IssueID 											= '';
            this.TaxInvoiceDocument_TypeCode 											= '';
            this.TaxInvoiceDocument_DescriptionText 									= '';
            this.TaxInvoiceDocument_IssueDateTime 										= '';
            this.TaxInvoiceDocument_AmendmentStatusCode 								= '';
            this.TaxInvoiceDocument_PurposeCode 										= '';
            this.TaxInvoiceDocument_OriginalIssueID 									= '';
            this.InvoicerParty_ID 														= '';
            this.InvoicerParty_TypeCode 												= '';
            this.InvoicerParty_NameText 												= '';
            this.InvoicerParty_ClassificationCode 										= '';
            this.InvoicerParty_SpecifiedPerson_NameText 								= '';
            this.InvoicerParty_DefinedContact_DepartmentNameText 						= '';
            this.InvoicerParty_DefinedContact_PersonNameText 							= '';
            this.InvoicerParty_DefinedContact_TelephoneCommunication 					= '';
            this.InvoicerParty_DefinedContact_URICommunication 							= '';
            this.InvoicerParty_SpecifiedAddress_LineOneText 							= '';
            
            this.InvoiceeParty_ID 														= '';
            this.InvoiceeParty_TypeCode 												= '';
            this.InvoiceeParty_NameText 												= '';
            this.InvoiceeParty_ClassificationCode 										= '';
            this.InvoiceeParty_SpecifiedOrganization_BusinessTypeCode 					= '';
            this.InvoiceeParty_SpecifiedPerson_NameText 								= '';
            this.InvoiceeParty_PrimaryDefinedContact_DepartmentNameText 				= '';
            this.InvoiceeParty_PrimaryDefinedContact_PersonNameText 					= '';
            this.InvoiceeParty_PrimaryDefinedContact_TelephoneCommunication 			= '';
            this.InvoiceeParty_PrimaryDefinedContact_URICommunication 					= '';
            this.InvoiceeParty_SpecifiedAddress_LineOneText 							= '';
            
            this.SpecifiedPaymentMeans 													= '';
            this.TaxInvoiceTradeLineItem												= '';
        }
        
    }
    
    /*
     * @Description
     * 	- 세금계산서 발행취소 IF Rest Wrapper
     * 
     * @Variable
     * 	- MessageId 		: Transaction ID
     *  - Signal			: 실행 Method 명 (고정)
     *  - RequestTime 		: 요청 시간
     *  - SendComRegno		: 송신 사업자번호	
     *  - ReceiveComRegno	: 수신 사업자번호
     *  - AuthToken			: 인증토큰
     *  - ServiceCode		: 서비스코드 고정 (DTI)
     *  - SystemType		: 시스템타입 고정 (OAPI)
     *  - ConversationId	: 참조번호
     *  - StatusSignal		: 상태 시그널
     *  - StatusReason		: 취소, 거부 사유
     */
    public class BillingCancelReqWrapper{
        public String  			MessageId 			{get; set;}
        public String  			Signal	 			{get; set;}
        public String  			RequestTime 		{get; set;}
        public String  			SendComRegno 		{get; set;}
        public String			ReceiveComRegno 	{get; set;}
        public String			AuthToken 			{get; set;}
        public String			ServiceCode 		{get; set;}
        public String			SystemType 			{get; set;}
        public List<String>		ConversationId 		{get; set;}
        public String 			StatusSignal		{get; set;}
        public String			StatusReason		{get; set;}
        
        public BillingCancelReqWrapper(String SendComRegno, String ReceiveComRegno){
            this.MessageId			= IF_SmartBill.getMessageId('CHGSTATUS');
            this.Signal				= 'CHGSTATUS';
            this.RequestTime		= Datetime.now().format('yyyyMMddHHmmss');
            this.SendComRegno		= SendComRegno;
            this.ReceiveComRegno 	= ReceiveComRegno.replace('-', '');
            this.AuthToken 			= '';
            this.ServiceCode		= 'DTI';
            this.SystemType			= 'OAPI';
            this.ConversationId		= new List<String>(); 
            this.StatusSignal		= '';
            this.StatusReason		= '';
        }
    }
    
    /*
     * @Description 
     * 	- Preview IF 위한 Request Wrapper
     * 
     * @Variable
     * 	- MessageId 	: Transaction ID
     *  - Signal		: 실행 Method 명 (고정)
     *  - RequestTime 	: 요청 시간
     *  - SendComRegno	: 사업자번호
     *  - AuthToken     : 인증 토큰
     *  - ServiceCode   : DTI 고정
     */
    public class PreviewReqWrapper{
        public String  MessageId 		{get; set;}
        public String  Signal	 		{get; set;}
        public String  RequestTime 		{get; set;}
        public String  SendComRegno 	{get; set;}
        public String  AuthToken		{get; set;}
        public String  ServiceCode 		{get; set;}
        
        public PreviewReqWrapper(){
            this.MessageId		= IF_SmartBill.getMessageId('Preview');
            this.Signal			= 'PREVIEW_FORM';
            this.RequestTime	= Datetime.now().format('yyyyMMddHHmmss');
            this.SendComRegno	= '1078651949';
            this.AuthToken 		= 'Mm9vYWFVRU9iVjEvdmszam9zT0pOb1hkRDRITFpDSUtiNWdyNEQ4M2lacFZ4d2ZreVNBcjZYeUZrdTEvYWRUUQo=';
            this.ServiceCode	= 'DTI';
        }
    }
    
    /*
     * @Description 
     * 	- Preview IF 위한 Response Wrapper
     * 
     * @Variable
     * 	- MessageId 	: Transaction ID
     *  - Signal		: 실행 Method 명
     *  - ResponseTime 	: 응답 시간
     *  - ResultCode	: 결과 코드 30000 => 정상
     *  - ResultMessage : 결과 처리 메세지
     *  - ResultDataSet : Response Body
     */
    public class PreviewResWrapper{
        public String  			MessageId 						{get; set;}
        public String  			Signal 							{get; set;}
        public String  			ConversationId 					{get; set;}
        public String  			ResponseTime					{get; set;}
        public String  			ResultCode 						{get; set;}
        public String  			ResultMessage					{get; set;}
        public ResultDataSet  	ResultDataSet					{get; set;}
        
        public PreviewResWrapper(){}
    }
    
    /*
     * @Description 
     * 	- Preview Response Parsing 용 Json Wrapper (ResultDataSet , Table1)
     */
    public class ResultDataSet{
        public List<Table1> Table1	{get; set;}
    }
    
    public class Table1{
        public String CONTENT {get; set;}
    }


    // Smartbill 보관함 조회 API 테스트
    // public class  TestReqWrapper{
    //     public String		MessageId 			{get; set;}
    //     public String		Signal		 		{get; set;}
    //     public String		RequestTime 		{get; set;}
    //     public String		SendComRegno 		{get; set;}
    //     public String		AuthToken 			{get; set;}
    //     public String		ServiceCode 		{get; set;}
    //     public String		SearchFromDate		{get; set;}
    //     public String		SearchToDate 		{get; set;}
    //     public String		SearchComRegno 		{get; set;}
    //     public String		RepoTypeCode		{get; set;} 
		
    //     public TestReqWrapper(String SendComRegno){
    //         this.MessageId			= IF_SmartBill.getMessageId('ARAP_REPO');
    //         this.Signal				= 'ARAP_REPO';
    //         this.RequestTime		= Datetime.now().format('yyyyMMddHHmmss');
    //         this.SendComRegno		= SendComRegno;
    //         this.AuthToken 			= '';
    //         this.ServiceCode		= 'DTI';
    //         this.SearchFromDate		= '2024-03-01';
    //         this.SearchToDate		= '2024-03-31';
    //         this.RepoTypeCode		= 'AR';
    //     }         
    // }

    // // Smartbill 보관함 조회 API 테스트
    // public class TestResWrapper{
    //     @auraEnabled
    //     public String 		MessageId 				{get; set;}
    //     @auraEnabled
    //     public String 		Signal	 				{get; set;}
    //     @auraEnabled
    //     public String 		ResponseTime 			{get; set;}
    //     @auraEnabled
    //     public String 		ResultCode 				{get; set;}
    //     @auraEnabled
    //     public String 		ResultMessage			{get; set;}
    //     @auraEnabled
    //     public Map<String, List<Map<String,String>>>    ResultDataSet {get; set;}
        
    //     public TestResWrapper(){}
    // }

    // // Smartbill 보관함 조회 API 테스트
    // public class TestResultDataSetWrapper{
    //     public List<Map<String, String>> Table  {get; set;}
        
    //     public TestResultDataSetWrapper(){}
    // }

    // // Smartbill 보관함 조회 API 테스트
    // public class TestResultDataTableSetWrapper{
    //     public String 		ETC_PCS_NO	 		{get; set;}
    //     public String 		ISSUE_ID 			{get; set;}
    //     public String 		DTI_WDAY 			{get; set;}
    //     public String 		BYR_COM_REGNO		{get; set;}
    //     public String       BYR_COM_NAME     	{get; set;}
    //     public String       DTI_TYPE     		{get; set;}
    //     public String       SUP_AMT     		{get; set;}
    //     public String       DIRECTION     		{get; set;}
    //     public String       DTI_STATUS     		{get; set;}
    //     public String       NTS_SEND_STATUS     {get; set;}
    //     public String       SUP_EMAIL     		{get; set;}
    //     public String       TOT_AMT     		{get; set;}
    //     public String       TAX_AMT     		{get; set;}
    //     public String       ORI_ISSUE_ID     	{get; set;}
    //     public String       AMEND_CODE     		{get; set;}
        
    //     public TestResultDataTableSetWrapper(){}
    // }
}