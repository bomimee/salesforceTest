/**
 * @description       :
 * @author            : geonsang.park@sobetec.com
 * @group             :
 * @last modified on  : 11-12-2024
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   03-04-2024   geonsang.park@sobetec.com   Initial Version
**/
({
    doInit : function(component, event, helper) {
        component.set('v.isOpen',true);
        let today = new Date();
        let calcToday = new Date(today.getFullYear(), today.getMonth(), today.getDate());
        let localDate = $A.localizationService.formatDate(calcToday,'yyyy-MM-dd');
        console.log('calcToday:::' , calcToday);
        component.set('v.regDate',localDate);
        component.set('v.modDate',localDate);
        // helper.getAgencyList(component);
        let regDate = component.get('v.regDate');
        let limitDate = new Date(regDate);
        let newDate = new Date(limitDate.getFullYear(),limitDate.getMonth(),limitDate.getDate()+2);
        let limitLocalDate = $A.localizationService.formatDate(newDate,'yyyy-MM-dd');
        component.set('v.limitDate',limitLocalDate);
        helper.getMediatypeList(component);
        helper.getLoginUserData(component);
        helper.fetchData(component, 'getInit',{})
        .then($A.getCallback(function(res){
            var host = res;
            console.log(host);
            component.set('v.host',host);
        }));
    },

    handleDateChange : function(component, event, helper){
        let regDate = component.get('v.regDate');
        let limitDate = new Date(regDate);
        let newDate = new Date(limitDate.getFullYear(),limitDate.getMonth(),limitDate.getDate()+2);
        let limitLocalDate = $A.localizationService.formatDate(newDate,'yyyy-MM-dd');
        component.set('v.limitDate',limitLocalDate);
    },

    onClickCancel : function(component, event, helper) {
        component.set("v.isOpen", false);
        var host = component.get('v.host');
        location.href = 'https://'+host+'/lightning/o/MediaRegistration__c/list';
    },

    onClickCreate : function(component, event, helper){
        let mcPercent = component.get('v.mcPercent');
        let regMediaName = component.get('v.regMediaName');
        let mediaType = component.get('v.mediaType');
        let creditorRecordId = component.get('v.creditorRecordId');
        let mediaRecordId = component.get('v.mediaRecordId');
        let chargePerson = component.get('v.chargePerson');
        let mediaSkip = component.get('v.mediaSkip');
        console.log('mediaSkip ::: ' + mediaSkip);
        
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
        if((regMediaName == '' || regMediaName == null || regMediaName == undefined) && component.get('v.requestType') == 'registration'){
            const toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                "title": "Parameter is Empty",
                "message": "MediaName이 비어있습니다.",
                // 24.08.09 수정
                // "type": "Error"
                "type": "Warning"
                });
                toastEvent.fire();
            return;
        }
        if(mediaType == '' || mediaType == 'None' || mediaType == null || mediaType == undefined){
            const toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                "title": "Parameter is Empty",
                "message": "MediaType이 비어있습니다.",
                // 24.08.09 수정
                // "type": "Error"
                "type": "Warning"
                });
                toastEvent.fire();
            return;
        }
        if(creditorRecordId == '' || creditorRecordId == null || creditorRecordId == undefined){
            const toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                "title": "Parameter is Empty",
                "message": "Vendor가 비어있습니다.",
                // 24.08.09 수정
                // "type": "Error"
                "type": "Warning"
                });
                toastEvent.fire();
            return;
        }
        if((mediaRecordId == '' || mediaRecordId == null || mediaRecordId == undefined) && component.get('v.requestType') == 'modify' ){
            const toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                "title": "Parameter is Empty",
                "message": "Media가 비어있습니다.",
                // 24.08.09 수정
                // "type": "Error"
                "type": "Warning"
                });
                toastEvent.fire();
            return;
        }
        if(mcPercent == '' || mcPercent == null || mcPercent == undefined){
            const toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                "title": "Parameter is Empty",
                "message": "Media Commission % 가 비어있습니다.",
                // 24.08.09 수정
                // "type": "Error"
                "type": "Warning"
                });
                toastEvent.fire();
            return;
        }

        const params = {requestName:component.get('v.requestName'),
                        requestId:component.get('v.requestId'),
                        agencyName:component.get('v.agency'),
                        closeDate:component.get('v.limitDate'),
                        regDate:component.get('v.regDate'),
                        requestType:component.get('v.requestType'),
                        status:'register',
                        chargePerson:component.get('v.chargePerson'),
                        modDate:component.get('v.modDate'),
                        regMediaName:regMediaName,
                        mediaType:mediaType,
                        mediaTypeCode:component.get('v.mediaTypeCode'),
                        creditorRecordId:creditorRecordId,
                        creditorCode:component.get('v.creditorCode'),
                        mediaRecordId:mediaRecordId,
                        mediaCode:component.get('v.mediaCode'),
                        mcPercent:mcPercent.toString(),
                        mrRemark:component.get('v.mrRemark'),
                        mediaSkip:mediaSkip
                    }
        helper.fetchData(component, 'duplicateCheckMediaName' , {
            mediaName:component.get('v.regMediaName'),
            mediaType:component.get('v.mediaType'),
            vendorCode:component.get('v.creditorCode')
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
                helper.fetchData(component, 'createMediaRegistration', params)
                .then($A.getCallback(function(res){
                    console.log(res);
                    component.set("v.isOpen", false);
                    var host = component.get('v.host');
                    location.href = 'https://'+host+'/lightning/o/MediaRegistration__c/list';

                }))
            }
        })).catch($A.getCallback(function(error){
            console.log(error);
        }))

    },

    onChangeMediaType : function(component, event, helper){
        console.log(component.get('v.mediaType'));
        console.log(component.find('vendorLookup'));
        console.log(component.find('mediaLookup'));
        if(component.get('v.mediaType') == 'none'){
            component.find('vendorLookup').clearData();
            component.set('v.creditorCode','');
            component.set('v.mediaTypeCode','');
            component.set('v.creditorRecordId','');
            component.find('mediaLookup').clearData();
        }else{
            component.set('v.callbackType','MediaTypeCode');
            console.log(component.get('v.callbackType'));
            helper.getCallbackCode(component, event, helper);
            if(component.find('vendorLookup') != undefined){
                component.find('vendorLookup').clearData();                
            }
            if(component.find('mediaLookup') != undefined){
                component.find('mediaLookup').clearData();                
            }            
            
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
            console.log('??');
            let look = component.find('vendorLookup');
            look.set('v.readOnly',false);
            console.log('??');
        }else{
            component.set('v.requestName',getSelectRecordName);
            component.set('v.requestId',getSelectRecordId);
        }
        helper.getCallbackCode(component, event, helper);
    },

    handleClear : function(component, event, helper){
        component.set('v.creditorCode','');
        component.set('v.vendorSkip','');
        component.find('creditorCode').set('v.value','');
        component.find('vendorSkip').set('v.value','');
        component.set('v.creditorRecordId','');
    },

    handleMediaClear : function(component, event, helper){
        component.set('v.mediaCode','');
        component.set('v.mediaRecordId','');
        component.find('vendorLookup').clearData();
        let look = component.find('vendorLookup');
        look.set('v.readOnly',true);
        component.set('v.creditorRecordId','');
        component.find('mediaCode').set('v.value','');
        component.find('creditorCode').set('v.value','');
    },

    handelRequestTypeChange : function(component,event,helper){        
        component.set('v.mediaType','');
        component.set('v.callbackType','');
        component.set('v.creditorCode','');
        component.set('v.mediaTypeCode','');
        component.set('v.vendorSkip','');
        component.set('v.mediaRecordId','');
        component.set('v.creditorRecordId','');
        component.find('vendorLookup').clearData();
    },

    handleMediaSkip : function(component, event, helper){
        let checked = event.getSource().get('v.value');
        console.log(JSON.stringify(checked,null,2));
        component.set('v.mediaSkip',checked);
        
    },
})