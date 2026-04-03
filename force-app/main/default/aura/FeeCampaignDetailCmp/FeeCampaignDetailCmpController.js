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
    handleOpenUp : function(component, event) {
        var isAddClass = component.find("isFoldDiv");
        $A.util.toggleClass(isAddClass, "fold");

        var iconCmp = component.find('utilityUpDown');
        var iconName = iconCmp.get("v.iconName");

        // Toggle between "utility:up" and "utility:down"
        if (iconName === "utility:chevrondown") {
            iconCmp.set("v.iconName", "utility:chevronup");
        } else {
            iconCmp.set("v.iconName", "utility:chevrondown");
        }
    },
    doInit: function(component, event, helper) {
        component.set('v.selectedTotalRows', 0);
        component.set('v.selectedTotalCost', 0);

        helper.setEditUnable(component, helper);
        helper.initialize(component, helper);
        helper.fetchPlanStatus(component);
        helper.fetchMidiaType(component);
    },
    onChangeForeignCurrencyRate: function(component, event, helper) {
        const campaignObj = component.get("v.campaignObj");
        const foreignCurrencyRate = helper.nullToZero(campaignObj.ForeignCurrencyRate__c);
        if (foreignCurrencyRate == 0) {
        	component.set("v.campaignObj.ExchangeRate__c", 0);
            component.set("v.exchangedCTC", 0);
        } else {
        	component.set("v.campaignObj.ExchangeRate__c", helper.roundToTwo(100000000.0/foreignCurrencyRate) / 100000000.0);
            const exRate = component.get("v.campaignObj.ExchangeRate__c");
            const CTC = component.get("v.campaignObj.CTC__c");
            component.set("v.exchangedCTC", helper.roundToTwo(exRate * CTC));
        }
    },
    moreInformationDisplayToggle: function (component, event, helper) {
        const moreInformationfArea = component.find("moreInformationfArea");
        $A.util.toggleClass(moreInformationfArea, "slds-hide");
    },

    doDisposed : function(component, event, helper){
        let campaignObj = component.get('v.campaignObj');
        console.log(campaignObj.Id);
        if (!window.confirm('Would you like to Disposed the Campaign?')) {
            return;
        }
        helper.displaySpinner(component);
        let action = component.get('c.disposedCampaign');
        action.setParams({
            campaignId : campaignObj.Id
        });
        action.setCallback(this,function(res){
            console.log(res.getState());
            if(res.getState() == 'SUCCESS'){
                let resValue = res.getReturnValue();
                if(resValue == 'SUCCESS'){
                    helper.showMessage("This Campaign has been disposed.", "success");
                    $A.get('e.force:refreshView').fire();
                }else{
                    helper.showMessage("This campaign has already been disposed..", "warning");
                    $A.get('e.force:refreshView').fire();
                }
            }else{
                helper.hideSpinner(component);
                console.log(res.getError());
                console.log(res.getReturnValue());
            }
        })

        $A.enqueueAction(action);
    },

    doSave: function (component, event, helper) {
        // Lookup Component 오류 체크
        if (component.get("v.lookupErrorNum") > 0) {
            // 24.08.09 수정
            // helper.showMessage("Review the errors on this page.", "error");
            helper.showMessage("Review the errors on this page.", "warning");
            return;
        }
        const campaignObj = component.get("v.campaignObj");
        if (new Date(Date.parse(campaignObj.StartDate__c)) > new Date(Date.parse(campaignObj.EndDate__c))) {
            // 24.08.09 수정
            // helper.showMessage("[" + campaignObj.Name + "] - The Start Date must be before the End Date.", "error");
            helper.showMessage("[" + campaignObj.Name + "] - The Start Date must be before the End Date.", "warning");
            return false;
        }

        let estimateObj = component.get("v.estimateObj");
        if(component.get('v.isActive')){
            component.set('v.mediaPlanList',estimateObj.MediaPlan__r);
        }        
        let mediaPlanList = component.get("v.mediaPlanList");
        
        let mediaPlanDetailList = component.get("v.mediaPlanDetailList");
        for (let mediaPlanObj of mediaPlanList){
            if (!helper.requiredCheck(mediaPlanObj, campaignObj)) {
                return;
            }
        }
        helper.displaySpinner(component);
        let planDetailList = [];
        for(let ele of mediaPlanDetailList)
        {
            let planGrossCost = ele.GrossCost__c;
            if (ele.MediaPlanDetail__r){
                let sumOfGrossCost = 0;
                for(let e of ele.MediaPlanDetail__r){
                    if (e.Status__c == 'Revising'){
                        // 24.08.09 수정
                        // helper.showMessage('[' + e.Name +  '] - Please confirm the Revising Media Plan Detail before save', "error");
                        helper.showMessage('[' + e.Name +  '] - Please confirm the Revising Media Plan Detail before save', "warning");
                        helper.hideSpinner(component);
                        return;
                    }

                    planDetailList.push(e);
                    sumOfGrossCost += parseInt(e.ActualCost__c);
                    if (sumOfGrossCost > planGrossCost){
                        // 24.08.09 수정
                        // helper.showMessage('[' + e.Name +  '] - Sum of Plan Detail Actual Cost cannot be greater than the Media Plan Actual Cost.', "error");
                        helper.showMessage('[' + e.Name +  '] - Sum of Plan Detail Actual Cost cannot be greater than the Media Plan Actual Cost.', "warning");
                        helper.hideSpinner(component);
                        return;
                    }
                }
            }
        }
        let action = component.get("c.save");
        action.setParams({
            "campaignObj": campaignObj,
            "strMediaPlanList":  JSON.stringify(mediaPlanList),
            "estimateObj": estimateObj,
            "strAgency" : campaignObj.Client__r.Agency__c,
            "strPlanDetailList" : JSON.stringify(planDetailList),
        });
        // save
        helper.setCallbackAllInfo(component, action, '2');
    },
    doDelete: function (component, event, helper) {
        if (!window.confirm('Would you like to delete it?')) {
            return;
        }

        let campaignObj = component.get("v.campaignObj");
        helper.displaySpinner(component);

        const params = {"campaignId": campaignObj.Id};
        helper.fetchData(component, 'deleteCampaign', params)
        .then($A.getCallback(function(response) {
            if (!$A.util.isEmpty(response)) {
                if (response == "SUCCESS"){
                    let evt = $A.get("e.force:navigateToComponent");
                    evt.setParams({
                        componentDef: "c:CampaignList",
                        componentAttributes: {
                            clientId : component.get("v.clientId")
                        }
                    });
                    evt.fire();
                }else{
                    helper.hideSpinner(component);
                    helper.showMessage(msg, "error");
                }
            }
            helper.hideSpinner(component);
        }))
    },
    doRefresh : function(component, event, helper) {
        if (!window.confirm('Would you like to reload the Campaign?')) {
            return;
        }

        // Lookup Component 오류 체크
        if (component.get("v.lookupErrorNum") > 0) {
            // 24.08.09 수정
            // helper.showMessage("Review the errors on this page.", "error");
            helper.showMessage("Review the errors on this page.", "warning");
            return;
        }

        helper.displaySpinner(component);
        const campaignObj = component.get("v.campaignObj");
        let action = component.get("c.getCampaignInfoAndRelsSort");
        action.setParams({
            "campaignId": campaignObj.Id,
            'isOrderBy':''
        });
        helper.setCallbackAllInfo(component, action, '3');
        helper.getEstimates(component);
        helper.hideSpinner(component);
    },

    doRefresh2 : function(component, event, helper) {
        console.log('캔슬 리프레시');
        
        helper.displaySpinner(component);
        const campaignObj = component.get("v.campaignObj");
        let action = component.get("c.getCampaignInfoAndRelsSort");
        action.setParams({
            "campaignId": campaignObj.Id,
            'isOrderBy':''
        });
        helper.setCallbackAllInfo(component, action, '3');
        helper.getEstimates(component);
        helper.hideSpinner(component);
    },
    
    handleActive: function (component, event, helper) {
        const tab = event.getSource();
        switch (tab.get('v.id')) {
            case 'mediaPlans' :
                component.set("v.isSaveUnable", false);
                component.set("v.isBillingTabActive", true);
                break;
            case 'estimates' :
                component.set("v.isSaveUnable", false);
                component.set("v.isActive", true);                
                component.set("v.isBillingTabActive", true);
                break;
            case 'billing' :
                component.set("v.isSaveUnable", true);
                component.set("v.isBillingTabActive", false);
                if (!$A.util.isEmpty(component.get("v.campaignObj").Id)) {
                    helper.injectComponent('c:CreateBilling', {"campaignId": component.get("v.campaignObj").Id, "isEditUnable": component.get("v.isEditUnable"),
                    "mediaPlanList": component.get("v.mediaPlanList"), "isFromCampaign": true}, tab);
                }
                break;
        }
    },
    newPlan: function(component, event, helper) {
        component.set("v.IsCreateMediaPlan", true);
    },
    copyPlan: function(component, event, helper) {
        helper.displaySpinner(component);
        let mediaPlanList = component.get("v.mediaPlanList");
        // console.log('mediaPlanList:::', mediaPlanList);
        let originMediaPlanList = component.get("v.originMediaPlanList");
        // console.log('originMediaPlanList:::', originMediaPlanList);
        let copyMediaPlanList = [];
        for(let originMediaPlanObj of originMediaPlanList){
            for (let mediaPlanObj of mediaPlanList) {
                if (mediaPlanObj.IsChecked__c && originMediaPlanObj.Id == mediaPlanObj.Id && JSON.stringify(originMediaPlanObj) == JSON.stringify(mediaPlanObj)) {
                    let copyMediaPlanObj = JSON.parse(JSON.stringify(mediaPlanObj));
                    helper.initMediaPlanEdit(copyMediaPlanObj);
                    copyMediaPlanList.push(copyMediaPlanObj);
                }
                if(mediaPlanObj.IsChecked__c && originMediaPlanObj.Id == mediaPlanObj.Id && JSON.stringify(originMediaPlanObj) != JSON.stringify(mediaPlanObj)){
                    let copyMediaPlanObj = JSON.parse(JSON.stringify(originMediaPlanObj));
                    helper.initMediaPlanEdit(copyMediaPlanObj);
                    copyMediaPlanList.push(copyMediaPlanObj);
                }
            }
        }
        if (copyMediaPlanList.length <= 0) {
            helper.hideSpinner(component);
            // 24.08.09 수정
            // helper.showMessage("There is no selected media plan.", "error");
            helper.showMessage("There is no selected media plan.", "warning");
            return;
        }
        if (!window.confirm(`Would you like to copy ${copyMediaPlanList.length} media Plan?`)) {
            helper.hideSpinner(component);
            return;
        }
        copyMediaPlanList.reverse();
        // insert into media plan
        const params = {"mediaPlanListStr": JSON.stringify(copyMediaPlanList)};
        helper.fetchData(component, 'newMediaPlans', params)
        .then($A.getCallback(function(response) {
            if (!$A.util.isEmpty(response)) {
                if (response.length > 0){
                    var CopyMediaPlanTypeEvent = $A.get("e.c:CopyMediaPlanTypeEvent");
                    CopyMediaPlanTypeEvent.setParams({
                        "newCopyPlanList": response
                    });
                    CopyMediaPlanTypeEvent.fire();
                }
                else{
                    // 24.08.09 수정
                    // helper.showMessage("No Copied Media Plan", "error");
                    helper.showMessage("No Copied Media Plan", "warning");
                }
            }
        }))
    },

    copyCallbackInfo: function(component, event, helper) {
        var NewCopyEventParam = event.getParam("newCopyPlanList");
        if (NewCopyEventParam.length < 0) {
            return;
        } else {
            let OriginCopyMediaPlans = component.get('v.originMediaPlanList');
            let beforCopiedMediaPLans = component.get('v.mediaPlanList');
            let isOrderBy = '';
            if(component.get('v.isOrderBy') != undefined && component.get('v.isOrderBy') != null && component.get('v.isOrderBy') != ''){
                isOrderBy = component.get('v.isOrderBy');
            }
            // console.log('!!!OriginCopyMediaPlans:::', OriginCopyMediaPlans);
            // console.log('!!!beforCopiedMediaPLans:::', beforCopiedMediaPLans);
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
                    const mediaPlans = campaignObj.MediaPlans__r;
                    if (mediaPlans != null && mediaPlans != undefined) {
                        for (let copiedList of NewCopyEventParam) {
                            for (let mediaPlanList of mediaPlans) {
                                if (mediaPlanList.Id === copiedList.Id) {
                                    mediaPlanList.CopiedData = true;
                                    beforCopiedMediaPLans.unshift(mediaPlanList);
                                    OriginCopyMediaPlans.unshift(mediaPlanList);
                                    break;
                                }
                            }
                        }
                        component.set("v.originMediaPlanList", JSON.parse(JSON.stringify(OriginCopyMediaPlans)));
                        for (let resultPlans of beforCopiedMediaPLans) {
                            resultPlans.IsChecked__c = false;
                            for (let orginList of OriginCopyMediaPlans) {
                                if (orginList.Id === resultPlans.Id) {
                                    for (let prop in orginList) {
                                        if (orginList.hasOwnProperty(prop)) {
                                            resultPlans[prop] = orginList[prop];
                                        }
                                    }
                                    break;
                                }
                            }
                        }
                        let afterCopyList = JSON.parse(JSON.stringify(beforCopiedMediaPLans));
                        component.set("v.mediaPlanList", afterCopyList);
                        let mediaPlanOfCampaignCmp = component.find("mediaPlanOfCampaign");
                        if (mediaPlanOfCampaignCmp){
                            mediaPlanOfCampaignCmp.find("allCheck").set("v.value", false);
                            component.set('v.selectedTotalRows', 0);
                            component.set('v.selectedTotalCost', 0);
                        }
                        campaignObj.MediaPlans__r = null;
                    } else {
                        component.set("v.mediaPlanList", []);
                    }
                } else {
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
                            }
                        }));
                    }
                }
            })).catch(function(error){
                helper.showMessage(error,'error');
                $A.log("callback error", error);
            }).finally(() => {
                const exchangeRate = component.get("v.campaignObj.ExchangeRate__c");
                const CTC = component.get("v.campaignObj.CTC__c");
                component.set("v.exchangedCTC", exchangeRate * CTC);
                helper.hideSpinner(component);
            })
        }
    },

    delPlan : function(component, event, helper) {
        const mediaPlanList = component.get("v.mediaPlanList");
        let deleteMediaPlanList = [];
        for (let mediaPlan of mediaPlanList) {
            if (mediaPlan.IsChecked__c && mediaPlan.Status__c == 'Draft') {
                deleteMediaPlanList.push(mediaPlan);
            } else if (mediaPlan.IsChecked__c && (mediaPlan.Estimate__c != null || mediaPlan.Status__c != 'Draft')) {
                // 24.08.09 수정
                // helper.showMessage("The Media Plan [" + mediaPlan.Name + "] is estimated.", "error");
                helper.showMessage("The Media Plan [" + mediaPlan.Name + "] is estimated.", "warning");
                return;
            }
        }

        // delete plan
        if (!window.confirm(`Would you like to delete  ${deleteMediaPlanList.length} media Plan?`)) {
            return;
        }

        const params = {"deleteMediaPlanListStr": JSON.stringify(deleteMediaPlanList)};
        helper.fetchData(component, 'deleteMediaPlanList', params)
        .then($A.getCallback(function(response) {
            if (!$A.util.isEmpty(response)) {
                $A.get('e.force:refreshView').fire();
            }
        }))
    },
    newEstimate : function(component, event, helper) {
        if (!window.confirm('Have you saved the latest information yet?')) {
            return;
        }

        let campaignObj = component.get("v.campaignObj");
        if (campaignObj.Id == null || campaignObj.Id == "" || campaignObj.Id == undefined) {
            // 24.08.09 수정
            // helper.showMessage("The Campaign is not saved.", "error");
            helper.showMessage("The Campaign is not saved.", "warning");
            return;
        }

        let mediaPlanList = component.get("v.mediaPlanList");
        let tempMediaPlanList = [];
        for (let mediaPlanObj of mediaPlanList) {
            if (mediaPlanObj.IsChecked__c) {
                if (mediaPlanObj.Id == null || mediaPlanObj.Id == "" || mediaPlanObj.Id == undefined) {
                    // 24.08.09 수정
                    // helper.showMessage("The Media Plan is not saved.", "error");
                    helper.showMessage("The Media Plan is not saved.", "warning");
                    return;
                }
                if (mediaPlanObj.Estimate__c != null) {
                    // 24.08.09 수정
                    // helper.showMessage("The Media Plan [" + mediaPlanObj.Name + "] is estimated.", "error");
                    helper.showMessage("The Media Plan [" + mediaPlanObj.Name + "] is estimated.", "warning");
                    return;
                }
                if (!helper.requiredCheck(mediaPlanObj, campaignObj)) {
                    return;
                }
                tempMediaPlanList.push(mediaPlanObj);
            }
        }
        if (tempMediaPlanList.length == 0) {
            // 24.08.09 수정
            // helper.showMessage("Please select at least one Media Plan For Create Estimate.", "error");
            helper.showMessage("Please select at least one Media Plan For Create Estimate.", "warning");
            return;
        }
        helper.displaySpinner(component);

        const params = { "campaignObj": campaignObj, "strMediaPlanList": JSON.stringify(tempMediaPlanList) };
        helper.fetchData(component, 'doNewEstimate', params)
        .then($A.getCallback(function(response) {
            if (!$A.util.isEmpty(response)) {
                let retEstimateObj = response;
                component.set("v.estimateObj", retEstimateObj);
                component.set("v.mediaPlanListForEstimate", retEstimateObj.MediaPlans__r);
                component.set("v.attachmentListForEstimate", []);
                component.set("v.approvalHistoryList", []);

                for (let mediaPlanObj of mediaPlanList) {
                    if (mediaPlanObj.IsChecked__c) {
                        mediaPlanObj.Estimate__c = retEstimateObj.Id;
                        mediaPlanObj.Estimate__r = {Name: retEstimateObj.Name, Status__c: retEstimateObj.Status__c};
                        mediaPlanObj.IsChecked__c = false;
                    }
                }
                component.set("v.mediaPlanList", mediaPlanList);

                helper.showMessage("The Estimate has been created successfully.", "success");
                helper.getEstimates(component);

                let mediaPlanOfCampaignCmp = component.find("mediaPlanOfCampaign");
                mediaPlanOfCampaignCmp.find("allCheck").set("v.value", false);
                $A.get('e.force:refreshView').fire();
            }
        }));
    },

    allNewEstimate: function(component, event, helper){
        let campaignObj = component.get("v.campaignObj");
        if (campaignObj.Id == null || campaignObj.Id == "" || campaignObj.Id == undefined) {
            // 24.08.09 수정
            // helper.showMessage("The Campaign is not saved.", "error");
            helper.showMessage("The Campaign is not saved.", "warning");
            return;
        }

        let mediaPlanList = component.get("v.mediaPlanList");
        let tempMediaPlanList = [];
        for (let mediaPlanObj of mediaPlanList) {
            if (mediaPlanObj.Id == null || mediaPlanObj.Id == "" || mediaPlanObj.Id == undefined) {
                // 24.08.09 수정
                // helper.showMessage("The Media Plan is not saved.", "error");
                helper.showMessage("The Media Plan is not saved.", "warning");
                return;
            }
            if (!helper.requiredCheck(mediaPlanObj, campaignObj)) {
                return;
            }
            if (mediaPlanObj.Estimate__c == null && !mediaPlanObj.Cancel__c) {
                tempMediaPlanList.push(mediaPlanObj);
            }
        }

        if (tempMediaPlanList.length == 0) {
            // 24.08.09 수정
            // helper.showMessage("There are no available Media plans to create.", "error");
            helper.showMessage("There are no available Media plans to create.", "warning");
            return;
        }
        if (!window.confirm(`Would you like to make ${tempMediaPlanList.length} Estimate ?`)) {
            return;
        }
        console.log('>>>');
        helper.displaySpinner(component);

        const params = { "campaignObj": campaignObj, "strMediaPlanList": JSON.stringify(tempMediaPlanList) };
        helper.fetchData(component, 'doNewEstimate', params)
        .then($A.getCallback(function(response) {
            if (!$A.util.isEmpty(response)) {
                let retEstimateObj = response;
                component.set("v.estimateObj", retEstimateObj);
                component.set("v.mediaPlanListForEstimate", retEstimateObj.MediaPlans__r);
                component.set("v.attachmentListForEstimate", []);
                component.set("v.approvalHistoryList", []);

                for (let mediaPlanObj of mediaPlanList) {
                    if (mediaPlanObj.IsChecked__c) {
                        mediaPlanObj.Estimate__c = retEstimateObj.Id;
                        mediaPlanObj.Estimate__r = {Name: retEstimateObj.Name, Status__c: retEstimateObj.Status__c};
                        mediaPlanObj.IsChecked__c = false;
                    }
                }
                component.set("v.mediaPlanList", mediaPlanList);

                helper.showMessage("The Estimate has been created successfully.", "success");
                helper.getEstimates(component);

                let mediaPlanOfCampaignCmp = component.find("mediaPlanOfCampaign");
                mediaPlanOfCampaignCmp.find("allCheck").set("v.value", false);
                $A.get('e.force:refreshView').fire();
            }
        }));
    },

    changeMediaPlanListEvent: function(component, event, helper){
        const mediaPlanList = event.getParam("variables");
        component.set("v.mediaPlanList", mediaPlanList);
    },
    changePlanDetailListEvent: function(component, event, helper){
        const planDetailList = event.getParam("variables");
        component.set("v.mediaPlanDetailList", planDetailList);
    },

    onChangeMediaStatus: function(component, event, helper){
        let changeStatus = component.find('mediaStatus').get('v.value');
        let mediaPlanList = component.get('v.originMediaPlanList');
        component.set('v.planStatus', changeStatus);

        let newMediaPlanList = [];

        for (var plan of mediaPlanList) {
            plan.IsChecked__c = false;
            if (plan.Status__c == changeStatus) {
                newMediaPlanList.push(plan);
            }
        }
        if (changeStatus == 'All') {
            for(let plan of mediaPlanList){
                plan.IsChecked__c = false;
                if(plan.Status__c != 'Canceled'){
                    newMediaPlanList.push(plan);
                }
            }
        }
        component.find("mediaPlanOfCampaign").find("allCheck").set("v.value", false);
        component.set("v.selectedTotalRows", 0);
        component.set("v.selectedTotalCost", 0);
        component.set('v.mediaPlanList', newMediaPlanList);
    },

    doCopyCampaign: function(component, event, helper){
        let campaignObj = component.get("v.campaignObj");
        let copyCampaign = JSON.parse(JSON.stringify(campaignObj));
        helper.initCampaignEdit(copyCampaign);

        if (!window.confirm(`Would you like to copy ${campaignObj.Name} ?`)) {
            return;
        }

        // insert into campaign
        const params = {"campaignObj": JSON.stringify(copyCampaign)};
        helper.fetchData(component, 'newCampaign', params)
        .then($A.getCallback(function(response) {
            if (!$A.util.isEmpty(response)) {
                const campaignId = response.split('-')[0];
                const campaignRType = response.split('-')[1];
                if (campaignId){
                    let evt = $A.get("e.force:navigateToComponent");
                    evt.setParams({
                        componentDef: campaignRType == 'Fee'? "c:FeeCampaignDetailCmp" : "c:CampaignDetailCmp",
                        componentAttributes: {
                            campaignId: campaignId,
                        }
                    });
                    evt.fire();
                }
            }
        }))
    },
    doCancel: function(component, event, helper){
        let mediaPlanList = component.get('v.mediaPlanList');
        for(let mp of mediaPlanList){
            if(!mp.Cancel__c){
                // 24.08.09 수정
                // helper.showMessage("You can cancel the Campaign when all media plans are cancelled.", 'error');
                helper.showMessage("You can cancel the Campaign when all media plans are cancelled.", 'warning');
                return;
            }
        }
        helper.displaySpinner(component);
        const params = {'campaignId': component.get("v.campaignObj").Id};
        helper.fetchData(component, 'cancelCampaign', params)
        .then($A.getCallback(function(response) {
            if (!$A.util.isEmpty(response)) {
                const campaignObj = response;
                if (campaignObj){
                    component.set("v.campaignObj", campaignObj);
                    // helper.getEstimates(component);
                    helper.hideSpinner(component);
                    helper.showMessage("This Campaign has been cancelled.", "success");
                    $A.get('e.force:refreshView').fire();
                }
            }
        }))
    },

    doSorting : function(component, event, helper){        
        let sortList = component.get('v.sortList');
        sortList.push(
            {'label':'Media Plan Name','value':'Name'},
            {'label':'Status','value':'Status__c'},
            {'label':'Media Type','value':'MediaType__c'},
            {'label':'Media SubType','value':'MediaSubtype__c'},
            {'label':'Media Product','value':'MediaProduct__c'},
            {'label':'Media','value':'Media__r.Name'},
            {'label':'Vendor','value':'MediaVendorMapping__r.Name'},
            {'label':'Start Date','value':'StartDate__c'},
            {'label':'End Date','value':'EndDate__c'},
            {'label':'Estimate No','value':'Estimate__r.Name'},
            {'label':'Agency Commission','value':'AgencyCommission__c'},
            {'label':'Media Plan Remark','value':'Description__c'}            
        )
        if(sortList.length != 0){
            component.set('v.isOpen', true);
            var modalBody;
            $A.createComponent( 'c:multiSorted', {
                'isOpen' : component.get('v.isOpen'),
                'sortList' : component.get('v.sortList'),
                'orderBy' : component.getReference('c.handleOrderBy')
            },
            function(modalComponent, status, errorMessage) {
                console.log(modalComponent);
                console.log(status);
                if (status === "SUCCESS") {
                    
                    modalBody = modalComponent;
                    component.find('overlayLib').showCustomModal({
                        body: modalBody,
                        showCloseButton: false,
                        cssClass: "mymodal",
                        closeCallback: function() {                        
                            component.set('v.sortList',[]);
                            component.set('v.isOpen', false);
                            console.log('close');
    
                        }
                    }).then(function(overlay){                    
                        
                    });
                } else if (status === "INCOMPLETE") {
                    console.log('Server issue or client is offline.');
                } else if (status === "ERROR") {
                    console.log('error');
                    console.log(errorMessage);
                }
            });
        }
    },

    handleOrderBy : function(component, event, helper){
        var params = event.getParam('strOrderBy');
        console.log(params);
        component.set('v.isOrderBy',params);
        helper.initialize(component, helper);
    },

    handleUpload : function(component, event, helper){
        console.log('open');
        var modalBody;
        $A.createComponent( 'c:MediaPlanBulkUpload', {
            'recordId':component.get('v.campaignId'),
            'isUploadOpen':true
        },
        function(modalComponent, status, errorMessage) {
            console.log(status);
            if (status === "SUCCESS") {
                modalComponent.set('v.isHidden',false);
                modalBody = modalComponent;
                component.find('overlayLib').showCustomModal({
                    body: modalBody,
                    showCloseButton: false,
                    cssClass: "mymodal",
                    closeCallback: function() {
                    }
                }).then(function(overlay){

                });
            } else if (status === "INCOMPLETE") {
                console.log('Server issue or client is offline.');
            } else if (status === "ERROR") {
                console.log('error');
                console.log(errorMessage);
            }
        }
        );
    }

})