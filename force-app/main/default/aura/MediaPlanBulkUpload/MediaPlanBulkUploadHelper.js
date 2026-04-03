/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 05-08-2025
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   05-13-2024   geonsang.park@sobetec.com   Initial Version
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

    importTableAndThrowEvent: function(component, event, helper) {
        event.stopPropagation();
        event.preventDefault();
        try {
            const file = helper.validDateFile(component, event);            
           
            component.set("v.file", file);
            helper.readExcelFile(component, file, helper)
            .then($A.getCallback(excelFile => {
                
            }))
            .catch($A.getCallback(exceptionMessage => {
                helper.throwExceptionEvent(component, exceptionMessage);
            }));            
        } catch (exceptionMessage) {
            console.log(exceptionMessage);
            helper.throwExceptionEvent(component, exceptionMessage);            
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
                    var XL_row_object = XLSX.utils.sheet_to_json(workbook.Sheets[sheet_name_list[0]],{header:1,range:6});
                    var XL_row_objectHeader = XLSX.utils.sheet_to_json(workbook.Sheets[sheet_name_list[0]],{header:1, range:6});
                    // component.set('v.excelRowHeader',XL_row_objectHeader[0]);
                    // component.set('v.excelRowData',XL_row_object);
                    component.set('v.firstFileName', filename);                    
                    
                    var excelData = XL_row_object.slice(1).map(function(row) {
                        var obj = {};
                        XL_row_objectHeader[0].forEach(function(header, index) {
                            obj[header] = row[index];
                        });
                        return obj;
                    });
                    // console.log('excelData1 ::: ', excelData);
                    // console.log('excelData2 ::: ', JSON.stringify(excelData));
                    helper.validateExcelData(component, component.get('v.file'),excelData);
                    
                } catch (error) {
                    reject(error);
                }
            };
            
            fileReader.readAsArrayBuffer(file);
        });
    },

    validateExcelData: function(component, blobData, excelData){
        let cdtakList = [];
        let filename = blobData.name;
        let campaignData = component.get('v.campaignObj');        
        let campaignObj = campaignData[0];
        let validText = '';
        for(let i =0; i <excelData.length; i++){            
            let startDate = excelData[i]['Start Date'];
            if(startDate != undefined){
                startDate = XLSX.SSF.parse_date_code(excelData[i]['Start Date']);
            }
            let endDate = excelData[i]['End Date'];
            if(endDate != undefined){
                endDate = XLSX.SSF.parse_date_code(excelData[i]['End Date']);
            }
            let startDateParse = null;
            let endDateParse = null;
            if(startDate != null && startDate != undefined){
                startDateParse = new Date(startDate.y, startDate.m-1, startDate.d);
            }
            if(endDate != null && endDate != undefined){
                endDateParse = new Date(endDate.y, endDate.m-1, endDate.d);
            }
            
            let grossCost = excelData[i]['Gross Cost'] != null ? excelData[i]['Gross Cost'] : 0;
            
            if(grossCost == 0 || grossCost == null){
                if(excelData[i]['MC %'] == 0){
                    grossCost = (excelData[i]['MC Amount'] != null ? excelData[i]['MC Amount'] : 0) + (excelData[i]['Media Net'] != null ? excelData[i]['Media Net'] : 0);
                }
            }
            cdtakList.push({
                'MediaType':excelData[i]['Media Type'],
                'MediaTypeId':excelData[i]['Media Type ID'],
                'MediaSubtype':excelData[i]['Media Subtype'],
                'MediaSubtypeId':excelData[i]['Media Subtype ID'],
                'Media':excelData[i]['Media'],
                'MediaId':excelData[i]['Media ID'],
                'Vendor':excelData[i]['Vendor'],
                'MediaVendorMappingId':excelData[i]['Media Vendor Mapping ID'],
                'VendorId':excelData[i]['Vendor ID'],
                'StartDate':startDateParse != null ? $A.localizationService.formatDate(startDateParse, 'yyyy-MM-dd') : null,
                'EndDate':endDateParse != null ? $A.localizationService.formatDate(endDateParse, 'yyyy-MM-dd') : null,
                'DigitalMediaName':excelData[i]['Digital Media Name'] != null ? excelData[i]['Digital Media Name'] : '',
                'MediaProduct':excelData[i]['Media Product'] != null ? excelData[i]['Media Product'] : '' ,
                'DigitalChannel':excelData[i]['Digital Channel'] != null ? excelData[i]['Digital Channel'] : '',
                'Position':excelData[i]['Position'] != null ? excelData[i]['Position'] : '',
                'MaterialForm':excelData[i]['Material Form'] != null ? excelData[i]['Material Form'] : '',
                'Quantity':excelData[i]['Quantity'] != null ? excelData[i]['Quantity'] : '',
                'Category':excelData[i]['Category'] != null ? excelData[i]['Category'] : '',
                'GrossCost': grossCost,
                // excelData[i]['Gross Cost'] != null ? excelData[i]['Gross Cost'] : 0,
                'Media_Comm_Refundable__c':excelData[i]['Media Comm Refundable'] != null ? excelData[i]['Media Comm Refundable'] : 0,
                'MC':excelData[i]['MC %'] != null ? excelData[i]['MC %'] : 0,
                'MCAmount':excelData[i]['MC Amount'] != null ? excelData[i]['MC Amount'] : 0,
                'MediaNet':excelData[i]['Media Net'] != null ? excelData[i]['Media Net'] : 0,
                'ACType':excelData[i]['AC Type'] != null ? excelData[i]['AC Type'] : '',
                'AC':excelData[i]['AC %'] != null ? excelData[i]['AC %'] : 0,
                'ACAmount':excelData[i]['AC Amount'] != null ? excelData[i]['AC Amount'] : 0,
                'ClientCost': grossCost +  (excelData[i]['AC Amount'] != null ? excelData[i]['AC Amount'] : 0),
                // excelData[i]['Client Cost'] != null ? excelData[i]['Client Cost'] : 0,
                'MediaPlanRemark':excelData[i]['Media Plan Remark'] != null ? excelData[i]['Media Plan Remark'] : '',
                'RowOrder':excelData[i]['Row Order'] != null ? excelData[i]['Row Order'] : null
            })
        }
        
        for(let index in cdtakList){
            
            let i = Number(index)+1;
            
            if(campaignObj.Record_Type__c == 'Campaign'){                
                
                if((cdtakList[index].MediaTypeId == null && cdtakList[index].MediaTypeId == undefined) || cdtakList[index].MediaTypeId == 0){
                    validText += i + '번째 행에 MediaTypeID가 없습니다.</br>'
                }                
                if(cdtakList[index].MediaType == null && cdtakList[index].MediaType == undefined){
                    validText += i + '번째 행에 MediaType이 없습니다.</br>'
                }
                if(cdtakList[index].MediaSubtype == null && cdtakList[index].MediaSubtype == undefined){
                    validText += i + '번째 행에 MediaSubtype이 없습니다.</br>'
                }
                if((cdtakList[index].MediaSubtypeId == null && cdtakList[index].MediaSubtypeId == undefined) || cdtakList[index].MediaSubtypeId == 0){
                    validText += i + '번째 행에 MediaSubtypeID가 없습니다.</br>'
                }
                if(cdtakList[index].Media == null && cdtakList[index].Media == undefined){
                    validText += i + '번째 행에 Media가 없습니다.</br>'
                }
                if((cdtakList[index].MediaId == null && cdtakList[index].MediaId == undefined) || cdtakList[index].MediaId == 0){
                    validText += i + '번째 행에 MediaID가 없습니다.</br>'
                }
                if(cdtakList[index].Vendor == null && cdtakList[index].Vendor == undefined){
                    validText += i + '번째 행에 Vendor가 없습니다.</br>'
                }
                if((cdtakList[index].VendorId == null && cdtakList[index].VendorId == undefined) || cdtakList[index].VendorId == 0){
                    validText += i + '번째 행에 VendorID가 없습니다.</br>'
                }
                
                
                if(cdtakList[index].StartDate == null && cdtakList[index].StartDate == undefined){
                    validText += i + '번째 행에 StartDate가 없습니다.</br>'
                }
                if(cdtakList[index].EndDate == null && cdtakList[index].EndDate == undefined){
                    validText += i + '번째 행에 EndDate가 없습니다.</br>'
                }
                if(cdtakList[index].ACType == null && cdtakList[index].ACType == undefined){
                    validText += i + '번째 행에 ACType이 없습니다.</br>'
                }
                
                if(cdtakList[index].MediaPlanRemark.length > 59){
                    validText += i + '번째 행에 Media Plan Remark는 60자를 초과 할 수 없습니다.</br>'
                }
                if(cdtakList[index].MediaPlanRemark.includes("|") || cdtakList[index].MediaPlanRemark.includes("'")){
                    validText += i + "번째 행에 Media Plan Remark에는 | 또는 ' 를 입력 하실 수 없습니다.</br>"
                }
                if(typeof(cdtakList[index].RowOrder) != 'number' && cdtakList[index].RowOrder != null){                    
                    validText += i + '번째 행에 Row Order는 숫자만 입력 가능합니다.</br>'
                }                
                
                if((cdtakList[index].MediaType != null && cdtakList[index].MediaType != undefined) && (cdtakList[index].MediaType.includes('Fee (unrelated to media type)') || cdtakList[index].MediaType.includes('Fee (unrelated to digital media type)'))){
                    if(cdtakList[index].GrossCost != 0){
                        validText += i + '번째 행 - Fee MediaType은 GrossCost를 입력 하실 수 없습니다.</br>';
                    }
                    if(cdtakList[index].MediaNet != 0){
                        validText += i + '번째 행 - Fee MediaType은 MediaNet을 입력 하실 수 없습니다.</br>';
                    }
                    if(cdtakList[index].AC != 0){
                        validText += i + '번째 행 - Fee MediaType은 AC %를 입력 하실 수 없습니다.</br>';
                    }
                    if(cdtakList[index].MC != 0){
                        validText += i + '번째 행 - Fee MediaType은 MC %를 입력 하실 수 없습니다.</br>';
                    }                
                }
                
                if(cdtakList[index].StartDate != null && cdtakList[index].StartDate != undefined){                
                    if(cdtakList[index].StartDate > cdtakList[index].EndDate){                    
                        validText += i + '번째 행에 StartDate는 EndDate보다 클 수 없습니다.</br>'                    
                    }
                    if(cdtakList[index].StartDate < campaignObj.StartDate__c){
                        console.log('cdtakList[index].StartDate : ' , cdtakList[index].StartDate);
                        console.log('campaignObj.StartDate__c : ' , campaignObj.StartDate__c);
                        validText += i + '번째 행에 Plan StartDate는 Campaign StartDate보다 이전 날짜 일 수 없습니다.</br>'
                    }
                }
                if(cdtakList[index].EndDate != null && cdtakList[index].EndDate != undefined){
                    if(cdtakList[index].EndDate < cdtakList[index].StartDate){
                        validText += i + '번째 행에 EndDate는 StartDate보다 작을 수 없습니다.</br>'
                    }
                    if(cdtakList[index].EndDate > campaignObj.EndDate__c){
                        validText += i + '번째 행에 Plan EndDate는 Campaign EndDate보다 이후 날짜 일 수 없습니다.</br>'
                    }
                }                
            }else{                
                if(cdtakList[index].MediaType.includes('Fee (unrelated to media type)') || cdtakList[index].MediaType.includes('Fee (unrelated to digital media type)')){
                    if(cdtakList[index].GrossCost != 0){
                        validText += i + '번째 행 - Fee MediaType은 GrossCost를 입력 하실 수 없습니다.</br>';
                    }
                    if(cdtakList[index].MediaNet != 0){
                        validText += i + '번째 행 - Fee MediaType은 MediaNet을 입력 하실 수 없습니다.</br>';
                    }
                    if(cdtakList[index].AC != 0){
                        validText += i + '번째 행 - Fee MediaType은 AC %를 입력 하실 수 없습니다.</br>';
                    }
                    if(cdtakList[index].MC != 0){
                        validText += i + '번째 행 - Fee MediaType은 MC %를 입력 하실 수 없습니다.</br>';
                    }
                }
                if(!cdtakList[index].MediaType.includes('Fee (unrelated to media type)') && !cdtakList[index].MediaType.includes('Fee (unrelated to digital media type)')){
                    validText += i + '번째 행 - Fee Campaign일때 MediaType은 Fee MediaType이어야 합니다.</br>';
                }
            }            
        }
        // const duplicates = this.duplicateCheck(cdtakList, 'RowOrder');
        // if(duplicates != null && duplicates != ''){
        //     validText += duplicates;
        // }
        component.set('v.validText',validText);
        
        
        if(component.get('v.validText') == ''){            
            component.set('v.newMediaPlanList',cdtakList);
            let toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
                "title": 'success',
                "message": 'You can create it.',
                "type": 'success'
            });
            toastEvent.fire();   
            component.set('v.buttonDisabled', false);
        }else{
            component.set("v.file", {});
            component.set('v.firstFileName','');
            let toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
                "title": 'Fail',
                "message": 'You can\'t create Media Plan.',
                "type": 'Fail'
            });
            toastEvent.fire();
        }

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
    
    validDateFile: function(component, event) {
        const files = event.getSource().get("v.files");
        
        if (!files || files.length === 0 || $A.util.isUndefinedOrNull(files[0])) {
            throw component.get("v.messageNoFileSpecified");
        }        
        const file = files[0];
                
        const fileSizeThreshold = component.get("v.fileSizeThreshold");
        if (file.size > fileSizeThreshold) {
            component.set('v.cancelButtonDisabled', false);
            throw (component.get("v.messageFileSizeExceeded") + ': ' + fileSizeThreshold + ' bytes');
        }
        return file;
        
    },

    duplicateCheck : function(mediaPlanList, field){
        const seen = new Map();
        // const duplicates = new Set();
        let validText = '';

        mediaPlanList.forEach((obj, index) => {
            const value = obj[field];
            if (seen.has(value)) {
                seen.get(value).push(index);
            } else {
                seen.set(value, [index]);
            }
        });
    
        seen.forEach((indices, value) => {
            if (indices.length > 1) {
                const rows = indices.map(i => (i + 1) + '번째 행').join(', ');
                validText += rows + '에 중복된 ' + field + ' 값이 있습니다: ' + value + '.</br>';
            }
        });
    
        return validText;
    }
    ,

    newMediaPlan: function(component, helper){
        //2024-05-16 박건상
        let that = this;
        let campaignObj = component.get('v.campaignObj')[0];
        
        const newMediaPlanList = component.get('v.newMediaPlanList');        
        
        
        if(newMediaPlanList.length == 0){
            let toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
                "title": 'Info',
                "message": 'Click the Create button after uploading the file',
                "type": 'Info'
            });
            toastEvent.fire();
            return;
        }
        let wrapperList = that.createPlanWrapperList(component);
        
        const params = {
            "campaignId": campaignObj.Id,
            "strMediaPlanList": JSON.stringify(wrapperList)
        }            
        var action = component.get('c.excelUploadForNewMediaPlan');
        action.setParams(params);
        action.setCallback(this, function(res){
            var state = res.getState();
            if(state == 'SUCCESS'){
                let toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": 'success',
                    "message": 'The MediaPlan has been created successfully.',
                    "type": 'success'
                });
                toastEvent.fire();                
                component.find("overlayLib").notifyClose();
                component.set("v.newMediaPlanList", []);
                $A.get('e.force:refreshView').fire();
            }else{
                let toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": 'Fail',
                    "message": 'Failed to create media plan',
                    "type": 'Error'
                });
                toastEvent.fire();
            }                
        });
        $A.enqueueAction(action);
    },

    createPlanWrapperList: function(component){
        let wrapperList = [];        
        let campaignObj = component.get('v.campaignObj')[0];
        const newMediaPlanList = component.get('v.newMediaPlanList');
        // console.log('TEST ========== '+JSON.stringify(newMediaPlanList));
        
        // console.log('newMediaPlanList ::: ' ,newMediaPlanList);
        // console.log('newMediaPlanList.length ::: ' ,newMediaPlanList.length);
        // if(newMediaPlanList.length == 0){
        //     let toastEvent = $A.get("e.force:showToast");
        //     toastEvent.setParams({
        //         "title": 'Info',
        //         "message": 'Click the Create button after uploading the file',
        //         "type": 'Info'
        //     });
        //     toastEvent.fire();
        //     return;
        // }
        for(let planObj of newMediaPlanList){
            // let mediaComm = (planObj.GrossCost * planObj.MC)/100;
            // console.log('mediaComm :: ', mediaComm);
            let mediaPlanObjTemp = {
                'sobjectType':'MediaPlan__c',
                'Campaign__c':campaignObj.Id,
                'Client__c': campaignObj.Client__c,
                'Product__c':campaignObj.Product__c,
                'Media__c': planObj.MediaId,
                'NewMediaTypeId__c': planObj.MediaTypeId,
                'MediaSubtype__c': planObj.MediaSubtypeId,
                'Vendor__c': planObj.VendorId,
                'MediaVendorMapping__c': planObj.MediaVendorMappingId,
                'StartDate__c': planObj.StartDate,
                'EndDate__c': planObj.EndDate,
                'Status__c': 'Draft',
                'Description__c': planObj.MediaPlanRemark,
                'Material__c': '',
                'Quantity__c': planObj.Quantity,
                'Position__c': planObj.Position,
                'MaterialForm__c': planObj.MaterialForm,
                'Category__c': planObj.Category,
                'MediaProduct__c': planObj.MediaProduct,
                'DigitalChannel__c': planObj.DigitalChannel,
                'DigitalMediaName__c': planObj.DigitalMediaName,
                'ACType__c' : planObj.ACType,
                'AC__c' : planObj.AC,
                'AgencyCommission__c' : Math.round(Number(planObj.ACAmount)),
                'GrossCost__c' : Math.round(Number(planObj.GrossCost)),
                'MC__c' : planObj.MC,
                'Media_Comm_Refundable__c' : planObj.Media_Comm_Refundable__c,
                'MediaCommission__c' : planObj.MC != 0 ? (planObj.GrossCost * planObj.MC)/100 : Math.round(Number(planObj.MCAmount)),
                'MediaNet__c' : Math.round(Number(planObj.MediaNet)),
                'CTC__c' : Math.round(Number(planObj.ClientCost)),
                'InitGrossCost__c' : Math.round(Number(planObj.ClientCost)),
                'Row_Order__c' : planObj.RowOrder
            };
            wrapperList.push(mediaPlanObjTemp);
        }
        return wrapperList;
    },
})