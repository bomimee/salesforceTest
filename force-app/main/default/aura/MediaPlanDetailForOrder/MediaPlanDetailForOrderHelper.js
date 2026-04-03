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
                        reject(res.getError());
                        var proxy = res.getError();
                        var errorMessage = JSON.stringify(proxy[0].message);
                        let toastEvent = $A.get("e.force:showToast");
                        toastEvent.setParams({
                            "title": 'Error',
                            "message": errorMessage,
                            "type": 'Error'
                        });
                        toastEvent.fire();
                    }
                });
                $A.enqueueAction(action);
            } catch (ex) {
                $A.log("callback error", ex);
                console.error(ex);
            }
        }));
    },
    
    fetchFieldListDisplay: function(component){
        const that = this;
        // Fetch Field List with media
        let mediaName = component.get('v.mediaType'); // if layout name == media type
        this.fetchData(component, 'getMediaTypeWithNotStandardIO', {})
        .then($A.getCallback(function(response) {
            if (!$A.util.isEmpty(response)) {
                const fields = response;
                // ['Cable TV', 'Magazine', 'Newspaper', 'Outdoor', 'Digital', 'Fee', 'All']
                if (!fields.includes(mediaName)){
                    // All
                    if (mediaName.toLowerCase().includes('all')){
                        mediaName = 'All';   
                    }
                    // cableTV
                    if (mediaName.toLowerCase().includes('cable')){
                        mediaName = 'Cable TV';   
                    }
                    // fee
                    else if (mediaName.toLowerCase().includes('fee')){
                        mediaName = 'Fee';   
                    }
                    // digital
                    else if (mediaName.toLowerCase().includes('digi')){
                        mediaName = 'Digital';   
                    }
                    else if (['TV', 'Radio'].includes(mediaName)){
                        mediaName = 'Standard';
                    }
                    else{
                        mediaName = 'Digital';   
                    }
                 }
            }
            return mediaName
        }))
        .then($A.getCallback(function(response) {
            let action = component.get("c.fetchFieldsWithLayout");
            action.setParams({
                sObjName: 'MediaPlan__c', 
                layoutName: response
            });
            action.setCallback(this, function(res) {
                const state = res.getState();
                if (state == "SUCCESS") {
                    let fields = res.getReturnValue();
                    component.set("v.fieldListDisplay", fields);
                } else if (state === "ERROR") {
                    that.showActionErrorMessage(res);
                    $A.log("callback error", res.getError());
                }
            });
            
            $A.enqueueAction(action);
        }));
    }
})