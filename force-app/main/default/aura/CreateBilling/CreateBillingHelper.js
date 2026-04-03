/**
 * @description       :
 * @author            : geonsang.park@sobetec.com
 * @group             :
 * @last modified on  : 2024-08-12
 * @last modified by  : chungwoo.lee@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   03-05-2024   geonsang.park@sobetec.com   Initial Version
**/
({
    fetchData: function(component, method, param) {
        return new Promise($A.getCallback(function(resolve, reject) {
            try {
                let action = component.get('c.' + method);
                if(param != undefined)  {
                    action.setParams(param);
                }
                action.setCallback(this, function(res) {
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
    spinnerToggle: function (component) {
        let spinner = component.find("mySpinner");
        $A.util.toggleClass(spinner, "slds-hide");
    },
    showActionErrorMessage: function (res) {
        let message = "error.";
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
        if (type == "error") {
            title = "Error!";
        }// 24.08.09 수정
        else if(type == "warning") {
            title = "Warning!";
        }


        let toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": title,
            "message": message,
            "type": type
        });
        toastEvent.fire();
    },
    searchPlan: function (component) {
        const that = this;
        let isOrderBy = '';
        if(component.get('v.isOrderBy') != undefined && component.get('v.isOrderBy') != null && component.get('v.isOrderBy') != ''){
            isOrderBy = component.get('v.isOrderBy');
        }
        var seaConBillingMonth = component.get('v.seaConBillingMonth');
        var initsearch = component.get('v.initsearch');
        if(seaConBillingMonth == '' && !initsearch) {
            // TODO : 테스트 기간 billing month default 없음
            // component.set('v.seaConBillingMonth', $A.localizationService.formatDate(new Date(), "yyyy-MM"));
            component.set('v.initsearch', true);
        }
        const params = {
            "searchType": component.get("v.seaConSearchType"),
            "billingMonth": component.get("v.seaConBillingMonth"),
            "planStatus": component.get("v.planStatus"),
            "client": component.get("v.seaConCampaignObj.Client__c"),
            "estimate": component.get("v.seaConMediaPlanObj.Estimate__c"),
            "campaign": component.get("v.seaConMediaPlanObj.Campaign__c"),
            // "product": component.get("v.seaConCampaignObj.Product__c"),
            "billedDisplay": component.get("v.billedDisplay"),
            "media": component.get("v.seaConMediaPlanObj.Media__c"),
            // "mediaVendorMapping": component.get("v.seaConMediaPlanObj.MediaVendorMapping__r.MediaVendor__c"),
            "mediaVendorMapping": component.get("v.seaConMediaPlanObj.Vendor__c"),
            "campaignName": component.get("v.campaignName"),
            "Agency" : component.get("v.selectAgency"),
            'isOrderBy':isOrderBy
        };

        that.fetchData(component, 'getMediaPlans', params)
        .then($A.getCallback(function(response) {
            var billingDetails = [];
            var estimates = response;
            console.log(JSON.stringify(estimates),' ::: resp');
            // if(estimates.Campaign__r.Disposed__c){
            //     component.set('v.isEditUnabled', true);
            // }
            if (estimates != null) {
                if (component.get("v.expandALL")) {
                    for (let estimateObj of estimates) {
                        for (let mediaPlan of estimateObj.mediaPlans) {
                            mediaPlan.IsChecked__c = true;
                        }
                    }
                } else {
                    for (let estimateObj of estimates) {
                        for (let mediaPlan of estimateObj.mediaPlans) {
                            mediaPlan.IsChecked__c = false;
                        }
                    }
                }
                
                component.set("v.estimateList", estimates);
                console.log(JSON.stringify(estimates), ' ::: estimates' );
                for (let estimateBean of estimates){
                    for (let plan of estimateBean.mediaPlans){
                        if(plan.BillingDetails__r != null) {
                            for(let billingDetail of plan.BillingDetails__r) {
                                if(billingDetail.InvoiceDescription__c == null || billingDetail.InvoiceDescription__c == '' || billingDetail.InvoiceDescription__c == undefined){
                                    if(billingDetail.MediaPlan__r.Description__c != null || billingDetail.MediaPlan__r.Description__c != undefined){
                                        billingDetail.InvoiceDescription__c = billingDetail.MediaPlan__r.Description__c;
                                    }
                                }
                                billingDetails.push(billingDetail);
                            }
                        }
                    }
                }
                
                component.set('v.selectedTotalRows', 0);
                component.set('v.selectedTotalCost', 0);
                component.set('v.selectedTotalGrossCost', 0);
                component.set('v.selectedTotalAgencyCommission', 0);
                component.set('v.selectedTotalMediaCommission', 0);
                
            } else {
                component.set("v.estimateList", []);
            }
            component.set('v.billingDetails', billingDetails);
            const params = {"billingDetails": billingDetails};
            return that.fetchData(component, 'getIOFiles', params);
        })).then($A.getCallback(function(response) {
            if (!$A.util.isEmpty(response)) {
                let fileInfoList = response;
                component.set('v.fileList',fileInfoList);
            }
            const params = {"emptyStr": ''};
            return that.fetchData(component, 'isFinanceUser', params);
        })).then($A.getCallback(function(response) {
            if (!$A.util.isEmpty(response)) {
               component.set('v.isFinance', response);
            }
            component.set("v.isLoaded", true);
            that.spinnerToggle(component);
        })).catch(function(error){
            $A.log("callback error", error);
            component.set("v.isLoaded", true);
            console.error(error);
		}).finally(() => {
            new Promise($A.getCallback(function(resolve, reject) {
                component.set('v.isNewBillingTabSearch',false);
                resolve();
            })).then($A.getCallback(function() {
                let childCmp = component.find("NewBillingTab");
                childCmp.set('v.isSearch', true);
                that.spinnerToggle(component);
            }));
            
            
        })
    },
    nullToZero : function(changeObj) {
        if (changeObj == null || changeObj == undefined || changeObj == "") {
            changeObj = 0;
        }
        return changeObj;
    },
    nullCheck : function(checkObj) {
        if (checkObj == null || checkObj == undefined || checkObj == "") {
            return true
        }
        return false;
    },
    billingDetailCheck : function(billingDetailObj, mediaPlanName, kbn, planObj) {
        
        let supportInfoForMsg = "[Media Plan : " + mediaPlanName + "]";
        if (!$A.util.isEmpty(billingDetailObj.Name)) {
            supportInfoForMsg = "[Billing Detail : " + billingDetailObj.Name + "]";
        }
        // TODO : What is the kbn?
        if (kbn == "1") {
            if ($A.util.isEmpty(billingDetailObj.Id)) {
                // 24.08.12 수정
                // this.showMessage("The Billing is not saved." + supportInfoForMsg, "error");
                this.showMessage("The Billing is not saved." + supportInfoForMsg, "warning");
                return false;
            }
            if (!$A.util.isEmpty(billingDetailObj.Billing__c)) {
                // 24.08.12 수정
                // this.showMessage("The Billing was entered." + supportInfoForMsg, "error");
                this.showMessage("The Billing was entered." + supportInfoForMsg, "warning");
                return false;
            }
        }
        if (kbn == "1" || !$A.util.isEmpty(billingDetailObj.Billing__c)) {
            if ($A.util.isEmpty(billingDetailObj.StartDate__c)) {
                // 24.08.12 수정
                // this.showMessage("Start Date is not enter." + supportInfoForMsg, "error");
                this.showMessage("Start Date is not enter." + supportInfoForMsg, "warning");
                return false;
            }
            if ($A.util.isEmpty(billingDetailObj.EndDate__c)) {
                // 24.08.12 수정
                // this.showMessage("End Date is not enter." + supportInfoForMsg, "error");
                this.showMessage("End Date is not enter." + supportInfoForMsg, "warning");
                return false;
            }

            if(billingDetailObj.ActualCost__c){
                if ($A.util.isEmpty(billingDetailObj.ActualCost__c)) {
                    // 24.08.12 수정
                    // this.showMessage("Actual Cost is not enter." + supportInfoForMsg, "error");
                    this.showMessage("Actual Cost is not enter." + supportInfoForMsg, "warning");
                    return false;
                }
            }else{
                if ($A.util.isEmpty(billingDetailObj.AgencyCommissionForActual__c)) {
                    // 24.08.12 수정
                    // this.showMessage("Agency Commission is not enter." + supportInfoForMsg, "error");
                    this.showMessage("Agency Commission is not enter." + supportInfoForMsg, "warning");
                    return false;
                }
            }

        }
        if (billingDetailObj.AgencyCommissionForActual__c > billingDetailObj.ActualCost__c && !billingDetailObj.MediaPlan__r.Client__r.OverActualCost__c) {
            if(planObj.MediaSubtype__c != 'fee' && !planObj.MediaSubtype__c.includes('Fees') && ((planObj.IsMerged__c && billingDetailObj.IsMerged__c) || (!planObj.IsMerged__c))){
                if(((planObj.GrossCost__c == undefined || planObj.GrossCost__c == null || planObj.GrossCost__c == 0) && planObj.AgencyCommission__c > 0 && planObj.Media__r.Media_Type__r.ViewType__c == 'Traditional')){
                    return true;
                }else{
                    // 24.08.12 수정
                    // this.showMessage("Agency Commission cannot be greater than Actual Cost." + supportInfoForMsg, "error");
                    this.showMessage("Agency Commission cannot be greater than Actual Cost." + supportInfoForMsg, "warning");
                    return false;
                }
            }
        }
        if (!$A.util.isEmpty(billingDetailObj.StartDate__c)) {
            if (!this.dateCheck(billingDetailObj.StartDate__c)) {
                // 24.08.12 수정
                // this.showMessage("Start Date is not the Correct Date." + supportInfoForMsg, "error");
                this.showMessage("Start Date is not the Correct Date." + supportInfoForMsg, "warning");
                return false;
            }
        }
        if (!$A.util.isEmpty(billingDetailObj.EndDate__c)) {
            if (!this.dateCheck(billingDetailObj.EndDate__c)) {
                // 24.08.12 수정
                // this.showMessage("End Date is not the Correct Date." + supportInfoForMsg, "error");
                this.showMessage("End Date is not the Correct Date." + supportInfoForMsg, "warning");
                return false;
            }
            if ($A.util.isEmpty(billingDetailObj.StartDate__c)) {
                // 24.08.12 수정
                // this.showMessage("When you enter the End Date you must enter the Start Date." + supportInfoForMsg, "error");
                this.showMessage("When you enter the End Date you must enter the Start Date." + supportInfoForMsg, "warning");
                return false;
            }
            // Start Date > End Date
            let startTime = new Date(Date.parse(billingDetailObj.StartDate__c));
            let endTime = new Date(Date.parse(billingDetailObj.EndDate__c));
            if (startTime > endTime) {
                // 24.08.12 수정
            //    this.showMessage("The Start Date must be before the End Date." + supportInfoForMsg, "error");
            this.showMessage("The Start Date must be before the End Date." + supportInfoForMsg, "warning");
               return false;
            }
        }
        if (!/^[^|]*$/.test(billingDetailObj.InvoiceDescription__c)) {
            // 24.08.12 수정
            // this.showMessage("You cannot include the '|' symbol in the Invoice Remark.", "error");
            this.showMessage("You cannot include the '|' symbol in the Invoice Remark.", "warning");
            return false;
        }
        const description = billingDetailObj.InvoiceDescription__c;
        if (description && description.length > 59) {
            // 24.08.12 수정
            // this.showMessage("Remark can't be more than 60 characters long." + supportInfoForMsg, "error");
            this.showMessage("Remark can't be more than 60 characters long." + supportInfoForMsg, "warning");
            return false;
        }
        return true;
    },
    dateCheck : function (strDate) {
        let intYear = parseInt(strDate.substr(0,4));
        let intMonth = parseInt(strDate.substr(5,2));
        let intDay = parseInt(strDate.substr(8,2));
        let dt = new Date(intYear, intMonth - 1, intDay);

        return (intYear == dt.getFullYear() && intMonth - 1 == dt.getMonth() && intDay == dt.getDate());
    },
    billingMonth : function (component) {
        let strMonth = component.get("v.seaConBillingMonth");
        if (!$A.util.isEmpty(strMonth)) {
            let splited = strMonth.split('-');
            let year = parseInt(splited[0]);
            let month = parseInt(splited[1]);
            if (month < 1 || month > 12) {
                return false;
            }
            if (month >= 1 && month <= 9) {
                let billingMonth = year  + "-" + "0" + month;
                component.set("v.seaConBillingMonth", billingMonth);
            }
        } else {
                return false;
        }
        return true;
    },

    saveBillingDetails: function (component, billingDetailList){
        const that = this;
        const params = {
            "billingDetailList" : billingDetailList,
            "strMonth": component.get("v.seaConMonth"),
            "searchType": component.get("v.seaConSearchType"),
            "billingMonth": component.get("v.seaConBillingMonth"),
            "planStatus": component.get("v.planStatus"),
            "client": component.get("v.seaConCampaignObj.Client__c"),
            "estimate" : component.get("v.seaConMediaPlanObj.Estimate__c"),
            "campaign" : component.get("v.seaConMediaPlanObj.Campaign__c"),
            "product" : component.get("v.seaConCampaignObj.Product__c"),
            "billedDisplay" : component.get("v.billedDisplay"),
            "media": component.get("v.seaConMediaPlanObj.Media__c"),
            "mediaVendorMapping": component.get("v.seaConMediaPlanObj.MediaVendorMapping__r.MediaVendor__c"),
            "Agency" : component.get("v.selectAgency")
        };
        that.fetchData(component, 'save', params)
        .then($A.getCallback(function(response) {
            let retEstimateList = response;
            if (!$A.util.isEmpty(retEstimateList) && $A.util.isEmpty(retEstimateList[0].campaignId)) {
                that.showMessage(retEstimateList[0].name, "error");
            }else {
                if (component.get("v.expandALL")) {
                    for (let estimateObj of retEstimateList) {
                        for (let mediaPlan of estimateObj.mediaPlans) {
                            mediaPlan.IsChecked__c = true;
                        }
                    }
                } else {
                    for (let estimateObj of retEstimateList) {
                        for (let mediaPlan of estimateObj.mediaPlans) {
                            mediaPlan.IsChecked__c = false;
                        }
                    }
                }
                component.set("v.estimateList", retEstimateList);
                that.showMessage('Saved.', "success");
                component.set('v.selectedTotalRows', 0);
                component.set('v.selectedTotalCost', 0);
                component.set('v.selectedTotalGrossCost', 0);
                component.set('v.selectedTotalAgencyCommission', 0);
                component.set('v.selectedTotalMediaCommission', 0);
            }
        })).catch(function(error){
            that.showMessage(error, 'error');
            $A.log("callback error", error);
		}).finally(() => {
            that.spinnerToggle(component);
        })
    },
    createBilling: function(component, billingDetailList, helper){
        const that = this;
        const params = {
            "billingDetailList" : billingDetailList,
            "searchType": component.get("v.seaConSearchType"),
            "billingMonth": component.get("v.seaConBillingMonth"),
            "planStatus": component.get("v.planStatus"),
            "client": component.get("v.seaConCampaignObj.Client__c"),
            "estimate" : component.get("v.seaConMediaPlanObj.Estimate__c"),
            "campaign" : component.get("v.seaConMediaPlanObj.Campaign__c"),
            "product" : component.get("v.seaConCampaignObj.Product__c"),
            "billedDisplay" : component.get("v.billedDisplay"),
            "media": component.get("v.seaConMediaPlanObj.Media__c"),
            "mediaVendorMapping": component.get("v.seaConMediaPlanObj.MediaVendorMapping__r.MediaVendor__c"),
            "Agency" : component.get("v.selectAgency")
        };
        that.fetchData(component, 'newBilling', params)
        .then($A.getCallback(function(response) {
            let retEstimateList = response;
            // 에러가 있는 경우
            if (!$A.util.isEmpty(retEstimateList) && $A.util.isEmpty(retEstimateList[0].campaignId)) {
                helper.showMessage(retEstimateList[0].name, "error");
            }else {
                if (component.get("v.expandALL")) {
                    for (let estimateObj of retEstimateList) {
                        for (let mediaPlan of estimateObj.mediaPlans) {
                            mediaPlan.IsChecked__c = true;
                        }
                    }
                } else {
                    for (let estimateObj of retEstimateList) {
                        for (let mediaPlan of estimateObj.mediaPlans) {
                            mediaPlan.IsChecked__c = false;
                        }
                    }
                }
                component.set("v.estimateList", retEstimateList);
                let allCheck = component.find("AllCheck");
                if (!$A.util.isEmpty(allCheck)) {
                    allCheck.set("v.value", false);
                }

                that.showMessage('The billing has been created successfully.', "success");

                let billingDetailId = billingDetailList[0].Id;
                let newBillingId;
                outloop:
                for (var estimateObj of component.get("v.estimateList")) {
                    for (var mediaPlanObj of estimateObj.mediaPlans) {
                        if ($A.util.isEmpty(mediaPlanObj.BillingDetails__r)) {
                            continue;
                        }
                        for (var billingDetailObj of mediaPlanObj.BillingDetails__r) {
                            if (billingDetailObj.Id == billingDetailId) {
                                newBillingId = billingDetailObj.Billing__c;
                                break outloop;
                            }
                        }
                    }
                }
                window.open("/" + newBillingId, "_blank");
                helper.searchPlan(component);
                
                // $A.get('e.force:refreshView').fire();
            }
        })).catch(function(error){
            
            let toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
                "title": 'Error',
                "message": 'error',
                "type": 'Error'
            });
            toastEvent.fire();
            $A.log("callback error", error);
		}).finally(() => {
            that.spinnerToggle(component);
        })
    },
})