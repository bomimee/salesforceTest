/**
 * @description       :
 * @author            : GeonSang.Park@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 01-20-2026
 * @last modified by  : JangJunHee
**/
public with sharing class QuotationPDFController {

    public List<planWrapper> itemPageList {get;set;}
    public String clientName {get;set;}
    public String engClientName {get;set;}
    public String campaignName {get;set;}
    public String clientAddress {get;set;}
    public String engClientAddress {get;set;}
    public String poNumber {get;set;}
    public String contactName {get;set;}
    public String strDate {get;set;}

    /** 2025.07.03 기존 bankInfo 는 그대로 쓰되 Billing - SelectedBankOption__c Field 로 제어
     *  public String bankInfo {get;set;}
    */
    public String selectedBankInfoOption {get;set;}
    public String bankInfo {get;set;}

    /** 2025.06.30 bankInfoHTML 추가 */
    public String bankInfoHTML {get;set;}

    public String TotalAmount {get;set;}
    public String PDFLogo {get;set;}
    public Boolean pagelayout {get;set;}
    public String estimateTitle {get;set;}
    public String optInSubject {get;set;}
    public String optInFooter {get;set;}
    public String defaultFooter {get;set;}
    public String isGoogleFooter {get;set;}
    public String clientContact {get;set;}

    public List<fieldWrapper> selectedField{get;set;}
    public List<String> selectedFields{get;set;}
    public List<String> selectedSortFields{get;set;}
    public List<planWrapper> mWrapper{get;set;}
    public List<MediaPlan__c> mpList{get;set;}
    public List<String> selectedLabels{get;set;}
    public Integer selectedLabelsSize{get;set;}
    public Integer mWrapperSize{get;set;}

    public Boolean forCurrency {get;set;}
    public Decimal exchangeRate {get;set;}
    public Decimal ForeignCurrencyRate {get;set;}
    public String ForeignCurrency {get;set;}
    public String ForeignCurrencySymbol {get;set;}

    public String totalMediaCost {get;set;}
    public String totalACAmount {get;set;}
    public String totalPlanAmount {get;set;}
    public String totalPlanAmount_f {get;set;}
    public String VAT {get;set;}
    public String totalIncludingTax {get;set;}
    public String totalIncludingTax_f {get;set;}
    public String grandTotal {get;set;}
    public String grandTotal_f {get;set;}
    public String mcAmountTotal {get;set;}
    public String mcAmountTotal_f {get;set;}
    public String clientTotal {get;set;}
    public String clientTotal_f {get;set;}

    public boolean isExport{get; set;}
    public Integer colspanNumber {get;set;}
    public Integer colspanNumberOtherClient {get;set;}
    public String xmlheader {get;set;}
    public String endfile{get;set;}
    public String logoImgURL{get;set;}    

    public Boolean optInClient {get;set;}
    public Boolean isNexusMedia {get;set;}
    public Boolean isEstimatePDF {get;set;}
    public Boolean isCustomField {get;set;}
    public Boolean IsLanguage {get;set;}
    public Boolean IsSharkninja {get;set;}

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

    private ApexPages.StandardController  controller;
    public QuotationPDFController(ApexPages.StandardController stdCon) {
        optInClient = false;
        isNexusMedia= false;
        isExport = false;
        Id qt_Id = apexpages.currentpage().getparameters().get('Id');
        forCurrency = false;
        selectedLabels = new List<String>();
        optInSubject = System.Label.OptIn_NexusMedia_Subject;
        optInFooter = System.Label.OptIn_NexusMedia;
        defaultFooter = System.Label.DefaultFooter;

        PDFDataWrapper pdfWrapper = setPDFData(qt_Id);
        itemPageList = pdfWrapper.planList;
        clientName = pdfWrapper.clientName;
        campaignName = pdfWrapper.campaignName;
        clientAddress = pdfWrapper.clientAddress;
        poNumber = pdfWrapper.poNumber;
        clientContact = '';

        // contactName = pdfWrapper.contactName;
        strDate = pdfWrapper.strDate;
        TotalAmount = pdfWrapper.TotalAmount;
        PDFLogo = pdfWrapper.PDFLogo;
        mWrapper = new List<planWrapper>();


        List<String> args = new String[]{'0','number','###,###,##0'};
        List<Estimate__c> es = [SELECT SelectedFields__c, ForCurrency__c, Campaign__r.Currency__r.Name , pageLayout__c,Campaign__r.Client__c, PDF_Title__c, selectedClientContact__c,
                                        sortSelectFields__c, Employee__c, Employee__r.Name, Employee__r.Email__c, Campaign__r.Owner.Email, Campaign__r.Owner.IsActive, TaxRate__c, VAT__c,
                                        Campaign__r.Client__r.Opt_In__c, Campaign__r.Client__r.MSALanguage__c, Campaign__r.Client__r.Footer_Text__c, Campaign__r.Client__r.IsEstimatePDF__c,
                                        Campaign__r.Product__r.IsEstimatePDF__c , IsBankInfo__c, Campaign__r.Client__r.BankInfo__c, IsLanguage__c, Campaign__r.Client__r.English_Address__c,                                        
                                        Campaign__r.Client__r.English_Name__c, PDF_Field1__c, PDF_Field_Value1__c, PDF_Field2__c, PDF_Field_Value2__c, PDF_Field3__c, PDF_Field_Value3__c, 
                                        PDF_Field4__c, PDF_Field_Value4__c, PDF_Field5__c, PDF_Field_Value5__c, PDF_Field6__c, PDF_Field_Value6__c, PDF_Field7__c, PDF_Field_Value7__c, 
                                        PDF_Field8__c, PDF_Field_Value8__c, IsSharkninja__c, Campaign__r.Currency__r.Currency_Symbol__c, SelectedBankOption__c , SelectedVendorBank__r.BankInfo__c ,
                                        Campaign__r.Client__r.Estimate_Footer_Text__c,  Campaign__r.Client__r.Estimate_Opt_In_Footer_On_Off__c
                                FROM Estimate__c
                                WHERE Id =:qt_Id];
        isEstimatePDF = es[0].Campaign__r.Product__r.IsEstimatePDF__c;
        IsLanguage = es[0].IsLanguage__c;
        IsSharkninja = es[0].IsSharkninja__c;
        engClientAddress = es[0].Campaign__r.Client__r.English_Address__c != null ? es[0].Campaign__r.Client__r.English_Address__c : '';
        engClientName = es[0].Campaign__r.Client__r.English_Name__c != null ? es[0].Campaign__r.Client__r.English_Name__c : '';
        ForeignCurrencySymbol = es[0].Campaign__r.Currency__r.Currency_Symbol__c;
        if(es[0].IsBankInfo__c){

            /** 2025.07.09 bankInfo 기본값 'none' 추가 
            *   selectedBankInfoOption 으로 Client와 Vendor로 구분
            */
            bankInfo = 'none';
            selectedBankInfoOption = es[0].SelectedBankOption__c;

            if(selectedBankInfoOption == 'Client' || selectedBankInfoOption == null){
                bankInfo = es[0].Campaign__r.Client__r.BankInfo__c; 
            }else if(selectedBankInfoOption == 'Vendor' && es[0].SelectedVendorBank__r.BankInfo__c != null){
                bankInfo = es[0].SelectedVendorBank__r.BankInfo__c;
            }

            if(bankInfo != 'none'){
                List<PDF_BankInfo__mdt> bankInfoMetaList = [
                    SELECT MasterLabel, DeveloperName, Info_HTML__c
                    FROM PDF_BankInfo__mdt
                    WHERE MasterLabel = :bankInfo
                ];

                if(bankInfoMetaList.size() == 1) bankInfoHTML = bankInfoMetaList[0].Info_HTML__c;
            }
        }else{
            BankInfo = 'none';
        }
        optInClient = es[0].Campaign__r.Client__r.Opt_In__c;
        if (optInClient) optInClient = es[0].Campaign__r.Client__r.Estimate_Opt_In_Footer_On_Off__c;
            
        
        isGoogleFooter = es[0].Campaign__r.Client__r.Estimate_Footer_Text__c != null ? es[0].Campaign__r.Client__r.Estimate_Footer_Text__c : '';
        if(es[0].Employee__c != null){
            contactName = es[0].Employee__r.Email__c;
        }else{
            if(es[0].Campaign__r.Owner.IsActive){
                contactName = es[0].Campaign__r.Owner.Email;
            }else{
                contactName = '';
            }
        }

        // Estimate Client Contact 추가
        if (es[0].selectedClientContact__c != null && es[0].selectedClientContact__c != '') {
            List<String> selectedContactIds = es[0].selectedClientContact__c.split(',');
            Map<Id, Contact> contactMap = new Map<Id, Contact>([SELECT Id, Name, Email FROM Contact WHERE Id IN :selectedContactIds]);

            for (String selectedId : selectedContactIds) {
                if (contactMap.containsKey(selectedId)) {
                    Contact con = contactMap.get(selectedId);
                    if (con != null && con.Email != null) {
                        System.debug('clientContact ::: '+ clientContact);
                        clientContact += con.Email + ', ';
                    }
                }
            }
        }
        if(String.isNotBlank(clientContact)){
            clientContact = clientContact.removeEnd(', ');
            System.debug('clientContact ::: '+ clientContact);
        }
        if(es[0].pageLayout__c){
            pagelayout = true;
        }else{
            pagelayout = false;
        }

        // Custom Field 조정 구간
        if(String.isNotBlank(es[0].PDF_Field1__c) || String.isNotBlank(es[0].PDF_Field2__c) || String.isNotBlank(es[0].PDF_Field3__c) || String.isNotBlank(es[0].PDF_Field4__c) || 
        String.isNotBlank(es[0].PDF_Field5__c) || String.isNotBlank(es[0].PDF_Field6__c) || String.isNotBlank(es[0].PDF_Field7__c) || String.isNotBlank(es[0].PDF_Field8__c) || 
        String.isNotBlank(es[0].PDF_Field_Value1__c) || String.isNotBlank(es[0].PDF_Field_Value2__c) || String.isNotBlank(es[0].PDF_Field_Value3__c) || String.isNotBlank(es[0].PDF_Field_Value4__c) || 
        String.isNotBlank(es[0].PDF_Field_Value5__c) || String.isNotBlank(es[0].PDF_Field_Value6__c) || String.isNotBlank(es[0].PDF_Field_Value7__c) || String.isNotBlank(es[0].PDF_Field_Value8__c)){
            isCustomField = true;
            if(es[0].PDF_Field1__c == 'Client Contact' && es[0].PDF_Field1__c != null){
                fieldName1 = es[0].PDF_Field1__c;
                fieldValue1 = clientContact != null ? clientContact : null;
            }else if(es[0].PDF_Field1__c != 'Client Contact' && es[0].PDF_Field1__c != null){
                fieldName1 = es[0].PDF_Field1__c != null ? es[0].PDF_Field1__c : null;
                fieldValue1 = es[0].PDF_Field_Value1__c != null ? es[0].PDF_Field_Value1__c : null;
            }
            if(es[0].PDF_Field2__c == 'Client Contact' && es[0].PDF_Field2__c != null){
                fieldName2 = es[0].PDF_Field2__c;
                fieldValue2 = clientContact != null ? clientContact : null;
            }else if(es[0].PDF_Field2__c != 'Client Contact' && es[0].PDF_Field2__c != null){
                fieldName2 = es[0].PDF_Field2__c != null ? es[0].PDF_Field2__c : null;
                fieldValue2 = es[0].PDF_Field_Value2__c != null ? es[0].PDF_Field_Value2__c : null;
            }
            if(es[0].PDF_Field3__c == 'Client Contact' && es[0].PDF_Field3__c != null){
                fieldName3 = es[0].PDF_Field3__c;
                fieldValue3 = clientContact != null ? clientContact : null;
            }else if(es[0].PDF_Field3__c != 'Client Contact' && es[0].PDF_Field3__c != null){
                fieldName3 = es[0].PDF_Field3__c != null ? es[0].PDF_Field3__c : null;
                fieldValue3 = es[0].PDF_Field_Value3__c != null ? es[0].PDF_Field_Value3__c : null;
            }
            if(es[0].PDF_Field4__c == 'Client Contact' && es[0].PDF_Field4__c != null){
                fieldName4 = es[0].PDF_Field4__c;
                fieldValue4 = clientContact != null ? clientContact : null;
            }else if(es[0].PDF_Field4__c != 'Client Contact' && es[0].PDF_Field4__c != null){
                fieldName4 = es[0].PDF_Field4__c != null ? es[0].PDF_Field4__c : null;
                fieldValue4 = es[0].PDF_Field_Value4__c != null ? es[0].PDF_Field_Value4__c : null;
            }
            if(es[0].PDF_Field5__c == 'Client Contact' && es[0].PDF_Field5__c != null){
                fieldName5 = es[0].PDF_Field5__c;
                fieldValue5 = clientContact != null ? clientContact : null;
            }else if(es[0].PDF_Field5__c != 'Client Contact' && es[0].PDF_Field5__c != null){
                fieldName5 = es[0].PDF_Field5__c != null ? es[0].PDF_Field5__c : null;
                fieldValue5 = es[0].PDF_Field_Value5__c != null ? es[0].PDF_Field_Value5__c : null;
            }
            if(es[0].PDF_Field6__c == 'Client Contact' && es[0].PDF_Field6__c != null){
                fieldName6 = es[0].PDF_Field6__c;
                fieldValue6 = clientContact != null ? clientContact : null;
            }else if(es[0].PDF_Field6__c != 'Client Contact' && es[0].PDF_Field6__c != null){
                fieldName6 = es[0].PDF_Field6__c != null ? es[0].PDF_Field6__c : null;
                fieldValue6 = es[0].PDF_Field_Value6__c != null ? es[0].PDF_Field_Value6__c : null;
            }
            if(es[0].PDF_Field7__c == 'Client Contact' && es[0].PDF_Field7__c != null){
                fieldName7 = es[0].PDF_Field7__c;
                fieldValue7 = clientContact != null ? clientContact : null;
            }else if(es[0].PDF_Field7__c != 'Client Contact' && es[0].PDF_Field7__c != null){
                fieldName7 = es[0].PDF_Field7__c != null ? es[0].PDF_Field7__c : null;
                fieldValue7 = es[0].PDF_Field_Value7__c != null ? es[0].PDF_Field_Value7__c : null;
            }
            if(es[0].PDF_Field8__c == 'Client Contact' && es[0].PDF_Field8__c != null){
                fieldName8 = es[0].PDF_Field8__c;
                fieldValue8 = clientContact != null ? clientContact : null;
            }else if(es[0].PDF_Field8__c != 'Client Contact' && es[0].PDF_Field8__c != null){
                fieldName8 = es[0].PDF_Field8__c != null ? es[0].PDF_Field8__c : null;
                fieldValue8 = es[0].PDF_Field_Value8__c != null ? es[0].PDF_Field_Value8__c : null;
            }
        }


        String selectedValue = '';
        String sortValue =  '';

        selectedValue = es[0].SelectedFields__c;

        sortValue = es[0].sortSelectFields__c;
        
        selectedFields = selectedValue.split(',');
        selectedFields.add(0, 'Media_Name_MSA__c');
        String newSelectedValue = '';
        if(isEstimatePDF){
            for(String field : selectedFields){
                if(field != 'Media_Cost__c' && field != 'AgencyCommission__c' && field != 'Media_Name_MSA__c'){
                    newSelectedValue += field +',';
                }
            }
            selectedFields = newSelectedValue.split(',');
            selectedFields.add(0, 'Media_Name_MSA__c');
            System.debug(selectedFields);
            selectedValue = newSelectedValue.removeEnd(',');
        }
        estimateTitle = es[0].PDF_Title__c == null ? 'Estimate' : es[0].PDF_Title__c;
        Apexpages.currentPage().getHeaders().put('content-disposition', 'inline; filename='+estimateTitle+'.pdf');
        String soqlSelectedValue = selectedValue.replace(',', ', ');
        System.debug('soqlSelectedValue : ' + soqlSelectedValue);
        String strSql = 'SELECT';
        strSql += '\n ' + soqlSelectedValue;
        strSql += '\n  , MediaNet__c, Description__c ,Media_Name_MSA__c, CTC__c, GrossCost_Formula__c, AgencyCommission_Formula__c, MediaCommission_FM__c';
        if(isEstimatePDF){
            strSql += '\n   , Media_Cost__c, AgencyCommission__c';
        }
        strSql += '\n  , Media__r.Media_Type__r.ViewType__c';
        // GrossCost__c , AgencyCommission__c, CTC__c,Description__c ,';
        strSql += '\n  , Campaign__r.ExchangeRate__c, Campaign__r.ForeignCurrencyRate__c, Estimate__r.TaxRate__c, Campaign__r.Currency__r.Name, MediaSubtype__c, Row_Order__c ';
        if(es[0].ForCurrency__c){
            forCurrency = true;
            strSql += '\n , Cost_for_foreign_currency__c';
        } else {
            forCurrency = false;
        }
        strSql += '\n FROM';
        strSql += '\n MediaPlan__c';
        strSql += '\n WHERE';
        strSql += '\n Estimate__c =:qt_Id';
        strSql += '\n ORDER BY Row_Order__c ASC , ';
        strSql += sortValue;        
        // RQ 876 행 순서 조정 문의
        // if(String.isBlank(sortValue)){
        //     strSql += '\n ORDER BY Name Desc ';
        // }else{
        //     strSql += '\n ORDER BY Name Desc, ';
        //     strSql += sortValue;
        // }

        System.debug(strSql);
        List<MediaPlan__c> mediaList = Database.query(strSql);
        ForeignCurrency = mediaList[0].Campaign__r.Currency__r.Name;
        
        Map<String, Schema.SObjectField> mfields = Schema.MediaPlan__c.SObjectType.getDescribe().fields.getMap();
        for(String field : selectedFields){
            Schema.DescribeFieldResult fieldResult = mfields.get(field).getDescribe();
            selectedLabels.add(fieldResult.getLabel());
        }
        // selectedLabels.add('Media Net');
        if(isEstimatePDF){
            selectedLabels.add('Media Cost');
            selectedLabels.add('AC Amount');
        }
        selectedLabels.add('Client Total Cost');
        if(forCurrency){
            selectedLabels.add('Cost for foreign currency');
        }
        selectedLabels.add('Remark');
        if(isEstimatePDF){
            colspanNumberOtherClient = selectedLabels.size() - 4;
        }
        colspanNumber = selectedLabels.size() - 2;
        selectedLabelsSize = selectedLabels.size();
        if(forCurrency){
            colspanNumber = colspanNumber - 1;
            if(isEstimatePDF){
                colspanNumberOtherClient = colspanNumberOtherClient -1;
            }
        }
        Decimal mTotal = 0;
        Decimal acTotal = 0;
        Decimal total = 0;
        Decimal total_f = 0;
        Decimal totalInTax = 0;
        Decimal VATCostDecimal = 0;
        Decimal VATCostDecimalAC = 0;
        Decimal VATCostDecimalGC = 0;
        Decimal VATCostDecimal_f = 0;
        Decimal gTotal = 0;
        Decimal gTotal_f = 0;
        Decimal mcTotal = 0;
        Decimal mcTotal_f = 0;
        MediaViewType__mdt mvt = [SELECT DeveloperName, Label, ViewType__c, Prop_Media__c FROM MediaViewType__mdt WHERE Label=:'Nexus'];
        // MediaViewType__mdt.getAll();
        System.debug('mvt:::' + mvt);
        for(MediaPlan__c media : mediaList){
            String taxString = media.Estimate__r.TaxRate__c == null ? '0' : media.Estimate__r.TaxRate__c;
            if(media.MediaSubtype__c == 'Penalty' || media.MediaSubtype__c == 'Media Incentive'){
                taxString = '0';
            }
            Decimal tax = Decimal.valueOf(taxString);

            if(media.Media__r.Media_Type__r.ViewType__c == mvt.ViewType__c){
                isNexusMedia = true;
            }
            if(media.Campaign__r.ExchangeRate__c != null){
                exchangeRate = media.Campaign__r.ExchangeRate__c;
            }else {
                exchangeRate = 1;
            }
            if(media.Campaign__r.ForeignCurrencyRate__c != null){
                ForeignCurrencyRate = media.Campaign__r.ForeignCurrencyRate__c;
            }else {
                ForeignCurrencyRate = 1;
            }
            Decimal ctc = media.CTC__c ==null ? 0 : media.CTC__c;
            Decimal totalCost_f = ctc * exchangeRate;
            totalCost_f = totalCost_f.setScale(2, RoundingMode.HALF_UP);
            planWrapper pWrap = new planWrapper();
            pWrap.plan = media;
            if(isEstimatePDF){
                pWrap.mediaCost = String.format(CommonUtils.nullToZero(media.Media_Cost__c).format(), args);
                pWrap.agencyComm = String.format(CommonUtils.nullToZero(media.AgencyCommission__c).format(), args);
            }
            pWrap.totalCost = String.format(ctc.format(),args);
            pWrap.totalCost_Foreign = String.format(totalCost_f.format(), args);
            if (media.Description__c == null) {
                pWrap.descript = '';
            }else{
                // Integer count = 0;
                // for (Integer i = 0; i < media.Description__c.length(); i++) {
                //     if (media.Description__c.charAt(i) == 32) {
                //         count = 0;
                //     } else {
                //         if (count == 5 ) {
                //             media.Description__c = media.Description__c.substring(0, i) + ' ' + media.Description__c.substring(i);
                //             count = 0;
                //         } else {
                //             count++;
                //         }
                //     }
                // }
                pWrap.descript = media.Description__c;
            }
            mWrapper.add(pWrap);
            if(isEstimatePDF){
                mTotal += CommonUtils.nullToZero(media.Media_Cost__c);
                acTotal += CommonUtils.nullToZero(media.AgencyCommission__c);
            }
            mcTotal += media.MediaCommission_FM__c;
            mcTotal_f += media.MediaCommission_FM__c * exchangeRate;
            mcTotal_f = mcTotal_f.setScale(2, RoundingMode.HALF_UP);
            total += ctc;
            total_f += ctc * exchangeRate;
            VATCostDecimal_f += ((ctc * exchangeRate) * (tax / 100)).setScale(2,RoundingMode.HALF_UP);
            total_f = total_f.setScale(2, RoundingMode.HALF_UP);
            
            VATCostDecimalAC += (media.AgencyCommission_Formula__c * (tax / 100)).setScale(0, RoundingMode.HALF_UP);
            System.debug('VATCostDecimalAC:: ' + VATCostDecimalAC);
            VATCostDecimalGC += (media.GrossCost_Formula__c * (tax / 100)).setScale(0, RoundingMode.HALF_UP);
            System.debug('VATCostDecimalGC:: ' + VATCostDecimalGC);
            
            VATCostDecimal += (media.AgencyCommission_Formula__c * (tax / 100)).setScale(0, RoundingMode.HALF_UP).setScale(0, RoundingMode.HALF_UP);
            System.debug('VAT AC1::' + media.AgencyCommission_Formula__c + ' tax ' + (tax / 100));
            System.debug('VAT AC2::' + (media.AgencyCommission_Formula__c * (tax / 100)).setScale(0, RoundingMode.HALF_UP));
            System.debug('VAT AC3::' + (media.AgencyCommission_Formula__c * (tax / 100)).setScale(0, RoundingMode.HALF_UP).setScale(0, RoundingMode.HALF_UP));            
            VATCostDecimal += (media.GrossCost_Formula__c * (tax / 100)).setScale(0, RoundingMode.HALF_UP).setScale(0, RoundingMode.HALF_UP);            
            System.debug('VAT GC1::' + media.GrossCost_Formula__c + ' tax ' + (tax / 100));
            System.debug('VAT GC2::' + (media.GrossCost_Formula__c * (tax / 100)).setScale(0, RoundingMode.HALF_UP));
            System.debug('VAT GC3::' + (media.GrossCost_Formula__c * (tax / 100)).setScale(0, RoundingMode.HALF_UP).setScale(0, RoundingMode.HALF_UP));

            System.debug('VATCostDecimal::' + VATCostDecimal);
        }
        
        if(es[0].VAT__c != null){
            VATCostDecimal = es[0].VAT__c;
        }else{
            // VATCostDecimal = VATCostDecimalAC + VATCostDecimalGC;
            // System.debug('VATCostDecimal:: ' + VATCostDecimal);
            // VATCostDecimal = VATCostDecimal.setScale(0, RoundingMode.FLOOR);
        }
        System.debug('VATCostDecimal:: ' + (VATCostDecimalAC + VATCostDecimalGC).setScale(0, RoundingMode.FLOOR));
        System.debug('VATCostDecimal:: ' + VATCostDecimal);        
        
        mWrapperSize = mWrapper.size();
        if(isEstimatePDF){
            totalMediaCost = String.format(mTotal.format(), args);
            totalACAmount = String.format(acTotal.format(), args);
        }
        String taxString = es[0].TaxRate__c == null ? '0' : es[0].TaxRate__c;
        VAT = taxString;
        Decimal tax = Decimal.valueOf(taxString);
        // VATCostDecimal_f = total_f * (tax / 100);
        // VATCostDecimal_f = VATCostDecimal_f.setScale(2,RoundingMode.HALF_UP);
        gTotal = total + VATCostDecimal;
        gTotal_f = total_f + VATCostDecimal_f;
        gTotal_f = gTotal_f.setScale(2,RoundingMode.HALF_UP);
        totalPlanAmount = String.format(total.format(),args);
        totalPlanAmount_f = String.format(total_f.format(),args);
        totalIncludingTax = String.format(VATCostDecimal.format(),args);
        System.debug('totalIncludingTax:: ' + totalIncludingTax);
        totalIncludingTax_f = String.format(VATCostDecimal_f.format(),args);
        System.debug('totalIncludingTax_f:: ' + totalIncludingTax_f);
        grandTotal = String.format(gTotal.format(),args);
        grandTotal_f = String.format(gTotal_f.format(),args);
        mcAmountTotal = String.format(mcTotal.format(),args);
        mcAmountTotal_f = String.format(mcTotal_f.format(),args);
        Decimal sharkninjaCost = gTotal - mcTotal;
        Decimal sharkninjaCost_f = gTotal_f - mcTotal_f;
        clientTotal = String.format(sharkninjaCost.format(), args);
        clientTotal_f = String.format(sharkninjaCost_f.format(), args);

        String logoUrl = 'https://wppmediakorea--full.sandbox.file.force.com/sfc/dist/version/download/?oid=00D0T0000008mtI&ids='; //샌박
        // String logoUrl = 'https://groupmkoreainc.file.force.com/sfc/dist/version/download/?oid=00D2w00000O1Mjx&ids='; // 운영
        if(PDFLogo == null){
            logoUrl += '0680T0000026WdZ&d=%2Fa%2F0T0000004vPq%2FRW2k.16SJf5rFzp5TVDtP1n4TEc4fyRgCL_iROCMeYM&asPdf=false'; // 샌박
            // logoUrl += '0682w00000X9hfL&d=%2Fa%2F2w000000bdQc%2FCQ3DYYXLUWxA0FH.qCkh4KqTHisUXlMTXihq1eMYTng&asPdf=false'; // 운영
        }else if(PDFLogo == 'GroupM'){
            logoUrl += '0680T0000026WdZ&d=%2Fa%2F0T0000004vPq%2FRW2k.16SJf5rFzp5TVDtP1n4TEc4fyRgCL_iROCMeYM&asPdf=false'; // 샌박
            // logoUrl += '0682w00000X9hfL&d=%2Fa%2F2w000000bdQc%2FCQ3DYYXLUWxA0FH.qCkh4KqTHisUXlMTXihq1eMYTng&asPdf=false'; // 운영
        }else if(PDFLogo == 'ESSENCEMEDIACOM'){
            logoUrl += '0680T0000026WdW&d=%2Fa%2F0T0000004vQ0%2FElYFbFOTveZDoFboRYFnI.ImRUzseiSm81GHjsiG97A&asPdf=false'; // 샌박
            // logoUrl += '0682w00000X9hfG&d=%2Fa%2F2w000000bdQO%2FUiq26yvjdsT2jmwVTtEJwZg9fzbE.EDrYw4k_0n78_E&asPdf=false'; // 운영
        }else if(PDFLogo == 'MINDSHARE'){
            logoUrl += '0680T0000026WdU&d=%2Fa%2F0T0000004vQA%2FrqNHxePPTILlfx_897wXGHWnCQQ_HlcXjgQB_ZQXg4E&asPdf=false'; // 샌박
            // logoUrl += '0682w00000X9hfM&d=%2Fa%2F2w000000bdQS%2F1rkgQJDJGABj5MJFvcFQc7V0q7eur_r7vo5QQfeuMHA&asPdf=false'; // 운영
        }else if(PDFLogo == 'WAVEMAKER'){
            logoUrl += '0680T0000026Wde&d=%2Fa%2F0T0000004vPl%2FkFi_w9Y.H1LS2rvwhEfHeEIipoU47AWOg6O3A52s7wY&asPdf=false'; // 샌박
            // logoUrl += '0682w00000X9hfW&d=%2Fa%2F2w000000bdQI%2F2MDbT6bpt7fq3T40YgTjlRXW0g7_3aIEw3P3P92n3ng&asPdf=false'; // 운영
        }else{
            logoUrl += '0680T0000026WdV&d=%2Fa%2F0T0000004vQ5%2F810r4ZEY9SHLWY4FVFe04d1mOeBx6zi6CJuNBk06pM8&asPdf=false'; // 샌박
            // logoUrl += '0682w00000X9hfQ&d=%2Fa%2F2w000000bdQX%2F4iaQAbD8kMCdpgUNyy5HfwYS2s0egwrEstKxfvjIibM&asPdf=false'; // 운영
        }
        logoImgURL = logoUrl;
        System.debug(logoImgURL);

        System.debug('bankInfo ::: ' + bankInfo);
    }

    public QuotationPDFController() {
        isExport = false;
        Id qt_Id = apexpages.currentpage().getparameters().get('Id');
        forCurrency = false;
        selectedLabels = new List<String>();
        optInSubject = System.Label.OptIn_NexusMedia_Subject;
        optInFooter = System.Label.OptIn_NexusMedia;
        defaultFooter = System.Label.DefaultFooter;

        PDFDataWrapper pdfWrapper = setPDFData(qt_Id);
        itemPageList = pdfWrapper.planList;
        clientName = pdfWrapper.clientName;
        campaignName = pdfWrapper.campaignName;
        clientAddress = pdfWrapper.clientAddress;
        poNumber = pdfWrapper.poNumber;
        contactName = pdfWrapper.contactName;
        strDate = pdfWrapper.strDate;
        TotalAmount = pdfWrapper.TotalAmount;
        PDFLogo = pdfWrapper.PDFLogo;
        mWrapper = new List<planWrapper>();


        List<String> args = new String[]{'0','number','###,###,##0'};
        List<Estimate__c> es = [SELECT SelectedFields__c, ForCurrency__c, Campaign__r.Currency__r.Name , pageLayout__c,Campaign__r.Client__c, PDF_Title__c, sortSelectFields__c
                                FROM Estimate__c
                                WHERE Id =:qt_Id];



        if(es[0].pageLayout__c){
            pagelayout = true;
        }else{
            pagelayout = false;
        }
        String selectedValue = '';
        String sortValue =  '';

        selectedValue = es[0].SelectedFields__c;
        sortValue = es[0].sortSelectFields__c;

        selectedFields = selectedValue.split(',');

        estimateTitle = es[0].PDF_Title__c == null ? 'Estimate' : es[0].PDF_Title__c;
        Apexpages.currentPage().getHeaders().put('content-disposition', 'inline; filename='+estimateTitle+'.pdf');
        String soqlSelectedValue = selectedValue.replace(',', ', ');
        String strSql = 'SELECT';
        strSql += '\n ' + soqlSelectedValue;
        strSql += '\n  , MediaNet__c, Description__c , CTC__c , GrossCost_Formula__c, AgencyCommission_Formula__c ,';
        // GrossCost__c , AgencyCommission__c, CTC__c,Description__c ,';
        strSql += '\n  Campaign__r.ExchangeRate__c, Campaign__r.ForeignCurrencyRate__c, Estimate__r.TaxRate__c, Campaign__r.Currency__r.Name, MediaSubtype__c';
        if(es[0].ForCurrency__c){
            forCurrency = true;
            strSql += '\n , Cost_for_foreign_currency__c';
        } else {
            forCurrency = false;
        }
        strSql += '\n FROM';
        strSql += '\n MediaPlan__c';
        strSql += '\n WHERE';
        strSql += '\n Estimate__c =:qt_Id';
        strSql += '\n ORDER BY ';
        strSql += sortValue;

        System.debug(strSql);
        List<MediaPlan__c> mediaList = Database.query(strSql);

        ForeignCurrency = mediaList[0].Campaign__r.Currency__r.Name;
        Map<String, Schema.SObjectField> mfields = Schema.MediaPlan__c.SObjectType.getDescribe().fields.getMap();
        for(String field : selectedFields){
            Schema.DescribeFieldResult fieldResult = mfields.get(field).getDescribe();
            selectedLabels.add(fieldResult.getLabel());
        }
        // selectedLabels.add('Media Net');
        // selectedLabels.add('Gross Cost');
        // selectedLabels.add('AC Amount');
        selectedLabels.add('Client Total Cost');
        if(forCurrency){
            selectedLabels.add('Cost for foreign currency');
        }
        selectedLabels.add('Remark');
        colspanNumber = selectedLabels.size() - 2;
        selectedLabelsSize = selectedLabels.size();
        if(forCurrency){
            colspanNumber = colspanNumber - 1;
        }
        Decimal total = 0;
        Decimal total_f = 0;
        Decimal totalInTax = 0;
        Decimal VATCostDecimal = 0;
        Decimal VATCostDecimalAC = 0;
        Decimal VATCostDecimalGC = 0;
        Decimal VATCostDecimal_f = 0;
        Decimal gTotal = 0;
        Decimal gTotal_f = 0;
        Decimal mcTotal = 0;
        Decimal mcTotal_f = 0;
        for(MediaPlan__c media : mediaList){
            String taxString = media.Estimate__r.TaxRate__c == null ? '0' : media.Estimate__r.TaxRate__c;
            if(media.MediaSubtype__c == 'Penalty' || media.MediaSubtype__c == 'Media Incentive'){
                taxString = '0';
            }
            Decimal tax = Decimal.valueOf(taxString);

            if(media.Campaign__r.ExchangeRate__c != null){
                exchangeRate = media.Campaign__r.ExchangeRate__c;
            }else {
                exchangeRate = 1;
            }
            if(media.Campaign__r.ForeignCurrencyRate__c != null){
                ForeignCurrencyRate = media.Campaign__r.ForeignCurrencyRate__c;
            }else {
                ForeignCurrencyRate = 1;
            }

            Decimal totalCost_f = media.CTC__c * exchangeRate;
            totalCost_f = totalCost_f.setScale(2, RoundingMode.HALF_UP);
            planWrapper pWrap = new planWrapper();
            pWrap.plan = media;
            // pWrap.grossCost = String.format(CommonUtils.nullToZero(media.GrossCost__c).format(), args);
            // pWrap.agencyComm = String.format(media.AgencyCommission__c.format(), args);
            pWrap.totalCost = String.format(media.CTC__c.format(),args);
            pWrap.totalCost_Foreign = String.format(totalCost_f.format(), args);
            if (media.Description__c == null) {
                pWrap.descript = '';
            }else{
                // Integer count = 0;
                // for (Integer i = 0; i < media.Description__c.length(); i++) {
                //     if (media.Description__c.charAt(i) == 32) {
                //         count = 0;
                //     } else {
                //         if (count == 5 ) {
                //             media.Description__c = media.Description__c.substring(0, i) + ' ' + media.Description__c.substring(i);
                //             count = 0;
                //         } else {
                //             count++;
                //         }
                //     }
                // }
                pWrap.descript = media.Description__c;
            }
            mWrapper.add(pWrap);
            
            total += media.CTC__c;
            total_f += media.CTC__c * exchangeRate;
            VATCostDecimal_f += ((media.CTC__c * exchangeRate) * (tax / 100)).setScale(2,RoundingMode.HALF_UP);
            total_f = total_f.setScale(2, RoundingMode.HALF_UP);
            
            VAT = taxString;
            VATCostDecimalAC += media.AgencyCommission_Formula__c;
            VATCostDecimal += (media.AgencyCommission_Formula__c * (tax / 100)).setScale(0, RoundingMode.HALF_UP);
            System.debug('VATCostDecimalAC:: ' + VATCostDecimalAC);
            VATCostDecimalGC += media.GrossCost_Formula__c;
            VATCostDecimal += (media.GrossCost_Formula__c * (tax / 100)).setScale(0, RoundingMode.HALF_UP);
            System.debug('VATCostDecimalGC:: ' + VATCostDecimalGC);
            // VATCostDecimal = VATCostDecimalAC + VATCostDecimalGC;
            // VATCostDecimal = (VATCostDecimal * (tax / 100)).setScale(0, RoundingMode.HALF_UP);
            // VATCostDecimal_f = total_f * (tax / 100);
            // VATCostDecimal_f = VATCostDecimal_f.setScale(2,RoundingMode.HALF_UP);
            gTotal = total + VATCostDecimal;
            gTotal_f = total_f + VATCostDecimal_f;
            gTotal_f = gTotal_f.setScale(2,RoundingMode.HALF_UP);

        }
        System.debug('mWrapper : ' + mWrapper.size());
        mWrapperSize = mWrapper.size();

        totalPlanAmount = String.format(total.format(),args);
        System.debug(totalPlanAmount);
        totalPlanAmount_f = String.format(total_f.format(),args);
        System.debug(totalPlanAmount_f);
        totalIncludingTax = String.format(VATCostDecimal.format(),args);
        System.debug(totalIncludingTax);
        totalIncludingTax_f = String.format(VATCostDecimal_f.format(),args);
        System.debug(totalIncludingTax_f);
        grandTotal = String.format(gTotal.format(),args);
        System.debug(grandTotal);
        grandTotal_f = String.format(gTotal_f.format(),args);
        System.debug(grandTotal_f);
        xmlheader ='<?xml version="1.0"?><?mso-application progid="Excel.Sheet"?>';
    }

    @auraEnabled
    public static SelectWrapper getInit(String recordId){
        Estimate__c est = [SELECT Id, Status__c, SelectedFields__c, Campaign__r.Client__c FROM Estimate__c WHERE Id = :recordId];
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
        if(est.Status__c == 'Draft') {
            Id loginUserId = UserInfo.getUserId();
            List<Client__c> clList = [SELECT Id, QuotationSelectedFields__c FROM Client__c WHERE Id =:est.Campaign__r.Client__c];
            String selectedValue = '';
            if(clList.size() > 0 && clList[0].QuotationSelectedFields__c != null){
                selectedValue = clList[0].QuotationSelectedFields__c;
            }else{
                selectedValue = est.SelectedFields__c;
            }
            if(selectedValue != est.SelectedFields__c) {
                est.SelectedFields__c = selectedValue;
                update est;
            }
        }
        SelectWrapper sw = new SelectWrapper(domain, est.Status__c);
        return sw;
    }

    @auraEnabled
    public static Map<String, List<fieldWrapper>> getContactOptionByRec(String recordId) {
        system.debug('recordId : ' + recordId);
        List<Estimate__c> estimateInfo = [SELECT Id, selectedClientContact__c, ClientId__c FROM Estimate__c WHERE Id = :recordId];
        List<String> contactIdList = new List<String>();
        Set<Id> estimateClientIds = new Set<Id>();
        Set<Id> clientProductIds = new Set<Id>();

        if (!estimateInfo.isEmpty()) {
            estimateClientIds.add(estimateInfo[0].ClientId__c);
            if (estimateInfo[0].selectedClientContact__c != null && estimateInfo[0].selectedClientContact__c != '') {
                contactIdList = estimateInfo[0].selectedClientContact__c.split(',');
            }

            List<Product__c> productInfo = [SELECT Id, Name FROM Product__c WHERE Client__c IN :estimateClientIds];
            if (!productInfo.isEmpty()) {
                for (Product__c prd : productInfo) {
                    clientProductIds.add(prd.Id);
                }
            }
        }

        System.debug('contactIdList:::' + contactIdList);
        System.debug('clientProductIds:::' + clientProductIds);

        List<Contact> clientContacts = [SELECT Id, Name, Email FROM Contact WHERE Client__c IN :estimateClientIds OR Product__c IN :clientProductIds];
        List<fieldWrapper> ableContacts = new List<fieldWrapper>();
        List<fieldWrapper> selectedContacts = new List<fieldWrapper>();
        Map<Id, fieldWrapper> contactMap = new Map<Id, fieldWrapper>();

        Set<String> emailSet = new Set<String>();
        if (clientContacts != null && clientContacts.size() > 0) {
            for (Contact con : clientContacts) {
                if (con.Email != null && !emailSet.contains(con.Email)) {
                    fieldWrapper able = new fieldWrapper(con.Name, con.Id);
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

        Map<String, List<fieldWrapper>> dualListMap = new Map<String, List<fieldWrapper>>();
        dualListMap.put('ableOption', ableContacts);
        dualListMap.put('selected', selectedContacts);
        return dualListMap;
    }

    @AuraEnabled
    public static void updateSelectedContacts(String selectedContacts, String recordId){
        try {
            Estimate__c recordEstimate = [SELECT Id, Name, selectedClientContact__c FROM Estimate__c WHERE Id = :recordId];
            selectedContacts = selectedContacts.removeEnd(',');

            if (recordEstimate != null) {
                recordEstimate.selectedClientContact__c = selectedContacts;
            }

            update recordEstimate;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    public static PDFDataWrapper setPDFData(String recordId){
        List<MediaPlan__c> planList =
            [SELECT Id, Name, MediaNet__c, MediaType__c, CTC__c, StartDate__c, EndDate__c, GrossCost__c, AgencyCommission__c, Description__c,
                    Campaign__c, Campaign__r.Name, Campaign__r.Client__r.Name, Campaign__r.Client__r.Address__c,
                    Estimate__c, Estimate__r.PONo__c, Estimate__r.Contact__r.Name, Estimate__r.PDF_Logo__c, Estimate__r.pageLayout__c,
                    Estimate__r.ClientName__c, Estimate__r.ClientAddress__c, Client__r.AgencyLogo__c, Client__r.Opt_In__c,
                    Media__r.Name
            FROM MediaPlan__c
            WHERE Estimate__c = :recordId];

        // 2023-11-06
        if (planList.size() == 0){
            throw new MyException('Data not found..');
        }
        System.debug(planList);

        List<planWrapper> plWrapList = new List<planWrapper>();
        for(MediaPlan__c mp : planList) {
            planWrapper plWrapper = new planWrapper();
            plWrapper.plan = mp;
            plWrapper.mediaCost = decimalAmountToString(CommonUtils.nullToZero(mp.GrossCost__c));
            plWrapper.agencyComm = decimalAmountToString(mp.AgencyCommission__c);
            plWrapper.totalCost = decimalAmountToString(mp.CTC__c);
            plWrapList.add(plWrapper);
        }
        String campaignName = planList[0].Campaign__r.Name;
        // String clientName = planList[0].Campaign__r.Client__r.Name;
        // String clientAddress = planList[0].Campaign__r.Client__r.Address__c;

        String clientName = String.isEmpty(planList[0].Estimate__r.ClientName__c)?
                                planList[0].Campaign__r.Client__r.Name : planList[0].Estimate__r.ClientName__c;
        String clientAddress = String.isEmpty(planList[0].Estimate__r.ClientAddress__c) ?
                                planList[0].Campaign__r.Client__r.Address__c : planList[0].Estimate__r.ClientAddress__c;


        String PDFLogo = planList[0].Client__r.AgencyLogo__c; // planList[0].Estimate__r.PDF_Logo__c;
        String poNumber = planList[0].Estimate__r.PONo__c;
        User loginUser = [SELECT Id, Email FROM User WHERE Id =: UserInfo.getUserId()];
        String contactName = loginUser.Email;
        Date d = date.today();
        String strDate = DateTime.newInstance(d.year(),d.month(),d.day()).format('yyyy-MM-dd');
        Decimal total = 0;
        for(MediaPlan__c mp : planList) {
            Decimal ctc = mp.CTC__c ==null ? 0 : mp.CTC__c;
            total += ctc;
        }
        String sdfs = ( Decimal.valueOf(String.valueOf(total)==null|| String.valueOf(total).trim()==''?'0':String.valueOf(total)).setScale(0) + 0.001 ).format();    //total.setScale(0);
        String TotalAmount = decimalAmountToString(total).trim();
        PDFDataWrapper pdfWrapper = new PDFDataWrapper(plWrapList, clientName, clientAddress, poNumber, contactName, strDate, TotalAmount,PDFLogo, campaignName);
        return pdfWrapper;

    }

    @auraEnabled
    public static List<fieldWrapper> getAgencyOptions(){
        // String recordId
        List<fieldWrapper> agencyList = new List<fieldWrapper>{new fieldWrapper('GroupM', 'GroupM')};
        SObjectField picklistUsingGlobal = SObjectType.Billing__c.fields.PDF_Logo__c.getSObjectField();
        List<PicklistEntry> entries = picklistUsingGlobal.getDescribe().getPicklistValues();

        for(Schema.PicklistEntry entry : entries){
            fieldWrapper aw = new fieldWrapper(entry.getLabel(), entry.getValue());
            agencyList.add(aw);
        }
        // 2024-02-27 Radio Option 중복 노출로 주석처리
        // fieldWrapper aw = new fieldWrapper('LATELIER', 'LATELIER');
        // agencyList.add(aw);

        return agencyList;
    }

    public static String decimalAmountToString(Decimal param)
    {
        String result = '';
        if(param != null)
        {
            param += (0.00);
            if(!param.format().contains('.'))
            {
                result = param.format();
                //result = result.Substring(0,result.length()-4);
            }
            else
            {
                result = param.format();
                Integer commaIdx     = param.format().lastIndexOf('.');
                Integer formatLength = param.format().length();
                if(formatLength - commaIdx == 2) result = param.format() + '0';
            }
        }
        return result.trim();
    }

    @AuraEnabled
    public static void updatePDFLogoData(String agencyName, String recordId){
        Estimate__c es =    [SELECT Id, Name, PDF_Logo__c
                            FROM Estimate__c
                            WHERE Id =:recordId];
        es.PDF_Logo__c = agencyName;
        update es;
    }

    @AuraEnabled
    public static void updateCurrencySetup(String recordId, Boolean currencyChk ){
        Estimate__c es =    [SELECT Id, Name, ForCurrency__c
                            FROM Estimate__c
                            WHERE Id =:recordId];
        es.ForCurrency__c = currencyChk;
        update es;
    }

    @AuraEnabled
    public static void updateBankSetup(String recordId, Boolean bankChk ){
        Estimate__c es =    [SELECT Id, Name, IsBankInfo__c
                            FROM Estimate__c
                            WHERE Id =:recordId];
        es.IsBankInfo__c = bankChk;
        update es;
    }

    @AuraEnabled
    public static void updateBankOptionSetup(String recordId, String bankOption){
        Estimate__c es =    [SELECT Id, Name, SelectedBankOption__c
                            FROM Estimate__c
                            WHERE Id =:recordId];
        es.SelectedBankOption__c = bankOption;
        update es;
    }

    @AuraEnabled
    public static void updateVendorBankSetup(String recordId, String vendorBank){
        Estimate__c es =    [SELECT Id, Name, SelectedVendorBank__c
                            FROM Estimate__c
                            WHERE Id =:recordId];
        es.SelectedVendorBank__c = vendorBank;
        update es;
    }

    @AuraEnabled
    public static void updateLanguageSetup(String recordId, Boolean languageChk ){
        Estimate__c es =    [SELECT Id, Name, IsLanguage__c
                            FROM Estimate__c
                            WHERE Id =:recordId];
        es.IsLanguage__c = languageChk;
        update es;
    }

    @AuraEnabled
    public static void updateTitleSetup(String recordId, String title ){
        Estimate__c es =    [SELECT Id, Name, PDF_Title__c
                            FROM Estimate__c
                            WHERE Id =:recordId];
        es.PDF_Title__c = title;
        update es;
    }

    @AuraEnabled
    public static void updatePageLayoutSetup(String recordId, Boolean pageLayout ){
        Estimate__c es =    [SELECT Id, Name, pageLayout__c
                            FROM Estimate__c
                            WHERE Id =:recordId];
        es.pageLayout__c = pageLayout;
        update es;
    }

    @AuraEnabled
    public static void updateSharkninjaSetup(String recordId, Boolean sharkninja ){
        Estimate__c es =    [SELECT Id, Name, IsSharkninja__c
                            FROM Estimate__c
                            WHERE Id =:recordId];
        es.IsSharkninja__c = sharkninja;
        update es;
    }

    @AuraEnabled
    public static List<fieldWrapper> getVendorBankList(String recordId){
        List<fieldWrapper> vendorBankList = new List<fieldWrapper>();
        
        Estimate__c estimate = [
            SELECT Id, Name, Status__c, Campaign__r.Client__r.BankInfo__c , 
                (SELECT Id, Vendor__c, Vendor__r.Name, Vendor__r.BankInfo__c FROM MediaPlan__r WHERE Vendor__r.BankInfo__c != null)
            FROM Estimate__c
            WHERE Id = :recordId
            LIMIT 1
        ];

        System.debug('estimate : ' + estimate);

        Set<Id> vendorIdSet = new Set<Id>();
        for(MediaPlan__c mediaPlan : estimate.MediaPlan__r){
            if(!vendorIdSet.contains(mediaPlan.Vendor__c)){
                vendorIdSet.add(mediaPlan.Vendor__c);
                vendorBankList.add(new fieldWrapper('[' + mediaPlan.Vendor__r.Name + '] ' + mediaPlan.Vendor__r.BankInfo__c, mediaPlan.Vendor__c));
            }
        }

        return vendorBankList;
    }

    @AuraEnabled
    public static Map<String, List<fieldWrapper>> getPiklistValues(String recordId) {
        Map<String, List<fieldWrapper>> returnMap = new Map<String, List<fieldWrapper>>();
        List<Estimate__c> esList = [SELECT Id, SelectedFields__c
                                    FROM Estimate__c
                                    WHERE Id = : recordId];
        String defualtSelected ='';

        if(esList != null && esList[0].SelectedFields__c != null){
            defualtSelected = esList[0].SelectedFields__c;
        }

        List<fieldWrapper> abledFieldList = new List<fieldWrapper>();
        List<fieldWrapper> selectedFieldList = new List<fieldWrapper>();

        List<Schema.FieldSetMember> fsmList = getFieldSetMembers('MediaPlan__c', 'QuotationFieldSet');
        List<String> fieldList = defualtSelected.split(',');
        if(fsmList != null && fsmList.size() > 0) {
            for(Schema.FieldSetMember fsm : fsmList){
                fieldWrapper aw = new fieldWrapper(fsm.getLabel(), fsm.getFieldPath());
                abledFieldList.add(aw);
            }
            for(String field : fieldList){
                for(Schema.FieldSetMember fsm : fsmList){
                    if(fsm.getFieldPath() == field){
                        fieldWrapper aw = new fieldWrapper(fsm.getLabel(), fsm.getFieldPath());
                        selectedFieldList.add(aw);
                    }
                }
            }
        }
        returnMap.put('able',abledFieldList);
        returnMap.put('selected',selectedFieldList);
        return returnMap;
    }

    @AuraEnabled
    public static Map<String, List<fieldWrapper>> getSortValues(String recordId) {
        Map<String, List<fieldWrapper>> returnMap = new Map<String, List<fieldWrapper>>();
        List<Estimate__c> esList = [SELECT Id, sortSelectFields__c
                                    FROM Estimate__c
                                    WHERE Id = : recordId];
        String defualtSelected ='';

        if(esList != null && esList[0].sortSelectFields__c != null){
            defualtSelected = esList[0].sortSelectFields__c;
        }

        List<fieldWrapper> abledSortList = new List<fieldWrapper>();
        List<fieldWrapper> selectedSortList = new List<fieldWrapper>();

        List<Schema.FieldSetMember> fsmList = getFieldSetMembers('MediaPlan__c', 'QuotationSortFields');
        List<String> fieldList = defualtSelected.split(',');
        if(fsmList != null && fsmList.size() > 0) {
            for(Schema.FieldSetMember fsm : fsmList){
                fieldWrapper aw = new fieldWrapper(fsm.getLabel(), fsm.getFieldPath());
                abledSortList.add(aw);
            }
            for(String field : fieldList){
                for(Schema.FieldSetMember fsm : fsmList){
                    if(fsm.getFieldPath() == field){
                        fieldWrapper aw = new fieldWrapper(fsm.getLabel(), fsm.getFieldPath());
                        selectedSortList.add(aw);
                    }
                }
            }
        }
        returnMap.put('able',abledSortList);
        returnMap.put('selected',selectedSortList);
        return returnMap;
    }

    @AuraEnabled
    public static void updateSelectedFields(List<String> selectedField, String recordId){
        try {
            List<Estimate__c> esList = [SELECT Id, SelectedFields__c, Campaign__r.Client__r.Id
                                    FROM Estimate__c
                                    WHERE Id = : recordId];
            String selectedValue = '';
            for (String value : selectedField) {
                if(value != null){
                selectedValue += value + ',';
                }
            }
            selectedValue = selectedValue.removeEnd(',');
            Client__c clt = [SELECT Id, QuotationSelectedFields__c FROM Client__c WHERE Id = :esList[0].Campaign__r.Client__c ];
            clt.QuotationSelectedFields__c = selectedValue;
            update clt;
            esList[0].SelectedFields__c = selectedValue;
            update esList[0];
            // Id loginUserId = UserInfo.getUserId();
            // PDF_SelectFields__c ps = [SELECT Id, Client__c ,QuotationSelectedFields__c, User__c
            //                           FROM PDF_SelectFields__c
            //                           WHERE User__c =:loginUserId AND Client__c =:esList[0].Campaign__r.Client__c];
           // ps.QuotationSelectedFields__c = selectedValue;
           // Estimate__c es = [SELECT Id, Name, SelectedFields__c FROM Estimate__c WHERE Id =:recordId];

            //update ps;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static void updateSortFields(List<String> selectedSortFields, String recordId){
        try {
            List<Estimate__c> esList = [SELECT Id, sortSelectFields__c, Campaign__r.Client__r.Id
                                    FROM Estimate__c
                                    WHERE Id = : recordId];
            String selectedValue = '';
            for (String value : selectedSortFields) {
                if(value != null){
                    selectedValue += value + ',';
                }
            }
            selectedValue = selectedValue.removeEnd(',');
            // Client__c clt = [SELECT Id, QuotationSelectedFields__c FROM Client__c WHERE Id = :esList[0].Campaign__r.Client__c ];
            // clt.QuotationSelectedFields__c = selectedValue;
            // update clt;
            esList[0].sortSelectFields__c = selectedValue;
            update esList[0];
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    private static List<Schema.FieldSetMember> getFieldSetMembers(String objectTypeName, String fieldSetName) {

        DescribeSObjectResult[] describes = Schema.describeSObjects(new String[] {
            objectTypeName
                });

        if (describes != null && describes.size() > 0) {
            Schema.FieldSet fs = describes[0].fieldSets.getMap().get(fieldSetName);
            if(fs != null){
                return fs.getFields();
            }else{
                return null;
            }
        } else {
            return null;
        }
    }

    @AuraEnabled
    public static Boolean isLVMHCheck(String estimateId){
        Estimate__c obj = [SELECT Name, Campaign__r.Client__c, Campaign__r.Client__r.Is_LVMH__c
                            FROM Estimate__c
                            WHERE Id = :estimateId];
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
    public static void updateToLVMH(String recordId, String company, String address){
        Estimate__c es = [SELECT Id, Name, pageLayout__c
                            FROM Estimate__c
                            WHERE Id =:recordId];
        es.ClientName__c = company;
        es.ClientAddress__c = address;
        update es;
    }

    @auraEnabled
    public static Estimate__c getSettingData(String recordId){
        Estimate__c est = [SELECT Id, Name, IsLanguage__c, pageLayout__c, ForCurrency__c, IsSharkninja__c, SelectedBankOption__c, SelectedVendorBank__c FROM Estimate__c WHERE Id =: recordId];
        return est;
    }

    public class SelectWrapper {
        @AuraEnabled
        public String url {get;set;}
        @AuraEnabled
        public String Status {get;set;}

        public SelectWrapper(String url, String Status) {
            this.url = url;
            this.Status = Status;
        }
    }

    public class PDFDataWrapper {

        @AuraEnabled
        public List<planWrapper> planList {get;set;}
        @AuraEnabled
        public String clientName {get;set;}
        @AuraEnabled
        public String campaignName {get;set;}
        @AuraEnabled
        public String clientAddress {get;set;}
        @AuraEnabled
        public String poNumber {get;set;}
        @AuraEnabled
        public String contactName {get;set;}
        @AuraEnabled
        public String strDate {get;set;}
        @AuraEnabled
        public String TotalAmount {get;set;}
        @AuraEnabled
        public string PDFLogo {get;set;}


        public PDFDataWrapper(List<planWrapper> planList, String clientName, String clientAddress, String poNumber, String contactName, String strDate, String TotalAmount){
            this.planList = planList;
            this.clientName = clientName;
            this.clientAddress = clientAddress;
            this.poNumber = poNumber;
            this.contactName = contactName;
            this.strDate = strDate;
            this.TotalAmount = TotalAmount;
        }
        public PDFDataWrapper(List<planWrapper> planList, String clientName, String clientAddress, String poNumber, String contactName, String strDate, String TotalAmount, String PDFLogo){
            this.planList = planList;
            this.clientName = clientName;
            this.clientAddress = clientAddress;
            this.poNumber = poNumber;
            this.contactName = contactName;
            this.strDate = strDate;
            this.TotalAmount = TotalAmount;
            this.PDFLogo = PDFLogo;
        }
        public PDFDataWrapper(List<planWrapper> planList, String clientName, String clientAddress, String poNumber, String contactName, String strDate, String TotalAmount, String PDFLogo, String campaignName){
            this.planList = planList;
            this.clientName = clientName;
            this.clientAddress = clientAddress;
            this.poNumber = poNumber;
            this.contactName = contactName;
            this.strDate = strDate;
            this.TotalAmount = TotalAmount;
            this.PDFLogo = PDFLogo;
            this.campaignName = campaignName;
        }
    }

    public class planWrapper {
        @AuraEnabled
        public MediaPlan__c plan {get;set;}

        @AuraEnabled
        public String mediaCost {get;set;}
        @AuraEnabled
        public String agencyComm {get;set;}
        @AuraEnabled
        public String totalCost {get;set;}
        @AuraEnabled
        public String totalCost_Foreign {get;set;}
        @AuraEnabled
        public String descript{get;set;}

        public planWrapper(){}

        public planWrapper(MediaPlan__c plan, String totalCost_Foreign, String descript){
            this.plan = plan;
            this.totalCost_Foreign = totalCost_Foreign;
            this.descript = descript;
        }
        public planWrapper(MediaPlan__c plan, String totalCost , String totalCost_Foreign, String descript){
            this.plan = plan;
            this.totalCost = totalCost;
            this.totalCost_Foreign = totalCost_Foreign;
            this.descript = descript;
        }
        public planWrapper(MediaPlan__c plan, String mediaCost, String agencyComm, String totalCost, String totalCost_Foreign, String descript){
            this.plan = plan;
            this.mediaCost = mediaCost;
            this.agencyComm = agencyComm;
            this.totalCost = totalCost;
            this.totalCost_Foreign = totalCost_Foreign;
            this.descript = descript;
        }

        // public planWrapper(MediaPlan__c plan, String grossCost, String agencyComm, String totalCost){
        //     this.plan = plan;
        //     this.grossCost = grossCost;
        //     this.agencyComm = agencyComm;
        //     this.totalCost = totalCost;
        // }

    }

    public class fieldWrapper{
        @AuraEnabled
        public String label{get;set;}
        @AuraEnabled
        public String value{get;set;}

        public fieldWrapper(){}
        public fieldWrapper(String label, String value){
            this.label = label;
            this.value = value;
        }
    }

    // public class mediaPlanWrapper{
    //     @AuraEnabled
    //     public List<planWrapper> mpList{get;set;}

    //     public mediaPlanWrapper(){}
    //     public mediaPlanWrapper(List<planWrapper> mpList){
    //         this.mpList = mpList;
    //     }
    // }

    public PageReference getExport() {
        isExport = true;
        return null;
    }

}