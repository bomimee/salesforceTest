({
    doInit: function(component, event, helper) {
        component.getGlobalId();
        console.log('do init!');
        component.set('v.isLoading', true);

        let recordId = component.get('v.recordId');
        console.log('doInit.recordId : ', recordId);
      
        
       /* 
        helper.fetchData(component, helper, 'getRecordType', {
            'recordId': recordId
        }).then($A.getCallback(function(res) {
            if(res.RecordType_Status__c != null) {
                console.log('recordType res' , res)
                if(!$A.util.isEmpty(res)) {
                    component.set('v.isRecordType', res.RecordType_Status__c);
                }
            }
        }))
*/
       
    
        helper.fetchData(component, helper, 'getCategorys', {
            recordId: recordId
        }).then($A.getCallback(function(res) {
     
            if (!$A.util.isEmpty(res)) {
                console.log(res);
                console.log(res.result.status);
                console.log(res.result.data);
                if (res.result.status === 'SUCCESS') {
                    let dataList = res.result.data;
                    console.log('length : ' + dataList.length);
                    // Category(file 목록) 순서 정렬
                    if (dataList.length > 0) {
                        

                       
                        component.set('v.categoryList', dataList);
                    }
                }
            }
            console.log('success');
            component.set('v.isLoading', false);
            
        })).catch($A.getCallback(function(error) {
            console.error(error);
            component.set('v.isLoading', false);
        }))
    },

    
    handleUploadFinished: function(component, event, helper) {
        component.set('v.isLoading', true);

        let recordId = component.get('v.recordId');
        let uploadedFiles = event.getParam("files");
        let targetId = event.getSource().get('v.name');
        targetId = targetId.split('_')[1];


        if (!$A.util.isEmpty(uploadedFiles)) {
            helper.fetchData(component, helper, 'saveNewFiles', {
                files: uploadedFiles,
                recordId: recordId,
                fileId : targetId
            }).then($A.getCallback(function(res) {
                console.log('handleUploadFinished.res : ', res);
                if (!$A.util.isEmpty(res)) {
                    if (res === 'SUCCESS') {
                        $A.enqueueAction(component.get('c.doInit'));
                        $A.get('e.force:refreshView').fire();
                    }
                }
                component.set('v.isLoading', false);

            })).catch($A.getCallback(function(error) {
                console.error(error);
            }));
        }
    },


    
    handleSave : function(component, event, helper) {
        
      


        let indexInfo = event.getSource().get('v.value');
        let categoryList = component.get('v.categoryList');
   
        let targetId = indexInfo.split('_')[0];
        let dataIdx = indexInfo.split('_')[1];
        let idxDescription = categoryList[dataIdx].description;

        console.log('targetId : ' + targetId);
        helper.fetchData(component, helper, 'saveDescription', {
            recordId: targetId,
            description : idxDescription
        }).then($A.getCallback(function(res) {
     
            if (!$A.util.isEmpty(res)) {
                if (res === 'SUCCESS') {
                    helper.showToast(component, 'Success', '', 'success');
                    console.log('success');
                } else {
                    helper.showToast(component, 'Error', res, 'error');
                    console.log('error');
                    //Error Message
                }
            }
            
            component.set('v.isLoading', false);
            
        })).catch($A.getCallback(function(error) {
            console.error(error);
            component.set('v.isLoading', false);
        }))
      
    },

    handleDelete : function(component, event, helper) {
        let indexInfo = event.getSource().get('v.value');
 
        let dataIdx = indexInfo.split('_')[1];
        let param = {
            dataIdx: dataIdx,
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
            if (!isConfirm) {
                let categoryList = component.get('v.categoryList');
                component.set('v.categoryList', categoryList);
                return;
            }

            if (actionType === 'change') component.accessAction(param, fromGlobalId);
            if (actionType === 'delete') component.deleteAction(param, fromGlobalId);
        }
    },

    
    deleteTarget: function(component, event, helper) {
        component.set('v.isLoading', true);
        let categoryList = component.get('v.categoryList');
        console.log('categoryList : ', categoryList);
        let param = event.getParam('arguments').delParam;
        console.log('param : ', param);
        let fromGlobalId = event.getParam('arguments').globalId;
        console.log('fromGlobalId : ', fromGlobalId);
        let dataIdx = param.dataIdx;
        console.log('dataIdx : ', dataIdx);
        let datas = component.get('v.categoryList');
        let content = datas[dataIdx].documentId;
        let recordId = datas[dataIdx].recordId;
        if (fromGlobalId === component.getGlobalId()) {
            helper.fetchData(component, helper, 'deleteContent', {
                recordId: recordId,
                content: content
            }).then($A.getCallback(function(res) {
                console.log('deleteTarget.res : ', res);

                if (!$A.util.isEmpty(res)) {
                    if (res.status === 'SUCCESS') {
                        component.refresh();
                        $A.get('e.force:refreshView').fire();
                    }
                }
                component.set('v.isLoading', false);

            })).catch($A.getCallback(function(error) {
                console.error(error);
            }));
        } else {
            console.log('component id differ');
        }
    },

    
    openFileView: function(component, event, helper) {
        let datas = component.get('v.categoryList');
        let indexInfo = event.getSource().get('v.name');
        let dataIdx = indexInfo.split('_')[1];
        console.log('openFileView.indexInfo : ', indexInfo);
        console.log('openFileView.dataIdx : ', dataIdx);

        let content = datas[dataIdx].documentId;
        let recordId = datas[dataIdx].recordId;
        console.log('openFileView.content : ', content);
        console.log('openFileView.fileId : ', recordId);

        component.set('v.currentViewFile', recordId);

        $A.get('e.lightning:openFiles').fire({
            recordIds: [content]
        });
    },

    
    showToolTip: function(component, event, helper) {
        let index = Number(event.target.dataset.index);
        component.set('v.tooltip', index);
    },

    hideToolTip: function(component, event, helper) {
        component.set('v.tooltip', NaN);
    },

})