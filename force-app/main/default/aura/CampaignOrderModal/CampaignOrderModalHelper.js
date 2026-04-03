/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 08-12-2024
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   02-27-2024   geonsang.park@sobetec.com   Initial Version
**/
({
    doInit : function(component) {   
        component.set('v.btnClick','');
        component.set('v.message','');
        var today = new Date();
        var currentYear = today.getFullYear();
        var yearList = [];
        var monthList = [
          "01", "02", "03", "04", "05", "06",
          "07", "08", "09", "10", "11", "12"];
        
        for (var i = currentYear-1; i <= currentYear + 1; i++) {
            yearList.push(i.toString());
        }   
        var mplfo = component.get('v.mediaPlanListForOrder');
        component.set('v.mediaPlanListForOrderModal', mplfo);
        component.set("v.monthList", monthList);
        component.set("v.yearList", yearList);
        component.set('v.isOpenPopUp',true);
    },

    disableExcelInput: function(component) {
        component.set("v.disabled", true);
        component.set("v.isLoading", true);
    },
    
    enableExcelInput: function(component) {
        component.set("v.disabled", false);
        component.set("v.isLoading", false);
    },
    
    importTableAndThrowEvent: function(component, event, helper) {
        event.stopPropagation();
        event.preventDefault();
        try {
            const file = helper.validDateFile(component, event);
            let filename = file.name;
           
            if(!filename.includes('거래명세표')){
                const toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": "Upload Failed...",
                    "message": "need to upload a file with a name of 거래명세표.",
                    "type": "warning"
                });
                toastEvent.fire();
                return;
            }else{
                component.set("v.file", file);
                helper.readExcelFile(component, file, helper)
                .then($A.getCallback(excelFile => {                                            
                    // 2023-11-23
                    // helper.throwSuccessEvent(component, excelFile);
                }))
                .catch($A.getCallback(exceptionMessage => {
                    helper.throwExceptionEvent(component, exceptionMessage);
                }))
                .finally($A.getCallback(() => {
                    helper.enableExcelInput(component);
                }));
            }
        } catch (exceptionMessage) {
            console.log(exceptionMessage);
            helper.throwExceptionEvent(component, exceptionMessage);
            helper.enableExcelInput(component);
        }
    },
    
    validDateFile: function(component, event) {
        const files = event.getSource().get("v.files");
        var mplfo = component.get('v.mediaPlanListForOrder');
        if (!files || files.length === 0 || $A.util.isUndefinedOrNull(files[0])) {
            throw component.get("v.messageNoFileSpecified");
        }
        var vendorName = mplfo[0].Vendor__r.Name;
        var checkVendorName = '';
        if(vendorName =='한국방송광고진흥공사'){
            checkVendorName = 'KOBACO';
        }else{
            checkVendorName = 'SBS';
        }
        const file = files[0];
        let filename = file.name;
        if(filename.includes(checkVendorName)){
            const fileSizeThreshold = component.get("v.fileSizeThreshold");
            if (file.size > fileSizeThreshold) {
                component.set('v.cancelButtonDisabled', false);
                throw (component.get("v.messageFileSizeExceeded") + ': ' + fileSizeThreshold + ' bytes');
            }
            return file;
        }else{
            component.set('v.cancelButtonDisabled', false);
            throw ("동일한 Vendor의 거래명세표를 업로드 해야합니다.");
        }        
    },
    
    readExcelFile: function(component, file, helper) {
        return new Promise(function (resolve, reject) {
            const fileReader = new FileReader();
            fileReader.onload = event => {
                let filename = file.name;
                let binary = "";
                new Uint8Array(event.target.result).forEach(function (byte) {
                    binary += String.fromCharCode(byte);
                });
                try {                    
                    resolve({
                        "fileName": filename,
                        "xlsx": XLSX.read(binary, {type: 'binary', header: 1})
                    });
                    var workbook = XLSX.read(binary, { type: 'binary' }); 
                    var sheet_name_list = workbook.SheetNames;
                    var XL_row_object = XLSX.utils.sheet_to_json(workbook.Sheets[sheet_name_list[0]]);
                    var XL_row_objectHeader = XLSX.utils.sheet_to_json(workbook.Sheets[sheet_name_list[0]],{header:1});
                    component.set('v.excelRowHeader',XL_row_objectHeader[0]);
                    component.set('v.excelRowData',XL_row_object);
                    console.log(XL_row_object[0]['시작일']);
                    var startDate = XL_row_object[0]['시작일'];                                        
                    // var splitName = filename.substring(filename.indexOf('_')+1, filename.indexOf('_', filename.indexOf('_')+1));
                    var bookingYear = startDate.substring(0,2);                    
                    bookingYear = helper.convertTwoDigitYearToFourDigit(bookingYear);
                    var bookingMonth = startDate.substring(3,5);                    
                    component.set('v.bookingYear',bookingYear);
                    component.set('v.bookingMonth',bookingMonth);                       
                    component.set('v.firstFileName', filename);
                    if(filename.includes('KOBACO')){
                        if(filename.includes('거래명세표')){                             
                            helper.batchRecordsWithTVAndRadio(component,component.get("v.file"), XL_row_object);
                            helper.checkTheCost(component);
                            helper.checkTheCommission(component);
                        }
                    }
                    if(filename.includes('SBS')){                            
                        if(filename.includes('거래명세표')){                             
                            helper.batchRecordsWithTVAndRadio(component,component.get("v.file"), XL_row_object);
                            helper.checkTheCost(component);
                            helper.checkTheCommission(component);
                        }
                    }                        
                    component.set('v.isTbodyOpen',true);                    
                } catch (error) {
                    reject(error);
                }
            };
            
            fileReader.readAsArrayBuffer(file);
        });
    },

    batchRecordsWithTVAndRadio: function(component,blobData, XL_row_object) {
        var cdtakList = [];
        var filename = blobData.name;
        var mpdmData = component.get('v.mediaPlanListForOrderModal');
        var mdType = mpdmData[0].MediaType__c;
        var mcPercent = mpdmData[0].MC__c;
        if(filename.includes('KOBACO')){ 
            for (let i = 0; i < XL_row_object.length; i++) {     
                if(!XL_row_object[i]['매체'] && !XL_row_object[i]['청구지사']){
                    continue;
                }                
                cdtakList.push({                     
                    'media' : XL_row_object[i]['매체'],
                    'billingCost' : XL_row_object[i]['청구금액'],
                    'vendor' : XL_row_object[i]['청구지사'],
                });                                
            }
            var condition = 0;
            for(let i = 0; i<cdtakList.length; i++){
                if(cdtakList[i].vendor == '본사'){
                    condition++;
                }
            }
            if(condition == 0){
                cdtakList.unshift({
                    'media' : mdType,
                    'billingCost' : 0,
                    'vendor' : '본사',
                })
            }            
            var totalTVCost = 0;
            const groupByVendor = cdtakList.reduce((accumulator, current) => {
                const vendor = current.vendor;
                if (!accumulator[vendor]) {
                    accumulator[vendor] = {
                        'media': mdType,
                        'billingCost': current.billingCost, 
                        'vendor': vendor ,          
                    };
                    totalTVCost += current.billingCost;
                } else {
                    accumulator[vendor].billingCost += current.billingCost;
                    totalTVCost += current.billingCost;
                }
                return accumulator;
            }, {}); 
            var mpdmData = component.get('v.mediaPlanListForOrderModal');
            const resultArray = Object.values(groupByVendor);  
            
            component.set("v.content", resultArray);  
            var content = component.get('v.content');
            var totalMc = 0;
            var vendorList = [];
            var mc = 0;

            // 2023-11-22
            let allVendorList = component.get('v.allVendorList');
            for (let i = 0; i < content.length; i++) {                        
                mc = resultArray[i].billingCost * mcPercent / 100;                    
                content[i].mediaCommission = Math.round(mc);
                totalMc += mc;

                let test = allVendorList.filter(v => v.Name == '한국방송광고진흥공사')[0];        
                if (content[i].vendor == '부산지사') {                
                    test = allVendorList.filter(v => v.Name.includes('부산'))[0];
                }
                else if (content[i].vendor == '대구지사') {                        
                    test = allVendorList.filter(v => v.Name.includes('대구'))[0];
                }
                else if (content[i].vendor == '광주지사') {
                    test = allVendorList.filter(v => v.Name.includes('광주'))[0];
                }
                else if (content[i].vendor == '대전지사') {
                    test = allVendorList.filter(v => v.Name.includes('대전'))[0];
                }
                content[i].vendorId = test.Id;
                content[i].vendorName = test.Name;
                vendorList.push({'Id':content[i].vendorId,'Name':content[i].vendorName});                        
            }
            var clonedData = JSON.parse(JSON.stringify(mpdmData));
            clonedData[0]['totalCost'] = Math.round(totalTVCost);                
            clonedData[0]['vendorList'] = vendorList;
            clonedData[0]['excelMediaCommission'] = Math.round(totalMc);
            component.set('v.mediaPlanListForOrderModal', clonedData);
            component.set('v.totalMediaCommissions',totalMc);
            component.set("v.content", content);
        }
        else if(filename.includes('SBS')){
            // 2023-11-22
            let allVendorList = component.get('v.allVendorList');
            let sbsVendor = allVendorList.filter(v => v.Name.includes('에스비에스'))[0];
            for (let i = 0; i < XL_row_object.length; i++) {     
                if(XL_row_object[i]['매체'] == '' && XL_row_object[i]['광고주'] == ''){
                    continue;
                }
                cdtakList.push({
                    'client': XL_row_object[i]['광고주'],
                    'media' : XL_row_object[i]['매체'],
                    'billingCost' : XL_row_object[i]['청구금액'],
                });
            }
            var totalTVCost = 0;     
            cdtakList.forEach(current => {
                totalTVCost += current.billingCost;
            })
            var convertList = [];
            convertList.push({
                'media' : mdType,
                'billingCost' : totalTVCost
            });
            var mpdmData = component.get('v.mediaPlanListForOrderModal');                        
            const resultArray = Object.values(convertList);    
            console.log(resultArray);                    
            component.set("v.content", resultArray);  
            var content = component.get('v.content');
            var totalMc = 0;
            var vendorList = [];
            var mc = 0;
            for (let i = 0; i < content.length; i++) {
                mc = resultArray[i].billingCost * mcPercent / 100; 
                content[i].mediaCommission = Math.round(mc);
                totalMc += mc;
                content[i].vendorId = sbsVendor.Id;
                content[i].vendorName = sbsVendor.Name;
                
                vendorList.push({'Id':content[i].vendorId,'Name':content[i].vendorName});                        
            }         
            var clonedData = JSON.parse(JSON.stringify(mpdmData));
            clonedData[0]['totalCost'] = Math.round(totalTVCost);                
            clonedData[0]['vendorList'] = vendorList;
            clonedData[0]['excelMediaCommission'] = Math.round(totalMc);
            component.set('v.mediaPlanListForOrderModal', clonedData);
            component.set('v.totalMediaCommissions',totalMc);
            component.set('v.content', content);
        }
    },   

    BeforeClickEvent: function(component){
        var content = component.get('v.content');
        var mpdmData = component.get('v.mediaPlanListForOrderModal');
        var clonedData = JSON.parse(JSON.stringify(mpdmData));        
        
        let newMediaPlanListForOrderModal = [];
        
        var bookingYear = component.get('v.bookingYear');
        var bookingMonth = component.get('v.bookingMonth');
        var newPlanDetailList = {};
        newPlanDetailList = JSON.parse(JSON.stringify(clonedData));
        for(let mediaPlanObj of newPlanDetailList){
            let newMediaPlanObj = {};
            const startDate = mediaPlanObj.StartDate__c;
            const endDate = mediaPlanObj.EndDate__c;
            const grossCost = mediaPlanObj.GrossCost__c;
            const mediaCommission = mediaPlanObj.MediaCommission__c;
            let totalCost = mediaPlanObj.totalCost;
            let excelMediaCommission = mediaPlanObj.excelMediaCommission;

            let detailList = [];
            newMediaPlanObj = JSON.parse(JSON.stringify(mediaPlanObj));            
            for(var i = 0; i< content.length; i++){            
                let mediaPlanDetail = {};                
                mediaPlanDetail.BookingYear__c = bookingYear;
                mediaPlanDetail.BookingMonth__c = bookingMonth;                
                mediaPlanDetail.Start_Date__c = startDate;
                mediaPlanDetail.End_Date__c = endDate;
                mediaPlanDetail.MediaPlan__c = mediaPlanObj.Id;
                mediaPlanDetail.Vendor__c = content[i].vendorId;
                mediaPlanDetail.ActualCost__c = content[i].billingCost;
                mediaPlanDetail.MediaCommission__c = content[i].mediaCommission;
                mediaPlanDetail.Media_Type__c = mediaPlanObj.NewMediaType__c;
                mediaPlanDetail.Campaign__c = mediaPlanObj.Campaign__c;                
                mediaPlanDetail.PlanCost__c = content[i].billingCost;
                detailList.push(mediaPlanDetail);
                newMediaPlanObj.planDetailList = detailList;
            }
            newMediaPlanObj.totalCost = totalCost;
            newMediaPlanObj.excelMediaCommission = excelMediaCommission;
            newMediaPlanObj.GrossCost__c = grossCost;
            newMediaPlanObj.MediaCommission__c = mediaCommission;     
            newMediaPlanListForOrderModal.push(newMediaPlanObj);
        }
        
        component.set('v.newMediaPlanListForOrderModal',newMediaPlanListForOrderModal);
        component.set('v.content',content);  
    },
    newMediaPlanDetail: function(component, helper){
        let that = this;        
        const wrapperList = that.createPlanDetailWrapperList(component);
        // 2023-09-26 이주현
        let comments = component.get('v.comments');
        if (!comments) {
            comments = '';
        }
        const params = {
            "campaignId": component.get("v.campaignId"),
            "strMediaPlanList": JSON.stringify(wrapperList),
            "orderId": component.get('v.recordId'),
            "commentDetail": comments};
        var action = component.get('c.newMediaPlanDetailForExcelUpload');
        action.setParams(params);
        action.setCallback(this, function(res){
            var state = res.getState();
            if(state == 'SUCCESS'){
                that.insertExcelRowData(component,helper);
                that.showMessage("The Order has been created successfully.", "success", null);                
                component.set("v.isOpenPopUp", false);
                component.find("overlayLib").notifyClose();
                component.set("v.newMediaPlanListForOrderModal", []);                
                $A.get('e.force:refreshView').fire();                
            }else{
                that.showMessage("This order contains unauthorized master data.", "warning", null);
                component.set('v.buttonDisabled', false);
                component.set('v.cancelButtonDisabled', false);
            }                
        });
        $A.enqueueAction(action);          
    },

    insertExcelRowData: function(component,helper){
        var mpdmData = component.get('v.mediaPlanListForOrderModal');
        var excelRowData = component.get('v.excelRowData');
        
        var action = component.get('c.insertExcelRowFile');        
        action.setParams({
            'jsonData':excelRowData,
            'campaign':mpdmData[0].Campaign__c,
            'mediaPlan':mpdmData[0].Id,
            'client':mpdmData[0].Client__c,
            'vendorName':mpdmData[0].Vendor__r.Name,
            'keyList':component.get('v.excelRowHeader'),
        });        
        action.setCallback(this, function(res){
            var state = res.getState();
            if(state == 'SUCCESS'){
            }else{
                console.log(res.getError());                
            }
        })
        $A.enqueueAction(action);
    },

    createPlanDetailWrapperList: function(component){
        let wrapperList = [];
        const mediaPlanListForOrderModal = component.get('v.newMediaPlanListForOrderModal');
        for(let planObj of mediaPlanListForOrderModal){
            let newPlan = {
                'Id': planObj.Id,
                'Name': planObj.Name,
                'StartDate': planObj.StartDate__c,
                'EndDate': planObj.EndDate__c,
                'Vendor': planObj.Vendor__c,
                'TaxBillingType': planObj.TaxBillingType,
                'ACType': planObj.ACType__c,
                'AC' : planObj.AC__c,
                'MC' : planObj.MC__c,
                'AgencyCommission' : planObj.AgencyCommission__c,
                'MediaCommission' : planObj.MediaCommission__c,
                'CreatedById' : planObj.CreatedById
            }
            let planDetailList = [];
            for(let detailObj of planObj.planDetailList){
                let newDetail = {
                    'ActualCost': detailObj.ActualCost__c,
                    'ACAmount' : detailObj.ACAmount,
                    'ActualCostNet' : detailObj.ActualCostNet,
                    'BillingMonth': detailObj.BillingMonth__c,
                    'BillingYear': detailObj.BillingYear__c,
                    'BookingMonth': detailObj.BookingMonth__c,
                    'BookingYear': detailObj.BookingYear__c,
                    'Campaign' : detailObj.Campaign__c,
                    'Description': detailObj.Description__c,
                    'EndDate': detailObj.End_Date__c,
                    'MCAmount' : detailObj.MCAmount,
                    'MediaPlan': detailObj.MediaPlan__c,
                    'MediaType' : detailObj.Media_Type__c,
                    'StartDate': detailObj.Start_Date__c,                                        
                    'PlanCost': detailObj.PlanCost__c,                    
                    'Vendor': detailObj.Vendor__c,                                        
                }
                planDetailList.push(newDetail);
            }
            newPlan.planDetailList = planDetailList;
            wrapperList.push(newPlan);
        }
        return wrapperList;
    },

    throwExceptionEvent: function(component, message) {
        const errorEvent = component.getEvent("onImport");
        errorEvent.setParams({
            "type": "ERROR",
            "message": message
        });
        errorEvent.fire();

        // 2023-12-21 추가
        this.showMessage(message, "error", null);
    },
    
    throwSuccessEvent: function(component, parsedFile) {
        const successEvent = component.getEvent("onImport");
        successEvent.setParams({
            "type": "SUCCESS",
            "fileName": parsedFile.fileName,
            "table": parsedFile.xlsx
        });
        successEvent.fire();
        this.showSuccessToastEvent();
    },
    
    showSuccessToastEvent: function() {
        const toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": "Success",
                    "message": 'File Upload Done.',
                    "type": "Success"
                });
                toastEvent.fire();
    },

    checkTheCost: function(component){
        let mediaType = component.get('v.mediaType');
        var mdpmData = component.get('v.mediaPlanListForOrderModal');
        var planGrossCost = mdpmData[0].GrossCost__c;
        var excelGrossCost = mdpmData[0].totalCost;
        var checkCostClass = component.get("v.checkCostClass");
        if(planGrossCost != undefined && excelGrossCost != undefined){
            // 2024-01-18 ±6% -> +20%
            let grossCostUp = Number(planGrossCost) * 1.2;
            // let grossCostDown = Number(planGrossCost) * (1-0.06);
            if(mediaType.toLowerCase() == 'tv' 
                && (excelGrossCost > grossCostUp)){
                component.set('v.message', 'TV 예산의 +20%을 넘을 수 없습니다.');
                component.set("v.checkCostClass", checkCostClass + " checkFont");
                // 24.08.09 수정
                // this.showMessage('TV 예산의 +20%을 넘을 수 없습니다.', 'error', null);
                this.showMessage('TV 예산의 +20%을 넘을 수 없습니다.', 'Warning', null);
                return;
            }
            else if (mediaType.toLowerCase() == 'radio' && planGrossCost != excelGrossCost){
                component.set('v.message', 'Radio 예산의 초과/부족(금액 수치)이 발생했습니다.');
                component.set("v.checkCostClass", checkCostClass + " checkFont");
                this.showMessage('Radio 예산의 초과/부족(금액 수치)이 발생했습니다.', 'Warning', null);
            }
        }
    },

    checkTheCommission: function(component){
        console.log('checkTheCommission');
        let mediaType = component.get('v.mediaType');
        let mdpmData = component.get('v.mediaPlanListForOrderModal');
        let checkValue = mdpmData[0].MediaCommission__c;   
        let excelMC = mdpmData[0].excelMediaCommission;        
        
        let checkCostClass = component.get("v.checkCost2Class");
        // if(checkValue != undefined && excelMC != undefined){
        //     if(checkValue < excelMC){
        //         component.set("v.checkCost2Class", checkCostClass + " checkFont");
        //         this.showMessage('Media Commission 확인해주세요.', 'error', 'Please Check');
        //     }
        // }
        // 2024-01-09
        if(checkValue != undefined && excelMC != undefined){
            // 2024-01-18 ±6% -> +20%
            let MCUp = Number(checkValue) * 1.2;
            // let MCDown = Number(checkValue) * (1-0.06);
            if(mediaType.toLowerCase() == 'tv' && (excelMC > MCUp)){
                component.set('v.message', 'TV Media Commission 예산의 +20%을 넘을 수 없습니다.');
                component.set("v.checkCost2Class", checkCostClass + " checkFont");
                // this.showMessage('TV Media Commission 예산의 +20%을 넘을 수 없습니다.', 'error', null);
                this.showMessage('TV Media Commission 예산의 +20%을 넘을 수 없습니다.', 'Warning', null);
                return;
            }
            else if (mediaType.toLowerCase() == 'radio' && checkValue != excelMC){
                component.set('v.message', 'Radio Media Commission 예산의 초과/부족(금액 수치)이 발생했습니다.');
                component.set("v.checkCost2Class", checkCostClass + " checkFont");
                this.showMessage('Radio Media Commission 예산의 초과/부족(금액 수치)이 발생했습니다.', 'Warning', null);
            }
        }
    },
    showMessage: function (message, type, title) {
        if (!title){
            title = type.replace(/^[a-z]/, type => type.toUpperCase());
        }
        
        let toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": title,
            "message": message,
            "type": type
        });
        toastEvent.fire();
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

    convertTwoDigitYearToFourDigit: function(twoDigitYear) {
        var currentYear = new Date().getFullYear();
        
        var twoDigitYearNumber = parseInt(twoDigitYear, 10);
        
        if (twoDigitYearNumber > currentYear % 100) {
            return 1900 + twoDigitYearNumber + '';
        } else {
            return 2000 + twoDigitYearNumber + '';
        }
    },    

    nullToZero : function(changeObj) {
        if (changeObj == null || changeObj == undefined || changeObj == "") {
            changeObj = 0;
        }
        return changeObj;
    },

    // 2023-09-26 이주현 함수명 변경(onClickNext -> doNext) 및 controller -> helper 이동
    doNext: function(component, helper) {
        const mediaType = component.get('v.mediaType');
        var firstFile = component.get('v.file');
        var fileName = firstFile.name;
        if (!fileName) {
            component.set('v.cancelButtonDisabled', false);
            return;
        }
        const mediaPlanListForOrder = component.get('v.newMediaPlanListForOrderModal');
        let sumOfPlanCosts = 0;
        for(let planObj of mediaPlanListForOrder){
            const ACType = planObj.ACType__c;
            const AC = helper.nullToZero(planObj.AC__c);
            // const MC = helper.nullToZero(planObj.MC__c);
            for(let planDetailObj of planObj.planDetailList){
                // planDetailObj.ActualCostNet = Math.round(planDetailObj.PlanCost__c * (1-(MC / 100)));
                // planDetailObj.MCAmount = Math.round(planDetailObj.PlanCost__c * MC / 100);
                planDetailObj.MCAmount = planDetailObj.MediaCommission__c;
                planDetailObj.ActualCostNet = planDetailObj.ActualCost__c - planDetailObj.MCAmount;
    
                if (ACType == 'On Net') {
                    planDetailObj.ACAmount = Math.round(planDetailObj.ActualCostNet * (AC / 100));
                } else {
                    planDetailObj.ACAmount = Math.round(planDetailObj.ActualCost__c * (AC / 100));
                }
                sumOfPlanCosts += parseInt(planDetailObj.PlanCost__c);
            }
            planObj.sumOfPlanCosts = sumOfPlanCosts;
        }
        
        const contentData = [];
        const year = component.find("billingYear");
        const month = component.find("billingMonth");
        const descript = component.find("description");
        if(year.length != undefined){
            for (let i = 0; i < year.length; i++) {
                const yearValue = year[i].get("v.value");
                const monthValue = month[i].get("v.value");
                const description = descript[i].get('v.value');
                
                contentData.push({
                    year: yearValue,
                    month: monthValue,
                    description:description,
                });
            }
        }else{
            const yearValue = year.get("v.value");
            const monthValue = month.get("v.value");
            const description = descript.get('v.value');
            contentData.push({
                year: yearValue,
                month: monthValue,
                description:description,
            });
        } 
        
        for(let planObj of mediaPlanListForOrder){
            planObj.TaxBillingType = component.get('v.taxBillingType');
            let amount = 0;        
            let mcAmount = 0;

            // 2024-01-18 ±6% -> +20%
            let grossCostUp = Number(planObj.GrossCost__c) * 1.2;
            // let grossCostDown = Number(planObj.GrossCost__c) * (1-0.06);

            let MCUp = Number(planObj.MediaCommission__c) * 1.2;
            // let MCDown = Number(planObj.MediaCommission__c) * (1-0.06);

            for (let i = 0; i < planObj.planDetailList.length; i++) {
                const planDetail = planObj.planDetailList[i];
                // PlanDetail 객체에 연도와 월 정보를 할당합니다.
                planDetail.BillingYear__c = contentData[i].year;
                planDetail.BillingMonth__c = contentData[i].month;
                planDetail.Description__c = contentData[i].description;

                if ($A.util.isEmpty(planDetail.ActualCost__c)){
                    // 24.08.09 수정
                    // helper.showMessage("Media Plan [" + planObj.Name + "] - Plan Cost를 입력해야 합니다.", "error", null);
                    helper.showMessage("Media Plan [" + planObj.Name + "] - Plan Cost를 입력해야 합니다.", "Warning", null);
                    component.set('v.buttonDisabled', false);
                    component.set('v.cancelButtonDisabled', false);
                    return;
                }
                
                amount += parseInt(planDetail.ActualCost__c);
                mcAmount += parseInt(planDetail.MediaCommission__c);
            }
            // 2023-11-23
            // [TV]- ExcelFile의 Gross Cost 합계가 plan gross cost +20% 범위안에 없으면 에러메시지
            if(mediaType.toLowerCase() == 'tv' && (amount > grossCostUp)){
                // 24.08.09 수정
                // helper.showMessage("Media Plan [" + planObj.Name + "] - TV 예산의 +20%을 넘을 수 없습니다.", "error", null);
                helper.showMessage("Media Plan [" + planObj.Name + "] - TV 예산의 +20%을 넘을 수 없습니다.", "Warning", null);
                component.set('v.buttonDisabled', false);
                component.set('v.cancelButtonDisabled', false);
                return;
            }

            // 2024-01-09
            // [TV]- ExcelFile의 Media Commission 합계가 plan media commission +20% 범위안에 없으면 에러메시지
            if (mediaType.toLowerCase() == 'tv' && (mcAmount > MCUp)){
                // 24.08.09 수정
                // helper.showMessage("Media Plan [" + planObj.Name + "] - Media Commission 총합은 Media Plan의 MediaCommission을 넘을 수 없습니다.", "error", null);
                helper.showMessage("Media Plan [" + planObj.Name + "] - Media Commission 총합은 Media Plan의 MediaCommission을 넘을 수 없습니다.", "Warning", null);
                component.set('v.buttonDisabled', false);
                component.set('v.cancelButtonDisabled', false);
                return;
            }
            // ExcelFile MC 합이 Media Plan의 MediaCommission 보다 크면 에러메시지
            // if (mediaType.toLowerCase() == 'tv' && mcAmount > planObj.MediaCommission__c) {
            //     helper.showMessage("Media Plan [" + planObj.Name + "] - Media Commission 총합은 Media Plan의 MediaCommission을 넘을 수 없습니다.", "error", null);
            //     component.set('v.buttonDisabled', false);
            //     component.set('v.cancelButtonDisabled', false);
            //     return;
            // }
        }
        component.set('v.newMediaPlanListForOrderModal', mediaPlanListForOrder);
        helper.newMediaPlanDetail(component);
    },
    hideSpinner: function(component){
        let mySpinner = component.find('mySpinner');
        $A.util.addClass(mySpinner,'slds-hide');
    },
    displaySpinner: function(component){
        let mySpinner = component.find('mySpinner');
        $A.util.removeClass(mySpinner,'slds-hide');
    },
    fetchKobacoVendor: function(component){
        const that = this;
        that.fetchData(component, 'getKOBACOVendor', {})
        .then($A.getCallback(function(response) {
            component.set("v.allVendorList", response);
        }))
    },
})