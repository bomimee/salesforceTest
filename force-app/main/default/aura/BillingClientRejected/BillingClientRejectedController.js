/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 2024-08-09
 * @last modified by  : chungwoo.lee@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   04-03-2024   geonsang.park@sobetec.com   Initial Version
**/
({
    init : function(component, event, helper) {
        var action = component.get("c.getBillingAttachement");
        action.setParams({
            "billingId": component.get("v.recordId")
        });
        action.setCallback(this, function(res) {
            var state = res.getState();
            if (state == "SUCCESS") {
                var billingObj = res.getReturnValue();
                component.set('v.billingObj', billingObj);
                if (billingObj.EmailSent__c) {
                    component.set("v.isShow", true);
                } else {
                    component.set("v.isShow", false);
                }
            } else if (state === "ERROR") {
                helper.showMessage(res.getError(), 'error');
                var dismissActionPanel = $A.get("e.force:closeQuickAction");
                dismissActionPanel.fire();
                $A.log("callback error", res.getError());
            }
        });
        $A.enqueueAction(action);
    },

    close : function(component, event, helper){
        var dismissActionPanel = $A.get("e.force:closeQuickAction");
        dismissActionPanel.fire();
    },

    rejected : function(component, event, helper){
        var action = component.get("c.billingClientRejected");
        var billingObj = component.get("v.billingObj");
        if (billingObj.ClientRejectReason__c == '' || billingObj.ClientRejectReason__c == null) {
            // 24.08.09 수정
            // helper.showMessage('Please provide a reason', "error");
            helper.showMessage('Please provide a reason', "warning");
            return;
        }
        action.setParams({
            "billingObj" : billingObj
        });

        action.setCallback(this, function(response) {
            var state = response.getReturnValue();
            if (state === "SUCCESS") {
                helper.showMessage("Success.", "success");
            } else if(state == 'Approved already'){
                helper.showMessage(state, "info");
            } else {
                console.error("Error updating status: " + response.getError());
                helper.showMessage(state, "error");
            }

            var dismissActionPanel = $A.get("e.force:closeQuickAction");
            dismissActionPanel.fire();

            $A.get('e.force:refreshView').fire();
        });

        $A.enqueueAction(action);
    },
})