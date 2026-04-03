/**
 * @description       :
 * @author            : geonsang.park@sobetec.com
 * @group             :
 * @last modified on  : 07-09-2025
 * @last modified by  : JangJunHee
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   04-29-2024   geonsang.park@sobetec.com   Initial Version
**/
({
    doInit : function(component, event, helper) {
        // helper.checkLVMH(component);
        // helper.setLVMHProductOptions(component);
        helper.checkRecordType(component);
        helper.getSettingData(component);
    },

    handleSave: function(component, event, helper) {
        let recordId = component.get('v.recordId');
        if(component.get('v.isSettingTitleOpen', true)) {
            console.log('isSettingTitleOpen');
            component.set('v.showModalSpinner', true);
            console.log(component.get('v.selectedTitle'));
            component.find('selectTitle').set('v.value',component.get('v.selectedTitle'));

            component.find('recordEditForm').submit();
        }

        if(component.get('v.isSettingFieldOpen', true)) {
            console.log('isSettingFieldOpen');
            component.set('v.showModalSpinner', true);
            var selectedField = component.get('v.selectedField');
            console.log(selectedField);
            var saveFields = '';
            for (var i = 0; i < selectedField.length; i++) {
                saveFields += selectedField[i] + ',';
            }
            if(saveFields == '') {
                const toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "message": 'Please select 1 column at least.',
                    "type": "info"
                });
                toastEvent.fire();
                component.set('v.showModalSpinner', false);
                return;
            } else {
                var action = component.get('c.updateSelectedFields');
                action.setParams({
                    'recordId': recordId,
                    'selectedField':saveFields
                });
                action.setCallback(this,function(res){
                    var state = res.getState();
                    console.log('state: ', state);
                    if(state == 'SUCCESS'){
                        console.log('업데이트완료');
                    }else {
                        // 오류 처리 로직
                        var proxy = res.getError();
                        var errorMessage = JSON.stringify(proxy[0].message);
                        let toastEvent = $A.get("e.force:showToast");
                        toastEvent.setParams({
                            "title": 'Error',
                            "message": errorMessage,
                            "type": 'Error'
                        });
                        toastEvent.fire();
                        var errors = res.getError();
                        console.log(errors);
                    }
                });
                $A.enqueueAction(action);
            }
            saveFields = saveFields.substring(0,saveFields.length-1);
            component.find("selectedFields").set("v.value", saveFields);
            component.find('recordEditForm').submit();
        }

        if(component.get('v.isClientContactOpen', true)) {
            console.log('isClientContactOpen');
            component.set('v.showModalSpinner', true);
            var selectedContact = component.get('v.selectedContact');
            console.log('selectedContact:::', selectedContact);
            var saveContacts = '';
            for (var i = 0; i < selectedContact.length; i++) {
                saveContacts += selectedContact[i] + ',';
            }
            // if(saveContacts == '') {
            //     const toastEvent = $A.get("e.force:showToast");
            //     toastEvent.setParams({
            //         "message": 'Please select 1 column at least.',
            //         "type": "info"
            //     });
            //     toastEvent.fire();
            //     component.set('v.showModalSpinner', false);
            //     // return;
            // } else {
                var action = component.get('c.updateSelectedContacts');
                action.setParams({
                    'recordId': recordId,
                    'selectedContacts':saveContacts
                });
                action.setCallback(this,function(res){
                    var state = res.getState();
                    console.log('state: ', state);
                    if(state == 'SUCCESS'){
                        console.log('업데이트완료');
                    }else {
                        // 오류 처리 로직
                        var proxy = res.getError();
                        var errorMessage = JSON.stringify(proxy[0].message);
                        let toastEvent = $A.get("e.force:showToast");
                        toastEvent.setParams({
                            "title": 'Error',
                            "message": errorMessage,
                            "type": 'Error'
                        });
                        toastEvent.fire();
                        var errors = res.getError();
                        console.log(errors);
                    }
                });
                $A.enqueueAction(action);
            // }
            saveContacts = saveContacts.substring(0,saveContacts.length-1);
            component.find("selectedContacts").set("v.value", saveContacts);
            component.find('recordEditForm').submit();
        }

        if(component.get('v.isSettingCurrencyOpen', true)) {
            component.set('v.showModalSpinner', true);
            var selectedCurrencyOption = component.get('v.selectedCurrencyOption');
            console.log('selectedCurrencyOption:::', selectedCurrencyOption);
            if(selectedCurrencyOption == 'TRUE') {
                component.find("displayCurrency").set("v.value", true);
                // component.set('v.displayValue', true);
            } else {
                component.find("displayCurrency").set("v.value", false);
                // component.set('v.displayValue', false);
            }
            component.find('recordEditForm').submit();
        }
        
        if(component.get('v.isSettingNameplateStamp', true)) {
            component.set('v.showModalSpinner', true);
            if(component.get("v.selectednamePlate") == 'None') {
                component.find("selectednamePlate").set("v.value", '');
            } else {
                component.find("selectednamePlate").set("v.value", component.get("v.selectednamePlate"));
            }
            component.find('recordEditForm').submit();
        }
        if(component.get('v.isSettingLanguageOpen', true)) {
            component.set('v.showModalSpinner', true);
            var selectedLanguageOptions = component.get('v.selectedLanguageOptions');
            if(selectedLanguageOptions == 'TRUE') {
                component.find('language').set('v.value',true);
            } else {
                component.find('language').set('v.value',false);
            }            
            component.find('recordEditForm').submit();
        }
        if(component.get('v.isSettingPageLayoutOpen', true)) {
            component.set('v.showModalSpinner', true);
            var selectedpageLayoutOptions = component.get('v.selectedpageLayoutOptions');
            if(selectedpageLayoutOptions == 'TRUE') {
                component.set('v.pageValue', true);
            } else {
                component.set('v.pageValue', false);
            }
            component.find('pageLayoutField').set('v.value',component.get('v.pageValue'));
            component.find('recordEditForm').submit();
        }
        if(component.get('v.isSettingShowSubtotalOpen', true)) {
            component.set('v.showModalSpinner', true);
            var selectedshowSubtotalOptions = component.get('v.selectedshowSubtotalOptions');
            if(selectedshowSubtotalOptions == 'TRUE') {
                component.set('v.showSubtotalValue', true);
            } else {
                component.set('v.showSubtotalValue', false);
            }
            component.find('showSubtotal').set('v.value',component.get('v.showSubtotalValue'));
            component.find('recordEditForm').submit();
        }
        if(component.get('v.isSettingTotalLayoutOpen', true)) {
            component.set('v.showModalSpinner', true);
            var selectedTotalLayoutOptions = component.get('v.selectedTotalLayoutOptions');
            console.log('selectedTotalLayoutOptions:::', selectedTotalLayoutOptions);
            if(selectedTotalLayoutOptions == 'TRUE') {                
                component.set('v.totalLayoutValue', true);
            } else {                
                component.set('v.totalLayoutValue', false);
            }
            component.find('totalLayout').set('v.value',component.get('v.totalLayoutValue'));
            component.find('recordEditForm').submit();
        }
        if(component.get('v.isSettingShowCreditNoteOpen', true)) {
            component.set('v.showModalSpinner', true);
            var selectedshowCreditNoteOptions = component.get('v.selectedshowCreditNoteOptions');
            if(selectedshowCreditNoteOptions == 'TRUE') {
                component.set('v.showCreditNoteValue', true);
            } else {
                component.set('v.showCreditNoteValue', false);
            }
            component.find('showCreditNote').set('v.value',component.get('v.showCreditNoteValue'));
            component.find('recordEditForm').submit();
        }
        if(component.get('v.isSettingShowTotalRowOpen', true)) {
            component.set('v.showModalSpinner', true);
            var selectedshowTotalRowOptions = component.get('v.selectedshowTotalRowOptions');
            if(selectedshowTotalRowOptions == 'TRUE') {
                component.set('v.showTotalRowValue', true);
            } else {
                component.set('v.showTotalRowValue', false);
            }
            component.find('totalRow').set('v.value',component.get('v.showTotalRowValue'));
            component.find('recordEditForm').submit();
        }
        if(component.get('v.isSettingBankInfo', true)) {
            component.set('v.showModalSpinner', true);
            
            if(component.get("v.selectedBankOption") == '') {
                component.find("selectedBankOption").set("v.value", '');
            } else {
                component.find("selectedBankOption").set("v.value", component.get("v.selectedBankOption"));
            }
            component.find('recordEditForm').submit();
        }
        if(component.get('v.isSettingVendorBank', true)) {
            component.set('v.showModalSpinner', true);

            if(component.get('v.selectedVendorBank') == ''){
                const toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "message": 'Please select 1 column at least.',
                    "type": "info"
                });
                toastEvent.fire();

                component.set('v.showModalSpinner', false);
            }else{
                component.find("selectedBankOption").set("v.value", 'Vendor');
                component.find("selectedVendorBank").set("v.value", component.get('v.selectedVendorBank'));

                component.find('recordEditForm').submit();
            }
            
        }
        if(component.get('v.isSettingLVMHOpen', true)){
            let selectedLVMHProduct = component.get('v.selectedLVMHProduct');
            let selectedLVMHKorEng = component.get('v.selectedLVMHKorEng');
            let LVMHProductList = component.get('v.LVMHProductList');
            let address = LVMHProductList.filter(product => product.Id == selectedLVMHProduct)[0].Address__c;
            let product = LVMHProductList.filter(product => product.Id == selectedLVMHProduct)[0].Name;
            let companyKor = LVMHProductList.filter(product => product.Id == selectedLVMHProduct)[0].Company_Kor__c;
            let companyEng = LVMHProductList.filter(product => product.Id == selectedLVMHProduct)[0].Company_Eng__c;
            let company = selectedLVMHKorEng == 'Company_Kor' ? companyKor : companyEng;
            const params = {'recordId': recordId, 'company': company, 'product': product, 'address': address};
            helper.fetchData(component, 'updateToLVMH', params)
            .then($A.getCallback(function(response) {
                component.find('recordEditForm').submit();
            }))
        }
    },
    handleOnSubmit : function(component, event, helper) {
        console.log('Submit1');
        event.preventDefault();

    },
    handleOnSave : function(component,event,helper) {
        component.set('v.showModalSpinner', false);
        const toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "message": 'success',
            "type": "success"
        });
        toastEvent.fire();
        component.set('v.url','');
        component.find("overlayLib").notifyClose();
        //$A.get('e.force:refreshView').fire();

    },

    handleOnError : function(component, event, helper) {
        event.preventDefault();
        console.log(event.getParam('error').message);
        const toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
                "message": event.getParam('error').message,
                "type": "error"
            });
            toastEvent.fire();
        console.log(JSON.stringify(event.getParam('error')));

    },

    modalClose : function(component, event, helper) {
        component.find("overlayLib").notifyClose();
    },


    handleTypeChange : function(component, event, helper){
        var changeValue = event.getParam('value');
        console.log('changeValue',changeValue);
    },
    handleFieldChange: function (component, event, helper) {
        //Get the Selected values
        var selectedValues = event.getParam("value");
        console.log('selectedValues',selectedValues);
        //Update the Selected Values
       // component.set("v.selectedField", selectedValues);
    },
    handleBankOptionChange: function (component, event, helper) {
        var selectedValues = event.getParam("value");
        if(selectedValues == 'Client'){
            component.set('v.nextBtnBlock', true);
            component.set('v.saveBtnBlock', false);
        }else if(selectedValues == 'Vendor'){
            component.set('v.nextBtnBlock', false);
            component.set('v.saveBtnBlock', true);
        }
        console.log('selectedValues',selectedValues);
    },

    handleContactChange: function (component, event, helper) {
        var selectedValues = event.getParam("value");
        console.log('selectedValues',selectedValues);
    },
    nextModal : function(component, event, helper){
        component.set('v.isSettingOpen', false);
        $A.util.removeClass(component.find("saveBtn"), 'off');
        $A.util.removeClass(component.find("preBtn"), 'off');
        $A.util.addClass(component.find("nextBtn"), 'off');
        var choiceOption = component.get('v.defaultOption');

        if(choiceOption == 'Agency'){
            var action = component.get('c.getAgencyOptions');
            action.setParams({
                'recordId' : component.get('v.recordId')
            });
            action.setCallback(this, function(res){
                var result = res.getReturnValue();
                console.log('result:::', result);
                component.set('v.agencyList', result);
            });
            $A.enqueueAction(action);
            component.set('v.isSettingAgencyOpen', true);
        }
        else if(choiceOption == 'ForeignCurrency') {
            component.set('v.isSettingCurrencyOpen', true);
        }
        else if(choiceOption == 'Language') {
            component.set('v.isSettingLanguageOpen', true);
        }
        else if(choiceOption == 'Nameplate_Stamp') {
            component.set('v.isSettingNameplateStamp', true);
        }
        else if(choiceOption == 'BankInfoOption') {

            // 기존 구조에서 next 를 두번 적용시켜 페이지를 나누기 위해 BankInfoOption - choiceOption 안에서 분기 처리
            if(component.get('v.isSettingBankInfo')){
                var action = component.get('c.getVendorBankList');
                action.setParams({
                    recordId : component.get('v.recordId')
                });
                action.setCallback(this, function(res){
                    var result = res.getReturnValue();
                    console.log('result : '+ JSON.stringify(result,null,2));

                    if(result.length > 0){
                        component.set('v.vendorBankInfoList', result);

                        component.set('v.isSettingBankInfo', false);
                        component.set('v.saveBtnBlock', false);
                        component.set('v.isSettingVendorBank', true);
                    }else{
                        const toastEvent = $A.get("e.force:showToast");
                        toastEvent.setParams({
                            "message": 'No Vendor has a BankInfo.',
                            "type": "info"
                        });
                        toastEvent.fire();
                        $A.util.removeClass(component.find("nextBtn"), 'off');
                    }
                });
                $A.enqueueAction(action);
            }else{
                component.set('v.isSettingBankInfo', true);
    
                if(component.get('v.selectedBankOption') == 'Client'){
                    component.set('v.nextBtnBlock', true);
                    component.set('v.saveBtnBlock', false);
                }else if(component.get('v.selectedBankOption') == 'Vendor'){
                    component.set('v.nextBtnBlock', false);
                    component.set('v.saveBtnBlock', true);
                }
                $A.util.removeClass(component.find("nextBtn"), 'off');
            }
        }
        else if(choiceOption == 'PageLayout'){
            component.set('v.isSettingPageLayoutOpen', true);
        }
        else if(choiceOption == 'ShowSubtotal'){
            component.set('v.isSettingShowSubtotalOpen', true);
        }
        else if(choiceOption == 'ShowCreditNote'){
            component.set('v.isSettingShowCreditNoteOpen', true);
        }
        else if(choiceOption == 'TotalLayout'){
            component.set('v.isSettingTotalLayoutOpen', true);
        }
        else if(choiceOption == 'TotalRow'){
            component.set('v.isSettingShowTotalRowOpen', true);
        }
        else if(choiceOption == 'LVMH') {
            console.log('LVMH Setting...');
            component.set('v.isSettingLVMHOpen', true);
        }else if(choiceOption == 'SelectTitle'){
            console.log('Title Setting...');
            component.set('v.isSettingTitleOpen', true);
        }
        else if(choiceOption == 'clientContact'){
            console.log('Contact Setting...');
            var action = component.get('c.getContactOptionByRec');
            action.setParams({
                recordId : component.get('v.recordId')
            });
            action.setCallback(this, function(res){
                var result = res.getReturnValue();
                // console.log('result : '+ JSON.stringify(result,null,2));
                for ( var key in result ) {
                    if(key == 'selected'){
                        var selectedList = result[key];
                        var defaultSelectedValues = [];
                        for (var i = 0; i < selectedList.length; i++) {
                            defaultSelectedValues.push(selectedList[i].value);
                        }
                        component.set('v.selectedContact', defaultSelectedValues);
                    }
                    if(key == 'ableOption') {
                        component.set('v.ableContactAble', result[key]);
                    }
                }
                component.set('v.isClientContactOpen', true);
            });
            $A.enqueueAction(action);
        } else {
            console.log('recordId : '+ component.get('v.recordId'));
            var recId = component.get('v.recordId');
            var action = component.get('c.getFieldsOptionByRec');
            action.setParams({
                recordId : component.get('v.recordId')
            });
            action.setCallback(this, function(res){
                var result = res.getReturnValue();
                // console.log('result : '+ JSON.stringify(result, null, 2));
                for ( var key in result ) {
                    console.log('key : ' + key);
                    if(key == 'selected'){
                        console.log('key 2: ' + JSON.stringify(result[key]));
                        var selectedList = result[key];
                        var defaultSelectedValues = [];
                        for (var i = 0; i < selectedList.length; i++) {
                            defaultSelectedValues.push(selectedList[i].value);
                        }
                        component.set('v.selectedField', defaultSelectedValues);
                    }
                    if(key == 'ableOption') {
                        component.set('v.ableOptionField', result[key]);
                    }
                }
                component.set('v.isSettingFieldOpen', true);
            });
            $A.enqueueAction(action);

        }
    },

    handlePrevious : function(component, event, helper){
        component.set('v.nextBtnBlock', false);
        component.set('v.saveBtnBlock', false);

        component.set('v.isSettingAgencyOpen', false);
        component.set('v.isSettingFieldOpen', false);
        component.set('v.isClientContactOpen', false);
        component.set('v.isSettingCurrencyOpen', false);
        component.set('v.isSettingNameplateStamp', false);
        component.set('v.isSettingBankInfo', false);
        component.set('v.isSettingLanguageInfo', false);
        component.set('v.isSettingPageLayoutOpen', false);
        component.set('v.isSettingShowSubtotalOpen', false);
        component.set('v.isSettingShowCreditNoteOpen', false);
        component.set('v.isSettingShowTotalRowOpen', false);
        component.set('v.isSettingTotalLayoutOpen', false);
        component.set('v.isSettingLanguageOpen', false);
        component.set('v.isSettingLVMHOpen', false);
        component.set('v.isSettingTitleOpen', false);
        // 2025.07.08 추가 Page
        component.set('v.isSettingVendorBank', false);

        $A.util.addClass(component.find("saveBtn"), 'off');
        $A.util.addClass(component.find("preBtn"), 'off');
        $A.util.removeClass(component.find("nextBtn"), 'off');
        component.set('v.isSettingOpen', true);
    },
    handleLVMHProduct: function(component, event, helper) {
        var selectedOptionValue = event.getParam("value");
        component.set('v.selectedLVMHProduct', selectedOptionValue)
    }


})