/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 12-02-2024
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   10-22-2024   geonsang.park@sobetec.com   Initial Version
**/
({
    fetchData: function(component, method, param) {
        return new Promise($A.getCallback(function(resolve, reject) {
            try {
                let action = component.get('c.' + method);
                if(param != undefined)  {
                    action.setParams(param);
                }
                action.setCallback(this, function(res) {
                    let state = res.getState();
                    if (state === 'SUCCESS') {
                        resolve(res.getReturnValue());
                    } else if (state === 'ERROR') {
                        var proxy = res.getError();
                        var errorMessage = JSON.stringify(proxy[0].message);
                        let toastEvent = $A.get("e.force:showToast");
                        toastEvent.setParams({
                            "title": 'Error',
                            "message": errorMessage,
                            "type": 'Error'
                        });
                        toastEvent.fire();
                        reject(res.getError());
                    }
                });
                $A.enqueueAction(action);
            } catch (ex) {
                $A.log("callback error", ex);
                console.error(ex);
            }
        }));
    },

    spinnerToggle: function (component) {
        let spinner = component.find("mySpinner");
        $A.util.toggleClass(spinner, "slds-hide");
    },
})