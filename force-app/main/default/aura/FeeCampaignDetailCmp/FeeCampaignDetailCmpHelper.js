/**
 * @description       :
 * @author            : geonsang.park@sobetec.com
 * @group             :
 * @last modified on  : 01-06-2025
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   02-15-2024   geonsang.park@sobetec.com   Initial Version
**/
({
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
            }
            catch(ex){
                $A.log("callback error", ex);
                console.error(ex);
            }
        }));
    },
    initialize: function(component, helper){
        const that = this;
        let isOrderBy = '';
        if(component.get('v.isOrderBy') != undefined && component.get('v.isOrderBy') != null && component.get('v.isOrderBy') != ''){
            isOrderBy = component.get('v.isOrderBy');
        }
        const campaignId = component.get('v.campaignId');
        const params = {campaignId: campaignId,isOrderBy:isOrderBy};
        helper.fetchData(component, 'getCampaignInfoAndRelsSort', params)
        .then($A.getCallback(function(response) {
            if (!$A.util.isEmpty(response)) {
                const campaignObj = response;
                if (campaignObj){
                    component.set("v.campaignObj", campaignObj);
                    helper.getEstimates(component);
                }
                if (campaignObj.Cancel__c) {
                    component.set("v.isEditUnable", campaignObj.Cancel__c);
                }
                if (campaignObj.Disposed__c){
                    component.set("v.isEditUnable", campaignObj.Disposed__c);
                }
                const mediaPlans = campaignObj.MediaPlans__r;
                if (mediaPlans != null && mediaPlans != undefined) {
                    // 2024-03-12
                    component.set("v.originMediaPlanList", JSON.parse(JSON.stringify(campaignObj.MediaPlans__r)));
                    const cancelRemovePlans = [];
                    for (var notCancelPlans of mediaPlans) {
                        if (notCancelPlans.Status__c != 'Canceled') {
                            cancelRemovePlans.push(notCancelPlans);
                        }
                    }
                    component.set("v.mediaPlanList", cancelRemovePlans);
                    campaignObj.MediaPlans__r = null;
                } else {
                    component.set("v.mediaPlanList", []);
                }
            }else {
                return;
            }
            return helper.fetchData(component, 'getEstimateInfoAndRelsByCampIdSort', params);
        })).then($A.getCallback(function(response) {
            if (!$A.util.isEmpty(response)) {
                let estimateObj = response;
                component.set("v.estimateObj", estimateObj);
                if (estimateObj != null) {
                    component.set("v.estimateObj", estimateObj);
                    let mediaPlansForEstimate = estimateObj.MediaPlan__r;
                    if (mediaPlansForEstimate != null || mediaPlansForEstimate != undefined) {
                        component.set("v.mediaPlanListForEstimate", mediaPlansForEstimate);
                    } else {
                        component.set("v.mediaPlanListForEstimate", []);
                    }
                    let attachmentsForEstimate = estimateObj.Attachments;
                    if (attachmentsForEstimate != null || attachmentsForEstimate != undefined) {
                        component.set("v.attachmentListForEstimate", attachmentsForEstimate);
                    } else {
                        component.set("v.attachmentListForEstimate", []);
                    }
                    const params = {"objId": estimateObj.Id};
                    helper.fetchData(component, 'getApprovalHistoryInfos', params)
                    .then($A.getCallback(function(response) {
                        if (!$A.util.isEmpty(response)) {
                            component.set("v.approvalHistoryList", response);
                            let mediaPlanOfCampaignCmp = component.find("mediaPlanOfCampaign");
                            if (mediaPlanOfCampaignCmp){
                                mediaPlanOfCampaignCmp.find("allCheck").set("v.value", false);
                                component.set('v.planStatus', '');
                                component.set('v.selectedTotalRows', 0);
                                component.set('v.selectedTotalCost', 0);
                            }
                        }
                    }));
                }
            }
        })).catch(function(error){
            // helper.showActionErrorMessage(error);
            $A.log("callback error", error);
		}).finally(() => {
            const exchangeRate = component.get("v.campaignObj.ExchangeRate__c");
            const CTC = component.get("v.campaignObj.CTC__c");
            component.set("v.exchangedCTC", exchangeRate * CTC);
            that.hideSpinner(component);
        })
    },
    fetchMidiaType: function(component){
        let mediaTypeOptions = [];
        const params = {sObjName: 'Media__c', fieldName: 'MediaType__c'};
        this.fetchData(component, 'getPicklist', params)
        .then($A.getCallback(function(response) {
            if (!$A.util.isEmpty(response)) {
                const mediaTypePicklist = response;
                mediaTypePicklist.sort(function(a, b) {
                    const upperCaseA = a.toUpperCase();
                    const upperCaseB = b.toUpperCase();
                    if(upperCaseA > upperCaseB) return 1;
                    if(upperCaseA < upperCaseB) return -1;
                    if(upperCaseA === upperCaseB) return 0;
                });
                for (let mediaType of mediaTypePicklist) {
                    mediaTypeOptions.push({'label': mediaType,'value': mediaType});
                }
                component.set("v.mediaTypeOptions", mediaTypeOptions);
            }
        }))
    },

    fetchPlanStatus : function (component) {
        let planStatus = [];
        const params = {};
        this.fetchData(component, 'getFeePlanStatus', params)
        .then($A.getCallback(function(response) {
            if (!$A.util.isEmpty(response)) {
                const FeeplanStatusList = response;
                planStatus.push({'label': 'All(Canceled excluded)','value': 'All'});
                for (var i = 0; i < FeeplanStatusList.length; i++) {
                    planStatus.push({'label': FeeplanStatusList[i],'value': FeeplanStatusList[i]});
                }
                component.set("v.mediaPlanStatus", planStatus);
            }
        }))
    },

    nullToZero : function(changeObj) {
        if (changeObj == null || changeObj == undefined || changeObj == "") {
            changeObj = 0;
        }
        return changeObj;
    },
    showMessage: function (message, type) {
        let title = "Success!";
        if (type == "error") {
            title = "Error!";
        } else if(type == "warning") {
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
    spinnerToggle: function (component) {
        let spinner = component.find("mySpinner");
        $A.util.toggleClass(spinner, "slds-hide");
    },
    injectComponent: function (name, attribute, target) {
        $A.createComponent(
            name,
            attribute,
            function (contentComponent, status, error) {
                if (status === "SUCCESS") {
                    var body = target.get('v.body');
                    body.push(contentComponent);
                    target.set('v.body', contentComponent);
                } else {
                    throw new Error(error);
                }
            }
        );
    },
    initMediaPlanEdit: function (mediaPlanObj) {
        const copiedFields = ['Client__c', 'Product__c', 'Media__c', 'MediaVendorMapping__c', 'Vendor__c', 'Campaign__c',
                            'MediaType__c', 'StartDate__c', 'EndDate__c', 'Agency__c', 'Team__c', 'MediaSubtype__c', 'CTC__c',
                            'NewMediaType__c', 'NewMediaTypeId__c', 'DigitalMediaName__c', 'MediaGross__c', 'MediaNet__c',
                            'MediaProduct__c', 'AgencyCommission__c', 'ACType__c', 'AC__c', 'Category__c', 'GrossCost__c',
                            'Partner__c', 'PartnerAmount__c', 'PartnerType__c',
                            'Position__c', 'TotalActualCost__c', 'DigitalChannel__c', 'Description__c', 'MediaCommission__c', 'MC__c'];

        for (let property in mediaPlanObj){
            if (copiedFields.includes(property)){
                continue;
            }
            let typeVal = typeof(mediaPlanObj[property]);
            switch(typeVal){
                case 'object':
                    mediaPlanObj[property] = null;
                    break;
                case 'number':
                    mediaPlanObj[property] = 0;
                    break;
                case "boolean":
                    mediaPlanObj[property] = false;
                    break;
                default:
                    mediaPlanObj[property] = null;
                    break;
            }
        }
    },
    requiredCheck : function(mediaPlanObj, campaignObj) {
        if ($A.util.isEmpty(mediaPlanObj.Name)) {
            // 24.08.09 수정
            // this.showMessage("The Media Plan is not enter Media Plan Name.", "error");
            this.showMessage("The Media Plan is not enter Media Plan Name.", "warning");
            return false;
        }
        let mediaPlanObjName = mediaPlanObj.Name;
        // if ($A.util.isEmpty(mediaPlanObj.MediaType__c)) {
        //     this.showMessage("The Media Plan [" + mediaPlanObjName + "] is not enter Media Type.", "error");
        //     return false;
        // }
        if ($A.util.isEmpty(mediaPlanObj.Media__c)) {
            // 24.08.09 수정
            // this.showMessage("The Media Plan [" + mediaPlanObjName + "] is not enter Media.", "error");
            this.showMessage("The Media Plan [" + mediaPlanObjName + "] is not enter Media.", "warning");
            return false;
        }
        if ($A.util.isEmpty(mediaPlanObj.Vendor__c)) {
            // 24.08.09 수정
            // this.showMessage("The Media Plan [" + mediaPlanObjName + "] is not enter Vendor.", "error");
            this.showMessage("The Media Plan [" + mediaPlanObjName + "] is not enter Vendor.", "warning");
            return false;
        }
        if ($A.util.isEmpty(mediaPlanObj.MediaVendorMapping__c)) {
            // 24.08.09 수정
            // this.showMessage("The Media Plan [" + mediaPlanObjName + "] is not enter Vendor.", "error");
            this.showMessage("The Media Plan [" + mediaPlanObjName + "] is not enter Vendor.", "warning");
            return false;
        }
        if ($A.util.isEmpty(mediaPlanObj.StartDate__c)) {
            // 24.08.09 수정
            // this.showMessage("The Media Plan [" + mediaPlanObjName + "] is not enter Start Date.", "error");
            this.showMessage("The Media Plan [" + mediaPlanObjName + "] is not enter Start Date.", "warning");
            return false;
        }
        if ($A.util.isEmpty(mediaPlanObj.EndDate__c)) {
            // 24.08.09 수정
            // this.showMessage("The Media Plan [" + mediaPlanObjName + "] is not enter End Date.", "error");
            this.showMessage("The Media Plan [" + mediaPlanObjName + "] is not enter End Date.", "warning");
            return false;
        }
        if ($A.util.isEmpty(mediaPlanObj.AgencyCommission__c)) {
            // 24.08.09 수정
            // this.showMessage("The Media Plan [" + mediaPlanObjName + "]  is not enter Fee.", "error");
            this.showMessage("The Media Plan [" + mediaPlanObjName + "]  is not enter Fee.", "warning");
            return false;
        }
        const startDate = mediaPlanObj.StartDate__c;
        const endDate = mediaPlanObj.EndDate__c;
        if (startDate > endDate){
            // 24.08.09 수정
            // this.showMessage("The Media Plan [" + mediaPlanObjName + "] - The start date cannot be greater than the end date.", "error");
            this.showMessage("The Media Plan [" + mediaPlanObjName + "] - The start date cannot be greater than the end date.", "warning");
            return false;
        }
        if (campaignObj.StartDate__c > startDate || campaignObj.EndDate__c < endDate){
            // 24.08.09 수정
            // this.showMessage("The Media Plan [" + mediaPlanObjName + "] -  The start and end dates must be within the campaign period.", "error");
            this.showMessage("The Media Plan [" + mediaPlanObjName + "] -  The start and end dates must be within the campaign period.", "warning");
            return false;
        }
        if (!/^[^|]*$/.test(mediaPlanObj.Description__c)) {
            // 24.08.09 수정
            this.showMessage("You cannot include the '|' symbol in the Media Plan Remark.", "error");
            return false;
        }
        const description = mediaPlanObj.Description__c;
        if (description && description.length > 59) {
            // 24.08.09 수정
            // this.showMessage("The Media Plan [" + mediaPlanObjName + "] - Media Plan Remark can't be more than 60 characters long.", "error");
            this.showMessage("The Media Plan [" + mediaPlanObjName + "] - Media Plan Remark can't be more than 60 characters long.", "warning");
            return false;
        }
        return true;
    },
    getEstimates: function (component) {
        let campaignObj = component.get("v.campaignObj");
        const params = { "campId": campaignObj.Id };
        this.fetchData(component, 'getEstimateInfosByCampId', params)
        .then($A.getCallback(function(response) {
            if (!$A.util.isEmpty(response)) {
                var estimates = response;
                if (estimates != null) {
                    component.set("v.estimateList", estimates);
                }
            }
        }))
    },
    setCallbackAllInfo: function (component, action, kbn, helper) {
        const that = this;
        // kbn=2 -> save / kbn=3 -> refresh
        action.setCallback(this, function(res) {
            const state = res.getState();
            if (state == "SUCCESS") {
                let campaignObj = res.getReturnValue();
                if ($A.util.isEmpty(campaignObj.Id)) {
                    // 24.08.09 수정
                    // this.showMessage(campaignObj.Name, "error");
                    this.showMessage(campaignObj.Name, "warning");
                    this.hideSpinner(component);
                    return;
                }
                if (campaignObj.Cancel__c) {
                    component.set("v.isEditUnable", campaignObj.Cancel__c);
                }

                let mediaPlans = campaignObj.MediaPlans__r;
                if (mediaPlans != null && mediaPlans != undefined) {
                    component.set("v.originMediaPlanList", JSON.parse(JSON.stringify(campaignObj.MediaPlans__r)));
                    const cancelRemovePlans = [];
                    for (var notCancelPlans of mediaPlans) {
                        if (notCancelPlans.Status__c != 'Canceled') {
                            cancelRemovePlans.push(notCancelPlans);
                        }
                    }
                    component.set("v.mediaPlanList", cancelRemovePlans);
                    campaignObj.MediaPlans__r = null;
                } else {
                    component.set("v.mediaPlanList", []);
                }
                component.set("v.campaignObj", campaignObj);
                console.log(campaignObj);
                // Estimate
                let estimateInfoAction;
                let theEstimateObj = component.get("v.estimateObj");
                // 초기화 또는 새로고침의 경우
                if ((kbn == '1' && ($A.util.isEmpty(theEstimateObj) || $A.util.isEmpty(theEstimateObj.Id))) || kbn == '3') {
                    // params = { "campId": campaignObj.Id };
                    // estimateInfoAction = "getEstimateInfoAndRelsByCampId";
                    estimateInfoAction = component.get("c.getEstimateInfoAndRelsByCampIdSort");
                    estimateInfoAction.setParams({ "campaignId": campaignObj.Id });
                }
                else {
                    // Estimate 없는 경우
                    if ($A.util.isEmpty(theEstimateObj) || $A.util.isEmpty(theEstimateObj.Id)) {
                        that.showMessage("Saved.", "success");

                        // 저장 후 All Check box -> check off
                        let mediaPlanOfCampaignCmp = component.find("mediaPlanOfCampaign");
                        if (mediaPlanOfCampaignCmp){
                            mediaPlanOfCampaignCmp.find("allCheck").set("v.value", false);
                            component.set('v.planStatus', '');
                            component.set('v.selectedTotalRows', 0);
                            component.set('v.selectedTotalCost', 0);
                            that.hideSpinner(component);
                        }
                        return;
                    }
                    // 초기의 경우 지정한 Estimate가 있는 경우
                    if (kbn == '1') {
                        // 탭의 초기 표시는 견적 탭
                        console.log('kbn == 1');
                        component.find("campTabs").set('v.selectedTabId', 'estimates');
                    }
                    // params = {"estimateId": component.get("v.estimateObj").Id };
                    // estimateInfoAction = "getEstimateInfoAndRelsByEstimateId";
                    estimateInfoAction = component.get("c.getEstimateInfoAndRelsByEstimateIdSort");
                    estimateInfoAction.setParams({"estimateId": component.get("v.estimateObj").Id });
                }

                estimateInfoAction.setCallback(this, function(res) {
                    const state = res.getState();
                    if (state == "SUCCESS"){
                        let estimateObj = res.getReturnValue();
                        if (estimateObj != null) {
                            component.set("v.estimateObj", estimateObj);
                            const mediaPlansForEstimate = estimateObj.MediaPlan__r;
                            if (mediaPlansForEstimate != null || mediaPlansForEstimate != undefined) {
                                component.set("v.mediaPlanListForEstimate", mediaPlansForEstimate);
                            } else {
                                component.set("v.mediaPlanListForEstimate", []);
                            }
                            const attachmentsForEstimate = estimateObj.Attachments;
                            if (attachmentsForEstimate != null || attachmentsForEstimate != undefined) {
                                component.set("v.attachmentListForEstimate", attachmentsForEstimate);
                            } else {
                                component.set("v.attachmentListForEstimate", []);
                            }
                            console.log('1');
                            // Estimate Approval
                            let getApprovalHistoryInfosAction = component.get("c.getApprovalHistoryInfos");
                            getApprovalHistoryInfosAction.setParams({
                                "objId": estimateObj.Id
                            });
                            getApprovalHistoryInfosAction.setCallback(this, function(r){
                                const s = r.getState();
                                if(s == "SUCCESS"){
                                    component.set("v.approvalHistoryList", r.getReturnValue());
                                } else if (s === "ERROR") {
                                        this.showActionErrorMessage(r);
                                        $A.log("callback error", r.getError());
                                }
                                this.hideSpinner(component);

                                // Save
                                if (kbn == '2') {
                                    that.showMessage("Saved.", "success");
                                    // $A.get('e.force:refreshView').fire();
                                }

                                // 저장 후 All Check box -> check off
                                let mediaPlanOfCampaignCmp = component.find("mediaPlanOfCampaign");
                                mediaPlanOfCampaignCmp.find("allCheck").set("v.value", false);
                                component.set('v.planStatus', '');
                                component.set('v.selectedTotalRows', 0);
                                component.set('v.selectedTotalCost', 0);

                                that.hideSpinner(component);
                            });
                            $A.enqueueAction(getApprovalHistoryInfosAction);
                        } else {
                            // 24.08.09 수정
                            // that.showMessage('estimateObj is null','error');
                            that.showMessage('estimateObj is null','warning');
                            that.hideSpinner(component);
                        }
                    } else if (state == "ERROR"){
                        that.showActionErrorMessage(res);
                        $A.log("callback error", res.getError());
                        that.hideSpinner(component);
                    }
                });
                $A.enqueueAction(estimateInfoAction);

                // 저장 후 All Check box -> check off
                let mediaPlanOfCampaignCmp = component.find("mediaPlanOfCampaign");
                mediaPlanOfCampaignCmp.find("allCheck").set("v.value", false);
            } else if (state === "ERROR") {
                that.showMessage(res.getError()[0].message, "error");
                $A.log("callback error", res.getError()[0].message);
                that.hideSpinner(component);
            }
        });
        $A.enqueueAction(action);
    },

    showActionErrorMessage: function (res) {
        const message = "error.";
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
    setEditUnable : function (component, helper) {
        const params = {};
        helper.fetchData(component, 'getIsEditUnable', params)
        .then($A.getCallback(function(response) {
            console.log(response);
            component.set("v.isEditUnable", response);
        }))
    },
    dateMonthRange: function (startDate, endDate) {
        const start      = startDate.split('-');
        const end        = endDate.split('-');
        const startYear  = parseInt(start[0]);
        const endYear    = parseInt(end[0]);
        let dates      = [];

        for (let i = startYear; i <= endYear; i++) {
            let endMonth = i != endYear ? 11 : parseInt(end[1])-1;
            let startMon = i === startYear ? parseInt(start[1])-1 : 0;
            for(let j = startMon; j <= endMonth; j = j > 12 ? j % 12 || 11 : j+1) {
                let month = j+1;
                let displayMonth = month < 10 ? '0' + month : month;
                dates.push(displayMonth);
            }
        }
        return dates;
    },
    roundToTwo: function(number) {
        return +(Math.round(number + "e+2")  + "e-2");
    },
    initCampaignEdit: function (campaignObj) {
        campaignObj.Id = null;
        campaignObj.Name = campaignObj.Name + ' Copy';
        campaignObj.Cancel__c = false;
        campaignObj.BuyingBriefNo__c = null;
        campaignObj.CampaignBudget__c = null;
        campaignObj.TotalMediaNet__c = 0;
        campaignObj.CTC__c = 0;
        campaignObj.Contents__c = null;
        campaignObj.Media__c = null;
        campaignObj.RemainingAmount__c = null;
        campaignObj.Status__c = null;
        campaignObj.Balance__c = null;
        campaignObj.PeriodTo__c	= null;
        campaignObj.PeriodFrom__c = null;
        campaignObj.MediaType__c = null;
    },
    hideSpinner: function(component){
        let mySpinner = component.find('mySpinner');
        $A.util.addClass(mySpinner,'slds-hide');
    },
    displaySpinner: function(component){
        let mySpinner = component.find('mySpinner');
        $A.util.removeClass(mySpinner,'slds-hide');
    },

    
})