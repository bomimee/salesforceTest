({
    doInit : function(component, event, helper) {
        component.set('v.isLoaded', false);
        var recordId = component.get("v.recordId");
        var action = component.get('c.getSignature')
		action.setParams({
            'recordId': recordId
		})
        
        action.setCallback(this, function(res){   
            var result = res.getReturnValue();
              component.set('v.isLoaded', true); 
            if(result != '') {
                component.set('v.signatureData', result);              
                component.set('v.hasSign', true); 
            } else {
                 
            }
            
        });
        $A.enqueueAction(action);
    },

    deleteSign: function(component, event, helper) {
        var recordId = component.get("v.recordId");
        var action = component.get("c.deleteSignFile");

        if (!window.confirm("Would you like to delete recent Signature?")) {
            return;
        }

        action.setParams({ 
            'recordId': recordId
        })

        action.setCallback(this, function(res) {
            var state = res.getState();
            console.log("State :: ", state);

            if (state == "SUCCESS") {
                component.set("v.signatureData", "");
                console.log("SUCCESS Zone");
            } else if (state == "ERROR") {
                $A.log("callback error", res.getError());
            }

            $A.get('e.force:refreshView').fire();

        });
        $A.enqueueAction(action);
    }





        
})