({
    doRevise: function(component, event, helper) {
        console.log('Revise');
        helper.spinnerToggle(component);
        if (component.get('v.targetObj').Status__c == 'Request To Revise'){
            // 24.08.09 수정
            // helper.showMessage('This Order is Revise status already.', 'error');
            helper.showMessage('This Order is Revise status already.', 'warning');
            return;
        }
        // // 보완 필요
        // if (component.get("v.sObjectName") == "Order__c") {
        //     if (!window.confirm('Would you like to revise the Media Plan Detail?')) {
        //         return;
        //     }    
        // }
        helper.doReviseMediaPlanDetail(component);
    },
    handleRecordUpdated : function(component, event, helper) {
        const eventParams = event.getParams();
        if(eventParams.changeType === "LOADED") {
            if (component.get("v.sObjectName") == "IO__c") {
                component.set("v.targetObj", component.get("v.targetIOObj"));
            }
            
        } else if(eventParams.changeType === "CHANGED") {
            // record is changed
        } else if(eventParams.changeType === "REMOVED") {
            // record is deleted
        } else if(eventParams.changeType === "ERROR") {
            // there’s an error while loading, saving, or deleting the record
        }
    },
    close: function(component, event, helper) {
        let dismissActionPanel = $A.get("e.force:closeQuickAction");
        dismissActionPanel.fire();
    },

})