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
        component.set("v.campaignObj", {'sobjectType': 'Campaign__c'});
        component.set("v.recordType", component.get("v.recordTypeOptions")[0].value);
    },
    fetchCampaignType: function(component){
        // Fetch Campaign Record Type
        let recordTypeOptions = [];
        const params = {sObjName: 'Campaign__c', fieldName: 'BillingType__c'};
        this.fetchData(component, 'getCampaignRecordType', params)
        .then($A.getCallback(function(response) {
            if (!$A.util.isEmpty(response)) {
                const campaignRecordTypeList = response;
                for (let campaignRecordTypeObj of campaignRecordTypeList) {
                    recordTypeOptions.push({'label':campaignRecordTypeObj.Name,'value':campaignRecordTypeObj.Id});
                }
                component.set("v.recordTypeOptions", recordTypeOptions);

                const campaignObj = component.get("v.campaignObj");
                campaignObj.RecordTypeId = campaignRecordTypeList[0].Id;
                component.set("v.campaignObj", campaignObj);
            }
        }))
    },
    insertCampaign: function(component){
        const campaignRecordType = component.get("v.recordType");
        const campaignName = component.find("campaignName").get("v.value");
        const startDate = component.find("startDate").get("v.value");
        const endDate = component.find("endDate").get("v.value");

        component.set("v.campaignObj.RecordTypeId", campaignRecordType);
        component.set("v.campaignObj.Name", campaignName);
        component.set("v.campaignObj.StartDate__c", startDate);
        component.set("v.campaignObj.EndDate__c", endDate);

        const params = {campaignObj: component.get("v.campaignObj")};
        this.fetchData(component, 'newCampaign', params)
        .then($A.getCallback(function(response) {
            component.set('v.buttonDiable', false);
            if (!$A.util.isEmpty(response)) {
                const campaignId = response.split('-')[0];
                const campaignRType = response.split('-')[1];
                console.log(campaignId + '/' + campaignRType);
                if (campaignId){
                    let evt = $A.get("e.force:navigateToComponent");
                    evt.setParams({
                        componentDef: campaignRType == 'Fee'? "c:FeeCampaignDetailCmp" : "c:CampaignDetailCmp",
                        componentAttributes: {
                            campaignId: campaignId,
                        }
                    });
                    evt.fire();
                }
            }
        }))
    },
    checkRequired: function(component){
        const clientId = component.get('v.campaignObj.Client__c');
        if (!clientId){
            // 24.08.08 수정
            // this.showMessage("You have not entered a client.", "error");
            this.showMessage("You have not entered a client.", "warning");
            return false;
        }
        const productId = component.get('v.campaignObj.Product__c');
        if (!productId){
            // 24.08.08 수정
            // this.showMessage("You have not entered a Product.", "error");
            this.showMessage("You have not entered a Product.", "warning");
            return false;
        }
        const campaignName = component.find('campaignName').get('v.value');
        if (!campaignName){
            // 24.08.08 수정
            // this.showMessage("You have not entered a Campaign Name.", "error");
            this.showMessage("You have not entered a Campaign Name.", "warning");
            return false;
        }
        const startDate = component.find('startDate').get('v.value');
        if (!startDate){
            // 24.08.08 수정
            // this.showMessage("You have not entered a Start Date.", "error");
            this.showMessage("You have not entered a Start Date.", "warning");
            return false;
        }
        const endDate = component.find('endDate').get('v.value');
        if (!endDate){
            // 24.08.08 수정
            // this.showMessage("You have not entered a End Date.", "error");
            this.showMessage("You have not entered a End Date.", "warning");
            return false;
        }
        if (startDate > endDate){
            // 24.08.08 수정
            // this.showMessage("Start date cannot be greater than the End date.", "error");
            this.showMessage("Start date cannot be greater than the End date.", "warning");
            return false;
        }
        return true;
    },
    showMessage: function (message, type) {
        let title = "Success!";
        if (type == "error") {
            title = "Error!";
        }
        // 24.08.08 수정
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