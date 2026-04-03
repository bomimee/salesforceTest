/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 09-13-2024
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   03-20-2024   geonsang.park@sobetec.com   Initial Version
**/
({
    init : function(component, event, helper) {
        let campaignId = component.get("v.campaignId");
        component.set("v.isLoaded", false);

        let today = new Date();
        let year = today.getFullYear();
        let month = today.getMonth()+1;
        let billingMonth = year + '-' + month;
        component.set("v.seaConBillingMonth", billingMonth);
        component.find("searchStartDate").set("v.value", today.getFullYear() + "-" + (today.getMonth() + 1) + "-" + 1);
        component.set("v.seaConSearchType", "1");

        // Billing From particular Campaign
        if (!$A.util.isEmpty(campaignId)) {
            component.set("v.seaConMediaPlanObj.Campaign__c", campaignId);
        }

        component.set('v.selectedTotalRows', 0);
        component.set('v.selectedTotalCost', 0);
        component.set('v.selectedTotalGrossCost', 0);
        component.set('v.selectedTotalAgencyCommission', 0);
        component.set('v.selectedTotalMediaCommission', 0);

        helper.fetchData(component, 'getIsEditUnable', null)
        .then($A.getCallback(function(response) {
            // if(component.get('v.isEditUnable') != true){
                component.set("v.isEditUnable", response);
            // }
            return helper.fetchData(component, 'getAgencyList', null);
        })).then($A.getCallback(function(response) {
            var searchAgency = component.get('v.searchAgency');
            for (let agency of response) {
                searchAgency.push(agency)
            }
            component.set("v.searchAgency", searchAgency);
            return helper.fetchData(component, 'getMyAgency', null);
        })).then($A.getCallback(function(response) {
            component.set("v.selectAgency", response);
        })).catch(function(response){
            helper.showActionErrorMessage('Error');
            $A.log("callback error");
		}).finally(() => {
            helper.spinnerToggle(component);
            helper.searchPlan(component);
        })
    },

    handleExpand : function(component, event, helper) {
        var expandValue = component.get("v.expandALL");
        component.find('NewBillingTab').set("v.expandHandle", expandValue);
        let estimateList = component.get("v.estimateList");
        if ($A.util.isEmpty(estimateList)) {
            return;
        }

        if (expandValue) {
            for (let estimateObj of estimateList) {
                for (let mediaPlan of estimateObj.mediaPlans) {
                    mediaPlan.IsChecked__c = true;
                }
            }
        } else {
            for (let estimateObj of estimateList) {
                for (let mediaPlan of estimateObj.mediaPlans) {
                    mediaPlan.IsChecked__c = false;
                }
            }
        }
        component.set("v.estimateList", estimateList);
    },

    doSearch : function(component, event, helper) {
        // if (!helper.billingMonth(component)){
        //     helper.showMessage("Billing Month is not the Correct [MM/yyyy].", "error");
        //     return;
        // }
        component.set("v.isLoaded", false);
        // 검색의 경우에만 NewBillingTab의 search 변수값 제어
        component.set('v.isNewBillingTabSearch',true);
        //console.log(childCmp.get('v.isSearch'), ' v.isSearch');
        // helper.spinnerToggle(component);
        helper.searchPlan(component);
    },
    doSave : function(component, event, helper) {
        let billingDetailList = [];
        // let mediaPlanList = [];
        let estimateList = component.get("v.estimateList");
        if ($A.util.isEmpty(estimateList)) {
            return;
        }
        console.log(estimateList);
        for (let estimateObj of estimateList) {
            for (let planObj of estimateObj.mediaPlans) {
                let sumOfActualCost = 0;
                let sumOfACAmount = 0;
                let sumOfMCAmount = 0;
                let sumOfAgencyCommission = 0;
                if (!$A.util.isEmpty(planObj.BillingDetails__r)) {
                    for (let billingDetailObj of planObj.BillingDetails__r) {
                        if (!helper.billingDetailCheck(billingDetailObj, planObj.Name, "0", planObj)) {
                            return;
                        }
                        // 2024-02-01
                        if (billingDetailObj.ActualCost__c > billingDetailObj.PlanCost__c && billingDetailObj.Billing__r == null) {
                            // 24.08.09 수정
                            // helper.showMessage('[' + billingDetailObj.Name +  ']  Billing Cost cannot be greater than the Actual Cost.', 'error');
                            helper.showMessage('[' + billingDetailObj.Name +  ']  Billing Cost cannot be greater than the Actual Cost.', 'warning');
                            return;
                        }
                        
                        if(!billingDetailObj.Credit_Note__c){
                            billingDetailList.push(billingDetailObj);
                        }
                        sumOfActualCost += parseInt(helper.nullToZero(billingDetailObj.ActualCost__c));
                        sumOfACAmount += parseInt(helper.nullToZero(billingDetailObj.AgencyCommissionForActual__c));
                        sumOfMCAmount += parseInt(helper.nullToZero(billingDetailObj.MediaCommissionForActual__c));
                        sumOfAgencyCommission += parseInt(helper.nullToZero(billingDetailObj.AgencyCommissionForActual__c));
                        // uncheck the LineCheck__c
                        billingDetailObj.LineCheck__c = false;
                    }
                }
                // if (!planObj.MediaType__c.includes('Fee') && sumOfActualCost > planObj.GrossCost__c){
                //     helper.showMessage("The sum of each Actual Cost cannot be greater than the Gross Cost of Media Plan.  " + "[Media Plan : " + planObj.Name + "]", "error");
                //     return;
                // }
                // if (!planObj.MediaType__c.includes('Fee') && !planObj.Media__r.Media_Type__r.ViewType__c.includes('Digital') && sumOfACAmount > Math.round(planObj.AgencyCommission__c) && !planObj.IsMerged__c && planObj.BillingDetails__r.Billing__c == null){
                //     helper.showMessage("The sum of each AC Amount cannot be greater than the AC Amount of Media Plan.  " + "[Media Plan : " + planObj.Name + "]", "error");
                //     return;
                // }
                // if (!planObj.MediaType__c.includes('Fee') && sumOfMCAmount > Math.round(planObj.MediaCommission__c)){
                //     helper.showMessage("The sum of each MC Amount cannot be greater than the MC Amount of Media Plan.  " + "[Media Plan : " + planObj.Name + "]", "error");
                //     return;
                // }
                // if (planObj.MediaType__c.includes('Fee') && !planObj.MediaType__c.includes('digital') && sumOfAgencyCommission > Math.round(planObj.AgencyCommission__c) && !planObj.IsMerged__c && planObj.BillingDetails__r.Billing__c == null){
                //     helper.showMessage("The sum of each Agency Commission cannot be greater than the Agency Commission of Media Plan.  " + "[Media Plan : " + planObj.Name + "]", "error");
                //     return;
                // }
                // mediaPlanList.push({'sobjectType':'MediaPlan__c','Id':planObj.Id,'Billed__c':planObj.Billed__c});
            }
        }
        // if (!helper.billingMonth(component)){
        //     helper.showMessage(" Billing Month is not the Correct [yyyy-MM].", "error");
        //     return;
        // }
        console.log(JSON.stringify(billingDetailList),' ::: billingDetailList');
        helper.spinnerToggle(component);
        helper.saveBillingDetails(component, billingDetailList);
    },
    doNewBilling : function(component, event, helper) {
        if (!window.confirm('Have you saved the latest information yet?')) {
            console.log('do new billing');
            return;
        }

        if (!window.confirm('Has the transaction statement been attached?')) {
            return;
        }

        let forLoopStop = false;
        let estimateList = component.get("v.estimateList");
        for (let estimateObj of estimateList) {
            for (let planObj of estimateObj.mediaPlans) {
                if (!$A.util.isEmpty(planObj.BillingDetails__r)) {
                    for (let billingDetailObj of planObj.BillingDetails__r) {
                        if (billingDetailObj.LineCheck__c && planObj.IsMerged__c) {
                            forLoopStop = true;
                            if (!window.confirm('Some of the selected Media Plans have been merged. Have you checked?')) {
                                return;
                            }
                        }
                    }
                }
                if(forLoopStop) break;
            }
            if(forLoopStop) break;
        }

        if ($A.util.isEmpty(estimateList)) {
            return;
        }

        let mergedPlanList = [];
        let billingDetailList = [];
        let campaignId = '';
        console.log(JSON.stringify(estimateList), ' ::::: estimateList');
        for (let estimateObj of estimateList) {
            console.log('1');
            for (let planObj of estimateObj.mediaPlans) {
                console.log('2');
                if (!$A.util.isEmpty(planObj.BillingDetails__r)) {
                    console.log('3');
                    for (let billingDetailObj of planObj.BillingDetails__r) {     
                        console.log('4');
                        if (billingDetailObj.LineCheck__c) {
                            console.log('5');
                            if (!helper.billingDetailCheck(billingDetailObj, planObj.Name, "1", planObj)) {
                                return;
                            }
                            // Check the same Campaign
                            if (!$A.util.isEmpty(campaignId) && estimateObj.campaignId != campaignId) {
                                // 24.08.09 수정
                                // helper.showMessage("Please select the same Campaign.", "error");
                                helper.showMessage("Please select the same Campaign.", "warning");
                                return;
                            }     
                            console.log('6');
                            campaignId = estimateObj.campaignId;
                            // if(planObj.AC__c != 0){
                            //     billingDetailObj.AgencyCommissionForActual__c = 
                            // }
                            console.log('7');
                            billingDetailList.push(billingDetailObj);
							console.log('8');
                            mergedPlanList.push(billingDetailObj.MediaPlan__c);
                        }
                    }
                }
            }
        }

        console.log('billingDetailList ::: ' , JSON.stringify(billingDetailList,null,2));        
        let setDate = new Set();
        for(let obj of billingDetailList){            
            let dateValue = obj.MediaPlanDetail__r.BillingYear__c + '-' + obj.BillingMonth__c;            
            setDate.add(dateValue);
        }
        if(setDate.size > 1){
            // 24.08.09 수정            
            // helper.showMessage("The billing Month can't be different.", "error");
            helper.showMessage("The billing Month can't be different.", "warning");
            return;
        }
        if ($A.util.isEmpty(billingDetailList)) {
            // 24.08.09 수정
            // helper.showMessage("Please select at least one Billing Detail.", "error");
            helper.showMessage("Please select at least one Billing Detail.", "warning");
            return;
        }

        helper.spinnerToggle(component);
        console.log(JSON.stringify(billingDetailList),' ::: billingDetailList');
        helper.createBilling(component, billingDetailList, helper);
    },
    // Search Box Open
    handleClick : function(component, event, helper){
        //component.set("v.isIconClicked", !isIconClicked);
        var istoggle = component.get("v.doOpenSearchBox");
        if(istoggle){
            component.set('v.doOpenSearchBox', false);
        }else{
            component.set('v.doOpenSearchBox', true);
        }
    },
    doSorting : function(component, event, helper){        
        let sortList = component.get('v.sortList');
        sortList.push(
            {'label':'Item No','value':'Name'},
            {'label':'Estimate No','value':'Estimate__r.Name'},
            {'label':'Start Date','value':'StartDate__c'},
            {'label':'End Date','value':'EndDate__c'},
            {'label':'Media','value':'Media__r.Name'},
            {'label':'Vendor','value':'Vendor__r.Name'},
            {'label':'Gross Cost','value':'GrossCost__c'},
            {'label':'MC %','value':'MC__c'},
            {'label':'AC %','value':'AC__c'},
            {'label':'AC Amount','value':'AgencyCommission__c'},
            {'label':'Media Net','value':'MediaNet__c'},
            {'label':'Client Cost','value':'CTC__c'},
            {'label':'Billed','value':'Billed__c'},
            {'label':'Merged','value':'IsMerged__c'}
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
        var params = event.getParam('strOrderBy');
        console.log(params);
        component.set('v.isOrderBy',params);
        helper.searchPlan(component);
    }, 


    openApproval : function(component, event, helper){
        if(component.find('NewBillingTab').get('v.isBillingCheck')) {
            helper.showMessage("You cannot request to cancel the Order Request once the Billing Request has already been processed.", "warning");
            return;
        }
        if(component.find('NewBillingTab').get('v.mediaPlanIdList') > 1) {
            helper.showMessage("Only a single Order Request cancellation is allowed", "warning");
            return;
        }

        if(!component.find('NewBillingTab').get('v.mediaPlanId')) {
            helper.showMessage("Please select at least one Media Plan.", "warning");
            return;
        } //\u2007\u2007\u2002\u2002 \u2028 //\u2028\u2029\u000D\u000A\u0085\u000B
        let message = ` *Media Plan Detail, Order, IO, Billing Detail 모두 삭제됩니다. 그래도 Order Request로 되돌리시겠습니까?`
        helper.openConfirm(message, 'default', 'headerless')
            .then($A.getCallback(function(result) {
                if(result) {
                    
                    component.set('v.title', 'Manager Approval');
                    component.set('v.recordId', component.find('NewBillingTab').get('v.mediaPlanId'));
                    console.log(component.get('v.title'), '    test1111');
                    console.log(component.get('v.recordId'), '    recordId');
                    helper.handleApprovalOpen(component, event, helper);
                }
            }))
            .catch(error => {
                console.error("Error during confirmation:", error);
            });
    },

    //승인창에서 받은 이벤트 처리 
    // 스탠다드화면이 아닌 아우라 모달을 호출하는 경우 모달별 Param정보 수신
    handleCompEvent: function (component, event, helper) {
        var action = event.getParam("actionName");
        //var message = event.getParam("message");
        if(action =='Approve') {
            component.set('v.actionType',action)
            console.log(component.get('v.actionType'), ' component get ');
            $A.enqueueAction(component.get('c.doSearch'));
            //component.set("v.isLoaded", false);
            // helper.searchPlan(component);
        }
        
    }, 
})