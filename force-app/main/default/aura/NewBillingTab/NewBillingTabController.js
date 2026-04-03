/**
 * @description       :
 * @author            : geonsang.park@sobetec.com
 * @group             :
 * @last modified on  : 12-09-2024
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   03-07-2024   geonsang.park@sobetec.com   Initial Version
**/
({
    doInit : function(component, event, helper) {
        console.log(' do init ');
        if (! component.get('v.estimateList')){
            component.set('v.selectCampaignRecordTypeName', component.get('v.estimateList')[0].CampaignRecordTypeName);
        }
        let isSearch = component.get('v.isSearch');
        
        let estimateList = component.get('v.estimateList');        
        let allDetail = true;
        let allNoDetail = true;
        let feePlanRateMap = {};
        let totalMap ={};
        let planCostMap ={};
        let mdeiaPlanByMerged ={};
        let mCACpercentMap = {};
        

        for(let estimateObj of estimateList) {
            for(let mediaPlans of estimateObj.mediaPlans) {
                //mediaPlans.AC__c mediaPlans.MC__c
                mCACpercentMap[`${mediaPlans.Id}AC`] = mediaPlans.AC__c; 
                mCACpercentMap[`${mediaPlans.Id}MC`] = mediaPlans.MC__c;
                for (let billingDetail of mediaPlans.BillingDetails__r) {
                    if (billingDetail.Billing__r == null || billingDetail.Billing__r == undefined ) {
                        if(isSearch) {
                            // Fee 로직처리
                            if(billingDetail.MediaType__c.includes('Fee')) {
                                if(billingDetail.IsMerged__c) {
                                    let totalAC = billingDetail.AgencyCommissionForActual__c == null ? 0 : billingDetail.AgencyCommissionForActual__c; 
                                    totalMap[`${billingDetail.MediaPlan__c}totalAC`] = totalAC;
                                    mdeiaPlanByMerged[`${billingDetail.MediaPlan__c}`] = billingDetail.IsMerged__c;
                                } else {
                                    //console.log(billingDetail.AgencyCommissionForActual__c,' billingDetailObj.AgencyCommissionForActual__c');
                                    planCostMap[`${billingDetail.Id}`] = billingDetail.AgencyCommissionForActual__c;
                                }
                            }
                        }
                        

                        allDetail = false;
                    } else {
                        allNoDetail = false
                    }
                }
                if(isSearch) {
                    if(estimateList.length > 0) {
                        mediaPlans.BillingDetails__r.forEach(element => {
                            if(mdeiaPlanByMerged[`${element.MediaPlan__c}`] !=null && mdeiaPlanByMerged[`${element.MediaPlan__c}`] && !element.IsMerged__c) {
                                // Fee 로직 처리
                                if(element.MediaType__c.includes('Fee')) {
                                    const rowPlan   = helper.toNum(planCostMap[element.Id], 0);
                                    const totalAC   = helper.toNum(totalMap[`${element.MediaPlan__c}totalAC`], 0);
                                    let planRate = helper.divideHalfUp(rowPlan, totalAC, 8);
                                    
                                    feePlanRateMap[`${element.Id}`] = planRate;
                                } 
                            }
                        });
                        component.set('v.feePlanRateMap',feePlanRateMap);
                        component.set('v.mCACpercentMap',mCACpercentMap);
                    }
                }
                
            }
        }
        if (allDetail) {
            component.set('v.allSelectDisable', true);
        } else if (allNoDetail) {
            component.set('v.allSelectDisable', false);
        }
        
        
        //if(estimateList.length > 0) helper.setRateWithFee(component, event, helper);
        // var estimateList = component.get('v.estimateList');
        // console.log(estimateList);

        // estimateList.map(estimate => {
        //     estimate.mediaPlans.forEach(element => {
        //         element.IsChecked__c = false;
        //     });
        // });
        // component.set('v.estimateList', estimateList);

        // let mediaPlanList = component.get('v.mediaPlanList');
        // mediaPlanList.forEach(element => {
        //     element.IsChecked__c = false;
        // });
        // component.set('v.mediaPlanList', mediaPlanList);
        component.set('v.isSearch', false);
        //console.log(component.get('v.isSearch'), ' isSearch');
    },
    handleIconClick : function(component, event, helper) {
    	var eventValue = event.getSource().get("v.value");
        const idx = eventValue.split('-');
        const estimateIdx = idx[0];
        const planIdx = idx[1];
        let estimateList= component.get('v.estimateList');
        let estimateObj = estimateList[estimateIdx];
        let mediaPlanObj= estimateObj.mediaPlans[planIdx];
        let flag = mediaPlanObj.IsChecked__c;
        mediaPlanObj.IsChecked__c = !flag;

        //console.log(mediaPlanObj);
        component.set('v.estimateList', estimateList);

        let allChecked = true;
        let allUnchecked = true;

        for (let estimateObj of estimateList) {
            for (let mediaPlanObj of estimateObj.mediaPlans) {
                if (!mediaPlanObj.IsChecked__c) {
                    allChecked = false;
                } else {
                    allUnchecked = false;
                }
            }
        }

        if (allChecked) {
            component.set('v.expandALL', false);
            component.set('v.expandHandle', false);
        } else if (allUnchecked) {
            component.set('v.expandALL', true);
            component.set('v.expandHandle', true);
        }
        console.log(component.get('v.expandHandle'), ' :: v.expandHandle');
	},
    // Search Box Open
    handleClick : function(component, event, helper){
        const idx = event.target.name.split('-');
        const estimateIdx = idx[0];
        const planIdx = idx[1];
        let estimateList= component.get('v.estimateList');
        let estimateObj = estimateList[estimateIdx];
        let mediaPlanObj= estimateObj.mediaPlans[planIdx];
        let flag = mediaPlanObj.IsChecked__c;
        mediaPlanObj.IsChecked__c = !flag;

        console.log(mediaPlanObj);
        component.set('v.estimateList', estimateList);

        let allChecked = true;
        let allUnchecked = true;

        for (let estimateObj of estimateList) {
            for (let mediaPlanObj of estimateObj.mediaPlans) {
                if (!mediaPlanObj.IsChecked__c) {
                    allChecked = false;
                } else {
                    allUnchecked = false;
                }
            }
        }

        if (allChecked) {
            component.set('v.expandALL', true);
            component.set('v.expandHandle', true);
        } else if (allUnchecked) {
            component.set('v.expandALL', false);
            component.set('v.expandHandle', false);
        }
    },

    onAllCheck : function(component, event, helper){
        let allCheckValue = component.find("allCheck").get("v.value");
        let estimateList = component.get('v.estimateList');
        let detailCheckbox = component.find('detailCheck');
        let selectedTotalCost = component.get("v.selectedTotalCost");
        let selectedTotalRows = component.get("v.selectedTotalRows");
        let selectedTotalGrossCost = component.get("v.selectedTotalGrossCost");
        let selectedTotalAgencyCommission = component.get("v.selectedTotalAgencyCommission");
        let selectedTotalMediaCommission = component.get("v.selectedTotalMediaCommission");
        // console.log('allCheckValue ::: ' , allCheckValue);
        // console.log('estimateList ::: ' , estimateList);
        // console.log('detailCheckbox ::: ' , detailCheckbox);
        // console.log('selectRowNum ::: ', component.get('v.selectRowNum'));
        selectedTotalCost = 0;
        selectedTotalRows = 0;
        selectedTotalGrossCost = 0;
        selectedTotalAgencyCommission = 0;
        selectedTotalMediaCommission = 0;
        let notDisplayLeft = component.get('v.notDisplayLeft');
        let selectRowNum = component.get('v.selectRowNum');
        let detailIndex = 0;
        if(notDisplayLeft){
            for(let estimateObj of estimateList) {
                for(let mediaPlans of estimateObj.mediaPlans) {
                    for (let billingDetail of mediaPlans.BillingDetails__r) {
                        if ((billingDetail.Billing__r == null || billingDetail.Billing__r == undefined || billingDetail.Billing__r.length === 0) && allCheckValue){
                            if (!detailCheckbox[detailIndex].get("v.disabled")) {
                                billingDetail.LineCheck__c = true;
                                selectedTotalRows += 1;
                                if(billingDetail.ActualCost__c != undefined && billingDetail.ActualCost__c != null){
                                    selectedTotalGrossCost += billingDetail.ActualCost__c;                                
                                }
                                if(billingDetail.AgencyCommissionForActual__c != undefined && billingDetail.AgencyCommissionForActual__c != null){
                                    selectedTotalAgencyCommission += billingDetail.AgencyCommissionForActual__c;                                
                                }
                                if(billingDetail.MediaCommissionForActual__c != undefined && billingDetail.MediaCommissionForActual__c != null){
                                    selectedTotalMediaCommission += billingDetail.MediaCommissionForActual__c;
                                }                            
                            }   
                        } else if (!allCheckValue) {
                            if (!detailCheckbox[detailIndex].get("v.disabled")) {
                                billingDetail.LineCheck__c = false;
                                selectedTotalRows = 0;
                                if(billingDetail.ActualCost__c != undefined && billingDetail.ActualCost__c != null){
                                    selectedTotalGrossCost = 0
                                }
                                if(billingDetail.AgencyCommissionForActual__c != undefined && billingDetail.AgencyCommissionForActual__c != null){
                                    selectedTotalAgencyCommission = 0;
                                }
                                if(billingDetail.MediaCommissionForActual__c != undefined && billingDetail.MediaCommissionForActual__c != null){
                                    selectedTotalMediaCommission = 0;
                                } 
                            }
                        }
                        detailIndex++;
                    }
                }
            }
        }else{
            let estimateObj = estimateList[selectRowNum];
            for(let mediaPlans of estimateObj.mediaPlans){
                for (let billingDetail of mediaPlans.BillingDetails__r) {
                    if ((billingDetail.Billing__r == null || billingDetail.Billing__r == undefined || billingDetail.Billing__r.length === 0) && allCheckValue){
                        if (!detailCheckbox[detailIndex].get("v.disabled")) {
                            billingDetail.LineCheck__c = true;
                            selectedTotalRows += 1;
                            if(billingDetail.ActualCost__c != undefined && billingDetail.ActualCost__c != null){
                                selectedTotalGrossCost += billingDetail.ActualCost__c;                                
                            }
                            if(billingDetail.AgencyCommissionForActual__c != undefined && billingDetail.AgencyCommissionForActual__c != null){
                                selectedTotalAgencyCommission += billingDetail.AgencyCommissionForActual__c;                                
                            }
                            if(billingDetail.MediaCommissionForActual__c != undefined && billingDetail.MediaCommissionForActual__c != null){
                                selectedTotalMediaCommission += billingDetail.MediaCommissionForActual__c;
                            }                            
                        }   
                    } else if (!allCheckValue) {
                        if (!detailCheckbox[detailIndex].get("v.disabled")) {
                            billingDetail.LineCheck__c = false;
                            selectedTotalRows = 0;
                            if(billingDetail.ActualCost__c != undefined && billingDetail.ActualCost__c != null){
                                selectedTotalGrossCost = 0
                            }
                            if(billingDetail.AgencyCommissionForActual__c != undefined && billingDetail.AgencyCommissionForActual__c != null){
                                selectedTotalAgencyCommission = 0;
                            }
                            if(billingDetail.MediaCommissionForActual__c != undefined && billingDetail.MediaCommissionForActual__c != null){
                                selectedTotalMediaCommission = 0;
                            } 
                        }
                    }
                    detailIndex++;
                }
            }
        }
        component.set("v.selectedTotalCost", selectedTotalCost);
        component.set("v.selectedTotalRows", selectedTotalRows);
        component.set("v.selectedTotalGrossCost", selectedTotalGrossCost);
        component.set("v.selectedTotalAgencyCommission", selectedTotalAgencyCommission);
        component.set("v.selectedTotalMediaCommission", selectedTotalMediaCommission);
        component.set('v.estimateList', estimateList);
    },

    handleChecked : function(component, event, helper){
        console.log('handleChecked');
        const recordIdx = event.getSource().get('v.name');
        const checkedTF = event.getSource().get('v.checked');
        const idx = recordIdx.split('-');
        const estimateIdx = idx[0];
        const planIdx = idx[1];
        const billingDetailIdx = idx[2];

        let estimateList = component.get('v.estimateList');
        let mediaPlan = estimateList[estimateIdx].mediaPlans[planIdx];
        let billingDetail = mediaPlan.BillingDetails__r[billingDetailIdx];        
        
        let selectedTotalRows = component.get("v.selectedTotalRows");
        let selectedTotalGrossCost = component.get("v.selectedTotalGrossCost");
        let selectedTotalAgencyCommission = component.get("v.selectedTotalAgencyCommission");
        let selectedTotalMediaCommission = component.get("v.selectedTotalMediaCommission");
        if(checkedTF){
            selectedTotalRows += 1;
            if(billingDetail.ActualCost__c != undefined && billingDetail.ActualCost__c != null){
                selectedTotalGrossCost += billingDetail.ActualCost__c;                                
            }
            if(billingDetail.AgencyCommissionForActual__c != undefined && billingDetail.AgencyCommissionForActual__c != null){
                selectedTotalAgencyCommission += billingDetail.AgencyCommissionForActual__c;                                
            }
            if(billingDetail.MediaCommissionForActual__c != undefined && billingDetail.MediaCommissionForActual__c != null){
                selectedTotalMediaCommission += billingDetail.MediaCommissionForActual__c;
            }     
        }else{
            selectedTotalRows -= 1;
            if(billingDetail.ActualCost__c != undefined && billingDetail.ActualCost__c != null){
                selectedTotalGrossCost -= billingDetail.ActualCost__c;                                
            }
            if(billingDetail.AgencyCommissionForActual__c != undefined && billingDetail.AgencyCommissionForActual__c != null){
                selectedTotalAgencyCommission -= billingDetail.AgencyCommissionForActual__c;                                
            }
            if(billingDetail.MediaCommissionForActual__c != undefined && billingDetail.MediaCommissionForActual__c != null){
                selectedTotalMediaCommission -= billingDetail.MediaCommissionForActual__c;
            }     
        }
        
        component.set("v.selectedTotalRows", selectedTotalRows);
        component.set("v.selectedTotalGrossCost", selectedTotalGrossCost);
        component.set("v.selectedTotalAgencyCommission", selectedTotalAgencyCommission);
        component.set("v.selectedTotalMediaCommission", selectedTotalMediaCommission);
        component.find('allCheck').set('v.value', false);        
    },

    changeRow : function(component, event, helper){
        console.log('changeRow');
        var dataindex = event.currentTarget.dataset.index;
        component.set('v.selectRowNum', Number(dataindex));
        console.log('selectRowNum ::: ', component.get('v.selectRowNum'));
        var estimateList = component.get('v.estimateList');
        // console.log(estimateList);
        var mediaPlanList = estimateList[dataindex].mediaPlans;
        // component.set('v.mediaPlanList', mediaPlanList);
        component.set('v.selectCampaign', estimateList[dataindex].campaignId);
        component.set('v.selectCampaignRecordTypeName', estimateList[dataindex].CampaignRecordTypeName);
        component.find('allCheck').set('v.value',false);

        var passCampaignIdEvent = component.getEvent('passCampaignIdEvent');
        // console.log(' estimateList[dataindex].campaignId : ' + estimateList[dataindex].campaignId);
        passCampaignIdEvent.setParams({
            "campaignId": estimateList[dataindex].campaignId
        });
        passCampaignIdEvent.fire();
        console.log('finish');
        // component.set('v.selectBillingDetail', 999);
    },
    onChangeActualCost: function(component, event, helper){
        console.log(' 변경!!');
        const actualCost = parseInt(event.getSource().get("v.value"));
        if (isNaN(actualCost) || actualCost < 0){
            const msg = 'Please Check the Actual Cost.';
            // 24.08.09 수정
            // helper.showMessage(msg, "error");
            helper.showMessage(msg, "warning");
            $A.log("callback error", msg);
            return;
        }

        const rowIndex = event.getSource().get("v.name");
        const idx = rowIndex.split('-');
        const estimateIdx = idx[0];
        const planIdx = idx[1];
        const billingDetailIdx = idx[2];

        let estimateList = component.get('v.estimateList');
        let mediaPlan = estimateList[estimateIdx].mediaPlans[planIdx];
        let billingDetail = mediaPlan.BillingDetails__r[billingDetailIdx];
        billingDetail.ActualCost__c = actualCost;
        helper.autoMCAmount(mediaPlan, billingDetail);
        helper.autoACAmount(mediaPlan, billingDetail);
        component.set('v.estimateList', estimateList);
   },
   onChangeAgencyCommission: function(component, event, helper){
    const agencyCommission = parseInt(event.getSource().get("v.value"));
    if (isNaN(agencyCommission) || agencyCommission < 0){
        const msg = 'Please Check the Agency Commission.';
        // 24.08.09 수정
        // helper.showMessage(msg, "error");
        helper.showMessage(msg, "warning");
        $A.log("callback error", msg);
        return;
    }

    const rowIndex = event.getSource().get("v.name");
    const idx = rowIndex.split('-');
    const estimateIdx = idx[0];
    const planIdx = idx[1];
    const billingDetailIdx = idx[2];

    let estimateList = component.get('v.estimateList');
    let mediaPlan = estimateList[estimateIdx].mediaPlans[planIdx];
    let billingDetail = mediaPlan.BillingDetails__r[billingDetailIdx];

    billingDetail.AgencyCommissionForActual__c = agencyCommission;
    console.log('>>' , billingDetail);
    component.set('v.estimateList', estimateList);
},
   handleUploadFinished: function(component, event, helper) {
    //let recordId = component.get('v.recordId');
    let uploadedFiles = event.getParam("files");
    let targetId = event.getSource().get('v.name');
    targetId = targetId.split('_')[1];


    if (!$A.util.isEmpty(uploadedFiles)) {
        console.log('updateContentVersion');
        helper.fetchData(component, helper, 'updateContentVersions', {
            files: uploadedFiles
        }).then($A.getCallback(function(res) {
            console.log('err1 : ' + component.get('v.billingDetails'));
            const params = {"billingDetails": component.get('v.billingDetails')};
            return helper.fetchData(component, helper, 'getIOFiles', params);

        })).then($A.getCallback(function(res) {
            console.log('err2');
            console.log('handleUploadFinished.res : ', res);
            if (!$A.util.isEmpty(res)) {

                let fileInfoList = res;
                console.log(fileInfoList);
                component.set('v.fileList',fileInfoList);
            }
        })).catch($A.getCallback(function(error) {
            console.log('err');
            console.error(error);
        }));
    }
    },

    handleDelete : function(component, event, helper) {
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

        helper.createDeleteModal(component, '삭제 하시겠습니까?', param, btnInfo, 'Delete', '', function() {});
    },

    handleConfirm: function(component, event, helper) {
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
            if (actionType === 'cancelItem') component.cancelAction(param, fromGlobalId);
        }
    },
    cancelTarget : function(component, event, helper) {


        let param = event.getParam('arguments').delParam;
        console.log('param : ', param);
        let fromGlobalId = event.getParam('arguments').globalId;
        console.log('fromGlobalId : ', fromGlobalId);
        let BillingDetailId = param.BillingDetailId;
        let cancelReason = param.cancelReason;
        console.log(BillingDetailId);

        if (fromGlobalId === component.getGlobalId()) {
            helper.fetchData(component, helper, 'cancelBillingDetail', {
                BillingDetailId: BillingDetailId,
                cancelReason : cancelReason
            }).then($A.getCallback(function(res) {
                console.log('cancelTarget.res : ', res);
                if (!$A.util.isEmpty(res)) {
                    if (res.result === 'SUCCESS') {
                        helper.showMessage("It has been canceled.", 'success');
                        var returnData = res.data;
                        var estimateList = component.get('v.estimateList');
                        for (let estimateObj of estimateList){
                            for (let mediaPlanObj of estimateObj.mediaPlans){
                                if(mediaPlanObj.BillingDetails__r != null) {
                                    for(let billingDetail of mediaPlanObj.BillingDetails__r) {
                                        console.log(billingDetail.Id);
                                        if(billingDetail.Id == returnData.Id) {
                                            billingDetail.Cancel__c = returnData.Cancel__c;
                                        }

                                    }
                                }
                            }
                        }
                        component.set('v.estimateList', estimateList);
                    }
                }
            })).catch($A.getCallback(function(error) {
                console.error(error);
            })).finally(()=>{
                console.log('event fire!!');
                
                const cancelEvent = $A.get('e.c:billingCancelEvent');

                cancelEvent.fire();
                console.log('event fire Success!!');
            });
        } else {
            console.log('component id differ');
        }
    },

    deleteTarget: function(component, event, helper) {


        let param = event.getParam('arguments').delParam;
        console.log('param : ', param);
        let fromGlobalId = event.getParam('arguments').globalId;
        console.log('fromGlobalId : ', fromGlobalId);
        let documentId = param.documentId;
        console.log(documentId);

        if (fromGlobalId === component.getGlobalId()) {
            helper.fetchData(component, helper, 'deleteContents', {
                content: documentId
            }).then($A.getCallback(function(res) {
                console.log('deleteTarget.res : ', res);
                if (!$A.util.isEmpty(res)) {
                    if (res.status === 'SUCCESS') {
                        helper.showMessage("It has been deleted.", 'success');
                    } else {
                        helper.showMessage("Please contact administrator.", 'error');
                    }
                }
                const params = {"billingDetails": component.get('v.billingDetails')};
                console.log('getIOFiles getIOFiles getIOFiles');
                return helper.fetchData(component, helper, 'getIOFiles', params);
            })).then($A.getCallback(function(res) {
                console.log(' getIOFiles res');
                if (!$A.util.isEmpty(res)) {
                    console.log(res);
                    let fileInfoList = res;
                    console.log(fileInfoList);
                    component.set('v.fileList',fileInfoList);
                } else {
                    console.log('else');
                }
            })).catch($A.getCallback(function(error) {
                console.log(' error');
                // 24.08.09 수정
                // helper.showMessage("바이어가 올린 첨부파일은 플래너가 삭제 할 수 없습니다.", 'error');
                helper.showMessage("바이어가 올린 첨부파일은 플래너가 삭제 할 수 없습니다.", 'warning');
                console.error(error);
            }));
        } else {
            console.log('component id differ');
        }
    },



    doCancel : function(component, event, helper) {
       console.log('doCancel ');

       // 2024-02-26
       let BillingDetailId = event.getSource().get('v.id');
       console.log(BillingDetailId);

       if (!window.confirm('If this Billing Detail is from a merged Media Plan, the Media Plan will be cancelled. Have you checked?')) {
            return;
        }

        let param = {
            BillingDetailId: BillingDetailId,
            type: 'cancel',
            cancelReason : ""
        };
        let btnInfo = {
            cancel: {
                'label': 'Cancel',
                'action': 'closeModal'
            },
            handleAccess: {
                'label': 'Yes',
                'action': 'handleCancel',
                'variant': 'brand'
            }
        };

        helper.createModal(component, '취소 하시겠습니까?', param, btnInfo, 'Cancel', '', function() {});

    },

    openFileView: function(component, event, helper) {
        console.log('openFileView');
        let documentId = event.getSource().get('v.name');
        console.log('openFileView : ' + documentId);
        $A.get('e.lightning:openFiles').fire({
            recordIds: [documentId]
        });
    },

    changeActualCost: function(component, event, helper){
        console.log('changeActualCost');
        // only media type digital
        const idx = event.getSource().get('v.name');
        const field = event.getSource().get('v.field'); 
        console.log(field,' field');
        const estimateIdx = idx.split('-')[0];
        const mediaPlanIdx = idx.split('-')[1];
        const billingDetailIdx = idx.split('-')[2];

        let estimateList = component.get('v.estimateList');
        let estimateObj = estimateList[estimateIdx];
        let mediaPlanObj = estimateObj.mediaPlans[mediaPlanIdx];
        let billingDetailObj = mediaPlanObj.BillingDetails__r[billingDetailIdx];
        console.log(JSON.stringify(mediaPlanObj), ' ::::: mediaPlanObj');
        if(!mediaPlanObj.MediaType__c.includes('Fee')){
            if(billingDetailObj.IsDigital__c && helper.isStringEmpty(billingDetailObj.Billing__c)){
                if (Math.abs(billingDetailObj.ActualCost__c) > Math.abs(billingDetailObj.PlanCost__c)){
                    let msg = 'Actual cost cannot be greater than the Plan cost.';
                    // 24.08.09 수정
                    // helper.showMessage(msg, "error");
                    helper.showMessage(msg, "warning");
                    return;
                }

                billingDetailObj.BillingCost__c = billingDetailObj.ActualCost__c;
                billingDetailObj.New_Actual_Cost__c = billingDetailObj.ActualCost__c;
                console.log(billingDetailObj);
                component.set('v.estimateList', estimateList);
            }else if(!billingDetailObj.IsDigital__c && helper.isStringEmpty(billingDetailObj.Billing__c)){
                if (Math.abs(billingDetailObj.ActualCost__c) > Math.abs(billingDetailObj.PlanCost__c)){
                    let msg = 'Actual cost cannot be greater than the Plan cost.';
                    // 24.08.09 수정
                    // helper.showMessage(msg, "error");
                    helper.showMessage(msg, "warning");
                    return;
                }else{
                    // actualCost를 plancost보다 낮게 수정하고 request시 billingcost가 plancost를 들고와서 오류발생하여 billingcost강제로 actualcost로 지정
                    billingDetailObj.BillingCost__c = billingDetailObj.ActualCost__c;
                    billingDetailObj.New_Actual_Cost__c = billingDetailObj.ActualCost__c;
                    if(billingDetailObj.MediaPlan__r.AC__c != 0){
                        billingDetailObj.AgencyCommissionForActual__c = Math.round(billingDetailObj.ActualCost__c * (billingDetailObj.MediaPlan__r.AC__c / 100));
                        billingDetailObj.AgencyCommissionForBilling__c = billingDetailObj.AgencyCommissionForActual__c;
                    }
                    console.log(billingDetailObj);
                    component.set('v.estimateList', estimateList);
                }
            }
            
        }else{
            if(helper.isStringEmpty(billingDetailObj.Billing__c)){
                if ((Math.abs(billingDetailObj.AgencyCommissionForActual__c) > Math.abs(mediaPlanObj.AgencyCommission__c))){
                    let msg = 'Agency Commission cannot be greater than the Plan Agency Commission.';
                    // 24.08.09 수정
                    // helper.showMessage(msg, "error");
                    helper.showMessage(msg, "warning");
                    return;
                }

                billingDetailObj.AgencyCommissionForBilling__c = billingDetailObj.AgencyCommissionForActual__c;
                billingDetailObj.New_AC_Amount_For_Actual__c = billingDetailObj.AgencyCommissionForActual__c;
                console.log('billingDetailObj::: ' , billingDetailObj);
                component.set('v.estimateList', estimateList);
            }
        }
        // 머지 계산
        helper.setRateChange(component, event, helper,field,mediaPlanObj.BillingDetails__r);
    },
    changeActualAgencyCommission: function(component, event, helper){
        // only media type digital
        const idx = event.getSource().get('v.name');
        const estimateIdx = idx.split('-')[0];
        const mediaPlanIdx = idx.split('-')[1];
        const billingDetailIdx = idx.split('-')[2];

        let estimateList = component.get('v.estimateList');
        let estimateObj = estimateList[estimateIdx];
        let mediaPlanObj = estimateObj.mediaPlans[mediaPlanIdx];
        let billingDetailObj = mediaPlanObj.BillingDetails__r[billingDetailIdx];
        let totalACAmount = 0;
        console.log('mediaPlanObj ::: ', mediaPlanObj);
        console.log('mediaPlanObj ::: ', mediaPlanObj.ActualCost__c);
        console.log('mediaPlanObj ::: ', mediaPlanObj.AgencyCommission__c);
        console.log('mediaPlanObj ::: ', mediaPlanObj.Media__r.Media_Type__r.ViewType__c);
        console.log('billingDetailObj ::: ', billingDetailObj);
        console.log(mediaPlanObj.IsMerged__c);
        for(let obj of mediaPlanObj.BillingDetails__r){
            if((mediaPlanObj.IsMerged__c & obj.IsMerged__c) || !mediaPlanObj.IsMerged__c){
                totalACAmount += obj.AgencyCommissionForActual__c;
            }
        }
        if(helper.isStringEmpty(billingDetailObj.Billing__c)){
            if(billingDetailObj.AgencyCommissionForActual__c > billingDetailObj.ActualCost__c && !billingDetailObj.MediaPlan__r.Client__r.OverActualCost__c){
                // && !mediaPlanObj.FM_MediaName__c.includes('FEES')
                if(mediaPlanObj.MediaSubtype__c != 'fee'){
                    if((mediaPlanObj.GrossCost__c == undefined || mediaPlanObj.GrossCost__c == null || mediaPlanObj.GrossCost__c == 0) && mediaPlanObj.AgencyCommission__c > 0 && mediaPlanObj.Media__r.Media_Type__r.ViewType__c == 'Traditional'){
                        billingDetailObj.AgencyCommissionForBilling__c = billingDetailObj.AgencyCommissionForActual__c;
                        billingDetailObj.New_AC_Amount_For_Actual__c = billingDetailObj.AgencyCommissionForActual__c;
                        component.set('v.estimateList', estimateList);
                    }else{
                        // 24.08.09 수정
                        // helper.showMessage("Agency Commission cannot be greater than Actual Cost.", 'error');
                        helper.showMessage("Agency Commission cannot be greater than Actual Cost.", 'warning');
                        return;
                    }
                }else{
                    billingDetailObj.AgencyCommissionForBilling__c = billingDetailObj.AgencyCommissionForActual__c;
                    billingDetailObj.New_AC_Amount_For_Actual__c = billingDetailObj.AgencyCommissionForActual__c;
                    component.set('v.estimateList', estimateList);
                }
            }else{
                billingDetailObj.AgencyCommissionForBilling__c = billingDetailObj.AgencyCommissionForActual__c;
                billingDetailObj.New_AC_Amount_For_Actual__c = billingDetailObj.AgencyCommissionForActual__c;
                component.set('v.estimateList', estimateList);
            }
        }

        // if(billingDetailObj.IsDigital__c && helper.isStringEmpty(billingDetailObj.Billing__c)){
        //     billingDetailObj.AgencyCommissionForBilling__c = billingDetailObj.AgencyCommissionForActual__c;
        //     component.set('v.estimateList', estimateList);
        // }
        // else if(!billingDetailObj.IsDigital__c && helper.isStringEmpty(billingDetailObj.Billing__c)){
        //     if((mediaPlanObj.AC__c == 0 && mediaPlanObj.AgencyCommission__c < totalACAmount) ||
        //         (mediaPlanObj.AC__c != 0 && ((mediaPlanObj.AC__c/100) * billingDetailObj.PlanCost__c) < billingDetailObj.AgencyCommissionForActual__c)){
        //         const toastEvent = $A.get("e.force:showToast");
        //         toastEvent.setParams({
        //             "title": "Error",
        //             "message": "AC Amount cannot be greater than the AC Amount of Media Plan.",
        //             "type": "error"
        //         });
        //         toastEvent.fire();
        //         return;
        //     }else{
        //         billingDetailObj.AgencyCommissionForBilling__c = billingDetailObj.AgencyCommissionForActual__c;
        //         component.set('v.estimateList', estimateList);
        //     }
        // }
        helper.setRateChange(component, event, helper);
    },
    changeActualMediaCommission: function(component, event, helper){
        // only media type digital
        const idx = event.getSource().get('v.name');
        const estimateIdx = idx.split('-')[0];
        const mediaPlanIdx = idx.split('-')[1];
        const billingDetailIdx = idx.split('-')[2];

        let estimateList = component.get('v.estimateList');
        let estimateObj = estimateList[estimateIdx];
        let mediaPlanObj = estimateObj.mediaPlans[mediaPlanIdx];
        let billingDetailObj = mediaPlanObj.BillingDetails__r[billingDetailIdx];
        let totalMCAmount = 0;
        for(let obj of mediaPlanObj.BillingDetails__r){
            totalMCAmount += obj.MediaCommissionForActual__c;
        }

        if(helper.isStringEmpty(billingDetailObj.Billing__c)){
            // if((mediaPlanObj.MC__c == 0 && mediaPlanObj.MediaCommission__c < totalMCAmount) ||
            // (mediaPlanObj.MC__c != 0 && ((mediaPlanObj.MC__c/100) * billingDetailObj.PlanCost__c) < billingDetailObj.MediaCommissionForActual__c)){
            //     const toastEvent = $A.get("e.force:showToast");
            //     toastEvent.setParams({
            //         "title": "Error",
            //         "message": "MC Amount cannot be greater than the MC Amount of Media Plan.",
            //         "type": "error"
            //     });
            //     toastEvent.fire();
            //     return;
            // }else{
                billingDetailObj.MediaCommissionForBilling__c = billingDetailObj.MediaCommissionForActual__c;
                billingDetailObj.New_MC_Amount_For_Actual__c = billingDetailObj.MediaCommissionForActual__c;
                component.set('v.estimateList', estimateList);
            // }
        }
        helper.setRateChange(component, event, helper);
    },

    changeActualMediaCommRefundable: function(component, event, helper){
        // only media type digital
        const idx = event.getSource().get('v.name');
        const estimateIdx = idx.split('-')[0];
        const mediaPlanIdx = idx.split('-')[1];
        const billingDetailIdx = idx.split('-')[2];

        let estimateList = component.get('v.estimateList');
        let estimateObj = estimateList[estimateIdx];
        let mediaPlanObj = estimateObj.mediaPlans[mediaPlanIdx];
        let billingDetailObj = mediaPlanObj.BillingDetails__r[billingDetailIdx];
        let totalMCF = 0;
        for(let obj of mediaPlanObj.BillingDetails__r){
            totalMCF += obj.Media_Comm_Refundable__c;
        }

        if(helper.isStringEmpty(billingDetailObj.Billing__c)){
            // if((mediaPlanObj.MC__c == 0 && mediaPlanObj.MediaCommission__c < totalMCAmount) ||
            // (mediaPlanObj.MC__c != 0 && ((mediaPlanObj.MC__c/100) * billingDetailObj.PlanCost__c) < billingDetailObj.MediaCommissionForActual__c)){
            //     const toastEvent = $A.get("e.force:showToast");
            //     toastEvent.setParams({
            //         "title": "Error",
            //         "message": "MC Amount cannot be greater than the MC Amount of Media Plan.",
            //         "type": "error"
            //     });
            //     toastEvent.fire();
            //     return;
            // }else{
                billingDetailObj.Media_Comm_Refundable__c = billingDetailObj.Media_Comm_Refundable__c;
                billingDetailObj.New_Media_Comm_Refundable__c = billingDetailObj.Media_Comm_Refundable__c;
                component.set('v.estimateList', estimateList);
            // }
        }
    },

    handleBillingMonthChange : function(component, event, helper){
        let change = event.getSource().get('v.value');
        console.log(change);
        const idx = event.getSource().get('v.name');
        const estimateIdx = idx.split('-')[0];
        const mediaPlanIdx = idx.split('-')[1];
        const billingDetailIdx = idx.split('-')[2];
        let estimateList = component.get('v.estimateList');
        let estimateObj = estimateList[estimateIdx];
        let mediaPlanObj = estimateObj.mediaPlans[mediaPlanIdx];
        let billingDetailObj = mediaPlanObj.BillingDetails__r[billingDetailIdx];
        let billingMonth = change.split('-')[1];
        billingDetailObj.MediaPlanDetail__r.BillingYear__c = Number(change.split('-')[0]);
        if(billingMonth.substr(0,1) == '0'){
            billingMonth = billingMonth.substr(1,2);
        }        
        billingDetailObj.MediaPlanDetail__r.BillingMonth__c = Number(billingMonth);
        console.log('billingDetailObj.MediaPlanDetail__r.BillingMonth__c :::' , billingDetailObj.MediaPlanDetail__r.BillingMonth__c);
        console.log('billingDetailObj.BillingMonth__c :::' , billingDetailObj.BillingMonth__c);
        
        // billingDetailObj.BillingMonth__c = Number(billingMonth);
        component.set('v.estimateList',estimateList);
        console.log('estimateObj ::: ' ,estimateObj);
    },

    onMediaPlan : function(component, event, helper){
        console.log('onMediaPlan');
        const idx = event.getSource().get('v.name');
        const isCheck = event.getSource().get('v.value');
        const estimateIdx = idx.split('-')[0];
        const mediaPlanIdx = idx.split('-')[1];
        let estimateList = component.get('v.estimateList');
        //console.log(JSON.stringify(estimateList), ' ::::: estimateList');
        let estimateObj = estimateList[estimateIdx];
        //console.log(JSON.stringify(estimateObj), ' ::::: estimateObj');
        let mediaPlanObj = estimateObj.mediaPlans[mediaPlanIdx];
        //console.log(JSON.stringify(mediaPlanObj), ' ::::: mediaPlanObj');
        let mediaPlanIdList = component.get('v.mediaPlanIdList');
        //console.log(JSON.stringify(mediaPlanIdList), ' ::::: mediaPlanIdList');
        
        if(isCheck) {
            component.set('v.mediaPlanIndex',idx)
            component.set('v.mediaPlanId',mediaPlanObj.Id);
            //console.log(JSON.stringify(mediaPlanObj.BillingDetails__r), ' tset2222');
            mediaPlanObj.BillingDetails__r.forEach(element => {
                if(element.Billing__r !=null) {
                    component.set('v.isBillingCheck', isCheck);
                }                
            });
            mediaPlanIdList.push(mediaPlanObj.Id);
            for(let estimateObj of estimateList) {
                for(let mediaPlans of estimateObj.mediaPlans) {
                    for (let billingDetail of mediaPlans.BillingDetails__r) {
                        if(billingDetail.Billing__r == null || billingDetail.Billing__r == undefined || billingDetail.Billing__r.length === 0){
                            billingDetail.LineCheck__c = true;
                        }
                    }
                }
            }
        } else {
            mediaPlanIdList.splice(mediaPlanIdList.indexOf(mediaPlanObj.Id), 1);
            component.set('v.isBillingCheck', isCheck);
            component.set('v.mediaPlanIndex','')
            component.set('v.mediaPlanId','');
            for(let estimateObj of estimateList) {
                for(let mediaPlans of estimateObj.mediaPlans) {
                    for (let billingDetail of mediaPlans.BillingDetails__r) {
                        if(billingDetail.Billing__r == null || billingDetail.Billing__r == undefined || billingDetail.Billing__r.length === 0){
                            billingDetail.LineCheck__c = false;
                        }
                    }
                }
            }
        }
        component.set('v.estimateList', estimateList);
        component.set('v.mediaPlanIdList',mediaPlanIdList);
        console.log(mediaPlanIdList,' :: mediaPlanIdList');
        console.log(JSON.stringify(component.get('v.estimateList')), ' ::::: estimateList');
        var items = component.find('mediaPlanCheck');
        (items instanceof Array ? items : [items]).forEach(function(cmp){
            console.log(cmp.get('v.name') +' :: cmp Name');
            if(isCheck) {
                
                if (cmp.get('v.name') !== event.getSource().get('v.name')) {
                    cmp.set('v.disabled', isCheck);
                }
            } else {
                cmp.set('v.disabled', isCheck);
            }
            
        });
    }

})