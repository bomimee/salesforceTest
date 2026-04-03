/**
 * @description       :
 * @author            : geonsang.park@sobetec.com
 * @group             :
 * @last modified on  : 02-27-2026
 * @last modified by  : JangJunHee
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   02-19-2024   geonsang.park@sobetec.com   Initial Version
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
    spinnerToggle: function (component) {
        let spinner = component.find("mySpinner");
        $A.util.toggleClass(spinner, "slds-hide");
    },
    showMessage: function (message, type) {
        let title = "Success!";
        let durationTaost = 5000;
        if (type == "error") {
            title = "Error!";
            durationTaost = 10000;
        }else if(type=='info'){
            title = "Info!";
            durationTaost = 10000;
        }
        // 24.08.08 수정(추가)
        else if(type == "warning") {
            title = "Warning!";
            durationTaost = 10000;
        }

        let toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": title,
            "message": message,
            "type": type,
            "duration":durationTaost
        });
        toastEvent.fire();
    },
    nullToZero : function(changeObj) {
        if (changeObj == null || changeObj == undefined || changeObj == "") {
            changeObj = 0;
        }
        return changeObj;
    },
    autoMCAmount: function(mediaPlanObj) {
        const grossCost = this.nullToZero(mediaPlanObj.GrossCost__c);
        const mcAmount = this.nullToZero(mediaPlanObj.MediaCommission__c);
        const mc = this.nullToZero(mediaPlanObj.MC__c);

        // if (mc == 0) {
        //     mediaPlanObj.MediaCommission__c = 0;
        // } else {
        //     const commission = grossCost * mc / 100;
        //     mediaPlanObj.MediaCommission__c = parseFloat(commission.toFixed(13));
        // }
        if(mc != 0){
            const commission = grossCost * mc /100;
            mediaPlanObj.MediaCommission__c = Math.round(parseFloat(commission.toFixed(13)));
        }else{
            mediaPlanObj.MediaCommission__c = Math.round(mcAmount);
        }
    },
    autoMediaNet : function(mediaPlanObj) {
        const grossCost = this.nullToZero(mediaPlanObj.GrossCost__c);
        const mcAmount = this.nullToZero(mediaPlanObj.MediaCommission__c);
        const mc = this.nullToZero(mediaPlanObj.MC__c);

        // if (mc == 0) {
            mediaPlanObj.MediaNet__c = Math.round(grossCost - mcAmount);
        // }else{
            // mediaPlanObj.MediaNet__c = Math.round(grossCost - mcAmount);
        // }
    },
    autoAC : function(mediaPlanObj) {
        const grossCost = this.nullToZero(mediaPlanObj.GrossCost__c);
        const mediaNet = this.nullToZero(mediaPlanObj.MediaNet__c);
        const acAmount = this.nullToZero(mediaPlanObj.AgencyCommission__c);

        if (mediaPlanObj.ACType__c == 'On Net' && mediaNet != 0) {
            mediaPlanObj.AC__c = Math.round(acAmount / mediaNet * 10000000) / 100000;
        } else if (mediaPlanObj.ACType__c == 'On Gross' && grossCost != 0) {
            mediaPlanObj.AC__c = Math.round(acAmount / grossCost * 10000000) / 100000;
        } else {
            mediaPlanObj.AC__c = 0;
        }
    },
    autoACAmount : function(mediaPlanObj) {
        const grossCost = this.nullToZero(mediaPlanObj.GrossCost__c);
        const mediaNet = this.nullToZero(mediaPlanObj.MediaNet__c);
        const ac = this.nullToZero(mediaPlanObj.AC__c);

        if(ac != 0){
            if (mediaPlanObj.ACType__c == 'On Net') {
                mediaPlanObj.AgencyCommission__c = Math.round(mediaNet * ac / 100);
            } else {
                mediaPlanObj.AgencyCommission__c = Math.round(grossCost * ac / 100);
            }
        }
    },
    // autoCTC : function(mediaPlanObj) {
    //     const grossCost = this.nullToZero(mediaPlanObj.GrossCost__c);
    //     const acAmount = this.nullToZero(mediaPlanObj.AgencyCommission__c);
    //     mediaPlanObj.CTC__c = parseInt(grossCost) + parseInt(acAmount);
    // },
    autoCTC : function(mediaPlanObj) {
        const grossCost = this.nullToZero(mediaPlanObj.GrossCost__c);
        const acAmount = this.nullToZero(mediaPlanObj.AgencyCommission__c);
        // const mediaCommRefundable = this.nullToZero(mediaPlanObj.MediaCommRefundable__c);
        const mediaCommRefundable = this.nullToZero(mediaPlanObj.Media_Comm_Refundable__c);
        
        mediaPlanObj.CTC__c = parseInt(grossCost) + parseInt(acAmount) + parseInt(mediaCommRefundable);
    },
    autoGrossCost : function(mediaPlanObj) {
        const mediaNet = this.nullToZero(mediaPlanObj.MediaNet__c);
        const mc = this.nullToZero(mediaPlanObj.MC__c);
        mediaPlanObj.GrossCost__c = Math.round(parseInt(mediaNet)  / (1 - mc/100));
    },
    autoPartnerAmount : function(mediaPlanObj) {
         const grossCost = this.nullToZero(mediaPlanObj.GrossCost__c);
         const mediaNet = this.nullToZero(mediaPlanObj.MediaNet__c);
         const partner = this.nullToZero(mediaPlanObj.Partner__c);

         if (mediaPlanObj.PartnerType__c == 'On Net' && mediaNet != 0) {
            mediaPlanObj.PartnerAmount__c = Math.round(mediaNet * partner / 100);
        } else if (mediaPlanObj.PartnerType__c == 'On Gross' && grossCost != 0) {
            mediaPlanObj.PartnerAmount__c = Math.round(grossCost * partner / 100);
        } else {
            mediaPlanObj.PartnerAmount__c = 0;
        }
    },
    // dateMonthRange: function (startDate, endDate) {
    //     const start      = startDate.split('-');
    //     const end        = endDate.split('-');
    //     const startYear  = parseInt(start[0]);
    //     const endYear    = parseInt(end[0]);
    //     let dates      = [];

    //     for (let i = startYear; i <= endYear; i++) {
    //         let endMonth = i != endYear ? 11 : parseInt(end[1])-1;
    //         let startMon = i === startYear ? parseInt(start[1])-1 : 0;
    //         for(let j = startMon; j <= endMonth; j = j > 12 ? j % 12 || 11 : j+1) {
    //             let month = j+1;
    //             let displayMonth = month < 10 ? '0' + month : month;
    //             dates.push(displayMonth);
    //         }
    //     }
    //     return dates;
    // },
    fetchFieldListDisplay: function(component){
        const that = this;
        // Fetch Field List with media
        let mediaName = component.get('v.mediaType'); // if layout name == media type
        that.fetchData(component, 'getMediaTypeWithNotStandardIO', {})
        .then($A.getCallback(function(response) {
            if (!$A.util.isEmpty(response)) {
                const fields = response;
                // ['Cable TV', 'Magazine', 'Newspaper', 'Outdoor', 'Digital', 'Fee', 'All']
                if (!fields.includes(mediaName)){
                    // All
                    if (mediaName.toLowerCase().includes('all')){
                        mediaName = 'All';
                    }
                    // cableTV
                    if (mediaName.toLowerCase().includes('cable')){
                        mediaName = 'Cable TV';
                    }
                    // fee
                    else if (mediaName.toLowerCase().includes('fee')){
                        mediaName = 'Fee';
                    }
                    // digital
                    else if (mediaName.toLowerCase().includes('digi')){
                        mediaName = 'Digital';
                    }
                    else if (['TV', 'Radio'].includes(mediaName)){
                        mediaName = 'Standard';
                    }
                    else if (mediaName.toLowerCase().includes('groupm') || mediaName.toLowerCase().includes('program') || mediaName.toLowerCase().includes('goat')){
                        mediaName = 'Standard';
                    }
                    else{
                        mediaName = 'Digital';
                    }
                 }
            }
            return mediaName
        }))
        .then($A.getCallback(function(response) {
            // 2023-10-03
            const params = {
                sObjName: 'MediaPlan__c',
                layoutName: response
            };
            that.fetchData(component, 'fetchFieldsWithLayout', params)
            .then($A.getCallback(function(res) {
                if (!$A.util.isEmpty(res)) {
                    let fields = res;                    
                    
                    component.set("v.fieldListDisplay", fields);
                }
            }));

            // let action = component.get("c.fetchFieldsWithLayout");
            // action.setParams({
            //     sObjName: 'MediaPlan__c',
            //     layoutName: response
            // });
            // action.setCallback(this, function(res) {
            //     const state = res.getState();
            //     console.log(state);
            //     if (state == "SUCCESS") {
            //         let fields = res.getReturnValue();
            //         component.set("v.fieldListDisplay", fields);
            //     } else if (state === "ERROR") {
            //         that.showActionErrorMessage(res);
            //         $A.log("callback error", res.getError());
            //     }
            // });
            // $A.enqueueAction(action);
        }));
    },
    dateMonthRange: function (component, startDate, endDate) {
        const start      = startDate.split('-');
        const end        = endDate.split('-');
        const startYear  = parseInt(start[0]);
        const endYear    = parseInt(end[0]);
        let dates      = [];

        // 2024-01-19
        component.set("v.yearList", [(parseInt(startYear)-1).toString(), parseInt(startYear).toString(), (parseInt(startYear)+1).toString()]);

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
    passPlanDetailList: function (component){
        // publish event
        const compEvent = component.getEvent("changePlanDetailListEvent");
        compEvent.setParams({
            "variables": component.get("v.mediaPlanDetailList")
        });
        compEvent.fire();
    },
    confirmRevisedPlanDetail: function(component, target){
        const that = this;
        const planDetailId = target.split('_')[1];
        const planIdx = target.split('_')[2];
        const planDetailIdx = target.split('_')[3];

        // target media plan
        let targetMediaPlan = component.get('v.mediaPlanList')[planIdx];
        const planId = targetMediaPlan.Id;
        const initPlanGrossCost = targetMediaPlan.InitGrossCost__c;
        const planGrossCost = targetMediaPlan.GrossCost__c;
        const planObj = component.get('v.mediaPlanDetailList').filter(detailObj => detailObj.Id == planId)[0];
        const ACType = planObj.ACType__c;
        const AC = planObj.AC__c;
        const MC = planObj.MC__c;

        let expectedGrossCost = 0;
        for(let detail of planObj.MediaPlanDetail__r){
            expectedGrossCost += parseInt(detail.ActualCost__c);

            // detail.ActualCostNet__c = Math.round(detail.ActualCost__c * (1-(MC / 100)));
            // detail.MediaCommission__c = Math.round(detail.ActualCost__c * MC / 100);
            // if (ACType == 'On Net') {
            //     detail.AgencyCommission__c = Math.round(detail.ActualCostNet__c * (AC / 100));
            // } else {
            //     detail.AgencyCommission__c = Math.round(detail.ActualCost__c * (AC / 100));
            // }
        }
        if (expectedGrossCost > planGrossCost){
            this.showMessage('Sum of Media Plan Detail Actual Cost cannot be greater than initial Media Plan Gross Cost.', 'error');
            component.set('v.isClickedConfirm', false);
            return;
        }
        const detailObj = planObj.MediaPlanDetail__r[planDetailIdx];
        // TODO : media plan detail object confirm flag 남기기
        // TODO : back단에서 plan의 값 자동 계산 &  plan detail 저장 & plan detail status 변경
        const params = {'planDetailObj': detailObj};
        that.fetchData(component, 'reviseSaveMediaPlanDetail', params)
        .then($A.getCallback(function(response) {
            if (!$A.util.isEmpty(response)) {
                component.set('v.campaignObj', response);
                $A.get('e.force:refreshView').fire();
                that.spinnerToggle(component);
            }
        }))
    },
    confirmRevisedPlan: function(component, target){
        const that = this;
        const planIdx = target.split('_')[2];
        // target media plan
        let planObj = component.get('v.mediaPlanList')[planIdx];
        if (planObj.GrossCost__c + planObj.AgencyCommission__c > planObj.InitGrossCost__c){
            this.showMessage("The Media Plan [" + planObj.Name + "] - (Media plan Gross Cost + Agency Commission) cannot be greater than initial Media Plan Gross Cost.", "error");
            component.set('v.isClickedConfirm', false);
            return;
        }

        const params = {'planObj': planObj};
        that.fetchData(component, 'reviseSaveMediaPlan', params)
        .then($A.getCallback(function(response) {
            if (!$A.util.isEmpty(response)) {
                component.set('v.campaignObj', response);
                $A.get('e.force:refreshView').fire();
                that.spinnerToggle(component);
            }
        }))
    },
    autoPlanDetailMCAmount : function(planObj, planDetailObj) {
        // TODO : 2023-11-16
        const actualCost = this.nullToZero(planDetailObj.ActualCost__c);
        const mc = this.nullToZero(planObj.MC__c);

        if (mc == 0) {
            planDetailObj.MediaCommission__c = 0;
        } else {
            planDetailObj.MediaCommission__c = Math.round(actualCost * mc / 100);
        }
    },
    autoPlanDetailActualCostNet : function(planObj, planDetailObj) {
        // TODO : 2023-11-16
        const mc = this.nullToZero(planObj.MC__c);
        planDetailObj.ActualCostNet__c = Math.round(planDetailObj.ActualCost__c * (1- mc/100));
    },
    // TODO : 2023-11-16
    autoPlanDetailACAmount : function(planObj, planDetailObj) {
        const actualCost = this.nullToZero(planDetailObj.ActualCost__c);
        const actualCostNet = this.nullToZero(planDetailObj.ActualCostNet__c);
        const ac = this.nullToZero(planObj.AC__c);

        if (ac > 0){
            if (planObj.ACType__c == 'On Net') {
                planDetailObj.AgencyCommission__c = Math.round(actualCostNet * ac / 100);
            } else {
                planDetailObj.AgencyCommission__c = Math.round(actualCost * ac / 100);
            }
        }
    },
    handleDataClear : function(component, event, helper){
        let allCheck = component.find('allCheck');
        if (!allCheck){
            return;
        }
        allCheck.set('v.value', false);

        let mediaPlanList = component.get("v.mediaPlanList");
        if ($A.util.isEmpty(mediaPlanList) || mediaPlanList == '[]') {
            // 2024-01-08
            if (mediaPlanList == '[]') {
                component.set("v.mediaPlanList", []);
            }
            return;
        }

        for (let plan of mediaPlanList) {
            plan.IsChecked__c = false;
        }
        component.set("v.mediaPlanList", mediaPlanList);
    },
    // TODO : plan detail 수정 후 CTC 변경되는지 확인
    calculateSumOfAllAmountForPlan:function(component, planObj){
        console.log('calculateSumOfAllAmountForPlan execute');
    
        let originMediaPlanDetailList = component.get("v.mediaPlanDetailList");
        let mediaPlanDetailList = originMediaPlanDetailList.find(obj => obj.Id == planObj.Id).MediaPlanDetail__r;
        
        console.log('planObj ::: ' + JSON.stringify(planObj));
        console.log('originMediaPlanDetailList ::: ' + JSON.stringify(originMediaPlanDetailList));
        console.log('mediaPlanDetailList ::: ' + JSON.stringify(mediaPlanDetailList));
        console.log('flag 1');
        
        // Gross Cost
        let detailActualCostSum             = 0;
        // MC Amount
        let detailMediaCommissionSum        = 0;
        // AC Amount
        let detailAgencyCommissionSum       = 0;
        // ??
        let detailActualCostNetSum          = 0;

        for (let detail of mediaPlanDetailList) {
            console.log('detail.ActualCost__c ::: ' + detail.ActualCost__c);
            console.log('detail.MediaCommission__c ::: ' + detail.MediaCommission__c);
            console.log('detail.AgencyCommission__c ::: ' + detail.AgencyCommission__c);
            
            detailActualCostSum         += Number(detail.ActualCost__c);
            detailMediaCommissionSum    += Number(detail.MediaCommission__c);
            detailAgencyCommissionSum   += Number(detail.AgencyCommission__c);
            detailActualCostNetSum      += Number(detail.ActualCostNet__c);
        }

        console.log('detailActualCostSum ::: ' + detailActualCostSum);
        console.log('detailMediaCommissionSum ::: ' + detailMediaCommissionSum);
        console.log('detailAgencyCommissionSum ::: ' + detailAgencyCommissionSum);

        planObj.GrossCost__c        = detailActualCostSum;
        planObj.MediaCommission__c  = detailMediaCommissionSum;
        planObj.AgencyCommission__c = detailAgencyCommissionSum;
        planObj.MediaNet__c         = Math.round(detailActualCostSum - detailMediaCommissionSum);
        console.log('planObj.MediaNet__c ::: ' + planObj.MediaNet__c);
        
        planObj.CTC__c              = detailActualCostSum + detailMediaCommissionSum + detailAgencyCommissionSum;
        console.log('planObj.CTC__c ::: ' + planObj.CTC__c);

    },
    dateMonthRange2: function (startDate, endDate) {
        const start = startDate.split('-');
        const end = endDate.split('-');
        const startYear = parseInt(start[0]);
        const endYear = parseInt(end[0]);
        let dates = [];
        for (let i = startYear; i <= endYear; i++) {
            let endMonth = i !== endYear ? 11 : parseInt(end[1]) - 1;
            let startMon = i === startYear ? parseInt(start[1]) - 1 : 0;
            for (let j = startMon; j <= endMonth; j = j > 12 ? j % 12 || 11 : j + 1) {
                let month = j + 1;
                let displayMonth = month < 10 ? '0' + month : '' + month;
                dates.push(displayMonth);
            }
        }
        return dates;
    },
    getDaysInMonth: function (year, month) {
        return new Date(parseInt(year), parseInt(month), 0).getDate();
    },
    getDaysBetweenTwoDates: function (startDate, endDate) {
        const startDateArr = startDate.split('-');
        const endDateArr = endDate.split('-');
        const oneDay = 1000 * 60 * 60 * 24;
        let date1 = new Date(startDateArr[1] + '/' + startDateArr[2] + '/' + startDateArr[0]);
        let date2 = new Date(endDateArr[1] + '/' + endDateArr[2] + '/' + endDateArr[0]);
        const diffInTime = date2.getTime() - date1.getTime();
        let diffInDays = Math.abs(diffInTime / oneDay) + 1;
        return Math.floor(diffInDays);
    },
    distributePlanAmountToDetailsByProration: function (mediaPlanObj, planObjInDetailList) {
        
        
        
        if (!$A.util.isEmpty(planObjInDetailList) && planObjInDetailList.MediaPlanDetail__r && planObjInDetailList.MediaPlanDetail__r.length === 0) {
            return;
        }
        const startDate = mediaPlanObj.StartDate__c;
        const endDate = mediaPlanObj.EndDate__c;
        if (!startDate || !endDate) return;
        
        const grossCost = this.nullToZero(mediaPlanObj.GrossCost__c);
        const mediaCommRefundable = this.nullToZero(mediaPlanObj.Media_Comm_Refundable__c);
        const agencyCommission = this.nullToZero(mediaPlanObj.AgencyCommission__c);
        const mediaCommission = this.nullToZero(mediaPlanObj.MediaCommission__c);
        
        const startDateArr = startDate.split('-');
        const endDateArr = endDate.split('-');
        const diffInDays = this.getDaysBetweenTwoDates(startDate, endDate);
        if (diffInDays <= 0) return;
        
        const oneDayAmount = Math.round(grossCost / diffInDays);
        const oneDayRefundable = Math.round(mediaCommRefundable / diffInDays);
        const oneDayACAmount = Math.round(agencyCommission / diffInDays);
        const oneDayMCAmount = Math.round(mediaCommission / diffInDays);
        
        const betweenMonths = this.dateMonthRange2(startDate, endDate);
        const detailList = planObjInDetailList.MediaPlanDetail__r;
        // Detail 개수와 betweenMonths 개수가 다르면 동작 보장 어려움 (Order 생성 시 월별로 만들어진 경우 동일하다고 가정)
        console.log('detailList ::: ' , detailList);
        console.log('detailList.length ::: ' + detailList.length);
        console.log('betweenMonths ::: ' , betweenMonths);
        console.log('betweenMonths.length ::: ' + betweenMonths.length);
        
        if (detailList.length !== betweenMonths.length) return;
        
        let sumPlanCost = 0;
        let sumRefundable = 0;
        let sumACs = 0;
        let sumMCs = 0;
        
        for (let step = 0; step < betweenMonths.length; step++) {
            let tempPlanCost = 0, tempRefundable = 0, tempACAmount = 0, tempMCAmount = 0;
            
            if (betweenMonths[step] === startDateArr[1]) {
                const daysInMonth = this.getDaysInMonth(startDateArr[0], startDateArr[1]);
                const days = daysInMonth - parseInt(startDateArr[2], 10) + 1;
                tempPlanCost = Math.round(days * oneDayAmount);
                tempRefundable = Math.round(days * oneDayRefundable);
                tempACAmount = Math.round(days * oneDayACAmount);
                tempMCAmount = Math.round(days * oneDayMCAmount);
            } else if (betweenMonths[step] === endDateArr[1]) {
                const days = parseInt(endDateArr[2], 10);
                tempPlanCost = Math.round(days * oneDayAmount);
                tempRefundable = Math.round(days * oneDayRefundable);
                tempACAmount = Math.round(days * oneDayACAmount);
                tempMCAmount = Math.round(days * oneDayMCAmount);
            } else {
                const yearForMonth = parseInt(startDateArr[0], 10) + (parseInt(betweenMonths[step], 10) < parseInt(startDateArr[1], 10) ? 1 : 0);
                const daysInMonth = this.getDaysInMonth(yearForMonth, betweenMonths[step]);
                tempPlanCost = Math.round(daysInMonth * oneDayAmount);
                tempRefundable = Math.round(daysInMonth * oneDayRefundable);
                tempACAmount = Math.round(daysInMonth * oneDayACAmount);
                tempMCAmount = Math.round(daysInMonth * oneDayMCAmount);
            }
            
            const isLastStep = step === betweenMonths.length - 1;
            const detail = detailList[step];
            
            detail.PlanCost__c = isLastStep ? (grossCost - sumPlanCost) : tempPlanCost;
            detail.Media_Comm_Refundable__c = isLastStep ? (mediaCommRefundable - sumRefundable) : tempRefundable;
            detail.Prorated_Cost__c = detail.PlanCost__c;
            detail.ActualCost__c = detail.PlanCost__c;
            
            detail.AgencyCommission__c = isLastStep ? (agencyCommission - sumACs) : tempACAmount;
            detail.PlanAgencyCommission__c = detail.AgencyCommission__c;
            detail.MediaCommission__c = isLastStep ? (mediaCommission - sumMCs) : tempMCAmount;
            detail.Prorated_AC_Cost__c = detail.AgencyCommission__c;
            
            detail.ActualCostNet__c = Math.round(detail.ActualCost__c) - detail.MediaCommission__c;
            console.log('detail.ActualCostNet__c ::: ' + detail.ActualCostNet__c);
            console.log('Math.round(detail.ActualCost__c) ::: ' + Math.round(detail.ActualCost__c));
            console.log('detail.MediaCommission__c ::: ' + detail.MediaCommission__c);
            
            
            sumPlanCost += (isLastStep ? detail.PlanCost__c : tempPlanCost);
            sumRefundable += (isLastStep ? detail.Media_Comm_Refundable__c : tempRefundable);
            if (!isLastStep) sumMCs += detail.MediaCommission__c;
            sumACs += detail.AgencyCommission__c;
            
        }
    },
    
})