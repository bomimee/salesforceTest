({
    init : function(component, event, helper) {
        var themePopover = component.find("theme-popover");
        var three = component.find('three');
        var themePopoverMask = component.find("theme-popover-mask");
        $A.util.removeClass(three, 'slds-hide');
        $A.util.removeClass(themePopoverMask, "slds-hide");
        $A.util.removeClass(themePopover, "slds-hide");

        
        console.log('test111');
        console.log(component.get('v.approvalType'),' :: test11');
        console.log(component.get('v.recordId'),' :: recordId');
        helper.apexCall(component, event, helper, 'confirmInit', {
            'approvalType' : component.get('v.approvalType')
            ,'recordId': component.get('v.recordId')
        })
        .then($A.getCallback(function(result) {
            let { r, state } = result;
            component.set('v.approvalList', r);
            component.set('v.comments', '');
        })).catch(function(error) {
            //helper.closeModal(component, );
            console.log(JSON.stringify(error.message), ' :: error.message');
            helper.toast('ERROR', error.message);
            console.log('# addError error : ' + error.message);
        })
        // .finnaly(function() {
        //     component.set('v.isLoading', false);
        // });;
    },

    // hnadleCmpEvent: function (component, event, helper) {
    //     var cmpEvent = component.getEvent("modalEvent");
    //     cmpEvent.setParams({
    //         "actionName" : "Close",
    //         "message" :  'test'
    //     });
    //     cmpEvent.fire();
    //     helper.closeModal(component);
    // },
    doClose: function (component, event, helper) {
        helper.closeModal(component, 'Close');
    },

    doApproval: function (component, event, helper) {
        if(component.get('v.comments') =='') {
            helper.toast('ERROR', '코멘트를 남기세요.');
        } else {
            let approvalList = component.get('v.approvalList');
            if(approvalList.length <= 0){
                self.toast('ERROR', 'Cannot proceed as there is no approver.');
            } else {
                helper.doApproval(component, event, helper);
            }
        }
        
    }

})