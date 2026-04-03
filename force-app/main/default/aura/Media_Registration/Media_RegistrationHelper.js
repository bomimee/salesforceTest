/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 10-07-2024
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   03-04-2024   geonsang.park@sobetec.com   Initial Version
**/
({
    fetchData: function (component, method, param) {
        return new Promise($A.getCallback(function (resolve, reject) {
            try {
                let action = component.get('c.' + method);
                if (param != undefined) {
                    action.setParams(param);
                }
                //action.setParams(param);
                action.setCallback(this, function (res) {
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
    
    getLoginUserData: function (component) {
        this.fetchData(component, 'getLoginUserData', null)
            .then($A.getCallback(function (res) {
                console.log(res);
                component.set('v.requestName',res.label);
                component.set('v.requestId',res.value);
                component.set('v.agency',res.type);
            }));
    },
    
    getMediatypeList: function (component) {
        this.fetchData(component, 'fetchMediatypeList', null)
            .then($A.getCallback(function (res) {
                let mediaTypeList = component.get('v.mediaTypeOptions');
                for (let mediaType of res) {
                    mediaTypeList.push({ label: mediaType.Name, value: mediaType.Id })
                }
                component.set("v.mediaTypeOptions", mediaTypeList);
            }));
    },
    
    getCallbackCode : function(component, event, helper){
        console.log(component.get('v.callbackType'));
        console.log('do start');
        if(component.get('v.callbackType') == 'MediaTypeCode'){
            console.log('do start');
            this.fetchData(component, 'getCallbackCode',{recordId:component.get('v.mediaType'),callbackType:'MediaTypeCode'})
            .then($A.getCallback(function(res){
                if(!$A.util.isEmpty(res)){
                    console.log(res);
                    component.set('v.mediaTypeCode',res);
                }
            })).catch($A.getCallback(function(error){
                console.log(error);
            }))
        }else if(component.get('v.callbackType') == 'VendorCode'){
            this.fetchData(component, 'getCallbackCode',{recordId:component.get('v.selectRecordId'),callbackType:'VendorCode'})
            .then($A.getCallback(function(res){
                if(!$A.util.isEmpty(res)){
                    console.log(res);
                    component.set('v.creditorCode',res);
                    helper.getSkipBuying(component, event, helper);
                }
            })).catch($A.getCallback(function(error){
                console.log(error);
            }))
        }else if(component.get('v.callbackType') == 'MediaCode'){
            this.fetchData(component, 'getCallbackCode',{recordId:component.get('v.selectRecordId'),callbackType:'MediaCode'})
            .then($A.getCallback(function(res){
                if(!$A.util.isEmpty(res)){
                    console.log(res);
                    component.set('v.mediaCode',res);
                }
            })).catch($A.getCallback(function(error){
                console.log(error);
            }))
        }
    },

    getSkipBuying : function(component, event, helper){
        helper.fetchData(component, 'getCallbackCode',{recordId:component.get('v.selectRecordId'),callbackType:'VendorSkip'})
            .then($A.getCallback(function(res2){
                console.log(res2);
                if(res2 == 'true'){
                    component.set('v.vendorSkip',true);
                }else{
                    component.set('v.vendorSkip',false);
                }
            })).catch($A.getCallback(function(error){
                console.error(error);
                
            }))
    }
    
})