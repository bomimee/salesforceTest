/**
 * @description       :
 * @author            : geonsang.park@sobetec.com
 * @group             :
 * @last modified on  : 10-08-2024
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   04-19-2024   geonsang.park@sobetec.com   Initial Version
**/
({
    spinnerToggle: function (component) {
        let spinner = component.find("mySpinner");
        $A.util.toggleClass(spinner, "slds-hide");
    },
    showActionErrorMessage: function (res) {
        let message = "error.";
        console.log(res.getError());
        for (let errorObj of res.getError()) {
            if (errorObj.pageErrors) {
                for (let pageErrorObj of errorObj.pageErrors) {
                    message = pageErrorObj.message;
                    break;
                }
            } else {
                message = errorObj.message;
                break;
            }
        }
        this.showMessage(message, "error");
    },
    showMessage: function (message, type) {
        let title = "Success!";
        let durationTaost = 5000;
        if (type == "error") {
            title = "Error!";
            durationTaost = 10000;
        }else if(type == 'info'){
            title = 'Info!'
            durationTaost = 10000;
        }// 24.08.09 수정
        else if(type == 'warning') {
            title = 'Warning!'
            durationTaost = 10000;
        }


        let toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": title,
            "message": message,
            "type": type,
            "duration": durationTaost
        });
        toastEvent.fire();
    },
    fetchData: function (component, method, param) {
        return new Promise($A.getCallback(function (resolve, reject) {
            try {
                let action = component.get('c.' + method);
                if (param != undefined) {
                    action.setParams(param);
                }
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
    // autoEditBillingLocalAmount : function(billingDetailObj) {
    //     billingDetailObj.BillingLocalAmount__c = Math.round(billingDetailObj.BillingInputAmount__c / billingDetailObj.BookingItem__r.Estimate__r.Campaign__r.ExchangeRate__c);
    // },
    // autoEditBillingBaseAmount : function(billingDetailObj) {
    //     var vendorNet = 0;
    //     var vendorGross = 0;
    //     if (billingDetailObj.BillingInputType__c == "Vendor Net") {
    //         vendorNet = this.nullToZero(billingDetailObj.BillingLocalAmount__c);
    //         vendorGross = Math.ceil(this.nullToZero(billingDetailObj.BillingLocalAmount__c) / (1 - this.nullToZero(billingDetailObj.BookingItem__r.MC__c) / 100));
    //     } else if (billingDetailObj.BillingInputType__c == "Vendor Gross") {
    //         vendorNet = Math.ceil(this.nullToZero(billingDetailObj.BillingLocalAmount__c) * (1 - this.nullToZero(billingDetailObj.BookingItem__r.MC__c) / 100));
    //         vendorGross = this.nullToZero(billingDetailObj.BillingLocalAmount__c);
    //     }

    //     var agencyCommission = 0;
    //     if (billingDetailObj.BookingItem__r.ACType__c == "On Net") {
    //         agencyCommission = Math.round(vendorNet * this.nullToZero(billingDetailObj.BookingItem__r.AC__c) / 100);
    //     } else if (billingDetailObj.BookingItem__r.ACType__c == "On Gross") {
    //         agencyCommission = Math.round(vendorGross * this.nullToZero(billingDetailObj.BookingItem__r.AC__c) / 100);
    //     }
    //     var brokerFeeAmount = 0;
    //     if (billingDetailObj.BookingItem__r.BrokerFeeType__c == "On Net") {
    //         brokerFeeAmount = Math.round(vendorNet * this.nullToZero(billingDetailObj.BookingItem__r.BrokerFee__c) / 100);
    //     } else if (billingDetailObj.BookingItem__r.BrokerFeeType__c == "On Gross") {
    //         brokerFeeAmount = Math.round(vendorGross * this.nullToZero(billingDetailObj.BookingItem__r.BrokerFee__c) / 100);
    //     }

    //     billingDetailObj.VendorNetForExecuting__c = vendorNet;
    //     billingDetailObj.AgencyCommissionForExecuting__c = agencyCommission;
    //     billingDetailObj.BrokerFeeAmountForExecuting__c = brokerFeeAmount;
    // },
    // autoEditBillingGrossCost : function(billingDetailObj) {
    //     var vendorNet = this.nullToZero(billingDetailObj.VendorNetForExecuting__c);
    //     var agencyCommission = this.nullToZero(billingDetailObj.AgencyCommissionForExecuting__c);
    //     billingDetailObj.BillingGrossCost__c = parseInt(vendorNet) + parseInt(agencyCommission);
    // },
    nullToZero: function (changeObj) {
        if (changeObj == null || changeObj == undefined || changeObj == "") {
            changeObj = 0;
        }
        return changeObj;
    },
    billingDetailCheck: function (billingDetailObj, bookingItemNo, kbn) {
        let supportInfoForMsg = "[Billing Detail : " + billingDetailObj.Name + "]";
        if (!billingDetailObj.Credit_Note__c) {
            if ($A.util.isEmpty(billingDetailObj.StartDate__c)) {
                // 24.08.09 수정
                // this.showMessage("Start Date is not enter." + supportInfoForMsg, "error");
                this.showMessage("Start Date is not enter." + supportInfoForMsg, "warning");
                return false;
            }
            if ($A.util.isEmpty(billingDetailObj.EndDate__c)) {
                // 24.08.09 수정
                // this.showMessage("End Date is not enter." + supportInfoForMsg, "error");
                this.showMessage("End Date is not enter." + supportInfoForMsg, "warning");
                return false;
            }
            if (!this.dateCheck(billingDetailObj.StartDate__c)) {
                // 24.08.09 수정
                // this.showMessage("Start Date is not the Correct Date." + supportInfoForMsg, "error");
                this.showMessage("Start Date is not the Correct Date." + supportInfoForMsg, "warning");
                return false;
            }
            if (!this.dateCheck(billingDetailObj.EndDate__c)) {
                // 24.08.09 수정
                // this.showMessage("End Date is not the Correct Date." + supportInfoForMsg, "error");
                this.showMessage("End Date is not the Correct Date." + supportInfoForMsg, "warning");
                return false;
            }
            if ($A.util.isEmpty(billingDetailObj.StartDate__c)) {
                // 24.08.09 수정
                // this.showMessage("When you enter the End Date you must enter the Start Date." + supportInfoForMsg, "error");
                this.showMessage("When you enter the End Date you must enter the Start Date." + supportInfoForMsg, "warning");
                return false;
            }
            // Start Date > End Date
            let startTime = new Date(Date.parse(billingDetailObj.StartDate__c));
            let endTime = new Date(Date.parse(billingDetailObj.EndDate__c));
            if (startTime > endTime) {
                // 24.08.09 수정
                // this.showMessage("The Start Date must be before the End Date." + supportInfoForMsg, "error");
                this.showMessage("The Start Date must be before the End Date." + supportInfoForMsg, "warning");
                return false;
            }
            // if ( !billingDetailObj.Credit_Note__c && billingDetailObj.ActualCost__c > billingDetailObj.PlanCost__c) {
            //     this.showMessage("Actual Cost cannot be greater than the Plan Cost." + supportInfoForMsg, "error");
            //     return false;
            // }
            if (billingDetailObj.BillingCost__c > billingDetailObj.ActualCost__c) {
                // 24.08.09 수정
                // this.showMessage("Billing Cost cannot be greater than the Actual Cost." + supportInfoForMsg, "error");
                this.showMessage("Billing Cost cannot be greater than the Actual Cost." + supportInfoForMsg, "warning");
                return false;
            }
            if (billingDetailObj.AgencyCommissionForBilling__c > billingDetailObj.AgencyCommissionForActual__c) {
                // 24.08.09 수정
                // this.showMessage("Billing Agency Commission cannot be greater than the Actual Agency Commission." + supportInfoForMsg, "error");
                this.showMessage("Billing Agency Commission cannot be greater than the Actual Agency Commission." + supportInfoForMsg, "warning");
                return false;
            }
            if (billingDetailObj.MediaCommissionForBilling__c > billingDetailObj.MediaCommissionForActual__c) {
                // 24.08.09 수정
                // this.showMessage("Billing Media Commission cannot be greater than the Actual Media Commission." + supportInfoForMsg, "error");
                this.showMessage("Billing Media Commission cannot be greater than the Actual Media Commission." + supportInfoForMsg, "warning");
                return false;
            }
            if (!/^[^|]*$/.test(billingDetailObj.InvoiceDescription__c)) {
                // 24.08.09 수정
                // this.showMessage("You cannot include the '|' symbol in the Invoice Remark.", "error");
                this.showMessage("You cannot include the '|' symbol in the Invoice Remark.", "warning");
                return false;
            }
            const description = billingDetailObj.InvoiceDescription__c;
            if (description && description.length > 59) {
                // 24.08.09 수정
                // this.showMessage("Media Plan Remark can't be more than 60 characters long." + supportInfoForMsg, "error");
                this.showMessage("Media Plan Remark can't be more than 60 characters long." + supportInfoForMsg, "warning");
                return false;
            }

            const BillDescription1 = billingDetailObj.BillDescription1__c;
            if (BillDescription1 && BillDescription1.length > 59) {
                // 24.08.09 수정
                // this.showMessage("BillDescription1 can't be more than 60 characters long." + supportInfoForMsg, "error");
                this.showMessage("BillDescription1 can't be more than 60 characters long." + supportInfoForMsg, "warning");
                return false;
            }
            const BillDescription2 = billingDetailObj.BillDescription2__c;
            if (BillDescription2 && BillDescription2.length > 59) {
                // 24.08.09 수정
                // this.showMessage("BillDescription2 can't be more than 60 characters long." + supportInfoForMsg, "error");
                this.showMessage("BillDescription2 can't be more than 60 characters long." + supportInfoForMsg, "warning");
                return false;
            }
            const BillDescription3 = billingDetailObj.BillDescription3__c;
            if (BillDescription3 && BillDescription3.length > 59) {
                // 24.08.09 수정
                // this.showMessage("BillDescription3 can't be more than 60 characters long." + supportInfoForMsg, "error");
                this.showMessage("BillDescription3 can't be more than 60 characters long." + supportInfoForMsg, "warning");
                return false;
            }
            const BillDescription4 = billingDetailObj.BillDescription4__c;
            if (BillDescription4 && BillDescription4.length > 59) {
                // 24.08.09 수정
                // this.showMessage("BillDescription4 can't be more than 60 characters long." + supportInfoForMsg, "error");
                this.showMessage("BillDescription4 can't be more than 60 characters long." + supportInfoForMsg, "warning");
                return false;
            }
        }
        // Credit Note의 Invoice Remark 정규식
        if (billingDetailObj.Credit_Note__c) {
            if (!/^[^|]*$/.test(billingDetailObj.InvoiceDescription__c)) {
                // 24.08.09 수정
                // this.showMessage("You cannot include the '|' symbol in the Invoice Remark of Credit Notes.", "error");
                this.showMessage("You cannot include the '|' symbol in the Invoice Remark of Credit Notes.", "warning");
                return false;
            }
        }
        if (billingDetailObj.Credit_Note__c) {
            const description = billingDetailObj.InvoiceDescription__c;
            if (description && description.length > 59) {
                // 24.08.09 수정
                // this.showMessage("Media Plan Remark can't be more than 60 characters long." + supportInfoForMsg, "error");
                this.showMessage("You cannot include the '|' symbol in the Invoice Remark of Credit Notes.", "warning");
                return false;
            }
        }
        return true;
    },
    dateCheck: function (strDate) {
        var intYear = parseInt(strDate.substr(0, 4));
        var intMonth = parseInt(strDate.substr(5, 2));
        var intDay = parseInt(strDate.substr(8, 2));
        var dt = new Date(intYear, intMonth - 1, intDay);

        return (intYear == dt.getFullYear() && intMonth - 1 == dt.getMonth() && intDay == dt.getDate());
    },
    createModal: function (component, modalComent, param, buttonInfo, header, cssClass, callbackFunction) {
        $A.createComponents([
            ['c:FileUploadConfirmModal', {
                coments: modalComent,
                param: param,
                fromComponentId: component.getGlobalId()
            }],
            ['c:ModalFooter', {}]
        ], function (components, status, error) {
            if (status === "SUCCESS") {
                let modalBody = components[0];
                let modalFooter = components[1];
                modalFooter.createButton(modalBody, buttonInfo);

                component.find('overlayLib').showCustomModal({
                    header: header,
                    body: modalBody,
                    footer: modalFooter,
                    showCloseButton: true,
                    cssClass: cssClass,
                    closeCallback: callbackFunction
                });
            }
        });
    },
    saveBillingDetails: function (component) {
        const that = this;
        const params = {
            "billingDetailList": component.get("v.billingDetailList"),
            "billingId": component.get("v.recordId")
        };
        this.fetchData(component, 'saveBillingDetails', params)
            .then($A.getCallback(function (response) {
                console.log('response :: ' , response);
                if (response == 'SUCCESS') {
                    that.showMessage("Success.", "success");

                    let navEvt = $A.get("e.force:navigateToSObject");
                    navEvt.setParams({
                        "recordId": component.get("v.recordId")
                    });
                    navEvt.fire();
                } else {
                    that.showMessage(response, "error");
                    that.spinnerToggle(component);
                    console.log('response :: ', response);
                    // this.spinnerToggle(component);
                }
            })).catch($A.getCallback(function (error) {
                console.log('error.length :: ' , error.length);
                if(error.length > 0){
                    if(error[0].pageErrors[0].statusCode == 'ENTITY_IS_LOCKED'){
                        that.showMessage('현재 Finance Approval 승인 요청이 완료되어, 빌링 정보 수정이 불가능합니다.', "info");
                        that.spinnerToggle(component);
                    }else{
                        that.showMessage(error, "error");
                        that.spinnerToggle(component);
                    }
                }else{
                    that.showMessage(error, "error");
                    that.spinnerToggle(component);
                }
                console.log('error ::: ' , error);
                $A.log("callback error", error);
            }))
    },

    sortBy: function (component, billingDetailList, field) {
        var sortAsc = component.get("v.sortAsc"),
            sortField = component.get("v.sortField"),
            records = billingDetailList;
        
        console.log('sort 339', JSON.stringify(billingDetailList));
        let newRecords = records.filter(detail => !(detail.MediaPlan__r.IsMerged__c == true && detail.IsMerged__c == false && !detail.Credit_Note__c));
		console.log('sort 339', JSON.stringify(newRecords));
        //sortAsc = sortField != field || !sortAsc;
        newRecords.sort(function (a, b) {
            var t1 = a[field] == b[field],
                t2 = (!a[field] && b[field]) || (a[field] < b[field]);
            return t1 ? 0 : (sortAsc ? -1 : 1) * (t2 ? 1 : -1);
        });

        /* records.sort(function(a,b){
             var t1 = a[field] == b[field],
                 t2 = (!a[field] && b[field]) || (a[field] < b[field]);
             return t1? 0: (sortAsc?-1:1)*(t2?1:-1);
         });*/

        component.set("v.sortAsc", sortAsc);
        component.set("v.sortField", field);
        console.log('help 353:::', JSON.stringify(component.get('v.billingDetailList')));
        component.set("v.billingDetailList", newRecords);
        console.log('help 355:::', JSON.stringify(component.get('v.billingDetailList')));
        
    },
    autoBillingMCAmount: function (billingDetailObj) {
        const billingCost = this.nullToZero(billingDetailObj.BillingCost__c);
        const mc = this.nullToZero(billingDetailObj.MediaPlan__r.MC__c);

        if (this.nullToZero(mc) > 0) {
            billingDetailObj.MediaCommissionForBilling__c = Math.round(billingCost * mc / 100);
        }
    },
    autoBillingACAmount: function (billingDetailObj) {
        const billingCost = this.nullToZero(billingDetailObj.BillingCost__c);
        const mediaCommissionForBilling = this.nullToZero(billingDetailObj.MediaCommissionForBilling__c);
        const billingCostNet = billingCost - mediaCommissionForBilling;
        const acType = this.nullToZero(billingDetailObj.MediaPlan__r.ACType__c);
        const ac = this.nullToZero(billingDetailObj.MediaPlan__r.AC__c);

        if (this.nullToZero(billingCostNet) > 0) {
            if (acType == 'On Net') {
                billingDetailObj.AgencyCommissionForBilling__c = Math.round(billingCostNet * ac / 100);
            } else {
                billingDetailObj.AgencyCommissionForBilling__c = Math.round(billingCost * ac / 100);
            }
        }
    },
    init: function (component, event, helper) {
        console.log('init');
        let isOrderBy = '';
        if(component.get('v.isOrderBy') != undefined && component.get('v.isOrderBy') != null && component.get('v.isOrderBy') != ''){
            isOrderBy = component.get('v.isOrderBy');
        }
        helper.fetchData(component, 'getBillingDetailsSort', {
            "billingId": component.get("v.recordId"),isOrderBy:isOrderBy
        }).then($A.getCallback(function (response) {
            console.log('response::' ,JSON.stringify(response,null,2));
            let newResponse = response.filter(detail => !(detail.MediaPlan__r.IsMerged__c == true && detail.IsMerged__c == false && !detail.Credit_Note__c));
            
            console.log('newResponse:::', JSON.stringify(newResponse,null,2));
            // helper.sortBy(component, response, "MediaPlanDetail__c");
            let loopStartName = '';
            let planTotalActualCost = 0;
            let planTotalAgencyCommission = 0;
            let planTotalMediaCommission = 0;
            for(var obj of response){
                if(obj.InvoiceDescription__c == null || obj.InvoiceDescription__c == '' || obj.InvoiceDescription__c == undefined){
                    if(obj.MediaPlan__r.Description__c != null || obj.MediaPlan__r.Description__c != undefined){
                        obj.InvoiceDescription__c = obj.MediaPlan__r.Description__c;
                    }
                }
                if(loopStartName != obj.MediaPlan__r.Name){
                    if(!obj.Credit_Note__c && (obj.MediaPlan__r.IsMerged__c && !obj.IsMerged__c || !obj.MediaPlan__r.IsMerged__c && !obj.IsMerged__c)){
                        // if(obj.MediaPlan__r.AC__c != 0){
                        //     obj.AgencyCommissionForActual__c = Math.round(obj.ActualCost__c * (obj.MediaPlan__r.AC__c / 100));
                        //     // obj.AgencyCommissionForBilling__c = obj.AgencyCommissionForActual__c;
                        // }
                        loopStartName = obj.MediaPlan__r.Name;
                        planTotalActualCost += obj.MediaPlan__r.GrossCost__c;
                        planTotalAgencyCommission += obj.MediaPlan__r.AgencyCommission__c;
                        planTotalMediaCommission += obj.MediaPlan__r.MediaCommission__c;
                    }
                }
            }
            component.set("v.billingDetailList", newResponse);
            component.set('v.planTotalActualCost',planTotalActualCost);
            component.set('v.planTotalAgencyCommission',planTotalAgencyCommission);
            component.set('v.planTotalMediaCommission',planTotalMediaCommission);

            console.log('planTotalActualCost::: ', planTotalActualCost);
            console.log('planTotalAgencyCommission::: ', planTotalAgencyCommission);
            console.log('planTotalMediaCommission::: ', planTotalMediaCommission);


            const params = { "billingDetails": response };
            if (response.length > 0 && response[0].Status__c == 'Billing Accepted') {
                component.set("v.isBillingAccepted", true);
            }
            return helper.fetchData(component, 'getIOFiles', params);
        })).then($A.getCallback(function (response) {
            if (!$A.util.isEmpty(response)) {
                let fileInfoList = response;
                console.log(fileInfoList);
                component.set('v.fileList', fileInfoList);
            }
            return helper.fetchData(component, 'isFinance', { "billingId": component.get("v.recordId") });
        })).then($A.getCallback(function (response) {
            component.set('v.isFinance', response);
            return helper.fetchData(component, 'isBuyer', { "billingId": component.get("v.recordId") });
        })).then($A.getCallback(function (response) {
            component.set('v.isBuyer', response);
            return helper.fetchData(component, 'isPlanner', { "billingId": component.get("v.recordId") });
        })).then($A.getCallback(function (response) {
            component.set('v.isPlanner', response);
        })).catch($A.getCallback(function (error) {
            console.error(' 1 ' + error);
        }))
    },
})