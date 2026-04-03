/**
 * @description       :
 * @author            : geonsang.park@sobetec.com
 * @group             :
 * @last modified on  : 08-12-2024
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   03-28-2024   geonsang.park@sobetec.com   Initial Version
**/
({
    doInit : function(component, event, helper) {
        helper.fetchMediaType(component);
    },
    onClickNext: function(component, event, helper) {
        if (!component.get('v.mediaType')){
            // 24.08.08 수정
            // helper.showMessage("You must select a media type.", "error");
            helper.showMessage("You must select a media type.", "warning");
            return;
        }
        component.set("v.isNext", true);
        helper.fetchMediaSubType(component);
        helper.fetchFieldList(component, helper);
    },
    onClickBack: function(component, event, helper) {
        component.set("v.mediaPlanObj", {'sobjectType': 'MediaPlan__c'});
        helper.initialize(component);
        component.set("v.btnDisabled", false);
    },
    onClickCancel: function(component, event, helper) {
        component.set("v.isOpen", false);
        helper.initialize(component);
        component.set("v.btnDisabled", false);
    },
    onClickCreate: function(component, event, helper) {
        if (!helper.checkRequired(component)){
            return;
        }
        component.set("v.btnDisabled", true);
        // Check selected Campaign is cancelled
        const params = {"campaignId": component.get('v.campaignObj.Id')};
        helper.fetchData(component, 'getCampaignInfo', params)
        .then($A.getCallback(function(response) {
            if (!$A.util.isEmpty(response)) {
                const campaignObj = response;
                if (campaignObj.Cancel__c === true) {
                    helper.showMessage("This is a cancelled Campaign.", "warning");
                } else {
                    helper.insertMediaPlan(component);
                }
            }
        }))
    },
    handleMediaTypeFee: function(component, event, helper) {
        const mediaType = event.getParam("value");
        component.set("v.mediaType", mediaType);
        const tempLabels = component.get('v.mediaTypeOptionsFee').filter(v => v.value == event.getParam('value'));
        component.set("v.mediaTypeName", tempLabels[0].label);
        // component.set("v.mediaTypeOptionsFee", null);

        let mediaPlanObj = component.get("v.mediaPlanObj");
        mediaPlanObj.NewMediaTypeId__c = mediaType;
        component.set("v.mediaPlanObj", mediaPlanObj);
    },
    handleMediaType: function(component, event, helper) {
        const mediaType = event.getParam("value");
        component.set("v.mediaType", mediaType);
        let groupingTypes = component.get('v.groupingResult');
        let filterTypes = [];
        for (let grouping of groupingTypes) {
            for (let datas of grouping.data) {
                filterTypes.push(datas);
            }
        }
        const tempLabels = filterTypes.filter(v => v.value == event.getParam('value'));
        component.set("v.mediaTypeName", tempLabels[0].label);

        let mediaPlanObj = component.get("v.mediaPlanObj");
        mediaPlanObj.NewMediaTypeId__c = mediaType;
        component.set("v.mediaPlanObj", mediaPlanObj);
    },
    // handleMediaTypeTraditional: function(component, event, helper) {
    //     const mediaType = event.getParam("value");
    //     component.set("v.mediaType", mediaType);
    //     const tempLabels = component.get('v.mediaTypeOptionsTraditional').filter(v => v.value == event.getParam('value'));
    //     component.set("v.mediaTypeName", tempLabels[0].label);
    //     component.set("v.mediaTypeDigital", null);
    //     component.set("v.mediaTypeNexus", null);

    //     let mediaPlanObj = component.get("v.mediaPlanObj");
    //     mediaPlanObj.NewMediaTypeId__c = mediaType;
    //     component.set("v.mediaPlanObj", mediaPlanObj);
    // },
    // handleMediaTypeNexus: function(component, event, helper){
    //     console.log('handleMediaTypeNexus');
    //     const mediaType = event.getParam("value");
    //     component.set("v.mediaType", mediaType);
    //     const tempLabels = component.get('v.mediaTypeOptionsNexus').filter(v => v.value == event.getParam('value'));
    //     component.set("v.mediaTypeName", tempLabels[0].label);
    //     component.set("v.mediaTypeDigital", null);
    //     component.set("v.mediaTypeTraditional", null);

    //     let mediaPlanObj = component.get("v.mediaPlanObj");
    //     mediaPlanObj.NewMediaTypeId__c = mediaType;
    //     component.set("v.mediaPlanObj", mediaPlanObj);
    // },
    // handleMediaTypeDigital: function(component, event, helper){
    //     const mediaType = event.getParam("value");
    //     component.set("v.mediaType", mediaType);
    //     const tempLabels = component.get('v.mediaTypeOptionsDigital').filter(v => v.value == event.getParam('value'));
    //     component.set("v.mediaTypeName", tempLabels[0].label);
    //     component.set("v.mediaTypeTraditional", null);
    //     component.set("v.mediaTypeNexus", null);

    //     let mediaPlanObj = component.get("v.mediaPlanObj");
    //     mediaPlanObj.NewMediaTypeId__c = mediaType;
    //     component.set("v.mediaPlanObj", mediaPlanObj);
    // },
    onChangeMediaSubtype: function(component, event, helper){
        const mediaSubtype = event.getSource().get("v.value");
        let mediaPlanObj = component.get("v.mediaPlanObj");
        mediaPlanObj.MediaSubtype__c = mediaSubtype;

        component.set("v.mediaPlanObj", mediaPlanObj);
        component.set("v.mediaSubtype", mediaSubtype);

        // component.find('mediaLookup').clearData();
        // component.find('vendorLookup').clearData();
    },
    handleLookupClear: function(component, event, helper){
        component.find('vendorLookup').clearData();
    },


})
``