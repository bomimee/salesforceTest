({
    apexCall : function( component, event, helper, methodName, params ) {
        var self = this;
        return new Promise($A.getCallback(function(resolve, reject) {
            let action = component.get('c.' + methodName);

            if(typeof action !== 'undefined') {
                action.setParams(params);

                action.setCallback(helper, function(response) {
                    if (response.getState() === 'SUCCESS') {
                        resolve({'c':component, 'h':helper, 'r':response.getReturnValue(), 'state' : response.getState()});
                    } else {
                        let errors = response.getError();
                        console.log(methodName, errors);
						reject(errors);
                    }
                });
                $A.enqueueAction(action);
            }
        }));
    },

    toast: function (type, mmg) {
        let toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            type: type,
            message: mmg
        });
        toastEvent.fire();
    },
    

    closeModal : function(component, actionType) {
        
        var modal = component.find("three");
        var modalBackGround = component.find("theme-popover-mask");
        $A.util.addClass(component.find('three'), "slds-hide");
        $A.util.addClass(component.find("theme-popover-mask"), "slds-hide");
        $A.util.addClass(component.find("theme-popover"), "slds-hide");
        //component.set('v.actionType', actionType);
        var ev = component.getEvent("modalEvent");
        ev.setParams({
            'actionName': actionType
        });
        ev.fire();

        modalBackGround.getElement().removeEventListener("click", function(e) {
            e.stopPropagation();
        });
        
    },


    doApproval : function(component, event, helper) {
        component.set('v.isLoading', true);
        let approvalList = component.get('v.approvalList');
        
        let approvalListStr = [];
        approvalList.forEach(element => {
            approvalListStr.push(element.Email);
        });
        let self = this;
        self.apexCall(component, event, helper, 'groupInsert', {
            'recordId': component.get('v.recordId')
        })
        .then($A.getCallback(function(result) {
            self.apexCall(component, event, helper, 'submitForManagerApproval', {
                'comments' : component.get('v.comments')
                ,'recordId': component.get('v.recordId')
                , 'approvalList' : approvalListStr
            })
            .then($A.getCallback(function(result) {
                self.apexCall(component, event, helper, 'groupMemberInsert', {
                    'recordId': component.get('v.recordId')
                })
                .then($A.getCallback(function(result) {
                    let { r, state } = result;
                    console.log('r : ',  r);
                    console.log('state : ',  state);
                    if(r) {
                        self.toast('SUCCESS', 'Order Request 취소 승인 요청 되었습니다.');
                    }     
                })).catch(function(error) {
                    self.toast('ERROR', error[0].message);
                    console.log('# addError error : ' + error.message);
                    //component.set('v.isLoading', false);
                })
                
            })).catch(function(error) {
                self.toast('ERROR', error[0].message);
                console.log('# addError error : ' + error.message);
                //component.set('v.isLoading', false);
            }).finally(function() {
                self.closeModal(component, 'Approve');
                component.set('v.isLoading', false);
            });;   
            
        })).catch(function(error) {
            self.toast('ERROR', error[0].message);
            console.log('# addError error : ' + error.message);
            component.set('v.isLoading', false);
        })


        
        
    },

    doApprove : function(component, event, helper) {
        component.set('v.isLoading', true);
    },
    doReject : function(component, event, helper) {

    }
})