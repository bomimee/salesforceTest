/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 08-20-2024
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   03-11-2024   geonsang.park@sobetec.com   Initial Version
**/
({
    doInit : function(component, event, helper){
        let today = new Date();        
        let month = today.getMonth() + 1;
        let year = today.getFullYear();
        let firstDayOfMonth = new Date(year, month - 1, 1);
        let startDate = $A.localizationService.formatDate(firstDayOfMonth,'yyyy-MM-dd');
        console.log(startDate);
        let lastDayOfMonth = new Date(year, month, 0);
        let endDate = $A.localizationService.formatDate(lastDayOfMonth,'yyyy-MM-dd');
        console.log(endDate);
        component.set('v.startDateForSearchBox',startDate);
        component.set('v.endDateForSearchBox',endDate);
        helper.fetchData(component, 'getRowsPerPageFromKey',{key:component.get('v.target')})
        .then($A.getCallback(function(response){
            component.set('v.pageRows', response);
            component.set('v.pageRowsOK', response);
            return helper.fetchData(component, 'getData',{searchType:component.get('v.searchType'),startDate:startDate, endDate:endDate})
            .then($A.getCallback(function(response){
                console.log(response);
                
                component.set('v.smartBill_InfoList',response);
                return helper.fetchData(component, 'getBatchDate',{})
                .then($A.getCallback(function(res){
                    if(!$A.util.isEmpty(res)){
                        console.log(res);
                        component.set('v.getMessage',res);
                        helper.fetchData(component, 'getUpdateDate',{})
                        .then($A.getCallback(function(res){
                            console.log(res);
                            let updateDate = $A.localizationService.formatDate(res,'yyyy-MM-dd HH:mm:ss');
                            console.log(updateDate);
                            component.set('v.getUpdateDate', updateDate);
                        }));
                    }
                }))
            }))
        })).catch($A.getCallback(function(error){
            console.log(error);
        }))
        // var action = component.get('c.getData');
        // action.setCallback(this,function(res){
        //     if(res.getState() == 'SUCCESS'){
        //         component.set('v.smartBill_InfoList',res.getReturnValue());                
        //     }
        // })
        // $A.enqueueAction(action);
    },

    doAPISearch : function(component, event, helper) {
        console.log('doAPISearch start');
        console.log('call Method');     
        helper.spinnerToggle(component);
        let startDate = component.find('startDateForAPI').get('v.value');
        console.log(startDate);
        let endDate = component.find('endDateForAPI').get('v.value');
        console.log(endDate);
        let searchType = component.get('v.searchType');        
        var params = {startDate:startDate,endDate:endDate, searchType:searchType};
        if(startDate != undefined && endDate != undefined && startDate <= endDate){
            helper.fetchData(component, 'CallSmartBill',params)
            .then($A.getCallback(function(res){            
                console.log('res:::',res);
                console.log('ResultDataSet:::',res.ResultDataSet);
                let dataType = res.ReprotTypeCode;                
                let getLength = 0;
                // if(dataType == 'AR'){
                //     getLength = res.ResultDataSet.AR.length;
                // }else if(dataType == 'AP'){
                //     getLength = res.ResultDataSet.AP.length;
                // }else{
                //     getLength = res.ResultDataSet.BRK.length;
                // }
                // if(getLength <= 0){
                //     const toastEvent = $A.get("e.force:showToast");
                //         toastEvent.setParams({
                //         "title": "데이터 없음",
                //         "message": "가져올 수 있는 데이터가 없습니다.",
                //         "type": "info"
                //         });
                //         toastEvent.fire();
                //     return;
                // }else 
                if(res.ResultMessage == 'OK'){
                    const toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": "성공",
                        "message": "데이터를 가져오는데 성공하였습니다..",
                        "type": "SUCCESS"
                    });
                    toastEvent.fire();     
                    helper.spinnerToggle(component);              
                }else if(res.ResultMessage == '기간은 최대 1달만 가능합니다'){
                    const toastEvent = $A.get("e.force:showToast");
                        toastEvent.setParams({
                        "title": "기간 설정 오류",
                        "message": res.ResultMessage,
                        "type": "info"
                        });
                        toastEvent.fire();
                        helper.spinnerToggle(component);
                    return;
                }else{
                    const toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                    "title": "실패",
                    "message": res.ResultMessage,
                    "type": "Error"
                    });
                    toastEvent.fire();
                    helper.spinnerToggle(component);
                return;
                }
                component.set('v.isOpenPopUp',false);
                helper.doInit(component, event, helper);
                
            })).catch($A.getCallback(function(error){
                console.log(error);
                const toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": "실패",
                    "message": "데이터를 가져오는데 실패하였습니다..",
                    "type": "error"
                });
                toastEvent.fire();
                helper.spinnerToggle(component);
                return;
            }))
        }else{
            const toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
                "title": "The date is empty or invalid date...",
                "message": "Please Check the date.",
                "type": "warning"
            });
            toastEvent.fire();
            return;
        }
    },

    doOpenPopUp : function(component, event, helper){        
        component.set('v.isOpenPopUp',true);
        console.log(component.get('v.isOpenPopUp'));
        let today = new Date();        
        let month = today.getMonth() + 1;
        let year = today.getFullYear();
        let firstDayOfMonth = new Date(year, month - 1, 1);
        let startDate = $A.localizationService.formatDate(firstDayOfMonth,'yyyy-MM-dd');
        console.log(startDate);
        let lastDayOfMonth = new Date(year, month, 0);
        let endDate = $A.localizationService.formatDate(lastDayOfMonth,'yyyy-MM-dd');
        console.log(endDate);
        component.set('v.startDateForAPI',startDate);
        component.set('v.endDateForAPI',endDate);
        
        
    },

    doSearch : function(component, event, helper){
        let startDate = component.find('startDate').get('v.value');
        console.log('startDate:::' , startDate);
        let endDate = component.find('endDate').get('v.value');
        console.log('endDate:::' , endDate);
        let searchBilling = component.find('searchBilling').get('v.value');
        console.log('searchBilling:::' , searchBilling);
        let searchBillingDetail = component.find('searchBillingDetail').get('v.value');
        console.log('searchBillingDetail:::' , searchBillingDetail);
        let supComRegNo = component.find('supComRegNo').get('v.value');
        console.log('supComRegNo:::' , supComRegNo);
        let supComName = component.find('supComName').get('v.value');
        console.log('supComName:::' , supComName);
        let byrComRegNo = component.find('byrComRegNo').get('v.value');
        console.log('byrComRegNo:::' , byrComRegNo);
        let byrComName = component.find('byrComName').get('v.value');
        console.log('byrComName:::' , byrComName);
        let searchType = component.get('v.searchType');
        console.log('searchType:::' , searchType);
        let trusteeName = component.find('trusteeName').get('v.value');
        console.log('trusteeName:::' , trusteeName);
        let docStatus = component.get('v.docStatus');
        console.log('trusteeName:::' , trusteeName);
        let purposeCode = component.get('v.purposeCode');
        console.log('purposeCode:::' , purposeCode);
        let action = component.get('c.getSearchData');
        action.setParams({
            startDate:startDate,
            endDate:endDate,
            searchBilling:searchBilling,
            searchBillingDetail:searchBillingDetail,
            supComRegNo:supComRegNo,
            supComName:supComName,            
            byrComRegNo:byrComRegNo,
            byrComName:byrComName,            
            searchType:searchType,
            trusteeName:trusteeName,
            docStatus:docStatus,
            isOrderBy:'',
            purposeCode:purposeCode
        });
        action.setCallback(this,function(res){
            console.log(res);
            console.log(res.getState());
            if(res.getState() == 'SUCCESS'){
                console.log(res.getReturnValue());
                component.set('v.smartBill_InfoList',res.getReturnValue());
            }else{
                console.log(res.getError());
            }
        })
        $A.enqueueAction(action);       

    },

    handleClose : function(component, event, helper){
        component.set('v.isOpenPopUp',false);
    },
    
    handleClick : function(component, event, helper){
        var istoggle = component.get("v.doOpenSearchBox");
        var toggle = component.find('toggle');
        var searchThead = component.find('searchThead');
        if(istoggle){
	        $A.util.addClass(searchThead, 'change');
            $A.util.toggleClass(toggle,'tog');
            component.set('v.doOpenSearchBox', false);
        }else{
	        $A.util.removeClass(searchThead, 'change');
            $A.util.toggleClass(toggle,'tog');
            component.set('v.doOpenSearchBox', true);
        }
    },

    doSorting : function(component, event, helper){        
        let sortList = component.get('v.sortList');
        sortList.push(                          
            {'label':'구분','value':'IS_ARAP__c'},
            {'label':'작성일자','value':'DTI_WDAY__c'},
            {'label':'발행일자','value':'PUBLISH_WDAY__c'},
            {'label':'승인일자','value':'APPROVAL_WDAY__c'},
            {'label':'Billing No','value':'Billing_Detail__r.Billing__r.Name'},
            {'label':'BillingDetail No','value':'Billing_Detail__r.Name'},
            {'label':'공급자 사업자번호','value':'SUP_COM_REGNO__c'},
            {'label':'공급자 회사명','value':'SUP_COM_NAME__c'},
            {'label':'공급자 종사업장 식별코드','value':'SUP_BIZ_PLACE_CODE__c'},
            {'label':'공급자 담당자','value':'SUP_REP_NAME__c'},
            {'label':'공급받는자 사업자번호','value':'BYR_COM_REGNO__c'},
            {'label':'공급받는자 회사명','value':'BYR_COM_NAME__c'},
            {'label':'공급받는자 종사업장 식별코드','value':'BYR_BIZ_PLACE_CODE__c'},
            {'label':'공급받는자 담당자','value':'BYR_REP_NAME__c'},
            {'label':'공급받는자 담당자2','value':'BYR_REP_NAME2__c'},
            {'label':'수탁자 사업자번호','value':'BRK_COM_REGNO__c'},
            {'label':'수탁자 회사명','value':'BRK_COM_NAME__c'},
            {'label':'수탁자 종사업장 식별코드','value':'BRK_BIZ_PLACE_CODE__c'},
            {'label':'수탁자 담당자','value':'BRK_REP_NAME__c'},
            {'label':'세액종류','value':'TAX_TYPE__c'},
            {'label':'공급가액','value':'SUP_AMT__c'},
            {'label':'총 금액','value':'TOT_AMT__c'},
            {'label':'세액 합계','value':'TAX_AMT__c'},
            {'label':'영수/청구','value':'PURPOSE_CODE__c'},
            {'label':'문서상태','value':'DOC_STATUS__c'},
            {'label':'비고1','value':'DESCRIPTION1__c'},
            {'label':'비고2','value':'DESCRIPTION2__c'},
            {'label':'비고3','value':'DESCRIPTION3__c'},
            {'label':'일련번호','value':'SERIAL_NO__c'},
            {'label':'세금계산서 정/역 구분','value':'DIRECTION__c'},
            {'label':'세금계산서 참조번호','value':'ETC_PCS_NO__c'},
            {'label':'세금계산서 승인번호','value':'ISSUE_ID__c'},
            {'label':'수정사유','value':'AMEND_REASON__c'},
            {'label':'세금계산서 국세청 전송상태','value':'NTS_SEND_STATUS__c'},
            {'label':'세금계산서 국세청 처리결과','value':'NTS_PROCESS_STATUS__c'}
        );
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
        helper.doSearch(component);
    }, 
})