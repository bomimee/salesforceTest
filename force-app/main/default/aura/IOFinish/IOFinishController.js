({
    doInit : function(component, event, helper) {
        if (!window.confirm('Is this IO Vendor Confirmed?')) {
            var closeAction = function() {
                var dismissActionPanel = $A.get("e.force:closeQuickAction");
                dismissActionPanel.fire();
            }
            setTimeout(closeAction, 500);
            return;
        }
        const ioId = component.get("v.recordId");
        const params = {"ioId": ioId};
        helper.fetchData(component, 'finish', params)
        .then($A.getCallback(function(response) {
            if (!$A.util.isEmpty(response) && response == 'SUCCESS') {
                console.log(response);

                helper.showMessage("Success.", "success");
                var navEvt = $A.get("e.force:navigateToSObject");
                navEvt.setParams({
                    "recordId": component.get("v.recordId")
                });
                navEvt.fire();
            }else{
                helper.showMessage(response, "error");
            }
            var dismissActionPanel = $A.get("e.force:closeQuickAction");
            dismissActionPanel.fire();
        }));

    }
})