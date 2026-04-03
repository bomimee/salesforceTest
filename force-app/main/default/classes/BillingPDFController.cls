/**
 * @description       :
 * @author            : GeonSang.Park@sobetec.com
 * @group             :
 * @last modified on  : 01-20-2026
 * @last modified by  : JangJunHee
**/
public with sharing class BillingPDFController {

    public String clientAddress {get;set;}
    public String engClientAddress {get;set;}
    public String PDFLogo {get;set;}
    public String NameplateStamp {get;set;}
    public String empSignature {get;set;}

    /** 2025.07.03 기존 bankInfo 는 그대로 쓰되 Billing - SelectedBankOption__c Field 로 제어
     *  public String bankInfo {get;set;}
    */
    public String selectedBankInfoOption {get;set;}
    public String bankInfo {get;set;}

    /** 2025.06.30 bankInfoHTML 추가 */
    public String bankInfoHTML {get;set;}

    public Boolean pagelayout {get;set;}
    public String brand {get;set;}

    public String optInSubject {get;set;}
    public String optInFooter {get;set;}
    public String defaultFooter {get;set;}
    public String isGoogleFooter {get;set;}

    public String clientName {get;set;}
    public String engClientName {get;set;}
    public String debTypeText {get;set;}
    public String agencyInfoText {get;set;}
    public String contactName {get;set;}
    public String paymentDueDate {get;set;}
    public String accountContact {get;set;}
    public String clientContact {get;set;}
    public String clientFinanceContact {get;set;}

    public String invoiceName {get;set;}
    public String invoiceDate {get;set;}
    public String poNumber {get;set;}
    public String brandName {get;set;}
    public Boolean displayInvoiceNo {get;set;}
    public String invoiceNo {get;set;}
    public String invoiceTitle {get;set;}
    public String Title {get;set;}
    public Boolean InterCom  {get;set;}
    public String BFC {get;set;}

    public String ForeignCurrency {get;set;}
    public String ForeignCurrencySymbol {get;set;}

    public String totalMediaCost {get;set;}
    public String TotalAgencyComm {get;set;}
    public String TotalMediaAgency {get;set;}
    public String totalMediaAgencyCreditNote {get;set;}
    public String VAT {get;set;}
    public String VATCost {get;set;}
    public String GrandTotal {get;set;}

    public Boolean forCurrency  {get;set;}
    public Decimal exchangeRate {get;set;}
    public Decimal ForeignCurrencyRate {get;set;}

    public List<BillingDetail__c> feeBillDetails {get;set;}
    public String feeVAT_Percentage {get;set;}
    public String feeVAT {get;set;}
    public String feeTotal_PDF {get;set;}
    public String feeTotal_PDF_Foreign {get;set;}
    public String feeGrandTotal {get;set;}    
    public String TotalFee_Foreign {get;set;}
    public String feeVATCost_Foreign {get;set;}
    public String GrandTotal_FeeCost {get;set;}
    public String GrandTotal_FeeCost_Foreign {get;set;}
    public Boolean IsShowInvoiceFee {get;set;}
    public Boolean hasFee {get;set;}
    public Boolean isShowSubtotal {get;set;}
    public Boolean isShowCreditNote {get;set;}
    public Boolean isShowTotalRow {get;set;}
    public Boolean isRemark {get;set;}


    public List<String> selectedFieldLabels {get;set;}
    public List<String> selectedFields {get;set;}
    public List<String> selectedFieldsFee {get;set;}

    public List<BillingDetail__c> billingDetails {get;set;}
    public List<invoiceTemplateWrapper> itwWrapperList {get;set;}
    public Integer colspanNumber {get;set;}
    public Integer colspanNumber_Total {get;set;}
    public Integer feeDetailSize {get;set;}
    public Integer bdDetailSize {get;set;}

    public Boolean optInClient {get;set;}
    public Boolean isNexusMedia {get;set;}
    public Boolean isLanguage {get;set;}
    public Boolean isCustomField {get;set;}

    // CustomFieldsName
    public String fieldName1{get;set;}
    public String fieldName2{get;set;}
    public String fieldName3{get;set;}
    public String fieldName4{get;set;}
    public String fieldName5{get;set;}
    public String fieldName6{get;set;}
    public String fieldName7{get;set;}
    public String fieldName8{get;set;}

    // CustomFieldValue
    public String fieldValue1{get;set;}
    public String fieldValue2{get;set;}
    public String fieldValue3{get;set;}
    public String fieldValue4{get;set;}
    public String fieldValue5{get;set;}
    public String fieldValue6{get;set;}
    public String fieldValue7{get;set;}
    public String fieldValue8{get;set;}

    public String PDFType{get;set;}
    public String Category{get;set;}
    public String Remarks{get;set;}
    public String ACCategory{get;set;}
    public String ACRemarks{get;set;}
    public String CNCategory{get;set;}
    public String CNRemarks{get;set;}
    public String CNACCategory{get;set;}
    public String CNACRemarks{get;set;}

    // Total Cost부분 레이아웃
    public Boolean totalLayout{get;set;}

    private ApexPages.StandardController  controller;
    public BillingPDFController(){

    }
    public BillingPDFController(ApexPages.StandardController stdCon) {
            optInClient = false;
            isNexusMedia= false;
            hasFee = false;
            IsShowInvoiceFee = false;
            selectedFieldLabels = new List<String>();
            selectedFields = new List<String>();
            itwWrapperList = new List<invoiceTemplateWrapper>();
            feeBillDetails = new List<BillingDetail__c>();
            optInSubject = System.Label.OptIn_NexusMedia_Subject;
            optInFooter = System.Label.OptIn_NexusMedia;
            defaultFooter = System.Label.DefaultFooter;
            clientContact = '';
            feeDetailSize = 0;
            bdDetailSize = 0;
    
            String invoiceType = apexpages.currentPage().getParameters().get('Type');
            System.debug('invoiceType ::: ' + invoiceType);
            PDFType = invoiceType;
            if(invoiceType.contains('G_')){
                IsShowInvoiceFee = true;
            }
            Id billingId = apexpages.currentpage().getparameters().get('Id');
    
            Billing__c bill = [SELECT Id, Name, BillingClient__c, PageLayout__c , PDF_Logo__c, Nameplate_Stamp__c, BankInfo__c,  SelectedFields__c, Employee__c, Employee__r.Email__c, Employee__r.FM_IsActive__c,
                                Invoice_Title__c, Invoice_Date__c, InvoiceClientName__c, InvoiceProduct__c,BillingClient__r.Address__c, selectedClientContact__c,
                                PO_Number__c, ForCurrency__c, Owner.Email, Estimate__r.Employee__r.Name, Estimate__r.Employee__c, Estimate__r.Employee__r.Email__c ,
                                BillingClient__r.Name, BillingClient__r.Tax__c, BillingClient__r.Cartesis_Code__c, BillingClient__r.Intercompany__c, IsLanguage__c, Total_Row__c,
                                BillingClient__r.Person_in_charge_Email__c, BillingClient__r.Person_in_charge_Email2__c, SelectTitle__c, Total_Tax__c, BillingClient__r.Is_Zero_Tax__c,
                                Campaign__r.Product__r.ContactPerson__c, Campaign__r.Product__r.Person_in_charge_Name__c, Campaign__r.Product__r.Person_in_charge_Name2__c,
                                Campaign__r.Product__r.Person_in_charge_Email__c, Campaign__r.Product__r.Person_in_charge_Email2__c, PaymentDate__c, Show_Subtotal__c, Show_CreditNote__c,
                                Campaign__r.Currency__r.Name, Campaign__r.Currency__r.Currency_Symbol__c, Campaign__r.Product__r.Name, InvoiceNo__c,InvoiceAddress__c, Campaign__r.Client__r.Footer_Text__c, BillingClient__r.AgencyMapping__r.Cartesis_Code__c, BillingClient__r.AgencyMapping__r.Name,
                                BillingClient__r.AgencyLogo__c, BillingClient__r.NameplateStamp__c, BillingClient__r.BankInfo__c, BillingClient__r.Opt_In__c, BillingClient__r.Debtor_Type__c,
                                BillingClient__r.English_Address__c, BillingClient__r.English_Name__c, PDF_Field1__c, PDF_Field_Value1__c, PDF_Field2__c, PDF_Field_Value2__c, PDF_Field3__c, PDF_Field_Value3__c, Credit_Note_Agency_Comm_Category__c, Credit_Note_Media_Cost_Remarks__c,
                                PDF_Field4__c, PDF_Field_Value4__c, PDF_Field5__c, PDF_Field_Value5__c, PDF_Field6__c, PDF_Field_Value6__c, PDF_Field7__c, PDF_Field_Value7__c, Credit_Note_Total_Category__c, Credit_Note_Total_Remarks__c,
                                PDF_Field8__c, PDF_Field_Value8__c, Total_Fee_Tax__c, Category__c, Remarks__c, Agency_Total_Category__c, Agency_Total_Remarks__c, Total_Layout__c, SelectedBankOption__c , SelectedVendorBank__r.BankInfo__c ,
                                Campaign__r.Client__r.Invoice_Footer_Text__c, 
                                Campaign__r.Client__r.Invoice_Opt_In_Footer_On_Off__c

                                FROM Billing__c
                                WHERE Id = :billingId];
            if(bill.BillingClient__r.Is_Zero_Tax__c){
                paymentDueDate = bill.PaymentDate__c != null? DateTime.newInstance(bill.PaymentDate__c.year(),bill.PaymentDate__c.month(),bill.PaymentDate__c.day()).format('yyyy-MM-dd') : null;
            }
            Category = bill.Category__c != null ? bill.Category__c : null;
            Remarks = bill.Remarks__c != null ? bill.Remarks__c : null;
            ACCategory = bill.Agency_Total_Category__c != null ? bill.Agency_Total_Category__c : null;
            ACRemarks = bill.Agency_Total_Remarks__c != null ? bill.Agency_Total_Remarks__c : null;
            CNCategory = bill.Credit_Note_Total_Category__c != null ? bill.Credit_Note_Total_Category__c : null;
            CNRemarks = bill.Credit_Note_Media_Cost_Remarks__c != null ? bill.Credit_Note_Media_Cost_Remarks__c : null;
            CNACCategory = bill.Credit_Note_Agency_Comm_Category__c != null ? bill.Credit_Note_Agency_Comm_Category__c : null;
            CNACRemarks = bill.Credit_Note_Total_Remarks__c != null ? bill.Credit_Note_Total_Remarks__c : null;
            isShowSubtotal = bill.Show_Subtotal__c;
            isShowTotalRow = bill.Total_Row__c;
            isLanguage = bill.IsLanguage__c;        
            isShowCreditNote = bill.Show_CreditNote__c;
            totalLayout = bill.Total_Layout__c;
            if(invoiceType.contains('CN')){
                isShowCreditNote = true;
            }
            engClientAddress = bill.BillingClient__r.English_Address__c != null ? bill.BillingClient__r.English_Address__c : '';
            engClientName = bill.BillingClient__r.English_Name__c != null ? bill.BillingClient__r.English_Name__c : '';
            optInClient = bill.BillingClient__r.Opt_In__c;
            if(optInClient) optInClient = bill.Campaign__r.Client__r.Invoice_Opt_In_Footer_On_Off__c;
            isGoogleFooter = bill.Campaign__r.Client__r.Invoice_Footer_Text__c != null ? bill.Campaign__r.Client__r.Invoice_Footer_Text__c : '';
            if(bill.BillingClient__r.Debtor_Type__c == 'INT') {
                // agencyInfoText = 'Cartesis Code for ' + bill.BillingClient__r.AgencyMapping__r.Name + ': ';
                agencyInfoText = 'Cartesis Code for WPP Media Korea Inc : GMKR';
                // agencyInfoText += bill.BillingClient__r.AgencyMapping__r.Cartesis_Code__c != null ? bill.BillingClient__r.AgencyMapping__r.Cartesis_Code__c : '';
            }else{
                agencyInfoText = '';
            }        
            List<Employee__c> emp = new List<Employee__c>();
            if(bill.Employee__c == null){
                emp = [SELECT Id, hasSignature__c FROM Employee__c WHERE User__c = :UserInfo.getUserId()];
            }else{
                emp = [SELECT Id, hasSignature__c FROM Employee__c WHERE Id =: bill.Employee__c];
            }
            empSignature = '';
            if(emp != null && emp.size() > 0) {
                if(emp[0].hasSignature__c){
                    empSignature = SignatureContainerController.getSignature(emp[0].Id);
                }
            }
    
            if(bill.BillingClient__r.Debtor_Type__c == 'INT') {
                debTypeText = 'Cartesis Code for ' + bill.BillingClient__r.Name + ': ';
                debTypeText += bill.BillingClient__r.Cartesis_Code__c != null ? bill.BillingClient__r.Cartesis_Code__c : '';
            } else {
                debTypeText = '';
            }        
            if(bill.ForCurrency__c) {
                if(bill.SelectedFields__c.contains('InvoiceDescription__c')){
                    isRemark = true;
                    selectedFieldsFee = new List<String>{'Comment__c','Month__c','AgencyCommissionForActual__c','Fee_Foreign_Currency__c','InvoiceDescription__c'};                
                } 
                else{
                    isRemark = false;
                    selectedFieldsFee = new List<String>{'Comment__c','Month__c','AgencyCommissionForActual__c','Fee_Foreign_Currency__c'};            
                }
            } else {            
                if(bill.SelectedFields__c.contains('InvoiceDescription__c')){   
                    isRemark = true;             
                    selectedFieldsFee = new List<String>{'Comment__c','Month__c','AgencyCommissionForActual__c','InvoiceDescription__c'};
                }
                else{
                    isRemark = false;
                    selectedFieldsFee = new List<String>{'Comment__c','Month__c','AgencyCommissionForActual__c'};
                }
            }
            if(bill.PageLayout__c){
                pagelayout = true;
            }else{
                pagelayout = false;
            }
    
            PDFLogo = bill.BillingClient__r.AgencyLogo__c; //  bill.PDF_Logo__c;
            NameplateStamp =  bill.BillingClient__r.NameplateStamp__c;  //bill.Nameplate_Stamp__c == null ? '' : bill.Nameplate_Stamp__c;

            /** 2025.06.30 bankInfo 기본값 '' 추가 
            *   2025.07.07 selectedBankInfoOption 으로 Client와 Vendor로 구분
            */
            bankInfo = '';
            selectedBankInfoOption = bill.SelectedBankOption__c;

            if(selectedBankInfoOption == 'Client' || selectedBankInfoOption == null){
                bankInfo = bill.BillingClient__r.BankInfo__c; // bill.BankInfo__c == null ? '' : bill.BankInfo__c;
            }else if(selectedBankInfoOption == 'Vendor' && bill.SelectedVendorBank__r.BankInfo__c != null){
                bankInfo = bill.SelectedVendorBank__r.BankInfo__c;
            }

            if(bankInfo != ''){
                List<PDF_BankInfo__mdt> bankInfoMetaList = [
                    SELECT MasterLabel, DeveloperName, Info_HTML__c
                    FROM PDF_BankInfo__mdt
                    WHERE MasterLabel = :bankInfo
                ];

                if(bankInfoMetaList.size() == 1) bankInfoHTML = bankInfoMetaList[0].Info_HTML__c;
            }


            clientName = String.isEmpty(bill.InvoiceClientName__c)? bill.BillingClient__r.Name : bill.InvoiceClientName__c;
            clientaddress = String.isNotEmpty(bill.BillingClient__r.Address__c)? bill.BillingClient__r.Address__c : bill.InvoiceAddress__c;
            InterCom = bill.BillingClient__r.Intercompany__c;
            BFC = bill.BillingClient__r.Cartesis_Code__c;
            ForeignCurrency = bill.Campaign__r.Currency__r.Name;
            ForeignCurrencySymbol = bill.Campaign__r.Currency__r.Currency_Symbol__c == null ? '' : bill.Campaign__r.Currency__r.Currency_Symbol__c;

            date ivDate;
            if(bill.Invoice_Date__c != null) {
                ivDate = bill.Invoice_Date__c;
            } else {
                ivDate = date.today();
            }
    
            Datetime convertDateTime = (DateTime) ivDate;
            Title = bill.SelectTitle__c == null ? 'Invoice' : bill.SelectTitle__c;
            invoiceTitle = bill.Invoice_Title__c == null ? null : bill.Invoice_Title__c;
            invoiceDate = DateTime.newInstance(ivDate.year(),ivDate.month(),ivDate.day()).format('yyyy-MM-dd');
            brandName = String.isEmpty(bill.InvoiceProduct__c)? bill.Campaign__r.Product__r.Name : bill.InvoiceProduct__c;
            invoiceName = bill.Name;
            invoiceNo = bill.InvoiceNo__c; // bill.Name;
            if (!String.isEmpty(invoiceNo)){
                displayInvoiceNo = true;
            }
            // List<Contact> conList = [SELECT Id, Name, Email FROM Contact WHERE Client__c = :bill.BillingClient__c];
            // List<Contact> proConList = [SELECT Id, Name, Email, Product__c FROM Contact WHERE Product__c =:bill.Campaign__r.Product__c];
            // if(proConList.size() > 0){
            //     for(Contact con : proConList){
            //         if(con.Email != null){
            //             clientContact += con.Email + ', ';
            //         }
            //     }
            // }else {
            //     if(conList != null && conList.size() > 0) {
            //         for(Contact con : conList){
            //             clientContact = (conList[0].Email == null ? '' : conList[0].Email) + ', ';
            //         }
            //     }
            // }
            // if(bill.Campaign__r.Product__r.ContactPerson__c != null){
            //     clientContact += bill.Campaign__r.Product__r.ContactPerson__c + ', ';
            // }
            if (bill.selectedClientContact__c != null && bill.selectedClientContact__c != '') {
                List<String> selectedContactIds = bill.selectedClientContact__c.split(',');
                Map<Id, Contact> contactMap = new Map<Id, Contact>([SELECT Id, Name, Email FROM Contact WHERE Id IN :selectedContactIds]);
    
                for (String selectedId : selectedContactIds) {
                    if (contactMap.containsKey(selectedId)) {
                        Contact con = contactMap.get(selectedId);
                        if (con != null && con.Email != null) {
                            clientContact += con.Email + ', ';
                        }
                    }
                }
            }
            clientContact = clientContact.removeEnd(', ');
            String clientFinContact = '';
            if(bill.Campaign__r.Product__r.Person_in_charge_Email__c != null || bill.Campaign__r.Product__r.Person_in_charge_Email2__c != null){
                if(bill.Campaign__r.Product__r.Person_in_charge_Email__c != null){
                    clientFinContact += bill.Campaign__r.Product__r.Person_in_charge_Email__c + ', ';
                }
                if(bill.Campaign__r.Product__r.Person_in_charge_Email2__c != null){
                    clientFinContact += bill.Campaign__r.Product__r.Person_in_charge_Email2__c + ', ';
                }
            }else if(bill.Campaign__r.Product__r.Person_in_charge_Email__c == null && bill.Campaign__r.Product__r.Person_in_charge_Email2__c == null){
                if(bill.BillingClient__r.Person_in_charge_Email__c != null) {
                    clientFinContact += bill.BillingClient__r.Person_in_charge_Email__c + ', ';
                }
    
                if(bill.BillingClient__r.Person_in_charge_Email2__c != null) {
                    clientFinContact += bill.BillingClient__r.Person_in_charge_Email2__c + ', ';
                }
            }
            if(clientFinContact != null) {
                clientFinanceContact = clientFinContact.removeEnd(', ');
            } else {
                clientFinanceContact = '';
            }
    
            if(bill.Employee__c == null){
                accountContact = bill.Owner.Email;
            }else{
                if (bill.Employee__r.FM_IsActive__c) {
                    accountContact = bill.Employee__r.Email__c;
                } else {
                    accountContact = '';
                }
            }
    
            // Custom Field 조정 구간
            if(String.isNotBlank(bill.PDF_Field1__c) || String.isNotBlank(bill.PDF_Field2__c) || String.isNotBlank(bill.PDF_Field3__c) || String.isNotBlank(bill.PDF_Field4__c) || 
            String.isNotBlank(bill.PDF_Field5__c) || String.isNotBlank(bill.PDF_Field6__c) || String.isNotBlank(bill.PDF_Field7__c) || String.isNotBlank(bill.PDF_Field8__c) || 
            String.isNotBlank(bill.PDF_Field_Value1__c) || String.isNotBlank(bill.PDF_Field_Value2__c) || String.isNotBlank(bill.PDF_Field_Value3__c) || String.isNotBlank(bill.PDF_Field_Value4__c) || 
            String.isNotBlank(bill.PDF_Field_Value5__c) || String.isNotBlank(bill.PDF_Field_Value6__c) || String.isNotBlank(bill.PDF_Field_Value7__c) || String.isNotBlank(bill.PDF_Field_Value8__c)){
                isCustomField = true;
                if(bill.PDF_Field1__c == 'Client Contact' && bill.PDF_Field1__c != null){
                    fieldName1 = bill.PDF_Field1__c;
                    fieldValue1 = clientContact != null ? clientContact : null;
                }else if(bill.PDF_Field1__c != 'Client Contact' && bill.PDF_Field1__c != null){
                    fieldName1 = bill.PDF_Field1__c != null ? bill.PDF_Field1__c : null;
                    fieldValue1 = bill.PDF_Field_Value1__c != null ? bill.PDF_Field_Value1__c : null;
                }
                if(bill.PDF_Field2__c == 'Client Contact' && bill.PDF_Field2__c != null){
                    fieldName2 = bill.PDF_Field2__c;
                    fieldValue2 = clientContact != null ? clientContact : null;
                }else if(bill.PDF_Field2__c != 'Client Contact' && bill.PDF_Field2__c != null){
                    fieldName2 = bill.PDF_Field2__c != null ? bill.PDF_Field2__c : null;
                    fieldValue2 = bill.PDF_Field_Value2__c != null ? bill.PDF_Field_Value2__c : null;
                }
                if(bill.PDF_Field3__c == 'Client Contact' && bill.PDF_Field3__c != null){
                    fieldName3 = bill.PDF_Field3__c;
                    fieldValue3 = clientContact != null ? clientContact : null;
                }else if(bill.PDF_Field3__c != 'Client Contact' && bill.PDF_Field3__c != null){
                    fieldName3 = bill.PDF_Field3__c != null ? bill.PDF_Field3__c : null;
                    fieldValue3 = bill.PDF_Field_Value3__c != null ? bill.PDF_Field_Value3__c : null;
                }
                if(bill.PDF_Field4__c == 'Client Contact' && bill.PDF_Field4__c != null){
                    fieldName4 = bill.PDF_Field4__c;
                    fieldValue4 = clientContact != null ? clientContact : null;
                }else if(bill.PDF_Field4__c != 'Client Contact' && bill.PDF_Field4__c != null){
                    fieldName4 = bill.PDF_Field4__c != null ? bill.PDF_Field4__c : null;
                    fieldValue4 = bill.PDF_Field_Value4__c != null ? bill.PDF_Field_Value4__c : null;
                }
                if(bill.PDF_Field5__c == 'Client Contact' && bill.PDF_Field5__c != null){
                    fieldName5 = bill.PDF_Field5__c;
                    fieldValue5 = clientContact != null ? clientContact : null;
                }else if(bill.PDF_Field5__c != 'Client Contact' && bill.PDF_Field5__c != null){
                    fieldName5 = bill.PDF_Field5__c != null ? bill.PDF_Field5__c : null;
                    fieldValue5 = bill.PDF_Field_Value5__c != null ? bill.PDF_Field_Value5__c : null;
                }
                if(bill.PDF_Field6__c == 'Client Contact' && bill.PDF_Field6__c != null){
                    fieldName6 = bill.PDF_Field6__c;
                    fieldValue6 = clientContact != null ? clientContact : null;
                }else if(bill.PDF_Field6__c != 'Client Contact' && bill.PDF_Field6__c != null){
                    fieldName6 = bill.PDF_Field6__c != null ? bill.PDF_Field6__c : null;
                    fieldValue6 = bill.PDF_Field_Value6__c != null ? bill.PDF_Field_Value6__c : null;
                }
                if(bill.PDF_Field7__c == 'Client Contact' && bill.PDF_Field7__c != null){
                    fieldName7 = bill.PDF_Field7__c;
                    fieldValue7 = clientContact != null ? clientContact : null;
                }else if(bill.PDF_Field7__c != 'Client Contact' && bill.PDF_Field7__c != null){
                    fieldName7 = bill.PDF_Field7__c != null ? bill.PDF_Field7__c : null;
                    fieldValue7 = bill.PDF_Field_Value7__c != null ? bill.PDF_Field_Value7__c : null;
                }
                if(bill.PDF_Field8__c == 'Client Contact' && bill.PDF_Field8__c != null){
                    fieldName8 = bill.PDF_Field8__c;
                    fieldValue8 = clientContact != null ? clientContact : null;
                }else if(bill.PDF_Field8__c != 'Client Contact' && bill.PDF_Field8__c != null){
                    fieldName8 = bill.PDF_Field8__c != null ? bill.PDF_Field8__c : null;
                    fieldValue8 = bill.PDF_Field_Value8__c != null ? bill.PDF_Field_Value8__c : null;
                }
            }
    
            poNumber = '';
            if(bill.PO_Number__c != null) {
                poNumber = bill.PO_Number__c + '<br/>';
            }
            // Default PDF 분기별 추가로 필요한 필드 추가
            if(invoiceType == 'GC_AC_M' || invoiceType == 'GC_M_AC_T' || invoiceType == 'CN_O_M' || invoiceType == 'CN_O_T' ||
                invoiceType == 'G_GC_AC_M' || invoiceType == 'G_GC_M_AC_T' || invoiceType == 'G_CN_O_M' || invoiceType == 'G_CN_O_T'){
                bill.SelectedFields__c += ',AC_Comm__c';
                bill.SelectedFields__c += ',Total_Media_Cost_Net__c';
                bill.SelectedFields__c += ',Billing_CTC__c';
            }else if(invoiceType == 'GC_O_M' || invoiceType == 'GC_O_T' || invoiceType == 'G_GC_O_M' || invoiceType == 'G_GC_O_T'){
                bill.SelectedFields__c += ',Total_Media_Cost_Net__c';
                // bill.SelectedFields__c += ',Billing_CTC__c';
            }else if(invoiceType == 'AC_O_M' || invoiceType == 'AC_O_T' || invoiceType == 'G_AC_O_M' || invoiceType == 'G_AC_O_T'){
                bill.SelectedFields__c += ',AC_Comm__c';
                // bill.SelectedFields__c += ',Billing_CTC__c';
            }
            if(bill.ForCurrency__c) {
                forCurrency = true;
                // Default PDF 분기별 환율필드 가져오기
                if(invoiceType == 'GC_O_M' || invoiceType == 'GC_O_T' || invoiceType == 'G_GC_O_M' || invoiceType == 'G_GC_O_T'){
                    bill.SelectedFields__c += ',foreign_currency__c';                
                }else if(invoiceType == 'GC_AC_M' || invoiceType == 'GC_M_AC_T' || invoiceType == 'CN_O_M' || invoiceType == 'CN_O_T' ||
                invoiceType == 'G_GC_AC_M' || invoiceType == 'G_GC_M_AC_T' || invoiceType == 'G_CN_O_M' || invoiceType == 'G_CN_O_T'){
                    bill.SelectedFields__c += ',Total_foreign_currency__c';
                }else if(invoiceType == 'AC_O_M' || invoiceType == 'AC_O_T' || invoiceType == 'G_AC_O_M' || invoiceType == 'G_AC_O_T'){
                    bill.SelectedFields__c += ',Agency_Comm_foreign_currency__c';
                }
            } else {
                forCurrency = false;
            }
            // bill.SelectedFields__c += ',InvoiceDescription__c';
            String query = 'SELECT ';
    
    
            // 2024-03-26
            // if(bill.SelectedFields__c.contains('PO_Number__c')){
            //     bill.SelectedFields__c = bill.SelectedFields__c.replace('PO_Number__c','');
            // }
            System.debug(bill.SelectedFields__c);
            List<String> selectedList = bill.SelectedFields__c.split(',');
            String newSelectedFields = '';
            if(bill.SelectedFields__c.contains('PO_Number__c')){
                for(String field : selectedList){
                    if(field != 'PO_Number__c'){
                        newSelectedFields += field + ',';
                    }
                }
                System.debug('newSelectedFields before remove::: ' + newSelectedFields);
                newSelectedFields = newSelectedFields.removeEnd(',');
                System.debug('newSelectedFields after remove::: ' + newSelectedFields);
            }else{
                newSelectedFields = bill.SelectedFields__c;
            }
            System.debug('newSelectedFields ::: ' + newSelectedFields);
            query += newSelectedFields;
            query += ' , ActualCost__c, MediaPlanDetail__r.MediaPlan__r.name, MediaPlanDetail__r.MediaPlan__r.AC__c, AgencyCommissionForActual__c, MediaCommissionForActual__c, Fee_Foreign_Currency__c \n ';
            query += ' , Exchange_Rate__c, Currency_Rate__c, Comment__c, Month__c , MediaType__c, Credit_Note__c, Credit_Note_Tax__c, MediaPlan__r.Id, MediaPlan__r.IsMerged__c, MediaPlan__r.Description__c, PO_Number__c \n';
            query += ' , MediaPlanDetail__r.MediaPlan__r.Media__r.Media_Type__r.ViewType__c, MediaPlan__r.MediaSubtype__c, Row_Order__c, Line_Number__c, Media_Name_MSA__c, MediaPlanDetail__r.Vendor__r.BankInfo__c \n';
            query += ' FROM BillingDetail__c \n ';
            query += ' WHERE Billing__c = :billingId ';
            if(invoiceType == 'CN_O_M' || invoiceType == 'CN_O_T' || invoiceType == 'G_CN_O_M' || invoiceType == 'G_CN_O_T'){
                query += ' AND Credit_Note__c = true ';
            }else{
                query += ' AND ( (Credit_Note__c = true) OR (MediaPlan__r.IsMerged__c = true AND IsMerged__c = true) OR (MediaPlan__r.IsMerged__c = false)) ';
            }
            if(invoiceType == 'G_GC_T_AC_T' || invoiceType == 'G_GC_O_T' || invoiceType == 'G_AC_O_T' || invoiceType == 'G_CN_O_T' ||
             invoiceType == 'GC_M_AC_T' || invoiceType == 'G_GC_AC_M' || invoiceType == 'G_GC_O_M' || invoiceType == 'G_AC_O_M'
             || invoiceType == 'G_CN_O_M' || invoiceType == 'G_CN_O_T'){
                query += ' ORDER BY Line_Number__c NULLS LAST, Row_Order__c NULLS LAST, MediaType__c, StartDate__c, ActualCost__c DESC ';
            }else{            
                query += ' ORDER BY Row_Order__c NULLS LAST, MediaType__c, StartDate__c, ActualCost__c DESC';
            }
            System.debug('query ::: ' + query);
            
            billingDetails = Database.query(query);
            if(billingDetails.size() == 0){
                throw new ListException('There is no data available for output, please check if there is data.');
            }
            
            System.debug('billingDetails ::: ' + billingDetails);
            System.debug('billingDetails size ::: ' + billingDetails.size());

            exchangeRate = billingDetails[0].Exchange_Rate__c;
            ForeignCurrencyRate = billingDetails[0].Currency_Rate__c;
            if(invoiceType == 'GC_M_AC_T' || invoiceType == 'G_GC_M_AC_T'){
                List<String> removeFields = bill.SelectedFields__c.split(',');
                System.debug('removeFields ::: ' + removeFields);
                for(String field : removeFields){
                    if(field != 'AC_Comm__c'){
                        selectedFields.add(field);
                    }
                }
            }else{
                selectedFields = bill.SelectedFields__c.split(',');
            }
            selectedFields.add(0, 'Media_Name_MSA__c');
            // Default PDF 분기 colspan
            if(invoiceType == 'GC_AC_M' || invoiceType == 'GC_M_AC_T' || invoiceType == 'CN_O_M' || invoiceType == 'G_CN_O_M' 
            || invoiceType == 'G_GC_AC_M' || invoiceType == 'G_GC_M_AC_T'){
                colspanNumber = selectedFields.size() - 3;
                colspanNumber_Total = colspanNumber + 2;
            }else if(invoiceType == 'AC_O_M' || invoiceType == 'GC_O_M' || invoiceType == 'G_GC_O_M' || invoiceType == 'G_AC_O_M'){
                colspanNumber = selectedFields.size() -1;
                colspanNumber_Total = colspanNumber;            
            }else if(invoiceType == 'GC_O_T' || invoiceType =='GC_T_AC_T' || invoiceType == 'AC_O_T' || invoiceType == 'CN_O_T'
            || invoiceType == 'G_GC_T_AC_T' || invoiceType == 'G_GC_O_T' || invoiceType == 'G_AC_O_T' || invoiceType == 'G_CN_O_T'){
                colspanNumber = 1;
                colspanNumber_Total = colspanNumber;
            }
            System.debug('??');
            if(bill.ForCurrency__c){
                System.debug(bill.ForCurrency__c);
                System.debug('why??');
                colspanNumber -= 1;
                if(invoiceType == 'AC_O_M' || invoiceType == 'GC_O_M' || invoiceType == 'G_GC_O_M' || invoiceType == 'G_AC_O_M'){
                    colspanNumber_Total = colspanNumber;
                }else if(invoiceType == 'GC_AC_M' || invoiceType == 'GC_M_AC_T' || invoiceType == 'CN_O_M' || invoiceType == 'G_CN_O_M' 
                || invoiceType == 'G_GC_AC_M' || invoiceType == 'G_GC_M_AC_T'){
                    colspanNumber_Total = colspanNumber + 2;
                }
            }
    
            Map<String,Schema.SObjectField> mfields = Schema.BillingDetail__c.SObjectType.getDescribe().fields.getMap();
            for(String field : selectedFields) {
                Schema.DescribeFieldResult fieldResult = mfields.get(field).getDescribe();
                selectedFieldLabels.add(fieldResult.getLabel());
            }
            
            System.debug('selectedFieldLabels ::: ' + selectedFieldLabels);
            MediaViewType__mdt mvt = [SELECT DeveloperName, Label, ViewType__c, Prop_Media__c FROM MediaViewType__mdt WHERE Label=:'Nexus'];
            // MediaViewType__mdt.getAll();
            System.debug('mvt:::' + mvt);
            Map<String, Map<String, List<BillingDetail__c>>> poNumberMap = new Map<String, Map<String, List<BillingDetail__c>>>();
            Decimal feeTotal = 0;
            Decimal feeVATCostDecimal = 0;
            String feeTaxString = bill.BillingClient__r.Tax__c == null ? '0' : bill.BillingClient__r.Tax__c;
            feeVAT_Percentage = feeTaxString;
            Decimal feeTax = Decimal.valueOf(feeTaxString);
            for(BillingDetail__c bd : billingDetails) {
                System.debug('bd :: ' + bd);
                if(bd.MediaPlanDetail__r.MediaPlan__r.Media__r.Media_Type__r.ViewType__c == mvt.ViewType__c){
                    isNexusMedia = true;
                }
                if(selectedFields.contains('InvoiceDescription__c')){
                    if(bd.InvoiceDescription__c == ''){
                        bd.InvoiceDescription__c = bd.MediaPlan__r.Description__c != null ? bd.MediaPlan__r.Description__c : '';
                    }
                }
                if(bd.MediaType__c.contains('Fee')) {
                    hasFee = true;
                    feeTotal += bd.AgencyCommissionForActual__c;
                    feeVATCostDecimal += (bd.AgencyCommissionForActual__c * (feeTax / 100)).setScale(0, RoundingMode.HALF_UP);
                    feeBillDetails.add(bd);
                    
                } else {
                    Map<String, List<BillingDetail__c>> bdMap = new Map<String, List<BillingDetail__c>>();
                    Boolean zeroCost = false;
                    if(bd.ActualCost__c == 0 && bd.AgencyCommissionForActual__c == 0 && bd.MediaCommissionForActual__c == 0) {
                        if(zeroCost){
                            continue;                            
                        }
                        // zeroCost = true;
                    }
                    String keyNum = '';
                    if(bd.PO_Number__c != null) {
                        if(!poNumber.contains(bd.PO_Number__c)) {
                            // poNumber += bd.PO_Number__c + '<br/>';
                        }
                        if(poNumberMap.get(bd.PO_Number__c) == null) {
                            poNumberMap.put(bd.PO_Number__c, bdMap);
                        } else {
                            bdMap = poNumberMap.get(bd.PO_Number__c);
                        }
                        keyNum = bd.PO_Number__c;
                    } else {
                        if(poNumberMap.get(bill.PO_Number__c) == null) {
                            poNumberMap.put(bill.PO_Number__c, bdMap);
                        } else {
                            bdMap = poNumberMap.get(bill.PO_Number__c);
                        }
                        keyNum = bill.PO_Number__c;
                    }
                    if(bdMap.get(bd.MediaType__c) == null) {
                        List<BillingDetail__c> bdList = new List<BillingDetail__c>();
                        bdList.add(bd);
                        bdMap.put(bd.MediaType__c, bdList);
                    } else {
                        List<BillingDetail__c> bdList = bdMap.get(bd.MediaType__c);
                        bdList.add(bd);
                        bdMap.put(bd.MediaType__c, bdList);
                    }
                    poNumberMap.put(keyNum, bdMap);
                }
            }
            feeDetailSize = feeBillDetails.size();
            List<String> args = new String[]{'0','number','###,###,##0'};   

            //Decimal feeVATCostDecimal = (feeTotal * (feeTax / 100)).setScale(0, RoundingMode.HALF_UP);
            if(bill.Total_Fee_Tax__c != null){
                feeVATCostDecimal = bill.Total_Fee_Tax__c;
            }
            feeTotal_PDF = String.format(feeTotal.format(), args);
            feeVAT = String.format(feeVATCostDecimal.format(), args);
            Decimal feeGrandTotalDecimal = feeTotal + feeVATCostDecimal;
            feeGrandTotal = String.format(feeGrandTotalDecimal.format(), args);
            if(bill.ForCurrency__c) {
                Decimal totalFeeDec_Foreign = feeTotal * exchangeRate;
                Decimal totalFeeDecFormat_Foreign = totalFeeDec_Foreign.setScale(2, RoundingMode.HALF_UP);
                feeTotal_PDF_Foreign = String.format(totalFeeDecFormat_Foreign.format(), args);
                Decimal feeVATCostDecimal_Foreign = (feeVATCostDecimal * exchangeRate).setScale(2, RoundingMode.HALF_UP);
                feeVATCost_Foreign = String.format(feeVATCostDecimal_Foreign.format(), args);
                TotalFee_Foreign = String.format((totalFeeDecFormat_Foreign+feeVATCostDecimal_Foreign).format(), args);
            }
            poNumber = poNumber.removeEnd(',');
    
            // PO Number에 따라 구분(Billing / Billing Detail)
            // Default PDF에 invoice Type이 Multi인 것만
            if(invoiceType == 'GC_O_M' || invoiceType == 'AC_O_M' || invoiceType == 'GC_AC_M' || invoiceType == 'GC_M_AC_T'){
                for(String poKey : poNumberMap.keySet()){
                    Map<String, List<BillingDetail__c>> bdMap = poNumberMap.get(poKey);
        
                    Decimal totalMediaCostDecimal = 0; // media type으로 구분된 모든 Billing Detail의 Actual Cost 합계
                    Decimal totalMediaCostDecimalExceptCreditNote = 0; // media type으로 구분된 모든 Billing Detail의 Actual Cost 합계 - Credit note 제외
                    Decimal totalAgencyCommDecimalExceptCreditNote = 0; // media type으로 구분된 모든 Billing Detail의 Agency Commission 합계 - Credit note 제외
                    Decimal totalAgencyCommDecimal = 0; // media type으로 구분된 모든 Billing Detail의 Agency Commission 합계
                    Decimal totalMediaAgencyCommDecimal = 0; // media type으로 구분된 Credit Note 제외한 Billing Detail의 (Actual Cost + Agency Commission) 합계
                    Decimal totalMediaAgencyCreditNoteDecimal = 0; // media type으로 구분된 모든 Billing Detail의 Actual Cost + Agency Commission 합계
                    Decimal totalMediaAgencyCreditNoteTaxDecimal = 0; // media type으로 구분된 Tax 적용하는 모든 Billing Detail의 Actual Cost + Agency Commission 합계
                    // Decimal totalMediaAgencyDecimal = 0;
                    Decimal VATCostDecimal = 0; // media type으로 구분된 전체 총액의 VAT 금액
                    Decimal grandTotalDecimal = 0; // media type으로 구분된 전체 총액 + VAT 금액
                    Decimal totalCreditNoteDecimal = 0; // media type으로 구분된 Credit Note의 합계
                    Decimal totalCreditNoteDecimalMedia = 0;
                    Decimal totalCreditNoteDecimalAgency = 0;
                    Decimal totalCreditNoteTaxDecimal = 0; // media type으로 구분된 Tax 적용하는 Credit Note의 합계
                    Decimal mediaCostTax = 0;
                    Decimal agencyCommTax = 0;
                    Decimal mediaCostCreditNoteTax = 0;
                    Decimal agencyCommCreditNoteTax = 0;
                    List<billingDetailWrapper> dataWrapper = new List<billingDetailWrapper>();
                    for (String mediaType : bdMap.keySet()) {
                        List<BillingDetail__c> bdList = bdMap.get(mediaType);
                        billingDetailWrapper bdw = new billingDetailWrapper();
                        bdw.mediaType = mediaType;
                        bdw.bdListByType = bdList;
                        Decimal totalMediaCost = 0;
                        Decimal totalMediaCostExceptCreditNote = 0;
                        Decimal totalAgencyCommExceptCreditNote = 0;
                        Decimal totalMediaCostTax = 0;
                        Decimal totalMediaCostCreditNoteTax = 0;
                        Decimal acCommission = 0;
                        Decimal acCommissionTax = 0;
                        Decimal acCommissionCreditNoteTax = 0;
                        Decimal agencyCommissionForActual = 0;
        
                        // media type에 따라 구분(Billing / Billing Detail)
                        for(BillingDetail__c bd : bdList) {                    
                            System.debug(' - totalMediaCost : ' + totalMediaCost);
                            System.debug(' - bd.ActualCost__c : ' + bd.ActualCost__c);
                            String taxStrs = bill.BillingClient__r.Tax__c == null ? '0' : bill.BillingClient__r.Tax__c;
                            if(bd.MediaPlan__r.MediaSubtype__c == 'Penalty' || bd.MediaPlan__r.MediaSubtype__c == 'Media Incentive'){
                                taxStrs = '0';
                            }
                            Decimal taxstr = Decimal.valueOf(taxStrs);
        
                            // Default PDF 분기별 금액 담기
                            if(invoiceType == 'GC_AC_M' || invoiceType == 'CN_O_M' || invoiceType == 'GC_M_AC_T'){                            
                                totalMediaCost += bd.ActualCost__c;
                                agencyCommissionForActual += bd.AgencyCommissionForActual__c;
                                totalMediaCostExceptCreditNote += bd.Credit_Note__c ? 0 : bd.ActualCost__c;
                                totalAgencyCommExceptCreditNote += bd.Credit_Note__c ? 0 : bd.AgencyCommissionForActual__c;
                            }else if(invoiceType == 'AC_O_M'){
                                agencyCommissionForActual += bd.AgencyCommissionForActual__c;
                                totalAgencyCommExceptCreditNote += bd.Credit_Note__c ? 0 : bd.AgencyCommissionForActual__c;
                            }else if(invoiceType == 'GC_O_M'){
                                totalMediaCostExceptCreditNote += bd.Credit_Note__c ? 0 : bd.ActualCost__c;
                                totalMediaCost += bd.ActualCost__c;
                            }
        
                            acCommission = bd.MediaPlanDetail__r.MediaPlan__r.AC__c != null ? bd.MediaPlanDetail__r.MediaPlan__r.AC__c : 0;
        
                            if (bd.Credit_Note__c ){
                                // Default PDF 분기별 금액 담기
                                if(invoiceType == 'GC_AC_M' || invoiceType == 'CN_O_M' || invoiceType == 'GC_M_AC_T'){
                                    totalCreditNoteDecimal += bd.ActualCost__c;
                                    totalCreditNoteDecimalMedia += bd.ActualCost__c;
                                    totalCreditNoteDecimalAgency += bd.AgencyCommissionForActual__c;
                                    totalCreditNoteDecimal += bd.AgencyCommissionForActual__c;    
                                }else if(invoiceType == 'AC_O_M'){                                
                                    totalCreditNoteDecimalAgency += bd.AgencyCommissionForActual__c;
                                    totalCreditNoteDecimal += bd.AgencyCommissionForActual__c;
                                }else if(invoiceType == 'GC_O_M'){
                                    totalCreditNoteDecimalMedia += bd.ActualCost__c;
                                    totalCreditNoteDecimal += bd.ActualCost__c;    
                                }
                                
                                if (bd.Credit_Note_Tax__c){
                                    // Default PDF 분기별 금액 담기
                                    if(invoiceType == 'GC_AC_M' || invoiceType == 'CN_O_M' || invoiceType == 'GC_M_AC_T'){
                                        totalCreditNoteTaxDecimal += bd.ActualCost__c;
                                        totalMediaCostCreditNoteTax += (bd.ActualCost__c * (taxstr/100)).setScale(0, RoundingMode.HALF_UP);
                                        totalCreditNoteTaxDecimal += bd.AgencyCommissionForActual__c;
                                        acCommissionCreditNoteTax += (bd.AgencyCommissionForActual__c * (taxstr/100)).setScale(0, RoundingMode.HALF_UP);
                                    }else if(invoiceType == 'AC_O_M'){
                                        totalCreditNoteTaxDecimal += bd.AgencyCommissionForActual__c;
                                        acCommissionCreditNoteTax += (bd.AgencyCommissionForActual__c * (taxstr/100)).setScale(0, RoundingMode.HALF_UP);
                                    }else if(invoiceType == 'GC_O_M'){
                                        totalCreditNoteTaxDecimal += bd.ActualCost__c;
                                        totalMediaCostCreditNoteTax += (bd.ActualCost__c * (taxstr/100)).setScale(0, RoundingMode.HALF_UP);
                                    }
                                    
                                }
                            }else{
                                // Default PDF 분기별 금액 담기
                                if(invoiceType == 'GC_AC_M' || invoiceType == 'CN_O_M' || invoiceType == 'GC_M_AC_T'){
                                    totalMediaCostTax += (bd.ActualCost__c * (taxstr/100)).setScale(0, RoundingMode.HALF_UP);
                                    acCommissionTax += (bd.AgencyCommissionForActual__c * (taxstr/100)).setScale(0, RoundingMode.HALF_UP);  
                                }else if(invoiceType == 'AC_O_M'){
                                    acCommissionTax += (bd.AgencyCommissionForActual__c * (taxstr/100)).setScale(0, RoundingMode.HALF_UP);
                                }else if(invoiceType == 'GC_O_M'){
                                    totalMediaCostTax += (bd.ActualCost__c * (taxstr/100)).setScale(0, RoundingMode.HALF_UP);
                                }
                                
                            }
                        }
                        bdw.agencyCommPercent = String.format(acCommission.format(), args);
                        bdw.mediaCostByType = String.format(totalMediaCost.format(), args);
                        bdw.agencyComm = String.format(agencyCommissionForActual.format(), args);
                        Decimal totalCost = totalMediaCost + agencyCommissionForActual;
                        bdw.subTotalByType = String.format(totalCost.format(), args);
                        if(bill.ForCurrency__c) {
                            Decimal totalMediaCost_Foreign = totalMediaCost * exchangeRate;
                            Decimal acComTotal_Foreign = agencyCommissionForActual * exchangeRate;
                            Decimal totalCost_Foreign = totalCost * exchangeRate;
        
                            totalMediaCost_Foreign = totalMediaCost_Foreign.setScale(2, RoundingMode.HALF_UP);
                            acComTotal_Foreign = acComTotal_Foreign.setScale(2, RoundingMode.HALF_UP);
                            totalCost_Foreign = totalCost_Foreign.setScale(2, RoundingMode.HALF_UP);
        
                            bdw.mediaCostByType_Foreign = String.format(totalMediaCost_Foreign.format(), args);
                            bdw.agencyComm_Foreign = String.format(acComTotal_Foreign.format(), args);
                            bdw.subTotalByType_Foreign = String.format(totalCost_Foreign.format(), args);
                        }
    
                        dataWrapper.add(bdw);
        
                        totalMediaCostDecimal += totalMediaCost;
                        mediaCostTax += totalMediaCostTax;
                        mediaCostCreditNoteTax += totalMediaCostCreditNoteTax;
                        totalAgencyCommDecimal += agencyCommissionForActual;
                        agencyCommTax += acCommissionTax;
                        agencyCommCreditNoteTax += acCommissionCreditNoteTax;
                        totalMediaCostDecimalExceptCreditNote += totalMediaCostExceptCreditNote;
                        totalAgencyCommDecimalExceptCreditNote += totalAgencyCommExceptCreditNote;
                    }
                    
                    String TotalMediaCost = String.format(totalMediaCostDecimalExceptCreditNote.format(), args); // media type으로 구분된 모든 Billing Detail의 Actual Cost 합계
                    String TotalAgencyComm = String.format(totalAgencyCommDecimalExceptCreditNote.format(), args); // media type으로 구분된 모든 Billing Detail의 Agency Commission 합계
                    
                    totalMediaAgencyCreditNoteDecimal = totalMediaCostDecimal + totalAgencyCommDecimal;
                    Decimal totalMediaAgencyExceptCreditNoteDecimal = totalMediaCostDecimalExceptCreditNote + totalAgencyCommDecimalExceptCreditNote;
                    totalMediaAgencyCommDecimal = totalMediaAgencyCreditNoteDecimal - totalCreditNoteDecimal;
                    system.debug('totalMediaCostDecimal : ' + totalMediaCostDecimal);
                    system.debug('totalAgencyCommDecimal : ' + totalAgencyCommDecimal);
                    system.debug('totalMediaAgencyCreditNoteDecimal : ' + totalMediaAgencyCreditNoteDecimal);
                    system.debug('totalMediaAgencyCommDecimal : ' + totalMediaAgencyCommDecimal);
                    system.debug('totalCreditNoteDecimal : ' + totalCreditNoteDecimal);
                    system.debug('totalCreditNoteTaxDecimal : ' + totalCreditNoteTaxDecimal);
                    totalMediaAgencyCreditNoteTaxDecimal = totalMediaAgencyCommDecimal + totalCreditNoteTaxDecimal;
                    Decimal renewalTax = mediaCostTax + agencyCommTax + mediaCostCreditNoteTax + agencyCommCreditNoteTax;
                    String totalMediaAgency = String.format((totalMediaAgencyCommDecimal.format()), args);
                    
                    String totalMediaAgencyCreditNoteTax = String.format((totalMediaAgencyCreditNoteTaxDecimal.format()), args);
                    String totalMediaAgencyCreditNote = String.format(totalMediaAgencyExceptCreditNoteDecimal.format(), args);
        
                    String taxString = bill.BillingClient__r.Tax__c == null ? '0' : bill.BillingClient__r.Tax__c;
                    Decimal tax = Decimal.valueOf(taxString);
                    String VAT = taxString;
        
                    String totalCreditNote = String.format(totalCreditNoteDecimal.format(), args);
                    VATCostDecimal = renewalTax;
                    
                    VATCostDecimal = VATCostDecimal.setScale(0,RoundingMode.FLOOR);
                    if(bill.Total_Tax__c != null){
                        VATCostDecimal = bill.Total_Tax__c;
                    }
                    String VATCost = String.format(VATCostDecimal.format(), args);
        
                    grandTotalDecimal = totalMediaAgencyCreditNoteDecimal + VATCostDecimal;
                    String GrandTotal = String.format(grandTotalDecimal.format(), args);
                    Decimal GrandTotal_Fee = grandTotalDecimal + feeGrandTotalDecimal;
                    String Fee_GrandTotal = String.format(GrandTotal_Fee.format(), args);
                    GrandTotal_FeeCost = Fee_GrandTotal;
                    invoiceTemplateWrapper itwWrapper = new invoiceTemplateWrapper();
                    if(bill.ForCurrency__c) {
                        // 2024-10-14 장시우 부국장 요청 Fee Table에 있는 Grand Total 합쳐진 row 하나 더 만들어달라.
                        Decimal GrandTotal_Fee_Foreign = (grandTotalDecimal + feeGrandTotalDecimal) * exchangeRate;
                        GrandTotal_Fee_Foreign = GrandTotal_Fee_Foreign.setScale(2,RoundingMode.HALF_UP);
                        String Fee_GrandTotal_Foreign = String.format(GrandTotal_Fee_Foreign.format(), args);
                        GrandTotal_FeeCost_Foreign = Fee_GrandTotal_Foreign;

                        Decimal TotalMediaCostDecimal_Foreign = totalMediaCostDecimal * exchangeRate;
                        Decimal TotalMediaCostExceptCreditNoteDecimal_Foreign = totalMediaCostDecimalExceptCreditNote * exchangeRate;
                        Decimal TotalAgencyCommExceptCreditNoteDecimal_Foreign = totalAgencyCommDecimalExceptCreditNote * exchangeRate;
                        Decimal TotalAgencyCommDecimal_Foreign = totalAgencyCommDecimal * exchangeRate;
                        Decimal totalMediaAgencyCost_Foreign = (totalMediaAgencyCreditNoteDecimal-totalCreditNoteDecimal) * exchangeRate;
                        Decimal VATCostDecimal_Foreign = VATCostDecimal * exchangeRate;
                        Decimal GrandTotalDecimal_Foreign = grandTotalDecimal * exchangeRate;
                        Decimal totalCreditNoteDecimal_Foreign = totalCreditNoteDecimal * exchangeRate;
                        Decimal totalMediaAgencyCreditNoteDecimal_Foreign = totalMediaAgencyCreditNoteDecimal * exchangeRate;
                        Decimal totalMediaAgencyCreditNoteTaxDecimal_Foreign = totalMediaAgencyCreditNoteTaxDecimal * exchangeRate;
                        TotalMediaCostDecimal_Foreign = TotalMediaCostDecimal_Foreign.setScale(2, RoundingMode.HALF_UP);
                        TotalMediaCostExceptCreditNoteDecimal_Foreign = TotalMediaCostExceptCreditNoteDecimal_Foreign.setScale(2, RoundingMode.HALF_UP);
                        TotalAgencyCommExceptCreditNoteDecimal_Foreign = TotalAgencyCommExceptCreditNoteDecimal_Foreign.setScale(2, RoundingMode.HALF_UP);
                        TotalAgencyCommDecimal_Foreign = TotalAgencyCommDecimal_Foreign.setScale(2, RoundingMode.HALF_UP);
                        totalMediaAgencyCost_Foreign = totalMediaAgencyCost_Foreign.setScale(2, RoundingMode.HALF_UP);
                        VATCostDecimal_Foreign = VATCostDecimal_Foreign.setScale(2, RoundingMode.HALF_UP);
                        GrandTotalDecimal_Foreign = GrandTotalDecimal_Foreign.setScale(2, RoundingMode.HALF_UP);
                        totalCreditNoteDecimal_Foreign = totalCreditNoteDecimal_Foreign.setScale(2, RoundingMode.HALF_UP);
                        totalMediaAgencyCreditNoteDecimal_Foreign = totalMediaAgencyCreditNoteDecimal_Foreign.setScale(2, RoundingMode.HALF_UP);
                        totalMediaAgencyCreditNoteTaxDecimal_Foreign = totalMediaAgencyCreditNoteTaxDecimal_Foreign.setScale(2, RoundingMode.HALF_UP);
        
                        String totalMediaCost_Foreign = String.format(TotalMediaCostDecimal_Foreign.format(), args);
                        String totalMediaCostExceptCreditNote_Foreign = String.format(TotalMediaCostExceptCreditNoteDecimal_Foreign.format(), args);
                        String totalAgencyCommExceptCreditNote_Foreign = String.format(TotalAgencyCommExceptCreditNoteDecimal_Foreign.format(), args);
                        String TotalAgencyComm_Foreign = String.format(TotalAgencyCommDecimal_Foreign.format(), args);
                        String TotalMediaAgency_Foreign = String.format(totalMediaAgencyCost_Foreign.format(), args);
                        String VATCost_Foreign = String.format(VATCostDecimal_Foreign.format(), args);
                        String GrandTotal_Foreign = String.format(GrandTotalDecimal_Foreign.format(), args);
                        String totalCreditNote_Foreign = String.format(totalCreditNoteDecimal_Foreign.format(), args);
                        String totalMediaAgencyCreditNote_Foreign = String.format(totalMediaAgencyCreditNoteDecimal_Foreign.format(), args);
                        String totalMediaAgencyCreditNoteTax_Foreign = String.format(totalMediaAgencyCreditNoteTaxDecimal_Foreign.format(), args);
        
                        itwWrapper = new invoiceTemplateWrapper(dataWrapper, totalMediaCost, TotalAgencyComm, totalMediaAgency, VAT, VATCost, GrandTotal,
                                                                totalMediaCost_Foreign, TotalAgencyComm_Foreign, TotalMediaAgency_Foreign, VATCost_Foreign,
                                                                GrandTotal_Foreign,totalMediaAgencyCreditNote, totalMediaAgencyCreditNote_Foreign,
                                                                totalCreditNote, totalCreditNote_Foreign, 
                                                                totalMediaAgencyCreditNoteTax, totalMediaAgencyCreditNoteTax_Foreign,totalMediaCostExceptCreditNote_Foreign, 
                                                                totalAgencyCommExceptCreditNote_Foreign,Fee_GrandTotal , Fee_GrandTotal_Foreign);
                    } else {
                        itwWrapper = new invoiceTemplateWrapper(dataWrapper, totalMediaCost, TotalAgencyComm, totalMediaAgency, VAT, VATCost, GrandTotal,
                        totalMediaAgencyCreditNote, totalCreditNote, totalMediaAgencyCreditNoteTax, Fee_GrandTotal);
                    }
        
                    itwWrapperList.add(itwWrapper);
                }
            }else if(invoiceType =='GC_T_AC_T' || invoiceType == 'CN_O_T' || invoiceType == 'AC_O_T' || invoiceType == 'GC_O_T'){
                Decimal totalMediaCostDecimal = 0; // media type으로 구분된 모든 Billing Detail의 Actual Cost 합계
                Decimal totalAgencyCommDecimal = 0; // media type으로 구분된 모든 Billing Detail의 Agency Commission 합계
                Decimal totalMediaAgencyCommDecimal = 0; // media type으로 구분된 Credit Note 제외한 Billing Detail의 (Actual Cost + Agency Commission) 합계
                Decimal totalMediaAgencyCreditNoteDecimal = 0; // media type으로 구분된 모든 Billing Detail의 Actual Cost + Agency Commission 합계
                Decimal totalMediaAgencyCreditNoteTaxDecimal = 0; // media type으로 구분된 Tax 적용하는 모든 Billing Detail의 Actual Cost + Agency Commission 합계
                // Decimal totalMediaAgencyDecimal = 0;
                Decimal VATCostDecimal = 0; // media type으로 구분된 전체 총액의 VAT 금액
                Decimal grandTotalDecimal = 0; // media type으로 구분된 전체 총액 + VAT 금액
                Decimal totalCreditNoteDecimal = 0; // media type으로 구분된 Credit Note의 합계
                Decimal totalCreditNoteDecimalMedia = 0;
                Decimal totalCreditNoteDecimalAgency = 0;
                Decimal totalCreditNoteTaxDecimal = 0; // media type으로 구분된 Tax 적용하는 Credit Note의 합계
                Decimal mediaCostTax = 0;
                Decimal agencyCommTax = 0;
                Decimal mediaCostCreditNoteTax = 0;
                Decimal agencyCommCreditNoteTax = 0;
                List<billingDetailWrapper> dataWrapper = new List<billingDetailWrapper>();
                Decimal totalMediaCostBD = 0;
                Decimal totalMediaCostBDExceptCreditNote = 0;
                Decimal totalMediaCostTax = 0;
                Decimal totalMediaCostCreditNoteTax = 0;
                Decimal acCommission = 0;
                Decimal acCommissionTax = 0;
                Decimal acCommissionCreditNoteTax = 0;
                Decimal agencyCommissionForActual = 0;
                Decimal agencyCommissionForActualExceptCreditNote = 0;
                Decimal totalMediaCostDecimalExceptCreditNote = 0;
                Decimal totalAgencyCommDecimalExceptCreditNote = 0;
                for(BillingDetail__c bd : billingDetails) { 
                    if(!bd.MediaType__c.contains('Fee')){
    
                        System.debug(' - totalMediaCostBD : ' + totalMediaCostBD);
                        System.debug(' - bd.ActualCost__c : ' + bd.ActualCost__c);
                        String taxStrs = bill.BillingClient__r.Tax__c == null ? '0' : bill.BillingClient__r.Tax__c;
                        if(bd.MediaPlan__r.MediaSubtype__c == 'Penalty' || bd.MediaPlan__r.MediaSubtype__c == 'Media Incentive'){
                            taxStrs = '0';
                        }
                        Decimal taxstr = Decimal.valueOf(taxStrs);
        
                        // Default PDF 분기별 금액 담기
                        if(invoiceType =='GC_T_AC_T'){
                            totalMediaCostBD += bd.ActualCost__c;
                            agencyCommissionForActual += bd.AgencyCommissionForActual__c;
                            totalMediaCostBDExceptCreditNote += bd.Credit_Note__c ? 0 : bd.ActualCost__c;
                            agencyCommissionForActualExceptCreditNote += bd.Credit_Note__c ? 0 : bd.AgencyCommissionForActual__c;
                        }else if(invoiceType == 'AC_O_T'){
                            agencyCommissionForActual += bd.AgencyCommissionForActual__c;
                            agencyCommissionForActualExceptCreditNote += bd.Credit_Note__c ? 0 : bd.AgencyCommissionForActual__c;
                        }else if(invoiceType == 'GC_O_T'){
                            totalMediaCostBD += bd.ActualCost__c;
                            totalMediaCostBDExceptCreditNote += bd.Credit_Note__c ? 0 : bd.ActualCost__c;
                        }else if(invoiceType == 'CN_O_T'){
                            totalMediaCostBD += bd.ActualCost__c;
                            agencyCommissionForActual += bd.AgencyCommissionForActual__c;
                        }
        
                        acCommission = bd.MediaPlanDetail__r.MediaPlan__r.AC__c != null ? bd.MediaPlanDetail__r.MediaPlan__r.AC__c : 0;
        
                        if (bd.Credit_Note__c ){
                            // Default PDF 분기별 금액 담기
                            if(invoiceType =='GC_T_AC_T' || invoiceType == 'CN_O_T'){
                                totalCreditNoteDecimal += bd.ActualCost__c;
                                totalCreditNoteDecimal += bd.AgencyCommissionForActual__c;    
                                totalCreditNoteDecimalMedia += bd.ActualCost__c;
                                totalCreditNoteDecimalAgency += bd.AgencyCommissionForActual__c;
                            }else if(invoiceType == 'AC_O_T'){
                                totalCreditNoteDecimal += bd.AgencyCommissionForActual__c;
                                totalCreditNoteDecimalAgency += bd.AgencyCommissionForActual__c;
                            }else if(invoiceType == 'GC_O_T'){
                                totalCreditNoteDecimalMedia += bd.ActualCost__c;
                                totalCreditNoteDecimal += bd.ActualCost__c;    
                            }                        
                            if (bd.Credit_Note_Tax__c){
                                // Default PDF 분기별 금액 담기
                                if(invoiceType =='GC_T_AC_T' || invoiceType == 'CN_O_T'){
                                    totalCreditNoteTaxDecimal += bd.ActualCost__c;
                                    totalMediaCostCreditNoteTax += (bd.ActualCost__c * (taxstr/100)).setScale(0, RoundingMode.HALF_UP);
                                    totalCreditNoteTaxDecimal += bd.AgencyCommissionForActual__c;
                                    acCommissionCreditNoteTax += (bd.AgencyCommissionForActual__c * (taxstr/100)).setScale(0, RoundingMode.HALF_UP);
                                }else if(invoiceType == 'AC_O_T'){
                                    totalCreditNoteTaxDecimal += bd.AgencyCommissionForActual__c;
                                    acCommissionCreditNoteTax += (bd.AgencyCommissionForActual__c * (taxstr/100)).setScale(0, RoundingMode.HALF_UP);
                                }else if(invoiceType == 'GC_O_T'){
                                    totalCreditNoteTaxDecimal += bd.ActualCost__c;
                                    totalMediaCostCreditNoteTax += (bd.ActualCost__c * (taxstr/100)).setScale(0, RoundingMode.HALF_UP);
                                }                            
                            }
                        }else{
                            // Default PDF 분기별 금액 담기
                            if(invoiceType =='GC_T_AC_T' || invoiceType == 'CN_O_T'){
                                totalMediaCostTax += (bd.ActualCost__c * (taxstr/100)).setScale(0, RoundingMode.HALF_UP);
                                acCommissionTax += (bd.AgencyCommissionForActual__c * (taxstr/100)).setScale(0, RoundingMode.HALF_UP);  
                            }else if(invoiceType == 'AC_O_T'){
                                acCommissionTax += (bd.AgencyCommissionForActual__c * (taxstr/100)).setScale(0, RoundingMode.HALF_UP);
                            }else if(invoiceType == 'GC_O_T'){
                                totalMediaCostTax += (bd.ActualCost__c * (taxstr/100)).setScale(0, RoundingMode.HALF_UP);
                            }
                            
                        }
                        // Decimal totalCost = totalMediaCostBD + agencyCommissionForActual;
                        Decimal totalCost = totalMediaCostBDExceptCreditNote + agencyCommissionForActualExceptCreditNote;
                        
                        if(bill.ForCurrency__c) {
                            Decimal totalMediaCost_Foreign = totalMediaCostBD * exchangeRate;
                            Decimal acComTotal_Foreign = agencyCommissionForActual * exchangeRate;
                            Decimal totalCost_Foreign = totalCost * exchangeRate;
        
                            totalMediaCost_Foreign = totalMediaCost_Foreign.setScale(2, RoundingMode.HALF_UP);
                            acComTotal_Foreign = acComTotal_Foreign.setScale(2, RoundingMode.HALF_UP);
                            totalCost_Foreign = totalCost_Foreign.setScale(2, RoundingMode.HALF_UP);                
                        }
                        totalMediaCostDecimalExceptCreditNote = totalMediaCostBDExceptCreditNote;
                        totalAgencyCommDecimalExceptCreditNote = agencyCommissionForActualExceptCreditNote;
                        totalMediaCostDecimal = totalMediaCostBD;
                        System.debug('totalMediaCostDecimal ::: ' + totalMediaCostDecimal);
                        mediaCostTax = totalMediaCostTax;
                        System.debug('mediaCostTax ::: ' + mediaCostTax);
                        mediaCostCreditNoteTax = totalMediaCostCreditNoteTax;
                        System.debug('mediaCostCreditNoteTax ::: ' + mediaCostCreditNoteTax);
                        totalAgencyCommDecimal = agencyCommissionForActual;
                        System.debug('totalAgencyCommDecimal ::: ' + totalAgencyCommDecimal);
                        agencyCommTax = acCommissionTax;
                        System.debug('agencyCommTax ::: ' + agencyCommTax);
                        agencyCommCreditNoteTax = acCommissionCreditNoteTax;
                        System.debug('agencyCommCreditNoteTax ::: ' + agencyCommCreditNoteTax);
                    }
                }
                String TotalMediaCost;
                String TotalAgencyComm;
                if(invoiceType != 'CN_O_T'){
                    TotalMediaCost = String.format(totalMediaCostDecimalExceptCreditNote.format(), args); // media type으로 구분된 모든 Billing Detail의 Actual Cost 합계
                    TotalAgencyComm = String.format(totalAgencyCommDecimalExceptCreditNote.format(), args); // media type으로 구분된 모든 Billing Detail의 Agency Commission 합계    
                }else{
                    TotalMediaCost = String.format(totalMediaCostDecimal.format(), args); // media type으로 구분된 모든 Billing Detail의 Actual Cost 합계
                    TotalAgencyComm = String.format(totalAgencyCommDecimal.format(), args); // media type으로 구분된 모든 Billing Detail의 Agency Commission 합계
                }
                
                totalMediaAgencyCreditNoteDecimal = totalMediaCostDecimal + totalAgencyCommDecimal;                
                totalMediaAgencyCommDecimal = totalMediaAgencyCreditNoteDecimal - totalCreditNoteDecimal;
                totalMediaAgencyCreditNoteTaxDecimal = totalMediaAgencyCommDecimal + totalCreditNoteTaxDecimal;
                Decimal renewalTax = mediaCostTax + agencyCommTax + mediaCostCreditNoteTax + agencyCommCreditNoteTax;
                String totalMediaAgency = String.format((totalMediaAgencyCommDecimal.format()), args);            
                String totalMediaAgencyCreditNoteTax = String.format((totalMediaAgencyCreditNoteTaxDecimal.format()), args);
                String totalMediaAgencyCreditNote = String.format(totalMediaAgencyCreditNoteDecimal.format(), args);
                system.debug('totalMediaCostDecimal : ' + totalMediaCostDecimal);
                system.debug('totalAgencyCommDecimal : ' + totalAgencyCommDecimal);
                system.debug('totalMediaAgencyCreditNoteDecimal : ' + totalMediaAgencyCreditNoteDecimal);
                system.debug('totalMediaAgencyCommDecimal : ' + totalMediaAgencyCommDecimal);
                system.debug('totalCreditNoteDecimal : ' + totalCreditNoteDecimal);
                system.debug('totalCreditNoteTaxDecimal : ' + totalCreditNoteTaxDecimal);
                String taxString = bill.BillingClient__r.Tax__c == null ? '0' : bill.BillingClient__r.Tax__c;
                Decimal tax = Decimal.valueOf(taxString);
                String VAT = taxString;
    
                String totalCreditNote = String.format(totalCreditNoteDecimal.format(), args);
                VATCostDecimal = renewalTax;            
                VATCostDecimal = VATCostDecimal.setScale(0,RoundingMode.FLOOR);
                if(bill.Total_Tax__c != null){
                    VATCostDecimal = bill.Total_Tax__c;
                }
                String VATCost = String.format(VATCostDecimal.format(), args);
    
                grandTotalDecimal = totalMediaAgencyCreditNoteDecimal + VATCostDecimal;
                String GrandTotal = String.format(grandTotalDecimal.format(), args);
                Decimal GrandTotal_Fee = totalMediaAgencyCreditNoteDecimal + feeTotal;
                String Fee_GrandTotal = String.format(GrandTotal_Fee.format(), args);
                GrandTotal_FeeCost = Fee_GrandTotal;
                invoiceTemplateWrapper itwWrapper = new invoiceTemplateWrapper();
                if(bill.ForCurrency__c) {
                    // 2024-10-14 장시우 부국장 요청 Fee Table에 있는 Grand Total 합쳐진 row 하나 더 만들어달라.
                    Decimal GrandTotal_Fee_Foreign = (totalMediaAgencyCreditNoteDecimal + feeTotal) * exchangeRate;
                    GrandTotal_Fee_Foreign = GrandTotal_Fee_Foreign.setScale(2,RoundingMode.HALF_UP);
                    String Fee_GrandTotal_Foreign = String.format(GrandTotal_Fee_Foreign.format(), args);
                    GrandTotal_FeeCost_Foreign = Fee_GrandTotal_Foreign;

                    Decimal TotalMediaCostDecimal_Foreign = 0;
                    Decimal TotalAgencyCommDecimal_Foreign = 0;
                    if(invoiceType != 'CN_O_T'){
                        TotalMediaCostDecimal_Foreign = totalMediaCostDecimalExceptCreditNote * exchangeRate;
                        TotalAgencyCommDecimal_Foreign = totalAgencyCommDecimalExceptCreditNote * exchangeRate;    
                    }else{
                        TotalMediaCostDecimal_Foreign = totalMediaCostDecimal * exchangeRate;
                        TotalAgencyCommDecimal_Foreign = totalAgencyCommDecimal * exchangeRate;
                    }
                    Decimal totalMediaAgencyCost_Foreign = (totalMediaAgencyCreditNoteDecimal-totalCreditNoteDecimal) * exchangeRate;
                    Decimal VATCostDecimal_Foreign = VATCostDecimal * exchangeRate;
                    Decimal GrandTotalDecimal_Foreign = grandTotalDecimal * exchangeRate;
                    Decimal totalCreditNoteDecimal_Foreign = totalCreditNoteDecimal * exchangeRate;
                    Decimal totalMediaAgencyCreditNoteDecimal_Foreign = totalMediaAgencyCreditNoteDecimal * exchangeRate;
                    Decimal totalMediaAgencyCreditNoteTaxDecimal_Foreign = totalMediaAgencyCreditNoteTaxDecimal * exchangeRate;
    
                    TotalMediaCostDecimal_Foreign = TotalMediaCostDecimal_Foreign.setScale(2, RoundingMode.HALF_UP);
                    TotalAgencyCommDecimal_Foreign = TotalAgencyCommDecimal_Foreign.setScale(2, RoundingMode.HALF_UP);
                    totalMediaAgencyCost_Foreign = totalMediaAgencyCost_Foreign.setScale(2, RoundingMode.HALF_UP);
                    VATCostDecimal_Foreign = VATCostDecimal_Foreign.setScale(2, RoundingMode.HALF_UP);
                    GrandTotalDecimal_Foreign = GrandTotalDecimal_Foreign.setScale(2, RoundingMode.HALF_UP);
                    totalCreditNoteDecimal_Foreign = totalCreditNoteDecimal_Foreign.setScale(2, RoundingMode.HALF_UP);
                    totalMediaAgencyCreditNoteDecimal_Foreign = totalMediaAgencyCreditNoteDecimal_Foreign.setScale(2, RoundingMode.HALF_UP);
                    totalMediaAgencyCreditNoteTaxDecimal_Foreign = totalMediaAgencyCreditNoteTaxDecimal_Foreign.setScale(2, RoundingMode.HALF_UP);
    
                    String totalMediaCost_Foreign = String.format(TotalMediaCostDecimal_Foreign.format(), args);
                    String TotalAgencyComm_Foreign = String.format(TotalAgencyCommDecimal_Foreign.format(), args);
                    String TotalMediaAgency_Foreign = String.format(totalMediaAgencyCost_Foreign.format(), args);
                    String VATCost_Foreign = String.format(VATCostDecimal_Foreign.format(), args);
                    String GrandTotal_Foreign = String.format(GrandTotalDecimal_Foreign.format(), args);
                    String totalCreditNote_Foreign = String.format(totalCreditNoteDecimal_Foreign.format(), args);
                    String totalMediaAgencyCreditNote_Foreign = String.format(totalMediaAgencyCreditNoteDecimal_Foreign.format(), args);
                    String totalMediaAgencyCreditNoteTax_Foreign = String.format(totalMediaAgencyCreditNoteTaxDecimal_Foreign.format(), args);
    
                    itwWrapper = new invoiceTemplateWrapper(totalMediaCost, TotalAgencyComm, totalMediaAgency, VAT, VATCost, GrandTotal,
                                                            totalMediaCost_Foreign, TotalAgencyComm_Foreign, TotalMediaAgency_Foreign, VATCost_Foreign,
                                                            GrandTotal_Foreign,totalMediaAgencyCreditNote, totalMediaAgencyCreditNote_Foreign,
                                                            totalCreditNote, totalCreditNote_Foreign, 
                                                            totalMediaAgencyCreditNoteTax, totalMediaAgencyCreditNoteTax_Foreign,Fee_GrandTotal , Fee_GrandTotal_Foreign);
                } else {
                    itwWrapper = new invoiceTemplateWrapper(totalMediaCost, TotalAgencyComm, totalMediaAgency, VAT, VATCost, GrandTotal,
                    totalMediaAgencyCreditNote, totalCreditNote, totalMediaAgencyCreditNoteTax, Fee_GrandTotal);
                }
    
                itwWrapperList.add(itwWrapper);
            }else if(invoiceType == 'CN_O_M'){
                for(String poKey : poNumberMap.keySet()){
                    Map<String, List<BillingDetail__c>> bdMap = poNumberMap.get(poKey);
        
                    Decimal totalMediaCostDecimal = 0; // media type으로 구분된 모든 Billing Detail의 Actual Cost 합계
                    Decimal totalMediaCostDecimalExceptCreditNote = 0; // media type으로 구분된 모든 Billing Detail의 Actual Cost 합계 - Credit note 제외
                    Decimal totalAgencyCommDecimalExceptCreditNote = 0; // media type으로 구분된 모든 Billing Detail의 Agency Commission 합계 - Credit note 제외
                    Decimal totalAgencyCommDecimal = 0; // media type으로 구분된 모든 Billing Detail의 Agency Commission 합계
                    Decimal totalMediaAgencyCommDecimal = 0; // media type으로 구분된 Credit Note 제외한 Billing Detail의 (Actual Cost + Agency Commission) 합계
                    Decimal totalMediaAgencyCreditNoteDecimal = 0; // media type으로 구분된 모든 Billing Detail의 Actual Cost + Agency Commission 합계
                    Decimal totalMediaAgencyCreditNoteTaxDecimal = 0; // media type으로 구분된 Tax 적용하는 모든 Billing Detail의 Actual Cost + Agency Commission 합계
                    // Decimal totalMediaAgencyDecimal = 0;
                    Decimal VATCostDecimal = 0; // media type으로 구분된 전체 총액의 VAT 금액
                    Decimal grandTotalDecimal = 0; // media type으로 구분된 전체 총액 + VAT 금액
                    Decimal totalCreditNoteDecimal = 0; // media type으로 구분된 Credit Note의 합계
                    Decimal totalCreditNoteDecimalMedia = 0;
                    Decimal totalCreditNoteDecimalAgency = 0;
                    Decimal totalCreditNoteTaxDecimal = 0; // media type으로 구분된 Tax 적용하는 Credit Note의 합계
                    Decimal mediaCostTax = 0;
                    Decimal agencyCommTax = 0;
                    Decimal mediaCostCreditNoteTax = 0;
                    Decimal agencyCommCreditNoteTax = 0;
                    List<billingDetailWrapper> dataWrapper = new List<billingDetailWrapper>();
                    for (String mediaType : bdMap.keySet()) {
                        List<BillingDetail__c> bdList = bdMap.get(mediaType);
                        billingDetailWrapper bdw = new billingDetailWrapper();
                        bdw.mediaType = mediaType;
                        bdw.bdListByType = bdList;
                        Decimal totalMediaCost = 0;
                        Decimal totalMediaCostExceptCreditNote = 0;
                        Decimal totalAgencyCommExceptCreditNote = 0;
                        Decimal totalMediaCostTax = 0;
                        Decimal totalMediaCostCreditNoteTax = 0;
                        Decimal acCommission = 0;
                        Decimal acCommissionTax = 0;
                        Decimal acCommissionCreditNoteTax = 0;
                        Decimal agencyCommissionForActual = 0;
        
                        // media type에 따라 구분(Billing / Billing Detail)
                        for(BillingDetail__c bd : bdList) {                    
                            System.debug(' - totalMediaCost : ' + totalMediaCost);
                            System.debug(' - bd.ActualCost__c : ' + bd.ActualCost__c);
                            String taxStrs = bill.BillingClient__r.Tax__c == null ? '0' : bill.BillingClient__r.Tax__c;
                            if(bd.MediaPlan__r.MediaSubtype__c == 'Penalty' || bd.MediaPlan__r.MediaSubtype__c == 'Media Incentive'){
                                taxStrs = '0';
                            }
                            Decimal taxstr = Decimal.valueOf(taxStrs);
        
                            acCommission = bd.MediaPlanDetail__r.MediaPlan__r.AC__c != null ? bd.MediaPlanDetail__r.MediaPlan__r.AC__c : 0;
        
                            if (bd.Credit_Note__c ){                            
                                totalMediaCost += bd.ActualCost__c;
                                totalCreditNoteDecimalMedia += bd.ActualCost__c;
                                totalCreditNoteDecimalAgency += bd.AgencyCommissionForActual__c;
                                agencyCommissionForActual += bd.AgencyCommissionForActual__c;    
                                if (bd.Credit_Note_Tax__c){
                                // Default PDF 분기별 금액 담기                                
                                    totalMediaCost += bd.ActualCost__c;
                                    totalMediaCostCreditNoteTax += (bd.ActualCost__c * (taxstr/100)).setScale(0, RoundingMode.HALF_UP);
                                    agencyCommissionForActual += bd.AgencyCommissionForActual__c;
                                    acCommissionCreditNoteTax += (bd.AgencyCommissionForActual__c * (taxstr/100)).setScale(0, RoundingMode.HALF_UP);
                                }
                            }
                        }
                        bdw.agencyCommPercent = String.format(acCommission.format(), args);
                        bdw.mediaCostByType = String.format(totalMediaCost.format(), args);
                        bdw.agencyComm = String.format(agencyCommissionForActual.format(), args);
                        Decimal totalCost = totalMediaCost + agencyCommissionForActual;
                        bdw.subTotalByType = String.format(totalCost.format(), args);
                        if(bill.ForCurrency__c) {
                            Decimal totalMediaCost_Foreign = totalMediaCost * exchangeRate;
                            Decimal acComTotal_Foreign = agencyCommissionForActual * exchangeRate;
                            Decimal totalCost_Foreign = totalCost * exchangeRate;
        
                            totalMediaCost_Foreign = totalMediaCost_Foreign.setScale(2, RoundingMode.HALF_UP);
                            acComTotal_Foreign = acComTotal_Foreign.setScale(2, RoundingMode.HALF_UP);
                            totalCost_Foreign = totalCost_Foreign.setScale(2, RoundingMode.HALF_UP);
        
                            bdw.mediaCostByType_Foreign = String.format(totalMediaCost_Foreign.format(), args);
                            bdw.agencyComm_Foreign = String.format(acComTotal_Foreign.format(), args);
                            bdw.subTotalByType_Foreign = String.format(totalCost_Foreign.format(), args);
                        }
    
                        dataWrapper.add(bdw);
        
                        totalMediaCostDecimal += totalMediaCost;
                        mediaCostTax += totalMediaCostTax;
                        mediaCostCreditNoteTax += totalMediaCostCreditNoteTax;
                        totalAgencyCommDecimal += agencyCommissionForActual;
                        agencyCommTax += acCommissionTax;
                        agencyCommCreditNoteTax += acCommissionCreditNoteTax;
                        totalMediaCostDecimalExceptCreditNote += totalMediaCostExceptCreditNote;
                        totalAgencyCommDecimalExceptCreditNote += totalAgencyCommExceptCreditNote;
                    }
                    
                    String TotalMediaCost = String.format(totalMediaCostDecimal.format(), args); // media type으로 구분된 모든 Billing Detail의 Actual Cost 합계
                    String TotalAgencyComm = String.format(totalAgencyCommDecimal.format(), args); // media type으로 구분된 모든 Billing Detail의 Agency Commission 합계
                    
                    totalMediaAgencyCreditNoteDecimal = totalMediaCostDecimal + totalAgencyCommDecimal;
                    Decimal totalMediaAgencyExceptCreditNoteDecimal = totalMediaCostDecimalExceptCreditNote + totalAgencyCommDecimalExceptCreditNote;
                    totalMediaAgencyCommDecimal = totalMediaAgencyCreditNoteDecimal - totalCreditNoteDecimal;
                    system.debug('totalMediaCostDecimal : ' + totalMediaCostDecimal);
                    system.debug('totalAgencyCommDecimal : ' + totalAgencyCommDecimal);
                    system.debug('totalMediaAgencyCreditNoteDecimal : ' + totalMediaAgencyCreditNoteDecimal);
                    system.debug('totalMediaAgencyCommDecimal : ' + totalMediaAgencyCommDecimal);
                    system.debug('totalCreditNoteDecimal : ' + totalCreditNoteDecimal);
                    system.debug('totalCreditNoteTaxDecimal : ' + totalCreditNoteTaxDecimal);
                    totalMediaAgencyCreditNoteTaxDecimal = totalMediaAgencyCommDecimal + totalCreditNoteTaxDecimal;
                    Decimal renewalTax = mediaCostTax + agencyCommTax + mediaCostCreditNoteTax + agencyCommCreditNoteTax;
                    String totalMediaAgency = String.format((totalMediaAgencyCommDecimal.format()), args);
                    
                    String totalMediaAgencyCreditNoteTax = String.format((totalMediaAgencyCreditNoteTaxDecimal.format()), args);
                    String totalMediaAgencyCreditNote = String.format(totalMediaAgencyCreditNoteDecimal.format(), args);
        
                    String taxString = bill.BillingClient__r.Tax__c == null ? '0' : bill.BillingClient__r.Tax__c;
                    Decimal tax = Decimal.valueOf(taxString);
                    String VAT = taxString;
        
                    String totalCreditNote = String.format(totalCreditNoteDecimal.format(), args);
                    VATCostDecimal = renewalTax;
                    
                    VATCostDecimal = VATCostDecimal.setScale(0,RoundingMode.FLOOR);
                    if(bill.Total_Tax__c != null){
                        VATCostDecimal = bill.Total_Tax__c;
                    }
                    String VATCost = String.format(VATCostDecimal.format(), args);
        
                    grandTotalDecimal = totalMediaAgencyCreditNoteDecimal + VATCostDecimal;
                    String GrandTotal = String.format(grandTotalDecimal.format(), args);
                    Decimal GrandTotal_Fee = totalMediaAgencyCreditNoteDecimal + feeTotal;
                    String Fee_GrandTotal = String.format(GrandTotal_Fee.format(), args);
                    GrandTotal_FeeCost = Fee_GrandTotal;
                    invoiceTemplateWrapper itwWrapper = new invoiceTemplateWrapper();
                    if(bill.ForCurrency__c) {
                        // 2024-10-14 장시우 부국장 요청 Fee Table에 있는 Grand Total 합쳐진 row 하나 더 만들어달라.
                        Decimal GrandTotal_Fee_Foreign = (totalMediaAgencyCreditNoteDecimal + feeTotal) * exchangeRate;
                        GrandTotal_Fee_Foreign = GrandTotal_Fee_Foreign.setScale(2,RoundingMode.HALF_UP);
                        String Fee_GrandTotal_Foreign = String.format(GrandTotal_Fee_Foreign.format(), args);
                        GrandTotal_FeeCost_Foreign = Fee_GrandTotal_Foreign;

                        Decimal TotalMediaCostDecimal_Foreign = totalMediaCostDecimal * exchangeRate;
                        Decimal TotalAgencyCommDecimal_Foreign = totalAgencyCommDecimal * exchangeRate;
                        Decimal totalMediaAgencyCost_Foreign = (totalMediaAgencyCreditNoteDecimal-totalCreditNoteDecimal) * exchangeRate;
                        Decimal VATCostDecimal_Foreign = VATCostDecimal * exchangeRate;
                        Decimal GrandTotalDecimal_Foreign = grandTotalDecimal * exchangeRate;
                        Decimal totalCreditNoteDecimal_Foreign = totalCreditNoteDecimal * exchangeRate;
                        Decimal totalMediaAgencyCreditNoteDecimal_Foreign = totalMediaAgencyCreditNoteDecimal * exchangeRate;
                        Decimal totalMediaAgencyCreditNoteTaxDecimal_Foreign = totalMediaAgencyCreditNoteTaxDecimal * exchangeRate;
        
                        TotalMediaCostDecimal_Foreign = TotalMediaCostDecimal_Foreign.setScale(2, RoundingMode.HALF_UP);
                        TotalAgencyCommDecimal_Foreign = TotalAgencyCommDecimal_Foreign.setScale(2, RoundingMode.HALF_UP);
                        totalMediaAgencyCost_Foreign = totalMediaAgencyCost_Foreign.setScale(2, RoundingMode.HALF_UP);
                        VATCostDecimal_Foreign = VATCostDecimal_Foreign.setScale(2, RoundingMode.HALF_UP);
                        GrandTotalDecimal_Foreign = GrandTotalDecimal_Foreign.setScale(2, RoundingMode.HALF_UP);
                        totalCreditNoteDecimal_Foreign = totalCreditNoteDecimal_Foreign.setScale(2, RoundingMode.HALF_UP);
                        totalMediaAgencyCreditNoteDecimal_Foreign = totalMediaAgencyCreditNoteDecimal_Foreign.setScale(2, RoundingMode.HALF_UP);
                        totalMediaAgencyCreditNoteTaxDecimal_Foreign = totalMediaAgencyCreditNoteTaxDecimal_Foreign.setScale(2, RoundingMode.HALF_UP);
        
                        String totalMediaCost_Foreign = String.format(TotalMediaCostDecimal_Foreign.format(), args);
                        String TotalAgencyComm_Foreign = String.format(TotalAgencyCommDecimal_Foreign.format(), args);
                        String TotalMediaAgency_Foreign = String.format(totalMediaAgencyCost_Foreign.format(), args);
                        String VATCost_Foreign = String.format(VATCostDecimal_Foreign.format(), args);
                        String GrandTotal_Foreign = String.format(GrandTotalDecimal_Foreign.format(), args);
                        String totalCreditNote_Foreign = String.format(totalCreditNoteDecimal_Foreign.format(), args);
                        String totalMediaAgencyCreditNote_Foreign = String.format(totalMediaAgencyCreditNoteDecimal_Foreign.format(), args);
                        String totalMediaAgencyCreditNoteTax_Foreign = String.format(totalMediaAgencyCreditNoteTaxDecimal_Foreign.format(), args);
        
                        itwWrapper = new invoiceTemplateWrapper(dataWrapper, totalMediaCost, TotalAgencyComm, totalMediaAgency, VAT, VATCost, GrandTotal,
                                                                totalMediaCost_Foreign, TotalAgencyComm_Foreign, TotalMediaAgency_Foreign, VATCost_Foreign,
                                                                GrandTotal_Foreign,totalMediaAgencyCreditNote, totalMediaAgencyCreditNote_Foreign,
                                                                totalCreditNote, totalCreditNote_Foreign, 
                                                                totalMediaAgencyCreditNoteTax, totalMediaAgencyCreditNoteTax_Foreign ,Fee_GrandTotal , Fee_GrandTotal_Foreign);
                    } else {
                        itwWrapper = new invoiceTemplateWrapper(dataWrapper, totalMediaCost, TotalAgencyComm, totalMediaAgency, VAT, VATCost, GrandTotal,
                        totalMediaAgencyCreditNote, totalCreditNote, totalMediaAgencyCreditNoteTax, Fee_GrandTotal);
                    }
        
                    itwWrapperList.add(itwWrapper);
                }
            }else{
                Map<String, List<BillingDetail__c>> lineNumberMap = new Map<String, List<BillingDetail__c>>();
                for(BillingDetail__c bd : billingDetails) {
                    System.debug('bd :: ' + bd);                
                    if(selectedFields.contains('InvoiceDescription__c')){
                        if(bd.InvoiceDescription__c == ''){
                            bd.InvoiceDescription__c = bd.MediaPlan__r.Description__c != null ? bd.MediaPlan__r.Description__c : '';
                        }
                    }
                    
                    if(bd.ActualCost__c == 0 && bd.AgencyCommissionForActual__c == 0 && bd.MediaCommissionForActual__c == 0) {
                        continue;
                    }
                    if(!bd.MediaType__c.contains('Fee')){
                        if(lineNumberMap.get(bd.Line_Number__c) == null) {
                            List<BillingDetail__c> bdList = new List<BillingDetail__c>();
                            bdList.add(bd);
                            lineNumberMap.put(bd.Line_Number__c, bdList);
                        } else {
                            List<BillingDetail__c> bdList = lineNumberMap.get(bd.Line_Number__c);
                            bdList.add(bd);
                            lineNumberMap.put(bd.Line_Number__c, bdList);
                        }
                    }
                }
                System.debug('lineNumberMap ::: ' + lineNumberMap);
                if(invoiceType == 'G_GC_AC_M' || invoiceType == 'G_CN_O_M' || invoiceType == 'G_GC_M_AC_T' || invoiceType == 'G_AC_O_M' || invoiceType == 'G_GC_O_M'){
    
                    Decimal totalMediaCostDecimal = 0; // media type으로 구분된 모든 Billing Detail의 Actual Cost 합계
                    Decimal totalAgencyCommDecimal = 0; // media type으로 구분된 모든 Billing Detail의 Agency Commission 합계
                    Decimal totalMediaCostDecimalExceptCreditNote = 0; // media type으로 구분된 모든 Billing Detail의 Actual Cost 합계 - Credit note 제외
                    Decimal totalAgencyCommDecimalExceptCreditNote = 0; // media type으로 구분된 모든 Billing Detail의 Agency Commission 합계 - Credit note 제외
                    Decimal totalMediaAgencyCommDecimal = 0; // media type으로 구분된 Credit Note 제외한 Billing Detail의 (Actual Cost + Agency Commission) 합계
                    Decimal totalMediaAgencyCreditNoteDecimal = 0; // media type으로 구분된 모든 Billing Detail의 Actual Cost + Agency Commission 합계
                    Decimal totalMediaAgencyCreditNoteTaxDecimal = 0; // media type으로 구분된 Tax 적용하는 모든 Billing Detail의 Actual Cost + Agency Commission 합계
                    // Decimal totalMediaAgencyDecimal = 0;
                    Decimal VATCostDecimal = 0; // media type으로 구분된 전체 총액의 VAT 금액
                    Decimal grandTotalDecimal = 0; // media type으로 구분된 전체 총액 + VAT 금액
                    Decimal totalCreditNoteDecimal = 0; // media type으로 구분된 Credit Note의 합계
                    Decimal totalCreditNoteTaxDecimal = 0; // media type으로 구분된 Tax 적용하는 Credit Note의 합계
                    Decimal mediaCostTax = 0;
                    Decimal agencyCommTax = 0;
                    Decimal totalCreditNoteDecimalMedia = 0;
                    Decimal totalCreditNoteDecimalAgency = 0;
                    Decimal mediaCostCreditNoteTax = 0;
                    Decimal agencyCommCreditNoteTax = 0;
                    List<billingDetailWrapper> dataWrapper = new List<billingDetailWrapper>();
                    
                    for (String lineNumber : lineNumberMap.keySet()) {
                        List<BillingDetail__c> bdList = lineNumberMap.get(lineNumber);
                        billingDetailWrapper bdw = new billingDetailWrapper();
                        bdw.mediaType = lineNumber;
                        bdw.bdListByType = bdList;
                        Decimal totalMediaCost = 0;
                        Decimal totalMediaCostTax = 0;
                        Decimal totalMediaCostCreditNoteTax = 0;
                        Decimal totalMediaCostExceptCreditNote = 0;
                        Decimal totalAgencyCommExceptCreditNote = 0;
                        Decimal acCommission = 0;
                        Decimal acCommissionTax = 0;
                        Decimal acCommissionCreditNoteTax = 0;
                        Decimal agencyCommissionForActual = 0;
                        
                        // Line Number에 따라 구분(Billing / Billing Detail)
                        for(BillingDetail__c bd : bdList) {                    
                            System.debug(' - totalMediaCost : ' + totalMediaCost);
                            System.debug(' - bd.ActualCost__c : ' + bd.ActualCost__c);
                            System.debug(' - totalMediaCostExceptCreditNote : ' + totalMediaCostExceptCreditNote);
                            String taxStrs = bill.BillingClient__r.Tax__c == null ? '0' : bill.BillingClient__r.Tax__c;
                            if(bd.MediaPlan__r.MediaSubtype__c == 'Penalty' || bd.MediaPlan__r.MediaSubtype__c == 'Media Incentive'){
                                taxStrs = '0';
                            }
                            Decimal taxstr = Decimal.valueOf(taxStrs);
        
                            // Default PDF 분기별 금액 담기
                            if(invoiceType == 'G_GC_AC_M' || invoiceType == 'G_GC_M_AC_T'){
                                totalMediaCost += bd.ActualCost__c;
                                agencyCommissionForActual += bd.AgencyCommissionForActual__c;
                                totalMediaCostExceptCreditNote += bd.Credit_Note__c ? 0 : bd.ActualCost__c;
                                totalAgencyCommExceptCreditNote += bd.Credit_Note__c ? 0 : bd.AgencyCommissionForActual__c;
                            }else if(invoiceType == 'G_AC_O_M'){
                                totalAgencyCommExceptCreditNote += bd.Credit_Note__c ? 0 : bd.AgencyCommissionForActual__c;
                                agencyCommissionForActual += bd.AgencyCommissionForActual__c;
                            }else if(invoiceType == 'G_GC_O_M'){
                                totalMediaCostExceptCreditNote += bd.Credit_Note__c ? 0 : bd.ActualCost__c;
                                totalMediaCost += bd.ActualCost__c;
                            }else if(invoiceType == 'G_CN_O_M'){
                                totalMediaCost += bd.ActualCost__c;
                                agencyCommissionForActual += bd.AgencyCommissionForActual__c;
                            }
        
                            acCommission = bd.MediaPlanDetail__r.MediaPlan__r.AC__c != null ? bd.MediaPlanDetail__r.MediaPlan__r.AC__c : 0;
        
                            if (bd.Credit_Note__c ){
                                // Default PDF 분기별 금액 담기
                                if(invoiceType == 'G_GC_AC_M' || invoiceType == 'G_CN_O_M' || invoiceType == 'G_GC_M_AC_T'){
                                    totalCreditNoteDecimal += bd.ActualCost__c;
                                    totalCreditNoteDecimal += bd.AgencyCommissionForActual__c;    
                                    totalCreditNoteDecimalMedia += bd.ActualCost__c;
                                    totalCreditNoteDecimalAgency += bd.AgencyCommissionForActual__c;
                                }else if(invoiceType == 'G_AC_O_M'){
                                    totalCreditNoteDecimalAgency += bd.AgencyCommissionForActual__c;
                                    totalCreditNoteDecimal += bd.AgencyCommissionForActual__c;
                                }else if(invoiceType == 'G_GC_O_M'){
                                    totalCreditNoteDecimalMedia += bd.ActualCost__c;
                                    totalCreditNoteDecimal += bd.ActualCost__c;    
                                }
                                
                                if (bd.Credit_Note_Tax__c){
                                    // Default PDF 분기별 금액 담기
                                    if(invoiceType == 'G_GC_AC_M' || invoiceType == 'G_CN_O_M' || invoiceType == 'G_GC_M_AC_T'){
                                        totalCreditNoteTaxDecimal += bd.ActualCost__c;
                                        totalMediaCostCreditNoteTax += (bd.ActualCost__c * (taxstr/100)).setScale(0, RoundingMode.HALF_UP);
                                        totalCreditNoteTaxDecimal += bd.AgencyCommissionForActual__c;
                                        acCommissionCreditNoteTax += (bd.AgencyCommissionForActual__c * (taxstr/100)).setScale(0, RoundingMode.HALF_UP);
                                    }else if(invoiceType == 'G_AC_O_M'){
                                        totalCreditNoteTaxDecimal += bd.AgencyCommissionForActual__c;
                                        acCommissionCreditNoteTax += (bd.AgencyCommissionForActual__c * (taxstr/100)).setScale(0, RoundingMode.HALF_UP);
                                    }else if(invoiceType == 'G_GC_O_M'){
                                        totalCreditNoteTaxDecimal += bd.ActualCost__c;
                                        totalMediaCostCreditNoteTax += (bd.ActualCost__c * (taxstr/100)).setScale(0, RoundingMode.HALF_UP);
                                    }
                                    
                                }
                            }else{
                                // Default PDF 분기별 금액 담기
                                if(invoiceType == 'G_GC_AC_M' || invoiceType == 'G_CN_O_M' || invoiceType == 'G_GC_M_AC_T'){
                                    totalMediaCostTax += (bd.ActualCost__c * (taxstr/100)).setScale(0, RoundingMode.HALF_UP);
                                    acCommissionTax += (bd.AgencyCommissionForActual__c * (taxstr/100)).setScale(0, RoundingMode.HALF_UP);  
                                }else if(invoiceType == 'G_AC_O_M'){
                                    acCommissionTax += (bd.AgencyCommissionForActual__c * (taxstr/100)).setScale(0, RoundingMode.HALF_UP);
                                }else if(invoiceType == 'G_GC_O_M'){
                                    totalMediaCostTax += (bd.ActualCost__c * (taxstr/100)).setScale(0, RoundingMode.HALF_UP);
                                }
                                
                            }
                        }
                        bdw.agencyCommPercent = String.format(acCommission.format(), args);
                        bdw.mediaCostByType = String.format(totalMediaCost.format(), args);
                        bdw.agencyComm = String.format(agencyCommissionForActual.format(), args);
                        Decimal totalCost = totalMediaCost + agencyCommissionForActual;
                        bdw.subTotalByType = String.format(totalCost.format(), args);
                        if(bill.ForCurrency__c) {
                            Decimal totalMediaCost_Foreign = totalMediaCost * exchangeRate;
                            Decimal acComTotal_Foreign = agencyCommissionForActual * exchangeRate;
                            Decimal totalCost_Foreign = totalCost * exchangeRate;
        
                            totalMediaCost_Foreign = totalMediaCost_Foreign.setScale(2, RoundingMode.HALF_UP);
                            acComTotal_Foreign = acComTotal_Foreign.setScale(2, RoundingMode.HALF_UP);
                            totalCost_Foreign = totalCost_Foreign.setScale(2, RoundingMode.HALF_UP);
        
                            bdw.mediaCostByType_Foreign = String.format(totalMediaCost_Foreign.format(), args);
                            bdw.agencyComm_Foreign = String.format(acComTotal_Foreign.format(), args);
                            bdw.subTotalByType_Foreign = String.format(totalCost_Foreign.format(), args);
                        }
        
                        dataWrapper.add(bdw);
        
                        totalMediaCostDecimal += totalMediaCost;
                        mediaCostTax += totalMediaCostTax;
                        mediaCostCreditNoteTax += totalMediaCostCreditNoteTax;
                        totalAgencyCommDecimal += agencyCommissionForActual;
                        agencyCommTax += acCommissionTax;
                        agencyCommCreditNoteTax += acCommissionCreditNoteTax;
                        totalMediaCostDecimalExceptCreditNote += totalMediaCostExceptCreditNote;
                        System.debug(' - totalMediaCostExceptCreditNote : ' + totalMediaCostExceptCreditNote);
                        totalAgencyCommDecimalExceptCreditNote += totalAgencyCommExceptCreditNote;
                        System.debug(' - totalAgencyCommExceptCreditNote : ' + totalAgencyCommExceptCreditNote);
                    }
                    String TotalMediaCost;
                    String TotalAgencyComm;
                    if(invoiceType != 'G_CN_O_M'){
                        TotalMediaCost = String.format(totalMediaCostDecimalExceptCreditNote.format(), args); // line number로 구분된 모든 Billing Detail의 Actual Cost 합계
                        TotalAgencyComm = String.format(totalAgencyCommDecimalExceptCreditNote.format(), args); // line number로 구분된 모든 Billing Detail의 Agency Commission 합계
                    }else{
                        TotalMediaCost = String.format(totalMediaCostDecimal.format(), args); // media type으로 구분된 모든 Billing Detail의 Actual Cost 합계
                        TotalAgencyComm = String.format(totalAgencyCommDecimal.format(), args); // media type으로 구분된 모든 Billing Detail의 Agency Commission 합계
                    }
        
                    totalMediaAgencyCreditNoteDecimal = totalMediaCostDecimal + totalAgencyCommDecimal;
                    Decimal totalMediaAgencyExceptCreditNoteDecimal = totalMediaCostDecimalExceptCreditNote + totalAgencyCommDecimalExceptCreditNote;
                    totalMediaAgencyCommDecimal = totalMediaAgencyCreditNoteDecimal - totalCreditNoteDecimal;
                    system.debug('totalMediaCostDecimal : ' + totalMediaCostDecimal);
                    system.debug('totalAgencyCommDecimal : ' + totalAgencyCommDecimal);
                    system.debug('totalMediaAgencyCreditNoteDecimal : ' + totalMediaAgencyCreditNoteDecimal);
                    system.debug('totalMediaAgencyCommDecimal : ' + totalMediaAgencyCommDecimal);
                    system.debug('totalCreditNoteDecimal : ' + totalCreditNoteDecimal);
                    system.debug('totalCreditNoteTaxDecimal : ' + totalCreditNoteTaxDecimal);
                    totalMediaAgencyCreditNoteTaxDecimal = totalMediaAgencyCommDecimal + totalCreditNoteTaxDecimal;
                    Decimal renewalTax = mediaCostTax + agencyCommTax + mediaCostCreditNoteTax + agencyCommCreditNoteTax;
                    String totalMediaAgency = String.format((totalMediaAgencyCommDecimal.format()), args);
                    
                    String totalMediaAgencyCreditNoteTax = String.format((totalMediaAgencyCreditNoteTaxDecimal.format()), args);
                    String totalMediaAgencyCreditNote;
                    if(invoiceType != 'G_CN_O_M'){
                        totalMediaAgencyCreditNote = String.format(totalMediaAgencyExceptCreditNoteDecimal.format(), args);
                    }else{
                        totalMediaAgencyCreditNote = String.format(totalMediaAgencyCreditNoteDecimal.format(), args);
                    }
        
                    String taxString = bill.BillingClient__r.Tax__c == null ? '0' : bill.BillingClient__r.Tax__c;
                    Decimal tax = Decimal.valueOf(taxString);
                    String VAT = taxString;
        
                    String totalCreditNote = String.format(totalCreditNoteDecimal.format(), args);
                    VATCostDecimal = renewalTax;
                    
                    VATCostDecimal = VATCostDecimal.setScale(0,RoundingMode.FLOOR);
                    if(bill.Total_Tax__c != null){
                        VATCostDecimal = bill.Total_Tax__c;
                    }
                    String VATCost = String.format(VATCostDecimal.format(), args);
        
                    grandTotalDecimal = totalMediaAgencyCreditNoteDecimal + VATCostDecimal;
                    String GrandTotal = String.format(grandTotalDecimal.format(), args);
                    Decimal GrandTotal_Fee = totalMediaAgencyCreditNoteDecimal + feeTotal;
                    String Fee_GrandTotal = String.format(GrandTotal_Fee.format(), args);
                    GrandTotal_FeeCost = Fee_GrandTotal;
                    invoiceTemplateWrapper itwWrapper = new invoiceTemplateWrapper();
                    if(bill.ForCurrency__c) {
                        // 2024-10-14 장시우 부국장 요청 Fee Table에 있는 Grand Total 합쳐진 row 하나 더 만들어달라.
                        Decimal GrandTotal_Fee_Foreign = (totalMediaAgencyCreditNoteDecimal + feeTotal) * exchangeRate;
                        GrandTotal_Fee_Foreign = GrandTotal_Fee_Foreign.setScale(2,RoundingMode.HALF_UP);
                        String Fee_GrandTotal_Foreign = String.format(GrandTotal_Fee_Foreign.format(), args);
                        GrandTotal_FeeCost_Foreign = Fee_GrandTotal_Foreign;

                        Decimal TotalMediaCostDecimal_Foreign = 0;
                        Decimal TotalAgencyCommDecimal_Foreign = 0;
                        Decimal totalMediaAgencyCost_Foreign = 0;
                        if(invoiceType == 'G_CN_O_M'){
                            TotalMediaCostDecimal_Foreign = totalMediaCostDecimal * exchangeRate;
                            TotalAgencyCommDecimal_Foreign = totalAgencyCommDecimal * exchangeRate;
                            totalMediaAgencyCost_Foreign = (totalMediaAgencyCreditNoteDecimal-totalCreditNoteDecimal) * exchangeRate;
                        }else{
                            TotalMediaCostDecimal_Foreign = totalMediaCostDecimalExceptCreditNote * exchangeRate;
                            TotalAgencyCommDecimal_Foreign = totalAgencyCommDecimalExceptCreditNote * exchangeRate;
                            totalMediaAgencyCost_Foreign = (totalMediaAgencyExceptCreditNoteDecimal) * exchangeRate;
                        }
                        
                        Decimal VATCostDecimal_Foreign = VATCostDecimal * exchangeRate;
                        Decimal GrandTotalDecimal_Foreign = grandTotalDecimal * exchangeRate;
                        Decimal totalCreditNoteDecimal_Foreign = totalCreditNoteDecimal * exchangeRate;
                        Decimal totalMediaAgencyCreditNoteDecimal_Foreign = totalMediaAgencyCreditNoteDecimal * exchangeRate;
                        Decimal totalMediaAgencyCreditNoteTaxDecimal_Foreign = totalMediaAgencyCreditNoteTaxDecimal * exchangeRate;
        
                        TotalMediaCostDecimal_Foreign = TotalMediaCostDecimal_Foreign.setScale(2, RoundingMode.HALF_UP);
                        TotalAgencyCommDecimal_Foreign = TotalAgencyCommDecimal_Foreign.setScale(2, RoundingMode.HALF_UP);
                        totalMediaAgencyCost_Foreign = totalMediaAgencyCost_Foreign.setScale(2, RoundingMode.HALF_UP);
                        VATCostDecimal_Foreign = VATCostDecimal_Foreign.setScale(2, RoundingMode.HALF_UP);
                        GrandTotalDecimal_Foreign = GrandTotalDecimal_Foreign.setScale(2, RoundingMode.HALF_UP);
                        totalCreditNoteDecimal_Foreign = totalCreditNoteDecimal_Foreign.setScale(2, RoundingMode.HALF_UP);
                        totalMediaAgencyCreditNoteDecimal_Foreign = totalMediaAgencyCreditNoteDecimal_Foreign.setScale(2, RoundingMode.HALF_UP);
                        totalMediaAgencyCreditNoteTaxDecimal_Foreign = totalMediaAgencyCreditNoteTaxDecimal_Foreign.setScale(2, RoundingMode.HALF_UP);
        
                        String totalMediaCost_Foreign = String.format(TotalMediaCostDecimal_Foreign.format(), args);
                        String TotalAgencyComm_Foreign = String.format(TotalAgencyCommDecimal_Foreign.format(), args);
                        String TotalMediaAgency_Foreign = String.format(totalMediaAgencyCost_Foreign.format(), args);
                        String VATCost_Foreign = String.format(VATCostDecimal_Foreign.format(), args);
                        String GrandTotal_Foreign = String.format(GrandTotalDecimal_Foreign.format(), args);
                        String totalCreditNote_Foreign = String.format(totalCreditNoteDecimal_Foreign.format(), args);
                        String totalMediaAgencyCreditNote_Foreign = String.format(totalMediaAgencyCreditNoteDecimal_Foreign.format(), args);
                        String totalMediaAgencyCreditNoteTax_Foreign = String.format(totalMediaAgencyCreditNoteTaxDecimal_Foreign.format(), args);
        
                        itwWrapper = new invoiceTemplateWrapper(dataWrapper, totalMediaCost, TotalAgencyComm, totalMediaAgency, VAT, VATCost, GrandTotal,
                                                                totalMediaCost_Foreign, TotalAgencyComm_Foreign, TotalMediaAgency_Foreign, VATCost_Foreign,
                                                                GrandTotal_Foreign,totalMediaAgencyCreditNote, totalMediaAgencyCreditNote_Foreign,
                                                                totalCreditNote, totalCreditNote_Foreign, 
                                                                totalMediaAgencyCreditNoteTax, totalMediaAgencyCreditNoteTax_Foreign, Fee_GrandTotal, Fee_GrandTotal_Foreign);
                    } else {
                        itwWrapper = new invoiceTemplateWrapper(dataWrapper, totalMediaCost, TotalAgencyComm, totalMediaAgency, VAT, VATCost, GrandTotal,
                        totalMediaAgencyCreditNote, totalCreditNote, totalMediaAgencyCreditNoteTax, Fee_GrandTotal);
                    }
                    itwWrapperList.add(itwWrapper);
                    System.debug('itwWrapperList.size() :: ' + itwWrapperList.size());
                }else{
                    Decimal totalMediaCostDecimal = 0; // media type으로 구분된 모든 Billing Detail의 Actual Cost 합계
                    Decimal totalAgencyCommDecimal = 0; // media type으로 구분된 모든 Billing Detail의 Agency Commission 합계
                    Decimal totalMediaAgencyCommDecimal = 0; // media type으로 구분된 Credit Note 제외한 Billing Detail의 (Actual Cost + Agency Commission) 합계
                    Decimal totalMediaAgencyCreditNoteDecimal = 0; // media type으로 구분된 모든 Billing Detail의 Actual Cost + Agency Commission 합계
                    Decimal totalMediaAgencyCreditNoteTaxDecimal = 0; // media type으로 구분된 Tax 적용하는 모든 Billing Detail의 Actual Cost + Agency Commission 합계
                    // Decimal totalMediaAgencyDecimal = 0;
                    Decimal VATCostDecimal = 0; // media type으로 구분된 전체 총액의 VAT 금액
                    Decimal grandTotalDecimal = 0; // media type으로 구분된 전체 총액 + VAT 금액
                    Decimal totalCreditNoteDecimal = 0; // media type으로 구분된 Credit Note의 합계
                    Decimal totalCreditNoteTaxDecimal = 0; // media type으로 구분된 Tax 적용하는 Credit Note의 합계
                    Decimal mediaCostTax = 0;
                    Decimal agencyCommTax = 0;
                    Decimal mediaCostCreditNoteTax = 0;
                    Decimal agencyCommCreditNoteTax = 0;                
                    List<newBillingDetailWrapper> nbdwList = new List<newBillingDetailWrapper>();
                    for (String lineNumber : lineNumberMap.keySet()) {
                        List<BillingDetail__c> bdList = lineNumberMap.get(lineNumber);                    
                        Decimal totalMediaCost = 0;
                        Decimal totalMediaCostTax = 0;
                        Decimal totalMediaCostCreditNoteTax = 0;
                        Decimal acCommission = 0;
                        Decimal acCommissionTax = 0;
                        Decimal acCommissionCreditNoteTax = 0;
                        Decimal agencyCommissionForActual = 0;
                        Decimal totalMediaCostExceptCreditNote = 0;
                        Decimal agencyCommissionForActualExceptCreditNote = 0;
                        newBillingDetailWrapper nbdw = new newBillingDetailWrapper();
                        nbdw.lineNumber = lineNumber;
                        nbdw.Category = lineNumber;
                        String remarkLine;
                        Set<String> remarkList = new Set<String>();
                        
                        // Line Number에 따라 구분(Billing / Billing Detail)
                        for(BillingDetail__c bd : bdList) {                    
                            System.debug(' - totalMediaCost : ' + totalMediaCost);
                            System.debug(' - bd.ActualCost__c : ' + bd.ActualCost__c);
                            String taxStrs = bill.BillingClient__r.Tax__c == null ? '0' : bill.BillingClient__r.Tax__c;
                            if(bd.MediaPlan__r.MediaSubtype__c == 'Penalty' || bd.MediaPlan__r.MediaSubtype__c == 'Media Incentive'){
                                taxStrs = '0';
                            }
                            Decimal taxstr = Decimal.valueOf(taxStrs);
                            if(!Test.isRunningTest()){
                                if(selectedFields.contains('InvoiceDescription__c')){
                                    remarkList.add(bd.InvoiceDescription__c);
                                }
                            }
                            
                            // Default PDF 분기별 금액 담기                            
                            if(invoiceType == 'G_GC_T_AC_T'){
                                totalMediaCost += bd.Credit_Note__c ? 0 : bd.ActualCost__c;
                                agencyCommissionForActual += bd.Credit_Note__c ? 0 : bd.AgencyCommissionForActual__c;
                            }else if(invoiceType == 'G_AC_O_T'){
                                agencyCommissionForActual += bd.Credit_Note__c ? 0 : bd.AgencyCommissionForActual__c;
                            }else if(invoiceType == 'G_GC_O_T'){
                                totalMediaCost += bd.Credit_Note__c ? 0 : bd.ActualCost__c;
                            }else if(invoiceType == 'G_CN_O_T'){
                                totalMediaCost += bd.ActualCost__c;
                                agencyCommissionForActual += bd.AgencyCommissionForActual__c;
                            }
        
                            acCommission = bd.MediaPlanDetail__r.MediaPlan__r.AC__c != null ? bd.MediaPlanDetail__r.MediaPlan__r.AC__c : 0;
        
                            if (bd.Credit_Note__c ){
                                // Default PDF 분기별 금액 담기
                                if(invoiceType == 'G_GC_T_AC_T' || invoiceType == 'G_CN_O_T'){
                                    totalCreditNoteDecimal += bd.ActualCost__c;
                                    totalCreditNoteDecimal += bd.AgencyCommissionForActual__c;    
                                }else if(invoiceType == 'G_AC_O_T'){
                                    totalCreditNoteDecimal += bd.AgencyCommissionForActual__c;
                                }else if(invoiceType == 'G_GC_O_T'){
                                    totalCreditNoteDecimal += bd.ActualCost__c;    
                                }
                                
                                if (bd.Credit_Note_Tax__c){
                                    // Default PDF 분기별 금액 담기
                                    if(invoiceType == 'G_GC_T_AC_T' || invoiceType == 'G_CN_O_T'){
                                        totalCreditNoteTaxDecimal += bd.ActualCost__c;
                                        totalMediaCostCreditNoteTax += (bd.ActualCost__c * (taxstr/100)).setScale(0, RoundingMode.HALF_UP);
                                        totalCreditNoteTaxDecimal += bd.AgencyCommissionForActual__c;
                                        acCommissionCreditNoteTax += (bd.AgencyCommissionForActual__c * (taxstr/100)).setScale(0, RoundingMode.HALF_UP);
                                    }else if(invoiceType == 'G_AC_O_T'){
                                        totalCreditNoteTaxDecimal += bd.AgencyCommissionForActual__c;
                                        acCommissionCreditNoteTax += (bd.AgencyCommissionForActual__c * (taxstr/100)).setScale(0, RoundingMode.HALF_UP);
                                    }else if(invoiceType == 'G_GC_O_T'){
                                        totalCreditNoteTaxDecimal += bd.ActualCost__c;
                                        totalMediaCostCreditNoteTax += (bd.ActualCost__c * (taxstr/100)).setScale(0, RoundingMode.HALF_UP);
                                    }
                                    
                                }
                            }else{
                                // Default PDF 분기별 금액 담기
                                if(invoiceType == 'G_GC_T_AC_T' || invoiceType == 'G_CN_O_T'){
                                    totalMediaCostTax += (bd.ActualCost__c * (taxstr/100)).setScale(0, RoundingMode.HALF_UP);
                                    acCommissionTax += (bd.AgencyCommissionForActual__c * (taxstr/100)).setScale(0, RoundingMode.HALF_UP);  
                                }else if(invoiceType == 'G_AC_O_T'){
                                    acCommissionTax += (bd.AgencyCommissionForActual__c * (taxstr/100)).setScale(0, RoundingMode.HALF_UP);
                                }else if(invoiceType == 'G_GC_O_T'){
                                    totalMediaCostTax += (bd.ActualCost__c * (taxstr/100)).setScale(0, RoundingMode.HALF_UP);
                                }
                                
                            }
                        }
                        Decimal totalCost = totalMediaCost + agencyCommissionForActual;
                        String newTotalCTC = String.format(totalCost.format(), args);
                        String newTotalMediaCost = String.format(totalMediaCost.format(), args);
                        String newTotalAgencyComm = String.format(agencyCommissionForActual.format(), args);
                        String fixRemark = '';
                        if(!Test.isRunningTest()){
                            System.debug('remarkList ::: ' + remarkList.size());
                            if(remarkList.size() > 0){
                                for(String remark : remarkList){
                                    if(remark != '' && remark != null){
                                        fixRemark += remark + ', ';
                                    }
                                }
                            }
                            System.debug('fixRemark ::: ' + fixRemark);
                            fixRemark = fixRemark.removeEnd(', ');
                        }
                        nbdw.Remarks = fixRemark != null ? fixRemark : '';
                        nbdw.TotalCTC = newTotalCTC;
                        nbdw.TotalAgencyComm = newTotalAgencyComm;
                        nbdw.TotalMediaCost = newTotalMediaCost;
                        
    
                        System.debug('nbdw ::: ' + nbdw);
                        if(bill.ForCurrency__c) {
                            Decimal totalMediaCost_Foreign = totalMediaCost * exchangeRate;
                            Decimal acComTotal_Foreign = agencyCommissionForActual * exchangeRate;
                            Decimal totalCost_Foreign = totalCost * exchangeRate;
        
                            totalMediaCost_Foreign = totalMediaCost_Foreign.setScale(2, RoundingMode.HALF_UP);
                            acComTotal_Foreign = acComTotal_Foreign.setScale(2, RoundingMode.HALF_UP);
                            totalCost_Foreign = totalCost_Foreign.setScale(2, RoundingMode.HALF_UP);
                            String newTotalMediaCost_Foreign = String.format(totalMediaCost_Foreign.format(), args);
                            String newTotalAgencyComm_Foreign = String.format(acComTotal_Foreign.format(), args);
                            String newTotalCTC_Foreign = String.format(totalCost_Foreign.format(), args);
                            nbdw.TotalCTC_Foreign = newTotalCTC_Foreign;
                            nbdw.TotalMediaCost_Foreign = newTotalMediaCost_Foreign;
                            nbdw.TotalAgencyComm_Foreign = newTotalAgencyComm_Foreign;
                        }
                        nbdwList.add(nbdw);
                        totalMediaCostDecimal += totalMediaCost;
                        mediaCostTax += totalMediaCostTax;
                        mediaCostCreditNoteTax += totalMediaCostCreditNoteTax;
                        totalAgencyCommDecimal += agencyCommissionForActual;
                        agencyCommTax += acCommissionTax;
                        agencyCommCreditNoteTax += acCommissionCreditNoteTax;
                    }
                    String TotalMediaCost = String.format(totalMediaCostDecimal.format(), args); // media type으로 구분된 모든 Billing Detail의 Actual Cost 합계
                    String TotalAgencyComm = String.format(totalAgencyCommDecimal.format(), args); // media type으로 구분된 모든 Billing Detail의 Agency Commission 합계
                    
                    totalMediaAgencyCreditNoteDecimal = totalMediaCostDecimal + totalAgencyCommDecimal;
                    totalMediaAgencyCommDecimal = totalMediaAgencyCreditNoteDecimal + totalCreditNoteDecimal;
                    system.debug('totalMediaCostDecimal : ' + totalMediaCostDecimal);
                    system.debug('totalAgencyCommDecimal : ' + totalAgencyCommDecimal);
                    system.debug('totalMediaAgencyCreditNoteDecimal : ' + totalMediaAgencyCreditNoteDecimal);
                    system.debug('totalMediaAgencyCommDecimal : ' + totalMediaAgencyCommDecimal);
                    system.debug('totalCreditNoteDecimal : ' + totalCreditNoteDecimal);
                    system.debug('totalCreditNoteTaxDecimal : ' + totalCreditNoteTaxDecimal);
                    totalMediaAgencyCreditNoteTaxDecimal = totalMediaAgencyCommDecimal + totalCreditNoteTaxDecimal;
                    Decimal renewalTax = mediaCostTax + agencyCommTax + mediaCostCreditNoteTax + agencyCommCreditNoteTax;
                    String totalMediaAgency = String.format((totalMediaAgencyCommDecimal.format()), args);
                    
                    String totalMediaAgencyCreditNoteTax = String.format((totalMediaAgencyCreditNoteTaxDecimal.format()), args);
                    String totalMediaAgencyCreditNote = String.format(totalMediaAgencyCreditNoteDecimal.format(), args);
        
                    String taxString = bill.BillingClient__r.Tax__c == null ? '0' : bill.BillingClient__r.Tax__c;
                    Decimal tax = Decimal.valueOf(taxString);
                    String VAT = taxString;
        
                    String totalCreditNote = String.format(totalCreditNoteDecimal.format(), args);
                    VATCostDecimal = renewalTax;
                    
                    VATCostDecimal = VATCostDecimal.setScale(0,RoundingMode.FLOOR);
                    if(bill.Total_Tax__c != null){
                        VATCostDecimal = bill.Total_Tax__c;
                    }
                    String VATCost = String.format(VATCostDecimal.format(), args);
                    if(invoiceType == 'G_CN_O_T'){
                        grandTotalDecimal = totalMediaAgencyCreditNoteDecimal + VATCostDecimal;
                    }else{
                        grandTotalDecimal = totalMediaAgencyCommDecimal + VATCostDecimal;
                    }
                    String GrandTotal = String.format(grandTotalDecimal.format(), args);
                    Decimal GrandTotal_Fee = 0;
                    if(invoiceType == 'G_CN_O_T'){
                        GrandTotal_Fee = totalMediaAgencyCreditNoteDecimal + feeTotal;
                    }else{
                        GrandTotal_Fee = totalMediaAgencyCommDecimal + feeTotal;
                    }
                    String Fee_GrandTotal = String.format(GrandTotal_Fee.format(), args);
                    GrandTotal_FeeCost = Fee_GrandTotal;
                    invoiceTemplateWrapper itwWrapper = new invoiceTemplateWrapper();
                    if(bill.ForCurrency__c) {
                        // 2024-10-14 장시우 부국장 요청 Fee Table에 있는 Grand Total 합쳐진 row 하나 더 만들어달라.
                        Decimal GrandTotal_Fee_Foreign = GrandTotal_Fee * exchangeRate;
                        GrandTotal_Fee_Foreign = GrandTotal_Fee_Foreign.setScale(2,RoundingMode.HALF_UP);
                        String Fee_GrandTotal_Foreign = String.format(GrandTotal_Fee_Foreign.format(), args);
                        GrandTotal_FeeCost_Foreign = Fee_GrandTotal_Foreign;

                        Decimal TotalMediaCostDecimal_Foreign = totalMediaCostDecimal * exchangeRate;
                        Decimal TotalAgencyCommDecimal_Foreign = totalAgencyCommDecimal * exchangeRate;
                        Decimal totalMediaAgencyCost_Foreign = totalMediaAgencyCreditNoteDecimal * exchangeRate;
                        Decimal VATCostDecimal_Foreign = VATCostDecimal * exchangeRate;
                        Decimal GrandTotalDecimal_Foreign = grandTotalDecimal * exchangeRate;
                        Decimal totalCreditNoteDecimal_Foreign = totalCreditNoteDecimal * exchangeRate;
                        Decimal totalMediaAgencyCreditNoteDecimal_Foreign = totalMediaAgencyCreditNoteDecimal * exchangeRate;
                        Decimal totalMediaAgencyCreditNoteTaxDecimal_Foreign = totalMediaAgencyCreditNoteTaxDecimal * exchangeRate;
        
                        TotalMediaCostDecimal_Foreign = TotalMediaCostDecimal_Foreign.setScale(2, RoundingMode.HALF_UP);
                        TotalAgencyCommDecimal_Foreign = TotalAgencyCommDecimal_Foreign.setScale(2, RoundingMode.HALF_UP);
                        totalMediaAgencyCost_Foreign = totalMediaAgencyCost_Foreign.setScale(2, RoundingMode.HALF_UP);
                        VATCostDecimal_Foreign = VATCostDecimal_Foreign.setScale(2, RoundingMode.HALF_UP);
                        GrandTotalDecimal_Foreign = GrandTotalDecimal_Foreign.setScale(2, RoundingMode.HALF_UP);
                        totalCreditNoteDecimal_Foreign = totalCreditNoteDecimal_Foreign.setScale(2, RoundingMode.HALF_UP);
                        totalMediaAgencyCreditNoteDecimal_Foreign = totalMediaAgencyCreditNoteDecimal_Foreign.setScale(2, RoundingMode.HALF_UP);
                        totalMediaAgencyCreditNoteTaxDecimal_Foreign = totalMediaAgencyCreditNoteTaxDecimal_Foreign.setScale(2, RoundingMode.HALF_UP);
        
                        String totalMediaCost_Foreign = String.format(TotalMediaCostDecimal_Foreign.format(), args);
                        String TotalAgencyComm_Foreign = String.format(TotalAgencyCommDecimal_Foreign.format(), args);
                        String TotalMediaAgency_Foreign = String.format(totalMediaAgencyCost_Foreign.format(), args);
                        String VATCost_Foreign = String.format(VATCostDecimal_Foreign.format(), args);
                        String GrandTotal_Foreign = String.format(GrandTotalDecimal_Foreign.format(), args);
                        String totalCreditNote_Foreign = String.format(totalCreditNoteDecimal_Foreign.format(), args);
                        String totalMediaAgencyCreditNote_Foreign = String.format(totalMediaAgencyCreditNoteDecimal_Foreign.format(), args);
                        String totalMediaAgencyCreditNoteTax_Foreign = String.format(totalMediaAgencyCreditNoteTaxDecimal_Foreign.format(), args);
        
                        itwWrapper = new invoiceTemplateWrapper(nbdwList, totalMediaCost, TotalAgencyComm, totalMediaAgency, VAT, VATCost, GrandTotal,
                                                                totalMediaCost_Foreign, TotalAgencyComm_Foreign, TotalMediaAgency_Foreign, VATCost_Foreign,
                                                                GrandTotal_Foreign,totalMediaAgencyCreditNote, totalMediaAgencyCreditNote_Foreign,
                                                                totalCreditNote, totalCreditNote_Foreign, 
                                                                totalMediaAgencyCreditNoteTax, totalMediaAgencyCreditNoteTax_Foreign , Fee_GrandTotal, Fee_GrandTotal_Foreign);
                    } else {
                        itwWrapper = new invoiceTemplateWrapper(nbdwList, totalMediaCost, TotalAgencyComm, totalMediaAgency, VAT, VATCost, GrandTotal,
                        totalMediaAgencyCreditNote, totalCreditNote, totalMediaAgencyCreditNoteTax, Fee_GrandTotal);
                    }
                    itwWrapperList.add(itwWrapper);
                    System.debug('itwWrapper ::: ' + itwWrapper.nbdwList);
                    System.debug('itwWrapperList ::: ' + itwWrapperList);
                }
            }
            bdDetailSize = itwWrapperList.size();
            System.debug('itwWrapperList.size() :: ' + itwWrapperList.size());
        
    }




    @auraEnabled
    public static SelectWrapper getInit(String recordId){
        String urlInstance=String.valueof(System.URL.getSalesforceBaseURL().gethost());
        String domain;
        if(urlInstance.contains('my') || urlInstance.contains('salesforce')) {
            if(urlInstance.contains('my')) {
                domain = urlInstance.replace('my', 'lightning');
            } else {
                domain = urlInstance;
            }
            if(domain.contains('salesforce')) {
                domain = domain.replace('salesforce', 'force');
            }
        }

        // 2023-10-05
        Billing__c recordBilling = [SELECT Campaign__r.RecordType.Name, Status__c, BillingClient__c, SelectedFields__c, feeSelectedFields__c FROM Billing__c WHERE Id = :recordId];
        SelectWrapper sw = new SelectWrapper(domain, recordBilling.Status__c, recordBilling.Campaign__r.RecordType.Name);

        if(recordBilling.Status__c == 'Actualized') {
            List<Client__c> clList = [SELECT Id, BillingSelectedFields__c, FeeBillingSelectedFields__c FROM Client__c WHERE Id =:recordBilling.BillingClient__c];
            String selectedValue = '';
            if(recordBilling.Campaign__r.RecordType.Name.contains('Fee')) {
                if(clList.size() > 0 && clList[0].FeeBillingSelectedFields__c != null){
                    selectedValue = clList[0].FeeBillingSelectedFields__c;
                }else{
                    selectedValue = recordBilling.feeSelectedFields__c;
                }
                if(selectedValue != recordBilling.feeSelectedFields__c) {
                    recordBilling.feeSelectedFields__c = selectedValue;
                    update recordBilling;
                }
            } else {
                if(clList.size() > 0 && clList[0].BillingSelectedFields__c != null){
                    selectedValue = clList[0].BillingSelectedFields__c;
                }else{
                    selectedValue = recordBilling.SelectedFields__c;
                }
                if(selectedValue != recordBilling.SelectedFields__c) {
                    recordBilling.SelectedFields__c = selectedValue;
                    update recordBilling;
                }
            }

        }


        return sw;
    }

    @AuraEnabled
    public static void updateSelectedFields(String selectedField, String recordId){
        try {
            Billing__c recordBilling = [SELECT Campaign__r.RecordType.Name, Status__c, BillingClient__c, SelectedFields__c ,feeSelectedFields__c  FROM Billing__c WHERE Id = :recordId];


            selectedField = selectedField.removeEnd(',');
            Client__c clt = [SELECT Id, BillingSelectedFields__c, FeeBillingSelectedFields__c FROM Client__c WHERE Id = :recordBilling.BillingClient__c ];
            if(recordBilling.Campaign__r.RecordType.Name.contains('Fee')) {
                clt.FeeBillingSelectedFields__c = selectedField;
                recordBilling.feeSelectedFields__c = selectedField;
            } else {
                clt.BillingSelectedFields__c = selectedField;
                recordBilling.SelectedFields__c = selectedField;
            }
            update clt;
            update recordBilling;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static void updateSelectedContacts(String selectedContacts, String recordId){
        try {
            Billing__c recordBilling = [SELECT Id, Name, selectedClientContact__c, BillingClient__c FROM Billing__c WHERE Id = :recordId];
            selectedContacts = selectedContacts.removeEnd(',');

            if (recordBilling != null) {
                recordBilling.selectedClientContact__c = selectedContacts;
            }

            update recordBilling;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static Billing__c getSettingData(String recordId){
        
        Billing__c bill = [SELECT Id, Name, PageLayout__c, Total_Layout__c, Show_Subtotal__c, Show_CreditNote__c, ForCurrency__c, IsLanguage__c, Total_Row__c, SelectedBankOption__c, SelectedVendorBank__c FROM Billing__c WHERE Id =:recordId];
        return bill;
    }

    @AuraEnabled
    public static List<DataWrapper> getVendorBankList(String recordId){
        List<DataWrapper> vendorBankList = new List<DataWrapper>();
        
        List<BillingDetail__c> billingDetailList = [
            SELECT MediaPlanDetail__r.Vendor__c, MediaPlanDetail__r.Vendor__r.Name, MediaPlanDetail__r.Vendor__r.BankInfo__c
            FROM BillingDetail__c
            WHERE Billing__c = :recordId AND MediaPlanDetail__r.Vendor__r.BankInfo__c != null
        ];

        Set<Id> vendorIdSet = new Set<Id>();
        for(BillingDetail__c billingDetail : billingDetailList){

            if(!vendorIdSet.contains(billingDetail.MediaPlanDetail__r.Vendor__c)){
                vendorIdSet.add(billingDetail.MediaPlanDetail__r.Vendor__c);

                vendorBankList.add(new DataWrapper(
                    '[' + billingDetail.MediaPlanDetail__r.Vendor__r.Name + '] ' + billingDetail.MediaPlanDetail__r.Vendor__r.BankInfo__c, 
                    billingDetail.MediaPlanDetail__r.Vendor__c));
            }
        }

        return vendorBankList;
    }


    @AuraEnabled
    public static List<DataWrapper> getAgencyOptions(String recordId){
        List<DataWrapper> agencyList = new List<DataWrapper>{new DataWrapper('GroupM', 'GroupM')};
        SObjectField picklistUsingGlobal = SObjectType.Billing__c.fields.PDF_Logo__c.getSObjectField();
        List<PicklistEntry> entries = picklistUsingGlobal.getDescribe().getPicklistValues();
        for(Schema.PicklistEntry entry : entries){
            DataWrapper aw = new DataWrapper(entry.getLabel(), entry.getValue());
            agencyList.add(aw);
        }
        // DataWrapper aw = new DataWrapper('LATELIER', 'LATELIER');
        // agencyList.add(aw);
        return agencyList;
    }


    @auraEnabled
    public static Map<String, List<DataWrapper>> getContactOptionByRec(String recordId) {
        system.debug('recordId : ' + recordId);
        List<Billing__c> bills = [SELECT Id, selectedClientContact__c, BillingClient__c FROM Billing__c WHERE Id = :recordId];
        List<String> contactIdList = new List<String>();
        Set<Id> billingClientIds = new Set<Id>();
        Set<Id> clientProductIds = new Set<Id>();

        if (!bills.isEmpty()) {
            billingClientIds.add(bills[0].BillingClient__c);
            if (bills[0].selectedClientContact__c != null && bills[0].selectedClientContact__c != '') {
                contactIdList = bills[0].selectedClientContact__c.split(',');
            }

            List<Product__c> productInfo = [SELECT Id, Name FROM Product__c WHERE Client__c IN :billingClientIds];
            if (!productInfo.isEmpty()) {
                for (Product__c prd : productInfo) {
                    clientProductIds.add(prd.Id);
                }
            }
        }

        System.debug('contactIdList:::' + contactIdList);
        System.debug('clientProductIds:::' + clientProductIds);

        List<Contact> clientContacts = [SELECT Id, Name, Email FROM Contact WHERE Client__c IN :billingClientIds OR Product__c IN :clientProductIds];
        List<DataWrapper> ableContacts = new List<DataWrapper>();
        List<DataWrapper> selectedContacts = new List<DataWrapper>();
        Map<Id, DataWrapper> contactMap = new Map<Id, DataWrapper>();

        Set<String> emailSet = new Set<String>();
        if (clientContacts != null && clientContacts.size() > 0) {
            for (Contact con : clientContacts) {
                if (con.Email != null && !emailSet.contains(con.Email)) {
                    DataWrapper able = new DataWrapper(con.Name, con.Id);
                    ableContacts.add(able);
                    contactMap.put(con.Id, able);
                    emailSet.add(con.Email); // Add email to the set
                }
            }

            for (String selectedId : contactIdList) {
                if (contactMap.containsKey(selectedId)) {
                    selectedContacts.add(contactMap.get(selectedId));
                }
            }
        }

        System.debug('ableContacts::' + ableContacts);
        System.debug('selectedContacts::' + selectedContacts);

        Map<String, List<DataWrapper>> dualListMap = new Map<String, List<DataWrapper>>();
        dualListMap.put('ableOption', ableContacts);
        dualListMap.put('selected', selectedContacts);
        return dualListMap;
    }


    @auraEnabled
    public static Map<String, List<DataWrapper>> getFieldsOptionByRec(String recordId){
        system.debug('recordId : ' + recordId);
        List<Billing__c> bills = [SELECT Id, SelectedFields__c, feeSelectedFields__c, Campaign__r.RecordType.name FROM Billing__c WHERE Id = :recordId];
        system.debug(bills.size());
        String sFields;

        if(bills != null) {
            if(bills[0].Campaign__r.RecordType.name == 'Campaign'){
                sFields = bills[0].SelectedFields__c;
            } else {
                sFields = bills[0].feeSelectedFields__c;
            }

        }
        system.debug(sFields);
        List<DataWrapper> ablefields = new List<DataWrapper>();
        List<DataWrapper> selectedfields = new List<DataWrapper>();
        Map<String, List<DataWrapper>> dualListMap = new Map<String, List<DataWrapper>>();
        List<Schema.FieldSetMember> fsmList = new List<Schema.FieldSetMember>();
        if(bills[0].Campaign__r.RecordType.name == 'Campaign'){
            fsmList = getFieldSetMembers('BillingDetail__c', 'SelectOpions');
        }else{
            fsmList = getFieldSetMembers('BillingDetail__c', 'feeSelectOptions');
        }
        if(fsmList != null && fsmList.size() > 0) {
            for(Schema.FieldSetMember fsm : fsmList){
                DataWrapper aw = new DataWrapper(fsm.getLabel(), fsm.getFieldPath());
                ablefields.add(aw);
               /* if(sFields == null) {
                    ablefields.add(aw);
                } else {
                    if(sFields.contains(fsm.getFieldPath())) {
                        system.debug(fsm.getFieldPath());
                        selectedfields.add(aw);
                        ablefields.add(aw);
                    } else {
                        ablefields.add(aw);
                    }
                }*/
            }
            List<String> fieldList = sFields.split(',');
            for(String field : fieldList) {
                for(Schema.FieldSetMember fsm : fsmList){
                    if(fsm.getFieldPath() == field) {
                          DataWrapper aw = new DataWrapper(fsm.getLabel(), fsm.getFieldPath());
                         selectedfields.add(aw);
                    }
	            }
            }

        }
        dualListMap.put('ableOption', ablefields);
        dualListMap.put('selected', selectedfields);
        return dualListMap;
    }

    private static List<Schema.FieldSetMember> getFieldSetMembers(String objectTypeName, String fieldSetName) {

        DescribeSObjectResult[] describes = Schema.describeSObjects(new String[] {
            objectTypeName
                });

        if (describes != null && describes.size() > 0) {
            System.debug(describes[0].fieldSets);
            System.debug(describes[0].fieldSets.getMap());
            Schema.FieldSet fs = describes[0].fieldSets.getMap().get(fieldSetName);
            if(fs != null){
                System.debug('getFieldSetMembers-fs: '+fs);
                return fs.getFields();
            }else{
                return null;
            }
        } else {
            return null;
        }
    }

    @AuraEnabled
    public static Boolean isLVMHCheck(String billingId){
        Billing__c obj = [SELECT Campaign__r.Client__r.Is_LVMH__c
                            FROM Billing__c
                            WHERE Id = :billingId];
        if (obj.Campaign__r.Client__r.Is_LVMH__c){
            return true;
        }
        return false;
    }

    @AuraEnabled
    public static List<Product__c> fetchLVMHProductOptions(){
        List<Product__c> productList =
            [SELECT id, Name, ProductCode__c, ProductGroup__c, Company_Kor__c, Company_Eng__c, Address__c
            FROM Product__c
            WHERE Is_LVMH__c = true AND Invalid__c = false];
       return productList;
    }

    @AuraEnabled
    public static void updateToLVMH(String recordId, String company, String product, String address){
        Billing__c bi = [SELECT Id, InvoiceClientName__c, InvoiceProduct__c, InvoiceAddress__c
                            FROM Billing__c
                            WHERE Id =:recordId];
        bi.InvoiceClientName__c = company;
        bi.InvoiceProduct__c = product;
        bi.InvoiceAddress__c = address;
        update bi;
    }

    @AuraEnabled
    public static void updateInvoiceType(String recordId, String invoiceType){
        System.debug('recordId ::: ' + recordId);
        System.debug('invoiceType ::: ' + invoiceType);
        Billing__c bill = [SELECT Id, IsPDFType__c, Status__c FROM Billing__c WHERE Id =: recordId];
        if (Approval.isLocked(bill)) {
            UpdateStatusWithoutSharingClass.unlockRecords(new List<Billing__c>{bill}, 'Billing__c');
        }
        bill.IsPDFType__c = invoiceType;
        update bill;
        Approval.LockResult rLock;
        if(Approval.isLocked(bill)){
            rLock = Approval.Lock(bill);
        }
    }




    public class DataWrapper {
        @AuraEnabled
        public String label {get;set;}
        @AuraEnabled
        public String value {get;set;}

        public DataWrapper(String label, String value) {
            this.label = label;
            this.value = value;
        }
    }

    // 2023-10-05
    public class SelectWrapper {
        @AuraEnabled
        public String url {get;set;}
        @AuraEnabled
        public String Status {get;set;}
        @AuraEnabled
        public String BillingRecordTypeName {get;set;}

        public SelectWrapper(String url, String Status, String BillingRecordTypeName) {
            this.url = url;
            this.Status = Status;
            this.BillingRecordTypeName = BillingRecordTypeName;
        }
    }

    public class newBillingDetailWrapper{
        @AuraEnabled
        public String lineNumber {get;set;}
        @AuraEnabled
        public String TotalMediaCost {get;set;}
        @AuraEnabled
        public String TotalAgencyComm {get;set;}
        // @AuraEnabled
        // public String TotalMediaAgency {get;set;}
        @AuraEnabled
        public String TotalCTC {get;set;}
        @AuraEnabled
        public String Category {get;set;}
        @AuraEnabled
        public String TotalMediaCost_Foreign {get;set;}
        @AuraEnabled
        public String TotalAgencyComm_Foreign {get;set;}
        // @AuraEnabled
        // public String TotalMediaAgency_Foreign {get;set;}
        @AuraEnabled
        public String TotalCTC_Foreign {get;set;}
        @AuraEnabled
        public String Remarks {get;set;}
    }


    public class invoiceTemplateWrapper {
        @AuraEnabled
        public List<billingDetailWrapper> bdwList {get;set;}
        @AuraEnabled
        public String TotalMediaCost {get;set;}
        @AuraEnabled
        public String TotalAgencyComm {get;set;}
        @AuraEnabled
        public String TotalMediaAgency {get;set;}
        @AuraEnabled
        public String VAT {get;set;}
        @AuraEnabled
        public String VATCost {get;set;}
        @AuraEnabled
        public String GrandTotal {get;set;}
        @AuraEnabled
        public String TotalMediaCost_Foreign {get;set;}
        @AuraEnabled
        public String TotalAgencyComm_Foreign {get;set;}
        @AuraEnabled
        public String TotalMediaCostExceptCreditNote_Foreign {get;set;}
        @AuraEnabled
        public String TotalAgencyCommExceptCreditNote_Foreign {get;set;}
        @AuraEnabled
        public String TotalMediaAgency_Foreign {get;set;}
        @AuraEnabled
        public String VATCost_Foreign {get;set;}
        @AuraEnabled
        public String GrandTotal_Foreign {get;set;}
        @AuraEnabled
        public String TotalMediaAgencyCreditNote {get;set;}
        @AuraEnabled
        public String TotalMediaAgencyCreditNote_Foreign {get;set;}
        @AuraEnabled
        public String TotalCreditNote {get;set;}
        @AuraEnabled
        public String TotalCreditNote_Foreign {get;set;}
        @AuraEnabled
        public String TotalMediaAgencyCreditNoteTax {get;set;}
        @AuraEnabled
        public String TotalMediaAgencyCreditNoteTax_Foreign {get;set;}
        @auraEnabled
        public List<newBillingDetailWrapper> nbdwList {get;set;}
        @AuraEnabled
        public String Fee_GrandTotal {get;set;}
        @AuraEnabled
        public String Fee_GrandTotal_Foreign {get;set;}

        public invoiceTemplateWrapper(){}
        public invoiceTemplateWrapper(List<billingDetailWrapper> bdwList, String totalMediaCost, String totalAgencyComm, String totalMediaAgency,
                                        String VAT, String VATCost, String grandTotal, String totalMediaAgencyCreditNote, String totalCreditNote,
                                        String totalMediaAgencyCreditNoteTax, String Fee_GrandTotal) {
            this.bdwList = bdwList;
            this.TotalMediaCost = totalMediaCost;
            this.TotalAgencyComm = totalAgencyComm;
            this.TotalMediaAgency = totalMediaAgency;
            this.VAT = VAT;
            this.VATCost = VATCost;
            this.GrandTotal = grandTotal;
            this.TotalMediaAgencyCreditNote = totalMediaAgencyCreditNote;
            this.TotalCreditNote = totalCreditNote;
            this.TotalMediaAgencyCreditNoteTax = totalMediaAgencyCreditNoteTax;
            this.Fee_GrandTotal = Fee_GrandTotal;            
        }
        public invoiceTemplateWrapper(List<newBillingDetailWrapper> nbdwList, String totalMediaCost, String totalAgencyComm, String totalMediaAgency,
                                        String VAT, String VATCost, String grandTotal, String totalMediaAgencyCreditNote, String totalCreditNote,
                                        String totalMediaAgencyCreditNoteTax, String Fee_GrandTotal) {
            this.nbdwList = nbdwList;
            this.TotalMediaCost = totalMediaCost;
            this.TotalAgencyComm = totalAgencyComm;
            this.TotalMediaAgency = totalMediaAgency;
            this.VAT = VAT;
            this.VATCost = VATCost;
            this.GrandTotal = grandTotal;
            this.TotalMediaAgencyCreditNote = totalMediaAgencyCreditNote;
            this.TotalCreditNote = totalCreditNote;
            this.TotalMediaAgencyCreditNoteTax = totalMediaAgencyCreditNoteTax;
            this.Fee_GrandTotal = Fee_GrandTotal;            
        }
        public invoiceTemplateWrapper(String totalMediaCost, String totalAgencyComm, String totalMediaAgency,
                                        String VAT, String VATCost, String grandTotal, String totalMediaAgencyCreditNote, String totalCreditNote,
                                        String totalMediaAgencyCreditNoteTax, String Fee_GrandTotal) {
            
            this.TotalMediaCost = totalMediaCost;
            this.TotalAgencyComm = totalAgencyComm;
            this.TotalMediaAgency = totalMediaAgency;
            this.VAT = VAT;
            this.VATCost = VATCost;
            this.GrandTotal = grandTotal;
            this.TotalMediaAgencyCreditNote = totalMediaAgencyCreditNote;
            this.TotalCreditNote = totalCreditNote;
            this.TotalMediaAgencyCreditNoteTax = totalMediaAgencyCreditNoteTax;
            this.Fee_GrandTotal = Fee_GrandTotal;            
        }
        public invoiceTemplateWrapper(List<billingDetailWrapper> bdwList, String totalMediaCost, String totalAgencyComm, String totalMediaAgency,
                                    String VAT, String VATCost, String grandTotal, String totalMediaCost_Foreign, String totalAgencyComm_Foreign,                                      
                                    String totalMediaAgency_Foreign, String VATCost_Foreign, String grandTotal_Foreign, 
                                    String totalMediaAgencyCreditNote, String totalMediaAgencyCreditNote_Foreign, String totalCreditNote, 
                                    String totalCreditNote_Foreign, String totalMediaAgencyCreditNoteTax, String totalMediaAgencyCreditNoteTax_Foreign,
                                    String TotalMediaCostExceptCreditNote_Foreign, String TotalAgencyCommExceptCreditNote_Foreign, 
                                    String Fee_GrandTotal, String Fee_GrandTotal_Foreign){
            this.bdwList = bdwList;
            this.TotalMediaCost = totalMediaCost;
            this.TotalAgencyComm = totalAgencyComm;
            this.TotalMediaAgency = totalMediaAgency;
            this.VAT = VAT;
            this.VATCost = VATCost;
            this.GrandTotal = grandTotal;
            this.TotalMediaCost_Foreign = totalMediaCost_Foreign;
            this.TotalAgencyComm_Foreign = totalAgencyComm_Foreign;
            this.TotalMediaAgency_Foreign = totalMediaAgency_Foreign;
            this.VATCost_Foreign = VATCost_Foreign;
            this.GrandTotal_Foreign = grandTotal_Foreign;
            this.TotalMediaAgencyCreditNote = totalMediaAgencyCreditNote;
            this.TotalMediaAgencyCreditNote_Foreign = totalMediaAgencyCreditNote_Foreign;
            this.TotalCreditNote = totalCreditNote;
            this.TotalCreditNote_Foreign = totalCreditNote_Foreign;
            this.TotalMediaAgencyCreditNoteTax = totalMediaAgencyCreditNoteTax;
            this.TotalMediaAgencyCreditNoteTax_Foreign = totalMediaAgencyCreditNoteTax_Foreign;
            this.TotalMediaCostExceptCreditNote_Foreign = TotalMediaCostExceptCreditNote_Foreign;
            this.TotalAgencyCommExceptCreditNote_Foreign = TotalAgencyCommExceptCreditNote_Foreign;
            this.Fee_GrandTotal = Fee_GrandTotal;
            this.Fee_GrandTotal_Foreign = Fee_GrandTotal_Foreign;
            
        }
        public invoiceTemplateWrapper(List<billingDetailWrapper> bdwList, String totalMediaCost, String totalAgencyComm, String totalMediaAgency,
                                    String VAT, String VATCost, String grandTotal, String totalMediaCost_Foreign, String totalAgencyComm_Foreign,                                      
                                    String totalMediaAgency_Foreign, String VATCost_Foreign, String grandTotal_Foreign, 
                                    String totalMediaAgencyCreditNote, String totalMediaAgencyCreditNote_Foreign, String totalCreditNote, 
                                    String totalCreditNote_Foreign, String totalMediaAgencyCreditNoteTax, String totalMediaAgencyCreditNoteTax_Foreign
                                    , String Fee_GrandTotal, String Fee_GrandTotal_Foreign){
            this.bdwList = bdwList;
            this.TotalMediaCost = totalMediaCost;
            this.TotalAgencyComm = totalAgencyComm;
            this.TotalMediaAgency = totalMediaAgency;
            this.VAT = VAT;
            this.VATCost = VATCost;
            this.GrandTotal = grandTotal;
            this.TotalMediaCost_Foreign = totalMediaCost_Foreign;
            this.TotalAgencyComm_Foreign = totalAgencyComm_Foreign;
            this.TotalMediaAgency_Foreign = totalMediaAgency_Foreign;
            this.VATCost_Foreign = VATCost_Foreign;
            this.GrandTotal_Foreign = grandTotal_Foreign;
            this.TotalMediaAgencyCreditNote = totalMediaAgencyCreditNote;
            this.TotalMediaAgencyCreditNote_Foreign = totalMediaAgencyCreditNote_Foreign;
            this.TotalCreditNote = totalCreditNote;
            this.TotalCreditNote_Foreign = totalCreditNote_Foreign;
            this.TotalMediaAgencyCreditNoteTax = totalMediaAgencyCreditNoteTax;
            this.TotalMediaAgencyCreditNoteTax_Foreign = totalMediaAgencyCreditNoteTax_Foreign;
            this.Fee_GrandTotal = Fee_GrandTotal;
            this.Fee_GrandTotal_Foreign = Fee_GrandTotal_Foreign;
            
        }

        public invoiceTemplateWrapper(List<newBillingDetailWrapper> nbdwList, String totalMediaCost, String totalAgencyComm, String totalMediaAgency,
                                    String VAT, String VATCost, String grandTotal, String totalMediaCost_Foreign, String totalAgencyComm_Foreign,                                      
                                    String totalMediaAgency_Foreign, String VATCost_Foreign, String grandTotal_Foreign, 
                                    String totalMediaAgencyCreditNote, String totalMediaAgencyCreditNote_Foreign, String totalCreditNote, 
                                    String totalCreditNote_Foreign, String totalMediaAgencyCreditNoteTax, String totalMediaAgencyCreditNoteTax_Foreign
                                    , String Fee_GrandTotal, String Fee_GrandTotal_Foreign){
            this.nbdwList = nbdwList;
            this.TotalMediaCost = totalMediaCost;
            this.TotalAgencyComm = totalAgencyComm;
            this.TotalMediaAgency = totalMediaAgency;
            this.VAT = VAT;
            this.VATCost = VATCost;
            this.GrandTotal = grandTotal;
            this.TotalMediaCost_Foreign = totalMediaCost_Foreign;
            this.TotalAgencyComm_Foreign = totalAgencyComm_Foreign;
            this.TotalMediaAgency_Foreign = totalMediaAgency_Foreign;
            this.VATCost_Foreign = VATCost_Foreign;
            this.GrandTotal_Foreign = grandTotal_Foreign;
            this.TotalMediaAgencyCreditNote = totalMediaAgencyCreditNote;
            this.TotalMediaAgencyCreditNote_Foreign = totalMediaAgencyCreditNote_Foreign;
            this.TotalCreditNote = totalCreditNote;
            this.TotalCreditNote_Foreign = totalCreditNote_Foreign;
            this.TotalMediaAgencyCreditNoteTax = totalMediaAgencyCreditNoteTax;
            this.TotalMediaAgencyCreditNoteTax_Foreign = totalMediaAgencyCreditNoteTax_Foreign;
            this.Fee_GrandTotal = Fee_GrandTotal;
            this.Fee_GrandTotal_Foreign = Fee_GrandTotal_Foreign;
        }

        public invoiceTemplateWrapper(String totalMediaCost, String totalAgencyComm, String totalMediaAgency,
                                    String VAT, String VATCost, String grandTotal, String totalMediaCost_Foreign, String totalAgencyComm_Foreign,                                      
                                    String totalMediaAgency_Foreign, String VATCost_Foreign, String grandTotal_Foreign, 
                                    String totalMediaAgencyCreditNote, String totalMediaAgencyCreditNote_Foreign, String totalCreditNote, 
                                    String totalCreditNote_Foreign, String totalMediaAgencyCreditNoteTax, String totalMediaAgencyCreditNoteTax_Foreign
                                    , String Fee_GrandTotal, String Fee_GrandTotal_Foreign){
            
            this.TotalMediaCost = totalMediaCost;
            this.TotalAgencyComm = totalAgencyComm;
            this.TotalMediaAgency = totalMediaAgency;
            this.VAT = VAT;
            this.VATCost = VATCost;
            this.GrandTotal = grandTotal;
            this.TotalMediaCost_Foreign = totalMediaCost_Foreign;
            this.TotalAgencyComm_Foreign = totalAgencyComm_Foreign;
            this.TotalMediaAgency_Foreign = totalMediaAgency_Foreign;
            this.VATCost_Foreign = VATCost_Foreign;
            this.GrandTotal_Foreign = grandTotal_Foreign;
            this.TotalMediaAgencyCreditNote = totalMediaAgencyCreditNote;
            this.TotalMediaAgencyCreditNote_Foreign = totalMediaAgencyCreditNote_Foreign;
            this.TotalCreditNote = totalCreditNote;
            this.TotalCreditNote_Foreign = totalCreditNote_Foreign;
            this.TotalMediaAgencyCreditNoteTax = totalMediaAgencyCreditNoteTax;
            this.TotalMediaAgencyCreditNoteTax_Foreign = totalMediaAgencyCreditNoteTax_Foreign;
            this.Fee_GrandTotal = Fee_GrandTotal;
            this.Fee_GrandTotal_Foreign = Fee_GrandTotal_Foreign;
        }
    }

    public class billingDetailWrapper {
        @AuraEnabled
        public String mediaType {get;set;}
        @AuraEnabled
        public List<BillingDetail__c> bdListByType {get;set;}
        @AuraEnabled
        public String mediaCostByType {get;set;}
        @AuraEnabled
        public String agencyCommPercent {get;set;}
        @AuraEnabled
        public String agencyComm {get;set;}
        @AuraEnabled
        public String subTotalByType {get;set;}
        @AuraEnabled
        public String mediaCostByType_Foreign {get;set;}
        @AuraEnabled
        public String agencyCommPercent_Foreign {get;set;}
        @AuraEnabled
        public String agencyComm_Foreign {get;set;}
        @AuraEnabled
        public String subTotalByType_Foreign {get;set;}
        public billingDetailWrapper(){}
        public billingDetailWrapper(String mediaType, List<BillingDetail__c> bdListByType, String mediaCostByType, String agencyCommPercent, String agencyComm, String subTotalByType){
            this.mediaType = mediaType;
            this.bdListByType = bdListByType;
            this.mediaCostByType = mediaCostByType;
            this.agencyCommPercent = agencyCommPercent;
            this.agencyComm = agencyComm;
            this.subTotalByType = subTotalByType;
        }
        public billingDetailWrapper(String mediaType, List<BillingDetail__c> bdListByType, String mediaCostByType, String agencyCommPercent, String agencyComm, String subTotalByType,
                                                                                            String mediaCostByType_Foreign, String agencyComm_Foreign, String subTotalByType_Foreign ){
            this.mediaType = mediaType;
            this.bdListByType = bdListByType;
            this.mediaCostByType = mediaCostByType;
            this.agencyCommPercent = agencyCommPercent;
            this.agencyComm = agencyComm;
            this.subTotalByType = subTotalByType;
            this.mediaCostByType_Foreign = mediaCostByType_Foreign;
            this.agencyComm_Foreign = agencyComm_Foreign;
            this.subTotalByType_Foreign = subTotalByType_Foreign;
        }
    }

}