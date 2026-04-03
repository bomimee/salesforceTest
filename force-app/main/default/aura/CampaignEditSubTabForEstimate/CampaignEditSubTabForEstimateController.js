/**
 * @description       :
 * @author            : geonsang.park@sobetec.com
 * @group             :
 * @last modified on  : 02-11-2026
 * @last modified by  : JangJunHee
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   03-08-2024   geonsang.park@sobetec.com   Initial Version
**/
({
    init: function(component, event, helper) {
        // var action = component.get("c.getUserOfSuperiorRole");
        // 2023-11-06
        console.log('run init estimate Tab');
        new Promise(function(resolve, reject) {
            var action = component.get("c.getUserOfManager");
            action.setCallback(this, $A.getCallback(function(res) {
                var state = res.getState();
                if (state === "SUCCESS") {
                    let managerList = res.getReturnValue();
                    if (managerList && managerList.length) {
                        component.set("v.approverId", managerList[0].Id);
                        component.set("v.approverName", managerList[0].Name);
                    } else {
                        component.set("v.approverId", null);
                        component.set("v.approverName", null);
                    }
                    // ✅ 다음 then으로 managerList를 넘김
                    resolve(managerList);
                } else {
                    // ✅ 실패 시 reject로 에러 전파
                    console.log(res.getError());
                    console.log(33);                    
                    const errs = res.getError();
                    reject(errs && errs[0] ? errs[0].message : state);
                }
            }));
            $A.enqueueAction(action);
        })
        .then($A.getCallback(function(/* managerList */) {
            // 여기서 이전 결과 필요 없으면 무시해도 됨
            var estimateObj = component.get("v.estimateObj");
            // ✅ Promise 체인을 위해 반드시 return
            return helper.apexCall(
                component, event, helper,
                'getApprovalCommentByPlanner',
                { estimateId: estimateObj && estimateObj.Id }
            );
        }))
        .then($A.getCallback(function(result) {
            // helper.apexCall 이 { r, state } 형태라 가정
            let { r /*, state */ } = result;
            component.set('v.approvalComment', r || null);
        }))
        .catch($A.getCallback(function(err) {
            // 공통 에러 처리
            helper.showActionErrorMessage(err);
            $A.log("callback error", err);
        }));
        
        

    },
    doEstimateIdChange: function(component, event, helper) {
        component.set("v.estimateObjIdForPath", component.get("v.estimateObj").Id);
    },
    exEstimate: function(component, event, helper) {
        // 2018/05/16 劉 お客様が毎回確認したら面倒くさいですので、一旦コメントアウト
        // 最新情報を保存するかどうかの確認
        // if (!window.confirm('Have you saved the latest information yet?')) {
        //     return;
        // }

        var estimateObjId = event.target.id;
        console.log('estimateObjId ::: ', estimateObjId);
        helper.doSearchEstimateInfo(component, estimateObjId, helper);
    },
    doRefresh: function(component, event, helper) {
        // 2018/04/17 劉 お客様が毎回確認したら面倒くさいですので、一旦コメントアウト
        // // 最新情報を保存するかどうかの確認
        // if (!window.confirm('Would you like to reload the estimate?')) {
        //     return;
        // }

        var estimateObj = component.get("v.estimateObj");
        console.log('estimateObjid : ' + estimateObj.Id);        
        helper.doSearchEstimateInfo(component, estimateObj.Id, helper);
    },
    openApproval: function(component, event, helper) {
        if (!window.confirm('Have you saved the latest information yet?')) {
            return;
        }
        component.set("v.isOpenPopUp", true);        
        // var action = component.get("c.checkSisFileConditionsByEstimateId");
        // action.setParams({ estimateId: estimateObj.Id });
        // action.setCallback(this, function(res) {
        //     var state = res.getState();
        //     if (state === "SUCCESS") {
        //         var result = res.getReturnValue();
        //         if (result && result.valid === true) {
        //             var action2 = component.get("c.chkSendEmail");
        //             action2.setParams({ recordId: estimateObj.Id });
        //             action2.setCallback(this, function(res2) {
        //                 var state2 = res2.getState();
        //                 if (state2 === "SUCCESS") {
        //                     if (res2.getReturnValue() === "SUCCESS") {
                                
        //                     } else {
        //                         component.set("v.isSendCheck", true);
        //                     }
        //                 } else {
        //                     helper.showActionErrorMessage(res2);
        //                 }
        //             });
        //             $A.enqueueAction(action2);
        //         } else {
        //             var msg = (result && result.message) ? result.message : "SIS 문서 및 관련 문의 사항은 하기 담당자에게 문의 바랍니다. wms_kr@wppmedia.com";
        //             helper.showMessage(msg, "warning");
        //         }
        //     } else {
        //         helper.showActionErrorMessage(res);
        //     }
        // });
        // $A.enqueueAction(action);
    },

    doClose : function(component, event, helper){
        component.set("v.isOpenRejectedApproval", false);
        component.set("v.isOpenClientApproval", false);
    },

    // doApproval: function(component, event, helper) {
    //     var approverId = component.get("v.approverId");
    //     console.log('approverId : '+ approverId);
    //     if ($A.util.isEmpty(approverId)) {
    //         helper.showMessage("Please enter approver.", "error");
    //         return;
    //     }

    //     // スピナー
    //     helper.spinnerToggle(component);

    //     // 承認
    //     var action = component.get("c.approval");
    //     var estimateObj = component.get("v.estimateObj");
    //     action.setParams({
    //         "objId": estimateObj.Id,
    //         "comments": component.get("v.popUpComments"),
    //         "approverId": approverId
    //     });
    //     action.setCallback(this, function(res) {
    //         var state = res.getState();
    //         if (state == "SUCCESS") {
    //             component.set("v.approvalHistoryList", res.getReturnValue());
    //             // 20180704 ステータス変更
    //             if (estimateObj.Status__c === "Draft") {
    //                 estimateObj.Status__c = "Manager Approval";
    //             } else if (estimateObj.Status__c === "Client Approval") {
    //                 estimateObj.Status__c = "Reviewing Order";
    //             }
    //             estimateObj.PreparedBy__c = $A.get("$SObjectType.CurrentUser.Id");
    //             var today = new Date();
    //             estimateObj.PreparedDate__c = today.getFullYear() + "-" + ("0" + (today.getMonth() + 1)).slice(-2) + "-" + ("0" + today.getDate()).slice(-2);
    //             component.set("v.estimateObj", estimateObj);

    //             // 承認申請者の設定
    //             var action1 = component.get("c.updPreparedBy");
    //             action1.setParams({
    //                 "estimateId": estimateObj.Id
    //             });
    //             action1.setCallback(this, function(res1) {
    //                 var state1 = res1.getState();
    //                 if (state1 == "SUCCESS") {
    //                     var retEstimateObj = res1.getReturnValue();
    //                     var updEstimateObj = component.get("v.estimateObj");
    //                     updEstimateObj.PreparedBy__r = retEstimateObj.PreparedBy__r;
    //                     component.set("v.estimateObj", updEstimateObj);
    //                 } else if (state1 === "ERROR") {
    //                     helper.showActionErrorMessage(res1);
    //                     $A.log("callback error", res1.getError());
    //                 }
    //             });
    //             $A.enqueueAction(action1);

    //             var mediaPlans = component.get("v.mediaPlanList");
    //             for (var mediaPlanObj of mediaPlans) {
    //                 if (mediaPlanObj.Estimate__c === estimateObj.Id) {
    //                     mediaPlanObj.Estimate__r.Status__c = estimateObj.Status__c;
    //                 }
    //             }
    //             component.set("v.mediaPlanList", mediaPlans);

    //             helper.editEstimateObjIdForPath(component, estimateObj.Id);

    //             // 成功メッセージ
    //             helper.showMessage("Approval successfully.", "success");

    //             // 承認画面を閉じる
    //             component.set("v.isOpenPopUp", false);
    //         } else if (state === "ERROR") {
    //             helper.showActionErrorMessage(res);
    //             $A.log("callback error", res.getError());
    //         }
    //         // スピナー
    //         helper.spinnerToggle(component);
    //     });
    //     $A.enqueueAction(action);
    // },

    doApproval: function(component, event, helper) {
        component.set('v.doApprChk', true);
        var estimateObj = component.get("v.estimateObj");
        var newEsitmateValue;
        var approverId = component.get("v.approverId");
        if ($A.util.isEmpty(approverId)) {
            // 24.08.08 수정
            // helper.showMessage("Please enter approver.", "error");
            helper.showMessage("Please enter approver.", "warning");
            return;
        }

        const param = {"estimateId": estimateObj.Id};
        helper.fetchData(component, 'updPreparedBy', param)
        .then($A.getCallback(function(res) {

            const params = {"objId": estimateObj.Id,
                            "comments": component.get("v.popUpComments"),
                            "approverId": approverId};
            return helper.fetchData(component, 'approval', params);
        })).then($A.getCallback(function(response) {
            if ($A.util.isEmpty(response)) {
                console.log(response);
                helper.showMessage("Occurs exception", "error");
                return;
            }

            component.set("v.approvalHistoryList", response);
            var mediaPlans = component.get("v.mediaPlanList");
            for (var mediaPlanObj of mediaPlans) {
                if (mediaPlanObj.Estimate__c === estimateObj.Id) {
                    estimateObj.Status__c = 'Manager Approval';
                    component.set("v.estimateObj", estimateObj);
                    console.log('manager approval');
                   // mediaPlanObj.Estimate__r.Status__c = 'Manager Approval';//newEsitmateValue.Status__c;
                }
            }
            component.set("v.mediaPlanList", mediaPlans);

            helper.editEstimateObjIdForPath(component, estimateObj.Id);

            helper.showMessage("Approval successfully.", "success");
            component.set("v.popUpComments", '');
            component.set("v.isOpenPopUp", false);
        })).catch(function(error){
            console.error(error);
            $A.log("callback error", error);

            // 2023-11-20
            if (error.length){
                if (error[0].pageErrors){
                    helper.showMessage(error[0].pageErrors[0].message, "error");
                    return;
                }
            }
        }).finally(()=> {
            // $A.get('e.force:refreshView').fire();
            console.log('finally');
            // 2023-11-27
            component.set('v.doApprChk', false);
        })


        // スピナー
        // helper.spinnerToggle(component);

        // // 承認
        // var action = component.get("c.approval");
        // var estimateObj = component.get("v.estimateObj");
        // action.setParams({
        //     "objId": estimateObj.Id,
        //     "comments": component.get("v.popUpComments"),
        //     "approverId": approverId
        // });
        // action.setCallback(this, function(res) {
        //     var state = res.getState();
        //     if (state == "SUCCESS") {
        //         component.set("v.approvalHistoryList", res.getReturnValue());

        //         // B
        //         var action1 = component.get("c.updPreparedBy");
        //         action1.setParams({
        //             "estimateId": estimateObj.Id
        //         });
        //         action1.setCallback(this, function(res1) {
        //             var state1 = res1.getState();
        //             if (state1 == "SUCCESS") {
        //                 var retEstimateObj = res1.getReturnValue();
        //                 var updEstimateObj = component.get("v.estimateObj");
        //                 updEstimateObj.PreparedBy__r = retEstimateObj.PreparedBy__r;
        //                 component.set("v.estimateObj", updEstimateObj);
        //             } else if (state1 === "ERROR") {
        //                 helper.showActionErrorMessage(res1);
        //                 $A.log("callback error", res1.getError());
        //             }
        //         });
        //         $A.enqueueAction(action1);


        //         // A
        //         if (estimateObj.Status__c === "Draft") {
        //             estimateObj.Status__c = "Manager Approval";
        //         } else if (estimateObj.Status__c === "Client Approval") {
        //             estimateObj.Status__c = "Reviewing Order";
        //         }
        //         estimateObj.PreparedBy__c = $A.get("$SObjectType.CurrentUser.Id");
        //         var today = new Date();
        //         estimateObj.PreparedDate__c = today.getFullYear() + "-" + ("0" + (today.getMonth() + 1)).slice(-2) + "-" + ("0" + today.getDate()).slice(-2);
        //         component.set("v.estimateObj", estimateObj);



        //         var mediaPlans = component.get("v.mediaPlanList");
        //         for (var mediaPlanObj of mediaPlans) {
        //             if (mediaPlanObj.Estimate__c === estimateObj.Id) {
        //                 mediaPlanObj.Estimate__r.Status__c = estimateObj.Status__c;
        //             }
        //         }
        //         component.set("v.mediaPlanList", mediaPlans);

        //         helper.editEstimateObjIdForPath(component, estimateObj.Id);

        //         // 成功メッセージ
        //         helper.showMessage("Approval successfully.", "success");

        //         // 承認画面を閉じる
        //         component.set("v.isOpenPopUp", false);
        //     } else if (state === "ERROR") {
        //         helper.showActionErrorMessage(res);
        //         $A.log("callback error", res.getError());
        //     }
        //     // スピナー
        //     helper.spinnerToggle(component);
        // });
        // $A.enqueueAction(action);
    },

    doDelEstimate: function(component, event, helper) {
        // 最新情報を保存するかどうかの確認
        if (!window.confirm('Would you like to delete the estimate?')) {
            return;
        }

        // スピナー
        helper.spinnerToggle(component);

        // 見積を取得
        var action = component.get("c.delEstimate");
        var theEstimateObj = component.get("v.estimateObj");
        action.setParams({
            "estimateObj": theEstimateObj
        });
        action.setCallback(this, function(res) {
            var state = res.getState();
            console.log(state);
            if (state == "SUCCESS") {
                var estimateObj = res.getReturnValue();
                console.log(estimateObj);
                if (estimateObj != null) {
                    // チェックエラーの判断
                    if ($A.util.isEmpty(estimateObj.Id)) {
                        // キャンペンの名を貸して、エラーメーセッジを付ける
                        helper.showMessage(estimateObj.Name, "warning");
                        // スピナー
                        helper.spinnerToggle(component);
                        return;
                    }

                    component.set("v.estimateObj", estimateObj);
                    // var mediaPlans = estimateObj.MediaPlans__r;
                    var mediaPlans = estimateObj.MediaPlan__r;
                    if (mediaPlans != null || mediaPlans != undefined) {
                        component.set("v.mediaPlanListForEstimate", mediaPlans);
                    }
                    var attachmentsForEstimate = estimateObj.Attachments;
                    if (attachmentsForEstimate != null || attachmentsForEstimate != undefined) {
                        component.set("v.attachmentListForEstimate", attachmentsForEstimate);
                        component.set("v.attachmentListForEstimateForClientConfirmed", attachmentsForEstimate);
                    }
                    component.set("v.estimateObjIdForPath", estimateObj.Id);

                    // 見積リストから削除する
                    var estimateList = component.get("v.estimateList");
                    for (var i=0,n=estimateList.length; i < n; i++) {
                        if (theEstimateObj.Id === estimateList[i].Id) {
                            estimateList.splice(i, 1);
                            break;
                        }
                    }
                    component.set("v.estimateList", estimateList);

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
                            helper.showActionErrorMessage(res2);
                            $A.log("callback error", res2.getError());
                        }
                        // スピナー
                        helper.spinnerToggle(component);
                    });
                    $A.enqueueAction(action2);
                } else {
                    component.set("v.estimateObj", {'sobjectType': 'Estimate__c'});
                    component.set("v.mediaPlanListForEstimate", []);
                    component.set("v.attachmentListForEstimate", []);
                    component.set("v.attachmentListForEstimateForClientConfirmed", []);
                    component.set("v.estimateList", []);

                    // スピナー
                    helper.spinnerToggle(component);
                }

                // Planの関連を削除する
                var mediaPlanList = component.get("v.mediaPlanList");
                for (var mediaPlanObj of mediaPlanList) {
                    if (mediaPlanObj.Estimate__c == theEstimateObj.Id) {
                        mediaPlanObj.Estimate__c = null;
                        mediaPlanObj.Estimate__r = null;
                    }
                }
                component.set("v.mediaPlanList", mediaPlanList);

                // 2023-11-21
                $A.get('e.force:refreshView').fire();
            } else if (state === "ERROR") {
                helper.showActionErrorMessage(res);
                console.log(411);
                $A.log("callback error", res.getError());

                // スピナー
                helper.spinnerToggle(component);
            }
        });
        $A.enqueueAction(action);
    },
    openIOPDF: function (component, event, helper) {
       component.set('v.openIOPDF', true);
    },

    openQuotationPDF : function (component, event, helper) {
        component.set('v.openQuotationPDF', true);
    },
    doSendEmail : function (component, event, helper) {
        console.log('doSendEmail');
        var estimateObj = component.get("v.estimateObj");         
        
        var action = component.get("c.chkSendEmail");
        action.setParams({
            recordId: estimateObj.Id
        });
        action.setCallback(this, function(res) {
            var state = res.getState();
            if (state == "SUCCESS") {
                if(res.getReturnValue() == 'SUCCESS') {
                    component.set('v.openSendEmail', true);
                } else {
                    component.set('v.isSendCheck', true);

                    //helper.showMessage("It has already been sent.", "error");
                }
            }
        })
        $A.enqueueAction(action);
    },
    doCreateEstimateExcel: function (component, event, helper) {
        component.set('v.openIOPDF', true);
    },

    doClientConfirmed: function (component, event, helper) {
        let attachmentListForEstimateForClientConfirmed = component.get('v.estimateObj.ContentDocumentLinks');
        let filterlist;
        if(attachmentListForEstimateForClientConfirmed != null && attachmentListForEstimateForClientConfirmed != undefined){
            filterlist = attachmentListForEstimateForClientConfirmed.filter(attach => !(attach.ContentDocument.LatestPublishedVersion.PathOnClient).includes(').pdf'));
            component.set('v.clientConfirmedCocument', filterlist);
        }
        component.set("v.isOpenClientApproval", true);         
    },

    clientApproval: function (component, event, helper) {
        helper.doClientApproval(component, event, helper);
    },

    doSignature: function (component, event, helper) {
        var estimateObj = component.get("v.estimateObj");
        var action = component.get("c.getSignUrl");
        action.setParams({
            "estimateId": estimateObj.Id
        });
        action.setCallback(this, function(res) {
            var state = res.getState();
            if (state == "SUCCESS") {
                var str = res.getReturnValue();
                window.open(str);
            } else if (state === "ERROR") {
                helper.showActionErrorMessage(res);
                console.log(566);
                $A.log("callback error", res.getError());
            }
        });
        $A.enqueueAction(action);
    },

    doReject: function (component, event, helper) {
        component.set('v.isOpenRejectedApproval', true);
    },
    clientRejectedReason: function (component, event, helper) {
        
        // var spinner = component.find('mySpinner');
        //     $A.util.removeClass(spinner, 'slds-hide');
        var estimateObj = component.get("v.estimateObj");
        if (estimateObj.ClientRejectReason__c == '' || estimateObj.ClientRejectReason__c == null) {
            // 24.08.08 수정
            // helper.showMessage('Please provide a reason.', "error");
            helper.showMessage('Please provide a reason.', "warning");            
            return;
        }
        const param = {"recordId": estimateObj.Id};
        helper.fetchData(component, 'chkSendEmail', param)
        .then($A.getCallback(function(response) {
            console.log('response : '+ response) ;
            if(response == 'Received') {
                // 24.08.08 수정
                // helper.showMessage('This data has already been done approval process.', "error");
                helper.showMessage('This data has already been done approval process.', "warning");
            } else {
                const confirmParam = {"estimateObj": estimateObj, "isDraft":true};
                helper.fetchData(component, 'createEstimateHistory', confirmParam)
                .then($A.getCallback(function(response) {
                    var retEstimateObj = response;
                    estimateObj.Status__c = retEstimateObj.Status__c;
                    estimateObj.Version__c = retEstimateObj.Version__c;
                    estimateObj.PreparedBy__c = retEstimateObj.PreparedBy__c;
                    estimateObj.PreparedDate__c = retEstimateObj.PreparedDate__c;
                    estimateObj.ConfirmedBy__c = retEstimateObj.ConfirmedBy__c;
                    estimateObj.ConfirmedDate__c = retEstimateObj.ConfirmedDate__c;
                    estimateObj.Client_Approval__c = retEstimateObj.Client_Approval__c;
                    estimateObj.Client_Approval_By__c = retEstimateObj.Client_Approval_By__c;
                    estimateObj.Client_Approval_Date__c = retEstimateObj.Client_Approval_Date__c;
                    estimateObj.EstimateCreatedDate__c = retEstimateObj.EstimateCreatedDate__c;
                    estimateObj.ClientRejectReason__c = retEstimateObj.ClientRejectReason__c;
                    estimateObj.EstimateCreated__c = false;
                    estimateObj.EmailSent__c = retEstimateObj.EmailSent__c;
                    estimateObj.Myself__c = retEstimateObj.Myself__c;
                    estimateObj.Approval_Status__c = retEstimateObj.Approval_Status__c;
                    estimateObj.ApprovedComment__c = retEstimateObj.ApprovedComment__c;
                    estimateObj.VAT__c = 0;
                    component.set("v.estimateObj", estimateObj);

                    var mediaPlans = component.get("v.mediaPlanList");
                    for (var mediaPlanObj of mediaPlans) {
                        if (mediaPlanObj.Estimate__c === estimateObj.Id) {
                            mediaPlanObj.Estimate__r.Status__c = estimateObj.Status__c;
                        }
                    }
                    component.set("v.mediaPlanList", mediaPlans);
                    // helper.spinnerToggle(component);
                    helper.showMessage("Success.", "success");
                    // パスの更新
                    helper.editEstimateObjIdForPath(component, estimateObj.Id);
                })).catch(function(error){
                    console.error(error);
                    $A.log("callback error", error);

                    // 2023-11-20
                    if (error.length){
                        if (error[0].pageErrors){
                            helper.showMessage(error[0].pageErrors[0].message, "error");
                            return;
                        }
                    }
                })
            }
        })).catch(function(error){
            console.error(error);
            $A.log("callback error", error);

            // 2023-11-20
            if (error.length){
                if (error[0].pageErrors){
                    helper.showMessage(error[0].pageErrors[0].message, "error");
                    return;
                }
            }
        }).finally(()=> {
            component.set("v.isOpenRejectedApproval", false);            
            component.actionRefresh();
        })
    },

    handleActive: function (component, event, helper) {
        var tab = event.getSource();
        switch (tab.get('v.id')) {
            case 'estimateHistory' :
                helper.injectComponent('c:CampaignEditSubTabForEstimateHistory', {"estimateId": component.get("v.estimateObj.Id"), "campaignObj": component.get("v.campaignObj")}, tab);
                break;
        }
    },

    handleUploadFinished: function (component, event, helper) {
        // スピナー
        helper.spinnerToggle(component);

        // 見積を取得
        var action = component.get("c.getEstimateInfoAndRelsByEstimateId");
        action.setParams({
            "estimateId": component.get("v.estimateObj.Id")            
        });
        action.setCallback(this, function(res) {
            var state = res.getState();
            if (state == "SUCCESS") {
                var estimateObj = res.getReturnValue();
                let filterlist = estimateObj.ContentDocumentLinks.filter(attach => !(attach.ContentDocument.LatestPublishedVersion.PathOnClient).includes(').pdf') );
                component.set('v.clientConfirmedCocument', filterlist);
                component.set("v.estimateObj.ContentDocumentLinks", estimateObj.ContentDocumentLinks);
            } else if (state === "ERROR") {
                helper.showActionErrorMessage(res);
                console.log(687);
                $A.log("callback error", res.getError());
            }
            // スピナー
            helper.spinnerToggle(component);
        });
        $A.enqueueAction(action);
    },

    goToReport: function (component, event, helper) {
        // var estimateName = component.get("v.estimateObj.Name");
        var estimateId = component.get("v.estimateObj.Id");
        var reportId = $A.get("$Label.c.MonthlyCostReportId");
        // let reportUri = "/one/one.app#/sObject/" + reportId + "/view?fv0=" + encodeURIComponent(estimateName);
        let reportUri = "/one/one.app#/sObject/" + reportId + "/view?fv0=" + encodeURIComponent(estimateId);
        window.open(reportUri, "_blank");
    },
    changeFormate: function (component, event, helper) {
        var format = component.get("v.estimateObj.Pattern__c");
        if (format == 'Standard (Net/AC)') {
            component.set("v.isShowStandardButton", true);
            component.set("v.isShowDellButton", false);
        } else if (format == 'DELL') {
            component.set("v.isShowStandardButton", false);
            component.set("v.isShowDellButton", true);
        } else {
            component.set("v.isShowStandardButton", false);
            component.set("v.isShowDellButton", false);
        }
    },


    // doSendEmail : function (component, event, helper) {
    //     component.set('v.openSendEmail', true);
        // helper.spinnerToggle(component);

        // // 見積を取得
        // var action = component.get("c.sendEmailForApproval");
        // action.setParams({
        //     "estimateId": component.get("v.estimateObj.Id")
        // });
        // action.setCallback(this, function(res) {
        //     var state = res.getState();
        //     if (state == "SUCCESS") {
        //         var returnValue = res.getReturnValue();
        //         if(returnValue == 'S') {
        //             helper.showMessage('send email successfully', 'success');
        //         } else {
        //             helper.showActionErrorMessage(res);
        //         }
        //     } else if (state === "ERROR") {
        //         helper.showActionErrorMessage(res);
        //         $A.log("callback error", res.getError());
        //     }
        //     // スピナー
        //     helper.spinnerToggle(component);
        // });
        // $A.enqueueAction(action);
    //},
    applyCSS: function(cmp, event) {
        var cmpTarget = cmp.find('changeClass');
        // $A.util.addClass(cmpTarget, 'open');
        $A.util.toggleClass(cmpTarget, 'open');
    },

    // removeCSS: function(cmp, event) {
    //     var cmpTarget = cmp.find('changeClass');
    //     $A.util.removeClass(cmpTarget, 'open');
    // },

    applyTax: function(component, event, helper){

        var selectedTaxRate = component.get("v.estimateObj.TaxRate__c");
        console.log(selectedTaxRate);
        var beforeTotal = component.get("v.estimateObj.Total__c")

        var totalAndTax = beforeTotal* (1 + selectedTaxRate/100);

        component.set("v.estimateObj.TotalAndTax__c", totalAndTax);

    },
    doTest: function(component, event, helper){
        helper.createPlanDetailListForOrder(component);
    },

    handleDeleteFile : function(component, event, helper) {
        console.log('handleDelete');
        let attachId = event.getSource().get('v.value');
        console.log('attachId');
        console.log(attachId);
        let param = {
            attachId: attachId,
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
        console.log('handledelete handleDelete');
        helper.createModal(component, '삭제 하시겠습니까?', param, btnInfo, 'Delete', '', function() {});
    },


    handleConfirm: function(component, event, helper) {

        let params = event.getParams('param');
        console.log('params!!' + params);
        if (!$A.util.isEmpty(params)) {
            let isConfirm = params.isConfirm;
            let param = params.param;
            let actionType = params.actionType;
            let fromGlobalId = params.globalId;
            let actionParam = params.actionParam;
            console.log('actionType : ', actionType);
            console.log('isConfirm : ', isConfirm);
            console.log('param : ', param);
            console.log('fromGlobalId : ', fromGlobalId);

            if (actionType === 'delete' && actionParam === 'attachEstimate') component.deleteAction(param, fromGlobalId);
        }
    },

    handleAttachDelete : function (component, event, helper) {
        let param = event.getParam('arguments').delParam;

        //let attachId = param.attachId;

        let documentId = param.attachId;
       // if(actionParam == 'attachEstimate') {
            helper.fetchData(component, 'deleteContents', {
                content: documentId
            }).then($A.getCallback(function(res) {
                console.log('deleteTarget.res : ', res);
                if (!$A.util.isEmpty(res)) {
                    if (res.status === 'SUCCESS') {
                        helper.showMessage("It has been deleted.", 'success');
                        let attacheFiles = component.get('v.estimateObj.ContentDocumentLinks');
                        attacheFiles = attacheFiles.filter(file => file.ContentDocumentId !== res.content.Id);
                        let filterlist = attacheFiles.filter(attach => !(attach.ContentDocument.LatestPublishedVersion.PathOnClient).includes(').pdf') );
                        component.set('v.clientConfirmedCocument', filterlist);
                        component.actionRefresh();
                    } else {
                        helper.showMessage("Delete Failed.", "error");
                    }
                }

            })).catch($A.getCallback(function(error) {
                console.log('????');
                console.error(error);
            }));
       // }
    },
    handleVATChange : function(component, event, helper){
        let changeVAT = event.getSource().get('v.value');
        let estimateObj = component.get('v.estimateObj');
        if(changeVAT != '' && changeVAT != null){
        	estimateObj.VAT__c = Number(changeVAT);
        }else{
            estimateObj.VAT__c = changeVAT;
            console.log('changeVAT1 ::' + changeVAT);
            console.log('estimateObj.VAT__c1 ::' + estimateObj.VAT__c);
        }
        console.log('changeVAT ::' + changeVAT);
        console.log('estimateObj.VAT__c ::' + estimateObj.VAT__c);
        component.set('v.estimateObj',estimateObj);
    },

    handlePDFFieldChange : function(component,event,helper){
        let changeField = event.getSource().get('v.value');
        let chkName = event.getSource().get('v.name');
        let splitName = chkName.split('_');
        let estimateObj = component.get('v.estimateObj');
        if(splitName[0] == 'field'){
            if(splitName[1] == '1'){
                estimateObj.PDF_Field1__c = changeField;
            }
            if(splitName[1] == '2'){
                estimateObj.PDF_Field2__c = changeField;
            }
            if(splitName[1] == '3'){
                estimateObj.PDF_Field3__c = changeField;
            }
            if(splitName[1] == '4'){
                estimateObj.PDF_Field4__c = changeField;
            }
            if(splitName[1] == '5'){
                estimateObj.PDF_Field5__c = changeField;
            }
            if(splitName[1] == '6'){
                estimateObj.PDF_Field6__c = changeField;
            }
            if(splitName[1] == '7'){
                estimateObj.PDF_Field7__c = changeField;
            }
            if(splitName[1] == '8'){
                estimateObj.PDF_Field8__c = changeField;
            }
        }else{
            if(splitName[1] == '1'){
                estimateObj.PDF_Field_Value1__c = changeField;
            }
            if(splitName[1] == '2'){
                estimateObj.PDF_Field_Value2__c = changeField;
            }
            if(splitName[1] == '3'){
                estimateObj.PDF_Field_Value3__c = changeField;
            }
            if(splitName[1] == '4'){
                estimateObj.PDF_Field_Value4__c = changeField;
            }
            if(splitName[1] == '5'){
                estimateObj.PDF_Field_Value5__c = changeField;
            }
            if(splitName[1] == '6'){
                estimateObj.PDF_Field_Value6__c = changeField;
            }
            if(splitName[1] == '7'){
                estimateObj.PDF_Field_Value7__c = changeField;
            }
            if(splitName[1] == '8'){
                estimateObj.PDF_Field_Value8__c = changeField;
            }            
        }
        component.set('v.estimateObj',estimateObj);
    },

    doCheckSisFileConditions: function(component, event, helper) {
        var estimateObj = component.get("v.estimateObj");
        var action = component.get("c.checkSisFileConditionsByEstimateId");
        action.setParams({ estimateId: estimateObj.Id, approvalType: 'Client Approval' });
        action.setCallback(this, function(res) {
            var state = res.getState();
            if (state === "SUCCESS") {
                var result = res.getReturnValue();
                if (result && result.valid === true) {
                    console.log('result : ', result);
                    helper.doClientApproval(component, event, helper);
                } else {
                    var msg = (result && result.message) ? result.message : "SIS 문서가 누락되었습니다. 첨부파일 확인 후 승인을 진행하시기 바랍니다. 그리고 SIS 문서 및 관련 문의사항은 하기 담당자에게 문의 바랍니다. (wms_kr@wppmedia.com)";
                    helper.showMessage(msg, "warning");
                }
            } else {
                helper.showActionErrorMessage(res);
            }
        });
        $A.enqueueAction(action)
    }
})