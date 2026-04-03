/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 07-04-2025
 * @last modified by  : JangJunHee
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   03-25-2024   geonsang.park@sobetec.com   Initial Version
**/
({

    init : function(component, event, helper) {	
        component.set('v.isLoaded', false);
        var device = $A.get("$Browser.formFactor");
        component.set("v.isOpen", true);
        var action = component.get('c.getInit');
        action.setParams({
            'recordId' : component.get('v.recordId')
        });
        action.setCallback(this, function(res){
            var result = res.getReturnValue();
            //console.log(result);
            component.set('v.name', result.Name);
            component.set('v.vfHost', result.url);
            component.set('v.recordTypeName', result.BillingRecordTypeName);            
            console.log('record Type :: ' , component.get('v.recordTypeName'));
            
            $A.getCallback(function() {
                var spinner = component.find('spinner');		
                //$A.util.addClass(spinner, 'off');
                console.log('url', component.get('v.url') + ' ' + result.url);
                /*check browser*/
                if( navigator.userAgent.toLowerCase().indexOf('edge') > -1 ){
                    // Do something in Edge
                    
                    console.log('edge');
                    var frame = component.find("ex_content");
                    $A.util.addClass(frame, 'edge-pdf');  
                    //console.log('123123' + component.get('v.vfHost') + ' ' + result.url);
                }
                
                if (component.get('v.recordTypeName') == 'Campaign'){
                    component.set('v.url', 'https://' + component.get('v.vfHost') + '/apex/Billing_PDF?Id='+ component.get('v.recordId') +'&Type='+component.get('v.defaultOption'));
                }else{
                    component.set('v.url', 'https://' + component.get('v.vfHost') + '/apex/FeeBilling_PDF?Id='+ component.get('v.recordId') +'&Type='+component.get('v.defaultOption'));
                }
                console.log(component.get('v.url'));
                
                /*setTimeout($A.getCallback(function() {
                    component.set('v.url', 'https://' + component.get('v.vfHost') + '/apex/Account_PDF?Id=' + component.get('v.recordId')); 
                    setTimeout($A.getCallback(function() {    
                        var Guide = component.find("Guide");
                        $A.util.addClass(Guide, 'off');  
                        var frame = component.find("frame");
                        $A.util.removeClass(frame, 'off'); 
                    }), 1500);
                }), 1000); */  
            });
        });
        $A.enqueueAction(action);
        // 2023-10-05
        
    },
    
    handleIframeLoad : function(component, evt, helper){
        console.log('~~ handleIframeLoad ~~');
        setTimeout($A.getCallback(function() {
            
            component.set('v.url', 'https://' + component.get('v.vfHost') + '/apex/Billing_PDF?Id=' + component.get('v.recordId') +'&Type='+component.get('v.defaultOption')); 
            setTimeout($A.getCallback(function() {
                var Guide = component.find("Guide");
                $A.util.addClass(Guide, 'off');  
                var frame = component.find("frame");
                $A.util.removeClass(frame, 'off'); 
            }), 1500);  
        }), 500);  
    },

    // 2023-10-05
    handleIframeLoadFee : function(component, evt, helper){
        console.log('~~ handleIframeLoadFee ~~');
        setTimeout($A.getCallback(function() {
            
            component.set('v.url', 'https://' + component.get('v.vfHost') + '/apex/FeeBilling_PDF?Id=' + component.get('v.recordId') +'&Type='+component.get('v.defaultOption')); 
            setTimeout($A.getCallback(function() {
                var Guide = component.find("Guide");
                $A.util.addClass(Guide, 'off');  
                var frame = component.find("frame");
                $A.util.removeClass(frame, 'off'); 
            }), 1500);  
        }), 500);  
    },
    
    handleClose : function(component, event, helper) {
        $A.get("e.force:closeQuickAction").fire(); 
    },
    
     handleSave : function(component, event, helper) {
        var spinner = component.find('spinner');		
        $A.util.removeClass(spinner, 'off');
        
        // var action = component.get('c.savePIPDF');
        // action.setParams({
        //     'recordId' : component.get('v.recordId'),
        //     'isConfirm' : false
        // });
        // action.setCallback(this, function(res){   
        //     var result = res.getState();
        //     if(result=='SUCCESS') {
        //         console.log(result.message);
        //         helper.toast(component,'SUCCESS', '', 'success');
        //     } else {
        //         helper.toast(component,'ERROR', '', 'info');    
        //     }
            
            $A.get("e.force:closeQuickAction").fire();
            $A.get('e.force:refreshView').fire();
            
        // });
        // $A.enqueueAction(action);
        
    },

    
    handleSetting : function(component, event, helper){
        console.log('handleSetting');
        var spinner = component.find('spinner');		
        $A.util.removeClass(spinner, 'off');
        var action = component.get('c.getInit');     
        console.log('record Id = : ' + component.get('v.recordId')); 
        action.setParams({
            'recordId' : component.get('v.recordId')
        });
        action.setCallback(this, function(res){   
            var result = res.getReturnValue();
            //console.log(result);
            if(result.Status != 'Actualized') {
                component.set('v.disabled', true);
                if(component.get('v.disabled')) {
                    console.log(component.get('v.disabled'));
                    // 24.08.09 수정
                    // helper.showToast(component, 'error', "It cannot be modified because the approval process is in progress."); 
                    helper.showToast(component, 'warning', "It cannot be modified because the approval process is in progress."); 
                    $A.util.addClass(spinner, 'off');
                    return;
                }
            } else {
                // console.log('disable : ' + component.get('v.disabled'));
                component.set('v.disabled', false);
                component.set('v.btnDisabled', true);
                
                var modalBody;
                $A.createComponent( 'c:PDF_SetupModal', {
                    'recordId' : component.get('v.recordId'),
                    'url' : component.getReference('v.url'),
                    'invoiceType' : component.get('v.defaultOption')
                },
                function(modalComponent, status, errorMessage) {
                    console.log(modalComponent);
                    console.log(status);
                    if (status === "SUCCESS") {
                        $A.util.addClass(spinner, 'off');
                        modalBody = modalComponent;
                        component.find('overlayLib').showCustomModal({
                            
                            body: modalBody,
                            showCloseButton: false,
                            cssClass: "mymodal",
                            closeCallback: function() {
                                console.log('close');
                                component.set('v.btnDisabled', false);
                                console.log(component.get('v.url'));
                                //component.closed();
                                console.log('close');
                            }
                        }).then(function(overlay){
                            
                            
                        }); 
                        
                    } else if (status === "INCOMPLETE") {
                        console.log('Server issue or client is offline.');
                    } else if (status === "ERROR") {
                        console.log('error');
                        console.log(errorMessage);
                    }
                }
                );
            }
        });
        $A.enqueueAction(action);
       
    },
    handleChange : function(component, event, helper){
        var changeValue = event.getParam('value');
        console.log('changeValue :: ' , changeValue);
        component.set('v.defaultOption',changeValue);
    },

    onClickNext: function(component, event, helper) {
        if(component.get('v.defaultOption') != null && component.get('v.defaultOption') != ''){
            var action = component.get('c.updateInvoiceType');
            action.setParams({
                'recordId' : component.get('v.recordId'),
                'invoiceType' : component.get('v.defaultOption')
            });
            action.setCallback(this, function(res){
                var result = res.getState();
                console.log(result);
                if(result == 'SUCCESS'){
                    console.log('success');
                    component.set('v.isOpen', false);
                    component.set('v.isPDFOpen', true);
                }else{                    
                    helper.showToast(component,'error',result.errorMessage);
                }
            });            
            $A.enqueueAction(action);
            // component.set("v.isOpen", false);
            // component.set("v.isPDFOpen", true);
        }else{
            helper.showToast(component,'warning','Please Select 1 item');
            return;
        }
        // var action = component.get('c.getInit');
        // action.setParams({
        //     'recordId' : component.get('v.recordId')
        // });
        // action.setCallback(this, function(res){   
        //     var result = res.getReturnValue();
        //     //console.log(result);
        //     component.set('v.name', result.Name);
        //     component.set('v.vfHost', result.url);
        //     component.set('v.recordTypeName', result.BillingRecordTypeName);
            
            
        //     // setTimeout($A.getCallback(function() {
        //     //     var spinner = component.find('spinner');		
        //     //     //$A.util.addClass(spinner, 'off');
        //     //     console.log('url', component.get('v.url') + ' ' + result.url);
        //     //     /*check browser*/
        //     //     if( navigator.userAgent.toLowerCase().indexOf('edge') > -1 ){
        //     //         // Do something in Edge
                    
        //     //         console.log('edge');
        //     //         var frame = component.find("ex_content");
        //     //         $A.util.addClass(frame, 'edge-pdf');  
        //     //         //console.log('123123' + component.get('v.vfHost') + ' ' + result.url);
        //     //     }
                
        //     //     if (component.get('v.recordTypeName') == 'Campaign'){
        //     //         component.set('v.url', 'https://' + component.get('v.vfHost') + '/apex/Billing_PDF?Id='+ component.get('v.recordId') +'&Type='+component.get('v.defaultOption'));
        //     //     }else{
        //     //         component.set('v.url', 'https://' + component.get('v.vfHost') + '/apex/FeeBilling_PDF?Id='+ component.get('v.recordId') +'&Type='+component.get('v.defaultOption'));
        //     //     }
        //     //     console.log(component.get('v.url'));
                
        //     //     /*setTimeout($A.getCallback(function() {
        //     //         component.set('v.url', 'https://' + component.get('v.vfHost') + '/apex/Account_PDF?Id=' + component.get('v.recordId')); 
        //     //         setTimeout($A.getCallback(function() {    
        //     //             var Guide = component.find("Guide");
        //     //             $A.util.addClass(Guide, 'off');  
        //     //             var frame = component.find("frame");
        //     //             $A.util.removeClass(frame, 'off'); 
        //     //         }), 1500);
        //     //     }), 1000); */  
        //     // }), 1000);
        // });
        // $A.enqueueAction(action);
        
    },

    onClickCancel: function(component, event, helper) {
        component.set("v.isOpen", false);
        component.set("v.isPDFOpen", false);
        helper.handleClose(component, event, helper);
    },
})