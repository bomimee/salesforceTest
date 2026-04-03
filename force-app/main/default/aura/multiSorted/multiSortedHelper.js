/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 04-11-2024
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   04-11-2024   geonsang.park@sobetec.com   Initial Version
**/
({
    helperMethod : function() {

    },

    onClickCancel: function(component, event, helper) {        
        component.find("overlayLib").notifyClose();
        component.set("v.isOpen", false);        
    },

    addOrderBy : function(component,event,helper){
        try{
            var changeEvent = component.getEvent('orderBy');
            changeEvent.setParams({'strOrderBy': component.get('v.strOrderBy')});        
            if(!$A.util.isEmpty(changeEvent)){
                console.log("changeEvent:", changeEvent);
                console.log("changeEvent:", changeEvent.getParam('strOrderBy'));
                changeEvent.fire();
                console.log("changeEvent is fired");
            }        

        }catch(e){
            console.log('Error : ',e);
        }
    }
})