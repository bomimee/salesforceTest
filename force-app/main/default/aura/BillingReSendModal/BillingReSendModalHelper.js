/**
 * @description       :
 * @author            : geonsang.park@sobetec.com
 * @group             :
 * @last modified on  : 07-05-2024
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   02-23-2024   geonsang.park@sobetec.com   Initial Version
**/
({
    doInit : function(component, event, helper) {
        var self 					= this,
            Bilateral 				= component.find('Bilateral'),
            Consignment 			= component.find('Consignment'),
            billingNumber           = component.get('v.samartBillingNumber'),
            targetValue             = component.get('v.targetValue')
        console.log('sendTarget:::', targetValue);
        console.log('billingNumber:::', billingNumber);
        console.log('InitWrapper');
        component.set('v.isLoading', true);

        self.apex(component, "getReSendWrapper", {SmartBillingNumber : billingNumber})
        .then(function(result){
            console.log('InitSubmitWrapper' , result);
            component.set('v.billingDetailIDS',result.bdIDS[0]);
            component.set('v.billingObj', result);
            component.set('v.resendCostType', result.costType);

            if(result.billingType == 'Consignment'){
                $A.util.addClass(Bilateral, 'hideCls');
                $A.util.removeClass(Consignment, 'hideCls');
            }else{
                $A.util.addClass(Consignment, 'hideCls');
                $A.util.removeClass(Bilateral, 'hideCls');
            }
            component.set('v.isLoading', false);
            // self.getPreviewData(component, event, helper);
            // component.set('v.isLoading', false);

            self.apex(component, 'getBillingStatus', {bdIDS : component.get('v.billingDetailIDS')[0], costType : component.get('v.resendCostType')})
            .then(function(result){
                console.log('Final Result', result);
                console.log('getBillingStatus:::' , result.StatusValue);
                component.set('v.billingStatus',result.StatusValue);
                component.set('v.issuedId',result.IssuedId);
            });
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
            Bilateral 				= component.find('Bilateral'),
            Consignment 			= component.find('Consignment'),
            tempIDS					= [];

        console.log('getPreviewData');
        console.log('calloutNum', calloutNum);
        component.set('v.isLoading', true);
        console.log('billingObj', billingObj);
        console.log('billingDetailIDS', billingDetailIDS);
        console.log('getPreviewData billingDetailIDSS', billingDetailIDSS);
        console.log('getPreviewData billingDetailIDSS', billingDetailIDSS.length);
        console.log('uploadType', uploadType);
        console.log('billingType', billingType);
        console.log('billingObjList', billingObjList);
        console.log('tempIDS', tempIDS);
        console.log('billingObj.billingType', billingObj.billingType);
        console.log('billingObj.costType', billingObj.costType);
        console.log('billingObj.customerType', billingObj.customerType);


            // billingObj.bdIDS				= billingDetailIDS;
        console.log('billingObj.bdIDS', billingObj.bdIDS);
        self.apex(component, "getPreviewData", {wrapper : billingObj, type : 'reSend'})
        .then(function(result){
            console.log('result' , result);
            if(billingType == 'Consignment'){
                $A.util.addClass(Bilateral, 'hideCls');
                $A.util.removeClass(Consignment, 'hideCls');
                component.set('v.billingObj', result);
                // billingObjList.push(result);
                // component.set('v.billingObjList', billingObjList);
            }else{
                $A.util.addClass(Consignment, 'hideCls');
                $A.util.removeClass(Bilateral, 'hideCls');
                component.set('v.billingObj', result);
                // billingObjList.push(result);
                // component.set('v.billingObjList', billingObjList);
                // component.set('v.billingObj', result);
                // component.set('v.reqMonth',result.RequestDate.split('/')[1]);
                // component.set('v.reqDate',result.RequestDate.split('/')[2]);
            }

        }).then(function(result){
            component.set('v.isLoading', false);
        });
    },
    onClickClose : function(component, event, helper){
        var CostOP 					= component.find('CostOP'),
            customerOPS				= component.find('customerOPS'),
            BillingOP				= component.find('BillingOP'),
            Consignment				= component.find('Consignment'),
            Bilateral				= component.find('Bilateral'),
            sendBtn					= component.find('sendBtn'),
            nextBtn					= component.find('nextBtn'),
            uploadOPS				= component.find('uploadOPS'),
            PrevBtn					= component.find('PrevBtn'),
            SuccessApproval			= component.find('SuccessApproval');
        let compEvent	    		= component.getEvent('compEvent');
        let emptyList = [];
            compEvent.setParam({
                "message": emptyList
            });
            compEvent.fire();


        // Variable Reset
		component.set("v.billingType", '');
		component.set("v.customerType", '');
		component.set("v.costType", '')
        component.set("v.currPageNum", 1);
        component.set('v.isHidden', true);

        component.set('v.uploadType', 'Single');
        component.set('v.billingObjList', []);
        component.set('v.billingObj', {});
        component.set('v.billingDetailIDS', []);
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


    },
    reSendBilling : function(component, event, helper) {
        console.log('reSendBilling');
        component.set('v.isLoading', true);
        var self 					= this,
            billingObj				= component.get('v.billingObj'),
            conversationIdList      = [],
            emailList               = [],
            sendBtn				    = component.find('sendBtn'),
            cancelBtn			    = component.find('cancelBtn');
        console.log('billingObj', billingObj);
        console.log('billingObj.ConversationId', billingObj.ConversationId);
        conversationIdList.push(billingObj.ConversationId);
        console.log('conversationIdList', conversationIdList);
        if(billingObj.Email != '' && billingObj.Email != null) emailList.push(billingObj.Email);
        console.log('billingObj.Email', billingObj.Email);

        if(billingObj.Email2 != '' && billingObj.Email2 != null) emailList.push(billingObj.Email2);
        // emailList.push(billingObj.Email2);
        console.log('billingObj.Email2', billingObj.Email2);
        console.log('emailList', emailList);
        console.log('reSendBilling-1');
        self.apex(component, "reSendBilling", {conversationIdList : conversationIdList, emailList : emailList})
        .then(function(result){
            if(result.isSuccess){
                console.log('reSendBilling-2');
                self.showMyToast('success','세금계산서 재발송이 완료되었습니다.');
                $A.get('e.force:refreshView').fire();
                helper.onClickClose(component, event, helper);
            }else{
                console.log('reSendBilling-3');
                component.set('v.isLoading', false);
                self.showMyToast('error', result.errMsg);
                $A.util.removeClass(sendBtn, 'hideCls');
                $A.util.removeClass(cancelBtn, 'hideCls');
            }
            component.set('v.isLoading', false);

        })
    },
    sendMinusBilling : function(component, event, helper) {
        console.log('#M1');
        component.set('v.isLoading', true);
        var self 					= this,
            billingMinusObjList		= component.get('v.billingMinusObjList'),
            isMinus                 = true,
            tempObj					= billingMinusObjList[0];
            console.log('tempObj', tempObj);

            self.apex(component, "sendBilling", {wrapper : tempObj, isMinus : isMinus})
            .then(function(result){
                console.log('#M2');
                console.log('m result' , result);
                console.log('m result.isSucess', result.isSuccess);
                if(result.isSuccess){
                    if(billingMinusObjList.length != 1){
                        billingMinusObjList.splice(0,1);
                        component.set('v.billingMinusObjList', billingMinusObjList);
                        self.sendMinusBilling(component, event, helper);
                    }else{
                        console.log('#M3');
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
	}
})