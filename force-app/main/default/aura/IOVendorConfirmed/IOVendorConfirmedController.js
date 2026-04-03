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
    // handleRecordUpdated : function(component, event, helper) {
    //     if (event.getParam("changeType") === "LOADED") {
    //         var ioGenerateId = component.get("v.targetObj.IO_Generate__c");
            
    //         helper.fetchData(component, 'getRelatedIOList', {
    //             "ioGenerateId" : ioGenerateId
    //         }).then($A.getCallback(function(response){
    //             component.set("v.relatedIOList", response);
    //         })).catch($A.getCallback(function(error) {
    //             console.error(error);
    //         }));
            
    //     }
    // },

    close : function(component, event, helper){
        var dismissActionPanel = $A.get("e.force:closeQuickAction");
        dismissActionPanel.fire();

    },


    allConfirmed: function(component, event, helper) {
        var relatedIOList = component.get("v.relatedIOList");
        var action = component.get("c.multiFinish");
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
    // allConfirmed : function(component, event, helper){
    //     var relatedIOList = component.get("v.relatedIOList");
    //     var action = component.get("c.multiFinish");
    //     var recordId = component.get("v.recordId");
        
    //     action.setParams({  
    //         "relatedIOList" : relatedIOList
    //     });

    //     action.setCallback(this, function(response) {
    //         // var state = response.getState();
    //         var state = response.getReturnValue();
    //         console.log(state);

    //         if (state === "SUCCESS") {
    //             console.log("SUCCESS로 들어옴");
    //             helper.showMessage("Success.", "success");
    //             console.log("recordid ::",recordId);

    //             // var navEvt = $A.get("e.force:navigateToSObject");
    //             // navEvt.setParams({
    //             //     "recordId": recordId
    //             // });
    //             // navEvt.fire();

    //         }
    //         else {
    //             console.error("Error updating status: " + response.getError());
    //             console.log("ERROR로 빠짐");
    //             helper.showMessage(state, "error");

    //         }
    //     });

    //     $A.enqueueAction(action);

    //     var dismissActionPanel = $A.get("e.force:closeQuickAction");
    //     dismissActionPanel.fire();
    //     $A.get('e.force:refreshView').fire();
    // }


})