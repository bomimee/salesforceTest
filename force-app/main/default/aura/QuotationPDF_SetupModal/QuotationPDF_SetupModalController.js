/**
 * @description       :
 * @author            : geonsang.park@sobetec.com
 * @group             :
 * @last modified on  : 07-09-2025
 * @last modified by  : JangJunHee
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   05-27-2024   geonsang.park@sobetec.com   Initial Version
**/
({
    doInit : function(component, event, helper) {
        // helper.checkLVMH(component);
        // helper.setLVMHProductOptions(component);
        let action = component.get('c.getSettingData');
        action.setParams({'recordId' : component.get('v.recordId')});
        action.setCallback(this, function(res){
            let state = res.getState();
            if(state == 'SUCCESS'){
                let resValue = res.getReturnValue();
                console.log(resValue);
                component.set('v.selectedCurrencyOption',resValue.ForCurrency__c ? 'TRUE' : 'FALSE');
                component.set('v.selectedLanguageOption',resValue.IsLanguage__c ? 'TRUE' : 'FALSE');
                component.set('v.selectedpageLayoutOptions',resValue.pageLayout__c ? 'TRUE' : 'FALSE');
                component.set('v.selectedSharkninjaOption',resValue.IsSharkninja__c ? 'TRUE' : 'FALSE');

                component.set('v.selectedBankOption',resValue.SelectedBankOption__c == null ? 'Client' : resValue.SelectedBankOption__c);
                component.set('v.selectedVendorBank',resValue.SelectedVendorBank__c == null ? null : resValue.SelectedVendorBank__c);
            }else{
                console.log(res.getError());                
            }
        })            
        
        $A.enqueueAction(action);
    },
    modalClose : function(component, event, helper) {
        component.find("overlayLib").notifyClose();
    },
    handleChange : function(component, event, helper){
        var changeValue = event.getParam('value');
    },
    handleFieldChange: function (component, event, helper) {
        var selectedValues = event.getParam("value");
    },

    handleSortChange: function (component, event, helper) {
        var selectedValues = event.getParam("value");
    },
    handleContactChange: function (component, event, helper) {
        var selectedValues = event.getParam("value");
        console.log('selectedValues',selectedValues);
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
    nextModal : function(component, event, helper){
        component.set('v.isSettingOpen', false);
        $A.util.removeClass(component.find("saveBtn"), 'off');
        $A.util.removeClass(component.find("preBtn"), 'off');
        $A.util.addClass(component.find("nextBtn"), 'off');
        var choiceOption = component.get('v.defaultOption');
        if(choiceOption == 'Agency'){
            var action = component.get('c.getAgencyOptions');
            action.setCallback(this, function(res){
                var state = res.getState();
                if(state == 'SUCCESS'){
                    var option = res.getReturnValue();
                    console.log('option:::', option);
                    var optionList = [];
                    option.forEach(function(option) {
                        optionList.push({ 'label': option.label, 'value': option.value });
                    });
                    component.set('v.secondOptions', optionList);
                }
            });
            $A.enqueueAction(action);
            component.set('v.isSettingAgencyOpen', true);
        }
        else if(choiceOption == 'ForeignCurrency') {
            console.log('Currency Setting...');
            component.set('v.isSettingCurrencyOpen', true);
        }
        else if(choiceOption == 'Sharkninja') {
            console.log('Sharkninja Setting...');
            component.set('v.isSettingSharkninjaOpen', true);
        }
        else if(choiceOption == 'Bank') {
            console.log('Bank Setting...');
            component.set('v.isSettingBankOpen', true);
        }
        else if(choiceOption == 'BankInfo') {
            console.log('BankInfo Setting...');
            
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
        else if(choiceOption == 'Language') {
            console.log('Language Setting...');
            component.set('v.isSettingLanguageOpen', true);
        }
        else if(choiceOption == 'Title') {
            console.log('Title Setting...');
            component.set('v.isSettingTitleOpen', true);
        }
        else if(choiceOption == 'PageLayout') {
            console.log('PageLayout Setting...');
            component.set('v.isSettingPageLayoutOpen', true);
        }
        else if(choiceOption == 'LVMH') {
            console.log('LVMH Setting...');
            component.set('v.isSettingLVMHOpen', true);
        }
        else if(choiceOption == 'Sort') {
            console.log('Sort Setting...');
            var action = component.get('c.getSortValues');
            action.setParams({
                'recordId':component.get('v.recordId')
            })
            action.setCallback(this,function(res){
                var state = res.getState();
                console.log(state);
                if(state == 'SUCCESS'){
                    var result = res.getReturnValue();
                    console.log(result);
                    for(var key in result){
                        console.log('key : ' , key);
                        if(key == 'selected'){
                            console.log('key 2: ' + result[key]);
                            var selectedList = result[key];
                            var defaultSelectedValues = [];
                            for (var i = 0; i < selectedList.length; i++) {
                                defaultSelectedValues.push(selectedList[i].value);
                            }
                            component.set('v.selectedSort', defaultSelectedValues);
                        }
                        if(key == 'able') {
                            component.set('v.ableSortField', result[key]);
                        }
                    }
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
            component.set('v.isSettingSortOpen', true);
        } else if(choiceOption == 'clientContact'){
            console.log('Contact Setting...');
            var action = component.get('c.getContactOptionByRec');
            action.setParams({
                recordId : component.get('v.recordId')
            });
            action.setCallback(this, function(res){
                var result = res.getReturnValue();
                console.log('result : '+ JSON.stringify(result,null,2));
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
        }
        else{
            console.log('Fields Setting...');
            var action = component.get('c.getPiklistValues');
            action.setParams({
                'recordId':component.get('v.recordId')
            })
            action.setCallback(this,function(res){
                var state = res.getState();
                console.log(state);
                if(state == 'SUCCESS'){
                    var result = res.getReturnValue();
                    console.log(result);
                    for(var key in result){
                        console.log('key : ' , key);
                        if(key == 'selected'){
                            console.log('key 2: ' + result[key]);
                            var selectedList = result[key];
                            var defaultSelectedValues = [];
                            for (var i = 0; i < selectedList.length; i++) {
                                defaultSelectedValues.push(selectedList[i].value);
                            }
                            component.set('v.selectedField', defaultSelectedValues);
                        }
                        if(key == 'able') {
                            component.set('v.ableSelectField', result[key]);
                        }
                    }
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
            component.set('v.isSettingFieldOpen', true);
        }
    },

    handlePrevious : function(component, event, helper){
        // 2025.07.09 button disabled 해제
        component.set('v.nextBtnBlock', false);
        component.set('v.saveBtnBlock', false);

        // 2025.07.09 bankInfo 화면 추가
        component.set('v.isSettingBankInfo', false);
        component.set('v.isSettingVendorBank', false);

        component.set('v.isSettingAgencyOpen', false);
        component.set('v.isSettingFieldOpen', false);
        component.set('v.isSettingCurrencyOpen', false);
        component.set('v.isSettingBankOpen', false);
        component.set('v.isSettingLanguageOpen', false);
        component.set('v.isSettingTitleOpen', false);
        component.set('v.isSettingPageLayoutOpen', false);
        component.set('v.isSettingLVMHOpen', false);
        component.set('v.isSettingSortOpen', false);
        component.set('v.isSettingSharkninjaOpen', false);
        component.set('v.isClientContactOpen', false);

        $A.util.addClass(component.find("saveBtn"), 'off');
        $A.util.addClass(component.find("preBtn"), 'off');
        $A.util.removeClass(component.find("nextBtn"), 'off');
        component.set('v.isSettingOpen', true);
    },

    handleSave : function(component, event, helper){
        let recordId = component.get('v.recordId');
        var agencyOpen = component.get('v.isSettingAgencyOpen');
        var fieldOpen = component.get('v.isSettingFieldOpen');
        var currencyOpen = component.get('v.isSettingCurrencyOpen');
        var bankOpen = component.get('v.isSettingBankOpen');
        var languageOpen = component.get('v.isSettingLanguageOpen');
        var titleOpen = component.get('v.isSettingTitleOpen');
        var pageLayoutOpen = component.get('v.isSettingPageLayoutOpen');
        var sharkninjaOpen = component.get('v.isSettingSharkninjaOpen');
        var isSettingLVMHOpen = component.get('v.isSettingLVMHOpen');
        var isSettingSortOpen = component.get('v.isSettingSortOpen');
        var isClientContactOpen = component.get('v.isClientContactOpen');
        
        var isSettingBankInfo = component.get('v.isSettingBankInfo');
        var isSettingVendorBank = component.get('v.isSettingVendorBank');

        if(agencyOpen == true){
            var agencyName = component.get('v.selectedOption');
            if(agencyName == null){
                const toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": "Please Check!",
                    "message": 'Please select 1 column at least.',
                    "type": "info"
                });
                toastEvent.fire();
                return;
            }else{
                var action = component.get('c.updatePDFLogoData');
                action.setParams({
                    'recordId':recordId,
                    'agencyName':agencyName,
                });
                action.setCallback(this, function(res){
                    var state = res.getState();
                    if(state == 'SUCCESS'){
                        // $A.get('e.force:refreshView').fire();
                        component.find("overlayLib").notifyClose();
                        const toastEvent = $A.get("e.force:showToast");
                        toastEvent.setParams({
                            "title": "Success!",
                            "message": "The record has been updated successfully.",
                            "type": "success"
                        });
                        toastEvent.fire();
                        var iframe = document.getElementById('pdfpage');
                        iframe.src = iframe.src;
                    }else{
                        console.error(res.getError());
                    }
                });
                $A.enqueueAction(action);
            }
        }
        if(fieldOpen == true){
            var selectedValues = component.get("v.selectedField");
            if(selectedValues.length == 0){
                const toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": "Please Check!",
                    "message": 'Please select 1 column at least.',
                    "type": "info"
                });
                toastEvent.fire();
                return;
            }else{
                var action = component.get('c.updateSelectedFields');
                action.setParams({
                    'recordId': recordId,
                    'selectedField':selectedValues
                });
                action.setCallback(this,function(res){
                    var state = res.getState();
                    if(state == 'SUCCESS'){
                        component.find("overlayLib").notifyClose();
                        const toastEvent = $A.get("e.force:showToast");
                        toastEvent.setParams({
                            "title": "Success!",
                            "message": "The record has been updated successfully.",
                            "type": "success"
                        });
                        toastEvent.fire();
                        var iframe = document.getElementById('pdfpage');
                        iframe.src = iframe.src;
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
        }

        if(isSettingSortOpen == true){
            var selectedSort = component.get("v.selectedSort");
            console.log('selectedSort:::', selectedSort);
            if(selectedSort.length == 0){
                const toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": "Please Check!",
                    "message": 'Please select 1 column at least.',
                    "type": "info"
                });
                toastEvent.fire();
                return;
            }else{
                var action = component.get('c.updateSortFields');
                action.setParams({
                    'selectedSortFields':selectedSort,
                    'recordId': recordId
                });
                action.setCallback(this,function(res){
                    var state = res.getState();
                    if(state == 'SUCCESS'){
                        component.find("overlayLib").notifyClose();
                        const toastEvent = $A.get("e.force:showToast");
                        toastEvent.setParams({
                            "title": "Success!",
                            "message": "The record has been updated successfully.",
                            "type": "success"
                        });
                        toastEvent.fire();
                        var iframe = document.getElementById('pdfpage');
                        iframe.src = iframe.src;
                    }else {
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
        }

        if(currencyOpen == true){
            var selectedCurrencyOption = component.get('v.selectedCurrencyOption');
            var currencyChk;
            if(selectedCurrencyOption == 'TRUE') {
                currencyChk = true;
            } else {
                currencyChk = false;
            }
            if(currencyChk == null){
                const toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": "Please Check!",
                    "message": 'Please select 1 column at least.',
                    "type": "info"
                });
                toastEvent.fire();
                return;
            }else{
                var action = component.get('c.updateCurrencySetup');
                action.setParams({
                    'recordId':recordId,
                    'currencyChk':currencyChk
                });
                action.setCallback(this, function(res){
                    var state = res.getState();
                    if(state == 'SUCCESS'){
                        component.find("overlayLib").notifyClose();
                        const toastEvent = $A.get("e.force:showToast");
                        toastEvent.setParams({
                            "title": "Success!",
                            "message": "The record has been updated successfully.",
                            "type": "success"
                        });
                        toastEvent.fire();
                        var iframe = document.getElementById('pdfpage');
                        iframe.src = iframe.src;
                    }else{
                        console.error(res.getError());
                    }
                });
                $A.enqueueAction(action);
            }
        }

        if(sharkninjaOpen == true){
            var selectedSharkninjaOption = component.get('v.selectedSharkninjaOption');
            console.log('sharkninjaChk ::: ' + sharkninjaChk);
            var sharkninjaChk;
            if(selectedSharkninjaOption == 'TRUE') {
                sharkninjaChk = true;
            } else {
                sharkninjaChk = false;
            }
            console.log('sharkninjaChk ::: ' + sharkninjaChk);
            
            if(sharkninjaChk == null){
                const toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": "Please Check!",
                    "message": 'Please select 1 column at least.',
                    "type": "info"
                });
                toastEvent.fire();
                return;
            }else{
                var action = component.get('c.updateSharkninjaSetup');
                action.setParams({
                    'recordId':recordId,
                    'sharkninja':sharkninjaChk
                });
                action.setCallback(this, function(res){
                    var state = res.getState();
                    if(state == 'SUCCESS'){
                        component.find("overlayLib").notifyClose();
                        const toastEvent = $A.get("e.force:showToast");
                        toastEvent.setParams({
                            "title": "Success!",
                            "message": "The record has been updated successfully.",
                            "type": "success"
                        });
                        toastEvent.fire();
                        var iframe = document.getElementById('pdfpage');
                        iframe.src = iframe.src;
                    }else{
                        console.error(res.getError());
                    }
                });
                $A.enqueueAction(action);
            }
        }

        if(bankOpen == true){
            var selectedBankShowOption = component.get('v.selectedBankShowOption');
            var bankChk;
            if(selectedBankShowOption == 'TRUE') {
                bankChk = true;
            } else {
                bankChk = false;
            }
            if(bankChk == null){
                const toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": "Please Check!",
                    "message": 'Please select 1 column at least.',
                    "type": "info"
                });
                toastEvent.fire();
                return;
            }else{
                var action = component.get('c.updateBankSetup');
                action.setParams({
                    'recordId':recordId,
                    'bankChk':bankChk
                });
                action.setCallback(this, function(res){
                    var state = res.getState();
                    if(state == 'SUCCESS'){
                        component.find("overlayLib").notifyClose();
                        const toastEvent = $A.get("e.force:showToast");
                        toastEvent.setParams({
                            "title": "Success!",
                            "message": "The record has been updated successfully.",
                            "type": "success"
                        });
                        toastEvent.fire();
                        var iframe = document.getElementById('pdfpage');
                        iframe.src = iframe.src;
                    }else{
                        console.error(res.getError());
                    }
                });
                $A.enqueueAction(action);
            }
        }

        if(isSettingBankInfo){

            var selectedBankOption = component.get('v.selectedBankOption');

            if(selectedBankOption == null || selectedBankOption ==''){
                const toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": "Please Check!",
                    "message": 'Please select 1 column at least.',
                    "type": "info"
                });
                toastEvent.fire();
                return;
            }else{
                var action = component.get('c.updateBankOptionSetup');
                action.setParams({
                    'recordId':recordId,
                    'bankOption':selectedBankOption
                });
                action.setCallback(this, function(res){
                    var state = res.getState();
                    if(state == 'SUCCESS'){
                        component.find("overlayLib").notifyClose();
                        const toastEvent = $A.get("e.force:showToast");
                        toastEvent.setParams({
                            "title": "Success!",
                            "message": "The record has been updated successfully.",
                            "type": "success"
                        });
                        toastEvent.fire();
                        var iframe = document.getElementById('pdfpage');
                        iframe.src = iframe.src;
                    }else{
                        console.error(res.getError());
                    }
                });
                $A.enqueueAction(action);
            }
        }

        // var isSettingBankInfo = component.get('v.isSettingBankInfo');
        // var isSettingVendorBank = component.get('v.isSettingVendorBank');

        if(isSettingVendorBank) {
            
            var selectedVendorBank = component.get('v.selectedVendorBank');

            if(selectedVendorBank == '' || selectedVendorBank == null){
                const toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "message": 'Please select 1 column at least.',
                    "type": "info"
                });
                toastEvent.fire();
                return;
            }else{

                var updateBankOptionAction = component.get('c.updateBankOptionSetup');
                updateBankOptionAction.setParams({
                    'recordId':recordId,
                    'bankOption':'Vendor'
                });
                updateBankOptionAction.setCallback(this, function(res){
                    var state = res.getState();
                    if(state == 'SUCCESS'){

                        var updateVendorBankAction = component.get('c.updateVendorBankSetup');
                        updateVendorBankAction.setParams({
                            'recordId':recordId,
                            'vendorBank':selectedVendorBank
                        });
                        updateVendorBankAction.setCallback(this, function(res2){
                            var state2 = res2.getState();
                            if(state2 == 'SUCCESS'){
                                component.find("overlayLib").notifyClose();
                                const toastEvent = $A.get("e.force:showToast");
                                toastEvent.setParams({
                                    "title": "Success!",
                                    "message": "The record has been updated successfully.",
                                    "type": "success"
                                });
                                toastEvent.fire();
                                var iframe = document.getElementById('pdfpage');
                                iframe.src = iframe.src;
                            }else{
                                console.error(res2.getError());
                            }
                        });
                        $A.enqueueAction(updateVendorBankAction);
                    }else{
                        console.error(res.getError());
                    }
                });
                $A.enqueueAction(updateBankOptionAction);

                
                component.find("selectedVendorBank").set("v.value", component.get('v.selectedVendorBank'));

                component.find('recordEditForm').submit();
            }
        }

        if(languageOpen == true){
            var selectedLanguageOption = component.get('v.selectedLanguageOption');
            console.log('selectedLanguageOption ::: ' , selectedLanguageOption);
            var languageChk;
            if(selectedLanguageOption == 'TRUE') {
                languageChk = true;
            } else {
                languageChk = false;
            }
            if(languageChk == null){
                const toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": "Please Check!",
                    "message": 'Please select 1 column at least.',
                    "type": "info"
                });
                toastEvent.fire();
                return;
            }else{
                var action = component.get('c.updateLanguageSetup');
                action.setParams({
                    'recordId':recordId,
                    'languageChk':languageChk
                });
                action.setCallback(this, function(res){
                    var state = res.getState();
                    if(state == 'SUCCESS'){
                        component.find("overlayLib").notifyClose();
                        const toastEvent = $A.get("e.force:showToast");
                        toastEvent.setParams({
                            "title": "Success!",
                            "message": "The record has been updated successfully.",
                            "type": "success"
                        });
                        toastEvent.fire();
                        var iframe = document.getElementById('pdfpage');
                        iframe.src = iframe.src;
                    }else{
                        console.error(res.getError());
                    }
                });
                $A.enqueueAction(action);
            }
        }

        if(titleOpen == true) {
            var selectedTitle = component.get('v.selectedTitle');
            var action = component.get('c.updateTitleSetup');
            action.setParams({
                'recordId':recordId,
                'title':selectedTitle,
            });
            action.setCallback(this, function(res){
                var state = res.getState();
                if(state == 'SUCCESS'){
                    // $A.get('e.force:refreshView').fire();
                    component.find("overlayLib").notifyClose();
                    const toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": "Success!",
                        "message": "The record has been updated successfully.",
                        "type": "success"
                    });
                    toastEvent.fire();
                    var iframe = document.getElementById('pdfpage');
                    iframe.src = iframe.src;
                }else{
                    console.error(res.getError());
                }

            });
            $A.enqueueAction(action);
        }

        if(pageLayoutOpen == true){
            var selectedpageLayoutOptions = component.get('v.selectedpageLayoutOptions');
            var choiceLayout;
            if(selectedpageLayoutOptions == 'TRUE') {
                choiceLayout = true;
            } else {
                choiceLayout = false;
            }
            if(choiceLayout == null){
                const toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": "Please Check!",
                    "message": 'Please select 1 column at least.',
                    "type": "info"
                });
                toastEvent.fire();
                return;
            }else{
                var action = component.get('c.updatePageLayoutSetup');
                action.setParams({
                    'recordId':recordId,
                    'pageLayout':choiceLayout
                });
                action.setCallback(this, function(res){
                    var state = res.getState();
                    if(state == 'SUCCESS'){
                        component.find("overlayLib").notifyClose();
                        const toastEvent = $A.get("e.force:showToast");
                        toastEvent.setParams({
                            "title": "Success!",
                            "message": "The record has been updated successfully.",
                            "type": "success"
                        });
                        toastEvent.fire();
                        var iframe = document.getElementById('pdfpage');
                        iframe.src = iframe.src;
                    }else{
                        console.error(res.getError());
                    }
                });
                $A.enqueueAction(action);
            }
        }
        if(isClientContactOpen) {
            console.log('isClientContactOpen');
            var selectedContact = component.get('v.selectedContact');
            var saveContacts = '';
            for (var i = 0; i < selectedContact.length; i++) {
                saveContacts += selectedContact[i] + ',';
            }
            // if(saveContacts == '') {
            //     const toastEvent = $A.get("e.force:showToast");
            //     toastEvent.setParams({
            //         "title": "Please Check!",
            //         "message": 'Please select 1 column at least.',
            //         "type": "info"
            //     });
            //     toastEvent.fire();
            //     return;
            // } else {
                var action = component.get('c.updateSelectedContacts');
                action.setParams({
                    'recordId': component.get('v.recordId'),
                    'selectedContacts':saveContacts
                });
                action.setCallback(this,function(res){
                    var state = res.getState();
                    console.log('state: ', state);
                    if(state == 'SUCCESS'){
                        component.find("overlayLib").notifyClose();
                        const toastEvent = $A.get("e.force:showToast");
                        toastEvent.setParams({
                            "title": "Success!",
                            "message": "The record has been updated successfully.",
                            "type": "success"
                        });
                        toastEvent.fire();
                        var iframe = document.getElementById('pdfpage');
                        iframe.src = iframe.src;
                    } else {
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
        // }
        if(isSettingLVMHOpen){
            let selectedLVMHProduct = component.get('v.selectedLVMHProduct');
            let selectedLVMHKorEng = component.get('v.selectedLVMHKorEng');
            let LVMHProductList = component.get('v.LVMHProductList');
            let address = LVMHProductList.filter(product => product.Id == selectedLVMHProduct)[0].Address__c;
            let companyKor = LVMHProductList.filter(product => product.Id == selectedLVMHProduct)[0].Company_Kor__c;
            let companyEng = LVMHProductList.filter(product => product.Id == selectedLVMHProduct)[0].Company_Eng__c;
            let company = selectedLVMHKorEng == 'Company_Kor' ? companyKor : companyEng;
            const params = {'recordId': recordId, 'company': company, 'address': address};
            helper.fetchData(component, 'updateToLVMH', params)
            .then($A.getCallback(function(response) {
                component.find("overlayLib").notifyClose();
                const toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": "Success!",
                    "message": "The record has been updated successfully.",
                    "type": "success"
                });
                toastEvent.fire();
                let iframe = document.getElementById('pdfpage');
                iframe.src = iframe.src;
            }))
        }
    },
    handleLVMHProduct: function(component, event, helper) {
        var selectedOptionValue = event.getParam("value");
        component.set('v.selectedLVMHProduct', selectedOptionValue)
    }

})