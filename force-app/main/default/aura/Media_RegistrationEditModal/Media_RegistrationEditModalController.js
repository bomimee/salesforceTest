/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 11-12-2024
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   03-14-2024   geonsang.park@sobetec.com   Initial Version
**/
({
    doInit : function(component, event, helper) {
        component.set('v.isOpen',true);
        let recordId = component.get('v.recordId');

        if(recordId){
            helper.fetchData(component, 'getMediaRegistration', {
                "recordId" : recordId
            }).then($A.getCallback(function(response){
                helper.getAgencyList(component);
                helper.getMediatypeList(component);
                component.set('v.registrationObj', response);
                component.set('v.agency', response.agencyName);
                component.set('v.requestType', response.requestType);
                component.set('v.status', response.status);
                component.set('v.chargePerson', response.manager);
                component.set('v.mediaRecordId',response.mediaId);
                component.set('v.creditorRecordId',response.vendorId);
                component.set('v.mcPercent',response.mediaCommission);
                component.set('v.mrRemark',response.remarks);
                component.set('v.mediaSkip',response.mediaSkip);
                // helper.onChangeMediaType(component, event, helper);
                console.log(component.get('v.mediaType'));
                console.log('result:::', component.get('v.registrationObj'));
                helper.getSkipBuying(component,event,helper);
                helper.fetchData(component, 'getInit',{})
                .then($A.getCallback(function(res){
                    var host = res;                    
                    console.log(host);
                    component.set('v.host',host);
                }))
            })).catch($A.getCallback(function(error) {
                console.error(error);
            }))
        }
    },

    onClickCancel : function(component, event, helper) {
        component.set("v.isOpen", false);
        var host = component.get('v.host');        
        location.href = 'https://'+host+'/lightning/r/MediaRegistration__c/'+component.get('v.recordId')+'/view';
    },

    onClickModify : function(component, event, helper){
        let params;
        let chargePerson = component.get('v.chargePerson');

        if(chargePerson == '' || chargePerson == null || chargePerson == undefined || chargePerson == 'none') {
            const toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                "title": "Parameter is Empty",
                "message": "담당자를 선택해주세요.",
                // 24.08.09 수정
                // "type": "Error"
                "type": "Warning"
                });
                toastEvent.fire();
            return;
        }
        if(component.get('v.registrationObj.requestType') == 'registration'){              
            params = {
                recordId:component.get('v.recordId'),
                status:component.get('v.status'),
                regMediaName:component.find('regMediaName').get('v.value'),
                mediaType:component.get('v.mediaType'),
                mediaTypeCode:component.find('mediaTypeCode').get('v.value'),
                creditorRecordId:component.get('v.creditorRecordId'),
                creditorCode:component.find('creditorCode').get('v.value'),                        
                mcPercent:component.find('mcPercent').get('v.value').toString(),
                mrRemark:component.find('mrRemark').get('v.value'),
                chargePerson:chargePerson,
                mediaSkip:component.get('v.mediaSkip')
            };            
            
        }else{
            console.log('requestType ::: modify');      
            let mediaRecordId = component.get('v.mediaRecordId');
            let mediaCode = component.find('mediaCode').get('v.value');            
            params = {
                recordId:component.get('v.recordId'),
                status:component.get('v.status'),
                regMediaName:component.find('regMediaName').get('v.value'),
                mediaType:component.get('v.mediaType'),
                mediaTypeCode:component.find('mediaTypeCode').get('v.value'),
                creditorRecordId:component.get('v.creditorRecordId'),
                creditorCode:component.find('creditorCode').get('v.value'),                        
                mediaRecordId:mediaRecordId,
                mediaCode:mediaCode,
                mcPercent:component.find('mcPercent').get('v.value').toString(),
                mrRemark:component.find('mrRemark').get('v.value'),
                chargePerson:chargePerson,
                mediaSkip:component.get('v.mediaSkip')
            };
        }        
        console.log(params);
        helper.fetchData(component, 'duplicateCheckMediaName' , {
            mediaName:component.find('regMediaName').get('v.value'), 
            mediaType:component.get('v.mediaType'), 
            vendorCode:component.find('creditorCode').get('v.value'),
            recordId:component.get('v.recordId')
        }).then($A.getCallback(function(res){
            console.log(res);
            if(res == 'MD'){
                const toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                    "title": "Duplicate Media Name",
                    "message": "동일한 Name과 Type의 Media가 있습니다.",
                    // 24.08.09 수정
                    // "type": "Error"
                    "type": "Warning"
                    });
                    toastEvent.fire();
                return;
            }else if(res == 'MR'){
                const toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                    "title": "Duplicate Media Name",
                    "message": "등록 진행 중인 Media와 Name, Type이 같습니다.",
                    // 24.08.09 수정
                    // "type": "Error"
                    "type": "Warning"
                    });
                    toastEvent.fire();
                return;
            }else{
                helper.fetchData(component, 'updateMediaRegistration', params)
                .then($A.getCallback(function(res){
                    console.log(res);
                    component.set("v.isOpen", false);
                    var host = component.get('v.host');        
                    location.href = 'https://'+host+'/lightning/r/MediaRegistration__c/'+component.get('v.recordId')+'/view';
                    
                }))
            }
        })).catch($A.getCallback(function(error){
            console.log(error);
        }))
        
    },

    onChangeMediaType : function(component, event, helper){
        console.log(component.get('v.mediaType'));
        if(component.get('v.mediaType') == 'none'){
            component.find('vendorLookup').clearData();
            component.find('creditorCode').set('v.value','');
            component.find('mediaTypeCode').set('v.value','');
            component.set('v.creditorRecordId','');
            component.find('mediaCode').set('v.value','');
            component.find('mediaLookup').clearData();
        }else{
            component.set('v.callbackType','MediaTypeCode');
            console.log(component.get('v.callbackType'));
            if(component.find('vendorLookup') != null || component.find('vendorLookup') != undefined){
                component.find('vendorLookup').clearData();
            }
            if(component.find('mediaLookup') != null || component.find('mediaLookup') != undefined){
                component.find('mediaLookup').clearData();
            }
            helper.getCallbackCode(component);
        }
    },

    handleGetSelectRecordData : function(component, event, helper){
        console.log(JSON.stringify(event.getParam('label')));
        let lookupLabel = event.getParam('label');
        let getSelectRecordId = event.getParam("selectRecordId");
        let getSelectRecordName = event.getParam("selectRecordName");
        component.set('v.selectRecordId',getSelectRecordId);        
        if(lookupLabel.includes('Vendor')){
            component.set('v.callbackType','VendorCode');
            component.set('v.creditorRecordId',getSelectRecordId);
        }else if(lookupLabel.includes('Media')){
            component.set('v.callbackType','MediaCode');
            component.set('v.mediaRecordId',getSelectRecordId);
        }else{
            component.set('v.requestName',getSelectRecordName);
            component.set('v.requestId',getSelectRecordId);
        }
        helper.getCallbackCode(component);
    },

    handleMediaClear : function(component, event, helper){        
        component.set('v.mediaCode','');
        component.set('v.mediaRecordId','');
        component.find('vendorLookup').clearData();
        component.set('v.creditorRecordId','');
        component.find('mediaCode').set('v.value','');
        component.find('creditorCode').set('v.value','');
    },

    handleClear : function(component, event, helper){        
        component.set('v.creditorCode','');
        component.find('creditorCode').set('v.value','');
        component.set('v.creditorRecordId','');
    },
})