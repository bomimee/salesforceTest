/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 07-08-2024
 * @last modified by  : geonsang.park@sobetec.com 
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   07-08-2024   geonsang.park@sobetec.com   Initial Version
**/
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

    handleClose : function(component, event, helper) {
        $A.get("e.force:closeQuickAction").fire(); 
    },
})