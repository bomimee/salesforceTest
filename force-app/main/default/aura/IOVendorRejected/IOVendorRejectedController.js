({
    init : function(component, event, helper) {

    },

    handleRecordUpdated : function(component, event, helper) {
        if (event.getParam("changeType") === "LOADED") {
            var ioGenerateId = component.get("v.targetObj.IO_Generate__c");
            

            helper.fetchData(component, 'getRelatedIOList', {
                "ioGenerateId" : ioGenerateId
            }).then($A.getCallback(function(response){
                component.set("v.relatedIOList", response);
            })).catch($A.getCallback(function(error) {
                console.error(error);
            }));

            
        }
    },

    close : function(component, event, helper){
        var dismissActionPanel = $A.get("e.force:closeQuickAction");
        dismissActionPanel.fire();

    },

    allRejected: function(component, event, helper) {
        var relatedIOList = component.get("v.relatedIOList");
        var action = component.get("c.multiRejected");
        var recordId = component.get("v.recordId");
    
        action.setParams({
            "relatedIOList": relatedIOList
        });
    
        action.setCallback(this, function(response) {
            var state = response.getReturnValue();
    
            if (state === "SUCCESS") {
                helper.showMessage("Success.", "success");
                console.log("recordid ::", recordId);
    
            } else {
                console.error("Error updating status: " + response.getError());
                helper.showMessage(state, "error");
            }
    
            var dismissActionPanel = $A.get("e.force:closeQuickAction");
            dismissActionPanel.fire();
    
            $A.get('e.force:refreshView').fire();
        });
    
        $A.enqueueAction(action);
    }




})