({
    doInit: function(component, event, helper) {
        let param = component.get('v.param');
        console.log(JSON.stringify(param));
    },

    handleDelete: function(component, event, helper) {
        console.log('handleDelete');
        let param = component.get('v.param');
        let footer = $A.get('e.c:FileUploadConfirmEvt');

        footer.setParam('isConfirm', true);
        footer.setParam('actionType', 'delete');
        footer.setParam('param', param);
        footer.setParam('actionParam', component.get('v.actionParam'));
        console.log( 'Action Param : ' + component.get('v.actionParam'));
        footer.setParam('globalId', component.get('v.fromComponentId'));
        footer.fire();

        component.find('overlayLibConfirm').notifyClose();
    },

    
    handleCancel: function(component, event, helper) {
        console.log('handleCancel');
        let param = component.get('v.param');
        console.log('param');
        console.log(param);
        param.cancelReason = component.get('v.cancelReason');
        console.log('cancelReason : ' + component.get('v.cancelReason'));
        console.log('param222222222333');
        let footer = $A.get('e.c:FileUploadConfirmEvt');
        console.log('33333333333');
        footer.setParam('isConfirm', true);
        footer.setParam('actionType', 'cancelItem');
        footer.setParam('param', param);
        footer.setParam('globalId', component.get('v.fromComponentId'));
        footer.fire();

        component.find('overlayLibConfirm').notifyClose();
    },

    closeModal: function(component, event, helper) {
        console.log('closeModal');
        let param = component.get('v.param');
        let footer = $A.get('e.c:FileUploadConfirmEvt');

        footer.setParam('isConfirm', false);
        footer.setParam('actionType', 'cancel');
        footer.setParam('param', param);
        footer.setParam('globalId', component.get('v.fromComponentId'));
        footer.fire();

        component.find('overlayLibConfirm').notifyClose();
    }

})