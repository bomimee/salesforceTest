({
    toast : function(cmp, title, message, variant){
        cmp.find('notifLib').showToast({
            "title": title,
            "message": message,
            "variant": variant
        }); 
    },
    showToast : function(component, type, message) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            title : '',
            message: message,
            duration:' 3000',
            key: 'info_alt',
            type: type,
            mode: 'pester'
        });
        toastEvent.fire();
    },
    getPromise : function(action){
		return new Promise($A.getCallback(function(resolve, reject){
			action.setCallback(this, function(response){
				let state = response.getState()

				if(state === 'SUCCESS'){
					resolve(response.getReturnValue())
				}else{
					reject(response.getError())
				}
			})

			$A.enqueueAction(action);
		}))
	},
	fetchData: function(component, helper, method, param) {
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
            } catch (ex) {
                $A.log("callback error", ex);
                console.error(ex);
            }
        }));
    },
})