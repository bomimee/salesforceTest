({
    doInit : function(component, event, helper) {
        console.log('doInit : ');
        let recordId = component.get('v.recordId');       

        var device = $A.get("$Browser.formFactor");
        if(device == "DESKTOP"){
            component.set('v.isMobile',false);
            let recordId = component.get('v.recordId');
      
            
           
            helper.fetchData(component, helper,'savePreviewPDF', {recordId : component.get('v.recordId')
                                                                ,pageName : 'QuotationPDF'})
            .then($A.getCallback((res) => {

                return helper.fetchData(component, helper,'getFileList', {recordId : component.get('v.recordId')})
            })).then($A.getCallback((res) => {
                let fileList = res.fileList
				if(fileList){
					for(let i in fileList){
						let file = fileList[i]	
						file.unitData = helper.fileSizeTranslate(file.size)
					}

					component.set('v.fileList', fileList)
                    component.set('v.isLoading', true);
				}
                return helper.fetchData(component, helper,'getTemplate', {recordId : component.get('v.recordId')
                                                          ,tempName : 'Test_Email_Template'})
            })).then($A.getCallback((res) => {
        
                console.log('res : ', res);
                console.log(res.temp);
                var setData = component.get('v.setData'); 
                setData = res.temp.HtmlValue;
                component.set('v.setData', setData); 
                component.set('v.tempInfo', res.temp);
             
                document.querySelector('#request-template').innerHTML = res.temp.HtmlValue;

                // var spinner = component.find("mySpinner");
                // $A.util.toggleClass(spinner, "slds-hide");
               
                
            })).catch($A.getCallback((error) => {
                console.error(error);
    
            }));
        }
    },

    handleContext : function(component, event, helper) {
        let value = event.getSource().get('v.value');
        value = value.replace(/\n/gi, '<br/>');
        // console.log(value);
        // console.log(document.querySelector('#request-template #input-description').innerHTML);
        document.querySelector('#request-template #input-description').innerHTML = value;

        // let temp = document.querySelector('#request-template').innerHTML;
        // component.set('v.setData', temp);
    },



    handleCancel : function(component, event, helper) {
        component.set('v.isOpen', false);
    },

    handleOpen : function(component, event, helper) {
        console.log('handleOpen');
        var isOpen = component.get('v.isOpen');
        if(isOpen) {
            var a = component.get('c.doInit');
            $A.enqueueAction(a);
        }
       
    },

    fileDetail : function(component, event, helper) {
        let fileList = component.get('v.fileList');
        let contentDocId = fileList[0].contentDocumentId; 
        $A.get('e.lightning:openFiles').fire({
		    recordIds: [contentDocId]
		});
    },

    spinnerToggle: function (component) {
        
    },

    handleSubmit : function (component, event, helper) {
        
        let temp = document.querySelector('#request-template').innerHTML;
        // 見積を取得
        var action = component.get("c.sendEmailForApproval");
        action.setParams({
            "estimateId": component.get("v.recordId"),
            "clientEmail" : component.get('v.clinetEmail'),
            "htmlBody" : temp
        });
        // component.set('v.isLoading', false);
        action.setCallback(this, function(res) {
            var state = res.getState();
            console.log('state : ' + state);
            if (state == "SUCCESS") {
               
                var returnValue = res.getReturnValue();
                console.log('returnValue : ' + returnValue);
                if(returnValue == 'S') {
                    helper.showToast(component, 'Success', "send email successfully", 'success'); 
                    component.set('v.isOpen', false);
                    console.log('returnValue  3: ' + returnValue);
                } else {
                    console.log('returnValue 2: ' + returnValue);
                    helper.showActionErrorMessage(res);
                }
            } else if (state === "ERROR") {
                helper.showActionErrorMessage(res);
                $A.log("callback error", res.getError());
            }
            // スピナー
            helper.spinnerToggle(component);
        });
        $A.enqueueAction(action);
    },
    
})