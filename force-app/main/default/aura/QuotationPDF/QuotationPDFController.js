/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 2024-08-09
 * @last modified by  : chungwoo.lee@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   02-16-2024   geonsang.park@sobetec.com   Initial Version
**/
({
    init : function(cmp, event, helper) {

        var device = $A.get("$Browser.formFactor");
        if(device == "DESKTOP"){
            var action = cmp.get('c.getInit');     
            console.log('estimate record Id = : ' + cmp.get('v.recordId')); 
            action.setParams({
                'recordId' : cmp.get('v.recordId')
            });
            action.setCallback(this, function(res){   
                var result = res.getReturnValue();
                console.log(result);
                if(result.Status != 'Draft') {
                    cmp.set('v.disabled', true);
                } else {
                    cmp.set('v.disabled', false);
                }
                
                cmp.set('v.vfHost', result.url);
                setTimeout($A.getCallback(function() {
                    console.log('url', cmp.get('v.url') + ' ' + result.url);
                    /*check browser*/
                    if( navigator.userAgent.toLowerCase().indexOf('edge') > -1 ){
                        // Do something in Edge
                        console.log('edge');
                        var frame = cmp.find("ex_content");
                        $A.util.addClass(frame, 'edge-pdf');  
                        //console.log('123123' + cmp.get('v.vfHost') + ' ' + result.url);
                    }else{
                        console.log(res.getError());
                    }
                    
                    cmp.set('v.url', 'https://' + cmp.get('v.vfHost') + '/apex/QuotationPDF?Id='+ cmp.get('v.recordId'));
                    
                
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
    },

    handleIframeLoad : function(cmp, evt, helper){
        console.log('~~ handleIframeLoad ~~');
        setTimeout($A.getCallback(function() {
            cmp.set('v.url', 'https://' + cmp.get('v.vfHost') + '/apex/QuotationPDF?Id=' + cmp.get('v.recordId')); 
            setTimeout($A.getCallback(function() {
                var Guide = cmp.find("Guide");
                $A.util.addClass(Guide, 'off');  
                var frame = cmp.find("frame");
                $A.util.removeClass(frame, 'off'); 
            }), 1500);  
        }), 500);  
    },

    

    handleSetting : function(cmp, event, helper){
        console.log('handleSetting Start');
        var spinner = cmp.find('spinner');		
        $A.util.removeClass(spinner, 'off');
        var action = cmp.get('c.getInit');     
        console.log('record Id = : ' + cmp.get('v.recordId')); 
        action.setParams({
            'recordId' : cmp.get('v.recordId')
        });
        action.setCallback(this, function(res){   
            var result = res.getReturnValue();
            //console.log(result);
            if(result.Status != 'Draft') {
                cmp.set('v.disabled', true);
                if(cmp.get('v.disabled')) {
                    console.log(cmp.get('v.disabled'));
                    // 24.08.09 수정
                    // helper.showToast(cmp, 'error', "It cannot be modified because the approval process is in progress.");
                    helper.showToast(cmp, 'warning', "It cannot be modified because the approval process is in progress."); 
                    return;
                }
            } else {
                // console.log('disable : ' + cmp.get('v.disabled'));
                cmp.set('v.disabled', false);
                cmp.set('v.btnDisabled', true);
                
                var modalBody;
                $A.createComponent( 'c:QuotationPDF_SetupModal', {
                    'recordId' : cmp.get('v.recordId'),
                    'url' : cmp.getReference('v.url')
                
                },
                function(modalComponent, status, errorMessage) {
                    console.log(modalComponent);
                    console.log(status);
                    if (status === "SUCCESS") {
                        $A.util.addClass(spinner, 'off');
                        modalBody = modalComponent;
                        cmp.find('overlayLib').showCustomModal({
                            
                            body: modalBody,
                            showCloseButton: false,
                            cssClass: "mymodal",
                            closeCallback: function() {
                                console.log('close');
                                cmp.set('v.btnDisabled', false);
                                console.log(cmp.get('v.url'));
                                //cmp.closed();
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

    handleDownload : function(cmp, event, helper){
        
        var downloadPage = 'https://' + cmp.get('v.vfHost') + '/apex/Convert_QuotationPDF_To_Excel?Id=' + cmp.get('v.recordId');
        console.log(downloadPage);
        window.open(downloadPage);
    },

    handleClose : function(cmp, event, helper) {
        
        cmp.set('v.isOpen', false);
    },

    
})