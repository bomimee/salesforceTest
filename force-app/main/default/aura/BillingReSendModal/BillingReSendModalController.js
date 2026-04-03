/**
 * @description       :
 * @author            : geonsang.park@sobetec.com
 * @group             :
 * @last modified on  : 2024-08-09
 * @last modified by  : chungwoo.lee@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   02-23-2024   geonsang.park@sobetec.com   Initial Version
**/
({
    doInit : function(component, event, helper) {
        console.log('ReSend doInit!!!');
        var billingNumber = component.get("v.samartBillingNumber"),
            Bilateral	  = component.find('Bilateral'),
            targetValue   = component.get("v.targetValue")
        helper.doInit(component, event);
    },
    onClickClose : function(component, event, helper){
        helper.onClickClose(component, event, helper);
    },
    onClickSend : function(component, event, helper) {
        var sendBtn				= component.find('sendBtn'),
            cancelBtn			= component.find('cancelBtn');
        component.set('v.isLoading', true);
        // 더블클릭 방지
        $A.util.addClass(sendBtn, 'hideCls');
        $A.util.addClass(cancelBtn, 'hideCls');
        helper.reSendBilling(component, event, helper);
    },
    handlePassVariablesEvent: function(component, event, helper) {
        // JntModal isOpen Event
        console.log('handlePassVariablesEvent');
        helper.onClickClose(component);
    },
    handleChange: function (cmp, event) {
        // This will contain the string of the "value" attribute of the selected option
        console.log('handleChange');
        var selectedOptionValue = event.getParam("value");
        alert("Option selected with value: '" + selectedOptionValue + "'");
    },

    onClickCancelTax: function (component, event, helper) {
        var billingDetailIDS = component.get('v.billingDetailIDS');
        console.log(billingDetailIDS);
        if (billingDetailIDS.length > 1) {
            // 24.08.09 수정
            // helper.showMessage('Please select 1 item to cancel.');
            helper.showMyToast('warning','Please select 1 item to cancel.');
            return;
        } else if (billingDetailIDS.length == 1) {
            component.set('v.billingDetailIDS', billingDetailIDS);

            if (!$A.util.isEmpty(billingDetailIDS)) {
                var modalBody;
                $A.createComponent( 'c:billingCancelBtn', {
                    'billingDetailIDS' :component.get('v.billingDetailIDS'),
                    'samartBillingNumber' : component.get('v.samartBillingNumber'),
                    'isActive' : 'ReSendModal'
                },
                function(modalComponent, status, errorMessage) {

                    if (status === "SUCCESS") {
                        modalComponent.set('v.isHidden',false);
                        modalBody = modalComponent;
                        component.find('overlayLib').showCustomModal({
                            body: modalBody,
                            showCloseButton: false,
                            // cssClass: "mymodal",
                            closeCallback: function() {
                                // component.find("overlayLib").notifyClose();
                                helper.onClickClose(component, event, helper);
                                // component.set('v.isHidden',true);
                            }
                        }).then(function(overlay){
                            // var compEvent	    		= component.getEvent('compEvent');
                            
                            // compEvent.setParams({
                            //     "message": []
                            // });
                            // compEvent.fire();
                            // helper.onClickClose(component, event, helper);
                        });



                    } else if (status === "INCOMPLETE") {
                        console.log('Server issue or client is offline.');
                    } else if (status === "ERROR") {
                        console.log('error');
                        console.log(errorMessage);
                    }
                }
                );
            }
            console.log(' billingDetailIDS : ' + billingDetailIDS);
        } else {
            // 24.08.09 수정
            // helper.showMessage('Please select a item.');
            helper.showMyToast('warning','Please select a item.');
        }


    },

})