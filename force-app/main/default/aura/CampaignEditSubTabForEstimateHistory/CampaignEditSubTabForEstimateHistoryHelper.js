({
    fetchData: function(component, method, param) {
        return new Promise($A.getCallback(function(resolve, reject) {
            try {
                let action = component.get('c.' + method);
                action.setParams(param);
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
            }
            catch(ex){
                $A.log("callback error", ex);
                console.error(ex);
            }
        }));
    },
    spinnerToggle: function (component) {
        var spinner = component.find("mySpinner");
        $A.util.toggleClass(spinner, "slds-hide");
    },
    showActionErrorMessage: function (res) {
        var message = "error.";
        console.log(res.getError());
        for (var errorObj of res.getError()) {
            if (errorObj.pageErrors) {
                for (var pageErrorObj of errorObj.pageErrors) {
                    message = pageErrorObj.message;
                    break;
                }
            } else {
                message = errorObj.message;
                break;
            }
        }
        this.showMessage(message, "error");
    },
    showMessage: function (message, type) {
        var title = "Success!";
        if (type == "error") {
            title = "Error!";
        }
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": title,
            "message": message,
            "type": type
        });
        toastEvent.fire();
    },
    initialize: function(component){
        const that = this;
        const params = {"estimateId": component.get("v.estimateId")};
        this.fetchData(component, 'getEstimateHistoryInfo', params)
        .then($A.getCallback(function(response) {
            component.set("v.estimateHistoryList", response);
            // component.set("v.mediaPlanList", response.mediaPlans);
            console.log(response);
            component.set("v.isLoaded", true);
            that.spinnerToggle(component);
        }))
    },
})