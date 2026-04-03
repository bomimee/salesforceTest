/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 03-20-2024
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   03-20-2024   geonsang.park@sobetec.com   Initial Version
**/
({
    doOpenOrClose : function(component, event, helper) {
        var id = component.get("v.id");
        if (component.get("v.isOpen")) {
            console.log('???');
            var themePopover = component.find("theme-popover");
            var three = component.find('three');
            var themePopoverMask = component.find("theme-popover-mask");
            $A.util.removeClass(three, 'slds-hide');
            $A.util.removeClass(themePopoverMask, "slds-hide");
            $A.util.removeClass(themePopover, "slds-hide");
        } else {
            $A.util.addClass(component.find('three'), "slds-hide");
            $A.util.addClass(component.find("theme-popover-mask"), "slds-hide");
            $A.util.addClass(component.find("theme-popover"), "slds-hide");
        }
    },
    doClose : function(component, event, helper) {
        component.set("v.isOpen", false);
        var closeEvent = component.getEvent('closeEvent');
        if (!$A.util.isEmpty(closeEvent)) {
            closeEvent.fire();
        }
    }
})