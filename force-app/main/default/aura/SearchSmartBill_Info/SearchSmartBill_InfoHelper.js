/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 06-03-2024
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   03-14-2024   geonsang.park@sobetec.com   Initial Version
**/
({
    fetchData: function (component, method, param) {
        return new Promise($A.getCallback(function (resolve, reject) {
            try {
                let action = component.get('c.' + method);
                if (param != undefined) {
                    action.setParams(param);
                }
                //action.setParams(param);
                action.setCallback(this, function (res) {
                    let state = res.getState();
                    if (state === 'SUCCESS') {
                        resolve(res.getReturnValue());
                    } else if (state === 'ERROR') {
                        var proxy = res.getError();
                        var errorMessage = JSON.stringify(proxy[0].message);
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
            } catch (ex) {
                $A.log("callback error", ex);
                console.error(ex);
            }
        }));
    },

    doInit : function(component, event, helper){
        let today = new Date();        
        let month = today.getMonth() + 1;
        let year = today.getFullYear();
        let firstDayOfMonth = new Date(year, month - 1, 1);
        let startDate = $A.localizationService.formatDate(firstDayOfMonth,'yyyy-MM-dd');        
        let lastDayOfMonth = new Date(year, month, 0);
        let endDate = $A.localizationService.formatDate(lastDayOfMonth,'yyyy-MM-dd');
        helper.fetchData(component, 'getRowsPerPageFromKey',{key:component.get('v.target')})
        .then($A.getCallback(function(response){
            component.set('v.pageRows', response);
            component.set('v.pageRowsOK', response);
            return helper.fetchData(component, 'getData',{searchType:component.get('v.searchType'),startDate:startDate, endDate:endDate})
            .then($A.getCallback(function(response){
                console.log(response);
                component.set('v.smartBill_InfoList',response);
                return helper.fetchData(component, 'getBatchDate',{})
                .then($A.getCallback(function(res){
                    if(!$A.util.isEmpty(res)){
                        console.log(res);
                        component.set('v.getMessage',res);
                        helper.fetchData(component, 'getUpdateDate',{})
                        .then($A.getCallback(function(res){
                            console.log(res);
                            let updateDate = $A.localizationService.formatDate(res,'yyyy-MM-dd HH:mm:ss');
                            console.log(updateDate);
                            component.set('v.getUpdateDate', updateDate);
                            helper.doSearch(component);
                        }));
                    }
                }))
            }))
        })).catch($A.getCallback(function(error){
            console.log(error);
        }))
    },
    spinnerToggle: function (component) {
        let spinner = component.find("mySpinner");
        $A.util.toggleClass(spinner, "slds-hide");
    },

    doSearch : function(component){
        let isOrderBy = '';
        if(component.get('v.isOrderBy') != undefined && component.get('v.isOrderBy') != null && component.get('v.isOrderBy') != ''){
            isOrderBy = component.get('v.isOrderBy');
        }
        let startDate = component.find('startDate').get('v.value');
        console.log('startDate:::' , startDate);
        let endDate = component.find('endDate').get('v.value');
        console.log('endDate:::' , endDate);
        let searchBilling = component.find('searchBilling').get('v.value');
        console.log('searchBilling:::' , searchBilling);
        let searchBillingDetail = component.find('searchBillingDetail').get('v.value');
        console.log('searchBillingDetail:::' , searchBillingDetail);
        let supComRegNo = component.find('supComRegNo').get('v.value');
        console.log('supComRegNo:::' , supComRegNo);
        let supComName = component.find('supComName').get('v.value');
        console.log('supComName:::' , supComName);
        let byrComRegNo = component.find('byrComRegNo').get('v.value');
        console.log('byrComRegNo:::' , byrComRegNo);
        let byrComName = component.find('byrComName').get('v.value');
        console.log('byrComName:::' , byrComName);
        let searchType = component.get('v.searchType');
        console.log('searchType:::' , searchType);
        let trusteeName = component.find('trusteeName').get('v.value');
        console.log('trusteeName:::' , trusteeName);
        let docStatus = component.get('v.docStatus');
        console.log('trusteeName:::' , trusteeName);
        let purposeCode = component.get('v.purposeCode');
        console.log('purposeCode:::' , purposeCode);
        let action = component.get('c.getSearchData');
        action.setParams({
            startDate:startDate,
            endDate:endDate,
            searchBilling:searchBilling,
            searchBillingDetail:searchBillingDetail,
            supComRegNo:supComRegNo,
            supComName:supComName,            
            byrComRegNo:byrComRegNo,
            byrComName:byrComName,            
            searchType:searchType,
            trusteeName:trusteeName,
            docStatus:docStatus,
            isOrderBy:isOrderBy,
            purposeCode:purposeCode
        });
        action.setCallback(this,function(res){
            console.log(res);
            console.log(res.getState());
            if(res.getState() == 'SUCCESS'){
                console.log(res.getReturnValue());
                component.set('v.smartBill_InfoList',res.getReturnValue());
            }else{
                console.log(res.getError());
            }
        })
        $A.enqueueAction(action);       

    },
})