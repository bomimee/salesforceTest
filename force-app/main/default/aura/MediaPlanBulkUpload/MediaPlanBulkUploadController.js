/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 06-18-2024
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   05-13-2024   geonsang.park@sobetec.com   Initial Version
**/
({
    doInit : function(component, event, helper) {
        console.log('opent');        
        console.log('??');
        var action = component.get('c.getCampaignData');
        action.setParams({
            "recordId":component.get('v.recordId'),
        });
        action.setCallback(this, function(res){
            let state = res.getState();
            console.log('state ::: ', state);
            if(state == 'SUCCESS'){
                console.log('res ::: ', res.getReturnValue());
                component.set('v.campaignObj',res.getReturnValue());
                component.set('v.isUploadOpen',true);
                
            }else{
                
                let toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": 'Failed',
                    "message": 'CampaignData is null',
                    "type": 'error'
                });
                toastEvent.fire();
                component.find("overlayLib").notifyClose();
            }
        });
        $A.enqueueAction(action);
    },

    modalClose : function(component, event, helper) {       
        component.find("overlayLib").notifyClose();
    },

    onTableImport: function (component, evt, helper) {
        helper.importTableAndThrowEvent(component, evt, helper);
    },

    onClickCreate: function(component, event, helper){
        console.log('create');
           
        let validText = component.get('v.validText');
        console.log('validText :: ' , validText);
        let buttonDisabled = component.get('v.buttonDisabled');
        console.log('buttonDisabled :: ' , buttonDisabled);
        if(validText == '' && buttonDisabled == false){
            console.log('gogo');
            helper.newMediaPlan(component, helper);
        }
    },

    handleRemoveFile: function(component, event, helper){
        component.set('v.file','{}');
        component.set('v.firstFileName','');
        component.set('v.newMediaPlanList',[]);
      },
})