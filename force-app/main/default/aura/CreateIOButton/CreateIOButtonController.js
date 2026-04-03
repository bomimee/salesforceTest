({
    doInit : function(component, event, helper) {
        const recordId = component.get('v.recordId');

        if(recordId){
            helper.fetchData(component, 'getMediaPlanDetailList', {
                "orderId" : recordId
            }).then($A.getCallback(function(response){
                component.set("v.mediaPlanDetailList", response);

            })).catch($A.getCallback(function(error) {
                console.error(error);
            }));
        }

        console.log("init & mediaPlanDetailList :: ");

    },

    close : function(component, event, helper){
        var dismissActionPanel = $A.get("e.force:closeQuickAction");
        dismissActionPanel.fire();

    },

    createIOBtn : function(component, event, helper){
        if (helper.createIOCheck(component)) {
            // 24.08.09 수정
            // helper.showMessage("You can not create IO.", "error");
            helper.showMessage("You can not create IO.", "warning");
            return;
        }

        // helper.spinnerToggle(component); 
        helper.execCreateIO(component, helper); 
    

    },

    
})