/**
 * @description       :
 * @author            : geonsang.park@sobetec.com
 * @group             :
 * @last modified on  : 02-05-2026
 * @last modified by  : JangJunHee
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
        var sPageURL = document.URL;
         var campaignIdIdx = sPageURL.indexOf("CampaignId");
         if (campaignIdIdx != -1) {
            var campaignId = sPageURL.substr(campaignIdIdx + 11, 15);
            var estimateIdIdx = sPageURL.indexOf("EstimateId");
            var estimateId = '';
            if (estimateIdIdx != -1) {
                estimateId = sPageURL.substr(estimateIdIdx + 11, 15);
            }
            var CampaignTypeIdx = sPageURL.indexOf("CampaignType");
            var CampaignType = '';
            if (CampaignTypeIdx != -1) {
                CampaignType = sPageURL.substr(CampaignTypeIdx + 13, 15);
            }
            helper.fetchData(component, 'authorityCheck', {
                "campaignId": campaignId
            }).then($A.getCallback(function(res) {
                component.set('v.selectedTotalRows', 0);
                component.set('v.selectedTotalCost', 0);
                component.set('v.selectedTotalGrossCost', 0);
                component.set('v.selectedTotalAgencyCommission', 0);
                component.set('v.selectedTotalMediaCommission', 0);
                if (!$A.util.isEmpty(res)) {
                    if (res != "SUCCESS") {
                        helper.showMessage("You can't see this Campaign.", 'error');
                    } else {
                        component.find("navigationService").navigate({
                            "type" : "standard__recordPage",
                            "attributes": {
                                "recordId"      : campaignId,
                                "actionName"    : "view"   //clone, edit, view
                            }
                        }, true);
                        var evt = $A.get("e.force:navigateToComponent");
                        evt.setParams({
                            componentDef: CampaignType == 'Fee'? "c:FeeCampaignDetailCmp" : "c:CampaignDetailCmp",
                            componentAttributes: {
                                campaignId : campaignId,
                                estimateId : estimateId,
                                isEditUnable : component.get('v.isEditUnable'),
                            }
                        });
                        evt.fire();
                    }
                }
            })).catch($A.getCallback(function(error) {
                console.error(error);
            }))
        }
        helper.setEditUnable(component, helper);
        helper.initialize(component, helper);
        helper.fetchMidiaType(component);
        helper.fetchPlanStatus(component);
        // edit 이 가능한 Admin User 인지 확인
        helper.checkIsAdminUser(component);
        // component.set('v.isEditAbleUser', helper.checkIsAdminUser(component));
        console.log('isEditAbleUser ::: ' + component.get('v.isEditAbleUser'));
    },

    onChangeForeignCurrencyRate: function(component, event, helper) {
        const campaignObj = component.get("v.campaignObj");
        console.log('campaignObj ::: ' , campaignObj);
        const foreignCurrencyRate = helper.nullToZero(campaignObj.ForeignCurrencyRate__c);
        if (foreignCurrencyRate == 0) {
        	component.set("v.campaignObj.ExchangeRate__c", 0);
            component.set("v.exchangedCTC", 0);
        } else {            
        	component.set("v.campaignObj.ExchangeRate__c", (100000000.0/foreignCurrencyRate) / 100000000.0);
            const exRate = component.get("v.campaignObj.ExchangeRate__c");
            const CTC = component.get("v.campaignObj.CTC__c");
            component.set("v.exchangedCTC", helper.roundToTwo(exRate * CTC));
        }
    },
    // onChangeCurrencyRate: function(component, event, helper) {
    //     const campaignObj = component.get("v.campaignObj");
    //     let exchangeRate = helper.nullToZero(campaignObj.ExchangeRate__c);
    //     if (exchangeRate == 0) {
    //     	component.set("v.campaignObj.ForeignCurrencyRate__c", 0);
    //     } else {
    //         component.set("v.campaignObj.ForeignCurrencyRate__c", Math.round(100000.0 / exchangeRate) /100000.0);
    //         const exRate = component.get("v.campaignObj.ExchangeRate__c");
    //         const CTC = component.get("v.campaignObj.CTC__c");
    //         component.set("v.exchangedCTC", exRate * CTC);
    //     }
    // },
    moreInformationDisplayToggle: function (component, event, helper) {
        const moreInformationfArea = component.find("moreInformationfArea");
        $A.util.toggleClass(moreInformationfArea, "slds-hide");
    },
    doSave: function (component, event, helper) {
        const mediaType = component.get('v.mediaType');
        // Lookup Component 오류 체크
        if (component.get("v.lookupErrorNum") > 0) {
            // 24.08.07 수정
            // helper.showMessage("Review the errors on this page.", "error");
            helper.showMessage("Review the errors on this page.", "warning");
            return;
        }

        const campaignObj = component.get("v.campaignObj");
        if (mediaType == 'All') {
            campaignObj.SelectedMediaType__c = null;
        } else {
            campaignObj.SelectedMediaType__c = mediaType;
        }

        if (new Date(Date.parse(campaignObj.StartDate__c)) > new Date(Date.parse(campaignObj.EndDate__c))) {
            // 24.08.07 수정
            // helper.showMessage("[" + campaignObj.Name + "] - The Start Date must be before the End Date.", "error");
            helper.showMessage("[" + campaignObj.Name + "] - The Start Date must be before the End Date.", "warning");
            return false;
        }

        let mediaPlanList = component.get("v.mediaPlanList");
        if(mediaPlanList.length > 0){            
            if (mediaPlanList.length <= 0) {
                // 24.08.07 수정
                // helper.showMessage("Create a Media Plan and click the Save button.", "error");
                helper.showMessage("Create a Media Plan and click the Save button.", "warning");
                return;
            }
            
            let estimateObj = component.get("v.estimateObj");
            if(component.get('v.isActive')){
                console.log('save estimate mediaplans');
                component.set('v.mediaPlanList',estimateObj.MediaPlan__r);
            }
            let newMediaPlanList = component.get('v.mediaPlanList');
            
            let mediaPlanDetailList = component.get("v.mediaPlanDetailList");
            for (let mediaPlanObj of newMediaPlanList){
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
                            // 24.08.07 수정
                            // helper.showMessage('[' + e.Name +  '] - Please confirm the Revising Media Plan Detail before save', "error");
                            helper.showMessage('[' + e.Name +  '] - Please confirm the Revising Media Plan Detail before save', "warning");
                            helper.hideSpinner(component);
                            return;
                        }

                        planDetailList.push(e);
                        sumOfGrossCost += parseInt(e.ActualCost__c);
                        if (sumOfGrossCost > planGrossCost){
                            // 24.08.07 수정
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
                "strMediaPlanList":  JSON.stringify(newMediaPlanList),
                "estimateObj": estimateObj,
                "strAgency" : campaignObj.Client__r.Agency__c,
                "strPlanDetailList" : JSON.stringify(planDetailList),
            });
            
            // save
            helper.setCallbackAllInfo(component, action, '2');
        }else{
            let action = component.get("c.save");
            console.log('??');
            action.setParams({
                "campaignObj": campaignObj,
                // "strMediaPlanList":  JSON.stringify(mediaPlanList),
                // "estimateObj": estimateObj,
                "strAgency" : campaignObj.Client__r.Agency__c,
                // "strPlanDetailList" : JSON.stringify(planDetailList),
            });
            // save
            helper.setCallbackAllInfo(component, action, '2');
        }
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
                    helper.showMessage(response, "error");
                }
            }
            helper.hideSpinner(component);
        })).catch($A.getCallback(function(error){
            console.log(error);
            const toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
                "title": "Error",
                "type": "error"
            });
            toastEvent.fire();
        }))
    },
    doRefresh : function(component, event, helper) {
        if (!window.confirm('Would you like to reload the Campaign?')) {
            return;
        }

        // Lookup Component 오류 체크
        if (component.get("v.lookupErrorNum") > 0) {
            // 24.08.07 수정
            // helper.showMessage("Review the errors on this page.", "error");
            helper.showMessage("Review the errors on this page.", "warning");
            return;
        }

        helper.displaySpinner(component);
        const campaignObj = component.get("v.campaignObj");
        let action = component.get("c.getCampaignInfoAndRelsSort");
        action.setParams({
            "campaignId": campaignObj.Id,
            "isOrderBy":''
        });
        helper.setCallbackAllInfo(component, action, '3');
        helper.getEstimates(component);
        component.set('v.isAdminEditMode', false);
    },

    doRefresh2 : function(component, event, helper) {
        console.log('캔슬 리프레시');
        
        helper.displaySpinner(component);
        const campaignObj = component.get("v.campaignObj");
        let action = component.get("c.getCampaignInfoAndRelsSort");
        action.setParams({
            "campaignId": campaignObj.Id,
            "isOrderBy":''
        });
        helper.setCallbackAllInfo(component, action, '3');
        helper.getEstimates(component);
    },

    handleActive: function (component, event, helper) {
        const tab = event.getSource();
        switch (tab.get('v.id')) {
            case 'mediaPlans' :
                component.set("v.isSaveUnable", false);
                component.set("v.isActive", false);
                component.set("v.isBillingTabActive", true);
                break;
            case 'estimates' :
                component.set("v.isBillingTabActive", true);
                component.set("v.isActive", true);
                component.set("v.isSaveUnable", false);                
                break;
            case 'order' :
                component.set("v.isActive", false);
                component.set("v.isBillingTabActive", true);
                component.set("v.isSaveUnable", false);

                console.log('component.get("v.isEditAbleUser") ::: ' + component.get("v.isEditAbleUser"));
                
                if (!$A.util.isEmpty(component.get("v.campaignObj").Id)) {
                     helper.injectComponent('c:CampaignEditSubTabForOrder', 
                        {   "campaignId": component.get("v.campaignObj").Id,
                            'isOrderBy':component.get('v.isOrderBy'), 
                            "isEditUnable": component.get("v.isEditUnable"), 
                            "isEditAbleUser": component.get("v.isEditAbleUser"),
                        }, tab);
                }
                break;
            case 'multiFilghting' :
                component.set("v.isActive", false);
                component.set("v.isBillingTabActive", true);
                component.set("v.isSaveUnable", false);
                // helper.injectComponent('c:MultiFilght', {"campaignId": component.get("v.campaignObj").Id}, tab);
                break;
            case 'billing' :
                component.set("v.isActive", false);
                component.set("v.isBillingTabActive", false);
                component.set("v.isSaveUnable", true);
                if (!$A.util.isEmpty(component.get("v.campaignObj").Id)) {
                    helper.injectComponent('c:CreateBilling', {"campaignId": component.get("v.campaignObj").Id, "isEditUnable": component.get("v.isEditUnable"),
                    "mediaPlanList": component.get("v.mediaPlanList"), "isFromCampaign": true}, tab);
                }
                break;
        }
        if (component.get('v.isAdminEditMode') == true) {
            component.set('v.isAdminEditMode', false);
            helper.setEditUnable(component, helper);
            helper.initialize(component, helper);
        }
    },
    onChangeMediaType: function(component, event, helper) {
        // initialize
        // component.set('v.mediaPlanList', component.get('v.allMediaPlanList'));
        const mediaType = component.find('mediaType').get('v.value');
        console.log('mediaType ::: ' , mediaType);
        
        component.set('v.mediaType', mediaType);

        helper.changeMediaType(component);
    },

    onChangeMediaStatus: function(component, event, helper) {
        var changeStatus = component.find('mediaStatus').get('v.value');
        component.set('v.planStatus', changeStatus);

        helper.changeStatusSelect(component);
    },

    newPlan: function(component, event, helper) {
        component.set("v.IsCreateMediaPlan", true);
    },
    copyPlan: function(component, event, helper) {
        helper.displaySpinner(component);
        let mediaPlanList = component.get("v.mediaPlanList");
        // console.log('Copy Plan mediaPlanList:::', JSON.stringify(mediaPlanList));
        let originMediaPlanList = component.get("v.originMediaPlanList");
        // console.log('Copy Plan originMediaPlanList:::', JSON.stringify(originMediaPlanList));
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
            // 24.08.07 수정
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
        // console.log('copyMediaPlanList:::', JSON.stringify(copyMediaPlanList));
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
                    helper.showMessage("No Copied Media Plan", "error");
                }
            }
        }))
    },

    copyPlanWithCampaign: function(component, event, helper) {
        component.set("v.isCopyPlanWithCampaignOpen", true);
    },

    doCopyPlanEvent: function(component, event, helper) {
        component.set('v.isCopyPlanWithCampaignOpen', false);

        console.log('doCopyPlanEvent');
        
        let mediaPlanList = event.getParam('mediaPlanList');

        console.log('mediaPlanList');
        console.log(mediaPlanList);

        if (mediaPlanList.length > 0) {
            helper.displaySpinner(component);
            let copyMediaPlanList = []; 

            for(let mediaPlan of mediaPlanList){
                let copyMediaPlanObj = JSON.parse(JSON.stringify(mediaPlan));
                helper.initMediaPlanEdit(copyMediaPlanObj);
                copyMediaPlanObj.campaign__c    = component.get('v.campaignId');
                copyMediaPlanObj.StartDate__c   = component.get('v.campaignObj').StartDate__c;
                copyMediaPlanObj.EndDate__c     = component.get('v.campaignObj').EndDate__c;
                copyMediaPlanList.push(copyMediaPlanObj);
            }

            copyMediaPlanList.reverse();

            console.log('copyMediaPlanList');
            console.log(JSON.stringify(copyMediaPlanList));

            helper.fetchData(component, 'newMediaPlans', {"mediaPlanListStr": JSON.stringify(copyMediaPlanList)})
            .then($A.getCallback(function(response) {
                if (!$A.util.isEmpty(response)) {
                    if (response.length > 0){
                        var CopyMediaPlanTypeEvent = $A.get("e.c:CopyMediaPlanTypeEvent");
                        CopyMediaPlanTypeEvent.setParams({
                            "newCopyPlanList": response
                        });
                        CopyMediaPlanTypeEvent.fire();
                        helper.hideSpinner(component);
                    }
                    else{
                        helper.hideSpinner(component);
                        helper.showMessage("No Copied Media Plan", "error");
                    }
                }
            }))

            // helper.fetchData(component, 'getMediaPlanList', {"campaignId": event.getParam('campaignId')})
            // .then($A.getCallback(function(response) {
            //     if (!$A.util.isEmpty(response)) {

            //         console.log(response);
            //         if (response.length > 0){
            //             for(let mediaPlan of response){
            //                 let copyMediaPlanObj = JSON.parse(JSON.stringify(mediaPlan));
            //                 helper.initMediaPlanEdit(copyMediaPlanObj);
            //                 copyMediaPlanObj.campaign__c    = component.get('v.campaignId');
            //                 copyMediaPlanObj.StartDate__c   = component.get('v.campaignObj').StartDate__c;
            //                 copyMediaPlanObj.EndDate__c     = component.get('v.campaignObj').EndDate__c;
            //                 copyMediaPlanList.push(copyMediaPlanObj);
            //             }

            //             copyMediaPlanList.reverse();

            //             console.log('copyMediaPlanList');
            //             console.log(JSON.stringify(copyMediaPlanList));

            //             helper.fetchData(component, 'newMediaPlans', {"mediaPlanListStr": JSON.stringify(copyMediaPlanList)})
            //             .then($A.getCallback(function(response) {
            //                 if (!$A.util.isEmpty(response)) {
            //                     if (response.length > 0){
            //                         var CopyMediaPlanTypeEvent = $A.get("e.c:CopyMediaPlanTypeEvent");
            //                         CopyMediaPlanTypeEvent.setParams({
            //                             "newCopyPlanList": response
            //                         });
            //                         CopyMediaPlanTypeEvent.fire();
            //                         helper.hideSpinner(component);
            //                     }
            //                     else{
            //                         helper.hideSpinner(component);
            //                         helper.showMessage("No Copied Media Plan", "error");
            //                     }
            //                 }
            //             }))
            //         }
            //         else{
            //             helper.hideSpinner(component);
            //             helper.showMessage("No Exist Media Plan", "error");
            //         }
            //     }
            // }))
        }        

    },

    copyCallbackInfo: function(component, event, helper) {
        var NewCopyEventParam = event.getParam("newCopyPlanList");
        if (NewCopyEventParam.length < 0) {
            return;
        } else {
            let OriginCopyMediaPlans = component.get('v.originMediaPlanList');
            let beforCopiedMediaPLans = component.get('v.mediaPlanList');
            // console.log('!!!OriginCopyMediaPlans:::', JSON.stringify(OriginCopyMediaPlans));
            // console.log('!!!beforCopiedMediaPLans:::', JSON.stringify(beforCopiedMediaPLans));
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
                        component.set('v.allMediaPlanList', JSON.parse(JSON.stringify(OriginCopyMediaPlans)));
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
                            component.set('v.selectedTotalGrossCost', 0);
                            component.set('v.selectedTotalAgencyCommission', 0);
                            component.set('v.selectedTotalMediaCommission', 0);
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
                const campaignObj = component.get("v.campaignObj");
                const foreignCurrencyRate = helper.nullToZero(campaignObj.ForeignCurrencyRate__c);
                console.log('campaignObj ::: ' , campaignObj);
                component.set("v.campaignObj.ExchangeRate__c", (100000000.0/foreignCurrencyRate) / 100000000.0);
                const exchangeRate = component.get("v.campaignObj.ExchangeRate__c");
                const CTC = component.get("v.campaignObj.CTC__c");
                console.log('exchangeRate ::: ' , exchangeRate);
                console.log('CTC ::: ' , CTC);
                component.set("v.exchangedCTC", helper.roundToTwo(exchangeRate * CTC));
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
            } else if (mediaPlan.IsChecked__c && mediaPlan.Cancel__c){
                // 24.08.07 수정
                // helper.showMessage("The Media Plan [" + mediaPlan.Name + "] is cancelled.", "error");
                helper.showMessage("The Media Plan [" + mediaPlan.Name + "] is cancelled.", "warning");
                return;
            }
            else if (mediaPlan.IsChecked__c && (mediaPlan.Estimate__c != null || mediaPlan.Status__c != 'Draft')) {
                // 24.08.07 수정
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
            // 24.08.07 수정
            // helper.showMessage("The Campaign is not saved.", "error");
            helper.showMessage("The Campaign is not saved.", "warning");
            return;
        }

        let mediaPlanList = component.get("v.mediaPlanList");
        
        let tempMediaPlanList = [];
        for (let mediaPlanObj of mediaPlanList) {
            if (mediaPlanObj.IsChecked__c) {
                if (mediaPlanObj.Id == null || mediaPlanObj.Id == "" || mediaPlanObj.Id == undefined) {
                    // 24.08.07 수정
                    // helper.showMessage("The Media Plan is not saved.", "error");
                    helper.showMessage("The Media Plan is not saved.", "warning");
                    return;
                }
                if (mediaPlanObj.Estimate__c != null) {
                    // 24.08.07 수정
                    // helper.showMessage("The Media Plan [" + mediaPlanObj.Name + "] is estimated.", "error");
                    helper.showMessage("The Media Plan [" + mediaPlanObj.Name + "] is estimated.", "warning");
                    return;
                }
                if (mediaPlanObj.Cancel__c) {
                    // 24.08.07 수정
                    // helper.showMessage("The Media Plan [" + mediaPlanObj.Name + "] has already been cancelled.", "error");
                    helper.showMessage("The Media Plan [" + mediaPlanObj.Name + "] has already been cancelled.", "warning");
                    return;
                }
                if (!helper.requiredCheck(mediaPlanObj, campaignObj)) {
                    return;
                }
                tempMediaPlanList.push(mediaPlanObj);
            }
        }
        if (tempMediaPlanList.length == 0) {
            // helper.showMessage("Please select at least one Media Plan For Create Estimate.", "error");
            helper.showMessage("Please select at least one Media Plan For Create Estimate.", "warning");
            return;
        }
        console.log('>>>');
        helper.displaySpinner(component);

        const params = { "campaignObj": campaignObj, "strMediaPlanList": JSON.stringify(tempMediaPlanList) };
        // console.log('TEST :::',JSON.stringify(tempMediaPlanList, null, 2));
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
            // 24.08.07 수정
            // helper.showMessage("The Campaign is not saved.", "error");
            helper.showMessage("The Campaign is not saved.", "warning");
            return;
        }

        let mediaPlanList = component.get("v.mediaPlanList");
        let tempMediaPlanList = [];
        for (let mediaPlanObj of mediaPlanList) {
            if (mediaPlanObj.Id == null || mediaPlanObj.Id == "" || mediaPlanObj.Id == undefined) {
                // 24.08.07 수정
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
            // 24.08.07 수정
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
        console.log('mediaPlanList ::: ' , mediaPlanList);
        
        component.set("v.mediaPlanList", mediaPlanList);
        
    },
    changePlanDetailListEvent: function(component, event, helper){
        console.log('change Event!!!');
        const planDetailList = event.getParam("variables");
        component.set("v.mediaPlanDetailList", planDetailList);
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

                let campaignId = response.split('-')[0];
                let campaignRType = response.split('-')[1];

                let mediaPlanList = component.get("v.mediaPlanList");
                let originMediaPlanList = component.get("v.originMediaPlanList");

                let copyMediaPlanList = [];
                for(let originMediaPlanObj of originMediaPlanList){
                    for (let mediaPlanObj of mediaPlanList) {
                        if (originMediaPlanObj.Id == mediaPlanObj.Id && JSON.stringify(originMediaPlanObj) == JSON.stringify(mediaPlanObj)) {
                            let copyMediaPlanObj = JSON.parse(JSON.stringify(mediaPlanObj));
                            helper.initMediaPlanEdit(copyMediaPlanObj);
                            copyMediaPlanObj.campaign__c  = campaignId;
                            delete copyMediaPlanObj.Row_Order__c;
                            copyMediaPlanList.push(copyMediaPlanObj);
                        }
                        if(originMediaPlanObj.Id == mediaPlanObj.Id && JSON.stringify(originMediaPlanObj) != JSON.stringify(mediaPlanObj)){
                            let copyMediaPlanObj = JSON.parse(JSON.stringify(originMediaPlanObj));
                            helper.initMediaPlanEdit(copyMediaPlanObj);
                            copyMediaPlanObj.campaign__c = campaignId;
                            delete copyMediaPlanObj.Row_Order__c;
                            copyMediaPlanList.push(copyMediaPlanObj);
                        }
                    }
                }

                copyMediaPlanList.reverse();

                const params = {"mediaPlanListStr": JSON.stringify(copyMediaPlanList)};
                helper.fetchData(component, 'newMediaPlans', params)
                .then($A.getCallback(function(response) {
                    if (campaignId){
                        // let url = '/one/one.app#/n/Campaign?c__CampaignId='+campaignId+'&c__CampaignType='+campaignRType;
                        // console.log('goto campaign url ::: ' + url);
                        // window.open(url,  "_blank");
                        
                        let evt = $A.get("e.force:navigateToComponent");
                        evt.setParams({
                            componentDef: campaignRType == 'Fee'? "c:FeeCampaignDetailCmp" : "c:CampaignDetailCmp",
                            componentAttributes: {
                                campaignId: campaignId,
                            }
                        });
                        evt.fire();
                    }
                }))

            }
        }))
    },
    doCancel: function(component, event, helper){
        let mediaPlanList = component.get('v.mediaPlanList');
        for(let mp of mediaPlanList){
            if(!mp.Cancel__c){
                // 24.08.07 수정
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
        })).catch($A.getCallback(function(error){
            helper.hideSpinner(component);
        }))
    },

    doSorting : function(component, event, helper){
        let sortList = component.get('v.sortList');
        sortList.push(
            {'label':'Media Plan No','value':'Name'},
            {'label':'Status','value':'Status__c'},
            {'label':'Media Type','value':'Media__r.MediaType__c'},
            {'label':'Media Subtype','value':'MediaSubtype__c'},
            {'label':'Digital Media Name','value':'DigitalMediaName__c'},
            {'label':'MediaProduct','value':'MediaProduct__c'},
            {'label':'Media','value':'Media__r.Name'},
            {'label':'Vendor','value':'MediaVendorMapping__r.Name'},
            {'label':'Start Date','value':'StartDate__c'},
            {'label':'End Date','value':'EndDate__c'},
            {'label':'Estimate No','value':'Estimate__r.Name'},
            {'label':'Gross Cost','value':'GrossCost__c'},
            {'label':'MC','value':'MC__c'},
            {'label':'Media Net','value':'MediaNet__c'},
            {'label':'AC Type','value':'ACType__c'},
            {'label':'AC','value':'AC__c'},
            {'label':'AC Amount','value':'AgencyCommission__c'},
            {'label':'Client Cost','value':'CTC__c'},
            {'label':'Media Plan Remark','value':'Description__c'},
            {'label':'Quantity','value':'Quantity__c'},
            {'label':'Digital Channel','value':'DigitalChannel__c'},
            {'label':'Position','value':'Position__c'},
            {'label':'MaterialForm','value':'MaterialForm__c'},
            {'label':'Category','value':'Category__c'},
            {'label':'Init Gross Cost','value':'InitGrossCost__c'},
            {'label':'Partner Type','value':'PartnerType__c'},
            {'label':'Partner','value':'Partner__c'},
            {'label':'Partner Amount','value':'PartnerAmount__c'},
            {'label':'Row Order','value':'Row_Order__c'}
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

    handleOrderCreated : function(component, event, helper){
        console.log('Order created, refreshing campaign detail...');
        helper.initialize(component, helper);
    },

    doAdminEditCampaign : function(component, event, helper){
        console.log('Do Admin Edit Campaign');

        component.set('v.isAdminEditMode', true);
        
        var mediaPlanOfCampaignCmp = component.find("mediaPlanOfCampaign");
        mediaPlanOfCampaignCmp.doAdminEdit();
    },

    doSaveAdminEditCampaign : function(component, event, helper){
        console.log('Do Save Admin Edit Campaign');

        var mediaPlanOfCampaignCmp = component.find('mediaPlanOfCampaign');
        mediaPlanOfCampaignCmp.getPlanForAdminEdit();
    },

    saveAdminEditEvent : function(component, event, helper){
        console.log('Do Save Admin Edit Event');

        helper.displaySpinner(component);

        let mediaPlanList       = [];
        let existDetailList     = [];
        let detailListToCreate  = [];
        let deletedDetailList = event.getParam("DeletedDetailList");

        console.log('event ::: ' , event);

        event.getParam("MediaPlanList").forEach(mediaPlan => {
            if (!mediaPlan.hasDetailAfterSendIO) {
                mediaPlanList.push(mediaPlan);
                
                if (mediaPlan.hasDetails) {
                    existDetailList.push(mediaPlan.MediaPlanDetail__r.filter((detail) => detail.Id != null));
                    detailListToCreate.push(mediaPlan.MediaPlanDetail__r.filter((detail) => detail.Id == null));
                }
            }
        });

        console.log('Apex 가기전에 데이터 꺼내보기 ::: ' + JSON.stringify(deletedDetailList));

        let action = component.get('c.saveAdminEdit');
        action.setParams({
            mediaPlanList           : mediaPlanList,
            existDetailList         : existDetailList.flat(),
            detailListToCreate      : detailListToCreate.flat(),
            deletedDetailList       : deletedDetailList
        });
        action.setCallback(this,function(res){
            console.log(res.getState());
            if(res.getState() == 'SUCCESS'){

                const empApi = component.find("empApi");
                const channel = "/event/Finish_Admin_Edit_Save__e";
                const replayId = -1;

                empApi.subscribe(channel, replayId, $A.getCallback(function(message) {
                    const payload = message.data.payload;

                    const campaignIdInPayload = payload.RequestCampaignId__c.slice(0, -3);

                    console.log('구독후에 제대로 payload 가 넘어왔는지 확인 ::: ' + campaignIdInPayload);
                    console.log('component.get("v.campaignId") ::: ' + component.get("v.campaignId"));
                    console.log(component.get("v.campaignId") == campaignIdInPayload);
                    
                    if (campaignIdInPayload == component.get("v.campaignId")) {
                        // helper.unsubscribe(component);
                        const campaignObj = component.get("v.campaignObj");

                        let action = component.get("c.getCampaignInfoAndRelsSort");
                        action.setParams({
                            "campaignId": campaignObj.Id,
                            "isOrderBy":''
                        });
                        helper.setCallbackAllInfo(component, action, '3');
                        helper.getEstimates(component);

                        helper.hideSpinner(component);
                    }

                }));

            }else{
                console.log(res.getError());
                console.log(res.getReturnValue());
            }
            component.set('v.isAdminEditMode', false);
        })
        $A.enqueueAction(action);
    },

})