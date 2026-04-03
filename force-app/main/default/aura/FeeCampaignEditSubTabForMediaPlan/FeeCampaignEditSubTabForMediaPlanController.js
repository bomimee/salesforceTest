/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 06-24-2024
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   03-04-2024   geonsang.park@sobetec.com   Initial Version
**/
({
    doInit: function(component, event, helper) {
        // 2023-11-21
        helper.fetchData(component, 'getRowsPerPageFromKey', {key : component.get('v.target')})
        .then($A.getCallback(function(response) {
            component.set('v.pageRows', response);
            component.set('v.pageRowsOK', response);
            return helper.fetchFieldListDisplay(component);
        }));
        // helper.fetchFieldListDisplay(component);
    },
    onAllCheck: function(component, event, helper) {
        const allCheckObj = event.getSource().get('v.value');
        const lineCheck = component.find('lineCheck');

        let selectedTotalCost = component.get("v.selectedTotalCost");
        let selectedTotalRows = component.get("v.selectedTotalRows");

        selectedTotalCost = 0;
        selectedTotalRows = 0;

        let mediaPlanList = component.get("v.mediaPlanList");
        if ($A.util.isEmpty(mediaPlanList)) {
            return;
        }
        let start = component.get("v.start");
        let end = component.get("v.end");

        for (; start < end; start++) {
            mediaPlanList[start].IsChecked__c = allCheckObj;

            if(mediaPlanList[start].IsChecked__c) {
                selectedTotalCost += mediaPlanList[start].CTC__c;
                selectedTotalRows += 1;
            } else {
                if (selectedTotalCost > 0) {
                    selectedTotalCost -= mediaPlanList[start].CTC__c;
                }
                if (selectedTotalRows > 0) {
                    selectedTotalRows -= 1;
                }
            }
        }

        // for (let i = 0; i < mediaPlanList.length; i++) {
        //     if(! lineCheck[i].get('v.disabled')){
        //         lineCheck[i].set('v.value', allCheckObj);
        //         mediaPlanList[i].IsChecked__c = allCheckObj;
        //     }
        // }
        component.set("v.selectedTotalCost", selectedTotalCost);
        component.set("v.selectedTotalRows", selectedTotalRows);
        component.set("v.mediaPlanList", mediaPlanList);
    },
    handleChecked: function(component, event, helper) {
        const recordIdx = event.getSource().get('v.name');
        const checkedTF = event.getSource().get('v.value');

        let selectedTotalCost = component.get("v.selectedTotalCost");
        let selectedTotalRows = component.get("v.selectedTotalRows");

        let mediaPlanList = component.get("v.mediaPlanList");
        if ($A.util.isEmpty(mediaPlanList)) {
            return;
        }

        if (checkedTF) {
            selectedTotalCost += mediaPlanList[recordIdx].CTC__c;
            selectedTotalRows += 1;
        } else {
            selectedTotalCost -= mediaPlanList[recordIdx].CTC__c;
            if (selectedTotalRows > 0) {
                selectedTotalRows -= 1;
            }
        }
        component.set("v.selectedTotalCost", selectedTotalCost);
        component.set("v.selectedTotalRows", selectedTotalRows);
        
        // component.set("v.mediaPlanList", mediaPlanList);
        component.find('allCheck').set('v.value', false);
    },
    // onGrossCostChange : function(component, event, helper) {
    //     const rowIndex = event.getSource().get("v.name");
    //     let mediaPlanList = component.get("v.mediaPlanList");
    //     let mediaPlanObj = mediaPlanList[rowIndex];

    //     // MC Amount, MediaNet, AC Amount, CTC
    //     helper.autoMCAmount(mediaPlanObj);
    //     helper.autoMediaNet(mediaPlanObj);
    //     helper.autoACAmount(mediaPlanObj);
    //     helper.autoCTC(mediaPlanObj);

    //     component.set("v.mediaPlanList", mediaPlanList);
    // },
    // onMCChange: function(component, event, helper) {
    //     const rowIndex = event.getSource().get("v.labelClass");
    //     let mediaPlanList = component.get("v.mediaPlanList");
    //     let mediaPlanObj = mediaPlanList[rowIndex];

    //     const MCPercent = Math.round(parseFloat(event.getSource().get("v.value")) * 100) / 100;
    //     mediaPlanList[rowIndex].MC__c = MCPercent;

    //     // MC Amount, MediaNet, AC Amount, CTC
    //     helper.autoMCAmount(mediaPlanObj);
    //     helper.autoMediaNet(mediaPlanObj);
    //     helper.autoACAmount(mediaPlanObj);
    //     helper.autoCTC(mediaPlanObj);
    //     component.set("v.mediaPlanList", mediaPlanList);
    // },
    // onMediaNetChange: function(component, event, helper){
    //     const rowIndex = event.getSource().get("v.name");
    //     let mediaPlanList = component.get("v.mediaPlanList");
    //     let mediaPlanObj = mediaPlanList[rowIndex];

    //     const mediaNet = parseInt(event.getSource().get("v.value"));
    //     mediaPlanList[rowIndex].MediaNet__c = mediaNet;

    //     // Gross Cost, MC Amount,AC Amount, CTC
    //     if (mediaNet > 0){
    //         helper.autoGrossCost(mediaPlanObj);
    //         helper.autoMCAmount(mediaPlanObj);
    //         helper.autoACAmount(mediaPlanObj);
    //         helper.autoCTC(mediaPlanObj);
    //     }
    //     component.set("v.mediaPlanList", mediaPlanList);
    // },
    // onACTypeChange: function(component, event, helper) {
    //     const rowIndex = event.getSource().get("v.name");
    //     const acType = event.getSource().get("v.value");

    //     let mediaPlanList = component.get("v.mediaPlanList");
    //     mediaPlanList[rowIndex].ACType__c = acType;
    //     let mediaPlanObj = mediaPlanList[rowIndex];

    //     //AC Amount, CTC
    //     helper.autoACAmount(mediaPlanObj);
    //     helper.autoCTC(mediaPlanObj);

    //     component.set("v.mediaPlanList", mediaPlanList);
    // },
    // onACChange: function(component, event, helper) {
    //     const rowIndex = event.getSource().get("v.labelClass");
    //     let mediaPlanList = component.get("v.mediaPlanList");
    //     let mediaPlanObj = mediaPlanList[rowIndex];

    //     const ACPercent = Math.round(parseFloat(event.getSource().get("v.value")) * 100) / 100;
    //     mediaPlanList[rowIndex].AC__c = ACPercent;

    //     //AC Amount, CTC
    //     if (ACPercent > 0){
    //         helper.autoACAmount(mediaPlanObj);
    //         helper.autoCTC(mediaPlanObj);
    //     }
    //     component.set("v.mediaPlanList", mediaPlanList);
    // },
    onACAmountChange: function(component, event, helper) {
        const rowIndex = event.getSource().get("v.name");
        let mediaPlanList = component.get("v.mediaPlanList");
        let mediaPlanObj = mediaPlanList[rowIndex];

        console.log('AgencyCommission__c ' , mediaPlanObj.AgencyCommission__c);

        helper.autoCTC(mediaPlanObj);
        component.set("v.mediaPlanList", mediaPlanList);
    },
    // onCTCChange: function(component, event, helper) {
    //     const rowIndex = event.getSource().get("v.name");
    //     let mediaPlanList = component.get("v.mediaPlanList");
    //     let mediaPlanObj = mediaPlanList[rowIndex];

    //     //AC, AC Amount
    //     helper.autoAC(mediaPlanObj);
    //     helper.autoACAmount(mediaPlanObj);
    //     component.set("v.mediaPlanList", mediaPlanList);
    // },
    // onPartnerTypeChange: function(component, event, helper) {
    //     const rowIndex = event.getSource().get("v.name");
    //     const partnerType = event.getSource().get("v.value");

    //     let mediaPlanList = component.get("v.mediaPlanList");
    //     mediaPlanList[rowIndex].PartnerType__c = partnerType;
    //     let mediaPlanObj = mediaPlanList[rowIndex];

    //     // Partner Amount
    //     helper.autoPartnerAmount(mediaPlanObj);
    //     component.set("v.mediaPlanList", mediaPlanList);
    // },
    // onPartnerChange: function(component, event, helper) {
    //     const rowIndex = event.getSource().get("v.labelClass");
    //     let mediaPlanList = component.get("v.mediaPlanList");
    //     let mediaPlanObj = mediaPlanList[rowIndex];
    //     helper.autoPartnerAmount(mediaPlanObj);
    //     component.set("v.mediaPlanList", mediaPlanList);
    // },
    handleRequestOrder: function(component, event, helper) {
        const mediaplanId = event.getSource().get('v.name');

        // publish event
        const compEvent = component.getEvent("buttonClickEvent");
        compEvent.setParams({
            "whoAmI": mediaplanId,
        });
        compEvent.fire();
    },
    cancelPlanDetail : function(component, event, helper) {
        let mediaPlanDetailList = component.get("v.mediaPlanDetailList");

        const splitList = event.getSource().get('v.name').split('/');
        const planId = splitList[0];
        const detailIdx = splitList[1];

        let detailObj = mediaPlanDetailList.find(obj => obj.Id == planId).MediaPlanDetail__r[detailIdx];

        // warning message
        if (!window.confirm(`Would you like to cancel  ${detailObj.Name}?`)) {
            return;
        }

        const params = {"planDetailId": detailObj.Id};
        helper.fetchData(component, 'cancelMediaPlanDetail', params)
        .then($A.getCallback(function(response) {
            if (response != null) {
                let obj = response;
                mediaPlanDetailList[detailIdx] = obj;
                component.set("v.mediaPlanDetailList", mediaPlanDetailList);
            }
        }))
    },
    // passPlanDetailList: function (component, event, helper){
    //     // publish event
    //     const compEvent = component.getEvent("changePlanDetailListEvent");
    //     compEvent.setParams({
    //         "variables": component.get("v.mediaPlanDetailList")
    //     });
    //     compEvent.fire();
    // },
    handlePlanDetailInfo: function(component, event, helper){
        helper.passPlanDetailList(component);
    },
    changeLookupRecordId: function(component, event, helper){
        console.log('changeLookupRecordId');

    },
    onMediaChange: function(component, event, helper){
        const index = event.getSource().get('v.index');
        let mediaPlanList = component.get("v.mediaPlanList");
        let planObj = mediaPlanList[index];
        planObj.MediaVendorMapping__c = null;
        planObj.MediaVendorMapping__r.Name = null;
        component.set("v.mediaPlanList", mediaPlanList);
    },
    onMediaVendorMappingChange: function(component, event, helper){
        console.log('onMediaVendorMappingChange');
        const index = event.getSource().get('v.index');
        let mediaPlanList = component.get("v.mediaPlanList");
        let planObj = mediaPlanList[index];
        component.set("v.mediaPlanList", mediaPlanList);
    },
    // onChangeBillingInputType: function(component, event, helper){
    //     const rowIndex = event.getSource().get("v.name");
    //     const billingInputType = event.getSource().get("v.value");

    //     let mediaPlanList = component.get("v.mediaPlanList");
    //     let mediaPlanObj = mediaPlanList[rowIndex];
    //     mediaPlanObj.BillingInputType__c = billingInputType;
    //     component.set("v.mediaPlanList", mediaPlanList);
    // }

    handleMediaPlanNameSort : function(component, event, helper){
        var sort = component.get('v.sortMediaPlanName');
        var mpList = component.get('v.mediaPlanList');
        if(sort){
            component.set('v.sortMediaPlanName', false);
            mpList.sort(function(a, b){
                return b.Name.localeCompare(a.Name);
            });
            component.set('v.mediaPlanList',mpList);
        }else{
            component.set('v.sortMediaPlanName', true);
            mpList.sort(function(a, b){
                return a.Name.localeCompare(b.Name);
            });
            component.set('v.mediaPlanList',mpList);
        }
    },

    handleMediaTypeSort : function(component, event, helper){
        var sort = component.get('v.sortMediaType');
        var mpList = component.get('v.mediaPlanList');
        if(sort){
            component.set('v.sortMediaType', false);
            mpList.sort(function(a, b){
                return b.MediaType__c.localeCompare(a.MediaType__c);
            });
            component.set('v.mediaPlanList',mpList);
        }else{
            component.set('v.sortMediaType', true);
            mpList.sort(function(a, b){
                return a.MediaType__c.localeCompare(b.MediaType__c);
            });
            component.set('v.mediaPlanList',mpList);
        }
    },

    handleMediaSort : function(component, event, helper){
        var sort = component.get('v.sortMedia');
        var mpList = component.get('v.mediaPlanList');
        if(sort){
            component.set('v.sortMedia', false);
            mpList.sort(function(a, b){
                return b.Media__r.Name.localeCompare(a.Media__r.Name);
            });
            component.set('v.mediaPlanList',mpList);
        }else{
            component.set('v.sortMedia', true);
            mpList.sort(function(a, b){
                return a.Media__r.Name.localeCompare(b.Media__r.Name);
            });
            component.set('v.mediaPlanList',mpList);
        }
    },

    handleVendorSort : function(component, event, helper){
        var sort = component.get('v.sortVendor');
        var mpList = component.get('v.mediaPlanList');
        if(sort){
            component.set('v.sortVendor', false);
            mpList.sort(function(a, b){
                return b.MediaVendorMapping__r.Name.localeCompare(a.MediaVendorMapping__r.Name);
            });
            component.set('v.mediaPlanList',mpList);
        }else{
            component.set('v.sortVendor', true);
            mpList.sort(function(a, b){
                return a.MediaVendorMapping__r.Name.localeCompare(b.MediaVendorMapping__r.Name);
            });
            component.set('v.mediaPlanList',mpList);
        }
    },

    handleStatusSort : function(component, event, helper){
        var sort = component.get('v.sortStatus');
        var mpList = component.get('v.mediaPlanList');
        if(sort){
            component.set('v.sortStatus', false);
            mpList.sort(function(a, b){
                return b.Status__c.localeCompare(a.Status__c);
            });
            component.set('v.mediaPlanList',mpList);
        }else{
            component.set('v.sortStatus', true);
            mpList.sort(function(a, b){
                return a.Status__c.localeCompare(b.Status__c);
            });
            component.set('v.mediaPlanList',mpList);
        }
    },

    handleEstimateSort : function(component, event, helper){
        var sort = component.get('v.sortEstimate');
        var mpList = component.get('v.mediaPlanList');
        if(sort){
            component.set('v.sortEstimate', false);
            mpList.sort(function(a, b) {
                if (!a.Estimate__r) return 1; 
                if (!b.Estimate__r) return -1;
                return b.Estimate__r.Name.localeCompare(a.Estimate__r.Name);
            });
            component.set('v.mediaPlanList', mpList);
        } else {
            component.set('v.sortEstimate', true);
            mpList.sort(function(a, b) {
                if (!a.Estimate__r) return -1;
                if (!b.Estimate__r) return 1;
                return a.Estimate__r.Name.localeCompare(b.Estimate__r.Name);
            });
            component.set('v.mediaPlanList', mpList);
        }
    },

    handleStartDateSort : function(component, event, helper){
        var sort = component.get('v.sortStartDate');
        var mpList = component.get('v.mediaPlanList');
        if(sort){
            component.set('v.sortStartDate', false);
            mpList.sort(function(a, b){
                return b.StartDate__c.localeCompare(a.StartDate__c);
            });
            component.set('v.mediaPlanList',mpList);
        }else{
            component.set('v.sortStartDate', true);
            mpList.sort(function(a, b){
                return a.StartDate__c.localeCompare(b.StartDate__c);
            });
            component.set('v.mediaPlanList',mpList);
        }
    },

    handleEndDateSort : function(component, event, helper){
        var sort = component.get('v.sortEndDate');
        var mpList = component.get('v.mediaPlanList');
        if(sort){
            component.set('v.sortEndDate', false);
            mpList.sort(function(a, b){
                return b.EndDate__c.localeCompare(a.EndDate__c);
            });
            component.set('v.mediaPlanList',mpList);
        }else{
            component.set('v.sortEndDate', true);
            mpList.sort(function(a, b){
                return a.EndDate__c.localeCompare(b.EndDate__c);
            });
            component.set('v.mediaPlanList',mpList);
        }
    },
    handleLookupClear: function(component, event, helper){
        component.find('vendorLookup').clearData();
    },
    changeStart: function(component, event, helper){
        let allCheck = component.find('allCheck');
        if (!allCheck){
            return;
        }
        allCheck.set('v.value', false);

        let mediaPlanList = component.get("v.mediaPlanList");
        if ($A.util.isEmpty(mediaPlanList) || mediaPlanList == '[]') {
            return;
        }

        for (let plan of mediaPlanList) {
            plan.IsChecked__c = false;
        }
        component.set("v.mediaPlanList", mediaPlanList);
    },

    handleRowOrderChange: function(component, event, helper){
        const rowIndex = event.getSource().get("v.name");
        let mediaPlanList = component.get("v.mediaPlanList");
        let mediaPlanObj = mediaPlanList[rowIndex];
        mediaPlanObj.Row_Order__c = event.getSource().get('v.value');
        console.log('mediaPlanList ::: ' , mediaPlanList);
        component.set('v.mediaPlanList',mediaPlanList);
    },

})