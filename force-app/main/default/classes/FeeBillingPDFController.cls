/**
 * @description       :
 * @author            : GeonSang.Park@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 01-20-2026
 * @last modified by  : JangJunHee
**/
public with sharing class FeeBillingPDFController {

    public String clientAddress {get;set;}
    public String engClientAddress {get;set;}
    public String PDFLogo {get;set;}
    public String NameplateStamp {get;set;}
    public String empSignature {get;set;}

    /** 2025.07.07 기존 bankInfo 는 그대로 쓰되 Billing - SelectedBankOption__c Field 로 제어
     *  public String bankInfo {get;set;}
    */
    public String selectedBankInfoOption {get;set;}
    public String BankInfo {get;set;}

    /** 2025.07.07 bankInfoHTML 추가 */
    public String bankInfoHTML {get;set;}

    public String optInSubject {get;set;}
    public String optInFooter {get;set;}
    public String defaultFooter {get;set;}
    public String isGoogleFooter {get;set;}

    public String brand {get;set;}

    public String accountContact {get;set;}
    public String clientName {get;set;}
    public String engClientName {get;set;}
    public String clientContact {get;set;}
    public String debTypeText {get;set;}
    public String agencyInfoText {get;set;}
    public String clientFinanceContact {get;set;}
    public String contactName {get;set;}
    public String invoiceName {get;set;}
    public Boolean displayInvoiceNo {get;set;}
    public String invoiceNo {get;set;}
    public String invoiceDate {get;set;}
    public String feeInvoiceDate {get;set;}
    public String paymentDueDate {get;set;}
    public String poNumber {get;set;}
    public String brandName {get;set;}
    public String invoiceTitle {get;set;}
    public String Title {get;set;}
    public Boolean InterCom  {get;set;}
    public String BFC {get;set;}
    public Boolean pagelayout {get;set;}
    public String ForeignCurrency {get;set;}
    public String ForeignCurrencySymbol {get;set;}

    public String totalMediaCost {get;set;}
    public String GrandTotal {get;set;}

    public Boolean forCurrency  {get;set;}
    public Decimal exchangeRate {get;set;}
    public Decimal ForeignCurrencyRate {get;set;}

    public List<String> selectedFieldLabels {get;set;}
    public List<String> selectedFields {get;set;}
    public List<BillingDetail__c> billingDetails {get;set;}
    public List<invoiceTemplateWrapper> itwWrapperList {get;set;}
    public Integer colspanNumber {get;set;}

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

    // PDF 고도화
    public String PDFType{get;set;}
    public String ACCategory{get;set;}
    public String ACRemarks{get;set;}
    public Boolean isShowSubtotal {get;set;}

    private ApexPages.StandardController  controller;
    public FeeBillingPDFController(){

    }
    public FeeBillingPDFController(ApexPages.StandardController stdCon) {
        selectedFieldLabels = new List<String>();
        selectedFields = new List<String>();
        itwWrapperList = new List<invoiceTemplateWrapper>();
        optInClient = false;
        isNexusMedia= false;
        clientContact = null;
        optInSubject = System.Label.OptIn_NexusMedia_Subject;
        optInFooter = System.Label.OptIn_NexusMedia;
        defaultFooter = System.Label.DefaultFooter;
        Id billingId = apexpages.currentpage().getparameters().get('Id');
        String invoiceType = apexpages.currentPage().getParameters().get('Type');
        System.debug('invoiceType ::: ' + invoiceType);
        PDFType = invoiceType;
        Billing__c bill = [SELECT Id, Name, BillingClient__c, PageLayout__c , PDF_Logo__c, Nameplate_Stamp__c, BankInfo__c, Invoice_Title__c, feeSelectedFields__c, BillingClient__r.Name, BillingClient__r.Address__c, Campaign__r.Product__r.Name, InvoiceClientName__c, InvoiceAddress__c, Owner.Email,
                                    BillingClient__r.Tax__c, BillingClient__r.Person_in_charge_Email__c, BillingClient__r.Person_in_charge_Email2__c, PO_Number__c, Invoice_Date__c, ForCurrency__c, BillingClient__r.Cartesis_Code__c, BillingClient__r.Intercompany__c, Campaign__r.Currency__r.Name, Campaign__r.RecordType.name, PaymentDate__c, Employee__c, Employee__r.Email__c, Employee__r.FM_IsActive__c,
                                    Estimate__r.Employee__r.Name, Estimate__r.Employee__c, Estimate__r.Employee__r.Email__c,InvoiceNo__c, Campaign__r.Client__r.Footer_Text__c, BillingClient__r.Debtor_Type__c, BillingClient__r.AgencyMapping__r.Cartesis_Code__c, BillingClient__r.AgencyMapping__r.Name,
                                    BillingClient__r.AgencyLogo__c, BillingClient__r.NameplateStamp__c, BillingClient__r.BankInfo__c, Campaign__r.Currency__r.Currency_Symbol__c, BillingClient__r.Opt_In__c,
                                    BillingClient__r.English_Address__c, BillingClient__r.English_Name__c, PDF_Field1__c, PDF_Field_Value1__c, PDF_Field2__c, PDF_Field_Value2__c, PDF_Field3__c, PDF_Field_Value3__c, 
                                    PDF_Field4__c, PDF_Field_Value4__c, PDF_Field5__c, PDF_Field_Value5__c, PDF_Field6__c, PDF_Field_Value6__c, PDF_Field7__c, PDF_Field_Value7__c, 
                                    PDF_Field8__c, PDF_Field_Value8__c, IsLanguage__c, Total_Tax__c, Agency_Total_Category__c, Agency_Total_Remarks__c, SelectTitle__c,
                                    Campaign__r.Product__r.ContactPerson__c, Campaign__r.Product__r.Person_in_charge_Name__c, Campaign__r.Product__r.Person_in_charge_Name2__c,
                                    Campaign__r.Product__r.Person_in_charge_Email__c, Campaign__r.Product__r.Person_in_charge_Email2__c,Show_Subtotal__c, SelectedBankOption__c, SelectedVendorBank__r.BankInfo__C,
                                    Campaign__r.Client__r.Invoice_Footer_Text__c, Campaign__r.Client__r.Invoice_Opt_In_Footer_On_Off__c
                           FROM Billing__c
                           WHERE Id = :billingId];
        optInClient = bill.BillingClient__r.Opt_In__c;
        if(optInClient) optInClient = bill.Campaign__r.Client__r.Invoice_Opt_In_Footer_On_Off__c;
        isLanguage = bill.IsLanguage__c;
        isShowSubtotal = true;
        ACCategory = bill.Agency_Total_Category__c != null ? bill.Agency_Total_Category__c : null;
        ACRemarks = bill.Agency_Total_Remarks__c != null ? bill.Agency_Total_Remarks__c : null;
        engClientAddress = bill.BillingClient__r.English_Address__c != null ? bill.BillingClient__r.English_Address__c : '';
        engClientName = bill.BillingClient__r.English_Name__c != null ? bill.BillingClient__r.English_Name__c : '';
        isGoogleFooter = bill.Campaign__r.Client__r.Invoice_Footer_Text__c != null ? bill.Campaign__r.Client__r.Invoice_Footer_Text__c : '';
        Title = bill.SelectTitle__c == null ? 'Invoice' : bill.SelectTitle__c;
        if(bill.BillingClient__r.Debtor_Type__c == 'INT') {
            agencyInfoText = 'Cartesis Code for WPP Media Korea Inc : GMKR';
            // agencyInfoText = 'Cartesis Code for ' + bill.BillingClient__r.AgencyMapping__r.Name + ': ';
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
        PDFLogo = bill.BillingClient__r.AgencyLogo__c; //  bill.PDF_Logo__c;
        NameplateStamp = bill.BillingClient__r.NameplateStamp__c; // bill.Nameplate_Stamp__c == null ? '' : bill.Nameplate_Stamp__c;

        /** 2025.07.07 bankInfo 기본값 '' 추가 
         *  selectedBankInfoOption 으로 Client와 Vendor로 구분
        */
        bankInfo = '';
        selectedBankInfoOption = bill.SelectedBankOption__c;

        if(selectedBankInfoOption == 'Client' || selectedBankInfoOption == null){
            bankInfo = bill.BillingClient__r.BankInfo__c; // bill.BankInfo__c == null ? '' : bill.BankInfo__c;
        }

        /** 2025.07.07 vendor bankInfo, bankInfoHTML 추가   
         *  selectedBankInfoOption 를 활용해 Client와 Vendor로 구분
        */
        if(selectedBankInfoOption == 'Vendor' && bill.SelectedVendorBank__r.BankInfo__c != null){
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
        clientAddress = String.isEmpty(bill.BillingClient__r.Address__c)? bill.InvoiceAddress__c : bill.BillingClient__r.Address__c;
        InterCom = bill.BillingClient__r.Intercompany__c;
        BFC = bill.BillingClient__r.Cartesis_Code__c;
        ForeignCurrency = bill.Campaign__r.Currency__r.Name;
        ForeignCurrencySymbol = bill.Campaign__r.Currency__r.Currency_Symbol__c;
        date ivDate;
        if(bill.Invoice_Date__c != null) {
            ivDate = bill.Invoice_Date__c;
        } else {
            ivDate = date.today();
        }
        if(bill.PageLayout__c){
            pagelayout = true;
        }else{
            pagelayout = false;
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
        System.debug('client contact :: ' + clientContact);
        if(String.isNotBlank(bill.PDF_Field1__c) || String.isNotBlank(bill.PDF_Field2__c) || String.isNotBlank(bill.PDF_Field3__c) || String.isNotBlank(bill.PDF_Field4__c) || 
        String.isNotBlank(bill.PDF_Field5__c) || String.isNotBlank(bill.PDF_Field6__c) || String.isNotBlank(bill.PDF_Field7__c) || String.isNotBlank(bill.PDF_Field8__c) || 
        String.isNotBlank(bill.PDF_Field_Value1__c) || String.isNotBlank(bill.PDF_Field_Value2__c) || String.isNotBlank(bill.PDF_Field_Value3__c) || String.isNotBlank(bill.PDF_Field_Value4__c) || 
        String.isNotBlank(bill.PDF_Field_Value5__c) || String.isNotBlank(bill.PDF_Field_Value6__c) || String.isNotBlank(bill.PDF_Field_Value7__c) || String.isNotBlank(bill.PDF_Field_Value8__c)){
            isCustomField = true;
            if(bill.PDF_Field1__c == 'Client Contact' && bill.PDF_Field1__c != null){
                fieldName1 = bill.PDF_Field1__c;
                fieldValue1 = clientContact != null ? clientContact : bill.PDF_Field_Value1__c;
            }else if(bill.PDF_Field1__c != 'Client Contact' && bill.PDF_Field1__c != null){
                fieldName1 = bill.PDF_Field1__c != null ? bill.PDF_Field1__c : null;
                fieldValue1 = bill.PDF_Field_Value1__c != null ? bill.PDF_Field_Value1__c : null;
            }
            if(bill.PDF_Field2__c == 'Client Contact' && bill.PDF_Field2__c != null){
                fieldName2 = bill.PDF_Field2__c;
                fieldValue2 = clientContact != null ? clientContact : bill.PDF_Field_Value2__c;
            }else if(bill.PDF_Field2__c != 'Client Contact' && bill.PDF_Field2__c != null){
                fieldName2 = bill.PDF_Field2__c != null ? bill.PDF_Field2__c : null;
                fieldValue2 = bill.PDF_Field_Value2__c != null ? bill.PDF_Field_Value2__c : null;
            }
            if(bill.PDF_Field3__c == 'Client Contact' && bill.PDF_Field3__c != null){
                fieldName3 = bill.PDF_Field3__c;
                fieldValue3 = clientContact != null ? clientContact : bill.PDF_Field_Value3__c;
            }else if(bill.PDF_Field3__c != 'Client Contact' && bill.PDF_Field3__c != null){
                fieldName3 = bill.PDF_Field3__c != null ? bill.PDF_Field3__c : null;
                fieldValue3 = bill.PDF_Field_Value3__c != null ? bill.PDF_Field_Value3__c : null;
            }
            if(bill.PDF_Field4__c == 'Client Contact' && bill.PDF_Field4__c != null){
                fieldName4 = bill.PDF_Field4__c;
                fieldValue4 = clientContact != null ? clientContact : bill.PDF_Field_Value4__c;
            }else if(bill.PDF_Field4__c != 'Client Contact' && bill.PDF_Field4__c != null){
                fieldName4 = bill.PDF_Field4__c != null ? bill.PDF_Field4__c : null;
                fieldValue4 = bill.PDF_Field_Value4__c != null ? bill.PDF_Field_Value4__c : null;
            }
            if(bill.PDF_Field5__c == 'Client Contact' && bill.PDF_Field5__c != null){
                fieldName5 = bill.PDF_Field5__c;
                fieldValue5 = clientContact != null ? clientContact : bill.PDF_Field_Value5__c;
            }else if(bill.PDF_Field5__c != 'Client Contact' && bill.PDF_Field5__c != null){
                fieldName5 = bill.PDF_Field5__c != null ? bill.PDF_Field5__c : null;
                fieldValue5 = bill.PDF_Field_Value5__c != null ? bill.PDF_Field_Value5__c : null;
            }
            if(bill.PDF_Field6__c == 'Client Contact' && bill.PDF_Field6__c != null){
                fieldName6 = bill.PDF_Field6__c;
                fieldValue6 = clientContact != null ? clientContact : bill.PDF_Field_Value6__c;
            }else if(bill.PDF_Field6__c != 'Client Contact' && bill.PDF_Field6__c != null){
                fieldName6 = bill.PDF_Field6__c != null ? bill.PDF_Field6__c : null;
                fieldValue6 = bill.PDF_Field_Value6__c != null ? bill.PDF_Field_Value6__c : null;
            }
            if(bill.PDF_Field7__c == 'Client Contact' && bill.PDF_Field7__c != null){
                fieldName7 = bill.PDF_Field7__c;
                fieldValue7 = clientContact != null ? clientContact : bill.PDF_Field_Value7__c;
            }else if(bill.PDF_Field7__c != 'Client Contact' && bill.PDF_Field7__c != null){
                fieldName7 = bill.PDF_Field7__c != null ? bill.PDF_Field7__c : null;
                fieldValue7 = bill.PDF_Field_Value7__c != null ? bill.PDF_Field_Value7__c : null;
            }
            if(bill.PDF_Field8__c == 'Client Contact' && bill.PDF_Field8__c != null){
                fieldName8 = bill.PDF_Field8__c;
                fieldValue8 = clientContact != null ? clientContact : bill.PDF_Field_Value8__c;
            }else if(bill.PDF_Field8__c != 'Client Contact' && bill.PDF_Field8__c != null){
                fieldName8 = bill.PDF_Field8__c != null ? bill.PDF_Field8__c : null;
                fieldValue8 = bill.PDF_Field_Value8__c != null ? bill.PDF_Field_Value8__c : null;
            }
        }

        Datetime convertDateTime = (DateTime) ivDate;
        invoiceTitle = bill.Invoice_Title__c == null ? '' : bill.Invoice_Title__c; //bill.Invoice_Title__c == null ? 'Invoice : ' + convertDateTime.format('MMM') + '\'' + convertDateTime.format('dd') : bill.Invoice_Title__c;
        invoiceDate = DateTime.newInstance(ivDate.year(),ivDate.month(),ivDate.day()).format('yyyy-MM-dd');
        feeInvoiceDate = DateTime.newInstance(ivDate.year(),ivDate.month(),ivDate.day()).format('yyyy-MM-dd');
        paymentDueDate = bill.PaymentDate__c != null? DateTime.newInstance(bill.PaymentDate__c.year(),bill.PaymentDate__c.month(),bill.PaymentDate__c.day()).format('yyyy-MM-dd') : null;
        brandName = bill.Campaign__r.Product__r.Name;
        invoiceName = bill.Name;
        invoiceNo = bill.InvoiceNo__c; // bill.Name;
        if (!String.isEmpty(invoiceNo)){
            displayInvoiceNo = true;
        }
        List<Contact> conList = [SELECT Id, Name FROM Contact WHERE Client__c = :bill.BillingClient__c];
        if(conList != null && conList.size() > 0) {
            contactName = conList[0].Name;
        }
        poNumber = '';
        if(bill.PO_Number__c != null) {
            poNumber = bill.PO_Number__c + ',';
        }
        if(invoiceType == 'AC_O_M' || invoiceType == 'AC_O_T' || invoiceType == 'G_AC_O_M' || invoiceType == 'G_AC_O_T'){
            bill.feeSelectedFields__c += ',FM_Amount__c';
            // bill.SelectedFields__c += ',Billing_CTC__c';
        }
        // bill.feeSelectedFields__c += ',Amount__c';
        if(bill.ForCurrency__c) {
            forCurrency = true;
            bill.feeSelectedFields__c += ',Fee_Foreign_Currency__c';
        } else {
            forCurrency = false;
        }
        bill.feeSelectedFields__c += ',InvoiceDescription__c';
        // bill.feeSelectedFields__c = bill.feeSelectedFields__c.replace('MediaType__c,','');
        String query = 'SELECT ';
        List<String> selectedList = bill.feeSelectedFields__c.split(',');
        String newSelectedFields = '';
        if(bill.feeSelectedFields__c.contains('PO_Number__c')){
            for(String field : selectedList){
                if(field != 'PO_Number__c'){
                    newSelectedFields += field + ',';
                }
            }
            newSelectedFields = newSelectedFields.removeEnd(',');
        }else{
            newSelectedFields = bill.feeSelectedFields__c;
        }
        query += newSelectedFields;
        query += ' , ActualCost__c, MediaPlanDetail__r.MediaPlan__r.name, MediaPlanDetail__r.MediaPlan__r.AC__c, AgencyCommissionForActual__c, Line_Number__c, Media_Name_MSA__c ';
        query += ' , PO_Number__c, Exchange_Rate__c, Currency_Rate__c, MediaType__c, MediaPlan__r.Description__c, MediaPlanDetail__r.MediaPlan__r.Media__r.Media_Type__r.ViewType__c, Row_Order__c, MediaPlanDetail__r.Vendor__r.BankInfo__c ';
        query += ' FROM BillingDetail__c ';
        query += ' WHERE Billing__c = :billingId ';
        if(invoiceType == 'G_AC_O_T' || invoiceType == 'G_AC_O_M'){
            query += ' ORDER BY Line_Number__c NULLS LAST, Row_Order__c, MediaType__c, StartDate__c, ActualCost__c DESC ';
        }else{            
            query += ' ORDER BY Row_Order__c, MediaType__c, StartDate__c, ActualCost__c DESC';            
        }

        system.debug(query);
        billingDetails = Database.query(query);

        exchangeRate = billingDetails[0].Exchange_Rate__c;
        ForeignCurrencyRate = billingDetails[0].Currency_Rate__c;

        selectedFields = bill.feeSelectedFields__c.split(',');
        selectedFields.add(0, 'Media_Name_MSA__c');
        if(invoiceType == 'AC_O_M' || invoiceType == 'G_AC_O_M'){
            colspanNumber = selectedFields.size() - 2;
            if(bill.ForCurrency__c) colspanNumber -= 1;
        }else if(invoiceType == 'AC_O_T' || invoiceType == 'G_AC_O_T'){
            colspanNumber = 1;
            if(bill.ForCurrency__c) colspanNumber = colspanNumber;
        }
        
        Map<String,Schema.SObjectField> mfields = Schema.BillingDetail__c.SObjectType.getDescribe().fields.getMap();
        for(String field : selectedFields) {
            
            Schema.DescribeFieldResult fieldResult = mfields.get(field).getDescribe();
            
            selectedFieldLabels.add(fieldResult.getLabel());
        }
        MediaViewType__mdt mvt = [SELECT DeveloperName, Label, ViewType__c, Prop_Media__c FROM MediaViewType__mdt WHERE Label=:'Nexus'];
        Map<String, Map<String, List<BillingDetail__c>>> poNumberMap = new Map<String, Map<String, List<BillingDetail__c>>>();
        for(BillingDetail__c bd : billingDetails) {
            Map<String, List<BillingDetail__c>> bdMap = new Map<String, List<BillingDetail__c>>();
            String keyNum = '';
            if(bd.MediaPlanDetail__r.MediaPlan__r.Media__r.Media_Type__r.ViewType__c == mvt.ViewType__c){
                isNexusMedia = true;
            }
            if(bd.InvoiceDescription__c == null || bd.InvoiceDescription__c == ''){
                bd.InvoiceDescription__c = bd.MediaPlan__r.Description__c;
            }
            if(bd.PO_Number__c != null) {
                if(!poNumber.contains(bd.PO_Number__c)) {
                    // poNumber += bd.PO_Number__c + ',';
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
        poNumber = poNumber.removeEnd(',');

        system.debug(poNumberMap.size());
        if(invoiceType == 'AC_O_M'){
            for(String poKey : poNumberMap.keySet()){
                system.debug('poKey + '  +  poKey);
                Map<String, List<BillingDetail__c>> bdMap = poNumberMap.get(poKey);
    
                Decimal TotalMediaCostDecimal = 0;
                Decimal TotalAgencyCommDecimal = 0;
                Decimal TotalMediaAgencyDecimal = 0;
                Decimal agencyCommTax = 0;
                Decimal agencyCommCreditNoteTax = 0;
                Decimal VATCostDecimal = 0;
                Decimal GrandTotalDecimal = 0;
                Decimal FeeGrandTotalDecimal = 0;
                List<String> args = new String[]{'0','number','###,###,##0'};
                List<billingDetailWrapper> dataWrapper = new List<billingDetailWrapper>();
                for (String mediaType : bdMap.keySet()) {
                    List<BillingDetail__c> bdList = bdMap.get(mediaType);
                    billingDetailWrapper bdw = new billingDetailWrapper();
                    String taxStrs = bill.BillingClient__r.Tax__c == null ? '0' : bill.BillingClient__r.Tax__c;
                    Decimal taxstr = Decimal.valueOf(taxStrs);
                    Decimal acCommission = 0;
                    Decimal acCommissionTax = 0;
                    bdw.mediaType = mediaType;
                    bdw.bdListByType = bdList;
                    Decimal totalMediaCost = 0;
                    for(BillingDetail__c bd : bdList) {
                        totalMediaCost += CommonUtils.nullToZero(bd.AgencyCommissionForActual__c);
                        acCommissionTax += (bd.AgencyCommissionForActual__c * (taxstr/100)).setScale(0, RoundingMode.HALF_UP);
                    }
                    Decimal totalCost = totalMediaCost;
                    if(bill.ForCurrency__c) {
                        Decimal totalMediaCost_Foreign = totalMediaCost * exchangeRate;
    
                        totalMediaCost_Foreign = totalMediaCost_Foreign.setScale(2, RoundingMode.HALF_UP);
                    }
                    dataWrapper.add(bdw);
    
                    TotalMediaCostDecimal += totalMediaCost;
                    agencyCommTax += acCommissionTax;
                }
                String taxString = bill.BillingClient__r.Tax__c == null ? '0' : bill.BillingClient__r.Tax__c;
                Decimal tax = Decimal.valueOf(taxString);
                String VAT = taxString;
    
                String TotalMediaCost = String.format(TotalMediaCostDecimal.format(), args);
                Decimal totalMediaAgencyCost = TotalMediaCostDecimal;
    
                VATCostDecimal = agencyCommTax;
                if(bill.Total_Tax__c != null){
                    VATCostDecimal = bill.Total_Tax__c;
                }
                VATCostDecimal = VATCostDecimal.setScale(0, RoundingMode.HALF_UP);
                GrandTotalDecimal = totalMediaAgencyCost + VATCostDecimal;
                String VATCost = String.format(VATCostDecimal.format(), args);
                String GrandTotal = String.format(GrandTotalDecimal.format(), args);
                invoiceTemplateWrapper itwWrapper = new invoiceTemplateWrapper();
                if(bill.ForCurrency__c) {
                    Decimal TotalMediaCostDecimal_Foreign = TotalMediaCostDecimal * exchangeRate;
                    Decimal GrandTotalDecimal_Foreign = GrandTotalDecimal * exchangeRate;
                    Decimal VATCostDecimal_Foreign = VATCostDecimal * exchangeRate;
    
                    VATCostDecimal_Foreign = VATCostDecimal_Foreign.setScale(2, RoundingMode.HALF_UP);
                    TotalMediaCostDecimal_Foreign = TotalMediaCostDecimal_Foreign.setScale(2, RoundingMode.HALF_UP);
                    GrandTotalDecimal_Foreign = GrandTotalDecimal_Foreign.setScale(2, RoundingMode.HALF_UP);
    
                    String VATCost_Foreign = String.format(VATCostDecimal_Foreign.format(), args);
                    String totalMediaCost_Foreign = String.format(TotalMediaCostDecimal_Foreign.format(), args);
                    String GrandTotal_Foreign = String.format(GrandTotalDecimal_Foreign.format(), args);
                    itwWrapper = new invoiceTemplateWrapper(dataWrapper, totalMediaCost, VAT, VATCost, GrandTotal,
                                                                                    totalMediaCost_Foreign,  VATCost_Foreign, GrandTotal_Foreign);
                } else {
                    itwWrapper = new invoiceTemplateWrapper(dataWrapper, totalMediaCost, VAT, VATCost, GrandTotal);
                }
    
                itwWrapperList.add(itwWrapper);
            }
        }else if(invoiceType == 'AC_O_T'){
            Decimal TotalMediaCostDecimal = 0;
            Decimal TotalAgencyCommDecimal = 0;
            Decimal TotalMediaAgencyDecimal = 0;
            Decimal agencyCommTax = 0;
            Decimal agencyCommCreditNoteTax = 0;
            Decimal VATCostDecimal = 0;
            Decimal GrandTotalDecimal = 0;
            Decimal FeeGrandTotalDecimal = 0;
            List<String> args = new String[]{'0','number','###,###,##0'};            
            for(BillingDetail__c bd : billingDetails){
                System.debug('bd :: ' + bd);
                String taxStrs = bill.BillingClient__r.Tax__c == null ? '0' : bill.BillingClient__r.Tax__c;
                Decimal taxstr = Decimal.valueOf(taxStrs);
                Decimal acCommission = 0;
                Decimal acCommissionTax = 0;
                Decimal totalMediaCost = 0;
                totalMediaCost += CommonUtils.nullToZero(bd.AgencyCommissionForActual__c);
                acCommissionTax += (bd.AgencyCommissionForActual__c * (taxstr/100)).setScale(0, RoundingMode.HALF_UP);
                Decimal totalCost = totalMediaCost;
                if(bill.ForCurrency__c) {
                    Decimal totalMediaCost_Foreign = totalMediaCost * exchangeRate;

                    totalMediaCost_Foreign = totalMediaCost_Foreign.setScale(2, RoundingMode.HALF_UP);
                }
                TotalMediaCostDecimal += totalMediaCost;
                System.debug('TotalMediaCostDecimal ::: ' + TotalMediaCostDecimal);
                agencyCommTax += acCommissionTax;
            }
            String taxString = bill.BillingClient__r.Tax__c == null ? '0' : bill.BillingClient__r.Tax__c;
            Decimal tax = Decimal.valueOf(taxString);
            String VAT = taxString;

            String TotalMediaCost = String.format(TotalMediaCostDecimal.format(), args);
            Decimal totalMediaAgencyCost = TotalMediaCostDecimal;
            System.debug('TotalMediaCost ::: ' + TotalMediaCost);
            System.debug('totalMediaAgencyCost ::: ' + totalMediaAgencyCost);
            VATCostDecimal = agencyCommTax;
            if(bill.Total_Tax__c != null){
                VATCostDecimal = bill.Total_Tax__c;
            }
            VATCostDecimal = VATCostDecimal.setScale(0, RoundingMode.HALF_UP);
            GrandTotalDecimal = totalMediaAgencyCost + VATCostDecimal;
            String VATCost = String.format(VATCostDecimal.format(), args);
            String GrandTotal = String.format(GrandTotalDecimal.format(), args);
            invoiceTemplateWrapper itwWrapper = new invoiceTemplateWrapper();
            if(bill.ForCurrency__c) {
                Decimal TotalMediaCostDecimal_Foreign = TotalMediaCostDecimal * exchangeRate;
                Decimal GrandTotalDecimal_Foreign = GrandTotalDecimal * exchangeRate;
                Decimal VATCostDecimal_Foreign = VATCostDecimal * exchangeRate;

                VATCostDecimal_Foreign = VATCostDecimal_Foreign.setScale(2, RoundingMode.HALF_UP);
                TotalMediaCostDecimal_Foreign = TotalMediaCostDecimal_Foreign.setScale(2, RoundingMode.HALF_UP);
                GrandTotalDecimal_Foreign = GrandTotalDecimal_Foreign.setScale(2, RoundingMode.HALF_UP);

                String VATCost_Foreign = String.format(VATCostDecimal_Foreign.format(), args);
                String totalMediaCost_Foreign = String.format(TotalMediaCostDecimal_Foreign.format(), args);
                String GrandTotal_Foreign = String.format(GrandTotalDecimal_Foreign.format(), args);
                itwWrapper = new invoiceTemplateWrapper(totalMediaCost, VAT, VATCost, GrandTotal,
                                                                                totalMediaCost_Foreign,  VATCost_Foreign, GrandTotal_Foreign);
                System.debug('itwWrapper :: ' + itwWrapper);
            } else {
                itwWrapper = new invoiceTemplateWrapper(totalMediaCost, VAT, VATCost, GrandTotal);
            }

            itwWrapperList.add(itwWrapper);
        }else{
            Map<String, List<BillingDetail__c>> lineNumberMap = new Map<String, List<BillingDetail__c>>();
            for(BillingDetail__c bd : billingDetails) {
                System.debug('bd :: ' + bd);                
                if(selectedFields.contains('InvoiceDescription__c')){
                    if(bd.InvoiceDescription__c == ''){
                        bd.InvoiceDescription__c = bd.MediaPlan__r.Description__c != null ? bd.MediaPlan__r.Description__c : '';
                    }
                }
                
                if(bd.ActualCost__c == 0 && bd.AgencyCommissionForActual__c == 0) {
                    continue;
                }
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
            System.debug('lineNumberMap ::: ' + lineNumberMap);
            if(invoiceType == 'G_AC_O_M'){
                Decimal TotalMediaCostDecimal = 0;
                Decimal TotalAgencyCommDecimal = 0;
                Decimal TotalMediaAgencyDecimal = 0;
                Decimal agencyCommTax = 0;
                Decimal agencyCommCreditNoteTax = 0;
                Decimal VATCostDecimal = 0;
                Decimal GrandTotalDecimal = 0;
                Decimal FeeGrandTotalDecimal = 0;
                List<String> args = new String[]{'0','number','###,###,##0'};
                List<billingDetailWrapper> dataWrapper = new List<billingDetailWrapper>();
                for (String lineNumber : lineNumberMap.keySet()) {
                    List<BillingDetail__c> bdList = lineNumberMap.get(lineNumber);
                    billingDetailWrapper bdw = new billingDetailWrapper();
                    String taxStrs = bill.BillingClient__r.Tax__c == null ? '0' : bill.BillingClient__r.Tax__c;
                    Decimal taxstr = Decimal.valueOf(taxStrs);
                    Decimal acCommission = 0;
                    Decimal acCommissionTax = 0;
                    bdw.mediaType = lineNumber;
                    bdw.bdListByType = bdList;
                    Decimal totalMediaCost = 0;
                    for(BillingDetail__c bd : bdList) {
                        totalMediaCost += CommonUtils.nullToZero(bd.AgencyCommissionForActual__c);
                        acCommissionTax += (bd.AgencyCommissionForActual__c * (taxstr/100)).setScale(0, RoundingMode.HALF_UP);
                    }
                    Decimal totalCost = totalMediaCost;
                    if(bill.ForCurrency__c) {
                        Decimal totalMediaCost_Foreign = totalMediaCost * exchangeRate;
    
                        totalMediaCost_Foreign = totalMediaCost_Foreign.setScale(2, RoundingMode.HALF_UP);
                        bdw.agencyComm_Foreign = String.format(totalMediaCost_Foreign.format(),args);
                    }
                    bdw.agencyComm = String.format(totalMediaCost.format(),args);
                    dataWrapper.add(bdw);
    
                    TotalMediaCostDecimal += totalMediaCost;
                    agencyCommTax += acCommissionTax;
                }
                String taxString = bill.BillingClient__r.Tax__c == null ? '0' : bill.BillingClient__r.Tax__c;
                Decimal tax = Decimal.valueOf(taxString);
                String VAT = taxString;
    
                String TotalMediaCost = String.format(TotalMediaCostDecimal.format(), args);
                Decimal totalMediaAgencyCost = TotalMediaCostDecimal;
    
                VATCostDecimal = agencyCommTax;
                if(bill.Total_Tax__c != null){
                    VATCostDecimal = bill.Total_Tax__c;
                }
                VATCostDecimal = VATCostDecimal.setScale(0, RoundingMode.HALF_UP);
                GrandTotalDecimal = totalMediaAgencyCost + VATCostDecimal;
                String VATCost = String.format(VATCostDecimal.format(), args);
                String GrandTotal = String.format(GrandTotalDecimal.format(), args);
                invoiceTemplateWrapper itwWrapper = new invoiceTemplateWrapper();
                if(bill.ForCurrency__c) {
                    Decimal TotalMediaCostDecimal_Foreign = TotalMediaCostDecimal * exchangeRate;
                    Decimal GrandTotalDecimal_Foreign = GrandTotalDecimal * exchangeRate;
                    Decimal VATCostDecimal_Foreign = VATCostDecimal * exchangeRate;
    
                    VATCostDecimal_Foreign = VATCostDecimal_Foreign.setScale(2, RoundingMode.HALF_UP);
                    TotalMediaCostDecimal_Foreign = TotalMediaCostDecimal_Foreign.setScale(2, RoundingMode.HALF_UP);
                    GrandTotalDecimal_Foreign = GrandTotalDecimal_Foreign.setScale(2, RoundingMode.HALF_UP);
    
                    String VATCost_Foreign = String.format(VATCostDecimal_Foreign.format(), args);
                    String totalMediaCost_Foreign = String.format(TotalMediaCostDecimal_Foreign.format(), args);
                    String GrandTotal_Foreign = String.format(GrandTotalDecimal_Foreign.format(), args);
                    itwWrapper = new invoiceTemplateWrapper(dataWrapper, totalMediaCost, VAT, VATCost, GrandTotal,
                                                                                    totalMediaCost_Foreign,  VATCost_Foreign, GrandTotal_Foreign);
                } else {
                    itwWrapper = new invoiceTemplateWrapper(dataWrapper, totalMediaCost, VAT, VATCost, GrandTotal);
                }
    
                itwWrapperList.add(itwWrapper);
            }else{
                Decimal TotalMediaCostDecimal = 0;
                Decimal TotalAgencyCommDecimal = 0;
                Decimal TotalMediaAgencyDecimal = 0;
                Decimal agencyCommTax = 0;
                Decimal agencyCommCreditNoteTax = 0;
                Decimal VATCostDecimal = 0;
                Decimal GrandTotalDecimal = 0;
                Decimal FeeGrandTotalDecimal = 0;
                List<String> args = new String[]{'0','number','###,###,##0'};
                List<newBillingDetailWrapper> nbdwList = new List<newBillingDetailWrapper>();
                for (String lineNumber : lineNumberMap.keySet()) {
                    List<BillingDetail__c> bdList = lineNumberMap.get(lineNumber);
                    newBillingDetailWrapper nbdw = new newBillingDetailWrapper();
                    String taxStrs = bill.BillingClient__r.Tax__c == null ? '0' : bill.BillingClient__r.Tax__c;
                    Decimal taxstr = Decimal.valueOf(taxStrs);
                    Decimal acCommission = 0;
                    Decimal acCommissionTax = 0;
                    nbdw.lineNumber = lineNumber;
                    nbdw.Category = lineNumber;
                    nbdw.Remarks = 'Total Line Testing';
                    String remarkLine;
                    Set<String> remarkList = new Set<String>();
                    Decimal totalMediaCost = 0;
                    for(BillingDetail__c bd : bdList) {
                        totalMediaCost += CommonUtils.nullToZero(bd.AgencyCommissionForActual__c);
                        acCommissionTax += (bd.AgencyCommissionForActual__c * (taxstr/100)).setScale(0, RoundingMode.HALF_UP);
                        remarkList.add(bd.InvoiceDescription__c);   
                    }
                    Decimal totalCost = totalMediaCost;
                    String newTotalCost = String.format(totalCost.format(), args);
                    String fixRemark = '';
                    System.debug('remarkList ::: ' + remarkList.size());
                    if(remarkList.size() > 0){
                        for(String remark : remarkList){
                            fixRemark += remark + ', ';
                        }
                    }
                    System.debug('fixRemark ::: ' + fixRemark);
                    fixRemark = fixRemark.removeEnd(', ');
                    nbdw.Remarks = fixRemark != null ? fixRemark : '';
                    nbdw.TotalAgencyComm = newTotalCost;
                    if(bill.ForCurrency__c) {
                        Decimal totalMediaCost_Foreign = totalMediaCost * exchangeRate;
    
                        totalMediaCost_Foreign = totalMediaCost_Foreign.setScale(2, RoundingMode.HALF_UP);
                        String newTotalMediaCost_Foreign = String.format(totalMediaCost_Foreign.format(), args);
                        nbdw.TotalAgencyComm_Foreign = newTotalMediaCost_Foreign;
                    }
                    nbdwList.add(nbdw);

                    TotalMediaCostDecimal += totalMediaCost;
                    agencyCommTax += acCommissionTax;
                }
                String taxString = bill.BillingClient__r.Tax__c == null ? '0' : bill.BillingClient__r.Tax__c;
                Decimal tax = Decimal.valueOf(taxString);
                String VAT = taxString;
    
                String TotalMediaCost = String.format(TotalMediaCostDecimal.format(), args);
                Decimal totalMediaAgencyCost = TotalMediaCostDecimal;
    
                VATCostDecimal = agencyCommTax;
                if(bill.Total_Tax__c != null){
                    VATCostDecimal = bill.Total_Tax__c;
                }
                VATCostDecimal = VATCostDecimal.setScale(0, RoundingMode.HALF_UP);
                GrandTotalDecimal = totalMediaAgencyCost + VATCostDecimal;
                String VATCost = String.format(VATCostDecimal.format(), args);
                String GrandTotal = String.format(GrandTotalDecimal.format(), args);
                invoiceTemplateWrapper itwWrapper = new invoiceTemplateWrapper();
                if(bill.ForCurrency__c) {
                    Decimal TotalMediaCostDecimal_Foreign = TotalMediaCostDecimal * exchangeRate;
                    Decimal GrandTotalDecimal_Foreign = GrandTotalDecimal * exchangeRate;
                    Decimal VATCostDecimal_Foreign = VATCostDecimal * exchangeRate;
    
                    VATCostDecimal_Foreign = VATCostDecimal_Foreign.setScale(2, RoundingMode.HALF_UP);
                    TotalMediaCostDecimal_Foreign = TotalMediaCostDecimal_Foreign.setScale(2, RoundingMode.HALF_UP);
                    GrandTotalDecimal_Foreign = GrandTotalDecimal_Foreign.setScale(2, RoundingMode.HALF_UP);
    
                    String VATCost_Foreign = String.format(VATCostDecimal_Foreign.format(), args);
                    String totalMediaCost_Foreign = String.format(TotalMediaCostDecimal_Foreign.format(), args);
                    String GrandTotal_Foreign = String.format(GrandTotalDecimal_Foreign.format(), args);
                    itwWrapper = new invoiceTemplateWrapper(nbdwList, totalMediaCost, VAT, VATCost, GrandTotal,
                                                                                    totalMediaCost_Foreign,  VATCost_Foreign, GrandTotal_Foreign);
                } else {
                    itwWrapper = new invoiceTemplateWrapper(nbdwList, totalMediaCost, VAT, VATCost, GrandTotal);
                }
    
                itwWrapperList.add(itwWrapper);                
            }
        }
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
        Billing__c recordBilling = [SELECT Campaign__r.RecordType.Name FROM Billing__c WHERE Id = :recordId];
        SelectWrapper sw = new SelectWrapper(domain, '', recordBilling.Campaign__r.RecordType.Name);
        return sw;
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
        public String Name {get;set;}
        @AuraEnabled
        public String BillingRecordTypeName {get;set;}

        public SelectWrapper(String url, String Name, String BillingRecordTypeName) {
            this.url = url;
            this.Name = Name;
            this.BillingRecordTypeName = BillingRecordTypeName;
        }
    }

    public class newBillingDetailWrapper{
        @AuraEnabled
        public String lineNumber {get;set;}        
        @AuraEnabled
        public String TotalAgencyComm {get;set;}        
        @AuraEnabled
        public String Category {get;set;}        
        @AuraEnabled
        public String TotalAgencyComm_Foreign {get;set;}        
        @AuraEnabled
        public String Remarks {get;set;}
    }

    public class invoiceTemplateWrapper {
        @AuraEnabled
        public List<billingDetailWrapper> bdwList {get;set;}
        @AuraEnabled
        public String totalMediaCost {get;set;}
        @AuraEnabled
        public String GrandTotal {get;set;}
        @AuraEnabled
        public String VAT {get;set;}
        @AuraEnabled
        public String VATCost {get;set;}
        @AuraEnabled
        public String VATCost_Foreign {get;set;}
        @AuraEnabled
        public String totalMediaCost_Foreign {get;set;}
        @AuraEnabled
        public String GrandTotal_Foreign {get;set;}
        @auraEnabled
        public List<newBillingDetailWrapper> nbdwList {get;set;}

        public invoiceTemplateWrapper(){}
        public invoiceTemplateWrapper(List<newBillingDetailWrapper> nbdwList, String totalMediaCost, String VAT, String VATCost, String GrandTotal) {
            this.nbdwList = nbdwList;
            this.totalMediaCost = totalMediaCost;
            this.VAT = VAT;
            this.VATCost = VATCost;
            this.GrandTotal = GrandTotal;
        }
        public invoiceTemplateWrapper(List<newBillingDetailWrapper> nbdwList, String totalMediaCost, String VAT, String VATCost, String GrandTotal,
                                                                          String totalMediaCost_Foreign, String VATCost_Foreign, String GrandTotal_Foreign){
            this.nbdwList = nbdwList;
            this.totalMediaCost = totalMediaCost;
            this.VAT = VAT;
            this.VATCost = VATCost;
            this.GrandTotal = GrandTotal;
            this.totalMediaCost_Foreign = totalMediaCost_Foreign;
            this.VATCost_Foreign = VATCost_Foreign;
            this.GrandTotal_Foreign = GrandTotal_Foreign;
        }
        public invoiceTemplateWrapper(List<billingDetailWrapper> bdwList, String totalMediaCost, String VAT, String VATCost, String GrandTotal) {
            this.bdwList = bdwList;
            this.totalMediaCost = totalMediaCost;
            this.VAT = VAT;
            this.VATCost = VATCost;
            this.GrandTotal = GrandTotal;
        }
        public invoiceTemplateWrapper(List<billingDetailWrapper> bdwList, String totalMediaCost, String VAT, String VATCost, String GrandTotal,
                                                                          String totalMediaCost_Foreign, String VATCost_Foreign, String GrandTotal_Foreign){
            this.bdwList = bdwList;
            this.totalMediaCost = totalMediaCost;
            this.VAT = VAT;
            this.VATCost = VATCost;
            this.GrandTotal = GrandTotal;
            this.totalMediaCost_Foreign = totalMediaCost_Foreign;
            this.VATCost_Foreign = VATCost_Foreign;
            this.GrandTotal_Foreign = GrandTotal_Foreign;
        }
        public invoiceTemplateWrapper(String totalMediaCost, String VAT, String VATCost, String GrandTotal) {
            
            this.totalMediaCost = totalMediaCost;
            this.VAT = VAT;
            this.VATCost = VATCost;
            this.GrandTotal = GrandTotal;
        }
        public invoiceTemplateWrapper(String totalMediaCost, String VAT, String VATCost, String GrandTotal,
                                                                          String totalMediaCost_Foreign, String VATCost_Foreign, String GrandTotal_Foreign){
            
            this.totalMediaCost = totalMediaCost;
            this.VAT = VAT;
            this.VATCost = VATCost;
            this.GrandTotal = GrandTotal;
            this.totalMediaCost_Foreign = totalMediaCost_Foreign;
            this.VATCost_Foreign = VATCost_Foreign;
            this.GrandTotal_Foreign = GrandTotal_Foreign;
        }
    }

    public class billingDetailWrapper {
        @AuraEnabled
        public String mediaType {get;set;}
        @AuraEnabled
        public List<BillingDetail__c> bdListByType {get;set;}                
        @AuraEnabled
        public String agencyComm {get;set;}                     
        @AuraEnabled
        public String agencyComm_Foreign {get;set;}
        
        public billingDetailWrapper(){}
        public billingDetailWrapper(String mediaType, List<BillingDetail__c> bdListByType, String agencyComm, String agencyComm_Foreign
        ){
            this.mediaType = mediaType;
            this.bdListByType = bdListByType;
            this.agencyComm = agencyComm;
            this.agencyComm_Foreign = agencyComm_Foreign;            
        }
    }


}