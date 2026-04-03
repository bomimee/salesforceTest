/**
 * @description       :
 * @author            : geonsang.park@sobetec.com
 * @group             :
 * @last modified on  : 04-15-2025
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   02-20-2024   geonsang.park@sobetec.com   Initial Version
**/
({
    init: function (component, event, helper) {
        console.log('init Controller');
        let isOrderBy = '';
        if(component.get('v.isOrderBy') != undefined && component.get('v.isOrderBy') != null && component.get('v.isOrderBy') != ''){
            isOrderBy = component.get('v.isOrderBy');
        }
        helper.fetchData(component, 'getBillingDetailsSort', {
            "billingId": component.get("v.recordId"),isOrderBy:isOrderBy
        }).then($A.getCallback(function (response) {
            console.log('response::' ,response);
            helper.sortBy(component, response, "MediaPlanDetail__c");
            // let billingDetails = component.get('v.billingDetailList');
            console.log(response[0].ClientName__c,' test1111');
            if(response.length > 0 && response[0].ClientName__c.includes('피앤지')){
                component.set('v.isPng', true);
            }
            let loopStartName = '';
            let planTotalActualCost = 0;
            let planTotalAgencyCommission = 0;
            let planTotalMediaCommission = 0;
            let bdTotalActualCost = 0;
            for(var obj of response){
                // if(obj.InvoiceDescription__c == null || obj.InvoiceDescription__c == '' || obj.InvoiceDescription__c == undefined){
                //     if(obj.MediaPlan__r.Description__c != null || obj.MediaPlan__r.Description__c != undefined){
                //         obj.InvoiceDescription__c = obj.MediaPlan__r.Description__c;
                //     }
                // }
                if(loopStartName != obj.MediaPlan__r.Name){
                    if(!obj.Credit_Note__c && ((obj.MediaPlan__r.IsMerged__c && obj.IsMerged__c) || (!obj.MediaPlan__r.IsMerged__c && !obj.IsMerged__c))){
                        // if(obj.MediaPlan__r.AC__c != 0){
                        //     obj.AgencyCommissionForActual__c = Math.round(obj.ActualCost__c * (obj.MediaPlan__r.AC__c / 100));
                        //     // obj.AgencyCommissionForBilling__c = obj.AgencyCommissionForActual__c;
                        // }
                        loopStartName = obj.MediaPlan__r.Name;
                        planTotalActualCost += obj.MediaPlan__r.GrossCost__c;
                        bdTotalActualCost += obj.ActualCost__c;
                        //console.log('plan Total Actual Cost ::: ' , planTotalActualCost);
                        //console.log('bd Acutal Cost ::: ' , bdTotalActualCost);
                        //console.log('bd ::: ' , obj);
                        planTotalAgencyCommission += obj.MediaPlan__r.AgencyCommission__c;
                        planTotalMediaCommission += obj.MediaPlan__r.MediaCommission__c;
                    }
                }
            }
            component.set('v.planTotalActualCost',planTotalActualCost);
            component.set('v.planTotalAgencyCommission',planTotalAgencyCommission);
            component.set('v.planTotalMediaCommission',planTotalMediaCommission);

            
            const params = { "billingDetails": response };
            if (response.length > 0 && response[0].Status__c == 'Billing Accepted') {
                component.set("v.isBillingAccepted", true);
            }
            console.log('Con 64:::', JSON.stringify(component.get('v.billingDetailList')));
            return helper.fetchData(component, 'getIOFiles', params);
        })).then($A.getCallback(function (response) {
            console.log('Con 67:::', JSON.stringify(component.get('v.billingDetailList')));
            if (!$A.util.isEmpty(response)) {
                let fileInfoList = response;
                console.log(fileInfoList + ' :: fileInfoList');
                component.set('v.fileList', fileInfoList);
            }
            return helper.fetchData(component, 'isFinance', { "billingId": component.get("v.recordId") });
        })).then($A.getCallback(function (response) {
            console.log('Con 74:::', JSON.stringify(component.get('v.billingDetailList')));
            console.log(response + ' :: response 73');
            component.set('v.isFinance', response);
            return helper.fetchData(component, 'isBuyer', { "billingId": component.get("v.recordId") });
        })).then($A.getCallback(function (response) {
            component.set('v.isBuyer', response);
            return helper.fetchData(component, 'isPlanner', { "billingId": component.get("v.recordId") });
        })).then($A.getCallback(function (response) {
            component.set('v.isPlanner', response);
        })).catch($A.getCallback(function (error) {
            console.error(' 1 ' + error);
        }))
    },

    handleUploadFinished: function (component, event, helper) {
        console.log('handleUploadFinished');
        //let recordId = component.get('v.recordId');
        let uploadedFiles = event.getParam("files");
        let targetId = event.getSource().get('v.name');
        targetId = targetId.split('_')[1];

        if (!$A.util.isEmpty(uploadedFiles)) {
            console.log('updateContentVersion');
            helper.fetchData(component, 'updateContentVersions', {
                files: uploadedFiles
            }).then($A.getCallback(function (res) {

                const params = { "billingDetails": component.get('v.billingDetailList') };
                return helper.fetchData(component, 'getIOFiles', params);

            })).then($A.getCallback(function (res) {
                console.log('handleUploadFinished.res : ', res);
                if (!$A.util.isEmpty(res)) {

                    let fileInfoList = res;
                    console.log(fileInfoList);
                    component.set('v.fileList', fileInfoList);
                }
            })).catch($A.getCallback(function (error) {
                console.error(error);
            }));
        }
    },
    handleDelete: function (component, event, helper) {
        console.log('handleDelete');
        let documentId = event.getSource().get('v.value');
        let param = {
            documentId: documentId,
            type: 'delete'
        };
        let btnInfo = {
            cancel: {
                'label': 'Cancel',
                'action': 'closeModal'
            },
            handleAccess: {
                'label': 'Delete',
                'action': 'handleDelete',
                'variant': 'brand'
            }
        };

        helper.createModal(component, '삭제 하시겠습니까?', param, btnInfo, 'Delete', '', function () { });
    },
    handleConfirm: function (component, event, helper) {        
        console.log('handleConfirm!!');
        let params = event.getParams('param');
        console.log('params!!' + params);
        if (!$A.util.isEmpty(params)) {
            let isConfirm = params.isConfirm;
            let param = params.param;
            let actionType = params.actionType;
            let fromGlobalId = params.globalId;
            console.log('actionType : ', actionType);
            console.log('isConfirm : ', isConfirm);
            console.log('param : ', param);
            console.log('fromGlobalId : ', fromGlobalId);

            if (actionType === 'delete') component.deleteAction(param, fromGlobalId);
        }
    },
    deleteTarget: function (component, event, helper) {
        console.log('deleteTarget');
        let param = event.getParam('arguments').delParam;
        console.log('param : ', param);
        let fromGlobalId = event.getParam('arguments').globalId;
        console.log('fromGlobalId : ', fromGlobalId);
        let documentId = param.documentId;
        console.log(documentId);

        if (fromGlobalId === component.getGlobalId()) {
            helper.fetchData(component, 'deleteContents', {
                content: documentId
            }).then($A.getCallback(function (res) {
                console.log('deleteTarget.res : ', res);
                if (!$A.util.isEmpty(res)) {
                    if (res.status === 'SUCCESS') {
                        helper.showMessage("It has been deleted.", 'success');
                    }
                }
                const params = { "billingDetails": component.get('v.billingDetailList') };
                return helper.fetchData(component, 'getIOFiles', params);
            })).then($A.getCallback(function (res) {
                console.log('handleUploadFinished.res : ', res);
                if (!$A.util.isEmpty(res)) {

                    let fileInfoList = res;
                    console.log(fileInfoList);
                    component.set('v.fileList', fileInfoList);
                }
            })).catch($A.getCallback(function (error) {
                console.error(error);
            }));
        } else {
            console.log('component id differ');
        }
    },
    doRefresh: function (component, event, helper) {
        console.log('doRefresh');
        // スピナー
        helper.spinnerToggle(component);

        // 請求明細を取得する
        var action = component.get("c.getBillingDetailsSort");
        action.setParams({
            "billingId": component.get("v.recordId"),isOrderBy:''
        });
        action.setCallback(this, function (res) {
            var state = res.getState();
            if (state == "SUCCESS") {
                var billDetails = res.getReturnValue();
                helper.sortBy(component, billDetails, "MediaPlanDetail__c");
                component.set("v.selectedTotalCost", 0);
                component.set("v.selectedTotalRows", 0);
                component.set("v.selectedTotalAC", 0);
                component.set("v.selectedTotalBC", 0);
                component.set("v.selectedTotalMC", 0);
                component.set("v.isAllCheck", false);
                //component.set("v.billingDetailList", res.getReturnValue());
            } else if (state === "ERROR") {
                var proxy = res.getError();
                var errorMessage = JSON.stringify(proxy[0].message);
                let toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": 'Error',
                    "message": errorMessage,
                    "type": 'Error'
                });
                toastEvent.fire();
                component.set("v.selectedTotalCost", 0);
                component.set("v.selectedTotalRows", 0);
                component.set("v.selectedTotalAC", 0);
                component.set("v.selectedTotalBC", 0);
                component.set("v.selectedTotalMC", 0);
                component.set("v.isAllCheck", false);
                $A.log("callback error", res.getError());
            }
            // スピナー
            helper.spinnerToggle(component);
        });
        $A.enqueueAction(action);
    },
    doSave: function (component, event, helper) {
        console.log('doSave');
        let billingDetailList = component.get("v.billingDetailList");
        
        let bdTotalActualCost = 0;
        let bdTotalAgencyCommission = 0;
        let bdTotalMediaCommission = 0;
        let planTotalActualCost = component.get('v.planTotalActualCost');
        let planTotalAgencyCommission = component.get('v.planTotalAgencyCommission');
        let planTotalMediaCommission = component.get('v.planTotalMediaCommission');
        for(let obj of billingDetailList){
            if(!obj.Credit_Note__c){
                 // && ((obj.MediaPlan__r.IsMerged__c && obj.IsMerged__c) || (!obj.MediaPlan__r.IsMerged__c && !obj.IsMerged__c))
                bdTotalActualCost += obj.ActualCost__c;
                bdTotalAgencyCommission += obj.AgencyCommissionForActual__c;
                // bdTotalMediaCommission += obj.MediaCommissionForActual__c;
                if(obj.AgencyCommissionForActual__c > obj.ActualCost__c && !obj.Media_Name__c.includes('FEES') && !obj.Billing__r.BillingClient__r.OverActualCost__c){
                    if(obj.MediaPlan__r.MediaSubtype__c != 'fee'){
                        if(obj.MediaPlan__r.Media__r.Media_Type__r.ViewType__c == 'Traditional' && (obj.MediaPlan__r.GrossCost__c == undefined || obj.MediaPlan__r.GrossCost__c == null || obj.MediaPlan__r.GrossCost__c == 0) && obj.MediaPlan__r.AgencyCommission__c > 0){

                        }else{
                            // 24.08.09 수정
                            // helper.showMessage("Agency Commission cannot be greater than Actual Cost.", 'error');
                            helper.showMessage("Agency Commission cannot be greater than Actual Cost.", 'warning');
                            return;
                        }
                    }
                }
            }
            if(!obj.Credit_Note__c){
                if(obj.AgencyCommissionForActual__c > obj.ActualCost__c && !obj.Media_Name__c.includes('FEES') && !obj.Billing__r.BillingClient__r.OverActualCost__c){
                    if(obj.MediaPlan__r.MediaSubtype__c != 'fee'){
                        if(obj.MediaPlan__r.Media__r.Media_Type__r.ViewType__c == 'Traditional' && (obj.MediaPlan__r.GrossCost__c == undefined || obj.MediaPlan__r.GrossCost__c == null || obj.MediaPlan__r.GrossCost__c == 0) && obj.MediaPlan__r.AgencyCommission__c > 0){

                        }else{
                            // 24.08.09 수정
                            // helper.showMessage("Agency Commission cannot be greater than Actual Cost.", 'error');
                            helper.showMessage("Agency Commission cannot be greater than Actual Cost.", 'warning');
                            return;
                        }                        
                    }
                }
            }
        }        
        console.log('bd Total Actual Cost :: ' , bdTotalActualCost);
        console.log('Plan Total Actual Cost :: ' , planTotalActualCost);
        if(bdTotalActualCost > planTotalActualCost){
            // 24.08.09 수정
            // helper.showMessage("Actual Cost cannot be greater than Plan Cost.", 'error');
            helper.showMessage("Actual Cost cannot be greater than Plan Cost.", 'warning');
            return;
        }
                
        
        for (let billingDetailObj of billingDetailList) {
            if (!helper.billingDetailCheck(billingDetailObj)) {
                return;
            }
        }

        helper.spinnerToggle(component);
        helper.saveBillingDetails(component);
        helper.sortBy(component, billingDetailList, "MediaPlanDetail__c");
        component.set("v.selectedTotalCost", 0);
        component.set("v.selectedTotalRows", 0);
        component.set("v.selectedTotalAC", 0);
        component.set("v.selectedTotalBC", 0);
        component.set("v.selectedTotalMC", 0);
        // helper.spinnerToggle(component);
    },

    doDelete: function (component, event, helper) {
        console.log('doDelete');
        var billingDetailIDS = [];
        var countChk = 0;
        let billingDetailList = component.get("v.billingDetailList");
        for (let billingDetail of billingDetailList) {
            if (billingDetail.IsChecked__c) {
                countChk++;
                billingDetailIDS.push(billingDetail.Id);
            }
        }

        if (countChk == 0) {
            // 24.08.09 수정
            // helper.showMessage("Please select items.", "error");
            helper.showMessage("Please select items.", "warning");
            return;
        }
        if (!window.confirm('Would you like to delete it?')) {
            return;
        }
        helper.spinnerToggle(component);
        var billingDetails = [];


        for (let billingDetail of billingDetailList) {
            if (billingDetail.IsChecked__c) {
                billingDetails.push(billingDetail);
            }
        }

        helper.fetchData(component, 'doDeleteDetails', {
            billingDetails: billingDetails
        }).then($A.getCallback(function (res) {
            if (!$A.util.isEmpty(res)) {
                if (res.status === 'SUCCESS') {
                    helper.showMessage("It has been deleted.", 'success');
                } else {
                    console.log(res.message);
                    if (res.message.includes('associated with')) {
                        helper.showMessage("The information was downloaded as MDF.", 'error');
                    } else {
                        helper.showMessage("Delete Failed. Please contact administrator.", 'error');
                    }

                }
            }
            return helper.fetchData(component, 'getBillingDetailsSort', { billingId: component.get("v.recordId"),isOrderBy:'' });
        })).then($A.getCallback(function (res) {
            if (!$A.util.isEmpty(res)) {
                helper.sortBy(component, res, "MediaPlanDetail__c");
                //component.set("v.billingDetailList", res);
            }else{
                component.set('v.billingDetailList',res);
            }
            helper.spinnerToggle(component);
            component.set("v.selectedTotalCost", 0);
            component.set("v.selectedTotalRows", 0);
            component.set("v.selectedTotalAC", 0);
            component.set("v.selectedTotalBC", 0);
            component.set("v.selectedTotalMC", 0);

        })).catch($A.getCallback(function (error) {
            console.error(error);
        }));
    },

    doNotRelated: function (component, event, helper) {
        console.log('doNotRelated');
        var billingDetailList = component.get("v.billingDetailList");
        var billingIndex = event.getSource().get("v.name");
        // 関連しない
        billingDetailList.splice(billingIndex, 1);
        component.set("v.billingDetailList", billingDetailList);
    },
    // onBillingFromTypeChange : function(component, event, helper) {
    //     var billingDetailList = component.get("v.billingDetailList");
    //     var billingIndex = event.getSource().get("v.name");
    //     var billingDetailObj = billingDetailList[billingIndex];

    //     if (billingDetailObj.BillingFromType__c == "Booked Cost") {
    //         billingDetailObj.BillingInputType__c = "Vendor Net";
    //         billingDetailObj.BillingInputAmount__c = null;
    //         // VendorNetForAccual__c -> MediaNetForAccual__c
    //         billingDetailObj.BillingLocalAmount__c = billingDetailObj.MediaNetForAccrual__c;
    //         billingDetailObj.BillingGrossCost__c = helper.nullToZero(billingDetailObj.MediaNetForAccrual__c) + helper.nullToZero(billingDetailObj.AgencyCommissionForAccual__c);
    //         billingDetailObj.VendorNetForExecuting__c = billingDetailObj.MediaNetForAccrual__c;
    //         billingDetailObj.AgencyCommissionForExecuting__c = billingDetailObj.AgencyCommissionForAccual__c;
    //         billingDetailObj.BrokerFeeAmountForExecuting__c = billingDetailObj.BrokerFeeAmountForAccual__c;
    //     } else {
    //         billingDetailObj.BillingLocalAmount__c = null;
    //         billingDetailObj.BillingGrossCost__c = null;
    //         billingDetailObj.VendorNetForExecuting__c = null;
    //         billingDetailObj.AgencyCommissionForExecuting__c = null;
    //         billingDetailObj.BrokerFeeAmountForExecuting__c = null;
    //     }

    //     component.set("v.billingDetailList", billingDetailList);
    // },
    // onBillingInputAmountChange : function(component, event, helper) {
    //     var billingDetailList = component.get("v.billingDetailList");
    //     var billingIndex = event.getSource().get("v.name");
    //     // var billingIndex = event.getSource().get("v.labelClass");
    //     var billingDetailObj = billingDetailList[billingIndex];

    //     helper.autoEditBillingLocalAmount(billingDetailObj);
    //     helper.autoEditBillingBaseAmount(billingDetailObj);
    //     helper.autoEditBillingGrossCost(billingDetailObj);

    //     component.set("v.billingDetailList", billingDetailList);
    // },
    // onBillingInputTypeChange : function(component, event, helper) {
    //     var billingDetailList = component.get("v.billingDetailList");
    //     var billingIndex = event.getSource().get("v.name");
    //     var billingDetailObj = billingDetailList[billingIndex];

    //     helper.autoEditBillingBaseAmount(billingDetailObj);
    //     helper.autoEditBillingGrossCost(billingDetailObj);

    //     component.set("v.billingDetailList", billingDetailList);
    // },
    // onBillingACAmountChange : function(component, event, helper) {
    //     var billingDetailList = component.get("v.billingDetailList");
    //     var billingIndex = event.getSource().get("v.name");
    //     // var billingIndex = event.getSource().get("v.labelClass");
    //     var billingDetailObj = billingDetailList[billingIndex];

    //     helper.autoEditBillingGrossCost(billingDetailObj);

    //     component.set("v.billingDetailList", billingDetailList);
    // },
    gotoReport: function (component, event, helper) {
        console.log('gotoReport');
        var billingName = component.get("v.targetObj.Name");
        console.log(billingName);
        var billingDetailReportId = $A.get("$Label.c.BillingDetailReportId");
        //let reportUri = "/one/one.app#/sObject/" + billingDetailReportId + "/view?fv0=" + encodeURIComponent(billingName);
        let reportUri = "/lightning/r/Report/" + billingDetailReportId + "/view?fv0=" + encodeURIComponent(billingName);
        window.open(reportUri, "_blank");

    },
    handleRecordUpdated: function (component, event, helper) {
        console.log('handleRecordUpdated');
        var eventParams = event.getParams();
        console.log('changeType : ' + eventParams.changeType);
        if (eventParams.changeType === "LOADED") {
            var roleName = component.get("v.targetObj.LoginUserRole__c");
            var billingForSystem = component.get("v.targetObj.BillingForSystem__c");
            console.log('roleName : ' + roleName);
            console.log('billingForSystem : ' + billingForSystem);
            // Finance 又は 請求はシステム保留の請求の場合、編集できない
            if (roleName == "Finance" || billingForSystem === true) {
                component.set("v.editUnable", true);
            } else {
                component.set("v.editUnable", false);
            }
        } else if (eventParams.changeType === "CHANGED") {
            // record is changed
        } else if (eventParams.changeType === "REMOVED") {
            // record is deleted
        } else if (eventParams.changeType === "ERROR") {
            // there’s an error while loading, saving, or deleting the record
        }
    },
    onClickReSendTax: function (component, event, helper) {
        console.log('onClickReSendTax');
        // var targetID = event.target.id;
        var targetID = event.currentTarget.id;
        var targetValue = event.currentTarget.name;

        if (!$A.util.isEmpty(targetID)) {
            component.set('v.samartBillingNumber', targetID);
            component.set('v.targetValue', targetValue);
            component.set('v.isReHidden', false);
            document.body.style = `overflow: hidden`;
        }
    },
    onClickSendTax: function (component, event, helper) {
        console.log('onClickSendTax');
        var billingDetailIDS = [];
        var countChk = 0;
        let billingDetailList = component.get("v.billingDetailList");
        console.log('billingDetailList ::: ', billingDetailList);
        let sendBillingDetailList = [];

        for (let billingDetail of billingDetailList) {
            if (billingDetail.IsChecked__c && ((billingDetail.Credit_Note__c && billingDetail.Credit_Note_Tax__c) || !billingDetail.Credit_Note__c)) {
                if(billingDetail.Billing__r.Invoice_Date__c != null && billingDetail.Billing__r.Invoice_Date__c != undefined){
                    let invoiceDate = new Date(billingDetail.Billing__r.Invoice_Date__c);
                    let invoiceMonth = invoiceDate.getMonth() + 1;
                    if(invoiceMonth != billingDetail.Billing__r.BillingMonth__c){
                        let toastEvent = $A.get("e.force:showToast");
                            toastEvent.setParams({
                                // 24.08.09 수정
                                // "title": 'Error',
                                // "message": 'InvoiceDate의 Month와 Billing Month가 다르면 발행 할 수 없습니다.',
                                // "type": 'Error'
                                "title": 'Warning',
                                "message": 'InvoiceDate의 Month와 Billing Month가 다르면 발행 할 수 없습니다.',
                                "type": 'Warning'
                            });
                            toastEvent.fire();
                        return;
                    }
                }else{
                    let invoiceDate = new Date();
                    let invoiceMonth = invoiceDate.getMonth() + 1;
                    if(invoiceMonth != billingDetail.Billing__r.BillingMonth__c){
                        let toastEvent = $A.get("e.force:showToast");
                            toastEvent.setParams({
                                // 24.08.09 수정
                                // "title": 'Error',
                                // "message": 'InvoiceDate의 Month와 Billing Month가 다르면 발행 할 수 없습니다.',
                                // "type": 'Error'
                                "title": 'Warning',
                                "message": 'InvoiceDate의 Month와 Billing Month가 다르면 발행 할 수 없습니다.',
                                "type": 'Warning'
                            });
                            toastEvent.fire();
                        return;
                    }
                }
                countChk++;
                
                billingDetailIDS.push(billingDetail.Id);
                sendBillingDetailList.push(billingDetail);
            }
        }

        if (countChk == 0) {
            // 24.08.09 수정
            // helper.showMessage("Please select items.", "error");
            helper.showMessage("Please select items.", "warning");
            return;
        }

        component.set('v.billingDetailIDS', billingDetailIDS);
        component.set('v.sendBillingDetailList',sendBillingDetailList);
        // console.log('sendBillingDetailList :: ', JSON.stringify(sendBillingDetailList,null,2));
        
        if (!$A.util.isEmpty(billingDetailIDS)) {
            component.set('v.isHidden', false);
            document.body.style = `overflow: hidden`;
        }
        component.set("v.selectedTotalCost", 0);
        component.set("v.selectedTotalRows", 0);
        component.set("v.selectedTotalAC", 0);
        component.set("v.selectedTotalBC", 0);
        component.set("v.selectedTotalMC", 0);
        console.log(' billingDetailIDS : ' + billingDetailIDS);

    },

    onClickCancelTax: function (component, event, helper) {
        console.log('onClickCancelTax');
        component.set("v.selectedTotalCost", 0);
        component.set("v.selectedTotalRows", 0);
        component.set("v.selectedTotalAC", 0);
        component.set("v.selectedTotalBC", 0);
        component.set("v.selectedTotalMC", 0);
        var billingDetailIDS = [];
        var countChk = 0;
        let billingDetailList = component.get("v.billingDetailList");
        for (let billingDetail of billingDetailList) {
            if (billingDetail.IsChecked__c) {
                countChk++;
                billingDetailIDS.push(billingDetail.Id);
            }
        }

        if (countChk == 0) {
            // 24.08.09 수정
            // helper.showMessage("Please select items.", "error");
            helper.showMessage("Please select items.", "warning");
            return;
        }

        if (billingDetailIDS.length > 1) {
            // 24.08.09 수정
            // helper.showMessage('Please select 1 item to cancel.');
            helper.showMessage('Please select 1 item to cancel.', 'warning');
            return;
        } else if (billingDetailIDS.length == 1) {
            component.set('v.billingDetailIDS', billingDetailIDS);
            helper.fetchData(component,'getBillingType',{bdIDS:billingDetailIDS})
            .then($A.getCallback(function(res){
                console.log('res :: ' , res);
                if(res != null){
                    component.set('v.options',res);
                    component.set('v.defaultOption','none');
                    console.log(component.get('v.options'));
                    component.set('v.isOpenPopUp', true);
                }
            })).catch($A.getCallback(function(error){
                console.log(error);
            }))

            console.log(' billingDetailIDS : ' + billingDetailIDS);
        } else {
            // 24.08.09 수정
            // helper.showMessage('Please select a item.');
            helper.showMessage('Please select a item.', 'warning');
        }
    },

    handleChange : function(component,event,helper){
        console.log('handleChange');
        var changeValue = event.getParam('value');
        component.set('v.samartBillingNumber', changeValue);
        console.log(changeValue);
    },

    doNext : function(component, event, helper){
        console.log('doNext');
        var billingDetailIDS = component.get('v.billingDetailIDS');
        let getOption = component.get('v.defaultOption');
        console.log('getOption:: ', getOption);
        if(getOption == undefined || getOption == '' || getOption == null || getOption == 'none'){
            let toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    // 24.08.09 수정
                    // "title": 'Error',
                    // "message": '양자 또는 위수탁을 선택하여 주세요.',
                    // "type": 'Error'
                    "title": 'Warning',
                    "message": 'Please select a item.',
                    "type": 'Warning'
                });
                toastEvent.fire();
            return;
        }else{
            component.set('v.isOpenPopUp', false);
            if (!$A.util.isEmpty(billingDetailIDS)) {
                console.log('123');
                component.set('v.isCancelHidden', false);
                document.body.style = `overflow: hidden`;
            }
        }
    },

    handleClose : function(component, event, helper){
        console.log('handleClose');
        component.set('v.options',[]);
        // component.set('v.defaultOption','none');
        component.set('v.isOpenPopUp', false);
    },

    onAllCheck: function (component, event, helper) {
        console.log('onAllCheck');
        const allCheckObj = event.getSource().get('v.value');
        let billingDetailList = component.get("v.billingDetailList");

        let selectedTotalCost = component.get("v.selectedTotalCost");
        let selectedTotalRows = component.get("v.selectedTotalRows");
        let selectedTotalAC = component.get("v.selectedTotalAC");
        let selectedTotalBC = component.get("v.selectedTotalBC");
        let selectedTotalMC = component.get("v.selectedTotalMC");


        selectedTotalCost = 0;
        selectedTotalRows = 0;
        selectedTotalAC = 0;
        selectedTotalBC = 0;
        selectedTotalMC = 0;

        if ($A.util.isEmpty(billingDetailList)) {
            return;
        }

        for (let billingDetail of billingDetailList) {
            if( !billingDetail.Credit_Note__c && (billingDetail.MediaPlan__r.IsMerged__c && !billingDetail.IsMerged__c)){
                continue;
            }
            billingDetail.IsChecked__c = allCheckObj;
        }
        console.log(billingDetailList);

        for (let billingDetails of billingDetailList) {
            if (billingDetails.IsChecked__c) {
                selectedTotalCost += billingDetails.Billing_CTC__c;
                selectedTotalAC += billingDetails.AgencyCommissionForBilling__c;
                selectedTotalBC += billingDetails.BillingCost__c;
                selectedTotalMC += billingDetails.MediaCommissionForBilling__c;
                selectedTotalRows += 1;
            }
            // else {
            //     if (selectedTotalCost > 0) {
            //         selectedTotalCost -= billingDetails.Billing_CTC__c;
            //     }
            //     if (selectedTotalRows > 0) {
            //         selectedTotalRows -= 1;
            //     }
            // }
        }
        component.set("v.selectedTotalCost", selectedTotalCost);
        component.set("v.selectedTotalRows", selectedTotalRows);
        component.set("v.selectedTotalAC", selectedTotalAC);
        component.set("v.selectedTotalBC", selectedTotalBC);
        component.set("v.selectedTotalMC", selectedTotalMC);
        component.set("v.billingDetailList", billingDetailList);
    },
    handleBillingCost: function (component, event, helper) {
        console.log('handleBillingCost');
        let billingDetailList = component.get('v.billingDetailList');
        const idx = event.getSource().get('v.name');
        let billingDetail = billingDetailList[idx];
        const name = billingDetail.Name;
        if (Math.abs(billingDetail.BillingCost__c) > Math.abs(billingDetail.ActualCost__c) && !billingDetail.Credit_Note__c) {
            // 24.08.09 수정
            // helper.showMessage('[' + name + ']  Billing Cost cannot be greater than the Actual Cost.', 'error');
            helper.showMessage('[' + name + ']  Billing Cost cannot be greater than the Actual Cost.', 'warning');
            return;
        }
        if (!billingDetail.Credit_Note__c) {
            // 2023-10-14
            helper.autoBillingMCAmount(billingDetail);
            // helper.autoBillingACAmount(billingDetail);
        }
        // component.set("v.selectedTotalCost", selectedTotalCost);
        // component.set("v.selectedTotalRows", selectedTotalRows);
        // component.set('v.billingDetailList', billingDetailList);
    },
    handleAgencyCommissionForBill: function (component, event, helper) {
        console.log('handleAgencyCommissionForBill');
        let billingDetailList = component.get('v.billingDetailList');
        const idx = event.getSource().get('v.name');
        let billingDetail = billingDetailList[idx];
        const name = billingDetail.Name;
        if (billingDetail.AgencyCommissionForBilling__c > billingDetail.AgencyCommissionForActual__c && !billingDetail.Credit_Note__c) {
            // 24.08.09 수정
            // helper.showMessage('[' + name + ']  Agency Commission For Bill cannot be greater than the Agency Commission.', 'error');
            helper.showMessage('[' + name + ']  Agency Commission For Bill cannot be greater than the Agency Commission.', 'warning');
            return;
        }
    },
    handleACAmount: function (component, event, helper) {
        console.log('handleACAmount');
        let billingDetailList = component.get('v.billingDetailList');
        const idx = event.getSource().get('v.name');
        let billingDetail = billingDetailList[idx];
        const name = billingDetail.Name;
        if (billingDetail.AgencyCommissionForBilling__c > billingDetail.AgencyCommissionForActual__c && !billingDetail.Credit_Note__c) {
            // 24.08.09 수정
            // helper.showMessage('[' + name + ']  Billing Agency Commission cannot be greater than the Actual Agency Commission.', 'error');
            helper.showMessage('[' + name + ']  Billing Agency Commission cannot be greater than the Actual Agency Commission.', 'warning');
            return;
        }
    },
    handleMCAmount: function (component, event, helper) {
        console.log('handleMCAmount');
        let billingDetailList = component.get('v.billingDetailList');
        const idx = event.getSource().get('v.name');
        let billingDetail = billingDetailList[idx];
        const name = billingDetail.Name;
        if (billingDetail.MediaCommissionForBilling__c > billingDetail.MediaCommissionForActual__c && !billingDetail.Credit_Note__c) {
            // 24.08.09 수정
            // helper.showMessage('[' + name + ']  Billing Media Commission cannot be greater than the Actual Media Commission.', 'error');
            helper.showMessage('[' + name + ']  Billing Media Commission cannot be greater than the Actual Media Commission.', 'warning');
            return;
        }
    },

    addLine: function (component, event, helper) {
        console.log('addLine');
        let billingDetailList = component.get("v.billingDetailList");
        var newBillingDetailList = [];
        var countChk = 0;
        for (let billingDetail of billingDetailList) {
            newBillingDetailList.push(billingDetail);
            if (billingDetail.IsChecked__c) {
                countChk++;

                // 2023-10-11
                // if(billingDetail.MediaType__c.includes('Fee')){
                //     helper.showMessage("Fee cannot generate Credit Note.", "error");
                //     return;
                // }
                //component.set('v.billingDetail', billingDetail);
                // var addBillingDetail = component.get('v.billingDetail');
                // addBillingDetail = billingDetail;
                // addBillingDetail.IsChecked__c = false;
                // addBillingDetail.credit_Note__c = true;
                //component.set('v.billingDetail', null);
                // billingDetail.InvoiceDescription__c
                var obj = {
                    Billing__c: billingDetail.Billing__c,
                    Billing__r: billingDetail.Billing__r,
                    IsChecked__c: false,
                    Name: billingDetail.Name + '_Credit',
                    StartDate__c: billingDetail.StartDate__c,
                    EndDate__c: billingDetail.EndDate__c,
                    ActualCost__c: 0,
                    AgencyCommissionForActual__c: 0,
                    MediaCommissionForActual__c: 0,
                    BillingCost__c: 0,
                    AgencyCommissionForBilling__c: 0,
                    MediaCommissionForBilling__c: 0,
                    InvoiceDescription__c: 'Credit Note',
                    IO__c: null,
                    Agency__c: billingDetail.Agency__c,
                    Team__c: billingDetail.Team__c,
                    ClientName__c: billingDetail.ClientName__c,
                    BillingType__c: billingDetail.BillingType__c,
                    MediaPlan__c: billingDetail.MediaPlan__c,
                    MediaPlan__r: billingDetail.MediaPlan__r,
                    MediaPlanDetail__c: billingDetail.MediaPlanDetail__c,
                    MediaPlanDetail__r: billingDetail.MediaPlanDetail__r,
                    PO_Number__c: billingDetail.PO_Number__c,
                    FM_Vendor__c: billingDetail.FM_Vendor__c,
                    Vendor_Name__c: billingDetail.Vendor_Name__c,
                    MediaType__c: billingDetail.MediaType__c,
                    FM_Media__c: billingDetail.FM_Media__c,
                    Media_Name__c: billingDetail.Media_Name__c,
                    Media_Name_MSA__c : billingDetail.MediaPlanDetail__r.Media_Name_MSA__c,
                    FM_Brand__c: billingDetail.FM_Brand__c,
                    Brand_Name__c: billingDetail.Brand_Name__c,
                    Credit_Note__c: true,
                    ACBillingTypeFinal__c: '',
                    ACBillingNumberFinal__c: '',
                    MCBillingTypeFinal__c: '',
                    MCBillingNumberFinal__c: '',
                    GCBillingTypeFinal__c: '',
                    GCBillingNumberFinal__c: '',
                    ACBillingNumber__c: '',
                    MCBillingNumber__c: '',
                    GCBillingNumber__c: '',
                    ACBillingType__c: '',
                    MCBillingType__c: '',
                    GCBillingType__c: '',
                };
                newBillingDetailList.push(obj);
            }
        }

        if (countChk == 0) {
            // 24.08.09 수정
            // helper.showMessage("Please select items.", "error");
            helper.showMessage("Please select items.", "warning");
            return;
        }
        component.set("v.billingDetailList", newBillingDetailList);
        // helper.sortBy(component, newBillingDetailList, "Media_Name__c");
    },

    createObj: function (billingDetail) {
        console.log('createObj');
        console.log('add1');
        var obj = new Object();
        console.log('add2');
        obj.Id = billingDetail.Id;
        obj.IsChecked__c = false;
        obj.Name = billingDetail.Name + '_Credit';
        obj.StartDate__c = billingDetail.StartDate__c;
        obj.EndDate__c = billingDetail.EndDate__c;
        obj.ActualCost__c = billingDetail.ActualCost__c;
        obj.AgencyCommissionForActual__c = billingDetail.AgencyCommissionForActual__c;
        obj.MediaCommissionForActual__c = billingDetail.MediaCommissionForActual__c;
        obj.InvoiceDescription__c = billingDetail.InvoiceDescription__c;
        obj.IO__c = null;
        obj.Agency__c = billingDetail.Agency__c;
        obj.Team__c = billingDetail.Team__c;
        obj.BillingType__c = billingDetail.BillingType__c;
        obj.Credit_Note__c = true;
        obj.MediaPlanDetail__c = billingDetail.MediaPlanDetail__c;
        obj.PO_Number__c = billingDetail.PO_Number__c;

        return obj;
    },


    openFileView: function (component, event, helper) {
        console.log('openFileView');

        let documentId = event.getSource().get('v.name');

        $A.get('e.lightning:openFiles').fire({
            recordIds: [documentId]
        });
    },

    handleCmpEvent: function (component, event, helper) {
        console.log('handleCmpEvent');
        var message = event.getParam("message");
        console.log(" message : ", message);
        component.set("v.billingDetailIDS", '');
        component.set("v.isAllCheck", false);
        document.body.style = `overflow: auto`;
        // billingDetailList
        // const allCheckObj = event.getSource().get('v.value');
        let billingDetailList = component.get("v.billingDetailList");
        for (let billingDetail of billingDetailList) {
            billingDetail.IsChecked__c = false;
        }
        component.set("v.billingDetailList", billingDetailList);

        // スピナー
        helper.spinnerToggle(component);
        let isOrderBy = '';
        if(component.get('v.isOrderBy') != undefined && component.get('v.isOrderBy') != null && component.get('v.isOrderBy') != ''){
            isOrderBy = component.get('v.isOrderBy');
        }
        // 請求明細を取得する
        var action = component.get("c.getBillingDetailsSort");
        action.setParams({
            "billingId": component.get("v.recordId"), isOrderBy:isOrderBy
        });
        action.setCallback(this, function (res) {
            var state = res.getState();
            if (state == "SUCCESS") {
                var billDetails = res.getReturnValue();
                helper.sortBy(component, billDetails, "MediaPlanDetail__c");
                //component.set("v.billingDetailList", res.getReturnValue());
            } else if (state === "ERROR") {
                var proxy = res.getError();
                var errorMessage = JSON.stringify(proxy[0].message);
                let toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": 'Error',
                    "message": errorMessage,
                    "type": 'Error'
                });
                toastEvent.fire();
                $A.log("callback error", res.getError());
            }
            // スピナー
            helper.spinnerToggle(component);
        });
        $A.enqueueAction(action);
    },

    // checkItem: function (component, event, helper) {
    //     console.log('checkItem 1');
    //     const CheckObj = event.getSource().get('v.value');
    //     console.log('csdf ' + CheckObj);
    //     if (CheckObj) {

    //     } else {
    //         component.find('allCheck').set("v.value", false);
    //     }
    // },

    // checkItem: function (component, event, helper) {
    //     console.log('checkItem 2');
    //     document.querySelector('#sendTaxBtn').addEventListener('click', function () {
    //         const ResendModalOpened = ('.cBillingReSendModal').display = 'block';
    //         if (ResendModalOpened) {
    //             Window.scrollto(100, 100);
    //         }
    //     })
    // },

    checkItem: function (component, event, helper) {
        console.log('checkItem');
        const billingDetailIdx = event.getSource().get("v.name");
        const checkVal = event.getSource().get('v.value');

        let selectedTotalCost = component.get("v.selectedTotalCost");
        let selectedTotalRows = component.get("v.selectedTotalRows");
        let selectedTotalAC = component.get("v.selectedTotalAC");
        let selectedTotalBC = component.get("v.selectedTotalBC");
        let selectedTotalMC = component.get("v.selectedTotalMC");

        let billingDetails = component.get("v.billingDetailList");
        if ($A.util.isEmpty(billingDetails)) {
            return;
        }

        if (checkVal) {
            selectedTotalCost += billingDetails[billingDetailIdx].Billing_CTC__c;
            selectedTotalAC += billingDetails[billingDetailIdx].AgencyCommissionForBilling__c;
            selectedTotalMC += billingDetails[billingDetailIdx].MediaCommissionForBilling__c;
            selectedTotalBC += billingDetails[billingDetailIdx].BillingCost__c;
            selectedTotalRows += 1;
        } else {
            selectedTotalCost -= billingDetails[billingDetailIdx].Billing_CTC__c;
            selectedTotalAC -= billingDetails[billingDetailIdx].AgencyCommissionForBilling__c;
            selectedTotalMC -= billingDetails[billingDetailIdx].MediaCommissionForBilling__c;
            selectedTotalBC -= billingDetails[billingDetailIdx].BillingCost__c;
            if (selectedTotalRows > 0) {
                selectedTotalRows -= 1;
            }
        }
        component.set("v.selectedTotalCost", selectedTotalCost);
        component.set("v.selectedTotalRows", selectedTotalRows);
        component.set("v.selectedTotalAC", selectedTotalAC);
        component.set("v.selectedTotalBC", selectedTotalBC);
        component.set("v.selectedTotalMC", selectedTotalMC);

        // if (!mediaPlanList[recordIdx].IsChecked__c){
        //     mediaPlanList[recordIdx].IsChecked__c = true;
        // }
        component.set("v.billingDetailList", billingDetails);
        component.find('isAllCheck').set('v.value', false);

        document.querySelector('billingDetailTable a').addEventListener('click', function () {
            const resendModal = document.querySelector('.cBillingReSendModal');
            if (resendModal.style.display = 'block') {
                window.scrollTo(100, 100);
            }
        });
    },

    changeActualCost: function (component, event, helper) {
        console.log('changeActualCost');
        // only media type digital
        const idx = event.getSource().get('v.name');
        const billingDetailIdx = idx;

        let temp = component.get('v.billingDetailList');

        let billingDetailObj = temp[billingDetailIdx];

        let planTotalActualCost = component.get('v.planTotalActualCost');
        let bdTotalActualCost = 0;

        for(let obj of temp){
            if(!obj.Credit_Note__c && (obj.MediaPlan__r.IsMerged__c && !obj.IsMerged__c || !obj.MediaPlan__r.IsMerged__c && !obj.IsMerged__c)){
                bdTotalActualCost += obj.ActualCost__c;
            }
        }

        if(bdTotalActualCost > planTotalActualCost){
            // 24.08.09 수정
            // helper.showMessage("Actual Cost cannot be greater than Plan Cost.", 'error');
            helper.showMessage("Actual Cost cannot be greater than Plan Cost.", 'warning');
            return;
        }
        // New_Actual_Cost__c, New_AC_Amount_For_Actual__c, New_MC_Amount_For_Actual__c,
        billingDetailObj.BillingCost__c = billingDetailObj.ActualCost__c;
        billingDetailObj.New_Actual_Cost__c = billingDetailObj.ActualCost__c;
        if(billingDetailObj.MediaPlan__r.AC__c != 0){
            billingDetailObj.AgencyCommissionForActual__c = Math.round(billingDetailObj.ActualCost__c * (billingDetailObj.MediaPlan__r.AC__c / 100));
            billingDetailObj.AgencyCommissionForBilling__c = billingDetailObj.AgencyCommissionForActual__c;
            billingDetailObj.New_AC_Amount_For_Actual__c = billingDetailObj.AgencyCommissionForActual__c;
        }

        component.set('v.billingDetailList', temp);
        // }
    },
    changeActualAgencyCommission: function (component, event, helper) {
        console.log('changeActualAgencyCommission');
        // only media type digital
        const idx = event.getSource().get('v.name');
        const billingDetailIdx = idx;

        let temp = component.get('v.billingDetailList');
        let billingDetailObj = temp[billingDetailIdx];
        let planTotalAgencyCommission = component.get('v.planTotalAgencyCommission');
        let bdTotalAgencyCommission = 0;
        
        if(!billingDetailObj.Media_Name__c.includes('FEES') && billingDetailObj.AgencyCommissionForActual__c > billingDetailObj.ActualCost__c && !billingDetailObj.Billing__r.BillingClient__r.OverActualCost__c){
            if(billingDetailObj.MediaPlan__r.MediaSubtype__c != 'fee'){
                if(billingDetailObj.MediaPlan__r.Media__r.Media_Type__r.ViewType__c == 'Traditional' && (billingDetailObj.MediaPlan__r.GrossCost__c == undefined || billingDetailObj.MediaPlan__r.GrossCost__c == null || billingDetailObj.MediaPlan__r.GrossCost__c == 0) && billingDetailObj.MediaPlan__r.AgencyCommission__c > 0){

                }else if(!billingDetailObj.Credit_Note__c){
                    // 24.08.09 수정
                    // helper.showMessage("Agency Commission cannot be greater than Actual Cost.", 'error');
                    helper.showMessage("Agency Commission cannot be greater than Actual Cost.", 'warning');
                    return;
                }
            }
        }
        // if (billingDetailObj.IsDigital__c) {
        billingDetailObj.AgencyCommissionForBilling__c = billingDetailObj.AgencyCommissionForActual__c;
        billingDetailObj.New_AC_Amount_For_Actual__c = billingDetailObj.AgencyCommissionForActual__c;
        component.set('v.billingDetailList', temp);
        // }
    },

    handleOrderChange : function(component, event, helper){
        console.log('handleOrderChange');
        const idx = event.getSource().get('v.name');
        console.log(event.getSource().get('v.name'));
        console.log(event.getSource().get('v.value'));
        const billingDetailIdx = idx;
        let temp = component.get('v.billingDetailList');
        let billingDetailObj = temp[billingDetailIdx];
        billingDetailObj.Row_Order__c = event.getSource().get('v.value');
        component.set('v.billingDetailList', temp);

    },

    changeActualMediaCommission: function (component, event, helper) {
        console.log('changeActualMediaCommission');
        // only media type digital
        const idx = event.getSource().get('v.name');
        const billingDetailIdx = idx;

        let temp = component.get('v.billingDetailList');
        let billingDetailObj = temp[billingDetailIdx];
        // let planTotalMediaCommission = component.get('v.planTotalMediaCommission');
        // let bdTotalMediaCommission = 0;

        // for(let obj of temp){
        //     if(!obj.Credit_Note__c && (obj.MediaPlan__r.IsMerged__c && !obj.IsMerged__c || !obj.MediaPlan__r.IsMerged__c && !obj.IsMerged__c)){
        //         bdTotalMediaCommission += obj.MediaCommissionForActual__c;
        //     }
        // }
        // if(bdTotalMediaCommission > planTotalMediaCommission){
        //     helper.showMessage("Media Commission cannot be greater than Plan Media Commission.", 'error');
        //     return;
        // }
        // if (billingDetailObj.IsDigital__c) {
        billingDetailObj.MediaCommissionForBilling__c = billingDetailObj.MediaCommissionForActual__c;
        billingDetailObj.New_MC_Amount_For_Actual__c = billingDetailObj.MediaCommissionForActual__c;
        component.set('v.billingDetailList', temp);
        // }
    },
    calculateWidth: function (component, event, helper) {
        console.log('calculateWidth');
        let childObj = event.target
        let parObj = childObj.parentNode;
        while (parObj.tagName != 'TH') {
            parObj = parObj.parentNode;
        }
        let mouseStart = event.clientX;
        component.set("v.mouseStart", mouseStart);
        component.set("v.oldWidth", parObj.offsetWidth);
    },
    setNewWidth: function (component, event, helper) {
        console.log('setNewWidth');
        let childObj = event.target
        let parObj = childObj.parentNode;
        while (parObj.tagName != 'TH') {
            parObj = parObj.parentNode;
        }
        let mouseStart = component.get("v.mouseStart");
        let oldWidth = component.get("v.oldWidth");
        let newWidth = event.clientX - parseFloat(mouseStart) + parseFloat(oldWidth);
        if(150 > newWidth){
            return;
        }
        parObj.style.width = newWidth + 'px';
    },
    setColumnWidth: function (component, event, helper) {
        console.log('setColumnWidth');
        let childObj = event.target
        let parObj = childObj.parentNode;
        while (parObj.tagName != 'TH') {
            parObj = parObj.parentNode;
        }
        console.log(parObj.style.width);
    },
    handleCreditNoteTax: function (component, event, helper) {
        console.log('handleCreditNoteTax');
    },

    handleMediaPlanSort: function (component, event, helper) {
        console.log('handleMediaPlanSort');
        var sort = component.get('v.sortMediaPlan');
        var bdList = component.get('v.billingDetailList');
        var creditNotes = [];

        for (var detail of bdList) {
            if (detail.Credit_Note__c) {
                creditNotes.push(detail);
            }
        }

        bdList = bdList.filter(function(detail) {
            return !detail.Credit_Note__c;
        });

        if(sort){
            component.set('v.sortMediaPlan', false);
            bdList.sort(function(a, b){
                if (a.Credit_Note__c && !b.Credit_Note__c) {
                    return 1;
                } else if (!a.Credit_Note__c && b.Credit_Note__c) {
                    return -1;
                } else {
                    return b.MediaPlan__r.Name.localeCompare(a.MediaPlan__r.Name);
                }
            });
        }else{
            component.set('v.sortMediaPlan', true);
            bdList.sort(function(a, b){
                if (a.Credit_Note__c && !b.Credit_Note__c) {
                    return 1;
                } else if (!a.Credit_Note__c && b.Credit_Note__c) {
                    return -1;
                } else {
                    return a.MediaPlan__r.Name.localeCompare(b.MediaPlan__r.Name);
                }
            });
        }

        // Credit Note를 추가
        for (var i = 0; i < creditNotes.length; i++) {
            var currentCreditNote = creditNotes[i];
            // creditNotes의 MediaPlanDetail__c 값이 bdList에 있는지 확인
            var existingIndex = bdList.findIndex(function(detail) {
                return detail.MediaPlanDetail__c === currentCreditNote.MediaPlanDetail__c;
            });
            // bdList에 있다면 해당 위치 바로 아래에 creditNotes 추가
            if (existingIndex !== -1) {
                bdList.splice(existingIndex + 1, 0, currentCreditNote);
            }
        }
        component.set('v.billingDetailList', bdList);
    },

    handlebillingDetailSort: function (component, event, helper) {
        console.log('handlebillingDetailSort');
        var sort = component.get('v.sortDetailNo');
        var bdList = component.get('v.billingDetailList');
        var creditNotes = [];

        for (var detail of bdList) {
            if (detail.Credit_Note__c) {
                creditNotes.push(detail);
            }
        }

        bdList = bdList.filter(function(detail) {
            return !detail.Credit_Note__c;
        });

        if(sort){
            component.set('v.sortDetailNo', false);
            bdList.sort(function(a, b){
                if (a.Credit_Note__c && !b.Credit_Note__c) {
                    return 1;
                } else if (!a.Credit_Note__c && b.Credit_Note__c) {
                    return -1;
                } else {
                    return b.Name.localeCompare(a.Name);
                }
            });
        }else{
            component.set('v.sortDetailNo', true);
            bdList.sort(function(a, b){
                if (a.Credit_Note__c && !b.Credit_Note__c) {
                    return 1;
                } else if (!a.Credit_Note__c && b.Credit_Note__c) {
                    return -1;
                } else {
                    return a.Name.localeCompare(b.Name);
                }
            });
        }

        // Credit Note를 추가
        for (var i = 0; i < creditNotes.length; i++) {
            var currentCreditNote = creditNotes[i];
            // creditNotes의 MediaPlanDetail__c 값이 bdList에 있는지 확인
            var existingIndex = bdList.findIndex(function(detail) {
                return detail.MediaPlanDetail__c === currentCreditNote.MediaPlanDetail__c;
            });
            // bdList에 있다면 해당 위치 바로 아래에 creditNotes 추가
            if (existingIndex !== -1) {
                bdList.splice(existingIndex + 1, 0, currentCreditNote);
            }
        }
        component.set('v.billingDetailList', bdList);
    },

    handleStartDateSort: function (component, event, helper) {
        console.log('handleStartDateSort');
        var sort = component.get('v.sortStartDate');
        var bdList = component.get('v.billingDetailList');
        var creditNotes = [];

        for (var detail of bdList) {
            if (detail.Credit_Note__c) {
                creditNotes.push(detail);
            }
        }

        bdList = bdList.filter(function(detail) {
            return !detail.Credit_Note__c;
        });

        if(sort){
            component.set('v.sortStartDate', false);
            bdList.sort(function(a, b){
                if (a.Credit_Note__c && !b.Credit_Note__c) {
                    return 1;
                } else if (!a.Credit_Note__c && b.Credit_Note__c) {
                    return -1;
                } else {
                    return b.StartDate__c.localeCompare(a.StartDate__c);
                }
            });
        }else{
            component.set('v.sortStartDate', true);
            bdList.sort(function(a, b){
                if (a.Credit_Note__c && !b.Credit_Note__c) {
                    return 1;
                } else if (!a.Credit_Note__c && b.Credit_Note__c) {
                    return -1;
                } else {
                    return a.StartDate__c.localeCompare(b.StartDate__c);
                }
            });
        }

        // Credit Note를 추가
        for (var i = 0; i < creditNotes.length; i++) {
            var currentCreditNote = creditNotes[i];
            // creditNotes의 MediaPlanDetail__c 값이 bdList에 있는지 확인
            var existingIndex = bdList.findIndex(function(detail) {
                return detail.MediaPlanDetail__c === currentCreditNote.MediaPlanDetail__c;
            });
            // bdList에 있다면 해당 위치 바로 아래에 creditNotes 추가
            if (existingIndex !== -1) {
                bdList.splice(existingIndex + 1, 0, currentCreditNote);
            }
        }
        component.set('v.billingDetailList', bdList);
    },

    handleEndDateSort: function (component, event, helper) {
        console.log('handleEndDateSort');
        var sort = component.get('v.sortEndDate');
        var bdList = component.get('v.billingDetailList');
        var creditNotes = [];

        for (var detail of bdList) {
            if (detail.Credit_Note__c) {
                creditNotes.push(detail);
            }
        }

        bdList = bdList.filter(function(detail) {
            return !detail.Credit_Note__c;
        });

        if(sort){
            component.set('v.sortEndDate', false);
            bdList.sort(function(a, b){
                if (a.Credit_Note__c && !b.Credit_Note__c) {
                    return 1;
                } else if (!a.Credit_Note__c && b.Credit_Note__c) {
                    return -1;
                } else {
                    return b.EndDate__c.localeCompare(a.EndDate__c);
                }
            });
        }else{
            component.set('v.sortEndDate', true);
            bdList.sort(function(a, b){
                if (a.Credit_Note__c && !b.Credit_Note__c) {
                    return 1;
                } else if (!a.Credit_Note__c && b.Credit_Note__c) {
                    return -1;
                } else {
                    return a.EndDate__c.localeCompare(b.EndDate__c);
                }
            });
        }
        // Credit Note를 추가
        for (var i = 0; i < creditNotes.length; i++) {
            var currentCreditNote = creditNotes[i];
            // creditNotes의 MediaPlanDetail__c 값이 bdList에 있는지 확인
            var existingIndex = bdList.findIndex(function(detail) {
                return detail.MediaPlanDetail__c === currentCreditNote.MediaPlanDetail__c;
            });
            // bdList에 있다면 해당 위치 바로 아래에 creditNotes 추가
            if (existingIndex !== -1) {
                bdList.splice(existingIndex + 1, 0, currentCreditNote);
            }
        }
        component.set('v.billingDetailList', bdList);
    },

    handleActualCostSort: function (component, event, helper) {
        console.log('handleActualCostSort');
        var sort = component.get('v.sortActualCost');
        var bdList = component.get('v.billingDetailList');
        var creditNotes = [];

        for (var detail of bdList) {
            if (detail.Credit_Note__c) {
                creditNotes.push(detail);
            }
        }

        bdList = bdList.filter(function(detail) {
            return !detail.Credit_Note__c;
        });

        if (sort) {
            component.set('v.sortActualCost', false);
            bdList.sort(function(a, b) {
                if (a.Credit_Note__c && !b.Credit_Note__c) {
                    return 1;
                } else if (!a.Credit_Note__c && b.Credit_Note__c) {
                    return -1;
                } else {
                    return b.ActualCost__c - a.ActualCost__c;
                }
            });
        } else {
            component.set('v.sortActualCost', true);
            bdList.sort(function(a, b) {
                if (a.Credit_Note__c && !b.Credit_Note__c) {
                    return 1;
                } else if (!a.Credit_Note__c && b.Credit_Note__c) {
                    return -1;
                } else {
                    return a.ActualCost__c - b.ActualCost__c;
                }
            });
        }
        // Credit Note를 추가
        for (var i = 0; i < creditNotes.length; i++) {
            var currentCreditNote = creditNotes[i];
            // creditNotes의 MediaPlanDetail__c 값이 bdList에 있는지 확인
            var existingIndex = bdList.findIndex(function(detail) {
                return detail.MediaPlanDetail__c === currentCreditNote.MediaPlanDetail__c;
            });
            // bdList에 있다면 해당 위치 바로 아래에 creditNotes 추가
            if (existingIndex !== -1) {
                bdList.splice(existingIndex + 1, 0, currentCreditNote);
            }
        }
        component.set('v.billingDetailList', bdList);

    },

    handleBillingCTCSort: function (component, event, helper) {
        console.log('handleBillingCTCSort');
        var sort = component.get('v.sortBillingCTC');
        var bdList = component.get('v.billingDetailList');
        var creditNotes = [];

        for (var detail of bdList) {
            if (detail.Credit_Note__c) {
                creditNotes.push(detail);
            }
        }

        bdList = bdList.filter(function(detail) {
            return !detail.Credit_Note__c;
        });

        if(sort){
            component.set('v.sortBillingCTC', false);
            bdList.sort(function(a, b){
                if (a.Credit_Note__c && !b.Credit_Note__c) {
                    return 1;
                } else if (!a.Credit_Note__c && b.Credit_Note__c) {
                    return -1;
                } else {
                    return b.Billing_CTC__c - a.Billing_CTC__c;
                }
            });
        } else {
            component.set('v.sortBillingCTC', true);
            bdList.sort(function(a, b){
                if (a.Credit_Note__c && !b.Credit_Note__c) {
                    return 1;
                } else if (!a.Credit_Note__c && b.Credit_Note__c) {
                    return -1;
                } else {
                    return a.Billing_CTC__c - b.Billing_CTC__c;
                }
            });
        }

        // Credit Note를 추가
        for (var i = 0; i < creditNotes.length; i++) {
            var currentCreditNote = creditNotes[i];
            // creditNotes의 MediaPlanDetail__c 값이 bdList에 있는지 확인
            var existingIndex = bdList.findIndex(function(detail) {
                return detail.MediaPlanDetail__c === currentCreditNote.MediaPlanDetail__c;
            });
            // bdList에 있다면 해당 위치 바로 아래에 creditNotes 추가
            if (existingIndex !== -1) {
                bdList.splice(existingIndex + 1, 0, currentCreditNote);
            }
        }
        component.set('v.billingDetailList', bdList);
    },

    handleInvoiceRemarkSort: function (component, event, helper) {
        console.log('handleInvoiceRemarkSort');
        var sort = component.get('v.sortInvoiceRemark');
        var bdList = component.get('v.billingDetailList');
        var creditNotes = [];

        for (var detail of bdList) {
            if (detail.Credit_Note__c) {
                creditNotes.push(detail);
            }
        }

        bdList = bdList.filter(function(detail) {
            return !detail.Credit_Note__c;
        });

        if(sort){
            component.set('v.sortInvoiceRemark', false);
            bdList.sort(function(a, b){
                if (a.Credit_Note__c && !b.Credit_Note__c) {
                    return 1;
                } else if (!a.Credit_Note__c && b.Credit_Note__c) {
                    return -1;
                } else {
                    return b.InvoiceDescription__c.localeCompare(a.InvoiceDescription__c);
                }
            });
        }else{
            component.set('v.sortInvoiceRemark', true);
            bdList.sort(function(a, b){
                if (a.Credit_Note__c && !b.Credit_Note__c) {
                    return 1;
                } else if (!a.Credit_Note__c && b.Credit_Note__c) {
                    return -1;
                } else {
                    return a.InvoiceDescription__c.localeCompare(b.InvoiceDescription__c);
                }
            });
        }

        // Credit Note를 추가
        for (var i = 0; i < creditNotes.length; i++) {
            var currentCreditNote = creditNotes[i];
            // creditNotes의 MediaPlanDetail__c 값이 bdList에 있는지 확인
            var existingIndex = bdList.findIndex(function(detail) {
                return detail.MediaPlanDetail__c === currentCreditNote.MediaPlanDetail__c;
            });
            // bdList에 있다면 해당 위치 바로 아래에 creditNotes 추가
            if (existingIndex !== -1) {
                bdList.splice(existingIndex + 1, 0, currentCreditNote);
            }
        }
        component.set('v.billingDetailList', bdList);
    },

    handleMediaPlanDetailSort: function (component, event, helper) {
        console.log('handleMediaPlanDetailSort');
        var sort = component.get('v.sortMediaPlanDetail');
        var bdList = component.get('v.billingDetailList');
        var creditNotes = [];

        for (var detail of bdList) {
            if (detail.Credit_Note__c) {
                creditNotes.push(detail);
            }
        }

        bdList = bdList.filter(function(detail) {
            return !detail.Credit_Note__c;
        });

        if(sort){
            component.set('v.sortMediaPlanDetail', false);
            bdList.sort(function(a, b){
                if (a.Credit_Note__c && !b.Credit_Note__c) {
                    return 1;
                } else if (!a.Credit_Note__c && b.Credit_Note__c) {
                    return -1;
                } else {
                    return b.MediaPlanDetail__r.Name.localeCompare(a.MediaPlanDetail__r.Name);
                }
            });
        }else{
            component.set('v.sortMediaPlanDetail', true);
            bdList.sort(function(a, b){
                if (a.Credit_Note__c && !b.Credit_Note__c) {
                    return 1;
                } else if (!a.Credit_Note__c && b.Credit_Note__c) {
                    return -1;
                } else {
                    return a.MediaPlanDetail__r.Name.localeCompare(b.MediaPlanDetail__r.Name);
                }
            });
        }

        // Credit Note를 추가
        for (var i = 0; i < creditNotes.length; i++) {
            var currentCreditNote = creditNotes[i];
            // creditNotes의 MediaPlanDetail__c 값이 bdList에 있는지 확인
            var existingIndex = bdList.findIndex(function(detail) {
                return detail.MediaPlanDetail__c === currentCreditNote.MediaPlanDetail__c;
            });
            // bdList에 있다면 해당 위치 바로 아래에 creditNotes 추가
            if (existingIndex !== -1) {
                bdList.splice(existingIndex + 1, 0, currentCreditNote);
            }
        }
        component.set('v.billingDetailList', bdList);
    },

    doSorting : function(component, event, helper){
        console.log('doSorting');
        let sortList = component.get('v.sortList');
        sortList.push(
            {'label':'Credit Note Tax','value':'Credit_Note__c'},
            {'label':'Tax Billing Type','value':'MediaPlanDetail__r.TaxBillingType__c'},
            {'label':'BillingDetail No','value':'Name'},
            {'label':'Product','value':'Brand_Name__c'},
            {'label':'PO Number','value':'PO_Number__c'},
            {'label':'Media Type','value':'MediaType__c'},
            {'label':'Media','value':'Media_Name__c'},
            {'label':'Vendor','value':'Vendor_Name__c'},
            {'label':'Start Date','value':'StartDate__c'},
            {'label':'End Date','value':'EndDate__c'},
            {'label':'Actual Cost','value':'ActualCost__c'},
            {'label':'Actual Agency Commission','value':'AgencyCommissionForActual__c'},
            {'label':'Billing Cost','value':'BillingCost__c'},
            {'label':'Billing Agency Commission','value':'AgencyCommissionForBilling__c'},
            {'label':'Actual MC Amount','value':'MediaCommissionForActual__c'},
            {'label':'Billing MC Amount','value':'MediaCommissionForBilling__c'},
            {'label':'Invoice Remark','value':'InvoiceDescription__c'},
            {'label':'Description (Fee)','value':'Comment__c'},
            {'label':'Media cost narration','value':'Media_cost_narration__c'},
            {'label':'Agency commission narration','value':'Agency_commission_narration__c'},
            {'label':'Bill Description 1','value':'BillDescription1__c'},
            {'label':'Bill Description 2','value':'BillDescription2__c'},
            {'label':'Bill Description 3','value':'BillDescription3__c'},
            {'label':'Bill Description 4','value':'BillDescription4__c'},
            {'label':'Row Order','value':'Row_Order__c'}
        )

        if(sortList.length != 0){
            component.set('v.isOpen', true);
            var modalBody;
            $A.createComponent( 'c:multiSorted', {
                'isOpen' : component.get('v.isOpen'),
                'sortList' : component.get('v.sortList'),
                'orderBy' : component.getReference('c.handleOrderBy')
            },
            function(modalComponent, status, errorMessage) {
                console.log(modalComponent);
                console.log(status);
                if (status === "SUCCESS") {

                    modalBody = modalComponent;
                    component.find('overlayLib').showCustomModal({
                        body: modalBody,
                        showCloseButton: false,
                        cssClass: "mymodal",
                        closeCallback: function() {
                            component.set('v.sortList',[]);
                            component.set('v.isOpen', false);
                            console.log('close');

                        }
                    }).then(function(overlay){

                    });



                } else if (status === "INCOMPLETE") {
                    console.log('Server issue or client is offline.');
                } else if (status === "ERROR") {
                    console.log('error');
                    console.log(errorMessage);
                }
            });
        }


    },

    handleOrderBy : function(component, event, helper){
        console.log('handleOrderBy');
        var params = event.getParam('strOrderBy');
        console.log(params);
        component.set('v.isOrderBy',params);
        helper.init(component, event, helper);
    },

    // doCancelBilling : function(component, event, helper){
    //     component.set('v.isOpen', true);
    //     var modalBody;
    //     $A.createComponent( 'c:CancelBilling', {
    //         'isOpen' : component.get('v.isOpen'),
    //         'recordId' : component.get('v.recordId')
    //     },
    //     function(modalComponent, status, errorMessage) {
    //         console.log(modalComponent);
    //         console.log(status);
    //         if (status === "SUCCESS") {

    //             modalBody = modalComponent;
    //             component.find('overlayLib').showCustomModal({
    //                 body: modalBody,
    //                 showCloseButton: false,
    //                 cssClass: "mymodal",
    //                 closeCallback: function() {                        
    //                     component.set('v.isOpen', false);
    //                     console.log('close');

    //                 }
    //             }).then(function(overlay){

    //             });

    //         } else if (status === "INCOMPLETE") {
    //             console.log('Server issue or client is offline.');
    //         } else if (status === "ERROR") {
    //             console.log('error');
    //             console.log(errorMessage);
    //         }
    //     });
    // },

    // doCancelBilling : function(component, event, helper){
    //     console.log('Cancel Open');
    //     component.set('v.isCancelOpen', true);
    //     console.log('Success');
    //     console.log(component.get('v.recordId'));
    // },

    // doApproval : function(component, event, helper){
        
    //     console.log('Reject Start');        
    //     console.log(component.get('v.recordId'));
    //     component.set('v.doApprChk',true);
    //     helper.fetchData(component, 'CancelBilling',{recordId:component.get('v.recordId'),comment:component.get('v.popUpComments')})
    //     .then($A.getCallback(function(response){
    //         console.log('response ::: ' , response);
            
    //     })).catch($A.getCallback(function(error){
    //         console.log('error ::: ' , error);
            
    //     }))
    // },

})