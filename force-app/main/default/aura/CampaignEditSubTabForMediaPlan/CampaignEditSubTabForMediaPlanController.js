/**
 * @description       :
 * @author            : geonsang.park@sobetec.com
 * @group             :
 * @last modified on  : 02-26-2026
 * @last modified by  : JangJunHee
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   02-02-2024   geonsang.park@sobetec.com   Initial Version
**/
({
    doInit: function(component, event, helper) {

        // 2023-11-21
        console.log('RowsPerPage Change!!!');
        helper.fetchData(component, 'getRowsPerPageFromKey', {key : component.get('v.target')})
        .then($A.getCallback(function(response) {
            component.set('v.pageRows', response);
            component.set('v.pageRowsOK', response);
            // 2023-12-01
            // component.set('v.end', response);
            return helper.fetchFieldListDisplay(component);
        }));
        console.log(component.get('v.mediaPlanDetailList'));
        
        // helper.fetchFieldListDisplay(component);
    },
    // calculateWidth: function (component, event, helper) {
    //     let childObj = event.target
    //     let parObj = childObj.parentNode;
    //     while (parObj.tagName != 'TH') {
    //         parObj = parObj.parentNode;
    //     }
    //     let mouseStart = event.clientX;
    //     component.set("v.mouseStart", mouseStart);
    //     component.set("v.oldWidth", parObj.offsetWidth);
    // },
    // setNewWidth: function (component, event, helper) {
    //     let childObj = event.target
    //     let parObj = childObj.parentNode;
    //     while (parObj.tagName != 'TH') {
    //         parObj = parObj.parentNode;
    //     }
    //     let mouseStart = component.get("v.mouseStart");
    //     let oldWidth = component.get("v.oldWidth");
    //     let newWidth = event.clientX - parseFloat(mouseStart) + parseFloat(oldWidth);
    //     if(120 > newWidth){
    //         return;
    //     }
    //     parObj.style.width = newWidth + 'px';
    // },
    // setColumnWidth: function (component, event, helper) {
    //     let childObj = event.target
    //     let parObj = childObj.parentNode;
    //     while (parObj.tagName != 'TH') {
    //         parObj = parObj.parentNode;
    //     }
    //     console.log(parObj.style.width);
    // },
    changeMediaType: function(component, event, helper){
        let allCheck = component.find('allCheck');
        allCheck.set('v.value', false);

        component.set('v.start', 0);
        component.set('v.end', component.get('v.pageRowsOK'));

        // helper.fetchFieldList(component);
        helper.fetchFieldListDisplay(component);
    },
    getMediaPlanDetailList: function(component, event, helper){
        // component.set('v.start', 0);
        // component.set('v.end', component.get('v.pageRowsOK'));

        let tempMediaPlanList = component.get('v.mediaPlanList');
        
        // get Media Plan Detail list
        if(tempMediaPlanList != undefined && tempMediaPlanList.length > 0 && component.get('v.isAdminEditMode') == false){
            if(tempMediaPlanList[0].EstimateHistory__c == undefined && tempMediaPlanList[0].EstimateHistory__c == null){
                const params = {"strMediaPlanList": JSON.stringify(tempMediaPlanList), "orderId": component.get('v.orderId') };
                helper.fetchData(component, 'getMediaPlanInfoAndDetails', params)
                .then($A.getCallback(function(response) {
                    if (!$A.util.isEmpty(response)) {
                        let mediaPlanDetailList = response;

                        for (let plan of mediaPlanDetailList){
                            const startDate = plan.StartDate__c;
                            const endDate = plan.EndDate__c;
                            let betweenMonths = helper.dateMonthRange(component, startDate, endDate);
                            plan.bookingMonthList = betweenMonths;
                            
                            plan.hasDetailAfterSendIO   = false;
                            if (typeof plan.MediaPlanDetail__r === 'undefined') {   
                                plan.hasDetails         = false;
                            }else{
                                plan.hasDetails         = true;
                                for (let planDetail of plan.MediaPlanDetail__r) {
                                    if (typeof planDetail.IO__r != 'undefined' 
                                        && (planDetail.IO__r.IO_Status__c == 'Under Approval'
                                            || planDetail.IO__r.IO_Status__c == 'Vendor Confirmed')
                                    ) {
                                        plan.hasDetailAfterSendIO = true;
                                        planDetail.hasAfterSendIO = true;
                                    }else{
                                        planDetail.hasAfterSendIO = false;
                                    }
                                }
                            }

                            console.log('plan.MediaType__c ::: ' + plan.MediaType__c);
                            
                            if(plan.MediaType__c.toLowerCase().includes('fee')){
                                plan.isFeeMediaType = true;
                            }else{
                                plan.isFeeMediaType = false;
                            }

                            let tempMeidaPlan = tempMediaPlanList.find(tempMD => tempMD.Id == plan.Id);
                            tempMeidaPlan.hasDetails            = plan.hasDetails;
                            tempMeidaPlan.hasDetailAfterSendIO  = plan.hasDetailAfterSendIO;
                            tempMeidaPlan.isFeeMediaType        = plan.isFeeMediaType;
                        }
                        component.set("v.mediaPlanDetailList", mediaPlanDetailList);
                        console.log('mediaPlanDetailList ::: ' + JSON.stringify(mediaPlanDetailList));
                        console.log('tempMediaPlanList ::: ' , tempMediaPlanList);
                    }
                })).catch($A.getCallback(function(error){
                    console.log(error);
                    helper.showMessage(error,'error');
                }))
            }else{
                helper.spinnerToggle(component);
            }
        }
    },
    onAllCheck: function(component, event, helper) {
        const selectedMediaType = component.get('v.mediaType');
        const allCheckObj = event.getSource().get('v.value');
        console.log(selectedMediaType);
        console.log('allCheckObj:::', allCheckObj);

        let selectedTotalCost = component.get("v.selectedTotalCost");
        let selectedTotalRows = component.get("v.selectedTotalRows");
        let selectedTotalGrossCost = component.get("v.selectedTotalGrossCost");
        let selectedTotalAgencyCommission = component.get("v.selectedTotalAgencyCommission");
        let selectedTotalMediaCommission = component.get("v.selectedTotalMediaCommission");

        selectedTotalCost = 0;
        selectedTotalRows = 0;
        selectedTotalGrossCost = 0;
        selectedTotalAgencyCommission = 0;
        selectedTotalMediaCommission = 0;

        let mediaPlanList = component.get("v.mediaPlanList");
        if ($A.util.isEmpty(mediaPlanList)) {
            return;
        }
        console.log('mediaPlanList ::: ', JSON.stringify(mediaPlanList,null,2));
        let start = Number(component.get("v.start"));
        let end = Number(component.get("v.end"));

        // 2025.12.24 isOrder 분기 변경 후
        if (component.get('v.isOrder')){
            // console.log('start:::' , start);
            // console.log('end:::' , end);
            // console.log('pageRow:::' , component.get('v.pageRows'));
            // console.log('pageRowOK:::' , component.get('v.pageRowsOK'));
            for(; start < end; start ++){
                if(start >= mediaPlanList.length){
                    break;
                }
                if(mediaPlanList[start].TaxBillingType__c == null){
                    mediaPlanList[start].IsChecked__c = allCheckObj;
                }
                if(mediaPlanList[start].IsChecked__c) {
                    if (mediaPlanList[start].CTC__c != undefined && mediaPlanList[start].CTC__c != null) {
                        selectedTotalCost += mediaPlanList[start].CTC__c;
                    }
                    if(mediaPlanList[start].GrossCost__c != undefined && mediaPlanList[start].GrossCost__c != null){
                        selectedTotalGrossCost += mediaPlanList[start].GrossCost__c;                        
                    }
                    if(mediaPlanList[start].AgencyCommission__c != undefined && mediaPlanList[start].AgencyCommission__c != null){
                        selectedTotalAgencyCommission += mediaPlanList[start].AgencyCommission__c;
                    }
                    if(mediaPlanList[start].MediaCommission__c != undefined && mediaPlanList[start].MediaCommission__c != null){
                        selectedTotalMediaCommission += mediaPlanList[start].MediaCommission__c;
                    }
                    console.log('selectedTotalCost :: ' + selectedTotalCost);
                    console.log('selectedTotalGrossCost :: ' + selectedTotalGrossCost);
                    console.log('selectedTotalAgencyCommission :: ' + selectedTotalAgencyCommission);
                    console.log('selectedTotalMediaCommission :: ' + selectedTotalMediaCommission);
                    
                    selectedTotalRows += 1;
                }
            }
            // console.log('selectedTotalCost:::' , selectedTotalCost);
            // console.log('selectedTotalRows:::' , selectedTotalRows);
            // console.log('selectedTotalGrossCost:::' , selectedTotalGrossCost);
            // console.log('selectedTotalAgencyCommission:::' , selectedTotalAgencyCommission);
            // console.log('selectedTotalMediaCommission:::' , selectedTotalMediaCommission);
        }else{
            for (; start < end; start++) {
                if(start >= mediaPlanList.length){
                    break;
                }

                // 보여지는 Row만 Check 되도록
                if (selectedMediaType == mediaPlanList[start].NewMediaType__c || selectedMediaType === 'All'){
                    mediaPlanList[start].IsChecked__c = allCheckObj;
                }

                if(mediaPlanList[start].IsChecked__c) {
                    if (mediaPlanList[start].CTC__c != undefined && mediaPlanList[start].CTC__c != null) {
                        selectedTotalCost += mediaPlanList[start].CTC__c;
                    }
                    if(mediaPlanList[start].GrossCost__c != undefined && mediaPlanList[start].GrossCost__c != null){
                        selectedTotalGrossCost += mediaPlanList[start].GrossCost__c;                        
                    }
                    if(mediaPlanList[start].AgencyCommission__c != undefined && mediaPlanList[start].AgencyCommission__c != null){
                        selectedTotalAgencyCommission += mediaPlanList[start].AgencyCommission__c;
                    }
                    if(mediaPlanList[start].MediaCommission__c != undefined && mediaPlanList[start].MediaCommission__c != null){
                        selectedTotalMediaCommission += mediaPlanList[start].MediaCommission__c;
                    }
                    console.log('selectedTotalCost :: ' + selectedTotalCost);
                    console.log('selectedTotalGrossCost :: ' + selectedTotalGrossCost);
                    console.log('selectedTotalAgencyCommission :: ' + selectedTotalAgencyCommission);
                    console.log('selectedTotalMediaCommission :: ' + selectedTotalMediaCommission);
                    
                    selectedTotalRows += 1;
                } else {
                    if (mediaPlanList[start].CTC__c != undefined && mediaPlanList[start].CTC__c != null) {
                        if (selectedTotalCost > 0) {
                            selectedTotalCost -= mediaPlanList[start].CTC__c;
                        }
                        if (selectedTotalGrossCost > 0) {
                            selectedTotalGrossCost -= mediaPlanList[start].GrossCost__c;

                        }
                        if (selectedTotalAgencyCommission > 0) {
                            selectedTotalAgencyCommission -= mediaPlanList[start].AgencyCommission__c;
                        }
                        if (selectedTotalMediaCommission > 0) {
                            selectedTotalMediaCommission -= mediaPlanList[start].MediaCommission__c;
                        }
                    }
                    if (selectedTotalRows > 0) {
                        selectedTotalRows -= 1;
                    }
                }
            }
        }

        // 2025.12.24 isOrder 분기 변경 전
        // if (component.get('v.isOrder')){
        //     // console.log('start:::' , start);
        //     // console.log('end:::' , end);
        //     // console.log('pageRow:::' , component.get('v.pageRows'));
        //     // console.log('pageRowOK:::' , component.get('v.pageRowsOK'));
        //     for(; start < end; start ++){
        //         if(start >= mediaPlanList.length){
        //             break;
        //         }
        //         if(mediaPlanList[start].TaxBillingType__c == null){
        //             mediaPlanList[start].IsChecked__c = allCheckObj;
        //         }
        //         if(mediaPlanList[start].IsChecked__c) {
        //             if (mediaPlanList[start].CTC__c != undefined && mediaPlanList[start].CTC__c != null) {
        //                 selectedTotalCost += mediaPlanList[start].CTC__c;
        //             }
        //             selectedTotalRows += 1;
        //         }
        //     }
        //     // console.log('selectedTotalCost:::' , selectedTotalCost);
        //     // console.log('selectedTotalRows:::' , selectedTotalRows);
        //     // console.log('selectedTotalGrossCost:::' , selectedTotalGrossCost);
        //     // console.log('selectedTotalAgencyCommission:::' , selectedTotalAgencyCommission);
        //     // console.log('selectedTotalMediaCommission:::' , selectedTotalMediaCommission);
        // }else{
        //     for (; start < end; start++) {
        //         if(start >= mediaPlanList.length){
        //             break;
        //         }

        //         // 보여지는 Row만 Check 되도록
        //         if (selectedMediaType == mediaPlanList[start].NewMediaType__c || selectedMediaType === 'All'){
        //             mediaPlanList[start].IsChecked__c = allCheckObj;
        //         }

        //         if(mediaPlanList[start].IsChecked__c) {
        //             if (mediaPlanList[start].CTC__c != undefined && mediaPlanList[start].CTC__c != null) {
        //                 selectedTotalCost += mediaPlanList[start].CTC__c;
        //             }
        //             if(mediaPlanList[start].GrossCost__c != undefined && mediaPlanList[start].GrossCost__c != null){
        //                 selectedTotalGrossCost += mediaPlanList[start].GrossCost__c;                        
        //             }
        //             if(mediaPlanList[start].AgencyCommission__c != undefined && mediaPlanList[start].AgencyCommission__c != null){
        //                 selectedTotalAgencyCommission += mediaPlanList[start].AgencyCommission__c;
        //             }
        //             if(mediaPlanList[start].MediaCommission__c != undefined && mediaPlanList[start].MediaCommission__c != null){
        //                 selectedTotalMediaCommission += mediaPlanList[start].MediaCommission__c;
        //             }
        //             console.log('selectedTotalCost :: ' + selectedTotalCost);
        //             console.log('selectedTotalGrossCost :: ' + selectedTotalGrossCost);
        //             console.log('selectedTotalAgencyCommission :: ' + selectedTotalAgencyCommission);
        //             console.log('selectedTotalMediaCommission :: ' + selectedTotalMediaCommission);
                    
        //             selectedTotalRows += 1;
        //         } else {
        //             if (mediaPlanList[start].CTC__c != undefined && mediaPlanList[start].CTC__c != null) {
        //                 if (selectedTotalCost > 0) {
        //                     selectedTotalCost -= mediaPlanList[start].CTC__c;
        //                 }
        //                 if (selectedTotalGrossCost > 0) {
        //                     selectedTotalGrossCost -= mediaPlanList[start].GrossCost__c;

        //                 }
        //                 if (selectedTotalAgencyCommission > 0) {
        //                     selectedTotalAgencyCommission -= mediaPlanList[start].AgencyCommission__c;
        //                 }
        //                 if (selectedTotalMediaCommission > 0) {
        //                     selectedTotalMediaCommission -= mediaPlanList[start].MediaCommission__c;
        //                 }
        //             }
        //             if (selectedTotalRows > 0) {
        //                 selectedTotalRows -= 1;
        //             }
        //         }
        //     }
        // }

        component.set("v.selectedTotalCost", selectedTotalCost);
        component.set("v.selectedTotalRows", selectedTotalRows);
        component.set("v.selectedTotalGrossCost", selectedTotalGrossCost);
        component.set("v.selectedTotalAgencyCommission", selectedTotalAgencyCommission);
        component.set("v.selectedTotalMediaCommission", selectedTotalMediaCommission);
        component.set("v.mediaPlanList", mediaPlanList);

        // publish event
        const selectRowEvent = component.getEvent("selectRowEvent");
        selectRowEvent.setParams({
            "selectedTotalCost"                 : selectedTotalCost,
            "selectedTotalRows"                 : selectedTotalRows,
            "selectedTotalGrossCost"            : selectedTotalGrossCost,
            "selectedTotalAgencyCommission"     : selectedTotalAgencyCommission,
            "selectedTotalMediaCommission"      : selectedTotalMediaCommission,
        });
        selectRowEvent.fire();
    },
    handleChecked: function(component, event, helper) {
        const recordIdx = event.getSource().get('v.name');
        const checkedTF = event.getSource().get('v.value');
        console.log(recordIdx);
        let selectedTotalCost = component.get("v.selectedTotalCost");
        let selectedTotalRows = component.get("v.selectedTotalRows");
        let selectedTotalGrossCost = component.get("v.selectedTotalGrossCost");
        let selectedTotalAgencyCommission = component.get("v.selectedTotalAgencyCommission");
        let selectedTotalMediaCommission = component.get("v.selectedTotalMediaCommission");

        let mediaPlanList = component.get("v.mediaPlanList");
        if ($A.util.isEmpty(mediaPlanList)) {
            return;
        }

        if (checkedTF) {
            if (mediaPlanList[recordIdx].CTC__c != undefined && mediaPlanList[recordIdx].CTC__c != null) {
                selectedTotalCost += mediaPlanList[recordIdx].CTC__c;
            }
            if(mediaPlanList[recordIdx].GrossCost__c != undefined && mediaPlanList[recordIdx].GrossCost__c != null){
                selectedTotalGrossCost += mediaPlanList[recordIdx].GrossCost__c;                        
            }
            if(mediaPlanList[recordIdx].AgencyCommission__c != undefined && mediaPlanList[recordIdx].AgencyCommission__c != null){
                selectedTotalAgencyCommission += mediaPlanList[recordIdx].AgencyCommission__c;
            }
            if(mediaPlanList[recordIdx].MediaCommission__c != undefined && mediaPlanList[recordIdx].MediaCommission__c != null){
                selectedTotalMediaCommission += mediaPlanList[recordIdx].MediaCommission__c;
            }
            selectedTotalRows += 1;
        } else {
            if (mediaPlanList[recordIdx].CTC__c != undefined && mediaPlanList[recordIdx].CTC__c != null) {
                selectedTotalCost -= mediaPlanList[recordIdx].CTC__c;
            }
            if(mediaPlanList[recordIdx].GrossCost__c != undefined && mediaPlanList[recordIdx].GrossCost__c != null){
                selectedTotalGrossCost -= mediaPlanList[recordIdx].GrossCost__c;                        
            }
            if(mediaPlanList[recordIdx].AgencyCommission__c != undefined && mediaPlanList[recordIdx].AgencyCommission__c != null){
                selectedTotalAgencyCommission -= mediaPlanList[recordIdx].AgencyCommission__c;
            }
            if(mediaPlanList[recordIdx].MediaCommission__c != undefined && mediaPlanList[recordIdx].MediaCommission__c != null){
                selectedTotalMediaCommission -= mediaPlanList[recordIdx].MediaCommission__c;
            }
            if (selectedTotalRows > 0) {
                selectedTotalRows -= 1;
            }
        }
        component.set("v.selectedTotalCost", selectedTotalCost);
        component.set("v.selectedTotalRows", selectedTotalRows);
        component.set("v.selectedTotalGrossCost", selectedTotalGrossCost);
        component.set("v.selectedTotalAgencyCommission", selectedTotalAgencyCommission);
        component.set("v.selectedTotalMediaCommission", selectedTotalMediaCommission);

        // publish event
        const selectRowEvent = component.getEvent("selectRowEvent");
        selectRowEvent.setParams({
            "selectedTotalCost"                 : selectedTotalCost,
            "selectedTotalRows"                 : selectedTotalRows,
            "selectedTotalGrossCost"            : selectedTotalGrossCost,
            "selectedTotalAgencyCommission"     : selectedTotalAgencyCommission,
            "selectedTotalMediaCommission"      : selectedTotalMediaCommission,
        });
        selectRowEvent.fire();

        // component.set("v.mediaPlanList", mediaPlanList);
        component.find('allCheck').set('v.value', false);
    },
    onGrossCostChange : function(component, event, helper) {
        const rowIndex = event.getSource().get("v.name");
        let mediaPlanList = component.get("v.mediaPlanList");
        let mediaPlanObj = mediaPlanList[rowIndex];
        let grossCost = mediaPlanObj.GrossCost__c;
        
        // round
        mediaPlanObj.GrossCost__c = Math.round(grossCost);

        helper.autoMCAmount(mediaPlanObj);
        helper.autoMediaNet(mediaPlanObj);
        helper.autoACAmount(mediaPlanObj);
        helper.autoCTC(mediaPlanObj);
        helper.autoPartnerAmount(mediaPlanObj);

        let mediaPlanDetailList;
        let planObjInDetailList;

        if (component.get('v.isAdminEditMode')) {
            mediaPlanDetailList = component.get("v.mediaPlanDetailList");
            planObjInDetailList = mediaPlanDetailList.find(function (obj) { return obj.Id === mediaPlanObj.Id; });

            if (planObjInDetailList && planObjInDetailList.MediaPlanDetail__r && planObjInDetailList.MediaPlanDetail__r.length > 0) {
                // Plan 금액을 Detail에 일할계산으로 배분
                console.log('onGrossCostChange flag 1');
                
                helper.distributePlanAmountToDetailsByProration(mediaPlanObj, planObjInDetailList);    
                console.log('onGrossCostChange flag 2');
            }
        }
        
        component.set("v.mediaPlanList", mediaPlanList);
        if (component.get('v.isAdminEditMode') && planObjInDetailList) {
            console.log('set?');
            
            component.set("v.mediaPlanDetailList", mediaPlanDetailList);
        }

        // MC Amount, MediaNet, AC Amount, CTC
        // helper.autoMCAmount(mediaPlanObj);
        // helper.autoMediaNet(mediaPlanObj);
        // helper.autoACAmount(mediaPlanObj);
        // helper.autoCTC(mediaPlanObj);
        // helper.autoPartnerAmount(mediaPlanObj);

        // component.set("v.mediaPlanList", mediaPlanList);
    },
    onMCChange: function(component, event, helper) {
        const rowIndex = event.getSource().get("v.labelClass");
        let mediaPlanList = component.get("v.mediaPlanList");
        let mediaPlanObj = mediaPlanList[rowIndex];

        // const MCPercent = Math.round(parseFloat(event.getSource().get("v.value")) * 100) / 100;
        const MCPercent = parseFloat(event.getSource().get("v.value"));
        mediaPlanList[rowIndex].MC__c = MCPercent;

        helper.autoMCAmount(mediaPlanObj);
        helper.autoMediaNet(mediaPlanObj);
        helper.autoACAmount(mediaPlanObj);
        helper.autoCTC(mediaPlanObj);
        helper.autoPartnerAmount(mediaPlanObj);

        let mediaPlanDetailList;
        let planObjInDetailList;

        if (component.get('v.isAdminEditMode')) {
            mediaPlanDetailList = component.get("v.mediaPlanDetailList");
            planObjInDetailList = mediaPlanDetailList.find(function (obj) { return obj.Id === mediaPlanObj.Id; });

            if (planObjInDetailList && planObjInDetailList.MediaPlanDetail__r && planObjInDetailList.MediaPlanDetail__r.length > 0) {
                // Plan 금액을 Detail에 일할계산으로 배분
                helper.distributePlanAmountToDetailsByProration(mediaPlanObj, planObjInDetailList);    
            }
        }
        
        component.set("v.mediaPlanList", mediaPlanList);
        if (component.get('v.isAdminEditMode') && planObjInDetailList) {
            component.set("v.mediaPlanDetailList", mediaPlanDetailList);
        }

        // MC Amount, MediaNet, AC Amount, CTC
        // helper.autoMCAmount(mediaPlanObj);
        // helper.autoMediaNet(mediaPlanObj);
        // helper.autoACAmount(mediaPlanObj);
        // helper.autoCTC(mediaPlanObj);
        // helper.autoPartnerAmount(mediaPlanObj);
        // component.set("v.mediaPlanList", mediaPlanList);
    },
    onMediaNetChange: function(component, event, helper){
        const rowIndex = event.getSource().get("v.name");
        let mediaPlanList = component.get("v.mediaPlanList");
        let mediaPlanObj = mediaPlanList[rowIndex];

        let mediaNet = parseInt(event.getSource().get("v.value"));        
        if(isNaN(mediaNet)){
            mediaNet = 0;
        }
        mediaPlanList[rowIndex].MediaNet__c = mediaNet;
        console.log('mediaNet ::: ' + mediaNet);

        helper.autoGrossCost(mediaPlanObj);
        helper.autoMCAmount(mediaPlanObj);
        helper.autoACAmount(mediaPlanObj);
        helper.autoCTC(mediaPlanObj);
        helper.autoPartnerAmount(mediaPlanObj);

        let mediaPlanDetailList;
        let planObjInDetailList;

        if (component.get('v.isAdminEditMode')) {
            mediaPlanDetailList = component.get("v.mediaPlanDetailList");
            planObjInDetailList = mediaPlanDetailList.find(function (obj) { return obj.Id === mediaPlanObj.Id; });

            if (planObjInDetailList && planObjInDetailList.MediaPlanDetail__r && planObjInDetailList.MediaPlanDetail__r.length > 0) {
                // Plan 금액을 Detail에 일할계산으로 배분
                helper.distributePlanAmountToDetailsByProration(mediaPlanObj, planObjInDetailList);    
            }
        }
        
        component.set("v.mediaPlanList", mediaPlanList);
        if (component.get('v.isAdminEditMode') && planObjInDetailList) {
            component.set("v.mediaPlanDetailList", mediaPlanDetailList);
        }
        
        // Gross Cost, MC Amount,AC Amount, CTC
        // if (mediaNet > 0){
        //     helper.autoGrossCost(mediaPlanObj);
        //     helper.autoMCAmount(mediaPlanObj);
        //     helper.autoACAmount(mediaPlanObj);
        //     helper.autoCTC(mediaPlanObj);
        //     helper.autoPartnerAmount(mediaPlanObj);
        // // }
        // component.set("v.mediaPlanList", mediaPlanList);
    },
    onRefundableChange: function(component, event, helper){
        const rowIndex = event.getSource().get("v.name");
        let mediaPlanList = component.get("v.mediaPlanList");
        let mediaPlanObj = mediaPlanList[rowIndex];
    
        let mediaRefundable = parseInt(event.getSource().get("v.value"));
        
        if (isNaN(mediaRefundable) || mediaRefundable === null || mediaRefundable === '') {
            mediaRefundable = 0;
        }
    
        mediaPlanList[rowIndex].Media_Comm_Refundable__c = mediaRefundable;
        console.log('mediaRefundable ========== ' + mediaRefundable);
    
        helper.autoGrossCost(mediaPlanObj);
        helper.autoMCAmount(mediaPlanObj);
        helper.autoACAmount(mediaPlanObj);
        helper.autoCTC(mediaPlanObj);
        helper.autoPartnerAmount(mediaPlanObj);
    
        let mediaPlanDetailList;
        let planObjInDetailList;

        if (component.get('v.isAdminEditMode')) {
            mediaPlanDetailList = component.get("v.mediaPlanDetailList");
            planObjInDetailList = mediaPlanDetailList.find(function (obj) { return obj.Id === mediaPlanObj.Id; });

            if (planObjInDetailList && planObjInDetailList.MediaPlanDetail__r && planObjInDetailList.MediaPlanDetail__r.length > 0) {
                // Plan 금액을 Detail에 일할계산으로 배분
                helper.distributePlanAmountToDetailsByProration(mediaPlanObj, planObjInDetailList);    
            }
        }
        
        component.set("v.mediaPlanList", mediaPlanList);
        if (component.get('v.isAdminEditMode') && planObjInDetailList) {
            component.set("v.mediaPlanDetailList", mediaPlanDetailList);
        }
    },    
    onACTypeChange: function(component, event, helper) {
        const rowIndex = event.getSource().get("v.name");
        const acType = event.getSource().get("v.value");

        let mediaPlanList = component.get("v.mediaPlanList");
        mediaPlanList[rowIndex].ACType__c = acType;
        let mediaPlanObj = mediaPlanList[rowIndex];

        //AC Amount, CTC
        helper.autoACAmount(mediaPlanObj);
        helper.autoCTC(mediaPlanObj);
        helper.autoPartnerAmount(mediaPlanObj);

        let mediaPlanDetailList;
        let planObjInDetailList;

        if (component.get('v.isAdminEditMode')) {
            mediaPlanDetailList = component.get("v.mediaPlanDetailList");
            planObjInDetailList = mediaPlanDetailList.find(function (obj) { return obj.Id === mediaPlanObj.Id; });

            if (planObjInDetailList && planObjInDetailList.MediaPlanDetail__r && planObjInDetailList.MediaPlanDetail__r.length > 0) {
                // Plan 금액을 Detail에 일할계산으로 배분
                helper.distributePlanAmountToDetailsByProration(mediaPlanObj, planObjInDetailList);    
            }
        }
        
        component.set("v.mediaPlanList", mediaPlanList);
        if (component.get('v.isAdminEditMode') && planObjInDetailList) {
            component.set("v.mediaPlanDetailList", mediaPlanDetailList);
        }
    },
    onACChange: function(component, event, helper) {
        const rowIndex = event.getSource().get("v.labelClass");
        let mediaPlanList = component.get("v.mediaPlanList");
        let mediaPlanObj = mediaPlanList[rowIndex];

        const ACPercent = Math.round(parseFloat(event.getSource().get("v.value")) * 100) / 100;
        mediaPlanList[rowIndex].AC__c = ACPercent;

        
        //AC Amount, CTC
        // if (ACPercent > 0){
            helper.autoACAmount(mediaPlanObj);
            helper.autoCTC(mediaPlanObj);
            helper.autoPartnerAmount(mediaPlanObj);
        // }
        let mediaPlanDetailList;
        let planObjInDetailList;

        
        if (component.get('v.isAdminEditMode')) {
            mediaPlanDetailList = component.get("v.mediaPlanDetailList");
            planObjInDetailList = mediaPlanDetailList.find(function (obj) { return obj.Id === mediaPlanObj.Id; });
            
            if (planObjInDetailList && planObjInDetailList.MediaPlanDetail__r && planObjInDetailList.MediaPlanDetail__r.length > 0) {
                // Plan 금액을 Detail에 일할계산으로 배분
                helper.distributePlanAmountToDetailsByProration(mediaPlanObj, planObjInDetailList);    
            }
        }
        
        component.set("v.mediaPlanList", mediaPlanList);
        if (component.get('v.isAdminEditMode') && planObjInDetailList) {
            component.set("v.mediaPlanDetailList", mediaPlanDetailList);
        }
    },

    onMCAmountChange : function(component, event, helper){
        const rowIndex = event.getSource().get("v.name");
        let mediaPlanList = component.get("v.mediaPlanList");
        let mediaPlanObj = mediaPlanList[rowIndex];
        const mediaNet = helper.nullToZero(mediaPlanObj.MediaNet__c);
        const mcAmount = helper.nullToZero(mediaPlanObj.MCAmount__c);
        mediaPlanObj.MediaNet__c = Math.round(parseInt(mediaNet) - parseInt(mcAmount));
        console.log('mediaPlanObj :: ' , mediaPlanObj);
        helper.autoMCAmount(mediaPlanObj);
        helper.autoMediaNet(mediaPlanObj);

        let mediaPlanDetailList;
        let planObjInDetailList;

        if (component.get('v.isAdminEditMode')) {
            mediaPlanDetailList = component.get("v.mediaPlanDetailList");
            planObjInDetailList = mediaPlanDetailList.find(function (obj) { return obj.Id === mediaPlanObj.Id; });

            if (planObjInDetailList && planObjInDetailList.MediaPlanDetail__r && planObjInDetailList.MediaPlanDetail__r.length > 0) {
                // Plan 금액을 Detail에 일할계산으로 배분
                helper.distributePlanAmountToDetailsByProration(mediaPlanObj, planObjInDetailList);    
            }
        }
        
        component.set("v.mediaPlanList", mediaPlanList);
        if (component.get('v.isAdminEditMode') && planObjInDetailList) {
            component.set("v.mediaPlanDetailList", mediaPlanDetailList);
        }

    },

    onACAmountChange: function(component, event, helper) {
        const rowIndex = event.getSource().get("v.name");
        let mediaPlanList = component.get("v.mediaPlanList");
        let mediaPlanObj = mediaPlanList[rowIndex];

        //AC, CTC
        // helper.autoAC(mediaPlanObj);
        helper.autoCTC(mediaPlanObj);
        helper.autoPartnerAmount(mediaPlanObj);

        let mediaPlanDetailList;
        let planObjInDetailList;

        if (component.get('v.isAdminEditMode')) {
            mediaPlanDetailList = component.get("v.mediaPlanDetailList");
            planObjInDetailList = mediaPlanDetailList.find(function (obj) { return obj.Id === mediaPlanObj.Id; });
            
            if (planObjInDetailList && planObjInDetailList.MediaPlanDetail__r && planObjInDetailList.MediaPlanDetail__r.length > 0) {
                // Plan 금액을 Detail에 일할계산으로 배분
                helper.distributePlanAmountToDetailsByProration(mediaPlanObj, planObjInDetailList);    
            }
        }
        
        component.set("v.mediaPlanList", mediaPlanList);
        if (component.get('v.isAdminEditMode') && planObjInDetailList) {
            component.set("v.mediaPlanDetailList", mediaPlanDetailList);
        }
    },
    onCTCChange: function(component, event, helper) {
        const rowIndex = event.getSource().get("v.name");
        let mediaPlanList = component.get("v.mediaPlanList");
        let mediaPlanObj = mediaPlanList[rowIndex];

        //AC, AC Amount
        helper.autoAC(mediaPlanObj);
        helper.autoACAmount(mediaPlanObj);
        component.set("v.mediaPlanList", mediaPlanList);
    },
    onPartnerTypeChange: function(component, event, helper) {
        const rowIndex = event.getSource().get("v.name");
        const partnerType = event.getSource().get("v.value");

        let mediaPlanList = component.get("v.mediaPlanList");
        mediaPlanList[rowIndex].PartnerType__c = partnerType;
        let mediaPlanObj = mediaPlanList[rowIndex];

        // Partner Amount
        helper.autoPartnerAmount(mediaPlanObj);
        component.set("v.mediaPlanList", mediaPlanList);
    },
    onPartnerChange: function(component, event, helper) {
        const rowIndex = event.getSource().get("v.labelClass");
        let mediaPlanList = component.get("v.mediaPlanList");
        let mediaPlanObj = mediaPlanList[rowIndex];
        helper.autoPartnerAmount(mediaPlanObj);
        component.set("v.mediaPlanList", mediaPlanList);
    },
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
    handleReviseActualCost: function (component, event, helper){
        // 2023-11-16
        // modify the actual cost (for revise)
        const index = event.getSource().get('v.name');
        const planIdx = index.split('_')[0];
        const planDetailIdx = index.split('_')[1];
        let mediaPlanList = component.get("v.mediaPlanList");
        let planObj = mediaPlanList[planIdx];
        let mediaPlanDetailList = component.get("v.mediaPlanDetailList");
        let detailObj = mediaPlanDetailList.find(obj => obj.Id == planObj.Id).MediaPlanDetail__r[planDetailIdx];
        console.log(detailObj.Name);

        // change media commission
        helper.autoPlanDetailMCAmount(planObj, detailObj);
        helper.autoPlanDetailActualCostNet(planObj, detailObj);
        helper.autoPlanDetailACAmount(planObj, detailObj);
        // helper.calculateSumOfAllAmountForPlan(component, planObj);

        component.set("v.mediaPlanDetailList", mediaPlanDetailList);
        component.set("v.mediaPlanList", mediaPlanList);

        // change actual cost net
        // change agency commission
    },
    handleReviseAgencyCommission: function (component, event, helper){
        // 2023-11-16
        // modify the actual cost (for revise)
        const index = event.getSource().get('v.name');
        console.log('index:::' + index);
        const planIdx = index.split('_')[0];
        console.log('planIdx:::' + planIdx);
        const planDetailIdx = index.split('_')[1];
        console.log('planDetailIdx:::' + planDetailIdx);
        let mediaPlanList = component.get("v.mediaPlanList");
        let planObj = mediaPlanList[planIdx];
        let mediaPlanDetailList = component.get("v.mediaPlanDetailList");
        let detailObj = mediaPlanDetailList.find(obj => obj.Id == planObj.Id).MediaPlanDetail__r[planDetailIdx];
        console.log(detailObj.Name);
        if(helper.nullToZero(planObj.AC__c) != 0 && !component.get('v.isAdminEditMode')){
            helper.showMessage('You cannot modify the Agency Commission.', 'info');
            return;
        }
        if (detailObj.AgencyCommission__c > planObj.AgencyCommission__c && component.get('v.isAdminEditMode') == false){
            // 24.08.08 수정
            // helper.showMessage('Media Plan Detail Agency Commission cannot be greater than the Media Plan Agency Commission.', 'error');
            helper.showMessage('Media Plan Detail Agency Commission cannot be greater than the Media Plan Agency Commission.', 'warning');
            return;
        }
        // helper.calculateSumOfAllAmountForPlan(component, planObj);

        component.set("v.mediaPlanDetailList", mediaPlanDetailList);
        component.set("v.mediaPlanList", mediaPlanList);
    },
    handlePlanDetailInfo: function(component, event, helper){
        // 2023-11-16
        helper.passPlanDetailList(component);
    },

    handleChangeBillingType:function(component, event, helper){
        const index = event.getSource().get('v.name');
        console.log('index:::' + index);
        console.log(JSON.stringify(event.getSource().get('v.value')));
        const planIdx = index.split('_')[0];
        console.log('planIdx:::' + planIdx);
        const planDetailIdx = index.split('_')[1];
        console.log('planDetailIdx:::' + planDetailIdx);
        let mediaPlanList = component.get("v.mediaPlanList");
        let planObj = mediaPlanList[planIdx];
        let mediaPlanDetailList = component.get("v.mediaPlanDetailList");
        let detailObj = mediaPlanDetailList.find(obj => obj.Id == planObj.Id).MediaPlanDetail__r[planDetailIdx];
        for(let obj of mediaPlanDetailList){
            if(obj.Id == planObj.Id){
                obj.TaxBillingType__c = event.getSource().get('v.value');
                obj.MediaPlanDetail__r[planDetailIdx].TaxBillingType__c = event.getSource().get('v.value');
                console.log('obj :: ' ,obj);
            }
        }
        mediaPlanDetailList[planIdx].TaxBillingType__c = event.getSource().get('v.value');
        mediaPlanDetailList[planIdx].MediaPlanDetail__r[planDetailIdx].TaxBillingType__c = event.getSource().get('v.value');
        console.log('mediaPlanDetailList :: ' ,mediaPlanDetailList);
        component.set("v.mediaPlanDetailList", mediaPlanDetailList);

    },

    changeLookupRecordId: function(component, event, helper){
    },
    onMediaTypeChange: function(component, event, helper){
        const index = event.getSource().get('v.index');
        let mediaPlanList = component.get("v.mediaPlanList");
        let planObjInPlanList = mediaPlanList[index];
        planObjInPlanList.MediaVendorMapping__c = null;
        planObjInPlanList.MediaVendorMapping__r.Name = null;
        
        planObjInPlanList.MediaSubtype__c = null;
        // planObjInPlanList.MediaSubtype__r.Name = null;

        planObjInPlanList.Media__c = null;
        planObjInPlanList.Media__r.MasterMediaName__c = null;

        planObjInPlanList.MediaType__c = planObjInPlanList.NewMediaType__c;
        if(planObjInPlanList.MediaType__c.toLowerCase().includes('fee')){
            planObjInPlanList.isFeeMediaType = true;
        }else{
            planObjInPlanList.isFeeMediaType = false;
        }

        let mediaPlanDetailList = component.get("v.mediaPlanDetailList");
        let planObjInDetailList = mediaPlanDetailList.find((mediaPlanDetail) => mediaPlanDetail.Id == planObjInPlanList.Id);
        
        if (typeof planObjInDetailList.MediaPlanDetail__r != 'undefined') {
            planObjInDetailList.MediaPlanDetail__r.forEach(planObjInDetail => {
                planObjInDetail.Media_Type__c           = planObjInPlanList.NewMediaType__c;
                planObjInDetail.NewMediaType__c         = planObjInPlanList.NewMediaType__c;
                planObjInDetail.isFeeMediaType          = planObjInPlanList.isFeeMediaType;

                planObjInDetail.Media__c                = null;
                planObjInDetail.MediaVendorMapping__c   = null;
                planObjInDetail.Vendor__c               = null;
                planObjInDetail.Vendor__r.Name          = null;
            });
        }

        component.set("v.mediaPlanList", mediaPlanList);
        component.set("v.mediaPlanDetailList", mediaPlanDetailList);
    },
    onMediaChange: function(component, event, helper){
        const index = event.getSource().get('v.index');
        let mediaPlanList = component.get("v.mediaPlanList");
        let planObjInPlanList = mediaPlanList[index];
        planObjInPlanList.MediaVendorMapping__c = null;
        planObjInPlanList.MediaVendorMapping__r.Name = null;

        planObjInPlanList.Vendor__c = null;

        let mediaPlanDetailList = component.get("v.mediaPlanDetailList");
        let planObjInDetailList = mediaPlanDetailList.find((mediaPlanDetail) => mediaPlanDetail.Id == planObjInPlanList.Id);
        
        if (typeof planObjInDetailList.MediaPlanDetail__r != 'undefined') {
            planObjInDetailList.MediaPlanDetail__r.forEach(planObjInDetail => {
                planObjInDetail.Media__c = planObjInPlanList.Media__c;
                planObjInDetail.MediaVendorMapping__c = null;
                planObjInDetail.Vendor__c = null;
                planObjInDetail.Vendor__r.Name = null;
            });
        }

        component.set("v.mediaPlanList", mediaPlanList);
        component.set("v.mediaPlanDetailList", mediaPlanDetailList);
    },
    onMediaVendorMappingChange: function(component, event, helper){
        const index = event.getSource().get('v.index');
        let mediaPlanList = component.get("v.mediaPlanList");
        let planObjInPlanList = mediaPlanList[index];

        planObjInPlanList.Vendor__c = planObjInPlanList.MediaVendorMapping__r.MediaVendor__c;

        let mediaPlanDetailList = component.get("v.mediaPlanDetailList");
        let planObjInDetailList = mediaPlanDetailList.find((mediaPlanDetail) => mediaPlanDetail.Id == planObjInPlanList.Id);
        
        if (typeof planObjInDetailList.MediaPlanDetail__r != 'undefined') {
            planObjInDetailList.MediaPlanDetail__r.forEach(planObjInDetail => {

                console.log('planObjInPlanList.MediaVendorMapping__r.MediaVendor__c ::: ' + planObjInPlanList.MediaVendorMapping__r.MediaVendor__c);
                
                planObjInDetail.MediaVendorMapping__c   = planObjInPlanList.MediaVendorMapping__c;
                planObjInDetail.Vendor__c               = planObjInPlanList.Vendor__c;
                planObjInDetail.Vendor__r.Name          = planObjInPlanList.MediaVendorMapping__r.Name;
            });
        }

        component.set("v.mediaPlanList", mediaPlanList);
        component.set("v.mediaPlanDetailList", mediaPlanDetailList);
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
                return b.NewMediaType__c.localeCompare(a.NewMediaType__c);
            });
            component.set('v.mediaPlanList',mpList);
        }else{
            component.set('v.sortMediaType', true);
            mpList.sort(function(a, b){
                return a.NewMediaType__c.localeCompare(b.NewMediaType__c);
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

    handleEstimateSort: function(component, event, helper) {
        var sort = component.get('v.sortEstimate');
        var mpList = component.get('v.mediaPlanList');
        if (sort) {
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
        const rowIndex = event.getSource().get('v.index');
        let planObjs = component.get('v.mediaPlanList');
        let planObj = planObjs[rowIndex];
        // component.find('vendorLookup').clearData();
        planObj.MediaVendorMapping__c = null;
        planObj.MediaVendorMapping__r.Name = null;
        component.set('v.mediaPlanList', planObjs);
    },
    // handleMediaTypeLookupClear: function(component, event, helper){
    //     const rowIndex = event.getSource().get('v.index');
    //     let mediaPlanList = component.get('v.mediaPlanList');
    //     let planObjInPlanList = mediaPlanList[rowIndex];
    //     // component.find('vendorLookup').clearData();

    //     planObjInPlanList.MediaVendorMapping__c = null;
    //     planObjInPlanList.MediaVendorMapping__r.Name = null;

    //     planObjInPlanList.Media__c = null;
    //     planObjInPlanList.Media__r.MasterMediaName__c = null;

    //     component.set('v.mediaPlanList', mediaPlanList);
    // },

    confirmPlanDetail: function(component, event, helper){
        component.set('v.isClickedConfirm', true);

        let target = event.getSource().get('v.value');
        helper.spinnerToggle(component);
        helper.confirmRevisedPlanDetail(component, target);
    },
    confirmPlan: function(component, event, helper){
        component.set('v.isClickedConfirm', true);

        let target = event.getSource().get('v.value');
        helper.spinnerToggle(component);
        helper.confirmRevisedPlan(component, target);
    },
    changeStart: function(component, event, helper){
        helper.handleDataClear(component,event,helper);

    },
    handleDataClear: function (component, event, helper) {
        helper.handleDataClear(component,event,helper);
    },

    handleRowOrderChange: function(component, event, helper){
        const rowIndex = event.getSource().get("v.name");
        let mediaPlanList = component.get("v.mediaPlanList");
        let mediaPlanObj = mediaPlanList[rowIndex];
        mediaPlanObj.Row_Order__c = event.getSource().get('v.value');        
        component.set('v.mediaPlanList',mediaPlanList);
    },

    handleMediaSubTypeChange: function(component, event, helper){
        // const rowIndex = event.getSource().get("v.name");
        // console.log('rowIndex ::: ' + rowIndex);
        
        // let mediaPlanList = component.get("v.mediaPlanList");
        // let mediaPlanObj  = mediaPlanList[rowIndex];
        // console.log('mediaPlanObj ::: ' , mediaPlanObj);    

        // mediaPlanObj.MediaSubtype__c = event.getSource().get('v.value'); 
        // console.log('mediaPlanObj.MediaSubtype__c ::: ' , mediaPlanObj.MediaSubtype__c);  

        // let mediaPlanDetailList = component.get("v.mediaPlanDetailList");
        // console.log('mediaPlanDetailList ::: ' , mediaPlanDetailList);    
        // let planObjInDetailList = mediaPlanDetailList.find((mediaPlanInDetailList) => {mediaPlanInDetailList.Id == mediaPlanObj.Id});
        // console.log('planObjInDetailList ::: ' , planObjInDetailList);

        // planObjInDetailList.MediaSubType__c = mediaPlanObj.MediaSubtype__c;

        // component.set('v.mediaPlanList', mediaPlanList);
        // component.set('v.mediaPlanDetailList', mediaPlanDetailList);
    },

    doAdminEdit: function(component, event, helper){
        console.log('doAdminEdit execute');
        console.log('isAdminEditMode ::: '  ,  component.get('v.isAdminEditMode'));
    },

    getPlanForAdminEdit: function(component, event, helper){
        console.log('getPlanForAdminEdit execute');

        let mediaPlanDetailList = component.get("v.mediaPlanDetailList");
        let mediaPlanList       = component.get("v.mediaPlanList");

        // 불일치 여부 플래그
        let hasMismatch = false;

        mediaPlanDetailList.forEach(planObjInDetailList => {
            let mediaPlanInPlanList = mediaPlanList.find((planObjInPlanList) => planObjInPlanList.Id == planObjInDetailList.Id);

            planObjInDetailList.DigitalMediaName__c     = mediaPlanInPlanList.DigitalMediaName__c;
            planObjInDetailList.MediaProduct__c         = mediaPlanInPlanList.MediaProduct__c;
            planObjInDetailList.GrossCost__c            = mediaPlanInPlanList.GrossCost__c;
            planObjInDetailList.CTC__c                  = mediaPlanInPlanList.CTC__c;
            planObjInDetailList.MediaCommission__c      = mediaPlanInPlanList.MediaCommission__c;

            planObjInDetailList.MC__c                   = mediaPlanInPlanList.MC__c;
            planObjInDetailList.MediaNet__c             = mediaPlanInPlanList.MediaNet__c;
            planObjInDetailList.AC__c                   = mediaPlanInPlanList.AC__c;
            planObjInDetailList.AgencyCommission__c     = mediaPlanInPlanList.AgencyCommission__c;
            planObjInDetailList.PartnerAmount__c        = mediaPlanInPlanList.PartnerAmount__c;
            
            planObjInDetailList.Partner__c              = mediaPlanInPlanList.Partner__c;
            planObjInDetailList.PartnerType__c          = mediaPlanInPlanList.PartnerType__c;
            planObjInDetailList.ACType__c               = mediaPlanInPlanList.ACType__c;
            planObjInDetailList.Description__c          = mediaPlanInPlanList.Description__c;
            planObjInDetailList.Quantity__c             = mediaPlanInPlanList.Quantity__c;
            
            planObjInDetailList.DigitalChannel__c       = mediaPlanInPlanList.DigitalChannel__c;
            planObjInDetailList.Position__c             = mediaPlanInPlanList.Position__c;
            planObjInDetailList.MaterialForm__c         = mediaPlanInPlanList.MaterialForm__c;
            planObjInDetailList.Category__c             = mediaPlanInPlanList.Category__c;
            planObjInDetailList.MediaSubtype__c         = mediaPlanInPlanList.MediaSubtype__c;

            planObjInDetailList.InitGrossCost__c        = planObjInDetailList.GrossCost__c;

            console.log('flag1');
            
            // Plan 기준 금액 5개
            const planGrossCost        = Number(mediaPlanInPlanList.GrossCost__c) || 0;
            const planMediaCommission  = Number(mediaPlanInPlanList.MediaCommission__c) || 0;
            const planMediaNet         = Number(mediaPlanInPlanList.MediaNet__c) || 0;
            const planAgencyCommission = Number(mediaPlanInPlanList.AgencyCommission__c) || 0;
            const planPartnerAmount    = Number(mediaPlanInPlanList.PartnerAmount__c) || 0;

            console.log('flag2');

            // Detail 합계(5개)
            let sumGrossCost = 0;
            let sumMediaCommission = 0;
            let sumMediaNet = 0;
            let sumAgencyCommission = 0;
            let sumPartnerAmount = 0;

            console.log('flag3');

            const details = (planObjInDetailList.MediaPlanDetail__r || []);
            if(details.length != 0){
                console.log('details ::: ' + JSON.stringify(details));
                
                details.forEach(function(detail) {
                    console.log('detail ::: ' + JSON.stringify(detail));
                    
                    sumGrossCost        += Number(detail.ActualCost__c)         || 0; 
                    sumMediaCommission  += Number(detail.MediaCommission__c)    || 0;
                    sumMediaNet         += Number(detail.ActualCostNet__c)      || 0; 
                    sumAgencyCommission += Number(detail.AgencyCommission__c)   || 0;
                    sumPartnerAmount    += Number(detail.PartnerAmount__c)      || 0; 
                });

                let errorMessage = 'Plan 금액과 Detail 금액 합계가 일치하지 않는 Media Plan 이 있습니다.'
                + '\r\n Media Plan : ' + mediaPlanInPlanList.Name;

                console.log('planGrossCost ::: ' + planGrossCost);
                console.log('sumGrossCost ::: ' + sumGrossCost);
                console.log('planMediaCommission ::: ' + planMediaCommission);
                console.log('sumMediaCommission ::: ' + sumMediaCommission);
                console.log('planMediaNet ::: ' + planMediaNet);
                console.log('sumMediaNet ::: ' + sumMediaNet);
                console.log('planAgencyCommission ::: ' + planAgencyCommission);
                console.log('sumAgencyCommission ::: ' + sumAgencyCommission);
                console.log('planPartnerAmount ::: ' + planPartnerAmount);
                console.log('sumPartnerAmount ::: ' + sumPartnerAmount);
                
                let showErrorToast = false;
                if (planGrossCost != sumGrossCost){
                    errorMessage += '\r\n Gross Cost: ' + planGrossCost + ' != ' + sumGrossCost;
                    showErrorToast = true;
                }
                else if (planMediaCommission !=  sumMediaCommission){
                    errorMessage += '\r\n Media Commission: ' + planMediaCommission + ' != ' + sumMediaCommission;
                    showErrorToast = true;
                }
                else if (planMediaNet != sumMediaNet){
                    errorMessage += '\r\n Media Net: ' + planMediaNet + ' != ' + sumMediaNet;
                    showErrorToast = true;
                }
                else if (planAgencyCommission != sumAgencyCommission){
                    errorMessage += '\r\n Agency Commission: ' + planAgencyCommission + ' != ' + sumAgencyCommission;
                    showErrorToast = true;
                }
                else if (planPartnerAmount != sumPartnerAmount){
                    errorMessage += '\r\n Partner Amount: ' + planPartnerAmount + ' != ' + sumPartnerAmount;
                    showErrorToast = true;
                }
                
                console.log('hasMismatch ::: ' + hasMismatch);

                // 3) 하나라도 불일치가 있으면 Toast 띄우고 저장 이벤트는 안 보냄
                if (showErrorToast) {
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        duration: '5000',
                        title   : "Error",
                        message : errorMessage,
                        type    : "error",
                    });
                    toastEvent.fire();
                    hasMismatch = true;
                }
            }
            
        });

        if (!hasMismatch) {
            component.set("v.mediaPlanDetailList", mediaPlanDetailList);
    
            // publish event
            const compEvent = component.getEvent("saveAdminEditEvent");
            compEvent.setParams({
                "MediaPlanList": component.get('v.mediaPlanDetailList'),
                "DeletedDetailList": component.get("v.deletedDetailList"),
            });
            compEvent.fire();
        }
    },

    calculatePeriod: function(component, event, helper){
        const index = event.getSource().get('v.name');
        
        let mediaPlanList = component.get("v.mediaPlanList");
        let planObjInPlanList = mediaPlanList[index];

        let mediaPlanDetailList = component.get("v.mediaPlanDetailList");
        let planObjInDetailList = mediaPlanDetailList.find((mediaPlanDetail) => mediaPlanDetail.Id == planObjInPlanList.Id);

        planObjInDetailList.EndDate__c      = planObjInPlanList.EndDate__c;   
        planObjInDetailList.StartDate__c    = planObjInPlanList.StartDate__c;

        let deletedDetailList   = component.get("v.deletedDetailList");
        let orderIdListToCopy   = component.get("v.orderIdListToCopy");

        if (planObjInDetailList.hasDetails 
            && planObjInDetailList.EndDate__c   != null
            && planObjInDetailList.StartDate__c != null
        ) {
            let detailList  = planObjInDetailList.MediaPlanDetail__r || [];

            // Plan Start/End 기준으로 월 범위 계산
            let startArr = planObjInDetailList.StartDate__c.split('-');
            let endArr   = planObjInDetailList.EndDate__c.split('-');

            let startYear  = parseInt(startArr[0], 10);
            let startMonth = parseInt(startArr[1], 10);
            let endYear    = parseInt(endArr[0], 10);
            let endMonth   = parseInt(endArr[1], 10);

            let validMonthMap = {};
            let curYear  = startYear;
            let curMonth = startMonth;

            while (curYear < endYear || (curYear === endYear && curMonth <= endMonth)) {
                let key = curYear * 100 + curMonth;
                validMonthMap[key] = true;

                curMonth++;
                if (curMonth > 12) {
                    curMonth = 1;
                    curYear += 1;
                }
            }

            // 1) Plan 기간 밖(BookingYear/Month 기준)의 Detail 은 삭제 목록에만 추가하고 리스트에서는 제거
            let filteredDetails = [];
            for (let i = 0; i < detailList.length; i++) {
                let d = detailList[i];
                let bookingYear  = parseInt(d.BookingYear__c, 10);
                let bookingMonth = parseInt(d.BookingMonth__c, 10);

                if (isNaN(bookingYear) || isNaN(bookingMonth)) {
                    deletedDetailList.push(d);
                    continue;
                }

                let bookingKey = bookingYear * 100 + bookingMonth;
                if (validMonthMap[bookingKey]) {
                    filteredDetails.push(d);
                } else {
                    deletedDetailList.push(d);
                }
            }

            detailList = filteredDetails;

            // 2) Plan 기간 내 월 중 현재 Detail 이 없는 BookingYear/Month 에 대해서만 새 Detail 추가
            if (detailList.length > 0) {
                let existingMap = {};
                for (let i = 0; i < detailList.length; i++) {
                    let d = detailList[i];
                    let bookingYear  = parseInt(d.BookingYear__c, 10);
                    let bookingMonth = parseInt(d.BookingMonth__c, 10);
                    if (!isNaN(bookingYear) && !isNaN(bookingMonth)) {
                        let key = bookingYear * 100 + bookingMonth;
                        existingMap[key] = true;
                    }
                }

                let baseDetail = detailList[detailList.length - 1];

                curYear  = startYear;
                curMonth = startMonth;
                while (curYear < endYear || (curYear === endYear && curMonth <= endMonth)) {
                    let key = curYear * 100 + curMonth;
                    if (!existingMap[key]) {
                        let newDetail = Object.assign({}, baseDetail);
                        newDetail.Id   = null;
                        newDetail.Name = null;

                        newDetail.PlanCost__c             = 0;
                        newDetail.ActualCost__c           = 0;
                        newDetail.MediaCommission__c      = 0;
                        newDetail.ActualCostNet__c        = 0;
                        newDetail.PlanAgencyCommission__c = 0;
                        newDetail.AgencyCommission__c     = 0;

                        newDetail.Status__c               = 'Ordered to Buyer';

                        newDetail.BookingYear__c  = curYear;
                        newDetail.BookingMonth__c = curMonth;

                        if (newDetail.Order__c != null) {
                            orderIdListToCopy.push(newDetail.Order__c + '-' + newDetail.MediaPlan__c);
                            delete newDetail.Order__r;
                        }
                        newDetail.Order__c = null;

                        if (newDetail.IO__c != null) {
                            delete newDetail.IO__r;
                        }
                        newDetail.IO__c = null;

                        detailList.push(newDetail);
                    }

                    curMonth++;
                    if (curMonth > 12) {
                        curMonth = 1;
                        curYear += 1;
                    }
                }
            }

            planObjInDetailList.MediaPlanDetail__r = detailList;
            helper.distributePlanAmountToDetailsByProration(planObjInPlanList, planObjInDetailList);
        }

        component.set("v.deletedDetailList", deletedDetailList);
        component.set("v.orderIdListToCopy", orderIdListToCopy);

        component.set("v.mediaPlanList", mediaPlanList);
        component.set("v.mediaPlanDetailList", mediaPlanDetailList);
    },


})