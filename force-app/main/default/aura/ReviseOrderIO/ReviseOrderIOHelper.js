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
    spinnerToggle: function (component) {
        let spinner = component.find("mySpinner");
        $A.util.toggleClass(spinner, "slds-hide");
    },
    doReviseMediaPlanDetail: function (component) {
        const that = this;

        let target = 'Order';
        const comments = component.get('v.comments') == null ? '' : component.get('v.comments');
        if (component.get("v.sObjectName") == "IO__c") {
            target = 'IO';
           
            const params = {
                "mediaPlanId": component.get('v.targetObj').MediaPlanDetail__r.MediaPlan__c, 
                "estimateId": component.get('v.targetObj').MediaPlanDetail__r.MediaPlan__r.Estimate__c,
                "targetId": component.get("v.targetObj.Id"),
                "target": target,
                "comments" : comments
            };
            this.fetchData(component, 'reviseMediaPlanDetailOrderIO', params)
            .then($A.getCallback(function(response) {
            if (response == 'SUCCESS'){
                that.showMessage("This IO has been successfully requested to revise", "success");

                let dismissActionPanel = $A.get("e.force:closeQuickAction");
                dismissActionPanel.fire();

                $A.get('e.force:refreshView').fire();
            }}))
        } else {
            let orderId = component.get('v.recordId');
            this.fetchData(component, 'getOrderList', {
                "orderId" : orderId
            }).then($A.getCallback((response) => {
                component.set("v.targetObj", response);
                const params = {
                    "mediaPlanId": component.get('v.targetObj')[0].MediaPlanDetail__r.MediaPlan__c,
                    "estimateId": response[0].Estimate__c,
                    "targetId": orderId,
                    "target": target,
                    "comments" : comments
                };

                this.fetchData(component, 'reviseMediaPlanDetailOrderIO', params)
                .then($A.getCallback((response) => {
                    if (response == 'SUCCESS') {
                        that.showMessage("This Order has been successfully requested to revise", "success");

                        let dismissActionPanel = $A.get("e.force:closeQuickAction");
                        dismissActionPanel.fire();

                        $A.get('e.force:refreshView').fire();
                    }
                }));
            })).catch($A.getCallback((error) => {
                console.error(error);
            }));
        }
        // TODO : 2023-09-12 add comments
        //const comments = component.get('v.comments');
        console.log(comments);
    },
})