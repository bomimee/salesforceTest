/**
 * @description       :
 * @author            : geonsang.park@sobetec.com
 * @group             :
 * @last modified on  : 02-05-2026
 * @last modified by  : JangJunHee
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   02-21-2024   geonsang.park@sobetec.com   Initial Version
**/
({
    init : function(component, event, helper) {
        
        helper.getMediaPlanListForOrder(component);
        console.log('flag1');
        console.log('flag1 : ', component.get('v.mediaPlanListForOrder'));
        component.set('v.buttonDisabled', false);
    },
    doRefresh : function (component, event, helper) {
        helper.spinnerToggle(component);
        helper.getMediaPlanListForOrder(component);
        component.set('v.buttonDisabled', false);
    },
    onClickNext: function(component, event, helper) {
        const mediaPlanListForOrder = component.get('v.mediaPlanListForOrder');
        // console.log(JSON.stringify(mediaPlanListForOrder,null,2));
        for(let planObj of mediaPlanListForOrder){
            let amount = 0;
            let acAmount = 0;
            for(let planDetail of planObj.planDetailList){
                if ($A.util.isEmpty(planDetail.PlanCost__c)){
                    // 24.08.08 수정
                    // helper.showMessage("Media Plan [" + planObj.Name + "] - You must enter the Plan Cost.", "error");
                    helper.showMessage("Media Plan [" + planObj.Name + "] - You must enter the Plan Cost.", "warning");
                    return;
                }
                if (!/^[^|]*$/.test(planDetail.Description__c)) {
                    // 24.08.08 수정
                    // helper.showMessage("You cannot include the '|' symbol in the Description.", "error");
                    helper.showMessage("You cannot include the '|' symbol in the Description.", "warning");
                    return;
                }
                const description = planDetail.Description__c;
                if (description && description.length > 59) {
                    // 24.08.08 수정
                    // helper.showMessage("Media Plan [" + planObj.Name + "] - Media Plan Remark can't be more than 60 characters long.", "error");
                    helper.showMessage("Media Plan [" + planObj.Name + "] - Media Plan Remark can't be more than 60 characters long.", "warning");
                    return;
                }
                amount += parseInt(planDetail.PlanCost__c);
                acAmount += parseInt(planDetail.AgencyCommission__c);
            }
            if (amount > planObj.GrossCost__c){
                // 24.08.08 수정
                // helper.showMessage("Media Plan [" + planObj.Name + "] - The sum of each Plan Cost cannot be greater than the Gross Cost of Media Plan.", "error");
                helper.showMessage("Media Plan [" + planObj.Name + "] - The sum of each Plan Cost cannot be greater than the Gross Cost of Media Plan.", "warning");
                return;
            }
             if(acAmount > planObj.AgencyCommission__c) {
                helper.showMessage("Media Plan [" + planObj.Name + "] - The sum of each Plan Agency Commission cannot be greater than the Agency Commission of Media Plan.", "warning");
                return;
            }

            if(planObj.IsMerged__c){
                let dupSet = new Set();
                for(let planDetail of planObj.planDetailList){
                    let chkDate = planDetail.BillingYear__c + '-' + planDetail.BillingMonth__c;
                    dupSet.add(chkDate);
                }
                if(dupSet.size > 1){
                    // 24.08.08 수정
                    // helper.showMessage("Media Plan [" + planObj.Name + "] - The billing Month can't be different.", "error");
                    helper.showMessage("Media Plan [" + planObj.Name + "] - The billing Month can't be different.", "warning");
                return;
                }
                
            }
        }
        var spinner = component.find("orderRequestSpinner");
        $A.util.removeClass(spinner, "slds-hide");
        const params = {"mediaPlanListForOrder": JSON.stringify(mediaPlanListForOrder)};        
        helper.fetchData(component, "getAllMappingCheck", params)
        .then($A.getCallback(function(response) {
            if (!$A.util.isEmpty(response)) {
                console.log('response ::: ', response);
                component.set('v.orderRequestWhen', response['case']);
                console.log('orderRequestWhen :: ',component.get('v.orderRequestWhen'));
                let resCase = component.get('v.orderRequestWhen');
                if(resCase == 2 || resCase == 4){
                    let trueCase = 0;
                    let skipCase = 0;
                    let nonSkipCase = 0;
                    for(let mediaPlan of mediaPlanListForOrder){
                        if(mediaPlan.AgencyCommission__c != 0 && mediaPlan.GrossCost__c == 0 && mediaPlan.Media__r.Media_Type__r.ViewType__c == 'Traditional'){
                            trueCase++;
                        }
                        else{
                            if(mediaPlan.MediaVendorMapping__r.IsSkipBuying__c || mediaPlan.MediaVendorMapping__r.MediaVendor__r.IsSkipBuying__c){
                                skipCase++;
                            }else{
                                nonSkipCase++;
                            }
                        }
                    }
                    console.log('trueCase :: ',trueCase);
                    console.log('skipCase :: ',skipCase);
                    console.log('nonSkipCase :: ',nonSkipCase);
                    if(trueCase > 0){
                        if(skipCase > 0 && nonSkipCase == 0){
                            component.set('v.orderRequestWhen', 3);
                        }
                        if(skipCase > 0 && nonSkipCase > 0){
                            component.set('v.orderRequestWhen', 2);
                        }
                        if(skipCase == 0 && nonSkipCase == 0){
                            component.set('v.orderRequestWhen', 3);
                        }
                        if(skipCase == 0 && nonSkipCase > 0){
                            component.set('v.orderRequestWhen', 2);
                        }
                    }
                    console.log('orderRequestWhen :: ',component.get('v.orderRequestWhen'));
                }
                component.set('v.isNext', true);
                var spinner = component.find("orderRequestSpinner");
                $A.util.addClass(spinner, "slds-hide");
            }
        }))
    },

    onClickCancel: function(component, event, helper) {
        helper.initialize(component);
        component.set("v.isOpenPopUp", false);
        component.set("v.mediaPlanListForOrder", []);
        component.set('v.buttonDisabled', false);
        component.set('v.isEditUnable', false);
        // helper.spinnerToggleModal(component);
        let modalSpinner = component.find("mySpinnerModal");
        var mediaPlanList = component.get('v.mediaPlanList');
        for(let o of mediaPlanList){
            if(o.IsChecked__c) {
                o.TaxBillingType__c = null;
            }
        }

        $A.util.addClass(modalSpinner, 'slds-hide');
    },
    backToDetail: function(component, event, helper) {
        var spinner = component.find("orderRequestSpinner");
        $A.util.removeClass(spinner, "slds-hide");
        const mediaPlanListForOrder = component.get('v.mediaPlanListForOrder');
        console.log('mediaPlanListForOrder first ::: ', JSON.stringify(mediaPlanListForOrder,null,2));
        for(let obj of mediaPlanListForOrder){
            obj.IsMerged__c = false;
        }
        
        component.set('v.mediaPlanListForOrder',mediaPlanListForOrder);
        component.set("v.isNext", false);
        component.set("v.selectedBuyer", {});
        component.set("v.selectedBuyers", []);
        $A.util.addClass(spinner, "slds-hide");
    },
    onClickCreate: function(component, event, helper) {
        component.set('v.buttonDisabled', true);
        const selectedBuyers = component.get('v.selectedBuyers');
        if (selectedBuyers.length == 0) {
            // 24.08.08 수정
            // helper.showMessage("You must enter the buyer.", "error");
            helper.showMessage("You must enter the buyer.", "warning");
            component.set('v.buttonDisabled', false);
            return;
        }
        if (component.get("v.mediaPlanListForOrder").length == 0){
            // 24.08.08 수정
            // helper.showMessage("No Date - Media Plan Detail.", "error");
            helper.showMessage("No Date - Media Plan Detail.", "warning");
            component.set('v.buttonDisabled', false);
            return;
        }

        if (component.get("v.orderRequestWhen") == 2) {
            const params = {
                "selectUserProfileId": selectedBuyers[0].ProfileId,
                "condition": component.get("v.orderRequestWhen")
            };
            helper.fetchData(component, "userProfileBuyerCheck", params)
            .then($A.getCallback(function(response) {
                if (!$A.util.isEmpty(response)) {
                    if (!response) {
                        helper.showMessage("첫번째 User는 Buyer User를 선택해야 합니다.", "warning");
                        return;
                    } else {
                        helper.spinnerToggle(component);
                        helper.fetchData(component, 'createOrderLog', {mpList : component.get('v.mediaPlanListForOrder')})
                        .then($A.getCallback(function(response){
                            console.log('response ::: ' + response);                            
                            if(!$A.util.isEmpty(response)){
                                if(response == 'Success'){
                                    helper.newMediaPlanDetail(component);
                                }else{
                                    helper.showMessage('Error ' + response);
                                    component.set('v.buttonDisabled', false);
                                }
                            }
                        }))
                    }
                }
            }))
        } else {
            helper.spinnerToggle(component);
            helper.fetchData(component, 'createOrderLog', {mpList : component.get('v.mediaPlanListForOrder')})
            .then($A.getCallback(function(response){
                console.log('response ::: ' + response);
                if(!$A.util.isEmpty(response)){
                    if(response == 'Success'){
                        helper.newMediaPlanDetail(component);
                    }else{
                        helper.showMessage('Error ' + response);
                        component.set('v.buttonDisabled', false);
                    }
                }
            }))
        }
    },
    // handleButtonClickEvent: function (component, event, helper) {
    //     helper.spinnerToggle(component);

    //     const mediaplanIdx = event.getParam("whoAmI");
    //     let mediaPlanList = component.get("v.mediaPlanList");
    //     let mediaPlanListForOrder = component.get('v.mediaPlanListForOrder');
    //     const params = {"mediaPlan": mediaPlanList[mediaplanIdx]};
    //     helper.fetchData(component, "createOrderCheck", params)
    //     .then($A.getCallback(function(response) {
    //         if (!$A.util.isEmpty(response)) {
    //             const msg = response;
    //             if (msg == "SUCCESS") {
    //                 component.set("v.isOpenPopUp", true);
    //                 component.set("v.orderMediaPlan", mediaPlanList[mediaplanIdx]);
    //                 mediaPlanListForOrder.push(mediaPlanList[mediaplanIdx]);
    //                 component.set('v.mediaPlanListForOrder', mediaPlanListForOrder);
    //                 helper.initializePlanDetailListForOrder(component);
    //             } else {
    //                 helper.showMessage(msg, "error");
    //             }
    //             helper.spinnerToggle(component);
    //         }
    //     }))
    // },
    AddBuyer : function(component, event, helper) {
        let AlreadyAdded = false;
        let selectedBuyer = component.get('v.selectedBuyer');
        let selectedBuyers= component.get('v.selectedBuyers');
        component.set('v.selectedBuyers',selectedBuyers);
        for (let i = 0; i < selectedBuyers.length; i++) {
            if (selectedBuyer.Id === selectedBuyers[i].value) {
                // 24.08.08 수정
                // helper.showMessage("Already Added", "error");
                helper.showMessage("Already Added", "warning");
                AlreadyAdded = true;
                break;
            }
        }
        if (! AlreadyAdded){
            selectedBuyers.push({label: selectedBuyer.Name, value: selectedBuyer.Id,  type:'User', ProfileId: selectedBuyer.ProfileId});
            component.set('v.selectedBuyers', selectedBuyers);
            component.find('BuyerLookup').clearData();
        } else {
            component.find('BuyerLookup').clearData();
            return;
        }

        if (component.get('v.orderRequestWhen') > 1) {
            let conditionWhen = component.get('v.orderRequestWhen');
            const params = {
                "selectUserProfileId": selectedBuyer.ProfileId,
                "condition": conditionWhen
            };
            helper.fetchData(component, "userProfileBuyerCheck", params)
            .then($A.getCallback(function(response) {
                if (!$A.util.isEmpty(response)) {
                    if (component.get('v.orderRequestWhen') == 2) {
                        if (selectedBuyers[0].ProfileId == selectedBuyer.ProfileId && !response) {
                            helper.showMessage("첫번째 User는 Buyer User를 선택해야 합니다.", "warning");
                            component.set('v.selectedBuyers', []);
                        }
                    }
                    if (component.get('v.orderRequestWhen') == 3) {
                        if (!response) {
                            helper.showMessage("Media Plan이 모두 Digital(Buying process skip)인 경우, Planner 만 선택 가능합니다.", "warning");
                            let filterUsers = [];
                            for (let i=0; i<selectedBuyers.length; i++) {
                                if (selectedBuyers[i].value != selectedBuyer.Id) {
                                    filterUsers.push(selectedBuyers[i]);
                                }
                            }
                            component.set('v.selectedBuyers', filterUsers);
                        }
                    }
                    if (component.get('v.orderRequestWhen') == 4) {
                        if (!response) {
                            helper.showMessage("Media Plan이 모두 Non-Digital인 경우, Buyer 만 선택 가능합니다.", "warning");
                            let filterUsers = [];
                            for (let i=0; i<selectedBuyers.length; i++) {
                                if (selectedBuyers[i].value != selectedBuyer.Id) {
                                    filterUsers.push(selectedBuyers[i]);
                                }
                            }
                            component.set('v.selectedBuyers', filterUsers);
                        }
                    }
                }
            }))
        }
        // component.find('addBtn').set('v.disabled', true);
    },

    itemRemove : function(component, event, helper) {
        let selectedBuyers= component.get('v.selectedBuyers');
        let id = event.getParam("item").value;
        selectedBuyers = selectedBuyers.filter(buyer => buyer.value != id);
        component.set('v.selectedBuyers',selectedBuyers);
    },
    // handleUserInputData : function(component, event, helper) {
        // const buyer = component.get('v.selectedBuyer');
        // if(buyer && JSON.stringify(buyer)!= '{}'){
        //     component.find('addBtn').set('v.disabled', false);
        // }else{
        //       component.find('addBtn').set('v.disabled', true);
        // }
    // },
    // newPlanDetail : function(component, event, helper) {
    //     let planDetailList = component.get("v.planDetailList");
    //     const bookingMonthList = component.get("v.bookingMonthList");

    //     if (planDetailList.length > 0 & planDetailList.length < bookingMonthList.length){
    //         let copyPlanDetailObj = JSON.parse(JSON.stringify(planDetailList[0]));
    //         planDetailList.push(copyPlanDetailObj);
    //     };

    //     component.set("v.planDetailList", planDetailList);
    // },
    // delPlanDetail : function(component, event, helper) {
    //     let planDetailList = component.get("v.planDetailList");
    //     if (planDetailList.length == 1){
    //         return;
    //     }

    //     const detailIdx = event.getSource().get('v.name');
    //     planDetailList.splice(detailIdx, 1);

    //     component.set("v.planDetailList", planDetailList);
    // },
    handlePlanCost: function(component, event, helper){
        const detailIdx = event.getSource().get('v.name');
        const planIdx = detailIdx.split('-')[0];
        const planDetailIdx = detailIdx.split('-')[1];
        let mediaPlanListForOrder = component.get('v.mediaPlanListForOrder');
        let planObj = mediaPlanListForOrder[planIdx];
        let planDetailObj = planObj.planDetailList[planDetailIdx];
        planDetailObj.PlanCost__c = Math.round(event.getSource().get('v.value'));
        planDetailObj.ActualCost__c = planDetailObj.PlanCost__c;
        let sumOfPlanCosts = 0;
        let sumOfDetailACAmount = 0;
        // Fee 타입은 Plan Cost 값이 없으므로 Fee타입 분기처리
        console.log(JSON.stringify(planObj), ' ::: planObj');
        if(!planObj.MediaType__c.includes('Fee')){
            // 2024-03-28 이주현
            if(planObj.AC__c > 0){
                planDetailObj.AgencyCommission__c = Math.round(planDetailObj.ActualCost__c * (planObj.AC__c / 100));
            }
            // <!-- 요청사항 829 진행하면 이거 풀면됨 -->
            if(planDetailObj.ActualCost__c == 0 && planObj.AC__c == 0){
                planDetailObj.AgencyCommission__c = 0;
            }
        }
            
        

        let sumOfACs = 0;
        planDetailObj = helper.returnNetCost(planObj, planDetailObj);
        for(let detail of planObj.planDetailList){
            sumOfPlanCosts += parseInt(detail.PlanCost__c);
            sumOfACs += parseInt(detail.AgencyCommission__c);
        }
        planObj.sumACs = sumOfACs;
        planObj.sumOfPlanCosts = sumOfPlanCosts;
        component.set("v.mediaPlanListForOrder", mediaPlanListForOrder);
    },

    doCreateOrder: function(component, event, helper){
        // open [Request Order] modal
        let mediaPlanList = component.get('v.mediaPlanList');
        //let mediaPlanListForOrder = component.get('v.mediaPlanListForOrder');
        let mediaPlanListForOrder = [];
        for(let o of mediaPlanList){
            if(o.IsChecked__c) {
                o.TaxBillingType__c = component.get('v.allPlanTaxType');
                mediaPlanListForOrder.push(o);
            }
        }
        if ($A.util.isEmpty(mediaPlanListForOrder)) {
            // 24.08.08 수정
            // helper.showMessage("No rows selected", "error");
            helper.showMessage("No rows selected", "warning");
            return;
        }
        component.set('v.mediaPlanListForOrder', mediaPlanListForOrder);
        helper.initializePlanDetailListForOrder(component);

        // check the all plan detail length
        // if(helper.checkPlanDetailLength(component) > 10){
        //     // 24.08.08 수정
        //     // helper.showMessage("The number of Plan Details cannot exceed 10", "error");
        //     helper.showMessage("The number of Plan Details cannot exceed 10", "warning");
        //     component.set('v.mediaPlanListForOrder', []);
        //     for(let o of mediaPlanList){
        //         if(o.IsChecked__c) {
        //             o.TaxBillingType__c = null;
        //         }
        //     }
        //     component.set('v.mediaPlanList', mediaPlanList);
        //     return;
        // }

        component.set('v.isOpenPopUp', true);
        component.set('v.isEditUnable', true);

        // helper.spinnerToggleModal(component);
        let modalSpinner = component.find("mySpinnerModal");
        $A.util.addClass(modalSpinner, 'slds-hide');
    },

    doCancel: function(component, event, helper){
        let mediaPlanList = component.get('v.mediaPlanList');
        let checkedMediaPlan = [];
        for(let o of mediaPlanList){
            if(o.IsChecked__c) {
                checkedMediaPlan.push(o.Id);
            }
        }
        if ($A.util.isEmpty(checkedMediaPlan)) {
            // 24.08.08 수정
            // helper.showMessage("No rows selected", "error");
            helper.showMessage("No rows selected", "warning");
            return;
        }
        if (!window.confirm(`Would you like to cancel ${checkedMediaPlan.length} order?`)) {
            return;
        }
        const params = {"checkedMediaPlanList": checkedMediaPlan};
        helper.fetchData(component, "multiCheckCancel", params)
        .then($A.getCallback(function(response) {
            if (!$A.util.isEmpty(response)) {
                const msg = response;
                if (msg == "SUCCESS") {
                    helper.getMediaPlanListForOrder(component);
                    $A.get('e.force:refreshView').fire();
                } else {
                    helper.showMessage(msg, "error");
                }
            }
        }))
    },

    handleCloseOrderRequestModal:  function(component, event, helper){
        const whoAmI = event.getParam("whoAmI");
        const variables = event.getParam("variables");
        if (whoAmI === 'JntModalCmp' && !variables.isOpen ){
            component.set("v.mediaPlanListForOrder", []);
        }
    },
    doRevise: function(component, event, helper){
        let mediaPlanList = component.get('v.mediaPlanList');
        let count = 0;
        let mediaPlan = {};
        for(let o of mediaPlanList){
            if(o.IsChecked__c) {
                mediaPlan = o;
                count += 1;
            }
        }
        if (count != 1){
            // 24.08.08 수정
            // helper.showMessage("Only one media plan can be revised", "error");
            helper.showMessage("Only one media plan can be revised", "warning");
            return
        }
        helper.spinnerToggle(component);

        // revise media plan
        helper.reviseMediaPlan(component, mediaPlan);
    },
    onPlanTaxTypeChange:  function(component, event, helper){
        const rowIndex = event.getSource().get("v.name");
        const taxType = event.getSource().get("v.value");

        let mediaPlanList = component.get("v.mediaPlanListForOrder");
        mediaPlanList[rowIndex].TaxBillingType__c = taxType;

        component.set("v.mediaPlanListForOrder", mediaPlanList);
    },
    setEditUnable : function (component, helper) {
        const params = {};
        helper.fetchData(component, 'getIsEditUnable', params)
        .then($A.getCallback(function(response) {
            component.set("v.isEditUnable", response);
        }))
    },
    onAllPlanTaxTypeChange : function (component, event, helper) {
        const taxType = event.getSource().get("v.value");
        let mediaPlanList = component.get("v.mediaPlanListForOrder");
        for(let plan of mediaPlanList){
            plan.TaxBillingType__c = taxType;
        }

        component.set("v.mediaPlanListForOrder", mediaPlanList);
    },
    handleAgencyCommission : function (component, event, helper) {
        const detailIdx = event.getSource().get('v.name');
        console.log(detailIdx,' :: detailIdx');
        const planIdx = detailIdx.split('-')[0];
        console.log(planIdx,' :: planIdx');
        const planDetailIdx = detailIdx.split('-')[1];
        console.log(planDetailIdx,' ::: planDetailIdx');
        let mediaPlanListForOrder = component.get('v.mediaPlanListForOrder');
        let planObj = mediaPlanListForOrder[planIdx];
        let planDetailObj = planObj.planDetailList[planDetailIdx];
        planDetailObj.AgencyCommission__c = event.getSource().get('v.value');

        let sumOfACs = 0;
        for(let detail of planObj.planDetailList){
            sumOfACs += parseInt(detail.AgencyCommission__c);
        }
        console.log(sumOfACs,' ::: sumOfACs');
        planObj.sumACs = sumOfACs;
        component.set("v.mediaPlanListForOrder", mediaPlanListForOrder);
    },
    mergePlan : function(component, event, helper) {
        helper.spinnerToggle(component);
        const planIdx = event.getSource().get('v.name');
        const checked = event.getSource().get('v.value');

        let planList = component.get("v.mediaPlanListForOrder");
        let planObj = planList[planIdx];
        planObj.IsMerged__c = checked;
        
        // setTimeout(() => {
        component.set("v.mediaPlanListForOrder", planList);    
        helper.spinnerToggle(component);
        // }, 1000);
        
    },

    // 검색 컴포넌트 이벤트
    handleSearchEvent : function(component, event, helper) {
        let result = event.getParam("variables");
        console.log(JSON.stringify(result), ' :: result'); 
        component.set('v.mediaPlanList', result);
    },

    changeTotalCost : function(component, event, helper) {
        console.log('changeTotalCost');
        
        component.set("v.selectedTotalCost", event.getParam("selectedTotalCost"));
        component.set("v.selectedTotalRows", event.getParam("selectedTotalRows"));
        component.set("v.selectedTotalGrossCost", event.getParam("selectedTotalGrossCost"));
        component.set("v.selectedTotalAgencyCommission", event.getParam("selectedTotalAgencyCommission"));
        component.set("v.selectedTotalMediaCommission", event.getParam("selectedTotalMediaCommission"));
    },

    doAdminEditCampaign : function(component, event, helper){
        console.log('Do Admin Edit Campaign');

        component.set('v.isAdminEditMode', true);
        
        var mediaPlanOfCampaignCmp = component.find("MediaPlanOfOrder");
        mediaPlanOfCampaignCmp.doAdminEdit();
    },

    doSaveAdminEditCampaign : function(component, event, helper){
        console.log('Do Save Admin Edit Campaign');

        var mediaPlanOfCampaignCmp = component.find('MediaPlanOfOrder');
        mediaPlanOfCampaignCmp.getPlanForAdminEdit();
    },
})