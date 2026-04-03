/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 2024-08-09
 * @last modified by  : chungwoo.lee@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   03-19-2024   geonsang.park@sobetec.com   Initial Version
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
            } catch (ex) {
                $A.log("callback error", ex);
                console.error(ex);
            }
        }));
    },
    spinnerToggle: function (component) {
        var spinner = component.find("mySpinner");
        $A.util.toggleClass(spinner, "slds-hide");
    },
    setEditUnable : function (component, helper) {
        helper.fetchData(component, 'getIsEditUnable', {})
        .then($A.getCallback(function(response) {
            component.set("v.isEditUnable", response);
        }))
    },
    doInit : function (component, helper) {
        const that = this;
        helper.setEditUnable(component, helper);
        console.log('start?');
        // 2023-09-15 set default search conditions
        const params = {
            "strMonth": component.find("searchStartDate").get("v.value"),
            "endMonth": component.find("searchEndDate").get("v.value"),        
            "searchType": component.get("v.scSearchType"),
            "orderBy": "1",
            "client" : "",
            "product" : "",
            "campaignName" : "",
            "cancelType" : component.get("v.scCancelType"),
            "serLimit" : 1000,
            "campaignOwner" : "",
            "recordType" : component.find('campaignTypes').get('v.value'),
        };

        helper.fetchData(component, 'getRowsPerPageFromKey', {key : component.get('v.target')})
        .then($A.getCallback(function(response) {
            component.set('v.pageRows', response);
            component.set('v.pageRowsOK', response);
            return helper.fetchData(component, 'getCampaigns', params)
        }))
        .then($A.getCallback(function(response) {
            that.displayDataSet(component, response);
            that.spinnerToggle(component);
        }))
        
        // var action = component.get("c.getCampaigns");
        // action.setParams({ 
        //     "strMonth": "",
        //     "endMonth": "",
        //     "searchType": component.get("v.scSearchType"),
        //     "orderBy": "1",
        //     "client" : "",
        //     "product" : "",
        //     "campaignName" : "",
        //     "cancelType" : component.get("v.scCancelType"),
        //     "serLimit" : null,
        //     "campaignOwner" : "",
        // });
        
        // action.setCallback(this, function(res1) {
        //     var state = res1.getState();
        //     if (state == "SUCCESS") {                
        //         this.displayDataSet(component, res1.getReturnValue());
        //     } else if (state === "ERROR") {
        //         $A.log("callback error", res1.getError());
        //     }
        //     // スピナー
        //     this.spinnerToggle(component);
        // });
        // $A.enqueueAction(action);
    },
    displayDataSet : function (component, responseValue) {
        var today = new Date();
        var campaignList = component.get("v.campaignList");
        campaignList = [];
        // var campaignMap = new Map();
        var num = 0;
        for(var campaignValue of responseValue) {
            var mediaPlanObjList = [];
            var estimateDataList = [];
            var estimateId = "";
            var estimateName = "";
            var background = "";
            var mediaPlansCount = 0;
            var haveToOrder = false;
            var isPlanning = false;
            var hasPlan = false;
            if (campaignValue.MediaPlans__r != undefined && campaignValue.MediaPlans__r != null) {
                var planningcountMP = 0;
                var ProgressingCount = 0;
                hasPlan = true;
                mediaPlansCount = campaignValue.MediaPlans__r.length;
                for (var estimateObj of campaignValue.MediaPlans__r) {                    
                    ProgressingCount = 0;
                    var fontColor = "";
                    var billingValue = "";
                    var executingValue = "";
                    var orderValue = "";
                    var planningValue = "";
                    var backgroundFlag = true;
                  
                    if (estimateObj.Status__c == "Billing" || estimateObj.Billed__c) {
                        billingValue = estimateObj.Status__c;
                        backgroundFlag = false;
                    } else if (estimateObj.Status__c == "Executing" || estimateObj.Status__c == "Execution Completed") {
                        backgroundFlag = false;
                        executingValue = estimateObj.Status__c;
                    } else if (estimateObj.PO__c == null || estimateObj.PO__c == undefined || estimateObj.PO__c == "") {
                        planningValue= estimateObj.Status__c;
                    } else {
                        backgroundFlag = false;
                        orderValue= estimateObj.Status__c;
                    }
                    if (estimateObj.Estimate__r != null && estimateObj.Estimate__r != undefined && estimateObj.Estimate__r != ''){
                        if (estimateObj.Estimate__r.Status__c == 'Order' && estimateObj.Status__c != 'Canceled'){
                            planningcountMP++;
                            if(estimateObj.ExistsPlanDetail__c == false) {
                                haveToOrder = true;
                            }
                        }
                    }
                    if(estimateObj.Status__c == 'Draft' || estimateObj.Status__c == 'Estimate') {
                        isPlanning = true;
                    }
                    
                    var startTime = new Date();
                    if (estimateObj.StartDate__c != null && estimateObj.StartDate__c != "") {
                        startTime = new Date(Date.parse(estimateObj.StartDate__c));                        
                    }
                    // if (startTime < today && backgroundFlag) {
                    //     background = "fontColorRed";
                    //     fontColor = "fontColorRed";
                    // }

                    if ((estimateId != estimateObj.Estimate__c)) {
                        if (estimateId.length > 0) {
                            var estimateData = {
                                background : "#ffffe0",
                                estimateId : estimateId,
                                estimateName : estimateName,
                                estimateFlag : true,
                                mediaPlanDataList : mediaPlanObjList
                            };
                            estimateDataList.push(estimateData);
                            mediaPlanObjList = [];

                        }
                        
                        estimateId = estimateObj.Estimate__c;
                        if (estimateObj.Estimate__c == null || estimateObj.Estimate__c == undefined || estimateObj.Estimate__c == "") {
                            estimateName = "No Estimate";
                        } else {
                            estimateName = estimateObj.Estimate__r.Name;
                        }
                    }
                    
                    var mediaPlanData = {
                        mediaPlanName : (estimateObj.Media__c == null || estimateObj.Media__c == "" ? "" : estimateObj.Media__r.Name),
                        startDate : estimateObj.StartDate__c,
                        endDate : estimateObj.EndDate__c,
                        planningValue : planningValue,
                        orderValue : orderValue,
                        executingValue : executingValue,
                        billingValue : billingValue,                        
                        fontColor : fontColor,
                        Cancel : estimateObj.Cancel__c
                    };
                    mediaPlanObjList.push(mediaPlanData);
                    var orderCount = 0;
                    var executingCount = 0;
                    var billingCount = 0;
                    var planningCountMPD = 0;
                    var mpdcount = 0;
                    var cancelCount = 0;
                
                    var passCount = false;
                    if (campaignValue.MediaPlanDetail__r != undefined && campaignValue.MediaPlanDetail__r != null){
                        mpdcount = campaignValue.MediaPlanDetail__r.length;
                        // console.log('mpdcount  : ' + mpdcount);
                        for (var mpdObj of campaignValue.MediaPlanDetail__r){
                            // console.log('here  : ' );
                            // if(mpdObj.MediaPlan__r.Id == estimateObj.Id && passCount == false) {
                            //     console.log('here  : ');
                            //     ProgressingCount ++;
                            //     passCount = true;
                            // }
                            if(mpdObj.Campaign__r.Id == estimateObj.Campaign__r.Id){
                                if (mpdObj.Status__c == 'Billing Completed') {
                                    // mpdObj.Status__c == "Billing (In Progress)" || 
                                    billingValue = mpdObj.Status__c;
                                    backgroundFlag = false;
                                    billingCount ++;
                                    executingCount++;
                                    orderCount++;
                                    planningCountMPD++
                                }
                                else if(mpdObj.Status__c == "Billing (In Progress)"){
                                    billingValue = mpdObj.Status__c;
                                    backgroundFlag = false;
                                    billingCount += 0.5;
                                    executingCount++;
                                    orderCount++;
                                    planningCountMPD++                                    
                                }
                                else if (mpdObj.Status__c == "Executing") {
                                    backgroundFlag = false;
                                    executingValue = mpdObj.Status__c;
                                    executingCount++;
                                    orderCount++;
                                    planningCountMPD++
                                } else if (mpdObj.Status__c == 'Ordered to Buyer' || mpdObj.Status__c == 'IO Created' || mpdObj.Status__c == 'Revising' ) {
                                    orderValue= mpdObj.Status__c;
                                    backgroundFlag = false;
                                    orderCount++
                                    planningCountMPD++
                                } else if(mpdObj.Status__c == 'Canceled'){
                                    backgroundFlag = false;
                                    cancelCount ++;
                                }
                            }
                        }
                    } 
                    
                }

                if (mediaPlanObjList.length > 0) {
                    var estimateData = { 
                            estimateId : estimateId,
                            estimateName : estimateName,
                            mediaPlanDataList : mediaPlanObjList
                        };
                    estimateDataList.push(estimateData);
                    mediaPlanObjList = [];
                }
            }

            var billingtyle = "transparent";
            var executingStyle = "transparent";
            var orderStyle = "transparent";
            var planningStyle = "transparent";
            var planningcount = planningCountMPD + planningcountMP;
            mpdcount = mpdcount - cancelCount;
            
            // console.log('-------------------------------------------------------------------------------------' );
            // if (orderCount != 0 && orderCount != undefined) {
            //     if (orderCount != mpdcount ) { //+ countGap
            //         //orderStyle = "#0070d2"; 
            //         orderStyle = "#4bca81";
            //     } else {
            //         orderStyle = "#CFD8DC";
            //     }                
            // }
            
            if (orderCount != 0 && orderCount != undefined) {
                if (haveToOrder) { 
                    //orderStyle = "#0070d2"; 
                    orderStyle = "#4bca81";
                } else {
                    orderStyle = "#CFD8DC";
                }                
            }
            
            if (executingCount != 0 && executingCount != undefined) {
                if (executingCount != mpdcount) {
                    //executingStyle = "#0070d2";
                    executingStyle = "#4bca81";
                } else {
                    executingStyle = "#CFD8DC";
                }
            }

            if (billingCount != 0 && billingCount != undefined) {
                if (billingCount != mpdcount) {
                    //billingtyle = "#0070d2";
                    billingtyle = "#4bca81";
                } else {
                    billingtyle = "#CFD8DC";
                }               
            }

            if(hasPlan) {
                if (isPlanning){
                    planningStyle = "#4bca81";
                } else {
                    planningStyle = "#CFD8DC";
                }      
            }
                                    
            
            // if (planningcount != 0 && planningcount != undefined){
            //     if (planningcount != mediaPlansCount+mpdcount){
            //         //planningStyle = "#0070d2";
            //         planningStyle = "#4bca81";
            //     } else {
            //         planningStyle = "#CFD8DC";
            //     }                               
            // }


            
            // if (planningcount == 0){
            //     planningStyle = "#CFD8DC";
            // }
            
            var campaignData = {
                idx : num,
                selected : false,
                background : background,
                clientId : campaignValue.Client__c,
                clientName : campaignValue.Client__r.Name,
                productId : campaignValue.Product__c,
                productName : campaignValue.Product__r.Name,
                num : campaignValue.Id + '-' + num,
                campaignId : campaignValue.Id,
                campaignName : campaignValue.Name,
                Cancel : campaignValue.Cancel__c,
                startDate : campaignValue.StartDate__c,
                endDate : campaignValue.EndDate__c,
                planningStyle : planningStyle,
                orderStyle : orderStyle,
                orderDisplay : "",
                executingStyle : executingStyle,
                executingDisplay : "",
                billingtyle : billingtyle,
                billingDisplay : "",
                estimateDataList : estimateDataList,
                recordTypeName: campaignValue.RecordType.Name,
                OwnerName : campaignValue.Owner.Name
            };
            // campaignMap.set(campaignData.campaignId, estimateDataList);
            campaignData.estimateDataList = [];
            campaignList.push(campaignData);
            
            num++;
            planningCountMPD = 0;
            planningcountMP = 0;
            billingCount = 0;
            executingCount = 0;
            mpdcount = 0;
            mediaPlansCount = 0;
            orderCount = 0;
        }
        component.set("v.campaignList", campaignList);
        // component.set("v.campaignMap", campaignMap);
    },
    setDefaultDate : function (component) {
        let today = new Date();
        const lastDay = new Date(today.getFullYear(), (today.getMonth() + 1), 0);
        component.find("searchStartDate").set("v.value", today.getFullYear() + "-" + (today.getMonth() + 1) + "-" + 1);
        component.find("searchEndDate").set("v.value", lastDay.getFullYear() + "-" + (lastDay.getMonth() + 1) + "-" + lastDay.getDate());
    },
    checkValidation: function(component) {
        // Start Date > End Date
        let start = new Date(Date.parse(component.find("searchStartDate").get("v.value")));
        let end = new Date(Date.parse(component.find("searchEndDate").get("v.value")));
        if (start > end) {
            // 24.08.08 수정
            // this.showMessage("The Start Date must be before the End Date.", "error");
           this.showMessage("The Start Date must be before the End Date.", "warning");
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

    checkAdmin : function(component) {
        return this.fetchData(component, 'isAdminUser', {});
    }
  

  
})