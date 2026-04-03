/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 04-15-2025
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   04-30-2024   geonsang.park@sobetec.com   Initial Version
**/
({
    doInit : function(component, event, helper) {
        console.log('doInit!!!');
        
        // 세금계산서 종류
        var billingOPS = [{'label': $A.get("$Label.c.Bilateral_Tax_Invoice"), 'value': 'Bilateral'}],
        // Vendor, Client 선택
            customerOPS  = [{'label': 'Vendor', 'value': 'Vendor'},
                          {'label': 'Client', 'value': 'Client'}],

            uploadOPS	= [{'label' : 'Single Bill', 'value' : 'Single'},
                          {'label' : 'Multi Bill', 'value' : 'Multi'}],

            costOPS    = [{'label': 'Agency Commission', 'value': 'AC'},
                          {'label': 'Media Commission', 'value': 'MC'},
                          {'label': 'Media Cost', 'value': 'GC'},
                          {'label': 'Media Cost + Agency Commission(Single)', 'value': 'GC_AC_S'},
                          {'label': 'Media Cost + Agency Commission(Multi)', 'value': 'GC_AC_M'},
                          {'label': 'Media Cost + Agency Commission(Total)', 'value': 'GC_AC_T'}
                        ],

            editReasonsOPS    = [
                            {'label': '', 'value': ''},
                            {'label': '기재사항의 착오·정정', 'value': '01'},
                          {'label': '공급가액 변동', 'value': '02'},
                          {'label': '환입', 'value': '03'},
                          {'label': '계약의 해제', 'value': '04'},
                          {'label': '내국신용장 사후 개설', 'value': '05'},
                          {'label': '착오에 의한 이중발생', 'value': '06'}
                        ];

        component.set('v.costOPS', costOPS);
        component.set('v.billingOPS', billingOPS);
        component.set('v.customerOPS' , customerOPS);
		component.set('v.uploadOPS', uploadOPS);
        component.set('v.editReasonsOPS', editReasonsOPS);


        // 성공 실패여부 Setting
        component.set('v.columns', [
            {label: 'BD Number', fieldName: 'Name', type: 'text', initialWidth: 200},
            {label: 'Cilent', fieldName: 'Client', type: 'text'},
            {label: 'Vendor', fieldName: 'Vendor', type: 'text'},
            {label: 'Total Amount', fieldName: 'TotAmount', type: 'currency'},
            {label: 'Total Tax', fieldName: 'TotTax', type: 'currency'},
            {label: 'Status', fieldName: 'Status', type: 'text'},
            {label: 'Error Msg', fieldName: 'ErrorMsg', type: 'text'}
        ]);

        // Default Value Setting
        component.set('v.billingType', 'Bilateral');
        component.set('v.costType', 'AC');
        component.set('v.uploadType', 'Single');

        helper.doInit(component, event);

    },
    onClickRetry : function(component,event, helper){
        var sendBtn 				= component.find('sendBtn'),
            Consignment 			= component.find('Consignment'),
            PrevBtn 				= component.find('PrevBtn'),
            retryBtn 				= component.find('retryBtn'),
            cancelBtn 				= component.find('cancelBtn'),
            SuccessApproval 		= component.find('SuccessApproval');

        $A.util.removeClass(sendBtn, 'hideCls');
        $A.util.removeClass(Consignment, 'hideCls');
        $A.util.removeClass(PrevBtn, 'hideCls');
        $A.util.addClass(retryBtn, 'hideCls');
        $A.util.addClass(cancelBtn, 'hideCls');
        $A.util.addClass(SuccessApproval, 'hideCls');
        component.set('v.resultData', []);
    },
    onClickClose : function(component, event, helper){
        helper.onClickClose(component, event, helper);
    },
    onChangeAmount : function(component,event,helper){
        // var billingType 	= component.get("v.billingType");
        console.log('onChangeAmount');
        var targetIdx 		= event.getSource().get('v.label'),
            targetItemIdx   = event.getSource().get('v.name'),
            billingObjList	= component.get('v.billingObjList');
        console.log('billingObjList', billingObjList);
        console.log('targetIdx', targetIdx);
        console.log('targetItemIdx', targetItemIdx);
        var billingObject = billingObjList[targetIdx];
        console.log(billingObject.BillingDetails);
        let totalAmount = 0;
        let totalTax = 0;
        // billingObject[].Tax =
        for(let billingDetail of billingObject.BillingDetails){
            billingDetail.Tax = Math.round(Number(billingDetail.CommissionForBilling) * (Number(billingDetail.OriginalTax)/100));
            console.log(billingDetail.CommissionForBilling);
            totalAmount += Number(billingDetail.CommissionForBilling);
            totalTax += Math.round(Number(billingDetail.Tax));
        }
        billingObject.TotAmount = totalAmount;
        billingObject.TotTax = totalTax;
        billingObject.TotCost = Number(billingObject.TotAmount) + Number(billingObject.TotTax);
        billingObjList[targetIdx] = billingObject;
        component.set('v.billingObjList', billingObjList);
    },
    onChangeName : function(component,event,helper){        
        
        var getids = event.target.name.split('_');
        var targetIdx 		= getids[0];
        var targetItemIdx   = getids[1];
        var billingObjList	= component.get('v.billingObjList');
        
        var billingObject = billingObjList[targetIdx];
        var billingObjectItem = billingObject.BillingDetails[targetItemIdx];
        
        billingObjectItem.Name = event.target.value;
        component.set('v.billingObjList', billingObjList);
    },
    onChangeTax : function(component,event,helper){
        // var billingType 	= component.get("v.billingType");
        console.log('onChangeAmount');
        var targetIdx 		= event.getSource().get('v.label'),
            billingObjList	= component.get('v.billingObjList');
        console.log('billingObjList', billingObjList);
        console.log('targetIdx', targetIdx);
        var billingObject = billingObjList[targetIdx];
        console.log(billingObject.BillingDetails);
        let totalAmount = 0;
        let totalTax = 0;
        for(let billingDetail of billingObject.BillingDetails){
            console.log(billingDetail.CommissionForBilling);
            totalAmount += Number(billingDetail.CommissionForBilling);
            totalTax += Math.round(Number(billingDetail.Tax));
        }
        billingObject.TotAmount = totalAmount;
        billingObject.TotTax = totalTax;
        billingObject.TotCost = Number(billingObject.TotAmount) + Number(billingObject.TotTax);
        billingObjList[targetIdx] = billingObject;
        component.set('v.billingObjList', billingObjList);
    },
    onChangeReqDate : function(component,event,helper){
        // var billingType 	= component.get("v.billingType");
        var targetIdx 		= event.getSource().get('v.label'),
            billingObjList	= component.get('v.billingObjList');
        console.log('billingObjList', billingObjList);
        console.log('targetIdx', targetIdx);
        console.log('billingObjList[targetIdx]', billingObjList[targetIdx]);
        console.log('billingObjList[targetIdx].RequestDate', billingObjList[targetIdx].RequestDate);
        console.log('billingObjList[targetIdx].RequestDate.split', billingObjList[targetIdx].RequestDate.split('-'));
        billingObjList[targetIdx].RequestMonth	= billingObjList[targetIdx].RequestDate.split('-')[1];
        billingObjList[targetIdx].RequestDay 	= billingObjList[targetIdx].RequestDate.split('-')[2];


        component.set('v.billingObjList', billingObjList);
        // if(billingType == 'Bilateral'){
        //     var targetIdx 		= event.getSource().get('v.label'),
        //         billingObjList	= component.get('v.billingObjList');
        //     // console.log(billingObj.RequestDate);
        //     // console.log(billingObj.RequestDate.split('-')[1]);
        //     // console.log(billingObj.RequestDate.split('-')[2]);

        //     billingObjList[targetIdx].RequestMonth	= billingObjList[targetIdx].RequestDate.split('-')[1];
        //     billingObjList[targetIdx].RequestDay 	= billingObjList[targetIdx].RequestDate.split('-')[2];
        //     // component.set('v.reqMonth',billingObj.RequestDate.split('-')[1]);
        //     // component.set('v.reqDate',billingObj.RequestDate.split('-')[2]);
        //     component.set('v.billingObjList', billingObjList);
        // }else{
        //     var targetIdx 		= event.getSource().get('v.label'),
        //         billingObjList	= component.get('v.billingObjList');

        //     billingObjList[targetIdx].RequestMonth	= billingObjList[targetIdx].RequestDate.split('-')[1];
        //     billingObjList[targetIdx].RequestDay 	= billingObjList[targetIdx].RequestDate.split('-')[2];


        //     component.set('v.billingObjList', billingObjList);
        // }
    },
    onChangeMinusReqDate : function(component,event,helper){
        // var billingType 	= component.get("v.billingType");
        var targetIdx 		= event.getSource().get('v.label'),
            billingObjList	= component.get('v.billingObjList');
        console.log('billingObjList', billingObjList);
        console.log('targetIdx', targetIdx);
        console.log('billingObjList[targetIdx]', billingObjList[targetIdx]);
        console.log('billingObjList[targetIdx].RequestDate', billingObjList[targetIdx].RequestDate);
        console.log('billingObjList[targetIdx].RequestDate.split', billingObjList[targetIdx].RequestDate.split('-'));
        billingObjList[targetIdx].RequestMonth	= billingObjList[targetIdx].RequestDate.split('-')[1];
        billingObjList[targetIdx].RequestDay 	= billingObjList[targetIdx].RequestDate.split('-')[2];


        component.set('v.billingObjList', billingObjList);
    },
    onChangeEditReasons : function(component,event,helper){
        // 01 : 기재사항의 착오·정정, 02: 공급가액 변동, 03: 환입, 04 : 계약의 해제, 05 : 내국신용장 사후 개설, 06 : 착오에 의한 이중발행
        console.log('onChangeEditReasons');
        var targetIdx 		= event.getSource().get('v.label'),
            billingObjList	= component.get('v.billingObjList'),
            description     = '',
            requestDate     = '';

        var firstRequestDate = component.get('v.firstRequestDate');
        console.log('targetIdx', targetIdx);
        console.log('firstRequestDate', firstRequestDate);
        var billingObject = billingObjList[targetIdx];
        var amendCode = billingObject.AmendCode;
        description = billingObject.InitDescription1;
        console.log('billing.AmendCode', amendCode);

        if(amendCode == '01' || amendCode == '05' || amendCode == '06'){
            requestDate = firstRequestDate;
            if(amendCode == '05') description += ' / 내국신용개설일자 기재';
            component.set('v.billingObjList', billingObjList);
        }
        else if(amendCode == '02' || amendCode == '03' || amendCode == '04'){
            requestDate = billingObject.InitRequestDate;
            description += ' / 당초 세금계산서 작성일자 : ' + firstRequestDate;
        }
        else{
            requestDate = billingObject.InitRequestDate;
        }

        billingObject.RequestDate = requestDate;
        billingObject.RequestMonth	= billingObject.RequestDate.split('-')[1];
        billingObject.RequestDay 	= billingObject.RequestDate.split('-')[2];
        billingObject.Description1  = description;

        var isAtivce = false;
        if(amendCode == '01' || amendCode == '02' || amendCode == '05' || amendCode == ''){
            if(billingObject.isMinus){
                isAtivce = true;
            }
            billingObject.isMinus = false;
        }
        else if(amendCode == '03' || amendCode == '04' || amendCode == '06'){
            if(!billingObject.isMinus){
                isAtivce = true;
            }
            billingObject.isMinus = true;
        }

        if(isAtivce){
            billingObject.TotAmount *= -1;
            billingObject.TotTax    *= -1;
            billingObject.TotCost   *= -1;
            for(let billingDetail of billingObject.BillingDetails){
                billingDetail.CommissionForBilling *= -1;
                billingDetail.Tax *= -1;
            }
        }

        if(amendCode == '01' || amendCode == '05'){
            component.set('v.isMinusDate', true);
        }
        else{
            component.set('v.isMinusDate', false);
        }

        billingObjList[targetIdx] = billingObject;
        console.log('05');
        component.set('v.billingObjList', billingObjList);
        console.log('06');

        // const editReasons = component.find('editReasons').get('v.value');
        console.log('billingObjList', component.get('v.billingObjList'));

    },
    onChangeReceipt : function(component, event, helper){
        var targetID 			= event.target.id,
            billingType 		= component.get("v.billingType");

        console.log('targetID', targetID);
        if(billingType == 'Bilateral'){
            var receipt 	= component.find('Bilateral_receipt'),
                bill 		= component.find('Bilateral_bill'),
                billingObj	= component.get('v.billingObj');
                billingObjList	= component.get('v.billingObjList'),
                idx 			= targetID.split('_')[1];
            // if(targetID.indexOf('bill') != -1){
            //     $A.util.addClass(bill, 'checked');
            //     $A.util.removeClass(receipt, 'checked');
            //     billingObj.ReceiptOption = '02';
            // }else{
            //     $A.util.addClass(receipt, 'checked');
            //     $A.util.removeClass(bill, 'checked');
            //     billingObj.ReceiptOption = '01';
            // }
            if(targetID.indexOf('bill') != -1){
                if(billingObjList.length > 1){
                    $A.util.addClass(bill[idx], 'checked');
                    $A.util.removeClass(receipt[idx], 'checked');
                }else{
                    $A.util.addClass(bill, 'checked');
                    $A.util.removeClass(receipt, 'checked');
                }
                billingObjList[idx].ReceiptOption = '02';
            }else{
                if(billingObjList.length > 1){
                    $A.util.addClass(receipt[idx], 'checked');
                    $A.util.removeClass(bill[idx], 'checked');
                }else{
                    $A.util.addClass(receipt, 'checked');
                    $A.util.removeClass(bill, 'checked');
                }
                billingObjList[idx].ReceiptOption = '01';
            }
            component.set('v.billingObjList',billingObjList);
            console.log('양자 ' ,billingObjList[idx].ReceiptOption);
            component.set('v.billingObj', billingObj);            
            console.log('billing obj List End:: ', component.get('v.billingObjList'));
        }else{
            var idx 			= targetID.split('_')[1],
                receipt 		= component.find('receipt'),
                bill 			= component.find('bill'),
                billingObjList	= component.get('v.billingObjList');
            console.log('idx' , idx);

            console.log('billingObjList', billingObjList);
            if(targetID.indexOf('bill') != -1){
                if(billingObjList.length > 1){
                    $A.util.addClass(bill[idx], 'checked');
                    $A.util.removeClass(receipt[idx], 'checked');
                }else{
                    $A.util.addClass(bill, 'checked');
                    $A.util.removeClass(receipt, 'checked');
                }
                billingObjList[idx].ReceiptOption = '02';
            }else{
                if(billingObjList.length > 1){
                    $A.util.addClass(receipt[idx], 'checked');
                    $A.util.removeClass(bill[idx], 'checked');
                }else{
                    $A.util.addClass(receipt, 'checked');
                    $A.util.removeClass(bill, 'checked');
                }
                billingObjList[idx].ReceiptOption = '01';
            }
            component.set('v.billingObjList',billingObjList);
        }
    },
    onClickSend : function(component, event, helper) {
        var sendBtn				= component.find('sendBtn'),
            cancelBtn			= component.find('cancelBtn'),
            billingObjList			= component.get('v.billingObjList');        
        for(let obj of billingObjList){
            for(let bds of obj.BillingDetails){
                if(bds.Name.length > 60){
                    const toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": "알림",
                        "message": '[ '+ bds.ItemName + ' ]' + ' 품목의 규격이 60자 초과하였습니다.',
                        "type": "Info"
                    });
                    toastEvent.fire(); 
                    return;
                }
            }
        }
        component.set('v.isLoading', true);
        // 더블클릭 방지
        $A.util.addClass(sendBtn, 'hideCls');
        $A.util.addClass(cancelBtn, 'hideCls');
        helper.sendBilling(component, event, helper);
    },
	onClickNext : function(component, event, helper) {
        console.log('onClickNext');
        console.log('isFinance', component.get("v.isFinance"));
        console.log('billingStatus', component.get("v.billingStatus"));

		var billingType 	= component.get("v.billingType"),
            costType 		= component.get("v.costType"),
            CostOP 			= component.find('CostOP'),
            customerOPS		= component.find('customerOPS'),
            BillingOP		= component.find('BillingOP'),
            Consignment		= component.find('Consignment'),
            Bilateral		= component.find('Bilateral'),
            Email           = component.find('Email'),
            PrevBtn			= component.find('PrevBtn'),
            currPageNum 	= component.get("v.currPageNum"),
            customerType	= component.get('v.customerType'),
            ids				= component.get("v.billingDetailIDS"),
            sendBtn			= component.find('sendBtn'),
            nextBtn			= component.find('nextBtn'),
            uploadOPS		= component.find('uploadOPS'),
            uploadType		= component.get('v.uploadType'),
            isHidden        = component.get('v.isHidden'),
            costOPS			= [];
        let sendBillingDetailList = component.get('v.sendBillingDetailList');
        console.log('isHidden', isHidden);
        console.log('ids', JSON.stringify(ids));
        console.log('sendBillingDetailList :: ', JSON.stringify(sendBillingDetailList,null,2));
        // 세금계산서 종류 선택 완료시
        if(!$A.util.isEmpty(billingType) && currPageNum == 1){
            // if(ids.length > 1){
            //     if(billingType == 'Bilateral'){
            //         costOPS    = [{'label': 'Agency Commission', 'value': 'AC'},
            //                       {'label': 'Media Cost', 'value': 'GC'}];
            //     }else{
            //         costOPS    = [{'label': 'Agency Commission', 'value': 'AC'}];
            //     }
            // }else if(ids.length == 1){
            //     costOPS    = [{'label': 'Agency Commission', 'value': 'AC'},
            //                   {'label': 'Media Commission', 'value': 'MC'},
            //                   {'label': 'Media Cost', 'value': 'GC'}];
            // }
            // component.set('v.costOPS', costOPS);
            if(billingType == 'Bilateral'){
                
                component.set('v.costType', 'GC_O_M');
                component.set('v.isBilateral', true);
                component.set('v.isConsignment', false);
            }else if(billingType == 'Consignment'){
                costOPS    = [
                    {'label': 'Media Cost', 'value': 'GC'},
                    {'label': 'Media Cost(Total)', 'value': 'GCT'},
                ];
                component.set('v.costOPS', costOPS);
                component.set('v.costType', 'GC');
                component.set('v.isBilateral', false);
                component.set('v.isConsignment', true);
            }

            $A.util.addClass(BillingOP, 'hideCls');
            $A.util.removeClass(CostOP, 'hideCls');
            $A.util.removeClass(PrevBtn, 'hideCls');
            ++currPageNum;

        // Cost Type 선택 완료 시
        }else if(!$A.util.isEmpty(costType) && currPageNum == 2){
            console.log('costType ',costType);
            $A.util.addClass(CostOP, 'hideCls');
            // if(billingType == 'Bilateral'){
            //     if(costType == 'AC'){
            //         var customerOPSArray  = [{'label': 'Client', 'value': 'Client'}];
            //         component.set('v.customerOPS' , customerOPSArray);
            //     }
            //     else if(costType == 'MC'){
            //         var customerOPSArray  = [{'label': 'Vendor', 'value': 'Vendor'}];
            //         component.set('v.customerOPS' , customerOPSArray);
            //     }
            //     else if(costType == 'GC'){
            //         var customerOPSArray  = [{'label': 'Client', 'value': 'Client'}];
            //         component.set('v.customerOPS' , customerOPSArray);
            //     }

            //     $A.util.removeClass(customerOPS, 'hideCls');
            // }else{
            if(costType == 'GC_AC_T' || costType == 'GC_M_AC_M' || costType == 'GC_T_AC_T' || costType == 'GC_M_AC_T' ||
                costType == 'GC_AC_CN_T' || costType == 'G_GC_AC_T' || costType == 'G_GC_M_AC_M'||
                costType == 'G_GC_T_AC_T' || costType == 'G_GC_M_AC_T' || costType == 'G_GC_AC_CN_T'){
                console.log('do not next');
                let GrossCost = 0;
                let ACAmount = 0;
                for(let billingDetail of sendBillingDetailList){
                    GrossCost += billingDetail.BillingCost__c != null ? billingDetail.BillingCost__c : 0;
                    ACAmount += billingDetail.AgencyCommissionForBilling__c != null ? billingDetail.AgencyCommissionForBilling__c : 0;
                }
                console.log('GrossCost ::: ' , GrossCost);
                console.log('ACAmount ::: ' , ACAmount);
                
                if(GrossCost > 0 && ACAmount == 0){
                    const toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": "Warning",
                        "message": 'Agency Commission 금액이 0이므로 해당 양식의 세금계산서를 발행 할 수 없습니다.',
                        "type": "Info"
                    });
                    toastEvent.fire();
                    helper.onClickClose(component, event,helper);
                    
                }
                if(GrossCost == 0 && ACAmount > 0){
                    const toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": "Warning",
                        "message": 'Media Cost 금액이 0이므로 해당 양식의 세금계산서를 발행 할 수 없습니다.',
                        "type": "Info"
                    });
                    toastEvent.fire();
                    helper.onClickClose(component, event,helper);
                    
                }
            }
            var uploadArray = [];
            if(costType == 'GCT' || 
                costType == 'GC_O_T' || costType == 'G_GC_O_T' || costType == 'AC_O_T' ||
                costType == 'G_AC_O_T' || costType == 'GC_T_AC_T' || costType == 'G_GC_T_AC_T' ||
                costType == 'GC_M_AC_T' || costType == 'G_GC_M_AC_T' ||
                costType == 'G_GC_AC_CN_T' || costType == 'GC_AC_CN_T' || costType == 'PNG'
            ){
                uploadArray	= [{'label' : 'Only Single Bill', 'value' : 'Single'}];
            }
            else if(ids.length == 1){
                uploadArray	= [{'label' : 'Single Bill', 'value' : 'Single'}];
            }
            else{
                uploadArray	= [{'label' : 'Single Bill', 'value' : 'Single'},
                                {'label' : 'Multi Bill', 'value' : 'Multi'}];
            }
            component.set('v.uploadOPS', uploadArray);
            component.set('v.uploadType', 'Single');

            $A.util.removeClass(uploadOPS, 'hideCls');
            // }
            ++currPageNum;
        }else if(currPageNum == 3){
            if(costType == 'AC_O_M' || costType == 'GC_O_M' || costType == 'G_AC_O_M' || costType == 'G_GC_O_M' || 
                costType == 'GC_O_T' || costType == 'AC_O_T' || costType == 'G_GC_O_T' || costType == 'G_AC_O_T' ||
                costType == 'GC_AC_T' || costType == 'GC_M_AC_M' || costType == 'GC_T_AC_T' || costType == 'GC_M_AC_T' ||
                costType == 'G_GC_AC_T' || costType == 'G_GC_M_AC_M' || costType == 'G_GC_T_AC_T' || costType == 'G_GC_M_AC_T' ||
                costType == 'G_GC_AC_CN_T' || costType == 'GC_AC_CN_T' || costType == 'PNG' ||
                costType == 'GCT' || costType == 'GC'
            ){
                var customerTypeValue = 'Client';
                component.set('v.customerType', customerTypeValue);
            }
            else if(costType == 'MC_O_M' || costType == 'G_MC_O_M'){
                var customerTypeValue = 'Vendor';
                component.set('v.customerType', customerTypeValue);
            }

            if(uploadType == 'Single' && ids.length > 1){
                console.log('Single Controller');
                if(billingType == 'Bilateral'){
                    $A.util.addClass(Consignment, 'hideCls');
                    $A.util.removeClass(Bilateral, 'hideCls');
                }
                else{
                    $A.util.addClass(Bilateral, 'hideCls');
                    $A.util.removeClass(Consignment, 'hideCls');
                }
                // $A.util.addClass(Bilateral, 'hideCls');
                // $A.util.removeClass(Consignment, 'hideCls');
                $A.util.addClass(uploadOPS, 'hideCls');
                helper.isSingleBilling(component, event, helper);
                
                $A.util.removeClass(sendBtn,'hideCls');
                $A.util.addClass(nextBtn,'hideCls');
                ++currPageNum;
            }
            // if(billingType == 'Bilateral' && !$A.util.isEmpty(customerTypeValue)){
            //     $A.util.addClass(Consignment, 'hideCls');
            //     // $A.util.addClass(customerOPS, 'hideCls');
            //     $A.util.addClass(uploadOPS, 'hideCls');
            //     $A.util.removeClass(Bilateral, 'hideCls');
            //     helper.getPreviewData(component, event, helper);
            //     $A.util.removeClass(sendBtn,'hideCls');
            //     $A.util.addClass(nextBtn,'hideCls');
            //     ++currPageNum;
            // }else if(billingType != 'Bilateral' && !$A.util.isEmpty(uploadType)){
            //     $A.util.addClass(Bilateral, 'hideCls');
            //     $A.util.removeClass(Consignment, 'hideCls');
            //     $A.util.addClass(uploadOPS, 'hideCls');
            //     helper.getPreviewData(component, event, helper);
            //     $A.util.removeClass(sendBtn,'hideCls');
            //     $A.util.addClass(nextBtn,'hideCls');
            //     ++currPageNum;
            // }
            else if(billingType == 'Bilateral'){
                $A.util.addClass(Consignment, 'hideCls');
                // $A.util.addClass(customerOPS, 'hideCls');
                $A.util.addClass(uploadOPS, 'hideCls');
                $A.util.removeClass(Bilateral, 'hideCls');
                helper.getPreviewData(component, event, helper);
                
                $A.util.removeClass(sendBtn,'hideCls');
                $A.util.addClass(nextBtn,'hideCls');
                ++currPageNum;
            }
            else if(!$A.util.isEmpty(uploadType) || !$A.util.isEmpty(customerTypeValue)){
                $A.util.addClass(Bilateral, 'hideCls');
                $A.util.removeClass(Consignment, 'hideCls');
                $A.util.addClass(uploadOPS, 'hideCls');
                helper.getPreviewData(component, event, helper);
                
                $A.util.removeClass(sendBtn,'hideCls');
                $A.util.addClass(nextBtn,'hideCls');
                ++currPageNum;
            }
            helper.getContactList(component, event, helper);
        }        
        
        component.set("v.currPageNum", currPageNum);
    },
    onClickPrev : function(component, event, helper) {
        var CostOP 			= component.find('CostOP'),
            BillingOP		= component.find('BillingOP'),
            PrevBtn			= component.find('PrevBtn'),
            currPageNum 	= component.get("v.currPageNum"),
            customerOPS		= component.find('customerOPS'),
            Consignment		= component.find('Consignment'),
            sendBtn			= component.find('sendBtn'),
            nextBtn			= component.find('nextBtn'),
            Bilateral		= component.find('Bilateral'),
            billingType 	= component.get("v.billingType"),
            uploadOPS		= component.find('uploadOPS');

        console.log('currPageNum', currPageNum);
        if(currPageNum == 4){
            component.set('v.billingObjList', []);
            component.set('v.uploadType', 'Single');
            $A.util.addClass(sendBtn,'hideCls');
            $A.util.removeClass(nextBtn,'hideCls');
            if(billingType == 'Bilateral'){
            //     $A.util.removeClass(customerOPS, 'hideCls');
                $A.util.addClass(Bilateral, 'hideCls');
            }else{
                $A.util.addClass(Consignment, 'hideCls');
            }
            $A.util.removeClass(uploadOPS, 'hideCls');
            --currPageNum;
        }else if(currPageNum == 3){
            $A.util.removeClass(CostOP, 'hideCls');

            // if(billingType == 'Bilateral'){
            //     $A.util.addClass(customerOPS, 'hideCls');
            // }else{
                $A.util.addClass(uploadOPS, 'hideCls');
            // }
            --currPageNum;
        }else if(currPageNum == 2){
            $A.util.removeClass(BillingOP, 'hideCls');
            $A.util.addClass(CostOP, 'hideCls');
            $A.util.addClass(PrevBtn, 'hideCls');
            --currPageNum;
        }
        component.set("v.currPageNum", currPageNum);

    },
    handlePassVariablesEvent: function(component, event, helper) {
        // JntModal isOpen Event
        helper.onClickClose(component);
    },
    handleChange: function (cmp, event) {
        // This will contain the string of the "value" attribute of the selected option
        var selectedOptionValue = event.getParam("value");
        alert("Option selected with value: '" + selectedOptionValue + "'");
    },
    itemRemove : function(component, event, helper) {
        let selectedContactList= component.get('v.selectedContactList');
        console.log('selectedContactList::: ', selectedContactList);
        let id = event.getParam("item").value;
        console.log('id::: ', id);
        selectedContactList = selectedContactList.filter(contact => contact.value != id);
        component.set('v.selectedContactList',selectedContactList);
        let billingObj = component.get('v.billingObj');        
        for(let i in selectedContactList){
            if(i == 0){
                billingObj.Manager = selectedContactList[i].label;
                billingObj.Email = selectedContactList[i].value;
            }else if(i == 1){
                billingObj.Manager2 = selectedContactList[i].label;
                billingObj.Email2 = selectedContactList[i].value;
            }else{
                break;
            }                
        }
        if(selectedContactList[0] == null || selectedContactList[0] == undefined){
            billingObj.Manager = '';
            billingObj.Email = '';
        }
        if(selectedContactList[1] == null || selectedContactList[1] == undefined){
            billingObj.Manager2 = '';
            billingObj.Email2 = '';
        }
        console.log('billingObj ::: ' ,billingObj);
        component.set('v.billingObj',billingObj);
    },
    contactChange : function(component, event, helper) {
        let AlreadyAdded = false;
        let contact = component.get('v.contact');
        let selectedContactList= component.get('v.selectedContactList');
        component.set('v.selectedContactList',selectedContactList);
        let contactList = component.get('v.contactList');
        let billingObj = component.get('v.billingObj');
        if(contact != 'Contact'){
            for (let i = 0; i < selectedContactList.length; i++) {
                if (contact === selectedContactList[i].value) {
                    // 24.08.09 수정
                    // helper.showMessage("Already Added", "error");
                    helper.showMessage("Already Added", "warning");
                    AlreadyAdded = true;
                    break;
                }
            }
            for(let obj of contactList){
                if(obj.email == contact){
                    if (! AlreadyAdded){
                        selectedContactList.push({label: obj.manager, value: obj.email});
                        component.set('v.selectedContactList', selectedContactList);
                    }
                }
            }
            for(let i in selectedContactList){
                if(i == 0){
                    billingObj.Manager = selectedContactList[i].label;
                    console.log('billingObj Manager ::: ' ,billingObj.Manager);
                    billingObj.Email = selectedContactList[i].value;
                }else if(i == 1){
                    billingObj.Manager2 = selectedContactList[i].label;
                    billingObj.Email2 = selectedContactList[i].value;
                }else{
                    break;
                }                
            }
        }
        component.set('v.billingObj',billingObj);
        component.set('v.contact','None');
        
    },

    resize : function(component, event, helper) {    
      
        let textarea = event.target;
        
        textarea.style.height = '1px';
        textarea.style.height = (1 + textarea.scrollHeight) + 'px';      
    },

    handleRecordUpdated: function (component, event, helper) {
        var eventParams = event.getParams();
        console.log('changeType : ' + eventParams.changeType);
        if (eventParams.changeType === "LOADED") {            
            component.set('v.recordType',component.get('v.targetObj.Campaign__r.RecordType.Name'));
            console.log(component.get('v.recordType'));
            var billingOPS = component.get('v.billingOPS');
            if(component.get('v.recordType') == 'Campaign'){
                billingOPS.push({'label': $A.get("$Label.c.consignment_tax_invoice"), 'value': 'Consignment'});
                component.set('v.billingOPS',billingOPS);
            }

        } else if (eventParams.changeType === "CHANGED") {
            // record is changed
        } else if (eventParams.changeType === "REMOVED") {
            // record is deleted
        } else if (eventParams.changeType === "ERROR") {
            // there’s an error while loading, saving, or deleting the record
        }
    },
    
})