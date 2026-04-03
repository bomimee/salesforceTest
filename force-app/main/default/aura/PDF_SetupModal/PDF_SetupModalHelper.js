/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 07-09-2025
 * @last modified by  : JangJunHee
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   09-02-2024   geonsang.park@sobetec.com   Initial Version
**/
({
    toast : function(cmp, title, message, variant){
        cmp.find('notifLib').showToast({
            "title": title,
            "message": message,
            "variant": variant
        });
    },
    getPromise : function(action){
		return new Promise($A.getCallback(function(resolve, reject){
			action.setCallback(this, function(response){
				let state = response.getState()

				if(state === 'SUCCESS'){
					resolve(response.getReturnValue())
				}else{
					reject(response.getError())
				}
			})

			$A.enqueueAction(action);
		}))
	},
	fetchData: function(component, method, param) {
        return new Promise($A.getCallback(function(resolve, reject) {
            try {
                let action = component.get('c.' + method);
                action.setParams(param);
                action.setCallback(this, function(res) {
                    let state = res.getState();
                    if (state === 'SUCCESS') {
                        resolve(res.getReturnValue());
                    } else if (state === 'ERROR') {
                        let proxy = res.getError();
                        let errorMessage = JSON.stringify(proxy[0].message);
                        let toastEvent = $A.get("e.force:showToast");
                        toastEvent.setParams({
                            "title": 'Error',
                            "message": errorMessage,
                            "type": 'Error'
                        });
                        toastEvent.fire();
                        reject(res.getError());
                    }
                });
                $A.enqueueAction(action);
            }
            catch(ex){
                $A.log("callback error", ex);
                console.error(ex);
            }
        }));
    },
    checkLVMH: function(component){
        const params = {'billingId': component.get('v.recordId')};
        this.fetchData(component, 'isLVMHCheck', params)
        .then($A.getCallback(function(response) {
            if (!$A.util.isEmpty(response)) {
                if(response){
                    let options = component.get('v.options');
                    options.push({'label':'LVMH','value':'LVMH'});
                    component.set('v.options', options);
                }
            }
        }))
    },
    setLVMHProductOptions: function(component){
        // LVMHProductOptions
        this.fetchData(component, 'fetchLVMHProductOptions', {})
        .then($A.getCallback(function(response) {
            if (!$A.util.isEmpty(response)) {
                component.set('v.LVMHProductList', response);
                let LVMHProductOptions = component.get('v.LVMHProductOptions');
                for(let product of response) {
                    var item = {"label": product.Name , "value": product.Id};
                    LVMHProductOptions.push(item);
                }
                component.set('v.LVMHProductOptions', LVMHProductOptions);
            }
        }))
    },

    checkRecordType: function(component){
        const params = {'recordId': component.get('v.recordId')};
        this.fetchData(component, 'getInit', params)
        .then($A.getCallback(function(response) {
            if (!$A.util.isEmpty(response)) {
                console.log('response:::', JSON.stringify(response,null,2));
                var setupOptions = component.get('v.options');
                if (response.BillingRecordTypeName != "Fee") {
                    var option = {"label": 'Client Contact' , "value": 'clientContact'};
                    var option2 = {'label':'Subtotal','value':'ShowSubtotal'};
                    var option3 = {'label':'Credit Note','value':'ShowCreditNote'};                    
                    setupOptions.push(option);
                    setupOptions.push(option2);
                    setupOptions.push(option3);
                    console.log(component.get('v.invoiceType'));
                    
                    if(component.get('v.invoiceType').includes('GC_AC_M') || component.get('v.invoiceType').includes('GC_T_AC_T')){
                        var option4 = {'label':'Total Layout','value':'TotalLayout'};
                        setupOptions.push(option4);
                    }
                    if(component.get('v.invoiceType').includes('G_AC') || component.get('v.invoiceType').includes('G_CN') || 
                    component.get('v.invoiceType').includes('G_GC_AC') || component.get('v.invoiceType').includes('G_GC_T')){
                        var option5 = {'label':'Total Row','value':'TotalRow'};
                        setupOptions.push(option5);
                    }
                }
                component.set('v.options', setupOptions);
            }
        }))
    },

    getSettingData : function(component){
        let params = {'recordId' : component.get('v.recordId')};
        let action = component.get('c.getSettingData');
        action.setParams(params);
        action.setCallback(this, function(res){
            let state = res.getState();
            if(state == 'SUCCESS'){
                let resValue = res.getReturnValue();
                console.log(resValue);
                component.set('v.selectedCurrencyOption',resValue.ForCurrency__c ? 'TRUE' : 'FALSE');
                component.set('v.selectedpageLayoutOptions',resValue.PageLayout__c ? 'TRUE' : 'FALSE');
                if(component.get('v.invoiceType').includes('CN')){
                    component.set('v.selectedshowSubtotalOptions','TRUE');
                }else{
                    component.set('v.selectedshowSubtotalOptions',resValue.Show_Subtotal__c ? 'TRUE' : 'FALSE');
                }
                component.set('v.selectedshowCreditNoteOptions',resValue.Show_CreditNote__c ? 'TRUE' : 'FALSE');
                component.set('v.selectedshowTotalRowOptions',resValue.Total_Row__c ? 'TRUE' : 'FALSE');
                component.set('v.selectedTotalLayoutOptions',resValue.Total_Layout__c ? 'TRUE' : 'FALSE');
                component.set('v.selectedLanguageOptions',resValue.IsLanguage__c ? 'TRUE' : 'FALSE');
                component.set('v.selectedBankOption',resValue.SelectedBankOption__c == null ? 'Client' : resValue.SelectedBankOption__c);
                component.set('v.selectedVendorBank',resValue.SelectedVendorBank__c == null ? null : resValue.SelectedVendorBank__c);
            }else{
                console.log('error ::: ', res.getError());                
            }
        });
        $A.enqueueAction(action);
    },
})