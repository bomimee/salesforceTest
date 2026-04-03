({
    init : function(component, event, helper) {
        
    },
    onClear: function(component, event, helper) {
        component.find('signature').clear();
    },    
    acceptSignature: function(component, event, helper) {
        
        
        var signature = component.find('signature');
        signature.capture();
        
        var strDataURI = signature.get('v.signatureData');
        strDataURI = strDataURI.replace(/^data:image\/(png|jpg);base64,/, "");
        
        try{
            //이미지 데이터 사이즈가 4096 이상이면 정상 서명으로 간주. 그 이하는 비정상 서명으로 간주
            if(strDataURI.length < 4096){
                helper.fnShowToast('warning' , '서명 확인' , '서명이 정상적인지 확인해주세요.');
                signature.init();
            } else {
                var parentId = component.get('v.recordId');
                signature.set('v.readOnly', true);
                component.set('v.showModalSpinner', true);
        
                
                //Controller 
                var action = component.get("c.saveSignatureNew");
                
                action.setParams({
                    'signatureBody' : strDataURI,
                    'parentId' : parentId
                });
                helper.getPromise(action).then(
                    $A.getCallback(function(result){
                        if(result) {
                            helper.fnShowToast('success' , '확인' , '확인되었습니다.');
                            component.set('v.showModalSpinner', false);
                            component.set('v.bDisplay',false);
                            $A.get('e.force:refreshView').fire();
                        } else {
                            helper.fnShowToast('error' , 'error' , 'error.');
                            component.set('v.showModalSpinner', false);
                            component.set('v.bDisplay',false);
                            component.find('signature').clear();
                        }

                       
                    })
                ).catch(function(error){
                    console.log(error)
                })
              
            }
        } catch(e){
            console.log(e);
        }
        $A.get('e.force:refreshView').fire();
    },
 })