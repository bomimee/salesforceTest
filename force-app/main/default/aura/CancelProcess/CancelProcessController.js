({
    doInit : function(component, event, helper) {
        console.log(component.get('v.sObjectName'));
        console.log(component.get('v.recordId'));
        // helper.fetchData(component, 'getObjName', {
        //     recordId : component.get('v.recordId')
        // }).then($A.getCallback(function(res) {
        //     if (!$A.util.isEmpty(res)) {
        //         component.set('v.sObjName', res);
        //     }
        //     return helper.fetchData(component, 'getBillingDetails', {billingId : component.get("v.recordId")});
        // })).catch($A.getCallback(function(error) {
        //     console.log(error);
        // }));
    },

    doCancel : function(component, event, helper) {
        const comments = component.get('v.comments') == null ? '' : component.get('v.comments');
        helper.fetchData(component, 'cancelProcess', {
            recordId : component.get('v.recordId'),
            sObjectName : component.get('v.sObjectName'),
            "comments" : comments
        }).then($A.getCallback(function(res) {
            if (!$A.util.isEmpty(res)) {
                if(res.result == 'SUCCESS') {
                    helper.showMessage("The plan has been successfully canceled.", "success");
                } else {
                    // 24.08.09 수정
                    // helper.showMessage('Please Contact Administrator.', "error");
                    helper.showMessage('Please Contact Administrator.', "warning");
                }
                $A.get("e.force:closeQuickAction").fire(); 
                $A.get('e.force:refreshView').fire();
            }
        
        })).catch($A.getCallback(function(error) {
            console.log(error);
        }));
    },

    doClose : function(component, event, helper) {
        $A.get("e.force:closeQuickAction").fire(); 
        $A.get('e.force:refreshView').fire();
    }


   
})