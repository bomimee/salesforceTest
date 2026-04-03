({
    doInit : function(component, event, helper) {

    },
    doOpen: function(component, event, helper) {
        component.set("v.isOpen", true);
    },


    AddApprover : function(component, event, helper) {
        //직접입력
        var selectedUser = component.get('v.selectedUser');
        console.log('selectedUser ==> ' + JSON.stringify(selectedUser));
        console.log('selectedUser.Name ==> ' + selectedUser.Name);
        var selectedApprover= component.get('v.selectedApprover');

        let pillItems = component.get('v.pillItems');

        component.set('v.selectedApprover',selectedApprover);  
        console.log('selectedApprover : ' + JSON.stringify(selectedApprover));
        var AlreadyAdded='';
        for (var i = 0; i < selectedApprover.length; i++) {
            if (selectedUser.Id === selectedApprover[i].value) {
                //메세지
                // 24.08.09 수정
                // helper.showToast(component, 'Error', "Already Added", 'error'); 
                helper.showToast(component, 'Warning', "Already Added", 'warning'); 
                AlreadyAdded='true';
                break;
            }
        }
        if(AlreadyAdded==''){
            selectedApprover.push({label: selectedUser.Name, value: selectedUser.Id,  type:'User'});
            component.set('v.selectedApprover', selectedApprover);   
            console.log('v.selectedApprover : ' + component.get('v.selectedApprover'));
        }
        component.find('customLookup').clearData();
        component.find('addBtn').set('v.disabled', true);
    },

    handleCancel : function(component, event, helper) {
        component.set('v.selectedUser', {});
        $A.get("e.force:closeQuickAction").fire();
    },

    handleSubmit : function(component, event, helper) {

        var recordId = component.get('v.recordId');
        var comments = component.get('v.comments');
        var approverId = component.get('v.approverId');
        helper.fetchData(component, helper, 'approval', {
            objId: recordId,
            comments: comments,
            approverId: approverId
        }).then($A.getCallback(function(res) {
            if (!$A.util.isEmpty(res)) {
                helper.showToast(component, 'Success', "Success", 'success'); 
            }
        })).catch($A.getCallback(function(error) {
            console.error(error);
            helper.showToast(component, 'Error', "Error", 'error'); 
        }))
       
        $A.get("e.force:closeQuickAction").fire();
    },
})