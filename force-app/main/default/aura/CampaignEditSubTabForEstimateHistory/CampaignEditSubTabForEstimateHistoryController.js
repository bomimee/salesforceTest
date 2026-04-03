({
    init : function(component, event, helper) {
        helper.initialize(component);
        // var action = component.get("c.getEstimateHistoryInfo");
        // action.setParams({
        //     "estimateId": component.get("v.estimateId")
        // });
        // action.setCallback(this, function(res) {
        //     var state = res.getState();
        //     if (state == "SUCCESS") {
        //         console.log(res.getReturnValue());
        //         component.set("v.v.isLoaded", true);
        //         component.set("v.estimateHistoryList", res.getReturnValue());
        //     } else if (state === "ERROR") {
        //         helper.showActionErrorMessage(res);
        //         $A.log("callback error", res.getError());
        //     }
        //     // スピナー
        //     helper.spinnerToggle(component);
        // });
        // $A.enqueueAction(action);
    }
})