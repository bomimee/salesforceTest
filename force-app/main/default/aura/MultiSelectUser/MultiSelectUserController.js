({
    doInit : function(component, event, helper) {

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

    handleUserInputData : function(component, event, helper) {
        //직접입력
        var user = component.get('v.selectedUser');
        if(user && JSON.stringify(user)!= '{}'){
            component.find('addBtn').set('v.disabled', false);
        }else{
              component.find('addBtn').set('v.disabled', true);
        }
        
    }, 
})