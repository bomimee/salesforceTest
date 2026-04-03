/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 12-06-2024
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   07-31-2024   geonsang.park@sobetec.com   Initial Version
**/
({
    init : function(component, event, helper) {
        console.log('Cancel Open');
        component.set('v.isOpen',true);
        console.log('Success');
        console.log(component.get('v.recordId'));
    },

    doApproval : function(component, event, helper){
        
        console.log('Reject Start');
        console.log(component.get('v.recordId'));
        helper.spinnerToggle(component);
        
        helper.fetchData(component, 'CancelBilling',{recordId:component.get('v.recordId'),comment:component.get('v.popUpComments')})
        .then($A.getCallback(function(res){
            console.log('res ::: ' , res);
            component.set('v.isOpen',false);
            helper.spinnerToggle(component);
            if(res == 'Success'){
                const toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": "Success",
                    "message": "Continue working with the Billing Cancel Process",
                    "type": "SUCCESS"
                });
                toastEvent.fire();
            }else{
                var errorMsg = res;
                var createMsg = '';
                if(errorMsg.includes('This approval request requires the next approver to be determined by the Finance User field')){
                    createMsg = 'The financial user does not exist or is not active.';
                    const toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": "Warning",
                        "message": createMsg,
                        "type": "Warning"
                    });
                    toastEvent.fire();
                }else{
                    const toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": "Error",
                        "message": res,
                        "type": "error"
                    });
                    toastEvent.fire();
                }
            }
            $A.get("e.force:closeQuickAction").fire();
            $A.get('e.force:refreshView').fire();
        })).catch($A.getCallback(function(error){
            console.log('error ::: ' , error);
            helper.spinnerToggle(component);
        }))
    },

    handleClose : function(component, event, helper){
        component.set('v.isOpen',false);
        $A.get("e.force:closeQuickAction").fire();
    },

})