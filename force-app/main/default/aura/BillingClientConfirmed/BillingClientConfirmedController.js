/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 2024-08-09
 * @last modified by  : chungwoo.lee@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   04-03-2024   geonsang.park@sobetec.com   Initial Version
**/
({
    init : function(component, event, helper) {
        var action = component.get("c.getBillingAttachement");
        action.setParams({
            "billingId": component.get("v.recordId")
        });
        action.setCallback(this, function(res) {
            var state = res.getState();
            if (state == "SUCCESS") {
                var billingObj = res.getReturnValue();
                component.set('v.billingObj', billingObj);
                var attachmentsForBilling = billingObj.Attachments;
                if (attachmentsForBilling != null || attachmentsForBilling != undefined) {
                    component.set("v.attachmentListForBilling", attachmentsForBilling);
                    component.set("v.attachementListClientConfirmBilling", attachmentsForBilling);
                }

                if (billingObj.ContentDocumentLinks != null || billingObj.ContentDocumentLinks != undefined) {
                    let filterlist = billingObj.ContentDocumentLinks.filter(attach => !(attach.ContentDocument.LatestPublishedVersion.PathOnClient).includes('(Invoice).pdf') );
                    component.set('v.clientConfirmedCocument', filterlist);
                }
            } else if (state === "ERROR") {
                helper.showMessage(res.getError(), 'error');
                var dismissActionPanel = $A.get("e.force:closeQuickAction");
                dismissActionPanel.fire();
                $A.log("callback error", res.getError());
            }
        });
        $A.enqueueAction(action);
    },

    close : function(component, event, helper){
        var dismissActionPanel = $A.get("e.force:closeQuickAction");
        dismissActionPanel.fire();
    },

    handleUploadFinished : function(component, event, helper){
        var action = component.get("c.getBillingAttachement");
        action.setParams({
            "billingId": component.get("v.billingObj.Id")
        });
        action.setCallback(this, function(res) {
            var state = res.getState();
            if (state == "SUCCESS") {
                var billingObj = res.getReturnValue();
                component.set("v.billingObj.ContentDocumentLinks", billingObj.ContentDocumentLinks);
                var attachmentsForBilling = billingObj.Attachments;
                    if (attachmentsForBilling != null || attachmentsForBilling != undefined) {
                        component.set("v.attachmentsForBilling", attachmentsForBilling);
                        component.set("v.attachementListClientConfirmBilling", attachmentsForBilling);
                    }

                    if (billingObj.ContentDocumentLinks != null || billingObj.ContentDocumentLinks != undefined) {
                        let filterlist = billingObj.ContentDocumentLinks.filter(attach => !(attach.ContentDocument.LatestPublishedVersion.PathOnClient).includes('(Invoice).pdf') );
                        component.set('v.clientConfirmedCocument', filterlist);
                    }
            } else if (state === "ERROR") {
                helper.showMessage(res, 'error');
                $A.log("callback error", res.getError());
            }
            $A.get('e.force:refreshView').fire();
        });
        $A.enqueueAction(action);
    },

    handleDeleteFile : function(component, event, helper){
        console.log('handleDelete');
        let attachId = event.getSource().get('v.value');
        console.log('attachId');
        console.log(attachId);
        let param = {
            attachId: attachId,
            type: 'delete'
        };
        let btnInfo = {
            cancel: {
                'label': 'Cancel',
                'action': 'closeModal'
            },
            handleAccess: {
                'label': 'Delete',
                'action': 'handleDelete',
                'variant': 'brand'
            }
        };
        console.log('handledelete handleDelete');
        helper.createModal(component, '삭제 하시겠습니까?', param, btnInfo, 'Delete', '', function() {});
    },

    handleAttachDelete : function (component, event, helper) {
        let param = event.getParam('arguments').delParam;
        let documentId = param.attachId;
        helper.fetchData(component, 'deleteContents', {
            content: documentId
        }).then($A.getCallback(function(res) {
            console.log('deleteTarget.res : ', res);
            if (!$A.util.isEmpty(res)) {
                if (res.status === 'SUCCESS') {
                    helper.showMessage("It has been deleted.", 'success');
                    let attacheFiles = component.get('v.billingObj.ContentDocumentLinks');
                    attacheFiles = attacheFiles.filter(file => file.ContentDocumentId !== res.content.Id);
                    let filterlist = attacheFiles.filter(attach => !(attach.ContentDocument.LatestPublishedVersion.PathOnClient).includes('(Invoice).pdf') );
                    component.set('v.clientConfirmedCocument', filterlist);
                    component.actionRefresh();
                } else {
                    helper.showMessage("Delete Failed.", "error");
                }
            }
        })).catch($A.getCallback(function(error) {
            console.error(error);
        }));
    },

    handleConfirm: function(component, event, helper) {
        let params = event.getParams('param');
        console.log('params!!' + params);
        if (!$A.util.isEmpty(params)) {
            let isConfirm = params.isConfirm;
            let param = params.param;
            let actionType = params.actionType;
            let fromGlobalId = params.globalId;
            let actionParam = params.actionParam;
            console.log('actionType : ', actionType);
            console.log('isConfirm : ', isConfirm);
            console.log('param : ', param);
            console.log('fromGlobalId : ', fromGlobalId);

            if (actionType === 'delete' && actionParam === 'attachEstimate') component.deleteAction(param, fromGlobalId);
        }
        $A.get('e.force:refreshView').fire();
    },

    doRefresh: function(component, event, helper) {
        var billingObj = component.get("v.billingObj");
        console.log('billingObj : ' + billingObj.Id);
        var action = component.get("c.getBillingAttachement");
        action.setParams({
            "billingId": component.get("v.recordId")
        });
        action.setCallback(this, function(res) {
            var state = res.getState();
            if (state == "SUCCESS") {
                var billingObj = res.getReturnValue();
                component.set('v.billingObj', billingObj);
                var attachmentsForBilling = billingObj.Attachments;
                    if (attachmentsForBilling != null || attachmentsForBilling != undefined) {
                        component.set("v.attachmentListForBilling", attachmentsForBilling);
                    }
                $A.get('e.force:refreshView').fire();
            } else if (state === "ERROR") {
                helper.showMessage(res.getError(), 'error');
                console.log(res.getError());
                $A.log("callback error", res.getError());
            }
        });
        $A.enqueueAction(action);
    },

    confirmed : function(component, event, helper){
        var billingObj = component.get("v.billingObj");
        let uploadFiles = component.get('v.clientConfirmedCocument');
        if (uploadFiles == null || uploadFiles.length <= 0) {
            // 24.08.09 수정
            // helper.showMessage('You must have one or more files attached.', "error");
            helper.showMessage('You must have one or more files attached.', "warning");
            return;
        } else if (billingObj.ApprovedComment__c == '' || billingObj.ApprovedComment__c == null) {
            // 24.08.09 수정
            // helper.showMessage('Please provide a reason', "error");
            helper.showMessage('Please provide a reason', "warning");
            return;
        } else {
            var action = component.get("c.billingClientConfirmed");
            action.setParams({
                "billingObj" : billingObj
            });
            action.setCallback(this, function(response) {
                var state = response.getReturnValue();
                if (state === "SUCCESS") {
                    helper.showMessage("Success.", "success");
                    let compEvent	    = component.getEvent('compEvent');   
                    let emptyList = [];
                    compEvent.setParams({
                        "message": emptyList
                    });
                    compEvent.fire();
                } else if(state == 'Approved already'){
                    helper.showMessage(state, "info");
                } else {
                    console.error("Error updating status: " + response.getError());
                    helper.showMessage(state, "error");
                }
                var dismissActionPanel = $A.get("e.force:closeQuickAction");
                dismissActionPanel.fire();

                $A.get('e.force:refreshView').fire();
            });
            $A.enqueueAction(action);
        }
    },
})