/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 2024-08-09
 * @last modified by  : chungwoo.lee@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   05-07-2024   geonsang.park@sobetec.com   Initial Version
**/
({
    doInit : function(component, event, helper) {
        helper.setDefaultDate(component);
        console.log('CampaignList Start');
        var sPageURL = document.URL;
        
        helper.checkAdmin(component)
        .then($A.getCallback(function(isAdmin) {
            component.set("v.isAdmin", isAdmin);
        }))
        .catch($A.getCallback(function(error) {
            console.error('Admin check error', error);
        }));

        var campaignIdIdx = sPageURL.indexOf("CampaignId");
        if (campaignIdIdx != -1) {
            var campaignId = sPageURL.substr(campaignIdIdx + 11, 15);
            var estimateIdIdx = sPageURL.indexOf("EstimateId");
            var estimateId = '';
            if (estimateIdIdx != -1) {
                estimateId = sPageURL.substr(estimateIdIdx + 11, 15);
            }
            var CampaignTypeIdx = sPageURL.indexOf("CampaignType");
            var CampaignType = '';
            if (CampaignTypeIdx != -1) {
                const indexOfFirst = sPageURL.indexOf('CampaignType');
                const indexOfSecond = sPageURL.indexOf('&c__EstimateId=', indexOfFirst);
                if (indexOfSecond === -1){
                    CampaignType = sPageURL.substring(indexOfFirst + 'CampaignType'.length + 1);
                }else{
                    CampaignType = sPageURL.substring(indexOfFirst + 'CampaignType'.length + 1, indexOfSecond);
                }
            }

            helper.fetchData(component, 'authorityCheck', {
                "campaignId": campaignId
            }).then($A.getCallback(function(res) {                
                if (!$A.util.isEmpty(res)) {
                    if (res != "SUCCESS") {
                        // 24.08.08 수정
                        // helper.showMessage("You can't see this Campaign.", 'error');
                        helper.showMessage("You can't see this Campaign.", 'warning');
                        helper.doInit(component, helper);
                    } else {
                        helper.spinnerToggle(component);
                        component.find("navigationService").navigate({
                            "type" : "standard__recordPage",
                            "attributes": {
                                "recordId"      : campaignId,
                                "actionName"    : "view"   //clone, edit, view
                            }
                        }, true);
                        // component.find("navigationService").navigate({
                        //     type: 'standard__recordPage',
                        //     attributes: {
                        //         recordId: campaignId,
                        //         objectApiName: 'Campaign__c',
                        //         actionName: 'view'
                        //     }
                        // }, true);
                        var evt = $A.get("e.force:navigateToComponent");
                        evt.setParams({
                            componentDef: CampaignType == 'Fee'? "c:FeeCampaignDetailCmp" : "c:CampaignDetailCmp",
                            componentAttributes: {
                                campaignId : campaignId,
                                estimateId : estimateId,
                                isEditUnable : component.get('v.isEditUnable'),
                            }
                        });
                        evt.fire();
                    }
                }
            })).catch($A.getCallback(function(error) {
                console.error(error);
            }))
        } else {
            helper.doInit(component, helper);
        }        
    },
    newCampaign:  function(component, event, helper) {
        // Open Create Campaign Modal
        component.set("v.isNewCampaignOpen", true);
        // document.body.style= `overflow: hidden`;
        
    },
    // closeModal: function(component, event, helper){
    //     component.set("v.isNewCampaignOpen", false);
    //     document.body.style= `overflow: auto`;
    // },
    doSearch: function(component, event, helper) {
        component.set('v.selectAllChecked', false);
        if(! helper.checkValidation(component)){
            return;
        }
        console.log('search Start');
        console.log(component.find('campaignTypes').get('v.value'));
        let action = component.get("c.getCampaigns");        
        action.setParams({
            "strMonth": component.find("searchStartDate").get("v.value"),
            "endMonth": component.find("searchEndDate").get("v.value"),        
            "searchType": component.find("seaConSearchType").get("v.value"),
            "orderBy": component.find("searchOrderBy").get("v.value"),
            "client": component.get("v.searchCampaignObj.Client__c"),
            "product": component.get("v.searchCampaignObj.Product__c"),
            "campaignName": component.find("searchCampaignName").get("v.value"),
            "cancelType": component.find("seaConCancelType").get("v.value"),
            "serLimit" : 1000,
            "campaignOwner": component.get("v.searchCampaignObj.OwnerId"),
            "recordType" : component.find('campaignTypes').get("v.value"),            
        });
        action.setCallback(this, function (res) {            
            const state = res.getState();
            if (state == "SUCCESS") {
                //component.set('v.activePage', 1);
                helper.displayDataSet(component, res.getReturnValue());
                var campaignCancel = component.find("campaignCancel").get("v.value");
                if (campaignCancel === true) {
                    component.set("v.cancelFlag", true);
                } else {
                    component.set("v.cancelFlag", false);
                }
            } else if (state === "ERROR") {
                console.log(res.getError());
                console.log('err');
                $A.log("callback error", res.getError());
            }
        });
        $A.enqueueAction(action);
    },
    // Search Box Open
    handleClick : function(component, event, helper){
        var istoggle = component.get("v.doOpenSearchBox");
        var toggle = component.find('toggle');
        var theadThead = component.find('tableThead')
        if(istoggle){
            $A.util.toggleClass(toggle,'tog');
            $A.util.toggleClass(theadThead,'change');
            component.set('v.doOpenSearchBox', false);
        }else{
            $A.util.toggleClass(toggle,'tog');
            $A.util.toggleClass(theadThead,'change');
            component.set('v.doOpenSearchBox', true);
        }
    },
    handleCampaignSort : function(component, event, helper){
        var sortCam = component.get('v.sortCampaign');
        var camList = component.get('v.campaignList');
        if(sortCam){            
            component.set('v.sortCampaign', false);
            camList.sort(function(a, b){
                return b.campaignName.localeCompare(a.campaignName);
            });
            component.set('v.campaignList',camList);
        }else{
            component.set('v.sortCampaign', true);
            camList.sort(function(a, b){
                return a.campaignName.localeCompare(b.campaignName);
            });
            component.set('v.campaignList',camList);
        }
    },
    handleCampaignTypeSort : function(component, event, helper){
        var sortCam = component.get('v.sortCampaignType');
        var camList = component.get('v.campaignList');
        if(sortCam){            
            component.set('v.sortCampaignType', false);
            camList.sort(function(a, b){
                return b.recordTypeName.localeCompare(a.recordTypeName);
            });
            component.set('v.campaignList',camList);
        }else{
            component.set('v.sortCampaignType', true);
            camList.sort(function(a, b){
                return a.recordTypeName.localeCompare(b.recordTypeName);
            });
            component.set('v.campaignList',camList);
        }
    },
    handleClientSort : function(component, event, helper){
        var sortCam = component.get('v.sortClient');
        var camList = component.get('v.campaignList');
        if(sortCam){            
            component.set('v.sortClient', false);
            camList.sort(function(a, b){
                return b.clientName.localeCompare(a.clientName);
            });
            component.set('v.campaignList',camList);
        }else{
            component.set('v.sortClient', true);
            camList.sort(function(a, b){
                return a.clientName.localeCompare(b.clientName);
            });
            component.set('v.campaignList',camList);
        }
    },
    
    handleStartDateSort : function(component, event, helper){
        var sortCam = component.get('v.sortStartDate');
        var camList = component.get('v.campaignList');
        if(sortCam){            
            component.set('v.sortStartDate', false);
            camList.sort(function(a, b){
                return b.startDate.localeCompare(a.startDate);
            });
            component.set('v.campaignList',camList);
        }else{
            component.set('v.sortStartDate', true);
            camList.sort(function(a, b){
                return a.startDate.localeCompare(b.startDate);
            });
            component.set('v.campaignList',camList);
        }
    },
    handleEndDateSort : function(component, event, helper){
        var sortCam = component.get('v.sortEndDate');
        var camList = component.get('v.campaignList');
        if(sortCam){            
            component.set('v.sortEndDate', false);
            camList.sort(function(a, b){
                return b.endDate.localeCompare(a.endDate);
            });
            component.set('v.campaignList',camList);
        }else{
            component.set('v.sortEndDate', true);
            camList.sort(function(a, b){
                return a.endDate.localeCompare(b.endDate);
            });
            component.set('v.campaignList',camList);
        }
    },


    handleOwnerSort : function(component, event, helper){
        var sortCam = component.get('v.sortOwner');
        var camList = component.get('v.campaignList');
        if(sortCam){            
            component.set('v.sortOwner', false);
            camList.sort(function(a, b){
                return b.OwnerName.localeCompare(a.OwnerName);
            });
            component.set('v.campaignList',camList);
        }else{
            component.set('v.sortOwner', true);
            camList.sort(function(a, b){
                return a.OwnerName.localeCompare(b.OwnerName);
            });
            component.set('v.campaignList',camList);
        }
    },

    handleSelectedCampaign : function(component, event, helper){
        var idx = event.getSource().get("v.name"); 
        var value = event.getSource().get("v.value"); 
        var camList = component.get('v.campaignList');
        console.log('handleSelectedCampaign : ', JSON.stringify(camList[idx]), value);
        if(value) camList[idx].selected = false;
        else camList[idx].selected = true;        

        component.set('v.campaignList', camList);

        var start = component.get('v.start');
        var end = component.get('v.end');
        var allSelected = true;
        for (var i = start; i < end && i < camList.length; i++) {
            if (!camList[i].selected) { allSelected = false; break; }
        }
        component.set('v.selectAllChecked', allSelected);
    },

    handleSelectAll : function(component, event, helper){
        var checked = event.getSource().get("v.checked");
        var camList = component.get('v.campaignList');
        var start = component.get('v.start');
        var end = component.get('v.end');
        if (!$A.util.isEmpty(camList) && start >= 0 && end > start) {
            for (var i = start; i < end && i < camList.length; i++) {
                camList[i].selected = checked;
            }
            component.set('v.campaignList', camList);
            component.set('v.selectAllChecked', checked);
        }
    }

})