/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 2024-08-09
 * @last modified by  : chungwoo.lee@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   04-23-2024   geonsang.park@sobetec.com   Initial Version
**/
({
    init: function (component, event, helper) {
        helper.setDefaultDate(component);
        helper.getAgencyList(component);
        helper.getMediatypeList(component);
        helper.handleSearch(component);
    },
    doSearch: function (component, event, helper) {
        helper.handleSearch(component);
    },
    scrollBottom: function (component, event, helper) {
        var scrollLeftValue = event.target.scrollLeft;
        for (var tabName of event.target.parentElement.children) {
            if (tabName.localName == "thead") {
                $(tabName).scrollLeft(scrollLeftValue);
            }
        }
    },
    radioClick: function (component, event, helper) {
        component.set("v.seaConAgencyType", event.target.value);
        component.set("v.seaConAgencyCode", event.target.title);
        component.find('ClientLookup').clearData();
    },
    onAllCheck: function (component, event, helper) {
        var allCheckObj = component.find("AllCheck").get("v.value");
        var billingDetailList = component.get("v.billingData");
        if ($A.util.isEmpty(billingDetailList)) {
            return;
        }
        var seaDisplayType = component.get("v.seaDisplayType");
        var start = component.get("v.start");
        var end = component.get("v.end");

        for (; start < end; start++) {
            if ((billingDetailList[start].ObjectName__c == "BillingDetail" || seaDisplayType == "ReGenerate") && !billingDetailList[start].linkCheckDisable) {
                billingDetailList[start].LineCheck__c = allCheckObj;
            }
        }

        component.set("v.billingData", billingDetailList);
    },
    onLineCheck: function (component, event, helper) {
        var allCheckObj = true;
        var billingDetailList = component.get("v.billingData");
        if ($A.util.isEmpty(billingDetailList)) {
            return;
        }
        var start = component.get("v.start");
        var end = component.get("v.end");

        for (; start < end; start++) {
            if (!billingDetailList[start].LineCheck__c) {
                allCheckObj = false;
                break;
            }
        }
        component.find("AllCheck").set("v.value", allCheckObj);
    },
    createMDF: function (component, event, helper) {
        var billingDetailList = component.get("v.billingData");
        var strId = "";
        var index = 0;

        for (var billingDetailObj of billingDetailList) {
            if (billingDetailObj.LineCheck__c) {
                index++;
                strId += billingDetailObj.Id + "_";
            }
        }

        if (index > 100) {
            // 24.08.09 수정
            // helper.showMessage("Selected items was More than 100.", "error");
            helper.showMessage("Selected items was More than 100.", "warning");
            return;
        }
        if (index == 0) {
            // 24.08.09 수정
            // helper.showMessage("Please select at least one Billing Detail.", "error");
            helper.showMessage("Please select at least one Billing Detail.", "warning");
            return;
        }

        helper.spinnerToggle(component);

        window.open('/apex/MdfFilePage?idsStr=' + strId + '&seaDisplayType=' + component.get("v.seaDisplayType") + '&agencyId=' + component.get('v.seaConAgencyType') + '&agencyCode=' + component.get('v.seaConAgencyCode'));
        var newBillingDetailList = [];
        for (var billingDetailObj of billingDetailList) {
            if (billingDetailObj.LineCheck__c) {
                newBillingDetailList.push(helper.sendingTosent(billingDetailObj));

            } else {
                newBillingDetailList.push(billingDetailObj);
            }
        }
        component.set("v.billingData", newBillingDetailList);

        setTimeout($A.getCallback(function () {
            helper.handleSearch(component);
            helper.spinnerToggle(component);
        }), 1000);


        // 2023-11-13 주석
        // var action = component.get("c.generateCheck");
        // action.setParams({
        //     "strId" : strId
        // });
        // action.setCallback(this, function(res){
        //     var state = res.getState();

        //     if (state = "SUCCESS") {
        //         var errMsg = res.getReturnValue();
        //         if ($A.util.isEmpty(errMsg)) {
        //             // 2023-10-19
        //             window.open('/apex/MdfFilePage?idsStr=' + strId + '&seaDisplayType=' + component.get("v.seaDisplayType") + '&agencyId=' + component.get('v.seaConAgencyType'));
        //             var newBillingDetailList = [];
        //             for (var billingDetailObj of billingDetailList) {
        //                 if (billingDetailObj.LineCheck__c) {
        //                     newBillingDetailList.push(helper.sendingTosent(billingDetailObj));

        //                 } else {
        //                     newBillingDetailList.push(billingDetailObj);
        //                 }
        //             }
        //             component.set("v.billingData", newBillingDetailList);
        //         } else {
        //             helper.showMessage(errMsg, "error");
        //         }
        //     } else if (state === "ERROR") {
        //         $A.log("callback error", res.getError());
        //     }

        //     setTimeout($A.getCallback(function() {
        //         helper.handleSearch(component);
        //         helper.spinnerToggle(component);
        //     }), 1000);
        // });
        // $A.enqueueAction(action);
    },
    handleDataClear: function (component, event, helper) {
        helper.dataClear(component, event, helper);
    },
    handleClientLookupClear: function (component, event, helper) {
        component.find('ProductLookup').clearData();
    },
    onChangeMediaType: function (component, event, helper) {
        component.set("v.mediaType", event.getSource().get('v.value'));
    },
    changeStart: function (component, event, helper) {
        let allCheck = component.find('AllCheck');
        if (!allCheck) {
            return;
        }
        allCheck.set('v.value', false);

        let billingData = component.get("v.billingData");
        if ($A.util.isEmpty(billingData)) {
            return;
        }

        for (let data of billingData) {
            data.LineCheck__c = false;
        }
        component.set("v.billingData", billingData);
    },
    handleClick : function(component, event, helper){
        var istoggle = component.get("v.doOpenSearchBox");
        var toggle = component.find('toggle');
        var mdfThead = component.find('mdfThead');
        if(istoggle){
	        $A.util.addClass(mdfThead, 'change');
            $A.util.toggleClass(toggle,'tog');
            component.set('v.doOpenSearchBox', false);
        }else{
	        $A.util.removeClass(mdfThead, 'change');
            $A.util.toggleClass(toggle,'tog');
            component.set('v.doOpenSearchBox', true);
        }
    },
    doSorting : function(component, event, helper){        
        let sortList = component.get('v.sortList');
        sortList.push(
            {'label':'Billing No','value':'Billing__r.Name'},
            {'label':'Billing Detail Status','value':'Status__c'},
            {'label':'Billing Detail No','value':'Name'},
            {'label':'Client','value':'MediaPlan__r.Client__r.Name'},
            {'label':'Client Code','value':'MediaPlan__r.Client__r.Client_Code__c'},
            {'label':'Product','value':'MediaPlan__r.Campaign__r.Product__r.Name'},
            {'label':'Campaign Name','value':'MediaPlan__r.Campaign__r.Name'},
            {'label':'Vendor Code','value':'MediaPlanDetail__r.Vendor__r.Vendor_Code__c'},
            {'label':'Vendor Name','value':'MediaPlanDetail__r.Vendor__r.Name'},
            {'label':'Media','value':'MediaPlan__r.Media__r.Name'},
            {'label':'Media Plan Name','value':'MediaPlan__r.Name'},
            {'label':'Billing Type','value':'BillingType__c'},
            {'label':'Billing Month','value':'BillingMonth__c'},
            {'label':'Booking Month','value':'BookingMonth__c'},
            {'label':'Booking Start Date','value':'StartDate__c'},
            {'label':'Booking End Date','value':'EndDate__c'},
            {'label':'Actual Cost','value':'ActualCost__c'},
            {'label':'AC Amount','value':'AgencyCommissionForActual__c'},
            {'label':'MC Amount','value':'MediaCommissionForActual__c'},
            {'label':'Generate','value':'Generated__c'},
            {'label':'Generated','value':'MDFGeneratedDate__c'},
            {'label':'Tax Invoice','value':'FM_Billed__c'},
            {'label':'Media Plan Cancel','value':'Cancel__c'},
            {'label':'Billing Hold','value':'BillingHold__c'}                       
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
        helper.handleSearch(component);
    }, 
})