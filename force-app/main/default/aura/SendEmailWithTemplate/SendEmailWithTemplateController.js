/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 08-12-2025
 * @last modified by  : JangJunHee
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   02-15-2024   geonsang.park@sobetec.com   Initial Version
**/
({
    doInit : function(component, event, helper) {
        console.log('doInit : ');
        component.set('v.isLoading', false);
        component.set('v.inputSubject', '');
        component.set('v.inputData', '');
        component.set('v.ccEmail', '');
        component.set('v.clinetEmail', '');
        let recordId = component.get('v.recordId');

        var device = $A.get("$Browser.formFactor");
        if(device == "DESKTOP"){
            component.set('v.isMobile',false);
            let recordId = component.get('v.recordId');
            console.log('savePreviewPDF');
            helper.fetchData(component, helper,'savePreviewPDF', {recordId : component.get('v.recordId')
                                                                ,pageName : component.get('v.pageName')
                                                                ,targetObj : component.get('v.targetObj')})  //QuotationPDF
            .then($A.getCallback((res) => {
                
                return helper.fetchData(component, helper,'getFileList', {recordId : component.get('v.recordId')
                                                                         ,targetObj : component.get('v.targetObj')
                                                                        , isInit : true })
            })).then($A.getCallback((res) => {
                if(component.get('v.targetObj') == 'IO') {
                    let IOGId = res.IOGId;
                    console.log('IOGId :: ' , IOGId);
                    
                    component.set('v.targetId', IOGId);
                } else {
                    component.set('v.targetId', component.get('v.recordId'));
                }
               
                let fileList = res.fileList;
                let clientEmail = res.toEmail;
                let contactsName = res.toName;
                console.log('clientEmail : ' + clientEmail);
                console.log(fileList);
				if(fileList){
					for(let i in fileList){
						let file = fileList[i]	
						file.unitData = helper.fileSizeTranslate(file.size)
					}
                    component.set('v.isLoading', true);
					component.set('v.fileList', fileList);
                    component.set('v.clinetEmail', clientEmail);
                    component.set('v.contactsName', contactsName);
                    
                  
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
               
                
            })).catch($A.getCallback((error) => {
                console.error(error);
                
                component.set('v.inputSubject', '');
                component.set('v.inputData', '');
                component.set('v.ccEmail', '');
                component.set('v.clinetEmail', '');
                
                component.set('v.isOpen', false);
                component.set('v.isSendCheck', false);
                helper.showToast(component, 'Information', "There was a problem opening the template. please try again.", 'info'); 
            }));
    		
        }

        
    
    },

    AddContact : function(component, event, helper){
        let AlreadyAdded = false;
        let selectContact = component.get('v.selectContact');
        let ccEmails = component.get('v.ccEmails');
        
        component.set('v.ccEmails' , ccEmails);
        for(let i = 0; i < ccEmails.length; i++){
            if(selectContact.Id === ccEmails[i].value){
                helper.showMessage("Already Added", "warning");
                AlreadyAdded = true;
                break;
            }
        }
        if(!AlreadyAdded){
            ccEmails.push({label:selectContact.Email, value:selectContact.Id});
            component.set('v.ccEmails', ccEmails);
            component.find('contactLookup').clearData();
        }else{
            component.find('contactLookup').clearData();
            return;
        }

        for(let cc of ccEmails){
            console.log(JSON.stringify(cc));
            
        }
    },

    handleDelete : function(component, event, helper) {
       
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

        helper.createModal(component, '삭제 하시겠습니까?', param, btnInfo, 'Delete', '', function() {});
    },

    
    handleConfirm: function(component, event, helper) {
        var fileSpinner	= component.find('fileSpinner');
        $A.util.removeClass(fileSpinner,'off');
        console.log('handleConfirm!!');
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
           
            if (actionType === 'delete') {
                if(actionParam === 'emailModal') {
                    component.deleteAction(param, fromGlobalId);
                } else {
                    $A.util.addClass(fileSpinner,'off');
                }
            } else {
                $A.util.addClass(fileSpinner,'off');
            }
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
                var fileSpinner	= component.find('fileSpinner');
                $A.util.addClass(fileSpinner,'off');
            })).catch($A.getCallback(function(error) {
                console.error(error);
                var fileSpinner	= component.find('fileSpinner');
                $A.util.addClass(fileSpinner,'off');
            }));
        } else {
            console.log('component id differ');
        }
        
    },



    handleUploadFinished  : function(component, event, helper) {
        var fileSpinner	= component.find('fileSpinner');
        $A.util.removeClass(fileSpinner,'off');
        console.log('recordids = ' + component.get('v.recordId'));
        var uploadedFileList = event.getParam('files');
        var uploadedFile = [];        
        if(uploadedFileList.length > 0 ){
            for(var i of uploadedFileList){
                uploadedFile.push(i.documentId);
            }
        }
        helper.fetchData(component, helper,'updateFileFields', {docId : uploadedFile
                                                           ,selectedIds : component.get('v.targetId')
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
                $A.util.addClass(fileSpinner,'off');
            }
           
        })).catch($A.getCallback((error) => {
            console.error(error);
            $A.util.addClass(fileSpinner,'off');

        }));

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

	handleSendTemplate : function(component, event, helper) {
        component.set('v.isSendCheck', false);
        component.set('v.isOpen', true);
        component.set('v.isResend', true);
        
    },

    handleCancel : function(component, event, helper) {
        component.set('v.inputSubject', '');
        component.set('v.inputData', '');
        component.set('v.ccEmail', '');
        component.set('v.clinetEmail', '');
        
        component.set('v.isOpen', false);
        component.set('v.isSendCheck', false);

    },

    handleOpen : function(component, event, helper) {
        console.log('handleOpen');
        var isOpen = component.get('v.isOpen');
        if(isOpen) {
            var a = component.get('c.doInit');
            $A.enqueueAction(a);
        }
       
    },
    handleOpenUp : function(component, event) {
        var isAddClass = component.find("isFoldDiv");
        $A.util.toggleClass(isAddClass, "fold");  
        
        var iconCmp = component.find('utilityUpDown');
        var iconName = iconCmp.get("v.iconName");

        // Toggle between "utility:up" and "utility:down"
        if (iconName === "utility:up") {
            iconCmp.set("v.iconName", "utility:down");
        } else {
            iconCmp.set("v.iconName", "utility:up");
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

    // spinnerToggle: function (component) {
        
    // },

    handleSubmit : function (component, event, helper) {
        helper.doSubmit(component, event, helper);
    },
    doCheckSisFileConditions: function(component, event, helper) {
        var targetObj = component.get('v.targetObj');
        // Estimate일 때만 SIS 파일 검증 진행, 그 외(IO, Billing 등)는 검증 패스 (targetObj는 라벨명으로 전달: 'Estimate', 'IO', 'Billing')
        if (targetObj !== 'Estimate') {
            helper.doSubmit(component, event, helper);
            return;
        }else{
            var recordId = component.get('v.recordId');
            var action = component.get("c.checkSisFileConditionsByEstimateId");
            action.setParams({ estimateId: recordId, approvalType: 'Send Email for approval' });
            action.setCallback(this, function(res) {
                var state = res.getState();
                if (state === "SUCCESS") {
                    var result = res.getReturnValue();
                    if (result && result.valid === true) {
                        console.log('result : ', result);
                        helper.doSubmit(component, event, helper);
                    } else {
                        var msg = (result && result.message) ? result.message : "SIS 문서가 누락되었습니다. 첨부파일 확인 후 승인을 진행하시기 바랍니다. 그리고 SIS 문서 및 관련 문의사항은 하기 담당자에게 문의 바랍니다. (wms_kr@wppmedia.com)";
                        helper.showMessage(msg, "warning");
                    }
                } else {
                    helper.showActionErrorMessage(res);
                }
            });
            $A.enqueueAction(action)
        }        
    }
})