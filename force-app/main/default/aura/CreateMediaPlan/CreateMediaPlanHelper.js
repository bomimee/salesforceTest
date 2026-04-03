/**
 * @description       :
 * @author            : geonsang.park@sobetec.com
 * @group             :
 * @last modified on  : 2024-08-08
 * @last modified by  : chungwoo.lee@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   03-28-2024   geonsang.park@sobetec.com   Initial Version
**/
({
    fetchData: function(component, method, param) {
        return new Promise($A.getCallback(function(resolve, reject) {
            try {
                let action = component.get('c.' + method);
                action.setParams(param);
                action.setCallback(this, function(res) {
                    let state = res.getState();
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
            }
            catch(ex){
                $A.log("callback error", ex);
                console.error(ex);
            }
        }));
    },
    initialize: function(component){
        component.set("v.isNext", false);
        // component.set("v.mediaType", "");
        component.set("v.mediaSubtype", "");
        component.set("v.mediaTypeTraditional", "");
        component.set("v.mediaTypeDigital", "");
        component.set("v.mediaTypeNexus", "");
        component.set("v.fieldList", []);
    },
    fetchMediaType: function(component){
        // Fetch Media Type
        // const tradition = ['TV', 'Cable TV', 'Magazine', 'Newspaper', 'Radio', 'Outdoor'];
        let mediaTypeOptionsFee = [];
        // const params = {sObjName: 'Media__c', fieldName: 'MediaType__c'};
        this.fetchData(component, 'getAllMediaTypes', {})
        .then($A.getCallback(function(response) {
            if (!$A.util.isEmpty(response)) {
                const mediaTypeList = response;
                // sort
                // mediaTypeList.sort(function(a, b) {
                //     const upperCaseA = a.toUpperCase();
                //     const upperCaseB = b.toUpperCase();
                //     if(upperCaseA > upperCaseB) return 1;
                //     if(upperCaseA < upperCaseB) return -1;
                //     if(upperCaseA === upperCaseB) return 0;
                // });

                // for (let mediaTypeObj of mediaTypeList) {
                //     if (mediaTypeObj.ViewType__c == 'Trditional'){
                //         mediaTypeOptions.push({'label':mediaTypeObj.Name,'value':mediaTypeObj.Id});
                //         mediaTypeOptionsTraditional.push({'label':mediaTypeObj.Name,'value':mediaTypeObj.Id});
                //         if (mediaTypeObj.Name.includes('Fee')){
                //             mediaTypeOptionsFee.push({'label':mediaTypeObj.Name,'value':mediaTypeObj.Id});
                //         }
                //         continue;
                //     }
                //     else if (mediaTypeObj.ViewType__c == 'Digital'){
                //         mediaTypeOptionsDigital.push({'label':mediaTypeObj.Name,'value':mediaTypeObj.Id});
                //         if (mediaTypeObj.Name.includes('Fee')){
                //             mediaTypeOptionsFee.push({'label':mediaTypeObj.Name,'value':mediaTypeObj.Id});
                //         }
                //         continue;
                //     }
                //     else if (mediaTypeObj.ViewType__c == 'GroupM Nexus Media Solutions'){
                //         mediaTypeOptionsNexus.push({'label':mediaTypeObj.Name,'value':mediaTypeObj.Id});
                //         continue;
                //     }
                // }
                for (let mediaTypeObj of mediaTypeList) {
                    if (mediaTypeObj.Name.includes('Fee') && !mediaTypeObj.Name.includes('RDT')){
                        mediaTypeOptionsFee.push({'label':mediaTypeObj.Name,'value':mediaTypeObj.Id});
                    }
                }
                const groupingTypes = mediaTypeList.reduce((accumulator, current) => {
                    const viewTypeValues = current.ViewType__c.split(',');
                    viewTypeValues.forEach(viewType => {
                        const existingCategoryIndex = accumulator.findIndex(item => item.name === viewType);
                        if (existingCategoryIndex === -1) {
                            accumulator.push({ name: viewType, data: [{ label: current.Name, value: current.Id }] });
                        } else {
                            accumulator[existingCategoryIndex].data.push({ label: current.Name, value: current.Id });
                        }
                    });
                    return accumulator;
                }, []);

                console.log('final result', groupingTypes);
                component.set('v.groupingResult', groupingTypes);

                // component.set("v.mediaTypeOptionsTraditional", mediaTypeOptionsTraditional);
                // component.set("v.mediaTypeOptionsDigital", mediaTypeOptionsDigital);
                // component.set("v.mediaTypeOptionsNexus", mediaTypeOptionsNexus);
                component.set("v.mediaTypeOptionsFee", mediaTypeOptionsFee);

                const mediaPlanObj = component.get("v.mediaPlanObj");
                const campaignObj = component.get('v.campaignObj');
                if (campaignObj.RecordType.Name == 'Fee'){
                    mediaPlanObj.MediaType__c = component.get("v.mediaTypeOptionsFee")[0].value;
                }else{
                    mediaPlanObj.MediaType__c = component.get("v.groupingResult")[0].data[0].value;
                }
                component.set("v.mediaPlanObj", mediaPlanObj);
            }
        }))
    },
    fetchMediaSubType: function(component){
        // Fetch Media Subtype
        let mediaSubtypeOptions = [];
        const params = {mediaTypeId: component.get('v.mediaType')};
        this.fetchData(component, 'getMediaSubtypeWithMediaType', params)
        .then($A.getCallback(function(response) {
            if (!$A.util.isEmpty(response)) {
                const mediaSubtypeList = response;
                // sort
                // mediaSubtypeList.sort(function(a, b) {
                //     const upperCaseA = a.toUpperCase();
                //     const upperCaseB = b.toUpperCase();
                //     if(upperCaseA > upperCaseB) return 1;
                //     if(upperCaseA < upperCaseB) return -1;
                //     if(upperCaseA === upperCaseB) return 0;
                // });

                for (let mediaSubtypeObj of mediaSubtypeList) {
                    mediaSubtypeOptions.push({'label':mediaSubtypeObj.Name, 'value':mediaSubtypeObj.Id});
                }
                component.set("v.mediaSubtypeOptions", mediaSubtypeOptions);
                // component.set("v.mediaSubtype", mediaSubtypeOptions[0].value);

                const mediaPlanObj = component.get("v.mediaPlanObj");
                // mediaPlanObj.MediaSubtype__c = component.get("v.mediaSubtypeOptions")[0].value;
                component.set("v.mediaPlanObj", mediaPlanObj);
            }
        }))
    },
    fetchFieldList: function(component, helper){
         // Fetch Field List with media
         let mediaName = component.get('v.mediaTypeName'); // if layout name == media type
         this.fetchData(component, 'getMediaTypeWithNotStandardIO', {})
         .then($A.getCallback(function(response) {
             if (!$A.util.isEmpty(response)) {
                const fields = response; // ['Cable TV', 'Magazine', 'Newspaper', 'Outdoor', 'Digital', 'Fee', 'All']
                if (!fields.includes(mediaName)){
                    // cableTV
                    if (mediaName.toLowerCase().includes('cable')){
                        mediaName = 'Cable TV';
                    }
                    // fee
                    else if (mediaName.toLowerCase().includes('fee')){
                        mediaName = 'Fee';
                    }
                    // digital
                    else if (mediaName.toLowerCase().includes('digi')){
                        mediaName = 'Digital';
                    }
                    else if (['TV', 'Radio'].includes(mediaName)){
                        mediaName = 'Standard';
                    }
                    else if (['CATV - Prop Media', 'Outdoor - Prop Media', 'Programmatic', 'Content - GOAT']){
                        // 2024-02-20 추가
                        mediaName = 'Standard';
                    }
                    else{
                        mediaName = 'Digital';
                    }
                }
             }
             return mediaName
         })).then($A.getCallback(function(response) {
            let fieldList = [];
            let action = component.get("c.fetchFieldsWithLayout");
            action.setParams({
                sObjName: 'MediaPlan__c',
                layoutName: response
            });
            action.setCallback(this, function(res) {
                const state = res.getState();
                if (state == "SUCCESS") {
                    let fields = res.getReturnValue();
                    for (let field of fields) {
                        fieldList.push(field);
                    }
                    component.set("v.fieldList", fieldList);
                } else if (state === "ERROR") {
                    helper.showActionErrorMessage(res);
                    $A.log("callback error", res.getError());
                }
            });
            $A.enqueueAction(action);
        }));
    },
    checkRequired: function(component){
        // required
        const description = component.get("v.mediaPlanObj.Description__c");
        if (description && description.length > 59){
            // 24.08.08 수정
            // this.showMessage("Media Plan Remark can't be more than 60 characters long", "error");
            this.showMessage("Media Plan Remark can't be more than 60 characters long", "warning");
            return false;
        }
        if (!/^[^|]*$/.test(description)) {
            // 24.08.08 수정
            // this.showMessage("You cannot include the '|' symbol in the Media Plan Remark.", "error");
            this.showMessage("You cannot include the '|' symbol in the Media Plan Remark.", "warning");
            return false;
        }
        const media = component.get("v.mediaPlanObj.Media__c");
        if (!media){
            // 24.08.08 수정
            // this.showMessage("You have not entered a media.", "error");
            this.showMessage("You have not entered a media.", "warning");
            return false;
        }
        const mediaSubtype = component.get("v.mediaPlanObj.MediaSubtype__c");
        if (!mediaSubtype){
            // 24.08.08 수정
            // this.showMessage("You have not entered a media subtype.", "error");
            this.showMessage("You have not entered a media subtype.", "warning");
            return false;
        }
        const vendor = component.get('v.mediaPlanObj.MediaVendorMapping__r.MediaVendor__c');
        if (!vendor){
            // 24.08.08 수정
            // this.showMessage("You have not entered a vendor.", "error");
            this.showMessage("You have not entered a vendor.", "warning");
            return false;
        }
        const startDate = component.find("StartDate__c").get("v.value");
        if (!startDate){
            // 24.08.08 수정
            // this.showMessage("You have not entered a media plan start date.", "error");
            this.showMessage("You have not entered a media plan start date.", "warning");
            return false;
        }
        const endDate = component.find("EndDate__c").get('v.value');
        if (!endDate){
            // 24.08.08 수정
            // this.showMessage("You have not entered a media plan end date.", "error");
            this.showMessage("You have not entered a media plan end date.", "warning");
            return false;
        }
        if (startDate > endDate){
            // 24.08.08 수정
            // this.showMessage("The start date cannot be greater than the end date.", "error");
            this.showMessage("The start date cannot be greater than the end date.", "warning");
            return false;
        }
        const campaignObj = component.get("v.campaignObj");
        if (campaignObj.StartDate__c > startDate || campaignObj.EndDate__c < endDate){
            // 24.08.08 수정
            // this.showMessage("The start and end dates must be within the campaign period.", "error");
            this.showMessage("The start and end dates must be within the campaign period.", "warning");
            return false;
        }
        return true;
    },
    insertMediaPlan: function(component){
        const that = this;
        const status = "Draft";
        const campaignObj = component.get("v.campaignObj");
        let mediaPlanObj = component.get("v.mediaPlanObj");

        const commonFieldList = ['Client__c', 'Product__c', 'Media__c', 'Vendor__c', "MediaVendorMapping__c"];
        let fieldList = component.get("v.fieldList");
        fieldList = fieldList.filter(field => !commonFieldList.includes(field));

        for(let value of fieldList){
            if (!component.find(value)){
                continue;
            }
            let fieldVal = component.find(value).get("v.value");
            let attribute = `v.mediaPlanObj.${value}`;
            component.set(attribute, fieldVal);
        }

        const tempTradingType = campaignObj.Client__r.TradingType__c;
        let tradingType = 'On Net'
        if(tempTradingType == 'Gross'){
            tradingType = 'On Gross'
        }
        console.log(tradingType);

        let mediaPlanObjTemp = {
            'sobjectType':'MediaPlan__c',
            'Campaign__c':campaignObj.Id,
            'Client__c': campaignObj.Client__c,
            'Product__c':campaignObj.Product__c,
            'Media__c': mediaPlanObj.Media__c,
            'NewMediaTypeId__c': mediaPlanObj.NewMediaTypeId__c,
            'MediaSubtype__c': mediaPlanObj.MediaSubtype__c,
            'Vendor__c': mediaPlanObj.MediaVendorMapping__r.MediaVendor__c,
            'MediaVendorMapping__c': mediaPlanObj.MediaVendorMapping__c,
            'StartDate__c': component.find("StartDate__c").get("v.value"),
            'EndDate__c': component.find("EndDate__c").get("v.value"),
            'Status__c': status,
            'Description__c': mediaPlanObj.Description__c,
            'Material__c': mediaPlanObj.Material__c,
            'Quantity__c': mediaPlanObj.Quantity__c,
            'Position__c': mediaPlanObj.Position__c,
            'MaterialForm__c': mediaPlanObj.MaterialForm__c,
            'Category__c': mediaPlanObj.Category__c,
            'MediaProduct__c': mediaPlanObj.MediaProduct__c,
            'DigitalChannel__c': mediaPlanObj.DigitalChannel__c,
            'DigitalMediaName__c': mediaPlanObj.DigitalMediaName__c,
            'ACType__c' : tradingType
        };
        const params = {mediaPlanObj: mediaPlanObjTemp};
        this.fetchData(component, 'newMediaPlan', params)
        .then($A.getCallback(function(response) {
            if (response === 'SUCCESS') {
                component.set("v.isOpen", false);
                $A.get('e.force:refreshView').fire();
            }else{
                that.showMessage('Fail to Create Media Plan.',"error");
            }
        }))
    },
    showMessage: function (message, type) {
        let title = "Success!";
        if (type == "error") {
            title = "Error!";
        }
        // 24.08.08 수정 (추가)
        else if(type == "warning") {
            title = "Warning!";
        }
        let toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": title,
            "message": message,
            "type": type
        });
        toastEvent.fire();
    },
})