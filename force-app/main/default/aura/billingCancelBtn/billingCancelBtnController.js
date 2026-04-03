/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 2024-08-09
 * @last modified by  : chungwoo.lee@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   04-24-2024   geonsang.park@sobetec.com   Initial Version
**/
({
    doInit : function(component, event, helper){
        component.set('v.columns', [
            {label: 'Approval Number', fieldName: 'ApprovalNumber', type: 'text', initialWidth: 200},
            {label: 'Issue Date', fieldName: 'DeadLineDate', type: 'date'},
            {label: 'Cilent', fieldName: 'Client', type: 'text'},
            {label: 'Agency Commission', fieldName: 'ACCost', type: 'currency'},
            {label: 'Vendor', fieldName: 'Vendor', type: 'text'},
            {label: 'Media Commission', fieldName: 'MCCost', type: 'currency'},
            {label: 'Gross Cost', fieldName: 'GCCost', type: 'currency'},
            {label: 'Billing Type', fieldName: 'BillingType', type: 'text'}
        ]);
    },
	isHiddenChange : function(component, event, helper) {
        if(!component.get('v.isHidden')) helper.isHiddenChange(component, event);
    },
    cancelBill : function(component, evnet, helper){
        component.set('v.isLoading', true);
        let billingDetailIDS = component.get('v.billingDetailIDS')
        let samartBillingNumber = component.get('v.samartBillingNumber');
        helper.fetchData(component, 'confirmationOfCancellation',{issueId:samartBillingNumber})
        .then($A.getCallback(function(result){
            if(result == 'SUCCESS'){
                helper.cancelBill(component, evnet, helper);
            }else if(result == 'Fail'){
                component.set('v.isLoading', false);
                let toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    // 24.08.09 수정
                    // "title": 'Error',
                    // "message": '이미 광고주 수신 및 국세청 전송완료된 세금계산서 입니다.',
                    // "type": 'Error'
                    "title": 'Warning',
                    "message": '이미 광고주 수신 및 국세청 전송완료된 세금계산서 입니다.',
                    "type": 'Warning'
                });
                toastEvent.fire();
                return;
            }else if(result == 'null'){
                component.set('v.isLoading', false);
                let toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    // 24.08.09 수정
                    // "title": 'Error',
                    // "message": '해당하는 SmartBill_Info 레코드가 없습니다.',
                    // "type": 'Error'
                    "title": 'Warning',
                    "message": '해당하는 SmartBill_Info 레코드가 없습니다.',
                    "type": 'Warning'
                });
                toastEvent.fire();
                return;
            }else{
                component.set('v.isLoading', false);
                let toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    // 24.08.09 수정
                    // "title": 'Error',
                    // "message": '이미 취소완료 된 세금계산서 입니다.',
                    // "type": 'Error'
                    "title": 'Warning',
                    "message": '이미 취소완료 된 세금계산서 입니다.',
                    "type": 'Warning'
                });
                toastEvent.fire();
                return;
            }
        })).catch($A.getCallback(function(error){
            console.log(error);
        }))
    },
    onClickClose : function(component, event, helper){
        helper.onClickClose(component, event, helper);
    },
    onClickNext : function(component, event, helper){
     	var currPageNum 	= component.get('v.currPageNum'),
            nextBtn			= component.find('nextBtn'),
            submitBtn		= component.find('submitBtn'),
            PrevBtn			= component.find('PrevBtn'),
            CostOP			= component.find('CostOP'),
            costType		= component.get('v.costType'),
            Preview			= component.find('Preview'),
            CancelReason	= component.find('CancelReason');
        
        if(!$A.util.isEmpty(costType) && currPageNum == 1){
            $A.util.addClass(CostOP, 'hideCls'); 
            $A.util.removeClass(PrevBtn,'hideCls');
            $A.util.removeClass(Preview,'hideCls');
            currPageNum++;
			
            helper.getCancelData(component, event, helper);
        }else if(currPageNum == 2){
            $A.util.removeClass(CancelReason,'hideCls');
            $A.util.removeClass(submitBtn,'hideCls');
            component.set('v.styleClass', 'cancelModal on');
            currPageNum++;
        }
        
        component.set('v.currPageNum', currPageNum);
        
    },
    onClickPrev : function(component, event, helper){
        var currPageNum 	= component.get('v.currPageNum'),
            nextBtn			= component.find('nextBtn'),
            submitBtn		= component.find('submitBtn'),
            PrevBtn			= component.find('PrevBtn'),
            CostOP			= component.find('CostOP'),
            Preview			= component.find('Preview'),
            CancelReason	= component.find('CancelReason');
        
        if(currPageNum == 2){ 
            $A.util.removeClass(CostOP, 'hideCls'); 
            $A.util.addClass(PrevBtn,'hideCls');
            $A.util.addClass(Preview,'hideCls');
            currPageNum--;
        }else if(currPageNum == 3){
            $A.util.removeClass(nextBtn, 'hideCls');
            $A.util.removeClass(Preview,'hideCls');
            $A.util.addClass(CancelReason,'hideCls');
            $A.util.addClass(submitBtn,'hideCls');
            component.set('v.styleClass', 'cancelModal');
            currPageNum--;
        }
        
        component.set('v.currPageNum', currPageNum);
    },
    handlePassVariablesEvent: function(component, event, helper) {
        // JntModal isOpen Event
        helper.onClickClose(component);
    }
})