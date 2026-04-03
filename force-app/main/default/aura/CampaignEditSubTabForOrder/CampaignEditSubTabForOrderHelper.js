/**
 * @description       :
 * @author            : geonsang.park@sobetec.com
 * @group             :
 * @last modified on  : 12-22-2025
 * @last modified by  : JangJunHee
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   02-21-2024   geonsang.park@sobetec.com   Initial Version
**/
({
    initialize: function(component){
        component.set("v.isNext", false);
        component.set("v.selectedBuyer", "");
        component.set("v.selectedBuyers", []);
        component.set("v.comments", []);
        component.set('v.buttonDisabled', false);
        component.set('v.isEditUnable', false);
        // component.set("v.planDetailList", []);
    },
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
    getMediaPlanListForOrder: function(component){
        let that = this;
        let isOrderBy = '';
        if(component.get('v.isOrderBy') != undefined && component.get('v.isOrderBy') != null && component.get('v.isOrderBy') != ''){
            isOrderBy = component.get('v.isOrderBy');
        }
        const params = {"campaignId": component.get("v.campaignId"), 'isOrderBy':isOrderBy};

        that.fetchData(component, 'getRowsPerPageFromKey', {key : component.get('v.target')})
        .then($A.getCallback(function(response) {
            component.set('v.pageRows', response);
            component.set('v.pageRowsOK', response);
            return that.fetchData(component, 'getMediaPlanForOrderSort', params)
        }))
        .then($A.getCallback(function(response) {
            if (!$A.util.isEmpty(response)) {
                let campaignObj = response;
                component.set("v.campaignObj", campaignObj);
                if (!$A.util.isEmpty(campaignObj.MediaPlans__r)) {
                    component.set("v.mediaPlanList", campaignObj.MediaPlans__r);
                    component.set('v.buttonDisabled', false);
                    component.set('v.isEditUnable', false);
                }
                that.spinnerToggle(component);
                component.set('v.allPlanTaxType', campaignObj.Client__r.TaxType__c);
                component.set('v.buttonDisabled', false);
                component.set('v.isEditUnable', false);
                component.set("v.isNext", false);
                if(campaignObj.Disposed__c){
                    component.set('v.isEditUnable', true);
                }
            }
        }));
    },
    spinnerToggle: function (component) {
        let spinner = component.find("mySpinner");
        $A.util.toggleClass(spinner, "slds-hide");
    },
    spinnerToggleModal: function (component) {
        let spinner = component.find("mySpinnerModal");
        $A.util.toggleClass(spinner, "slds-hide");
    },
    showActionErrorMessage: function (res) {
        let message = "error.";
        console.log(res.getError());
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
        if (type == "error") {
            title = "Error!";
        }
        if (type == 'warning'){
            title = 'warning!';
        }
        let toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": title,
            "message": message,
            "type": type
        });
        toastEvent.fire();
    },
    dateMonthRange: function (startDate, endDate) {
        const start      = startDate.split('-');
        const end        = endDate.split('-');
        const startYear  = parseInt(start[0]);
        const endYear    = parseInt(end[0]);
        let dates      = [];

        for (let i = startYear; i <= endYear; i++) {
            let endMonth = i != endYear ? 11 : parseInt(end[1])-1;
            let startMon = i === startYear ? parseInt(start[1])-1 : 0;
            for(let j = startMon; j <= endMonth; j = j > 12 ? j % 12 || 11 : j+1) {
                let month = j+1;
                let displayMonth = month < 10 ? '0' + month : month;
                dates.push(displayMonth);
            }
        }
        return dates;
    },
    initializePlanDetailListForOrder: function (component){
        let newMediaPlanListForOrder = [];
        // split by month
        let mediaPlanListForOrder = component.get("v.mediaPlanListForOrder");
        for(let mediaPlanObj of mediaPlanListForOrder){
            // console.log('mediaPlanObj:::', mediaPlanObj);
            let newMediaPlanObj = {};
            const startDate = mediaPlanObj.StartDate__c;
            const endDate = mediaPlanObj.EndDate__c;
            const Description = mediaPlanObj.Description__c;
            const grossCost = this.nullToZero(mediaPlanObj.GrossCost__c);
            const mediaCommRefundable = this.nullToZero(mediaPlanObj.Media_Comm_Refundable__c);
            const mediaNet = this.nullToZero(mediaPlanObj.MediaNet__c);
            const ACType = mediaPlanObj.ACType__c;
            const AC = this.nullToZero(mediaPlanObj.AC__c);
            const MC = this.nullToZero(mediaPlanObj.MC__c);
            const AgencyCommission = this.nullToZero(mediaPlanObj.AgencyCommission__c);
            const MediaCommission = this.nullToZero(mediaPlanObj.MediaCommission__c);
            let sumPlanCost = 0;
            let sumRefundable = 0;
            let sumACs = 0;
            let sumMCs = 0;
            let sumOfPlanCosts = 0;

            let detailList = [];
            let betweenMonths = this.dateMonthRange(startDate, endDate);
            const startDateArr = startDate.split('-');
            const endDateArr = endDate.split('-');
            const diffInDays = this.getDaysBetweenTwoDates(startDate, endDate);
            const oneDayAmount = Math.round(grossCost / diffInDays); // gross cost 일할계산(반올림)
            const oneDayRefundalbe = Math.round(mediaCommRefundable / diffInDays); // mediaCommRefundable 일할계산(반올림)
            const oneDayACAmount = Math.round(AgencyCommission / diffInDays); // agency commission 일할계산(반올림)
            const oneDayMCAmount = Math.round(MediaCommission / diffInDays); // media commission 일할계산(반올림)

            newMediaPlanObj = JSON.parse(JSON.stringify(mediaPlanObj)); // copy mediaplan obj
            let startChk = false;
            for (let step = 0; step < betweenMonths.length; step++) {
                let mediaPlanDetail = {};
                mediaPlanDetail.BookingMonth__c = betweenMonths[step];
                mediaPlanDetail.BillingMonth__c = betweenMonths[step];
                mediaPlanDetail.Start_Date__c = startDate;
                mediaPlanDetail.End_Date__c = endDate;
                mediaPlanDetail.Description__c = Description;
                mediaPlanDetail.MediaPlan__c = mediaPlanObj.Id;
                // 2024-01-26
                mediaPlanDetail.Media__c = mediaPlanObj.Media__c;
                mediaPlanDetail.Vendor__c = mediaPlanObj.Vendor__c;
                mediaPlanDetail.MediaVendorMapping__c = mediaPlanObj.MediaVendorMapping__c;

                mediaPlanDetail.Media_Type__c = mediaPlanObj.MediaType__c;
                mediaPlanDetail.Campaign__c = mediaPlanObj.Campaign__c;

                let bookingYear = startDateArr[0];
                let billingYear = startDateArr[0];

                if(parseInt(betweenMonths[step]) == parseInt(startDateArr[1]) && startChk == false){
                    startChk = true;
                }else if(parseInt(betweenMonths[step]) == parseInt(startDateArr[1]) && startChk == true){
                    bookingYear = parseInt(startDateArr[0]) + 1;
                    billingYear = parseInt(startDateArr[0]) + 1;
                }
                
                if (parseInt(betweenMonths[step]) < parseInt(startDateArr[1])) {
                    bookingYear = parseInt(startDateArr[0]) + 1;
                    billingYear = parseInt(startDateArr[0]) + 1;
                }
                mediaPlanDetail.BookingYear__c = bookingYear;
                mediaPlanDetail.BillingYear__c = billingYear;
                
                // 2024-01-05 default booking & billing year
                // mediaPlanDetail.BookingYear__c = startDateArr[0];
                // mediaPlanDetail.BillingYear__c = startDateArr[0];

                // 일할 계산
                let tempPlanCost = 0;
                let tempRefundable = 0;
                let tempACAmount = 0;
                let tempMCAmount = 0;
                if (betweenMonths[step] == startDateArr[1]){ // Start Month
                    const daysInMonth = this.getDaysInMonth(startDateArr[0], startDateArr[1]);
                    const days = daysInMonth - parseInt(startDateArr[2]) + 1;
                    tempPlanCost = Math.round(days * oneDayAmount);
                    tempRefundable = Math.round(days * oneDayRefundalbe);
                    // if (AC == 0 && AgencyCommission > 0){
                        tempACAmount = Math.round(days * oneDayACAmount);
                        tempMCAmount = Math.round(days * oneDayMCAmount);
                    // }
                }
                else if (betweenMonths[step] == endDateArr[1]){ // End Month
                    const days = parseInt(endDateArr[2]);
                    tempPlanCost = Math.round(days * oneDayAmount);
                    tempRefundable = Math.round(days * oneDayRefundalbe);
                    // if (AC == 0 && AgencyCommission > 0){
                        tempACAmount = Math.round(days * oneDayACAmount);
                        tempMCAmount = Math.round(days * oneDayMCAmount);
                    // }
                }else{
                    const daysInMonth = this.getDaysInMonth(startDateArr[0], parseInt(betweenMonths[step]));
                    tempPlanCost = Math.round(daysInMonth * oneDayAmount);
                    tempRefundable = Math.round(daysInMonth * oneDayRefundalbe);
                    // if (AC == 0 && AgencyCommission > 0){
                        tempACAmount = Math.round(daysInMonth * oneDayACAmount);
                        tempMCAmount = Math.round(daysInMonth * oneDayMCAmount);
                    // }
                }

                mediaPlanDetail.PlanCost__c = step == betweenMonths.length-1? (grossCost-sumPlanCost) : tempPlanCost;
                mediaPlanDetail.Media_Comm_Refundable__c = step == betweenMonths.length-1? (mediaCommRefundable-sumRefundable) : tempRefundable;
                // console.log('TEST PlanCost ========== ',mediaPlanDetail.PlanCost__c);
                // console.log('TEST Media Comm Refundable ========== ',mediaPlanDetail.Media_Comm_Refundable__c);
                
                mediaPlanDetail.Prorated_Cost__c = mediaPlanDetail.PlanCost__c;
                sumPlanCost += tempPlanCost;
                sumRefundable += tempRefundable;
                mediaPlanDetail.ActualCost__c = mediaPlanDetail.PlanCost__c;
                // console.log('tempACAmount ::: ' , tempACAmount);
                
                mediaPlanDetail.AgencyCommission__c = tempACAmount;
                mediaPlanDetail.Prorated_AC_Cost__c = mediaPlanDetail.AgencyCommission__c;
                mediaPlanDetail.MediaCommission__c = tempMCAmount;
                // Math.round(mediaPlanDetail.ActualCost__c * MC / 100);
                mediaPlanDetail.ActualCostNet__c = Math.round(mediaPlanDetail.ActualCost__c) - tempMCAmount;
                // - Math.round(mediaPlanDetail.MediaCommission__c);

                // Last Month
                if (betweenMonths[step] == endDateArr[1]){ // End Month
                    mediaPlanDetail.AgencyCommission__c = AgencyCommission - sumACs;
                    mediaPlanDetail.MediaCommission__c = MediaCommission - sumMCs;
                }else{
                    //sumACs += mediaPlanDetail.AgencyCommission__c;
                    sumMCs += mediaPlanDetail.MediaCommission__c;
                }

                detailList.push(mediaPlanDetail);
                sumACs += mediaPlanDetail.AgencyCommission__c;
                sumOfPlanCosts += mediaPlanDetail.PlanCost__c;
                newMediaPlanObj.sumOfPlanCosts = sumOfPlanCosts;
                newMediaPlanObj.planDetailList = detailList;
                newMediaPlanObj.sumACs = sumACs;
            }
            newMediaPlanListForOrder.push(newMediaPlanObj);
        }
        console.log('newMediaPlanListForOrder : ' + newMediaPlanListForOrder);
        console.log('flag1');
        
        component.set('v.mediaPlanListForOrder', newMediaPlanListForOrder);       
        // console.log('newMediaPlanListForOrder ::: ' , newMediaPlanListForOrder);
        // console.log('newMediaPlanListForOrder ::: ' , JSON.stringify(newMediaPlanListForOrder,null,2));
         
        // With Campaign Info
        const campaignObj = component.get('v.campaignObj');
        const betweenMonths = this.dateMonthRange(campaignObj.StartDate__c, campaignObj.EndDate__c);
        component.set("v.bookingMonthList", betweenMonths);
        const startDateArr = campaignObj.StartDate__c.split('-');
        // 2024-01-04
        component.set("v.yearList", [parseInt(startDateArr[0]-1), parseInt(startDateArr[0]), parseInt(startDateArr[0])+1, parseInt(startDateArr[0])+2]);
        // component.set("v.yearList", [parseInt(startDateArr[0]), parseInt(startDateArr[0])+1]);
    },
    getDaysInMonth : function (year, month) {
        return new Date(parseInt(year), parseInt(month), 0).getDate();
    },
    getDaysBetweenTwoDates : function (startDate, endDate) {
        const startDateArr = startDate.split('-');
        const endDateArr = endDate.split('-');
        const oneDay = 1000 * 60 * 60 * 24;

        // mm/dd/yyyy
        let date1 = new Date(startDateArr[1]+'/'+startDateArr[2]+'/'+startDateArr[0]);
        let date2 = new Date(endDateArr[1]+'/'+endDateArr[2]+'/'+endDateArr[0]);

        // To calculate the time difference of two dates
        const diffInTime = date2.getTime() - date1.getTime();

        // Calculating the no. of days between two dates
        let diffInDays = Math.abs(diffInTime / oneDay) + 1;
        diffInDays = Math.floor(diffInDays);
        // console.log('diffInDays :::',diffInDays);

        return diffInDays;
    },
    newMediaPlanDetail: function(component){
        let that = this;
        component.set('v.buttonDisabled', true);
        // that.spinnerToggleModal(component);
        let modalSpinner = component.find("orderRequestSpinner");
        $A.util.removeClass(modalSpinner, 'slds-hide');

        const selectedBuyers = component.get('v.selectedBuyers');
        var selectedBuyerIds =[];
        for (let i = 0; i < selectedBuyers.length; i++) {
            selectedBuyerIds.push(selectedBuyers[i].value);
        }
        const wrapperList = that.createPlanDetailWrapperList(component);
        let comments = component.get('v.comments');
        if (!comments || comments.length == 0) {
            comments = '';
        }
        // console.log('strMediaPlanList : ' + wrapperList);
        const params = {
            "campaignId": component.get("v.campaignId"),
            "strMediaPlanList": JSON.stringify(wrapperList),
            "ownerIds": selectedBuyerIds,
            "commentDetail" : comments};
        this.fetchData(component, 'newMediaPlanDetail', params)
        .then($A.getCallback(function(response) {
            console.log('response ::: ' + JSON.stringify(response,null,2));
            
            that.fetchData(component, 'newMediaPlanDetail2' , {campaignId : component.get('v.campaignId'), newMediaPlanDetailList : response})
            .then($A.getCallback(function(response){
                console.log('result ::: ' + JSON.stringify(response,null,2));
                that.fetchData(component, 'createOrder',{
                    campaignId : component.get('v.campaignId'), planDetailList : response, ownerIds : selectedBuyerIds, comments : comments
                }).then($A.getCallback(function(response){
                    console.log('response ::: ' + JSON.stringify(response,null,2));
                    if (!$A.util.isEmpty(response)) {
                        let campaignObj = response;
                        if (!$A.util.isEmpty(campaignObj.MediaPlans__r)) {
                            component.set("v.mediaPlanList", campaignObj.MediaPlans__r);
                        } else {
                            component.set("v.mediaPlanList", []);
                        }
                        
                        that.showMessage("The Order has been created successfully.", "success");
                        // 미승인 마스터가 있는 경우
                        if ($A.util.isEmpty(campaignObj.Id)) {
                            that.showMessage("This order contains unauthorized master data.", "warning");
                        }
                        that.initialize(component);
                        component.set("v.isOpenPopUp", false);
                        var evt = component.getEvent("orderCreated");
                        evt.fire();

                        component.set("v.mediaPlanListForOrder", []);
                        that.getMediaPlanListForOrder(component, that);
                        $A.util.addClass(modalSpinner, 'slds-hide');
                    }
                })).catch(function(error){
                    console.log('error ::; ' + error);                    
                })
                
            })).catch(function(error){
                console.log('error :: ' + error);                
            })
            
            // if (!$A.util.isEmpty(response)) {
            //     let campaignObj = response;
            //     if (!$A.util.isEmpty(campaignObj.MediaPlans__r)) {
            //         component.set("v.mediaPlanList", campaignObj.MediaPlans__r);
            //     } else {
            //         component.set("v.mediaPlanList", []);
            //     }

            //     that.showMessage("The Order has been created successfully.", "success");
            //     // 미승인 마스터가 있는 경우
            //     if ($A.util.isEmpty(campaignObj.Id)) {
            //         that.showMessage("This order contains unauthorized master data.", "warning");
            //     }
            //     that.initialize(component);
            //     component.set("v.isOpenPopUp", false);

            //     component.set("v.mediaPlanListForOrder", []);
            //     that.getMediaPlanListForOrder(component, that);
            //     $A.util.addClass(modalSpinner, 'slds-hide');
            // }
        })).catch(function(error){
            component.set('v.buttonDisabled', false);
            component.set('v.isEditUnable', false);
            $A.util.addClass(modalSpinner, 'slds-hide');
            that.spinnerToggle(component);
            console.log('error ::: ' + JSON.stringify(error,null,2));
            
            // that.showActionErrorMessage(error);
            $A.log("callback error", error);
        })
    },
    createPlanDetailWrapperList: function(component){
        let wrapperList = [];
        const mediaPlanListForOrder = component.get('v.mediaPlanListForOrder');
        
        for(let planObj of mediaPlanListForOrder){
            let newPlan = {
                'Id': planObj.Id,
                'Name': planObj.Name,
                'StartDate': planObj.StartDate__c,
                'EndDate': planObj.EndDate__c,
                'Vendor': planObj.Vendor__c,
                'TaxBillingType': planObj.TaxBillingType__c == null ? 'Consignment' : planObj.TaxBillingType__c,
                'ACType': planObj.ACType__c,
                'AC' : planObj.AC__c,
                'MC' : planObj.MC__c,
                'AgencyCommission' : planObj.AgencyCommission__c,
                'MediaCommission' : planObj.MediaCommission__c,
                'IsMerged' : planObj.IsMerged__c
            }
            let sumOfACs = 0;
            let sumOfMCs = 0;
            let planDetailList = [];
            for(let detailObj of planObj.planDetailList){
                // check AC / MC
                // 2025.12.22 수정 : 기존 음수 고려가 되어 있지 않아 음수 고려하게끔 로직 수정
                if ((planObj.AgencyCommission__c < (sumOfACs + detailObj.AgencyCommission__c)) && planObj.AgencyCommission__c >= 0
                    || (planObj.AgencyCommission__c > (sumOfACs + detailObj.AgencyCommission__c)) && planObj.AgencyCommission__c < 0
                ){
                    detailObj.AgencyCommission__c = planObj.AgencyCommission__c - sumOfACs;
                }
                
                if ((planObj.MediaCommission__c < (sumOfMCs + detailObj.MCAmount)) && planObj.MediaCommission__c >= 0 
                    || (planObj.MediaCommission__c > (sumOfMCs + detailObj.MCAmount)) && planObj.MediaCommission__c < 0
                ){
                    detailObj.MediaCommission__c = planObj.MediaCommission__c - sumOfMCs;
                }    
                let newDetail = {
                    'ActualCost': detailObj.ActualCost__c,
                    'BillingMonth': detailObj.BillingMonth__c,
                    'BillingYear': detailObj.BillingYear__c,
                    'BookingMonth': detailObj.BookingMonth__c,
                    'BookingYear': detailObj.BookingYear__c,
                    'StartDate': detailObj.Start_Date__c,
                    'EndDate': detailObj.End_Date__c,
                    'MediaPlan': detailObj.MediaPlan__c,
                    'PlanCost': detailObj.PlanCost__c,
                    'MediaCommRefundable': detailObj.Media_Comm_Refundable__c,
                    'ProratedCost': detailObj.Prorated_Cost__c,
                    'Description': detailObj.Description__c,
                    'Vendor': detailObj.Vendor__c,
                    'MediaType' : detailObj.Media_Type__c,
                    'Campaign' : detailObj.Campaign__c,
                    'MCAmount' : detailObj.MediaCommission__c,
                    'ACAmount' : detailObj.AgencyCommission__c,
                    'ProratedACCost': detailObj.Prorated_AC_Cost__c,
                    'ActualCostNet' : detailObj.ActualCostNet__c,
                    'Media' : detailObj.Media__c,
                    'MediaVendorMapping' : detailObj.MediaVendorMapping__c
                }

                sumOfACs += detailObj.AgencyCommission__c;
                sumOfMCs += detailObj.MediaCommission__c;

                planDetailList.push(newDetail);
            }
            newPlan.planDetailList = planDetailList;
            wrapperList.push(newPlan);
        }
        return wrapperList;
    },
    reviseMediaPlan: function(component, mediaPlanObj){
        const that = this;
        const params = {"mediaPlanId": mediaPlanObj.Id};
        that.fetchData(component, "reviseOnlyMediaPlan", params)
        .then($A.getCallback(function(response) {
            if (!$A.util.isEmpty(response)) {
                // that.spinnerToggle(component);
                // TODO : get new media plan & plan detail
                that.getMediaPlanListForOrder(component);
                $A.get('e.force:refreshView').fire();
            }
        }))
    },
    nullToZero : function(changeObj) {
        if (changeObj == null || changeObj == undefined || changeObj == "") {
            changeObj = 0;
        }
        return changeObj;
    },
    returnNetCost: function(mediaPlanObj, mediaPlanDetail){
        const ACType = mediaPlanObj.ACType__c;
        const AgencyCommission = this.nullToZero(mediaPlanObj.AgencyCommission__c);
        const AC = this.nullToZero(mediaPlanObj.AC__c);
        const MC = this.nullToZero(mediaPlanObj.MC__c);
        mediaPlanDetail.ActualCostNet__c = Math.round(mediaPlanDetail.PlanCost__c * (1-(MC / 100)));
        mediaPlanDetail.MCAmount = Math.round(mediaPlanDetail.PlanCost__c * MC / 100);
        // if(AC == 0 && AgencyCommission > 0){
        //     if (ACType == 'On Net') {
        //         mediaPlanDetail.AgencyCommission__c = Math.round(mediaPlanDetail.ActualCostNet__c * (AC / 100));
        //     } else {
        //         mediaPlanDetail.AgencyCommission__c = Math.round(mediaPlanDetail.ActualCostNet__c * (AC / 100));
        //     }
        // }        
        return mediaPlanDetail;
    },
    checkPlanDetailLength: function(component){
        let mediaPlanListForOrder = component.get("v.mediaPlanListForOrder");
        let count = 0;
        for(let plan of mediaPlanListForOrder){
            count += plan.planDetailList.length
        }
        console.log('plan detail length : ' + count);
        return count;
    }
})