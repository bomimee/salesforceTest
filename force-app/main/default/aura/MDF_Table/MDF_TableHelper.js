/**
 * @description       :
 * @author            : geonsang.park@sobetec.com
 * @group             :
 * @last modified on  : 2024-08-09
 * @last modified by  : chungwoo.lee@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   04-23-2024   geonsang.park@sobetec.com   Initial Version
**/
({
    spinnerToggle: function (component) {
        var spinner = component.find("mySpinner");
        $A.util.toggleClass(spinner, "slds-hide");
    },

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

    showMessage: function (message, type) {
        var title = "Success!";
        if (type == "error") {
            title = "Error!";
        }// 24.08.09 수정 
        else if(type == "warning") {
            title = "Warning!";
        }
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": title,
            "message": message,
            "type": type
        });
        toastEvent.fire();
    },

    sendingTosent: function (billingDetailObj) {
        billingDetailObj.LineCheck__c = false;
        billingDetailObj.Generated__c = true;
        return billingDetailObj;
    },
    setLineCheckboxDisplay: function (dataList) {
        if (!$A.util.isEmpty(dataList)) {
            for (let data of dataList) {
                if (data.MediaPlan__r != null) {
                    data["linkCheckDisable"] = false;
                    let campaignName = data.MediaPlan__r.Campaign__r.Name;
                    if (!$A.util.isEmpty(campaignName)) {
                        // 2023-10-27 장하영 부장 답변 반영
                        data["ScheduleCode"] = campaignName.substring(0, 12); // campaignName.substring(0,8)
                    }
                    if (data.BillingYear__c != 0 || data.BillingMonth__c != 0) {
                        data["BillingMonth"] = data.BillingYear__c + '-' + String(data.BillingMonth__c).padStart(2, "0");
                        data["BookingMonth"] = data.BookingYear__c + '-' + String(data.BookingMonth__c).padStart(2, "0");
                    }
                }
            }
        }
        return dataList;
    },
    getAgencyList: function (component) {
        this.fetchData(component, 'fetchAgencyList', null)
            .then($A.getCallback(function (res) {
                let searchAgency = component.get('v.searchAgency');
                for (let agency of res) {
                    searchAgency.push({ label: agency.AgencyCode__c, value: agency.Name })
                }
                component.set("v.searchAgency", searchAgency);
            }));
    },
    getMediatypeList: function (component) {
        this.fetchData(component, 'fetchMediatypeList', null)
            .then($A.getCallback(function (res) {
                let mediaTypeList = component.get('v.mediaTypeList');
                for (let mediaType of res) {
                    if(!mediaType.noMdfCreate__c) {
                        mediaTypeList.push({ label: mediaType.Name, value: mediaType.Name })
                    }
                }
                component.set("v.mediaTypeList", mediaTypeList);
            }));
    },
    // getMDF: function(component){
    //     const that = this;
    //     console.log(component.get('v.billedType'));
    //     const params = {'product':'',
    //                     'client': '',
    //                     'campaign':'',
    //                     'estimate':'',
    //                     'seaConAgencyType': component.get('v.seaConAgencyType'),
    //                     'strMonth':'',
    //                     'seaItemNo': component.find("seaItemNo").get("v.value"),
    //                     'seaConSearchType': component.find('seaConSearchType').get('v.value'), // All, Accrual, Billing, Prebill
    //                     'seaDisplayType': component.get('v.seaDisplayType'),
    //                     // 'canceled': false,
    //                     'billingDetailStatus': component.get('v.billingDetailStatus'),
    //                     'billedType': component.get('v.billedType')};
    //     that.fetchData(component, 'getMDF', params)
    //     .then($A.getCallback(function(res){
    //         let billingData = res;
    //         console.log(billingData);
    //         // component.set('v.billingData', that.setLineCheckboxDisplay(billingData));
    //         that.spinnerToggle(component);
    //     })).catch($A.getCallback(function(error){
    //         that.showMessage(error, 'error');
    //     }))
    // },
    dataClear: function (component, event, helper) {
        var allCheckObj = component.find("AllCheck").get("v.value");
        if (allCheckObj) {
            component.find('AllCheck').set('v.value', false);
            var allCheckObj = component.find("AllCheck").get("v.value");
        }

        var billingDetailList = component.get("v.billingData");
        if ($A.util.isEmpty(billingDetailList)) {
            return;
        }
        var start = component.get("v.start");
        var end = component.get("v.end");
        for (; start < end; start++) {
            if (billingDetailList[start].LineCheck__c) {
                billingDetailList[start].LineCheck__c = false;
            }
        }
        component.get("v.billingData", billingDetailList);
    },
    handleSearch: function (component) {
        const that = this;

        that.dataClear(component);
        let isOrderBy = '';
        if(component.get('v.isOrderBy') != undefined && component.get('v.isOrderBy') != null && component.get('v.isOrderBy') != ''){
            isOrderBy = component.get('v.isOrderBy');
        }
        let strMonth = component.find('searchStartDate').get('v.value');
        let seaDisplayType = component.get("v.seaDisplayType");
        let client = component.get('v.searchCampaignObj.Client__c');
        let seaConSearchType = component.find("seaConSearchType").get("v.value");
        let seaConAgencyType = component.get('v.seaConAgencyType');
        let estimate = component.get('v.seaConMediaPlanObj.Estimate__c');
        let campaign = component.find('searchCampaign').get('v.value');
        let product = component.get('v.searchCampaignObj.Product__c');
        let seaItemNo = ''; //component.find("seaItemNo").get("v.value");
        let searchBillingDetail = component.find('searchBillingDetail').get('v.value');
        let searchBilling = component.find('searchBilling').get('v.value');
        let mediaType = component.get('v.mediaType');
        let billingHold = component.get('v.billingHold');

        const params = {
            'product': product,
            'client': client,
            'campaign': campaign,
            'estimate': estimate,
            'seaConAgencyType': seaConAgencyType,
            'strMonth': strMonth,
            'seaItemNo': seaItemNo,
            'seaConSearchType': seaConSearchType,
            'seaDisplayType': seaDisplayType,
            'billingDetailStatus': component.get('v.billingDetailStatus'),
            'billedType': component.get('v.billedType'),
            'searchBNO': searchBilling,
            'searchBDNO': searchBillingDetail,
            'mediaType': mediaType,
            'billingHold': billingHold,
            'isOrderBy' : isOrderBy
        };

        that.displaySpinner(component);
        that.fetchData(component, 'getRowsPerPageFromKey', { key: component.get('v.target') })
            .then($A.getCallback(function (response) {
                component.set('v.pageRows', response);
                component.set('v.pageRowsOK', response);
                return that.fetchData(component, 'getMDF', params)
            }))
            .then($A.getCallback(function (res) {
                let returnData = res;
                console.log(returnData);
                if (seaDisplayType == "All") {
                    component.set("v.cancelEditAble", true);
                    component.set("v.mdfStatusDisplay", true);
                    component.set("v.billingData", that.setLineCheckboxDisplay(returnData));
                } else if (seaDisplayType == "Sending") {
                    component.set("v.cancelEditAble", true);
                    component.set("v.mdfStatusDisplay", false);
                    component.set("v.billingData", that.setLineCheckboxDisplay(returnData));
                } else if (seaDisplayType == 'ReGenerate') {
                    component.set("v.cancelEditAble", true);
                    component.set("v.mdfStatusDisplay", false);
                    component.set("v.billingData", that.setLineCheckboxDisplay(returnData));
                } else {
                    component.set("v.cancelEditAble", false);
                    component.set("v.mdfStatusDisplay", false);
                    component.set("v.billingData", that.setLineCheckboxDisplay(returnData));
                }
                that.hideSpinner(component);
            }));
    },
    setDefaultDate: function (component) {
        let today = new Date();
        component.find("searchStartDate").set("v.value", today.getFullYear() + "-" + (today.getMonth() + 1) + "-" + 1);
    },
    hideSpinner: function (component) {
        let mySpinner = component.find('mySpinner');
        $A.util.addClass(mySpinner, 'slds-hide');
    },
    displaySpinner: function (component) {
        let mySpinner = component.find('mySpinner');
        $A.util.removeClass(mySpinner, 'slds-hide');
    }
})