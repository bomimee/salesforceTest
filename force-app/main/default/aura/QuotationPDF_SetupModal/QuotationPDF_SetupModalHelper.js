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
                        let proxy = res.getError();
                        let errorMessage = JSON.stringify(proxy[0].message);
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
    checkLVMH: function(component){
        const params = {'estimateId': component.get('v.recordId')};
        this.fetchData(component, 'isLVMHCheck', params)
        .then($A.getCallback(function(response) {
            if (!$A.util.isEmpty(response)) {
                if(response){
                    let options = component.get('v.options');
                    options.push({'label':'LVMH','value':'LVMH'});
                    component.set('v.options', options);
                }
            }
        }))
    },
    setLVMHProductOptions: function(component){
        // LVMHProductOptions
        this.fetchData(component, 'fetchLVMHProductOptions', {})
        .then($A.getCallback(function(response) {
            if (!$A.util.isEmpty(response)) {
                component.set('v.LVMHProductList', response);
                let LVMHProductOptions = component.get('v.LVMHProductOptions');
                for(let product of response) {
                    var item = {"label": product.Name , "value": product.Id};
                    LVMHProductOptions.push(item);
                }
                component.set('v.LVMHProductOptions', LVMHProductOptions);
            }
        }))
    },

})