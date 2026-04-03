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

    openConfirmIsCheck : function (component, event, helper) {
        let self = this;
        self.apexCall(component, event, helper, 'orderReqestVal', {
            'recordId': component.get('v.recordId')
        })
        .then($A.getCallback(function(result) {
            let { r, state } = result;
            console.log('r : ',  r);
            console.log('state : ',  state);
            if(r) {
                self.toast('Error', 'Billing Request를 시작한 후로는 Order Request를 취소할 수 없습니다.');
            } else {
                self.openConfirm(message, theme, variant);
            }
        })).catch(function(error) {
            self.toast('ERROR', error.message);
            console.log('# addError error : ' + error.message);
        }).finnaly(function() {
            component.set('v.isLoading', false);
        });
    },

    // 컨핌창 호출
    openConfirm: function(message, theme, variant) {
        return new Promise((resolve, reject) => {
            this.LightningConfirm.open({
                message: message,
                theme: theme,
                variant: variant
            })
            .then($A.getCallback(function(result) {
                resolve(result); // Promise를 resolve
            }))
            .catch($A.getCallback(function(error) {
                reject(error); // Promise를 reject
            }));
        });
    },

    // //승인창에서 받은 이벤트 처리 
    // // 스탠다드화면이 아닌 아우라 모달을 호출하는 경우 모달별 Param정보 수신
    // handleCompEvent: function (component, event, helper) {
    //     var action = event.getParam("actionName");
    //     var message = event.getParam("message");
    //     console.log(action + ' action');
    //     console.log(message + ' message');
    // }, 

    //승인창 오픈
    handleApprovalOpen: function (component, event, helper) {
        //component.set("v.isLoading", true);
        $A.createComponent("c:ConfirmModal",
            {
                'approvalType' : component.get('v.approvalType'),
                'title' : component.get('v.title'),
                'recordId' : component.get('v.recordId'),
            },
            function (content, status, errorMessage) {
                if (status === "SUCCESS") {
                    // 기존 모달 제거 후 신규 삽입(중복 방지)
                    component.set("v.confirmFacet", [content]);
                } else if (status === "INCOMPLETE") {
                    console.warn("No response from server or client is offline.");
                } else if (status === "ERROR") {
                    console.error("Error: " + errorMessage);
                }
            });
        //component.set("v.isLoading", false);
    } 
   
    
})