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
        var spinner = component.find("mySpinner");
        $A.util.toggleClass(spinner, "slds-hide");
    },
    showMessage: function (message, type) {
        var title = "Success!";
        if (type == "error") {
            title = "Error!";
        }// 24.08.09 수정
         else if(type == "warning") {
            title = "Warning!";
        }
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": title,
            "message": message,
            "type": type
        });
        toastEvent.fire();
    },
    initialize: function(component) {
        const that = this;
        const params = {"orderId": component.get("v.targetOrderObj.Id")};

        this.fetchData(component, 'getMediaPlanByOrderId', params)
        .then($A.getCallback(function(response) {
            if (!$A.util.isEmpty(response)) {
                let mediaPlanList = response;
                component.set("v.mediaPlanList", mediaPlanList);
                that.setReviseBtnDisable(component);

                $A.get('e.force:refreshView').fire();
            }
        }))
    },
    setReviseBtnDisable: function(component) {
        const orderObj = component.get("v.targetOrderObj");
        if(orderObj.Status__c == 'Ordered To Buyer'){
            component.set('v.IsReviseDisable', false);
        }else{
            component.set('v.IsReviseDisable', true);
        }
    },
    createIOCheck: function(component) {
        const params = {"orderId": component.get("v.targetOrderObj").Id};
        this.fetchData(component, 'getMediaPlanDetailWithIO', params)
        .then($A.getCallback(function(response) {
            if(!response.IO__c){
                return false;
            }else{
                return true;
            }
        }));
    },
    execCreateIO: function (component, helper, type) {
        const that = this;
        const params = {"strMediaPlanList": JSON.stringify(component.get('v.mediaPlanList')), 
        "orderId": component.get("v.targetOrderObj.Id"), "ioOwnerId": component.get("v.ioOwnerId")};

        helper.fetchData(component, 'createIO', params)
        .then($A.getCallback(function(response) {
            if (!$A.util.isEmpty(response)) {
                that.showMessage("The IO has been created successfully.", "success");

                component.set("v.IsCreateIODisable", true);
                that.initialize(component);
                that.spinnerToggle(component);
            }
        }))
    },
    // createIOCheck: function (component) {
    //     let action = component.get("c.getMediaPlanInfoAndDetails");
    //     action.setParams({"strMediaPlanList": JSON.stringify(component.get('v.mediaPlanList')), "orderId": component.get("v.targetOrderObj.Id")});
    //     action.setCallback(this, function(res) {
    //         const state = res.getState();
    //         if (state == "SUCCESS") {
    //             let mediaPlanDetailList = res.getReturnValue();
    //             console.log(mediaPlanDetailList);
    //             if (!$A.util.isEmpty(mediaPlanDetailList)) {
    //                 for (let plan of mediaPlanDetailList){
    //                     for(let detail of plan.MediaPlanDetail__r){
    //                         if (!$A.util.isEmpty(detail.IO__c) || detail.Cancel__c){
    //                             // if MediaPlanDetail exists IO, return false
    //                             return false;
    //                         }
    //                     }
    //                 }
    //                 component.set("v.mediaPlanDetailList", mediaPlanDetailList);
    //                 return true;
    //             }
    //         } else if (state === "ERROR") {
    //             $A.log("callback error", res.getError());
    //         }
    //     });
    //     $A.enqueueAction(action);
    // },
    // execCreateIO: function (component, helper, type) {
    //     // const params = {"estimateId": component.get("v.targetEstimateObj.Id")}; 
    //     const params = {"estimateId": component.get("v.targetOrderObj").Estimate__c};
    //     helper.fetchData(component, 'getEstimateInfo', params)
    //     .then($A.getCallback(function(response) {
    //         if (!$A.util.isEmpty(response)) {
    //             let estimateObj = response;
    //             if (estimateObj.Status__c != 'Order' || estimateObj.Campaign__r.Cancel__c) {
    //                 let errorMsg;
    //                 if (estimateObj.Status__c != 'Order') {
    //                     errorMsg = "Estimate status is not order.";
    //                 } else {
    //                     errorMsg = "Campaign has already been canceled.";
    //                 }
    //                 helper.showMessage(errorMsg, "error");
    //             } else {
    //                 const params = {"strMediaPlanList": JSON.stringify(component.get('v.mediaPlanList')), 
    //                 "orderId": component.get("v.targetOrderObj.Id"), "ioOwnerId": component.get("v.ioOwnerId")};

    //                 helper.fetchData(component, 'createIO', params)
    //                 .then($A.getCallback(function(response) {
    //                     if (!$A.util.isEmpty(response)) {
    //                         let ioObj = response;
    //                         if ($A.util.isEmpty(ioObj.Id)) {
    //                             helper.showMessage(ioObj.Vendor_Billing_No__c, "error");
    //                         } else {
    //                             let mediaPlanDetailList = component.get("v.mediaPlanDetailList");
    //                             mediaPlanDetailList[0].IO__c = ioObj.Id;
    //                             mediaPlanDetailList[0].IO__r = ioObj;
    //                             component.set("v.mediaPlanDetailList", mediaPlanDetailList);

    //                             // TODO : get mediaPlanList & mediaPlanDetailList
    //                             let action = component.get("c.getMediaPlanByOrderId");
    //                             action.setParams({
    //                                 "orderId": component.get("v.targetOrderObj.Id")
    //                             });
    //                             action.setCallback(this, function(res) {
    //                                 const state = res.getState();
    //                                 console.log('state ' + state);
    //                                 if (state == "SUCCESS") {
    //                                     let mediaPlanList = res.getReturnValue();
    //                                     component.set("v.mediaPlanList", mediaPlanList);
    //                                 } else if (state === "ERROR") {
    //                                     $A.log("callback error", res.getError());
    //                                 }
    //                             });
    //                             $A.enqueueAction(action);

    //                             helper.showMessage("The IO has been created successfully.", "success");
    //                         }
    //                     }
    //                 }))
    //             }
    //             helper.spinnerToggle(component);
    //         }
    //     }))
    // },
    
})