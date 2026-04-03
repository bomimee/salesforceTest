({
    doInit : function(component, event, helper) {
    },
    handleRecordUpdated : function(component, event, helper) {
        const eventParams = event.getParams();
        if(eventParams.changeType === "LOADED") {
            let action;
            action = component.get("c.getMediaPlanByOrderId");
            action.setParams({
                "orderId": component.get("v.targetOrderObj.Id")
            });
            component.set("v.orderCanceled", component.get("v.targetOrderObj").Cancel__c);
            action.setCallback(this, function(res) {
                const state = res.getState();
                if (state == "SUCCESS") {
                    let mediaPlanList = res.getReturnValue();
                    component.set("v.mediaPlanList", mediaPlanList);
                    let orderObj = component.get("v.targetOrderObj");
                    if (orderObj.Status__c == 'Request To Revise' || orderObj.Cancel__c || orderObj.MediaPlanDetail__r.IO__c != null) {
                        component.set("v.IsCreateIODisable", true);
                        component.set('v.IsReviseDisable', true);
                    }
                } else if (state === "ERROR") {
                    $A.log("callback error", res.getError());
                }
            });
            $A.enqueueAction(action);
        } else if(eventParams.changeType === "CHANGED") {
            // record is changed
        } else if(eventParams.changeType === "REMOVED") {
            // record is deleted
        } else if(eventParams.changeType === "ERROR") {
            // there’s an error while loading, saving, or deleting the record
        }
    },
    handleUserRecordUpdated : function(component, event, helper) {
        const eventParams = event.getParams();
        if(eventParams.changeType === "LOADED") {
            const userProfile = component.get('v.CurrentUser').Profile.Name;
            if (userProfile.toLowerCase().includes('planner')){
                component.set("v.IsCreateIODisable", true);
            }
        }
    },
    doCreateIO : function(component, event, helper) {
        if (helper.createIOCheck(component)) {
            // 24.08.09 수정
            // helper.showMessage("You can not create IO.", "error");
            helper.showMessage("You can not create IO.", "warning");
            return;
        }
        if (!window.confirm('Would you like to create IO?')) {
            return;
        }

        helper.spinnerToggle(component);
        helper.execCreateIO(component, helper, 'Create IO');
    },
    onClickRevise: function(component, event, helper) {
        console.log('onClickRevise');
        helper.initialize(component);
    },
})