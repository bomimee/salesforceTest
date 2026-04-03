/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 10-08-2024
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   02-23-2024   geonsang.park@sobetec.com   Initial Version
**/
({
	isHiddenChange : function(component, event, helper) {
        var self 					= this,
            billingDetailIDS		= component.get('v.billingDetailIDS');
        
        component.set('v.isLoading', true);
        console.log('InitWrapper', billingDetailIDS);
        self.apex(component, "billingCancelValidation", {bdIDS : billingDetailIDS, samartBillingNumber : component.get('v.samartBillingNumber')})
        .then(function(result){
            console.log('result' , result);
            if(result.ResWrapper.isSuccess){
                component.set('v.costOPS', result.Options);
                component.set('v.isLoading', false);
            }else{
                self.showMyToast('error', result.ResWrapper.errMsg);
                self.onClickClose(component, event, helper);
            }
        }); 
    },
    cancelBill : function(component, evnet, helper){
      	var self 					= this,
            billingDetailIDS		= component.get('v.billingDetailIDS'),
            costType				= component.get('v.costType'),
            cancelReason			= component.get('v.cancelReason');
        console.log({bdIDS : billingDetailIDS, costType : costType, cancelReason : cancelReason});
        self.apex(component, "cancelBilling", {bdIDS : billingDetailIDS, costType : costType, cancelReason : cancelReason})
        .then(function(result){
            console.log('result' , result);
            if(result.isSuccess) {
                self.showMyToast('success', '취소되었습니다.');
                $A.get('e.force:refreshView').fire();
                // component.find("overlayLib").notifyClose();
                self.onClickClose(component, evnet, helper);
            }else{
                self.showMyToast('error', result.errMsg);
            }
        }).then(function(result){
            component.set('v.isLoading', false);
        });
    },
    getCancelData : function(component, event, helper){
        var self 					= this,
            billingDetailIDS		= component.get('v.billingDetailIDS'),
            costType				= component.get('v.costType');
        
        component.set('v.isLoading', true);
        self.apex(component, "getCancelData", {bdIDS : billingDetailIDS, costType : costType})
        .then(function(result){
            console.log('result' , result);
            component.set('v.previewData', result);
        }).then(function(result){
            component.set('v.isLoading', false);
        });
    },
    onClickClose : function(component, event, helper){
        var currPageNum 	= component.get('v.currPageNum'),
            nextBtn			= component.find('nextBtn'),
            submitBtn		= component.find('submitBtn'),
            PrevBtn			= component.find('PrevBtn'),
            CostOP			= component.find('CostOP'),
            Preview			= component.find('Preview'),
            CancelReason	= component.find('CancelReason');
        let compEvent	    = component.getEvent('compEvent');   
        let emptyList = [];
        if(component.get('v.isActive') == 'BillingDetail'){
            compEvent.setParams({
                "message": emptyList
            });
            compEvent.fire();
        }
        
        $A.util.removeClass(nextBtn, 'hideCls'); 
        $A.util.removeClass(CostOP, 'hideCls'); 
        $A.util.addClass(PrevBtn,'hideCls');
        $A.util.addClass(submitBtn,'hideCls');
        $A.util.addClass(Preview,'hideCls');
        $A.util.addClass(CancelReason, 'hideCls'); 
        component.set("v.costType", '');
        component.set("v.currPageNum", 1);         
        component.set('v.isHidden', true);
        component.set('v.previewData', null);
        component.set('v.cancelReason', '');
        component.set('v.styleClass', '');
        
        component.find("overlayLib").notifyClose();
        
    },
    apex : function(component, apexAction, params){
        return new Promise( $A.getCallback( function( resolve, reject ) {
            var action = component.get("c."+apexAction+"");
            action.setParams( params );
            action.setCallback( this, function(callbackResult) {
                if(callbackResult.getState()=='SUCCESS') {
                    resolve( callbackResult.getReturnValue() );
                }
                if(callbackResult.getState()=='ERROR') {
                    console.log('ERROR', callbackResult.getError() ); 
                    reject( callbackResult.getError() );
                }
            });
            $A.enqueueAction( action );
        }));
    },
        showMyToast : function(type, msg) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            type: type,
            duration: 3000,
            mode: 'dismissible',
            message: msg
        });
        toastEvent.fire();
	},

    fetchData: function (component, method, param) {
        return new Promise($A.getCallback(function (resolve, reject) {
            try {
                let action = component.get('c.' + method);
                if (param != undefined) {
                    action.setParams(param);
                }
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
})