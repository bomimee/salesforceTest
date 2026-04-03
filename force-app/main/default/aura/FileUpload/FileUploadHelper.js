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


    createModal: function(component, modalComent, param, buttonInfo, header, cssClass, callbackFunction) {
        $A.createComponents([
            ['c:FileUploadConfirmModal', {
                coments: modalComent,
                param: param,
                fromComponentId: component.getGlobalId()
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

    showToast : function(component, title, message, variant){
        component.find('notifLib').showToast({
            "title": title,
            "message": message,
            "variant": variant
        }); 
    },
})