/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 07-24-2025
 * @last modified by  : JangJunHee
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   02-15-2024   geonsang.park@sobetec.com   Initial Version
**/
({

    dataLoading : function(component, event, helper) {
        component.set('v.isLoading', false);
        component.set('v.inputSubject', '');
        component.set('v.inputData', '');
        component.set('v.ccEmail', '');
        component.set('v.clinetEmail', '');
        let pdfType = component.get('v.defaultOption');
        console.log('pdfType :: ',pdfType);        
        
        helper.fetchData(component, helper,'savePreviewPDF', {recordId : component.get('v.recordId')
                                                                ,pageName : component.get('v.pageName')
                                                                ,targetObj : component.get('v.targetObj')
                                                                ,pdfType : pdfType}) 
        .then($A.getCallback((res) => {
            

            return helper.fetchData(component, helper,'getFileList', {recordId : component.get('v.recordId')
                                                                     ,targetObj : component.get('v.targetObj')
                                                                    , isInit : true})
        })).then($A.getCallback((res) => {
            let fileList = res.fileList;
            let clientEmail = res.toEmail;
            console.log(fileList);
            console.log(clientEmail);
            if(fileList){
                for(let i in fileList){
                    let file = fileList[i]	
                    file.unitData = helper.fileSizeTranslate(file.size)
                }
                component.set('v.isLoading', true);
                component.set('v.isMain', true);
                component.set('v.fileList', fileList);
                component.set('v.clinetEmail', clientEmail);
            }
            return helper.fetchData(component, helper,'getTemplate', {recordId : component.get('v.recordId')
                                                                     ,tempName : component.get('v.tempName')})
        })).then($A.getCallback((res) => {
           
            console.log(res.temp);
            var setData = component.get('v.setData'); 
            setData = res.temp.HtmlValue;
            component.set('v.setData', setData); 
            component.set('v.tempInfo', res.temp);
            document.querySelector('#request-template').innerHTML = res.temp.HtmlValue;
            // var spinner = component.find("mySpinner");
            // $A.util.toggleClass(spinner, "slds-hide");
            // var spinnerDivModal = component.find("spinnerDivModal");
            // $A.util.addClass(spinnerDivModal, 'offSpinner');

        })).catch($A.getCallback((error) => {
            console.error(error);
            helper.showToast(component, 'Information', "There was a problem opening the template. please try again.", 'info'); 
            $A.get("e.force:closeQuickAction").fire();

        }));
         
    },

    doInit : function(component, event, helper) {
        console.log('doInit : ');
        // component.set('v.isOpenPopup', true);
        component.set('v.isLoading', true);
        let recordId = component.get('v.recordId');       
        
        var device = $A.get("$Browser.formFactor");
        if(device == "DESKTOP"){
            component.set('v.isMobile',false);
            let recordId = component.get('v.recordId');

            helper.fetchData(component, helper, 'chkRecordTypeBilling', {recordId : component.get('v.recordId')})
            .then($A.getCallback((res) => {
                if(res == 'Fee') {
                    component.set('v.pageName', 'FeeBilling_PDF');
                } else {
                    component.set('v.pageName', 'Billing_PDF');
                }
                console.log('pageName : ' + res);
                component.set('v.recordTypeName', res);
                component.set('v.isOpenPopup', true);
            }))
            
            // helper.fetchData(component, helper,'chkRecordTypeBilling', {recordId : component.get('v.recordId')})
            // .then($A.getCallback((res) => { 
            //     if(res == 'Fee') {
            //         component.set('v.pageName', 'FeeBilling_PDF');
            //     } else {
            //         component.set('v.pageName', 'Billing_PDF');
            //     }
            //     console.log('pageName : ' + res);
            //     return helper.fetchData(component, helper,'chkSendEmail', {recordId : component.get('v.recordId')});
            // })).then($A.getCallback((res) => {
            //     console.log('result : ' + res);
            //     if(res == 'FAIL') {
            //         component.set('v.isLoading', true);
            //         component.set('v.isChk', true);
            //         //helper.showToast(component, 'Info', "It has already been sent.", "Info"); 
            //     } else {
            //         component.actionDataLoading();
                   
            //     }
            // })).catch($A.getCallback((error) => {
            //     console.error(error);
            // }));
        }
    },

    handleSendTemplate : function(component, event, helper) {
        component.set('v.isChk', false);
        component.actionDataLoading();

        // helper.fetchData(component, helper, 'unlockRecords', { recordId : component.get('v.recordId'), "targetObj" : 'Billing' }) 
        // .then($A.getCallback((res) => {
        //     if (res == "SUCCESS") {    
		// 		helper.fetchData(component, helper, 'updateEmailHistory', { recordId : component.get('v.recordId') })   
        //       	.then($A.getCallback((res) => {
        //             if(res == 'SUCCESS') {
                        
        //             } else {               
        //                 helper.showToast(component, 'Error', "Please Contact Admin.", 'Error'); 
        //                 $A.get("e.force:closeQuickAction").fire();
        //             }
        //         })).catch($A.getCallback((error) => {
        //     		console.error(error);
        // 		}));  
        // 	} else {
        //          helper.showToast(component, 'Error', "Please Contact Admin.", 'Error');
		//     }
		// })).catch($A.getCallback((error) => {
        //     console.error(error);
        // }));          
         	/*helper.fetchData(component, helper, 'updateEmailHistory', { recordId : component.get('v.recordId') }) 
         })).then($A.getCallback((res) => {
            if(res == 'SUCCESS') {
                component.set('v.isChk', false);
                component.actionDataLoading();
            } else {               
                helper.showToast(component, 'Error', "Please Contact Admin.", 'Error'); 
                $A.get("e.force:closeQuickAction").fire();
            }*/
        
    },

    handleChange : function(component, event, helper){
        var changeValue = event.getParam('value');
        console.log('changeValue :: ' , changeValue);
        component.set('v.defaultOption',changeValue);
    },

    handleContext : function(component, event, helper) {
        let value = event.getSource().get('v.value');
        value = value.replace(/\n/gi, '<br/>');
        // console.log(value);
        // console.log(document.querySelector('#request-template #input-description').innerHTML);
        document.querySelector('#request-template #input-description').innerHTML = value;

        // let temp = document.querySelector('#request-template').innerHTML;
        // component.set('v.setData', temp);
    },

    handleUploadFinished  : function(component, event, helper) {
        component.set('v.fileLoading', true);
       
        var uploadedFileList = event.getParam('files');
        var uploadedFile = [];        
        if(uploadedFileList.length > 0 ){
            for(var i of uploadedFileList){
                uploadedFile.push(i.documentId);
            }
        }
        helper.fetchData(component, helper,'updateFileFields', {docId : uploadedFile
                                                           ,selectedIds : component.get('v.recordId')
                                                           ,targetObj : component.get('v.targetObj')
                                                           
        }).then($A.getCallback((res) => {

         return helper.fetchData(component, helper,'getFileList', {recordId : component.get('v.recordId')
                                                           ,targetObj : component.get('v.targetObj')
                                                           , isInit : false})
        })).then($A.getCallback((res) => {
            let fileList = res.fileList
            console.log(fileList);
            if(fileList){
                for(let i in fileList){
                    let file = fileList[i]	
                    file.unitData = helper.fileSizeTranslate(file.size)
                }
                
                component.set('v.fileList', fileList)
                component.set('v.fileLoading', false);
            }
           
        })).catch($A.getCallback((error) => {
            console.error(error);
            component.set('v.fileLoading', false);

        }));

    },
    
    handleDelete : function(component, event, helper) {
       console.log('handleDelete');
        let documentId = event.getSource().get('v.value');
        let param = {
            documentId: documentId,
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
        console.log('handleDelete');
        helper.createModal(component, '삭제 하시겠습니까?', param, btnInfo, 'Delete', '', function() {});
    },

    
    handleConfirm: function(component, event, helper) {
        component.set('v.fileLoading', true);
        console.log('handleConfirm!!');
        let params = event.getParams('param');
        console.log('params!!' + params);
        if (!$A.util.isEmpty(params)) {
            let isConfirm = params.isConfirm;
            let param = params.param;
            let actionType = params.actionType;
            let fromGlobalId = params.globalId;
            console.log('actionType : ', actionType);
            console.log('isConfirm : ', isConfirm);
            console.log('param : ', param);
            console.log('fromGlobalId : ', fromGlobalId);
           
            if (actionType === 'delete') component.deleteAction(param, fromGlobalId);
        }
    },

    
    deleteTarget: function(component, event, helper) {
  
        let param = event.getParam('arguments').delParam;
        console.log('param : ', param);
        let fromGlobalId = event.getParam('arguments').globalId;
        console.log('fromGlobalId : ', fromGlobalId);
        let documentId = param.documentId;
        console.log(documentId);
   
        if (fromGlobalId === component.getGlobalId()) {
            helper.fetchData(component, helper, 'deleteContents', {
                content: documentId
            }).then($A.getCallback(function(res) {
                console.log('deleteTarget.res : ', res);
                if (!$A.util.isEmpty(res)) {
                    if (res.status === 'SUCCESS') {
                        helper.showToast(component, 'Success', "It has been deleted.", "success"); 
                    }
                }

                return helper.fetchData(component, helper, 'getFileList', {recordId : component.get('v.recordId')
                                                                            ,targetObj : component.get('v.targetObj')
                                                                            , isInit : false});
            })).then($A.getCallback(function(res) {
                let fileList = res.fileList
                console.log(fileList);
				if(fileList){
					for(let i in fileList){
						let file = fileList[i]	
						file.unitData = helper.fileSizeTranslate(file.size)
					}
                    component.set('v.isLoading', true);
					component.set('v.fileList', fileList);
				}
                component.set('v.fileLoading', false);
            })).catch($A.getCallback(function(error) {
                console.error(error);
                component.set('v.fileLoading', false);
            }));
        } else {
            console.log('component id differ');
        }
        
    },

    handleOpenUp : function(component, event) {
        var isAddClass = component.find("isFoldDiv");
        $A.util.toggleClass(isAddClass, "fold");  
        
        // var iconCmp = component.find('utilityUpDown');
        // var iconName = iconCmp.get("v.iconName");

        // Toggle between "utility:up" and "utility:down"
        // if (iconName === "utility:up") {
        //     iconCmp.set("v.iconName", "utility:down");
        // } else {
        //     iconCmp.set("v.iconName", "utility:up");
        // }
    },
    
    // toggleIcon : function(component, event) {
    //     var iconCmp = component.find('utilityUpDown');
    //     var iconName = iconCmp.get("v.iconName");

    //     // Toggle between "utility:up" and "utility:down"
    //     if (iconName === "utility:up") {
    //         iconCmp.set("v.iconName", "utility:down");
    //     } else {
    //         iconCmp.set("v.iconName", "utility:up");
    //     }

    // },

    handleCancel : function(component, event, helper) {
        $A.get("e.force:closeQuickAction").fire();
        
    },

    handleOpen : function(component, event, helper) {
        console.log('handleOpen');
        var isOpen = component.get('v.isOpen');
        if(isOpen) {
            var a = component.get('c.doInit');
            $A.enqueueAction(a);
        }
       
    },

    fileDetail : function(component, event, helper) {
        
        var target = event.target;
        var rowIndex = target.getAttribute("data-index");
    
        console.log(rowIndex);

        let fileList = component.get('v.fileList');
        let contentDocId = fileList[rowIndex].contentDocumentId; 
        $A.get('e.lightning:openFiles').fire({
		    recordIds: [contentDocId]
		});
    },

    spinnerToggle: function (component) {
        
    },

    handleSubmit : function (component, event, helper) {
   
        var clientEmail = component.get('v.clinetEmail');
        console.log('clientEmail : ' + clientEmail);
        if ($A.util.isEmpty(clientEmail)) {
            helper.showToast(component, 'Information', "Please enter the received address.", 'info'); 
            return;
        }
        component.set('v.isLoading', false);
        
        let temp = document.querySelector('#request-template').innerHTML;

        if(component.get('v.isResend')) {
            helper.fetchData(component, helper, 'unlockRecords', { recordId : component.get('v.recordId'), "targetObj" : 'Billing' }) 
            .then($A.getCallback((res1) => {
                if (res1 == "SUCCESS") {    
                    helper.fetchData(component, helper, 'updateEmailHistory', { recordId : component.get('v.recordId') })   
                    .then($A.getCallback((res2) => {
                        if(res2 == 'SUCCESS') {
                            console.log(component.get('v.defaultOption'));
                            
                            // 見積を取得
                            var action = component.get("c.sendEmailForApproval");
                            action.setParams({
                                "recordId": component.get("v.recordId"),
                                "clientEmail" : component.get('v.clinetEmail'),
                                "ccEmail" : component.get('v.ccEmail'),
                                "tempName" : component.get('v.tempName'),
                                "htmlBody" : temp,
                                "targetObj" : component.get('v.targetObj'),
                                "pageName" : component.get('v.pageName'),
                                "pSubject" : component.get('v.inputSubject'),
                                'pdfType' : component.get('v.defaultOption')
                            });
                            // component.set('v.isLoading', false);
                            action.setCallback(this, function(res3) {
                                var state = res3.getState();
                                console.log('state : ' + state);
                                if (state == "SUCCESS") {
                                
                                    var returnValue = res3.getReturnValue();
                                    console.log('returnValue : ' + returnValue);
                                    if(returnValue == 'S') {
                                        helper.showToast(component, 'Success', "send email successfully", 'success'); 
                                        component.set('v.isOpen', false);
                                        console.log('returnValue  3: ' + returnValue);
                                    } else {
                                        if(returnValue == 'INVALID_EMAIL_ADDRESS') {
                                            // 24.08.09 수정
                                            // helper.showToast(component, 'Error', "The e-mail address format is incorrect.", 'Error'); 
                                            helper.showToast(component, 'Warning', "The e-mail address format is incorrect.", 'Warning'); 
                                        } else {
                                            helper.showToast(component, 'Error', "Fail Sending Email. Please Contact Administrator ", 'Error'); 
                                        }
                                        console.log('returnValue 2: ' + returnValue);
                                        helper.showActionErrorMessage(res3);
                                    }
                                } else if (state === "ERROR") {
                                    helper.showToast(component, 'Error', "Fail Sending Email. Please Contact Administrator ", 'Error'); 
                                    helper.showActionErrorMessage(res3);
                                    $A.log("callback error", res3.getError());
                                }
                                component.set('v.isLoading', true);
                                // スピナー
                                $A.get("e.force:closeQuickAction").fire();
                                $A.get('e.force:refreshView').fire();
                            });
                            $A.enqueueAction(action);
                        } else {               
                            helper.showToast(component, 'Error', "Please Contact Admin.", 'Error'); 
                            $A.get("e.force:closeQuickAction").fire();
                        }
                    })).catch($A.getCallback((error) => {
                        console.error(error);
                    }));  
                } else {
                    helper.showToast(component, 'Error', "Please Contact Admin.", 'Error');
                }
            })).catch($A.getCallback((error) => {
                console.error(error);
            }));
        }else{
            // var spinnerDivModal = component.find("spinnerDivModal");
            // $A.util.removeClass(spinnerDivModal, 'offSpinner');  
            console.log(component.get('v.defaultOption'));
            
            // let temp = document.querySelector('#request-template').innerHTML;
            // 見積を取得
            var action = component.get("c.sendEmailForApproval");
            action.setParams({
                "recordId": component.get("v.recordId"),
                "clientEmail" : component.get('v.clinetEmail'),
                "ccEmail" : component.get('v.ccEmail'),
                "tempName" : component.get('v.tempName'),
                "htmlBody" : temp,
                "targetObj" : component.get('v.targetObj'),
                "pageName" : component.get('v.pageName'),
                "pSubject" : component.get('v.inputSubject'),
                'pdfType' : component.get('v.defaultOption')
            });
            // component.set('v.isLoading', false);
            action.setCallback(this, function(res) {
                var state = res.getState();
                console.log('state : ' + state);
                if (state == "SUCCESS") {
                   
                    var returnValue = res.getReturnValue();
                    console.log('returnValue : ' + returnValue);
                    if(returnValue == 'S') {
                        helper.showToast(component, 'Success', "send email successfully", 'success'); 
                        component.set('v.isOpen', false);
                        console.log('returnValue  3: ' + returnValue);
                    } else {
                         if(returnValue == 'INVALID_EMAIL_ADDRESS') {
                            // 24.08.09 수정
                            // helper.showToast(component, 'Error', "The e-mail address format is incorrect.", 'Error'); 
                            helper.showToast(component, 'Warning', "The e-mail address format is incorrect.", 'Warning'); 
                        } else {
                            helper.showToast(component, 'Error', "Fail Sending Email. Please Contact Administrator ", 'Error'); 
                        }
                        console.log('returnValue 2: ' + returnValue);
                        helper.showActionErrorMessage(res);
                    }
                } else if (state === "ERROR") {
                    helper.showToast(component, 'Error', "Fail Sending Email. Please Contact Administrator ", 'Error'); 
                    helper.showActionErrorMessage(res);
                    $A.log("callback error", res.getError());
                }
                component.set('v.isLoading', true);
                // スピナー
                $A.get("e.force:closeQuickAction").fire();
                $A.get('e.force:refreshView').fire();
            });
            $A.enqueueAction(action);
        }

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
        let toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": title,
            "message": message,
            "type": type
        });
        toastEvent.fire();
    },

    onClickNext : function(component, event , helper){
        if(component.get('v.defaultOption') != null && component.get('v.defaultOption') != ''){
            component.set("v.isOpen", true);
            component.set("v.isOpenPopup", false);
            helper.fetchData(component, helper,'chkSendEmail', {recordId : component.get('v.recordId')})
            .then($A.getCallback((res) =>{
                console.log('result : ' + res);
                if(res == 'FAIL') {
                    component.set('v.isLoading', true);
                    component.set('v.isChk', true);
                    component.set('v.isResend', true);
                } else {
                    component.actionDataLoading();                   
                }
            })).catch($A.getCallback((error) => {                
                console.error(error);
            }));
        }else{
            let toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
                "title": 'Warning',
                "message": 'Please Select 1 Item',
                "type": 'warning'
            });
            toastEvent.fire();
            return;
        }
    },

    onClickCancel : function(component, event, helper){
        component.set("v.isOpen", false);
        component.set("v.isOpenPopup", false);
        $A.get("e.force:closeQuickAction").fire();
    },
    
})