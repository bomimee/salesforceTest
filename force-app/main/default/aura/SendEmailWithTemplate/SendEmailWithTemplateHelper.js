/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 08-12-2025
 * @last modified by  : JangJunHee
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   12-09-2024   geonsang.park@sobetec.com   Initial Version
**/
({
    fetchData: function(component, helper, method, param) {
        return new Promise($A.getCallback(function(resolve, reject) {
            try {
                console.log('fetchData.param : ' + JSON.stringify(param));
                console.log('fetchData.method : ' + method);

                let action = component.get('c.' + method);
                action.setParams(param);
                action.setCallback(this, function(res) {

                    let state = res.getState();
                    console.log(state);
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
                console.log('---------end fetch');
            } catch (ex) {
                console.log('------------------------', ex);
            }

        }));
    },

    fileSizeTranslate : function(filesize) {
		/* 
			file size Byte 를 KB or MB 로 변환
		*/
		let tmp = {}
		let tmpsize = filesize
		let unit
		
		if( tmpsize >= 1024){
			unit = 'KB'
			tmpsize = tmpsize / 1024

			if(tmpsize >= 1024){
				unit = 'MB'
				tmpsize = tmpsize / 1024
			}
		}

		tmp.fileSize = tmpsize
		tmp.unit = unit

		return {'size': tmpsize.toFixed(2), 'unit':unit}

	},

    createModal: function(component, modalComent, param, buttonInfo, header, cssClass, callbackFunction) {
        $A.createComponents([
            ['c:FileUploadConfirmModal', {
                coments: modalComent,
                param: param,
                fromComponentId: component.getGlobalId(),
                actionParam : 'emailModal'
            }],
            ['c:ModalFooter', {}]
        ], function(components, status, error) {
            if (status === "SUCCESS") {
                let modalBody = components[0];
                let modalFooter = components[1];
                modalFooter.createButton(modalBody, buttonInfo);

                component.find('overlayLib').showCustomModal({
                    header: header,
                    body: modalBody,
                    footer: modalFooter,
                    showCloseButton: true,
                    cssClass: cssClass,
                    closeCallback: callbackFunction
                });
            }
        });
    },

    showToast : function(component, title, message, type) {
        component.find('notifLib').showToast({
            "title": title,
            "message": message,
            "variant": type
        });
    },

    showActionErrorMessage: function (res) {
        let message = "error.";
        console.log(res.getError());
        for (let errorObj of res.getError()) {
            if (errorObj.pageErrors) {
                for (let pageErrorObj of errorObj.pageErrors) {
                    message = pageErrorObj.message;
                    break;
                }
            } else {
                message = errorObj.message;
                break;
            }
        }
        this.showMessage(message, "error");
    },
    showMessage: function (message, type) {
        let title = "Success!";
        if (type == "error") {
            title = "Error!";
        }
        if(type == 'warning'){
            title = 'warning';
        }
        let toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": title,
            "message": message,
            "type": type
        });
        toastEvent.fire();
    },

    /**
     * Submit 로직 (이메일 발송). handleSubmit과 SIS 체크 통과 후 동일 플로우 호출용.
     */
    doSubmit: function (component, event, helper) {
        var innerHTML = '';
        var el = document.querySelector('#request-template');
        if (el) {
            innerHTML = el.innerHTML;
        }

        var clientEmail = component.get('v.clinetEmail');
        if ($A.util.isEmpty(clientEmail)) {
            helper.showToast(component, 'Information', "Please enter the received address.", 'info');
            return;
        }

        component.set('v.isLoading', false);

        if (component.get('v.isResend')) {
            helper.fetchData(component, helper, 'unlockRecords', {
                "recordId": component.get("v.recordId"),
                "targetObj": component.get('v.targetObj')
            }).then($A.getCallback(function (res) {
                if (res === "SUCCESS") {
                    var methodName = (component.get('v.targetObj') === 'IO') ? 'updateIOEmailHistory' : 'updateEmailHistory';
                    helper.fetchData(component, helper, methodName, {
                        "recordId": component.get("v.recordId"),
                        "targetObj": component.get('v.targetObj')
                    }).then($A.getCallback(function (res2) {
                        if (res2 === 'SUCCESS') {
                            helper.sendEmail(component, helper, innerHTML);
                        } else {
                            helper.showToast(component, 'Error', "Please Contact Admin.", 'Error');
                        }
                    })).catch($A.getCallback(function (error) {
                        console.error(error);
                    }));
                } else {
                    helper.showToast(component, 'Error', res, 'Error'); 
                    helper.showActionErrorMessage(res);
                    $A.log("callback error", res.getError());
                }
            })).catch($A.getCallback(function (error) {
                console.error(error);
            }));
        } else {
            helper.sendEmail(component, helper, innerHTML);
        }
    },

    sendEmail : function (component, helper, innerHTML){

        // 見積を取得
        var action = component.get("c.sendEmailForApproval");
        action.setParams({
            "recordId": component.get("v.recordId"),
            "clientEmail" : component.get('v.clinetEmail'),
            "ccEmail" : component.get('v.ccEmail'),
            "tempName" : component.get('v.tempName'),
            "htmlBody" : innerHTML,
            "targetObj" : component.get('v.targetObj'),
            "pageName" : component.get('v.pageName'),
            "pSubject" : component.get('v.inputSubject')
        });
        // component.set('v.isLoading', false);
        action.setCallback(this, function(res) {
            var state = res.getState();
            console.log('state : ' + state);
            if (state == "SUCCESS") {
               
                var returnValue = res.getReturnValue();
                console.log('returnValue : ' + returnValue);
                if(returnValue == 'S') {
                    component.set('v.isLoading', false);
                    helper.showToast(component, 'Success', "send email successfully", 'success'); 
                    component.set('v.isOpen', false);
                    console.log('returnValue  3: ' + returnValue);
                    //if(component.get('v.targetObj') == 'IO') {
                        var parentCmp = component.get('v.parent');
                        parentCmp.refreshFromChild();
                    //}                    
                   
                } else {
                    component.set('v.isLoading', false);
                    if(returnValue == 'INVALID_EMAIL_ADDRESS') {
                        // 24.08.09 수정
                        // helper.showToast(component, 'Error', "The e-mail address format is incorrect.", 'Error');
                        helper.showToast(component, 'Warning', "The e-mail address format is incorrect.", 'Warning');  
                    } else {
                        helper.showToast(component, 'Error', "Fail Sending Email. Please Contact Administrator ", 'Error'); 
                    }
                    component.set('v.isOpen', false);
                    console.log('returnValue 2: ' + returnValue);
                   // helper.showActionErrorMessage(res);
                    
                }
            } else if (state === "ERROR") {
                component.set('v.isLoading', false);
                helper.showToast(component, 'Error', "Fail Sending Email. Please Contact Administrator ", 'Error'); 
                helper.showActionErrorMessage(res);
                $A.log("callback error", res.getError());
            }
            // スピナー
            // helper.spinnerToggle(component);
            //파일 2번 생성 되는 것 때문에
            //component.destroy();
        });
        $A.enqueueAction(action);
    }

})