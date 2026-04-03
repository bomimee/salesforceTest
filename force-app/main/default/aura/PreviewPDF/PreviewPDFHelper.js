({
    toast : function(cmp, title, message, variant){
        cmp.find('notifLib').showToast({
            "title": title,
            "message": message,
            "variant": variant
        }); 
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
})