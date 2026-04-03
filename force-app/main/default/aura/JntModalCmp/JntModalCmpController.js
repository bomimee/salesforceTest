({
    doOpen: function(component, event, helper) {
        component.set("v.isOpen", true);

        // document.body.classList.add('body-no-scroll');
        // document.body.style= `overflow: hidden`;
        
    },
    doClose: function(component, event, helper) {
        component.set("v.isOpen", false);

        // publish event
        const compEvent = component.getEvent("passVariablesEvent");
        compEvent.setParams({
            "whoAmI": component.get("v.whoAmI"),
            "variables": { "isOpen": component.get("v.isOpen") }
        });
        compEvent.fire();

        var compEvent2	    		= component.getEvent('compEvent');   

            compEvent2.setParams({
                "message": []
            });
            compEvent2.fire();
    },
})