/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 2024-08-09
 * @last modified by  : chungwoo.lee@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   05-27-2024   geonsang.park@sobetec.com   Initial Version
**/
({
    doInit : function(component, event, helper) {
        helper.fetchCampaignType(component);
    },
    onClickNext: function(component, event, helper) {
        component.set("v.isNext", true);
    },
    onClickCancel: function(component, event, helper) {
        component.set("v.isOpen", false);
        helper.initialize(component);
        var compEvent2	= component.getEvent('compEvent');   

        compEvent2.setParams({
            "message": []
        });
        compEvent2.fire();
    },
    onClickBack: function(component, event, helper) {
        component.set('v.isNext', false);
    },
    onClickCreate: function(component, event, helper) {
        component.set('v.buttonDiable', true);
        if (!helper.checkRequired(component)){
            return;
        }

        const campaignName = component.find("campaignName").get("v.value");
        if(campaignName.length > 60) {
            // helper.showMessage("Campaign name cannot exceed 60 characters.", "error");
            helper.showMessage("Campaign name cannot exceed 60 characters.", "warning");
            component.set('v.buttonDiable', false);
            return;
        }
        // 2024-01-22
        if(campaignName.includes('|') || campaignName.includes("'")) {
            // helper.showMessage("Campaign name cannot include  | OR ' .", "error");
            helper.showMessage("Campaign name cannot include  | OR ' .", "warning");
            component.set('v.buttonDiable', false);
            return;
        }
        const param = {"clientId":  component.get('v.campaignObj.Client__c'), "name": campaignName}
        helper.fetchData(component, 'checkCampaignName', param)
        .then($A.getCallback(function(response) {
            if ($A.util.isEmpty(response)) {
                // 24.08.08 수정
                // helper.showMessage("Campaign Name is duplicated.", "error");
                helper.showMessage("Campaign Name is duplicated.", "warning");
                component.set('v.buttonDiable', false);
                // throw "Campaign Name is duplicated.";
                return null;
            }else{
                if (response == 'FAIL'){
                    helper.showMessage("Inaccessible Client.", "error");
                    component.set('v.buttonDiable', false);
                    // throw "Inaccessible Client.";
                    return null;
                }
            }
            return helper;
        }))
        .then($A.getCallback(function(helper) {
            if (!helper) return;

            // Check selected client is invalid
            const params = {"clientId": component.get('v.campaignObj.Client__c')};
            helper.fetchData(component, 'getClientInfo', params)
            .then($A.getCallback(function(response) {
                if (!$A.util.isEmpty(response)) {
                    const clientObj = response;
                    if (clientObj.Invalid__c === true) {
                        // 24.08.08 수정
                        // helper.showMessage("Invalid client selected.", "error");
                        helper.showMessage("Invalid client selected.", "warning");
                        component.set('v.buttonDiable', false);
                    } else {
                        helper.insertCampaign(component);
                    }
                }
            }))
        }))
    },
    handlePassVariablesEvent: function(component, event, helper) {
        // JntModal isOpen Event
        const variables = event.getParam("variables");
        if (!variables.isOpen){
            helper.initialize(component);
        }
    },
    handleRecordType: function(component, event, helper) {
        let recordType = event.getParam("value");
        component.set("v.recordType", recordType);

        const campaignRType = component.get('v.recordTypeOptions').filter(v => v.value == recordType)[0].label;
        component.set('v.recordTypeName', campaignRType);

        // Fee Campaign 
        if(campaignRType == 'Fee'){
            // RQ-0514
            // component.set('v.campaignObj.StartDate__c', new Date().getFullYear()+'-'+'01-01');
            // component.set('v.campaignObj.EndDate__c', new Date().getFullYear()+'-'+'12-31');
        }
        
    },
    handleLookupClear: function(component, event, helper){
        console.log('Lookupdata Clear');
        component.find('productLookup').clearData();        
    },
    getMyAgency : function (component, helper) {
        const params = {};
        helper.fetchData(component, 'getMyAgencyName', params)
        .then($A.getCallback(function(response) {
            component.set("v.myAgency", response);
        }))
    },
    

})