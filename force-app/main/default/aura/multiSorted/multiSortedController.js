/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 04-11-2024
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   04-09-2024   geonsang.park@sobetec.com   Initial Version
**/
({
    doInit : function(component, event, helper) {        
        component.set("v.isOpen", true);
    },

    onClickCancel: function(component, event, helper) {        
        component.find("overlayLib").notifyClose();
        component.set("v.isOpen", false);        
    },

    onClickSort : function(component, event, helper){
        let sortList = component.get('v.sortList');
        console.log('sortList.length ::: ',sortList.length);
        let strOrderBy = '';
        let index = 0;
        let test = component.find('column');
        let test2 = component.find('sort');
        
        if(test.length != undefined && test2.length != undefined){
            for(let i = 0; i < sortList.length; i++){
                if(test[i].get('v.value') != 'None' && test2[i].get('v.value') != 'None'){
                    strOrderBy += test[i].get('v.value') + ' ' + test2[i].get('v.value') + ' , ';
                }
            }
        }
        console.log('strOrderBy::: ', strOrderBy);
        component.set('v.strOrderBy', strOrderBy);
        
        helper.addOrderBy(component, event, helper);
        
        helper.onClickCancel(component, event, helper);
    },
})