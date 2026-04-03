/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 03-04-2024
 * @last modified by  : geonsang.park@sobetec.com 
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   03-04-2024   geonsang.park@sobetec.com   Initial Version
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
    // autoMCAmount : function(mediaPlanObj) {
    //     const grossCost = this.nullToZero(mediaPlanObj.GrossCost__c);
    //     const mc = this.nullToZero(mediaPlanObj.MC__c);
        
    //     if (mc == 0) {
    //         mediaPlanObj.MediaCommission__c = 0;
    //     } else {
    //         mediaPlanObj.MediaCommission__c = Math.round(grossCost * mc / 100);
    //     }
    // },
    // autoMediaNet : function(mediaPlanObj) {
    //     const grossCost = this.nullToZero(mediaPlanObj.GrossCost__c);
    //     const mcAmount = this.nullToZero(mediaPlanObj.MediaCommission__c);
    //     const mc = this.nullToZero(mediaPlanObj.MC__c);

    //     if (mc == 0) {
    //         mediaPlanObj.MediaNet__c = grossCost;
    //     }else{
    //         mediaPlanObj.MediaNet__c = grossCost - mcAmount;
    //     }
    // },
    // autoAC : function(mediaPlanObj) {
    //     const grossCost = this.nullToZero(mediaPlanObj.GrossCost__c);
    //     const mediaNet = this.nullToZero(mediaPlanObj.MediaNet__c);
    //     const acAmount = this.nullToZero(mediaPlanObj.AgencyCommission__c); 

    //     if (mediaPlanObj.ACType__c == 'On Net' && mediaNet != 0) {
    //         mediaPlanObj.AC__c = Math.round(acAmount / mediaNet * 10000000) / 100000;
    //     } else if (mediaPlanObj.ACType__c == 'On Gross' && grossCost != 0) {
    //         mediaPlanObj.AC__c = Math.round(acAmount / grossCost * 10000000) / 100000;
    //     } else {
    //         mediaPlanObj.AC__c = 0;
    //     }
    // },
    // autoACAmount : function(mediaPlanObj) {
    //     const grossCost = this.nullToZero(mediaPlanObj.GrossCost__c);
    //     const mediaNet = this.nullToZero(mediaPlanObj.MediaNet__c);
    //     const ac = this.nullToZero(mediaPlanObj.AC__c);

    //     if (mediaPlanObj.ACType__c == 'On Net') {
    //         mediaPlanObj.AgencyCommission__c = Math.round(mediaNet * ac / 100);
    //     } else {
    //         mediaPlanObj.AgencyCommission__c = Math.round(grossCost * ac / 100);
    //     }
    // },
    autoCTC : function(mediaPlanObj) {
        const grossCost = this.nullToZero(mediaPlanObj.GrossCost__c);
        const acAmount = this.nullToZero(mediaPlanObj.AgencyCommission__c);
        mediaPlanObj.CTC__c = parseInt(grossCost) + parseInt(acAmount);
    },
    // autoGrossCost : function(mediaPlanObj) {
    //     const mediaNet = this.nullToZero(mediaPlanObj.MediaNet__c);
    //     const mc = this.nullToZero(mediaPlanObj.MC__c);
    //     mediaPlanObj.GrossCost__c = parseInt(mediaNet)  / (1 - parseInt(mc)/100);
    // },
    // autoPartnerAmount : function(mediaPlanObj) {
    //      // TODO :
    //      const grossCost = this.nullToZero(mediaPlanObj.GrossCost__c);
    //      const mediaNet = this.nullToZero(mediaPlanObj.MediaNet__c);
    //      const partner = this.nullToZero(mediaPlanObj.Partner__c);
         
    //      if (mediaPlanObj.PartnerType__c == 'On Net' && mediaNet != 0) {
    //         mediaPlanObj.PartnerAmount__c = Math.round(mediaNet * partner / 100);
    //     } else if (mediaPlanObj.PartnerType__c == 'On Gross' && grossCost != 0) {
    //         mediaPlanObj.PartnerAmount__c = Math.round(grossCost * partner / 100);
    //     } else {
    //         mediaPlanObj.PartnerAmount__c = 0;
    //     }
    // },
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
        // 2023-10-03
        const params = {
            sObjName: 'MediaPlan__c', 
            layoutName: 'All'
        };
        that.fetchData(component, 'fetchFieldsWithLayout', params)
        .then($A.getCallback(function(res) {
            if (!$A.util.isEmpty(res)) {
                let fields = res;
                console.log(res);
                component.set("v.fieldListDisplay", fields);
            }
        }));
    },
    dateMonthRange: function (component, startDate, endDate) {
        const start      = startDate.split('-');
        const end        = endDate.split('-');
        const startYear  = parseInt(start[0]);
        const endYear    = parseInt(end[0]);
        let dates      = [];
        
        component.set("v.yearList", [parseInt(startYear).toString(), (parseInt(startYear)+1).toString()]);
      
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
        const planGrossCost = targetMediaPlan.GrossCost__c;
        const planObj = component.get('v.mediaPlanDetailList').filter(detailObj => detailObj.Id == planId)[0];

        // let expectedGrossCost = 0;
        // for(let detail of planObj.MediaPlanDetail__r){
        //     expectedGrossCost += parseInt(detail.ActualCost__c);
        // }
        // if (expectedGrossCost > planGrossCost){
        //     this.showMessage('Media Plan Detail의 Gross Cost의 합은 Media Plan의 Gross Cost보다 클 수 없습니다.', 'error');
        // }
        const detailObj = planObj.MediaPlanDetail__r[planDetailIdx];
        // TODO : media plan detail object confirm flag 남기기
        // TODO : back단에서 plan의 값 자동 계산 &  plan detail 저장 & plan detail status 변경
        const params = {'planDetailObj': detailObj};
        that.fetchData(component, 'reviseSaveMediaPlanDetail', params)
        .then($A.getCallback(function(response) {
            if (!$A.util.isEmpty(response)) {
                console.log(response);
                component.set('v.campaignObj', response);
                $A.get('e.force:refreshView').fire();
                that.spinnerToggle(component);
            }
        }))
    },
    confirmRevisedPlan: function(component, target){
        const that = this;
        const planIdx = target.split('_')[2];

        console.log(planIdx);

        // target media plan
        let planObj = component.get('v.mediaPlanList')[planIdx];
        const params = {'planObj': planObj};
        that.fetchData(component, 'reviseSaveMediaPlan', params)
        .then($A.getCallback(function(response) {
            if (!$A.util.isEmpty(response)) {
                console.log(response);
                component.set('v.campaignObj', response);
                $A.get('e.force:refreshView').fire();
                that.spinnerToggle(component);
            }
        }))
    }
})