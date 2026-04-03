({
    init : function(component, event, helper) {
        if( navigator.userAgent.toLowerCase().indexOf('edge') > -1 ){
            // Do something in Edge
            
            console.log('edge');
            var frame = cmp.find("ex_content");
            $A.util.addClass(frame, 'edge-pdf');  
            //console.log('123123' + cmp.get('v.vfHost') + ' ' + result.url);
        }
    },

    handleIframeLoad : function(cmp, evt, helper){
        console.log('~~ handleIframeLoad ~~');
        setTimeout($A.getCallback(function() {
            
            cmp.set('v.url', 'https://' + cmp.get('v.vfHost') + '/apex/Campaign_PDF?Id=' + cmp.get('v.recordId')); 
            setTimeout($A.getCallback(function() {
                var Guide = cmp.find("Guide");
                $A.util.addClass(Guide, 'off');  
                var frame = cmp.find("frame");
                $A.util.removeClass(frame, 'off'); 
            }), 1500);  
        }), 500);  
    },

    handleClose : function(component, event, helper) {
        //$A.get("e.force:closeQuickAction").fire(); 
        component.set('v.isOpen', false);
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
        
    }
})