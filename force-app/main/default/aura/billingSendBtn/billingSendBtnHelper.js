/**
 * @description       :
 * @author            : geonsang.park@sobetec.com
 * @group             :
 * @last modified on  : 11-13-2024
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   03-04-2024   geonsang.park@sobetec.com   Initial Version
**/
({
    doInit : function(component, event, helper) {
        var self 					= this;

        console.log('InitWrapper');
        self.apex(component, "InitSubmitWrapper", {})
        .then(function(result){
            console.log('InitSubmitWrapper' , result);

            component.set('v.billingObj', result);
        });

    },
    getPreviewData : function(component, event, helper) {
        var self 					= this,
            billingObj				= component.get('v.billingObj'),
            billingDetailIDS		= component.get('v.billingDetailIDS'),
            billingDetailIDSS		= component.get('v.billingDetailIDSS'),
            uploadType 				= component.get('v.uploadType'),
            billingType				= component.get('v.billingType'),
            billingObjList			= component.get('v.billingObjList'),
            calloutNum 				= component.get('v.calloutNum'),
            tempIDS					= [];

        console.log('getPreviewData');
        console.log('calloutNum', calloutNum);
        component.set('v.isLoading', true);
        billingObj.billingType			= component.get('v.billingType');
        billingObj.costType				= component.get('v.costType');
        billingObj.customerType			= component.get('v.customerType');
        console.log('billingObj', billingObj);
        console.log('billingDetailIDS', billingDetailIDS);
        console.log('getPreviewData billingDetailIDSS', JSON.stringify(billingDetailIDSS,null,2));
        console.log('getPreviewData billingDetailIDSS', billingDetailIDSS.length);
        console.log('uploadType', uploadType);
        console.log('billingType', billingType);
        console.log('billingObjList', billingObjList);
        console.log('tempIDS', tempIDS);JSON.stringify
        console.log('billingObj.bdIDS', billingObj.bdIDS);
        console.log('billingObj.billingType', billingObj.billingType);
        console.log('billingObj.costType', billingObj.costType);
        console.log('billingObj.customerType', billingObj.customerType);

        self.apex(component, "isBillingEditCheck", {bdIDS : billingDetailIDS, costType : billingObj.costType})
        .then(function(result){
            console.log('isBillingEditCheck result ', result);
            console.log('isBillingEditCheck result.billingNumberMap ', result.billingNumberMap);
            console.log('isBillingEditCheck result.isEdit ', result.isEdit);
            component.set('v.isEdit', result.isEdit);
            component.set('v.firstRequestDate', result.firstRequestDate);
        });

        // Single-Multi
        if(billingDetailIDSS.length > 0 && uploadType == 'Single'){
            tempIDS							= billingDetailIDSS[calloutNum];
            console.log('getPreviewData tempIDS', tempIDS);
            billingObj.bdIDS				= tempIDS;
            console.log('billingObj.bdIDS', billingObj.bdIDS);
            self.apex(component, "getPreviewData", {wrapper : billingObj, type : 'send'})
                .then(function(result){
                    console.log('Single-Multi Preview Result' + calloutNum, result);
                    console.log(result.isEdit);
                    if(result.BillingDetails.length > 0){
                        billingObjList.push(result);
                    }
                    component.set('v.billingObjList', billingObjList);
                    if(billingDetailIDSS.length - 1 > calloutNum){
                        component.set('v.calloutNum', calloutNum + 1);
                        self.getPreviewData(component, event, helper);
                    }
                }).then(function(result){
                    if(billingDetailIDSS.length - 1 <= calloutNum){
                        component.set('v.calloutNum', 0);
                        console.log('getPreviewData billingObjList', billingObjList);
                        if(billingObjList.length == 0){
                            const toastEvent = $A.get("e.force:showToast");
                            toastEvent.setParams({
                                "title": "알림",
                                "message": "공급가액이 0원인 Billing Detail은 발행이 불가능 합니다.",
                                "type": "Info"
                            });
                            toastEvent.fire();
                            helper.onClickClose(component, event,helper);
                        }
                        component.set('v.isLoading', false);

                    }
                });
        }
        // Multi
        else if(billingDetailIDS.length > 1 && uploadType == 'Multi'){ //&& billingType == 'Consignment'){
                tempIDS							= [billingDetailIDS[calloutNum]];
                billingObj.bdIDS				= tempIDS;
                console.log('tempIDS ::: ', tempIDS);                
                console.log('billingObj.bdIDS IFIFIF', billingObj.bdIDS);
                self.apex(component, "getPreviewData", {wrapper : billingObj, type : 'send'})
                .then(function(result){
                    console.log('Multi Preview Result' + calloutNum, result);
                    console.log(result.isEdit);
                    if(result.BillingDetails.length > 0){
                        billingObjList.push(result);
                    }
                    component.set('v.billingObjList', billingObjList);
                    if(billingDetailIDS.length - 1 > calloutNum){
                        component.set('v.calloutNum', calloutNum + 1);
                        self.getPreviewData(component, event, helper);
                    }
                }).then(function(result){
                    if(billingDetailIDS.length - 1 <= calloutNum){
                        component.set('v.calloutNum', 0);
                        console.log('billingObjList', billingObjList);
                        if(billingObjList.length == 0){
                            const toastEvent = $A.get("e.force:showToast");
                            toastEvent.setParams({
                                "title": "알림",
                                "message": "공급가액이 0원인 Billing Detail은 발행이 불가능 합니다.",
                                "type": "Info"
                            });
                            toastEvent.fire();
                            helper.onClickClose(component, event,helper);
                        }
                        component.set('v.isLoading', false);

                    }

                });
        }else{
            billingObj.bdIDS				= billingDetailIDS;
            console.log('billingObj.bdIDS', billingObj.bdIDS);
            self.apex(component, "getPreviewData", {wrapper : billingObj, type : 'send'})
            .then(function(result){
                console.log('Single Preview Result' , result);
                if(result.BillingDetails != undefined || result.BillingDetails != null){
                    if(result.BillingDetails.length == 0){
                        const toastEvent = $A.get("e.force:showToast");
                        toastEvent.setParams({
                            "title": "알림",
                            "message": "공급가액이 0원인 Billing Detail은 발행이 불가능 합니다.",
                            "type": "Info"
                        });
                        toastEvent.fire();
                        helper.onClickClose(component, event,helper);
                    }else{
                        if(billingType == 'Consignment'){
                            billingObjList.push(result);
                            component.set('v.billingObjList', billingObjList);
                            component.set('v.billingObj', result);
                        }else{
                            billingObjList.push(result);
                            component.set('v.billingObjList', billingObjList);
                            component.set('v.billingObj', result);
                            // component.set('v.reqMonth',result.RequestDate.split('/')[1]);
                            // component.set('v.reqDate',result.RequestDate.split('/')[2]);
                        }
                    }
                }


            }).then(function(result){

                component.set('v.isLoading', false);
            });
        }


    },

    getContactList : function(component, event, helper){
        var self 					= this;
        let billingDetailIDS		= component.get('v.billingDetailIDS');
        self.apex(component, 'getContactList',{bdIDS:billingDetailIDS})
        .then(function(result){
            console.log('contactWrapper List' , result);
            let emailSet = new Set();
            let contactList = [];
            contactList.push({'manager':'Select','email':'Contact'});
            for(let obj of result){
                if(!emailSet.has(obj.email)){
                    contactList.push(obj);
                    emailSet.add(obj.email);
                }
            }
            console.log('contactList:::' ,contactList);
            component.set('v.contactList',contactList);
        })
    },

    onClickClose : function(component, event, helper){
        console.log(component.get('v.isMinusDate'), ' onClickClose isMinusData');
        var CostOP 					= component.find('CostOP'),
            customerOPS				= component.find('customerOPS'),
            BillingOP				= component.find('BillingOP'),
            Consignment				= component.find('Consignment'),
            Bilateral				= component.find('Bilateral'),
            sendBtn					= component.find('sendBtn'),
            nextBtn					= component.find('nextBtn'),
            uploadOPS				= component.find('uploadOPS'),
            PrevBtn					= component.find('PrevBtn'),
            SuccessApproval			= component.find('SuccessApproval'),
            compEvent	    		= component.getEvent('compEvent');

            compEvent.setParam({
                "message": []
            });
            compEvent.fire();
        // Variable Reset
		component.set("v.billingType", 'Bilateral');
		component.set("v.customerType", '');
		component.set("v.costType", 'AC')
        component.set("v.currPageNum", 1);
        component.set('v.isHidden', true);
        component.set('v.uploadType', 'Single');
        component.set('v.billingObjList', []);
        component.set('v.billingObj', {});
        component.set('v.billingDetailIDS', []);
        component.set('v.billingDetailIDSS', []);
        component.set('v.billingMinusObjList', []);


        // Css Reset
        $A.util.removeClass(BillingOP, 'hideCls');
        $A.util.addClass(CostOP, 'hideCls');
        $A.util.addClass(customerOPS, 'hideCls');
        $A.util.addClass(Consignment, 'hideCls');
        $A.util.addClass(Bilateral, 'hideCls');
        $A.util.addClass(PrevBtn, 'hideCls');
        $A.util.addClass(sendBtn, 'hideCls');
        $A.util.removeClass(nextBtn, 'hideCls');
        $A.util.addClass(uploadOPS, 'hideCls');
        $A.util.addClass(SuccessApproval, 'hideCls');

        // window.location.reload();
    },
    isSingleBilling : function(component, event, helper) {
        console.log('Single Helper');
        var self 					= this,
            billingDetailIDS		= component.get('v.billingDetailIDS'),
            billingDetailIDSS       = component.get('v.billingDetailIDSS'),
            costType       = component.get('v.costType'),
            billingType				= component.get('v.billingType'),
            billingObj	            = component.get('v.billingObj');
        console.log('isSingleBilling billingObj', billingObj);
        console.log('isSingleBilling billingDetailIDS', billingDetailIDS);
        self.apex(component, "isSingleBilling", {wrapper : billingDetailIDS, billingType : billingType, costType : costType})
        .then(function(result){
            console.log('isSingleBilling result : ', result);
            billingDetailIDSS = result.result;
            console.log('isSingleBilling billingDetailIDSS', billingDetailIDSS);
            component.set('v.billingDetailIDSS',billingDetailIDSS);
            helper.getPreviewData(component, event, helper);
        })
        console.log('Single Helper 2');
    },
    sendBilling : function(component, event, helper) {
        console.log('#1');
        component.set('v.isLoading', true);
        var self 					= this,
            billingObj				= component.get('v.billingObj'),
            sendBtn					= component.find('sendBtn'),
            cancelBtn				= component.find('cancelBtn'),
            retryBtn				= component.find('retryBtn'),
            PrevBtn					= component.find('PrevBtn'),
            billingDetailIDS		= component.get('v.billingDetailIDS'),
            billingObjList			= component.get('v.billingObjList'),
            billingType				= component.get('v.billingType'),
            uploadType				= component.get('v.uploadType'),
            successAppNo			= component.get('v.successAppNo'),
            SuccessApproval			= component.find('SuccessApproval'),
            Consignment				= component.find('Consignment'),
            Bilateral				= component.find('Bilateral'),
            resultData				= component.get('v.resultData'),
            billingMinusObjList		= component.get('v.billingMinusObjList'),
            resultData				= component.get('v.resultData'),
            isMinusCompelete		= component.get('v.isMinusCompelete'),
            isMinus                 = false,
            //calloutNum 				= component.get('v.calloutNum'),
            tempObj					= {};
        console.log('billingMinusObjList', billingMinusObjList);
        console.log('billingObjList ::: ' , billingObjList);                
        billingObj = billingObjList[0];
        console.log('billingObj ::: ', billingObj);        
        
        self.apex(component, "isBillingMinusCreateCheck", {wrapper : billingObj})
        .then(function(result){
            console.log('#2');
            console.log('isBillingEditCheck result :::' , result);
            console.log('result :::' , result.Status);
            console.log('result :::' , result.billingObjList);
            if(result.Status == true && billingMinusObjList.length == 0){
                console.log('#3');
                component.set('v.billingMinusObjList', result.billingObjList);
                self.sendMinusBilling(component, event, helper);
            }
            else if(billingObjList.length > 1){
                console.log('#4');
                tempObj					= billingObjList[0];
                console.log('tempObj', tempObj);

                self.apex(component, "sendBilling", {wrapper : tempObj, isMinus : isMinus})
                .then(function(result){
                    console.log('#4-1');
                    console.log('result' , result);
                    console.log('result.isSucess', result.isSuccess);
                    if(result.isSuccess){
                        console.log('#4-2');
                        if(billingObjList.length != 1){
                            console.log('#4-3');
                            // 성공여부 DataTable Data Setting
                            let resultObj = {};
                            resultObj.Name = tempObj.BillingDetails[0].Name;
                            console.log(tempObj.Client);
                            resultObj.Client = tempObj.Client == undefined ? '' : tempObj.Client.Name;
                            resultObj.Vendor = tempObj.Vendor == undefined ? '' : tempObj.Vendor.Name;
                            resultObj.TotAmount = tempObj.TotAmount;
                            resultObj.TotTax = tempObj.TotTax;
                            resultObj.Status = 'Success';
                            resultData.push(resultObj);
                            component.set('v.resultData', resultData);
                            console.log('resultData ::: ' , resultData);
                            
                            component.set('v.successAppNo',successAppNo + ' '  + tempObj.BillingDetails[0].Name);
                            billingObjList.splice(0,1);
                            billingDetailIDS.splice(0,1);
                            billingMinusObjList.splice(0,1);

                            console.log('billingObjList ::; ' ,billingObjList);
                            console.log('billingDetailIDS ::; ' ,billingDetailIDS);
                            console.log('billingMinusObjList ::; ' ,billingMinusObjList);
                            component.set('v.billingMinusObjList', billingMinusObjList);

                            component.set('v.billingObjList', billingObjList);
                            component.set('v.billingDetailIDS', billingDetailIDS);

                            self.sendBilling(component, event, helper);
                        }else{
                            console.log('#4-4');
                            console.log('#4-4 L ');
                            component.set('v.isLoading', false);
                            self.showMyToast('success','세금계산서 발행이 완료되었습니다.');
                            $A.get('e.force:refreshView').fire();
                            helper.onClickClose(component, event, helper);
                        }
                    }else{
                        console.log('#4-5');
                        // $A.util.addClass(sendBtn, 'hideCls');
                        $A.util.removeClass(sendBtn, 'hideCls');
                        $A.util.addClass(Consignment, 'hideCls');
                        $A.util.addClass(Bilateral, 'hideCls');
                        $A.util.addClass(PrevBtn, 'hideCls');
                        $A.util.removeClass(retryBtn, 'hideCls');
                        $A.util.removeClass(cancelBtn, 'hideCls');
                        $A.util.removeClass(SuccessApproval, 'hideCls');

                        // 실패사유 DataTable Data Setting
                        let resultObj = {};
                        resultObj.Name = tempObj.BillingDetails[0].Name;
                        resultObj.Client = tempObj.Client == undefined ? '' : tempObj.Client.Name;
                        resultObj.Vendor = tempObj.Vendor == undefined ? '' : tempObj.Vendor.Name;
                        resultObj.TotAmount = tempObj.TotAmount;
                        resultObj.TotTax = tempObj.TotTax;
                        resultObj.Status = 'Fail';
                        resultObj.ErrorMsg = result.errMsg;
                        resultData.push(resultObj);
                        console.log('resultData', resultData);
                        // 실패 데이터 이외에 잔여데이터 Mapping
                        if(billingObjList.length > 1){
                            console.log('#4-6');
                            for(var i = 1; i < billingObjList.length; i ++){
                                console.log('#4-7');
                                console.log('billingObjList',billingObjList[i]);
                                resultObj = {};
                                resultObj.Name = billingObjList[i].BillingDetails[0].Name;
                                resultObj.Client = billingObjList[i].Client == undefined ? '' : billingObjList[i].Client.Name;
                                resultObj.Vendor = billingObjList[i].Vendor == undefined ? '' : billingObjList[i].Vendor.Name;
                                resultObj.TotAmount = billingObjList[i].TotAmount;
                                resultObj.TotTax = billingObjList[i].TotTax;
                                resultObj.Status = 'Ready';
                                resultData.push(resultObj);
                            }
                        }
                        console.log('#4-8');
                        component.set('v.resultData', resultData);
                        console.log('#4-8 L ');
                        component.set('v.isLoading', false);
                        self.showMyToast('error', result.errMsg);
                    }
                })
            }else{
                console.log('#5');
                console.log('sendBilling!!!');
                self.apex(component, "sendBilling", {wrapper : billingObj, isMinus : isMinus})
                .then(function(result){
                    console.log('#6');
                    console.log('result' , result);
                    console.log('result.isSucess', result.isSuccess);
                    if(result.isSuccess){
                        console.log('#7');
                        self.showMyToast('success','세금계산서 발행이 완료되었습니다.');
                        $A.get('e.force:refreshView').fire();
                        helper.onClickClose(component, event, helper);
                    }else{
                        console.log('#8');
                        self.showMyToast('error', result.errMsg);
                        $A.util.removeClass(sendBtn, 'hideCls');
                    }
                }).then(function(result){
                    console.log('#9');
                    console.log('#9 L ');
                    $A.util.removeClass(cancelBtn, 'hideCls');
                    component.set('v.isLoading', false);
                });
            }
        })
        // .then(function(result){
        //     console.log('#10');
        //     console.log('#10 L ');
        //     $A.util.removeClass(cancelBtn, 'hideCls');
        //     component.set('v.isLoading', false);
        // });
        console.log('#11');


    },
    sendMinusBilling : function(component, event, helper) {
        console.log('#M1');
        component.set('v.isLoading', true);
        var self 					= this,
            billingObj				= component.get('v.billingObj'),
            billingObjList			= component.get('v.billingObjList'),
            billingMinusObjList		= component.get('v.billingMinusObjList'),
            isMinus                 = true,
            tempObj					= billingMinusObjList[0];
            // tempObj.Email           =
            // tempObj.Email2          =
            console.log('tempObj', tempObj);
            billingObj = billingObjList[0];
            tempObj.MinusRequestDate = billingObj.MinusRequestDate;

            self.apex(component, "sendBilling", {wrapper : tempObj, isMinus : isMinus})
            .then(function(result){
                console.log('#M2');
                console.log('m result' , result);
                console.log('m result.isSucess', result.isSuccess);
                if(result.isSuccess){
                    if(billingMinusObjList.length != 1){
                        console.log('#M2-1');
                        
                        billingMinusObjList.splice(0,1);
                        console.log('billingMinusObjList ::; ' ,billingMinusObjList);
                        
                        component.set('v.billingMinusObjList', billingMinusObjList);
                        self.sendMinusBilling(component, event, helper);
                    }else{
                        console.log('#M3');
                        console.log('billingMinusObjList ::; ' ,billingMinusObjList);
                        component.set('v.isMinusCompelete', true);
                        self.sendBilling(component, event, helper);
                    }
                }else{
                    console.log('#M4');
                    console.log('#M4 L ');
                    component.set('v.isLoading', false);
                    self.showMyToast('error', result.errMsg);
                }
            })
            console.log('#M5');
    },
    apex : function(component, apexAction, params){
        return new Promise( $A.getCallback( function( resolve, reject ) {
            var action = component.get("c."+apexAction+"");
            action.setParams( params );
            action.setCallback( this, function(callbackResult) {
                if(callbackResult.getState()=='SUCCESS') {
                    resolve( callbackResult.getReturnValue() );
                }
                if(callbackResult.getState()=='ERROR') {
                    console.log('ERROR', callbackResult.getError() );
                    reject( callbackResult.getError() );
                }
            });
            $A.enqueueAction( action );
        }));
    },
    showMyToast : function(type, msg) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            type: type,
            duration: 3000,
            mode: 'dismissible',
            message: msg
        });
        toastEvent.fire();
	},
    showMessage: function (message, type) {
        let title = "Success!";
        if (type == "error") {
            title = "Error!";
        }// 24.08.09 수정
        else if (type == "warning") {
            title = "Warning!";
        }
        let toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": title,
            "message": message,
            "type": type
        });
        toastEvent.fire();
    }
})