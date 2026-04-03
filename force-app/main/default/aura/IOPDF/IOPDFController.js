({
    init : function(component, event, helper) {
        console.log('PDF init');
        var device = $A.get("$Browser.formFactor");
        console.log('PDF init');
        var isOpen = component.get('v.isOpen');        
        // document.body.style= `overflow: hidden`;

        if(isOpen) {

     
            if(device == "DESKTOP"){
                console.log('IOIds : ' + component.get('v.IOIds'));
                var action = component.get('c.getInit');
                action.setParams({
                    'recordId' : component.get('v.IOIds')
                });
                action.setCallback(this, function(res){   
                    var result = res.getReturnValue();
                    console.log('result');
                    component.set('v.name', result.Name);
                    component.set('v.vfHost', result.url);                    
                    setTimeout($A.getCallback(function() {
                        console.log('url', component.get('v.url') + ' ' + result.url);
                        /*check browser*/
                        if( navigator.userAgent.toLowerCase().indexOf('edge') > -1 ){
                            // Do something in Edge
                            console.log('edge');
                            var frame = component.find("ex_content");
                            $A.util.addClass(frame, 'edge-pdf');  
                            //console.log('123123' + component.get('v.vfHost') + ' ' + result.url);
                        }
                        console.log(component.get('v.vfHost'));
                        component.set('v.url', 'https://' + component.get('v.vfHost') + '/apex/IOPDF?Ids='+ component.get('v.IOIds'));
                        
                    
                    }), 1000);
                });
                $A.enqueueAction(action);
            } else {
                // cmp.set('v.isMobile',true);
                // let recordId = cmp.get('v.recordId')
                // let parentObjectName = cmp.get('v.objName');
                
                // let action = cmp.get('c.savePreviewPDF');
                // action.setParams({
                //     'recordId': recordId,
                //     'pageName': ''
                // })


                // helper.getPromise(action).then(
                //     $A.getCallback(function(result){
        
                //         let getFileAction = cmp.get('c.getFileId')
                //         getFileAction.setParams({
                //             'recordId':recordId
                //         })
                //         return helper.getPromise(getFileAction);
                //     })
                // ).then(
                //     $A.getCallback(function(result){
                        
                //         $A.get("e.force:closeQuickAction").fire(); 
                //         console.log(result);
                //         $A.get('e.lightning:openFiles').fire({
                //             recordIds: [result]
                //         });

                //     })
                // ).catch(function(error){
                //     console.log(error)
                //     cmp.set('v.showModalSpinner', false)
                // })
            }
        }
    },

    // closeModal: function(component, event, helper){
    //     component.set("v.isOpen", false);
    //     document.body.style= `overflow: auto`;
    // },

    handleIframeLoad : function(component, evt, helper){
        console.log('~~ handleIframeLoad ~~');
        setTimeout($A.getCallback(function() {
            
             
            component.set('v.url', 'https://' + component.get('v.vfHost') + '/apex/IOPDF?Ids='+ component.get('v.IOIds'));
            setTimeout($A.getCallback(function() {
                var Guide = component.find("Guide");
                $A.util.addClass(Guide, 'off');  
                var frame = component.find("frame");
                $A.util.removeClass(frame, 'off'); 
            }), 1500);  
        }), 500);  
    },

    handleClose : function(component, event, helper) {
        //$A.get("e.force:closeQuickAction").fire(); 
        component.set('v.isOpen', false);
        component.set('v.isSettingOpen',false);
    },
    
     handleSave : function(cmp, event, helper) {
        var spinner = cmp.find('spinner');		
        $A.util.removeClass(spinner, 'off');
        
        // var action = cmp.get('c.savePIPDF');
        // action.setParams({
        //     'recordId' : cmp.get('v.recordId'),
        //     'isConfirm' : false
        // });
        // action.setCallback(this, function(res){   
        //     var result = res.getState();
        //     if(result=='SUCCESS') {
        //         console.log(result.message);
        //         helper.toast(cmp,'SUCCESS', '', 'success');
        //     } else {
        //         helper.toast(cmp,'ERROR', '', 'info');    
        //     }
            
            $A.get("e.force:closeQuickAction").fire();
            $A.get('e.force:refreshView').fire();
            
        // });
        // $A.enqueueAction(action);
        
    },

    handleSetting : function(cmp, event, helper){
        console.log('handleSetting');
        cmp.set('v.isSettingOpen',true);        
        var action = cmp.get('c.getFieldsOptionByRec');        
        action.setParams({
            'recordIds':cmp.get('v.IOIds')
        });
        action.setCallback(this,function(res){
            var state = res.getState();
            console.log(state);
            if(state == 'SUCCESS'){
                var result = res.getReturnValue();
                console.log(result);
                for ( var key in result ) {
                    console.log('key : ' + key);
                    if(key == 'selected'){
                        console.log('key 2: ' + result[key]);
                        var selectedList = result[key];
                        var defaultSelectedValues = [];
                        for (var i = 0; i < selectedList.length; i++) {
                            defaultSelectedValues.push(selectedList[i].value);
                        }
                        cmp.set('v.selectedField', defaultSelectedValues);
                    }
                    if(key == 'ableOption') {
                        cmp.set('v.ableOptionField', result[key]);
                    }
                }
            }else {
                var proxy = res.getError();
                var errorMessage = JSON.stringify(proxy[0].message);
                let toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": 'Error',
                    "message": errorMessage,
                    "type": 'Error'
                });
                toastEvent.fire();
                var errors = res.getError();
                console.log(errors);
            }
        });
        $A.enqueueAction(action);        
    },

    handleFieldChange: function (cmp, event, helper) {
        var selectedValues = event.getParam("value");
        console.log('selectedValues',selectedValues);
        cmp.set("v.selectedField", selectedValues);
    },

    closeModal : function(cmp, event, helper){
        cmp.set('v.isSettingOpen',false);                
        cmp.set("v.selectedField", "[]");
        // document.body.style= `overflow: auto`;
    },

    // closeModal2 : function(cmp, event, helper){
    //     cmp.set('v.isOpen',false);  
    //     document.body.style= `overflow: auto`;
    // },

    handleSelectedList : function(cmp, event, helper){
        var selectedValues = cmp.get("v.selectedField");
        var recordIds = cmp.get('v.IOIds');
        console.log('SelectdList : ' + selectedValues);
        console.log('recordIds :', recordIds);
        var action = cmp.get('c.updateSelectedFields');
        action.setParams({            
            'recordIds': recordIds,
            'selectedField':selectedValues
        });
        action.setCallback(this,function(res){
            var state = res.getState();
            console.log('state: ', state);
            if(state == 'SUCCESS'){
                console.log('업데이트완료');                                
                cmp.set('v.isSettingOpen',false);    
        
                setTimeout(function(){
                    var iframe = document.getElementById('pdfpage');
                    iframe.src = iframe.src;
                },1000);                
            }else {
                // 오류 처리 로직
                var proxy = res.getError();
                var errorMessage = JSON.stringify(proxy[0].message);
                let toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": 'Error',
                    "message": errorMessage,
                    "type": 'Error'
                });
                toastEvent.fire();
                var errors = res.getError();
                console.log(errors);
            }
            
        });
        $A.enqueueAction(action);
    },
    
})