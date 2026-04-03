/**
 * @description       : 
 * @author            : deokjun.kim@sobetec.com
 * @group             : 
 * @last modified on  : 04-21-2025
 * @last modified by  : geonsang.park@sobetec.com
**/
@isTest
public with sharing class IF_SmartBillWrapper_TEST {

    @isTest
    public static void BillingResWrapper() {
        Test.StartTest();
        IF_SmartBillWrapper.BillingResWrapper BillingResWrapper = new IF_SmartBillWrapper.BillingResWrapper();
        BillingResWrapper.MessageId         = 'MessageId';
        BillingResWrapper.Signal            = 'Signal';
        BillingResWrapper.ConversationId    = new List<String>();
        BillingResWrapper.ResponseTime      = 'ResponseTime';
        BillingResWrapper.ResultCode        = 'ResultCode';
        BillingResWrapper.ResultMessage     = 'ResultMessage';
        Test.StopTest();
    }

    @isTest
    public static void BillingReqWrapper() {
        Test.StartTest();
        String SendComRegno = 'SendComRegno';
        String ReceiveComRegno = 'ReceiveComRegno';
        IF_SmartBillWrapper.BillingReqWrapper BillingResWrapper_0002 = new IF_SmartBillWrapper.BillingReqWrapper(SendComRegno, ReceiveComRegno, Datetime.now());
        IF_SmartBillWrapper.BillingReqWrapper BillingResWrapper_0004 = new IF_SmartBillWrapper.BillingReqWrapper(SendComRegno);
        Test.StopTest();
    }

    @isTest
    public static void BillingXmlWrapper() {
        Test.StartTest();        
        IF_SmartBillWrapper.BillingXmlWrapper BillingXmlWrapper = new IF_SmartBillWrapper.BillingXmlWrapper();        
        BillingXmlWrapper.InvoiceeParty_SecondaryDefinedContact_DepartmentNameText      = '';                     
        BillingXmlWrapper.InvoiceeParty_SecondaryDefinedContact_DepartmentNameText	    = '';                    
        BillingXmlWrapper.InvoiceeParty_SecondaryDefinedContact_PersonNameText		    = '';                    
        BillingXmlWrapper.InvoiceeParty_SecondaryDefinedContact_TelephoneCommunication  = '';	                    
        BillingXmlWrapper.InvoiceeParty_SecondaryDefinedContact_URICommunication	    = '';                    
        BillingXmlWrapper.SpecifiedMonetarySummation_ChargeTotalAmount	                = '';     
        BillingXmlWrapper.SpecifiedMonetarySummation_TaxTotalAmount		                = '';     
        BillingXmlWrapper.SpecifiedMonetarySummation_GrandTotalAmount	                = '';     
        BillingXmlWrapper.BrokerParty_ID										        = '';             
        BillingXmlWrapper.BrokerParty_TypeCode									        = '';             
        BillingXmlWrapper.BrokerParty_NameText									        = '';             
        BillingXmlWrapper.BrokerParty_ClassificationCode						        = '';             
        BillingXmlWrapper.BrokerParty_SpecifiedOrganization_TaxRegistrationID	        = '';             
        BillingXmlWrapper.BrokerParty_SpecifiedPerson_NameText					        = '';             
        BillingXmlWrapper.BrokerParty_DefinedContact_DepartmentNameText			        = '';             
        BillingXmlWrapper.BrokerParty_DefinedContact_PersonNameText				        = '';             
        BillingXmlWrapper.BrokerParty_DefinedContact_TelephoneCommunication		        = '';             
        BillingXmlWrapper.BrokerParty_DefinedContact_URICommunication			        = '';             
        BillingXmlWrapper.BrokerParty_SpecifiedAddress_LineOneText				        = '';             
        Test.StopTest();
    }

    @isTest
    public static void BillingCancelReqWrapper() {
        Test.StartTest();        
        String SendComRegno = '1012511111';
        String ReceiveComRegno = '101-25-11112';
        IF_SmartBillWrapper.BillingCancelReqWrapper BillingCancelReqWrapper = new IF_SmartBillWrapper.BillingCancelReqWrapper(SendComRegno, ReceiveComRegno);
        Test.StopTest();
    }

    @isTest
    public static void PreviewReqWrapper() {
        Test.StartTest();                
        IF_SmartBillWrapper.PreviewReqWrapper PreviewReqWrapper = new IF_SmartBillWrapper.PreviewReqWrapper();
        Test.StopTest();
    }

    @isTest
    public static void PreviewResWrapper() {
        Test.StartTest();                
        IF_SmartBillWrapper.PreviewResWrapper PreviewResWrapper = new IF_SmartBillWrapper.PreviewResWrapper();
        
        PreviewResWrapper.MessageId 	    = '';	    
        PreviewResWrapper.Signal 		    = '';	    
        PreviewResWrapper.ConversationId    = ''; 	    
        PreviewResWrapper.ResponseTime	    = '';    
        PreviewResWrapper.ResultCode 	    = '';	    
        PreviewResWrapper.ResultMessage	    = '';    
        PreviewResWrapper.ResultDataSet	    = new IF_SmartBillWrapper.ResultDataSet(); 
        IF_SmartBillWrapper.Table1 Table1 = new IF_SmartBillWrapper.Table1();
        Table1.CONTENT = '';
        IF_SmartBillWrapper.ResultDataSet ResultDataSet = new IF_SmartBillWrapper.ResultDataSet();
        ResultDataSet.Table1 = new List<IF_SmartBillWrapper.Table1>();
        Test.StopTest();
    }

}