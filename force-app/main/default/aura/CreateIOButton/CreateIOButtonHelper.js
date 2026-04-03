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

    showMessage: function (message, type) {
        var title = "Success!";
        if (type == "error") {
            title = "Error!";
        }// 24.08.09 수정 
        else if(type == "warning") {
            title = "Warning!";
        }
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": title,
            "message": message,
            "type": type
        });
        toastEvent.fire();
    },
    
    createIOCheck: function(component) {
        const params = {"orderId": component.get("v.recordId")};
        this.fetchData(component, 'getMediaPlanDetailWithIO', params)
        .then($A.getCallback(function(response) {
            if(!response.IO__c){
                console.log("IO exist");
                return false;
            }else{
                console.log("no IO");
                return true;
            }
        }));
    },

    execCreateIO: function (component, helper) {
        const that = this;
        const params = {"strMediaPlanList": JSON.stringify(component.get('v.mediaPlanDetailList')), 
        "orderId": component.get("v.recordId")};

        helper.fetchData(component, 'createIO', params)
        .then($A.getCallback(function(response) {
            if (!$A.util.isEmpty(response)) {
                that.showMessage("The IO has been created successfully.", "success");

                console.log("execCreateIO 완료")

                // that.initialize(component);
                that.spinnerToggle(component);
                
                var dismissActionPanel = $A.get("e.force:closeQuickAction");
            	dismissActionPanel.fire();
            }
            $A.get('e.force:refreshView').fire();
        }))
    },



})