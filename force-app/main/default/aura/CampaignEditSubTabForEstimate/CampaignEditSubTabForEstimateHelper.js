/**
 * @description       :
 * @author            : geonsang.park@sobetec.com
 * @group             :
 * @last modified on  : 2024-09-27
 * @last modified by  : chungwoo.lee@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   03-08-2024   geonsang.park@sobetec.com   Initial Version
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
    injectComponent: function (name, attribute, target) {
        $A.createComponent(
            name,
            attribute,
            function (contentComponent, status, error) {
                if (status === "SUCCESS") {
                    target.set('v.body', contentComponent);
                } else {
                    throw new Error(error);
                }
            }
        );
    },
    spinnerToggle: function (component) {
        var spinner = component.find("mySpinner");
        $A.util.toggleClass(spinner, "slds-hide");
    },
    showActionErrorMessage: function (res) {
        var message = "error.";
        console.log(res.getError());
        for (var errorObj of res.getError()) {
            if (errorObj.pageErrors) {
                for (var pageErrorObj of errorObj.pageErrors) {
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
        var title = "Success!";
        if (type == "error") {
            title = "Error!";
        } 
        // 24.08.08 수정
        else if(type == "warning") {
            title = "Warning!";
        }
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": title,
            "message": message,
            "type": type
        });
        toastEvent.fire();
    },

    /**
     * Client Approval 실행 로직. 컨트롤러 clientApproval 및 SIS 체크 통과 후 콜백에서 호출.
     */
    doClientApproval: function (component, event, helper) {
        component.set("v.commentsDisable", false);
        var estimateObj = component.get("v.estimateObj");
        var uploadFiles = component.get('v.clientConfirmedCocument');
        var param = {"recordId": estimateObj.Id};
        if (uploadFiles == null || uploadFiles.length <= 0) {
            helper.showMessage('You must have one or more files attached.', "warning");
            return;
        }
        if (estimateObj.ApprovedComment__c == '' || estimateObj.ApprovedComment__c == null) {
            helper.showMessage('Please provide a reason', "warning");
            return;
        }
        if (!window.confirm('Is this estimate confirmed by client?')) {
            return;
        }
        helper.spinnerToggle(component);
        helper.fetchData(component, 'chkSendEmail', param)
            .then($A.getCallback(function (response) {
                if (response == 'Received') {
                    helper.showMessage('This data has already been done approval process.', "warning");
                } else {
                    var confirmParam = {"estimateObj": estimateObj};
                    return helper.fetchData(component, 'clientConfirmed', confirmParam)
                        .then($A.getCallback(function (response) {
                            var retEstimateObj = response;
                            estimateObj.Status__c = retEstimateObj.Status__c;
                            estimateObj.Client_Approval__c = retEstimateObj.Client_Approval__c;
                            estimateObj.Client_Approval_By__c = retEstimateObj.Client_Approval_By__c;
                            estimateObj.ApprovedComment__c = retEstimateObj.ApprovedComment__c;
                            estimateObj.Client_Approval_Date__c = retEstimateObj.Client_Approval_Date__c;
                            estimateObj.Myself__c = retEstimateObj.Myself__c;
                            estimateObj.Approval_Status__c = retEstimateObj.Approval_Status__c;
                            estimateObj.EstimateCreatedDate__c = retEstimateObj.EstimateCreatedDate__c;
                            estimateObj.EstimateCreated__c = retEstimateObj.EstimateCreated__c;
                            component.set("v.estimateObj", estimateObj);
                            var mediaPlans = component.get("v.mediaPlanList");
                            for (var i = 0; i < mediaPlans.length; i++) {
                                if (mediaPlans[i].Estimate__c === estimateObj.Id) {
                                    mediaPlans[i].Estimate__r.Status__c = estimateObj.Status__c;
                                }
                            }
                            component.set("v.mediaPlanList", mediaPlans);
                            helper.showMessage("Success.", "success");
                            helper.editEstimateObjIdForPath(component, estimateObj.Id);
                        }))
                        .catch(function (error) {
                            console.error(error);
                            if (error && error.length && error[0].pageErrors) {
                                helper.showMessage(error[0].pageErrors[0].message, "error");
                            }
                        })
                        .finally(function () {
                            component.actionRefresh();
                        });
                }
            }))
            .catch(function (error) {
                console.error(error);
                if (error && error.length && error[0].pageErrors) {
                    helper.showMessage(error[0].pageErrors[0].message, "error");
                }
            })
            .finally(function () {
                component.set("v.isOpenClientApproval", false);
                helper.spinnerToggle(component);
                component.actionRefresh();
            });
    },

    doSearchEstimateInfo: function (component, estimateId) {
        let self = this;
        // スピナー
        console.log('start');
        this.spinnerToggle(component);
        // 見積を取得
        var action = component.get("c.getEstimateInfoAndRelsByEstimateId");
        action.setParams({
            "estimateId": estimateId            
        });
        console.log('estimateId : ' + estimateId);
        action.setCallback(this, function(res) {
            var state = res.getState();
            console.log('state : ' + state);
            if (state == "SUCCESS") {
                var estimateObj = res.getReturnValue();
                if (estimateObj != null) {
                    component.set("v.estimateObj", estimateObj);
                    var mediaPlansForEstimate = estimateObj.MediaPlan__r;
                    if (mediaPlansForEstimate != null || mediaPlansForEstimate != undefined) {
                        component.set("v.mediaPlanListForEstimate", mediaPlansForEstimate);
                    } else {
                        component.set("v.mediaPlanListForEstimate", []);
                    }
                    var attachmentsForEstimate = estimateObj.Attachments;
                    if (attachmentsForEstimate != null || attachmentsForEstimate != undefined) {
                        component.set("v.attachmentListForEstimate", attachmentsForEstimate);
                    } else {
                        component.set("v.attachmentListForEstimate", []);
                    }
                    this.editEstimateObjIdForPath(component, estimateObj.Id);                    
                    // 該当見積のPLanの見積ステータスを更新する、ステータスはWorkflowでコントロールしてよく変更があるため
                    var mediaPlans = component.get("v.mediaPlanList");
                    for (var mediaPlanObj of mediaPlans) {
                        if (mediaPlanObj.Estimate__c === estimateObj.Id) {
                            mediaPlanObj.Estimate__r.Status__c = estimateObj.Status__c;
                        }
                    }
                    
                    component.set("v.mediaPlanList", mediaPlans);

                    // 見積の承認を取得
                    var action2 = component.get("c.getApprovalHistoryInfos");
                    action2.setParams({
                        "objId": estimateObj.Id
                    });
                    action2.setCallback(this, function(res2) {
                        var state2 = res2.getState();
                        if (state2 == "SUCCESS") {
                            component.set("v.approvalHistoryList", res2.getReturnValue());
                        } else if (state2 === "ERROR") {
                            this.showActionErrorMessage(res2);
                            $A.log("callback error", res2.getError());
                        }
                        // スピナー
                        this.spinnerToggle(component);
                    });
                    $A.enqueueAction(action2);
                    // Planner Comment, Manager Comment
                    self.apexCall(component, event, self, 'getApprovalCommentByPlanner', {
                        'estimateId' : estimateObj.Id
                    })
                    .then($A.getCallback(function(result) {
                        let { r, state } = result;
                        component.set('v.approvalComment',r);
                        console.log(JSON.stringify(r), ' :: r');
                        console.log(JSON.stringify(state), ' :: state');
                    })).catch(function(error) {
                        console.log(JSON.stringify(error.message), ' :: error.message');
                    })
                } else {
                    // スピナー
                    this.spinnerToggle(component);
                }
            } else if (state === "ERROR") {
                this.showActionErrorMessage(res);
                $A.log("callback error", res.getError());

                // スピナー
                this.spinnerToggle(component);
            }
        });
        $A.enqueueAction(action);
    },
    editEstimateObjIdForPath: function (component, estimateId) {
        // 最新の情報を取得する時、パスは変更しないので、下記の方法をする。
        var estimateObjIdForPath = component.get("v.estimateObjIdForPath");
        if (!$A.util.isEmpty(estimateObjIdForPath) && estimateObjIdForPath.length === 18) {
            component.set("v.estimateObjIdForPath", estimateId.substring(0, 15));
        } else {
            component.set("v.estimateObjIdForPath", estimateId);
        }
    },
    createPlanDetailListForOrder: function (component){
        let newMediaPlanListForOrder = [];
        // split by month
        let mediaPlanList = component.get("v.mediaPlanList");
        let mediaPlanListForEstimate = component.get("v.mediaPlanListForEstimate");

        for (var mediaPlanObj of mediaPlanList) {
            if (mediaPlanObj.Estimate__c === estimateObj.Id) {
                mediaPlanObj.Estimate__r.Status__c = estimateObj.Status__c;
                newMediaPlanListForOrder.push(mediaPlanObj);
            }
        }
        console.log(mediaPlanListForEstimate);
        console.log(newMediaPlanListForOrder);


        // for(let mediaPlanObj of mediaPlanListForOrder){
        //     let newMediaPlanObj = {};
        //     const startDate = mediaPlanObj.StartDate__c;
        //     const endDate = mediaPlanObj.EndDate__c;
        //     const grossCost = mediaPlanObj.GrossCost__c;
        //     let sumPlanCost = 0;
        //     let sumOfPlanCosts = 0;

        //     let detailList = [];
        //     let betweenMonths = this.dateMonthRange(startDate, endDate);
        //     const startDateArr = startDate.split('-');
        //     const endDateArr = endDate.split('-');
        //     const diffInDays = this.getDaysBetweenTwoDates(startDate, endDate);
        //     const oneDayAmount = Math.round(grossCost / diffInDays); // 반올림

        //     newMediaPlanObj = JSON.parse(JSON.stringify(mediaPlanObj));
        //     for (let step = 0; step < betweenMonths.length; step++) {
        //         let mediaPlanDetail = {};
        //         mediaPlanDetail.BookingMonth__c = betweenMonths[step];
        //         mediaPlanDetail.BillingMonth__c = betweenMonths[step];
        //         mediaPlanDetail.Start_Date__c = startDate;
        //         mediaPlanDetail.End_Date__c = endDate;
        //         mediaPlanDetail.MediaPlan__c = mediaPlanObj.Id;
        //         mediaPlanDetail.Vendor__c = mediaPlanObj.Vendor__c;
        //         mediaPlanDetail.Media_Type__c = mediaPlanObj.MediaType__c;
        //         mediaPlanDetail.Campaign__c = mediaPlanObj.Campaign__c;

        //         // TODO : 일할 계산
        //         let tempPlanCost = 0;
        //         if (betweenMonths[step] == startDateArr[1]){ // Start Month
        //             const daysInMonth = this.getDaysInMonth(startDateArr[0], startDateArr[1]);
        //             const days = daysInMonth - parseInt(startDateArr[2]) + 1;
        //             tempPlanCost = days * oneDayAmount;
        //         }
        //         else if (betweenMonths[step] == endDateArr[1]){ // End Month
        //             const days = parseInt(endDateArr[2]);
        //             tempPlanCost = days * oneDayAmount;
        //         }else{
        //             const daysInMonth = this.getDaysInMonth(startDateArr[0], parseInt(betweenMonths[step]));
        //             tempPlanCost = daysInMonth * oneDayAmount;
        //         }

        //         mediaPlanDetail.PlanCost__c = step == betweenMonths.length-1? (grossCost-sumPlanCost) : tempPlanCost;
        //         sumPlanCost += tempPlanCost;
        //         mediaPlanDetail.ActualCost__c = mediaPlanDetail.PlanCost__c;
        //         detailList.push(mediaPlanDetail);

        //         sumOfPlanCosts += mediaPlanDetail.PlanCost__c;
        //         newMediaPlanObj.sumOfPlanCosts = sumOfPlanCosts;
        //         newMediaPlanObj.planDetailList = detailList;
        //     }
        //     newMediaPlanListForOrder.push(newMediaPlanObj);
        // }
        // component.set('v.mediaPlanListForOrder', newMediaPlanListForOrder);
        // // With Campaign Info
        // const campaignObj = component.get('v.campaignObj');
        // const betweenMonths = this.dateMonthRange(campaignObj.StartDate__c, campaignObj.EndDate__c);
        // component.set("v.bookingMonthList", betweenMonths);
        // const startDateArr = campaignObj.StartDate__c.split('-');
        // component.set("v.yearList", [parseInt(startDateArr[0]), parseInt(startDateArr[0])+1]);
    },


    createModal: function(component, modalComent, param, buttonInfo, header, cssClass, callbackFunction) {
        $A.createComponents([
            ['c:FileUploadConfirmModal', {
                coments: modalComent,
                param: param,
                fromComponentId: component.getGlobalId(),
                actionParam : 'attachEstimate'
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

    apexCall : function( component, event, helper, methodName, params ) {
        var self = this;
        return new Promise($A.getCallback(function(resolve, reject) {
            let action = component.get('c.' + methodName);

            if(typeof action !== 'undefined') {
                action.setParams(params);

                action.setCallback(helper, function(response) {
                    if (response.getState() === 'SUCCESS') {
                        resolve({'c':component, 'h':helper, 'r':response.getReturnValue(), 'state' : response.getState()});
                    } else {
                        let errors = response.getError();
                        console.log(methodName, errors);
						reject(errors);
                    }
                });
                $A.enqueueAction(action);
            }
        }));
    },
})