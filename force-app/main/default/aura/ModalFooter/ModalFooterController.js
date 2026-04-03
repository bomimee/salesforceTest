({
    createBtn : function(component, event) {
        let param = event.getParam('arguments');
        if(!$A.util.isEmpty(param)) {
            let cmp = param.component;
            let btn = param.button;
            console.log('cmp : ', cmp);
            console.log('btn : ', JSON.stringify(btn));

            let buttons = [];
            if(!$A.util.isEmpty(btn)) {
                for(let i in btn) {
                    let action = cmp.getReference('c.'+btn[i].action);

                    $A.createComponent('lightning:button', {
                            label   :      ($A.util.isEmpty(btn[i].label)   ? '' : btn[i].label)
                        ,   variant :      ($A.util.isEmpty(btn[i].variant) ? 'neutral' : btn[i].variant)
                        ,   onclick :      ($A.util.isEmpty(btn[i].action)  ? '' : action)
                        ,   class   :      ($A.util.isEmpty(btn[i].class)   ? '' : btn[i].class)
                        ,   name    :      ($A.util.isEmpty(btn[i].name)    ? '' : btn[i].name)
                        ,   title   :      ($A.util.isEmpty(btn[i].title)   ? '' : btn[i].title)
                        ,   disabled:      ($A.util.isEmpty(btn[i].disabled) ? 'false' : btn[i].disabled)
                    }, function(content, status, error) {
                        if(status === 'SUCCESS') {
                            buttons.push(content);
                            console.log(status);
                        } else {
                            console.error(error);
                        }
                    });
                }
            }
            component.set('v.btnBody', buttons);
        }
    },

    handleClose : function(component, event, helper) {
        //$A.get('e.force:refreshView').fire();
        component.find('footerOverlayLib').notifyClose();
    },

    handleLoading : function(component, event, helper) {
        console.log('handleLoading');
        // let param = event.getParams();
        // let isLoading = param.isLoading;
        let isLoading = event.getParam('isLoading');;
        console.log('isLoading :::', isLoading);

        if(!$A.util.isEmpty(isLoading)) {
            let btnBody = component.get('v.btnBody');
            for(let i in btnBody) {
                btnBody[i].set('v.disabled', isLoading);
            }

            component.set('v.btnBody', btnBody);
            component.set('v.isLoading', isLoading);
        }
    }

})