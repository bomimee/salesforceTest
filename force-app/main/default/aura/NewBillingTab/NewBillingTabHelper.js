({
    nullToZero : function(changeObj) {
        if (changeObj == null || changeObj == undefined || changeObj == "") {
            changeObj = 0;
        }
        return changeObj;
    },
    autoMCAmount : function(mediaPlan, billingDetail) {
        const actualCost = this.nullToZero(billingDetail.ActualCost__c);
        const mc = this.nullToZero(mediaPlan.MC__c);
        const mcAmount = Math.round(actualCost * mc / 100);

        billingDetail.MediaCommissionForActual__c = mcAmount;
        billingDetail.MediaCommissionForBilling__c = mcAmount;
    },
    autoACAmount : function(mediaPlan, billingDetail) {
        const actualCost = this.nullToZero(billingDetail.ActualCost__c);
        const mcAmount = this.nullToZero(billingDetail.MediaCommissionForActual__c);
        const mediaNet = actualCost - mcAmount;

        const ac = this.nullToZero(mediaPlan.AC__c);
        const acAmount = Math.round(mediaNet * ac / 100);

        billingDetail.AgencyCommissionForActual__c = acAmount;
        billingDetail.AgencyCommissionForBilling__c = acAmount;
    },
    showActionErrorMessage: function (res) {
        let message = "error.";
        for (let errorObj of res.getError()) {
            if (errorObj.pageErrors) {
                for (let pageErrorObj of errorObj.pageErrors) {
                    message = pageErrorObj.message;
                    break;
                }
            } else {
                message = errorObj.message;
                break;
            }
        }
        this.showMessage(message, "error");
    },
    showMessage: function (message, type) {
        let title = "Success!";
        let durationTaost = 5000;
        if (type == "error") {
            title = "Error!";
            durationTaost = 10000;
        }// 24.08.09 수정
        else if(type == "warning") {
            title = "Warning!";
            durationTaost = 10000;
        }

        let toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": title,
            "message": message,
            "type": type,
            "duration":durationTaost
        });
        toastEvent.fire();
    },


    createModal: function(component, modalComent, param, buttonInfo, header, cssClass, callbackFunction) {
        $A.createComponents([
            ['c:FileUploadConfirmModal', {
                coments: modalComent,
                param: param,
                actionType : 'Cancel',
                fromComponentId: component.getGlobalId()
            }],
            ['c:ModalFooter', {}]
        ], function(components, status, error) {
            if (status === "SUCCESS") {
                let modalBody = components[0];
                let modalFooter = components[1];
                modalFooter.createButton(modalBody, buttonInfo);

                component.find('overlayLib').showCustomModal({
                    header: header,
                    body: modalBody,
                    footer: modalFooter,
                    showCloseButton: true,
                    cssClass: cssClass,
                    closeCallback: callbackFunction
                });
            }
        });
    },

    createDeleteModal: function(component, modalComent, param, buttonInfo, header, cssClass, callbackFunction) {
        $A.createComponents([
            ['c:FileUploadConfirmModal', {
                coments: modalComent,
                param: param,
                fromComponentId: component.getGlobalId()
            }],
            ['c:ModalFooter', {}]
        ], function(components, status, error) {
            if (status === "SUCCESS") {
                let modalBody = components[0];
                let modalFooter = components[1];
                modalFooter.createButton(modalBody, buttonInfo);

                component.find('overlayLib').showCustomModal({
                    header: header,
                    body: modalBody,
                    footer: modalFooter,
                    showCloseButton: true,
                    cssClass: cssClass,
                    closeCallback: callbackFunction
                });
            }
        });
    },

    fetchData: function(component, helper, method, param) {
        return new Promise($A.getCallback(function(resolve, reject) {
            try {
                console.log('fetchData.param : ' + JSON.stringify(param));
                console.log('fetchData.method : ' + method);

                let action = component.get('c.' + method);
                action.setParams(param);
                action.setCallback(this, function(res) {

                    let state = res.getState();
                    console.log(state);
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
                console.log('---------end fetch');
            } catch (ex) {
                console.log('------------------------', ex);
            }

        }));
    },

    isStringEmpty: function(str){
		if(typeof str == "undefined" || str == null || str == "")
			return true;
		else
			return false ;
	},

    // 비율 계산
    setRateChange : function(component, event, helper, field,currentBillingList){
        let self = this;
        console.log(' setRateChange');
        let estimateList = component.get("v.estimateList");
        let feePlanRateMap = component.get('v.feePlanRateMap');
        let mCACpercentMap = component.get('v.mCACpercentMap');
        let totalMap ={};
        let planCostMap ={};
        let mdeiaPlanByMerged ={};
       
        for (let estimateObj of estimateList) {
            for (let planObj of estimateObj.mediaPlans) {
                //console.log(JSON.stringify(planObj),' :: planObj');
                //planObj.MC__c , planObj.AC__c
                //if (!$A.util.isEmpty(planObj.BillingDetails__r)) {
                    for (let billingDetailObj of planObj.BillingDetails__r) {   
                        //console.log(JSON.stringify(billingDetailObj),' ::: billingDetailObj');                     
                        if(billingDetailObj.IsMerged__c) {
                            let totalPlanCost = billingDetailObj.PlanCost__c == null ? 0 : billingDetailObj.PlanCost__c;
                            let totalActualCost = billingDetailObj.ActualCost__c == null ? 0 : billingDetailObj.ActualCost__c;
                            let totalAC = billingDetailObj.AgencyCommissionForActual__c == null ? 0 : billingDetailObj.AgencyCommissionForActual__c; 
                            let totalMC = billingDetailObj.MediaCommissionForActual__c == null ? 0 : billingDetailObj.MediaCommissionForActual__c;
                            totalMap[`${billingDetailObj.MediaPlan__c}totalPlanCost`] = totalPlanCost;
                            totalMap[`${billingDetailObj.MediaPlan__c}totalActualCost`] = totalActualCost;
                            totalMap[`${billingDetailObj.MediaPlan__c}totalAC`] = totalAC;
                            totalMap[`${billingDetailObj.MediaPlan__c}totalMC`] = totalMC;
                            mdeiaPlanByMerged[`${billingDetailObj.MediaPlan__c}`] = billingDetailObj.IsMerged__c;
                            /**
                             * Ac 금액도 반영되도록 수정 해야함. Actual Cost 입력 시 퍼센트 값 있을 경우 Ac MC 반영
                             */
                        } else {
                            if(billingDetailObj.MediaType__c.includes('Fee')) {
                                // console.log(billingDetailObj.AgencyCommissionForActual__c,' billingDetailObj.AgencyCommissionForActual__c');
                                //planCostMap[`${billingDetailObj.Id}`] = billingDetailObj.AgencyCommissionForActual__c;
                            } else {
                                planCostMap[`${billingDetailObj.Id}`] = billingDetailObj.PlanCost__c;
                            }
                        }
                    }
                    planObj.BillingDetails__r.forEach(element => {
                        if(mdeiaPlanByMerged[`${element.MediaPlan__c}`] !=null && mdeiaPlanByMerged[`${element.MediaPlan__c}`] && !element.IsMerged__c) {
                            // console.log(element.MediaType__c,' :: element.MediaType__c');
                            const rowPlan   = self.toNum(planCostMap[element.Id], 0);
                            const totalPlan = self.toNum(totalMap[`${element.MediaPlan__c}totalPlanCost`], 0);
                            
                            let planRate = 0;
                            if(element.MediaType__c.includes('Fee')) {
                                planRate = feePlanRateMap[`${element.Id}`];
                            } else {
                                planRate = self.divideHalfUp(rowPlan, totalPlan, 8);
                            }
                            if(element.MediaType__c.includes('Fee')) {
                                element.AgencyCommissionForActual__c    = self.halfUp(planRate * self.toNum(totalMap[`${element.MediaPlan__c}totalAC`], 0), 0);
                            } else {
                                element.ActualCost__c                   = self.halfUp(planRate * self.toNum(totalMap[`${element.MediaPlan__c}totalActualCost`], 0), 0);
                                element.AgencyCommissionForActual__c    = self.halfUp(planRate * self.toNum(totalMap[`${element.MediaPlan__c}totalAC`], 0), 0);
                                element.MediaCommissionForActual__c     = self.halfUp(planRate * self.toNum(totalMap[`${element.MediaPlan__c}totalMC`], 0), 0);
                            } 
                        }

                        if(field === 'ActualCost__c') {
                            const mcChageBilling = currentBillingList.find(item => item.Id === element.Id);
                            if(mCACpercentMap[`${element.MediaPlan__c}AC`] > 0 && mcChageBilling ) {
                                const commission = element.ActualCost__c * mCACpercentMap[`${element.MediaPlan__c}AC`] / 100;
                                console.log(commission,' :: AC commission');
                                element.AgencyCommissionForActual__c = parseFloat(commission.toFixed(13));
                                console.log(element.AgencyCommissionForActual__c, ' element.AgencyCommissionForActual__c');
                            }
                            if(mCACpercentMap[`${element.MediaPlan__c}MC`] > 0  && mcChageBilling) {
                                const commission = element.ActualCost__c * mCACpercentMap[`${element.MediaPlan__c}MC`] / 100;
                                console.log(commission,' :: MC commission');
                                element.MediaCommissionForActual__c = parseFloat(commission.toFixed(13));
                                console.log(element.MediaCommissionForActual__c, ' :: element.MediaCommissionForActual__c');
                            }
                            
                        }
                        

                    });
   
                }
            //}
        }
        component.set('v.estimateList',estimateList);
    },

    halfUp: function(value, scale) {
        if (scale === undefined || scale === null) { scale = 0; }
        var k = Math.pow(10, scale);
        var mag = Math.abs(Number(value)) * k;
        var rounded = Math.round(mag);  // ties -> up
        return (value >= 0) ? (rounded / k) : -(rounded / k);
    },

    toNum: function(v, def) {
        if (def === undefined || def === null) { def = 0; }
        var n = Number(v);
        // console.log(n,' :: n');
        // console.log(isFinite(n),' test11');
        return isFinite(n) ? n : def;
    },

    // 0 나눗셈 방지 + 소수 8자리 HALF_UP 나눗셈 (Apex divide(..., 8, HALF_UP) 대응)
    divideHalfUp: function(numerator, denominator, scale) {
        if (scale === undefined || scale === null) { scale = 8; }
        var a = this.toNum(numerator, 0);
        var b = this.toNum(denominator, 0);
        if (b === 0) { return 0; }
        var q = a / b;
        return this.halfUp(q, scale);
    },
        
    

})