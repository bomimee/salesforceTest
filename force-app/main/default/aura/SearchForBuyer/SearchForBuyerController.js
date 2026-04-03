/**
 * @description       :
 * @author            : geonsang.park@sobetec.com
 * @group             :
 * @last modified on  : 11-18-2024
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   03-19-2024   geonsang.park@sobetec.com   Initial Version
**/
({
    doInit : function(component, event, helper) {
        component.set('v.isLoading', true);
        if(component.get('v.selectMonth') == null) {
            var yearString = $A.localizationService.formatDate(new Date(), "YYYY-MM-DD");
            var executingMonth = Math.round(Number(yearString.split('-')[1]));

            // 2024-01-09
            let startYear = 2023;
            let executingYear = Math.round(Number(yearString.split('-')[0]));
            let yearOption = component.get('v.yearOption');
            for(let i = startYear; i <= executingYear+1; i++){
                yearOption.push( {label: Number(i), value: Number(i)} );
            }
            component.set('v.yearOption', yearOption);
            component.set('v.selectYear', executingYear);

            var monthOption = component.get('v.monthOption');
            monthOption.push( {label: 'All', value: 99} );
            var month = 12;
            var i;
            for (i = 1; i <= month; i++) {
                monthOption.push( {label: i, value: i} );
            }
            component.set('v.monthOption', monthOption);
            component.set('v.selectMonth', executingMonth);
        }
        // 2023-09-13
        // component.set('v.searchAgency', ['All']);

        // 2023-11-21
        // var vendor = component.get('v.MediaVendorMapping');
        var vendor = component.get('v.searchCampaignObj.MediaVendor__c');
        var client = component.get('v.searchCampaignObj.Client__c');
        var product = component.get('v.searchCampaignObj.Product__c');
        var media = component.get('v.searchCampaignObj.Media__c');
        var vendorId = '';
        var clientId = '';
        var productId = '';
        var mediaId = '';
        let isOrderBy = '';
        if(component.get('v.isOrderBy') != undefined && component.get('v.isOrderBy') != null && component.get('v.isOrderBy') != ''){
            isOrderBy = component.get('v.isOrderBy');
        }
        // 2023-11-21
        // if(vendor != null) vendorId = vendor.MediaVendor__c;
        if(vendor != null) vendorId = vendor;
        if(client != null) clientId = client;
        if(product != null) productId = product;
        if(media != null) mediaId = media;

        helper.fetchData(component, helper, 'getRowsPerPageFromKey', {key : component.get('v.target')})
        .then($A.getCallback(function(response) {
            component.set('v.pageRows', response);
            component.set('v.pageRowsOK', response);
            return helper.fetchData(component, helper, 'getAgencyList', null)
            .then($A.getCallback(function(res) {
                // var searchAgency = component.get('v.searchAgency');
                // for (let agency of res) {
                //     searchAgency.push(agency)
                // }
                component.set("v.searchAgency", res);
                if(component.get('v.selectAgency') == '') {
                    component.set('v.selectAgency', 'All');
                }
                console.log('searchCampaignName : '+ component.find("searchCampaignName").get("v.value"));
                console.log(component.get('v.selectYear'));
                console.log(component.get('v.selectMonth'));
                return helper.fetchData(component, helper, 'getSearchData', {
                                                                                year : component.get('v.selectYear'),
                                                                                month : component.get('v.selectMonth'),
                                                                                SearchCampaignName: component.find("searchCampaignName").get("v.value"),
                                                                                mediaType : component.get('v.selectMediaType'),
                                                                                vendorId : vendorId,
                                                                                range : component.get('v.selectOptionIO'),
                                                                                ioStatus: component.get('v.selectIOStatus'),
                                                                                clientId : clientId,
                                                                                agency : component.get('v.selectAgency'),
                                                                                productId : productId,
                                                                                mediaId : mediaId,
                                                                                isOrderBy:isOrderBy
                                                                            })
            })).then($A.getCallback(function(res) {
                for(let plan of res.objList){
                    plan.Detailopen = true;
                }                
                
                component.set('v.mediaPlanList', res.objList);
                var expandValue = component.get("v.expandALL");        
        
                let mediaPlanList = component.get("v.mediaPlanList");
                if ($A.util.isEmpty(mediaPlanList)) {
                    return;
                }

                if (expandValue) {
                    for (let plan of mediaPlanList) {

                        plan.Detailopen = false;
                    }            
                    
                } else {
                    for (let plan of mediaPlanList) {
                        plan.Detailopen = true;
                    }            
                }
                
                component.set("v.mediaPlanList", mediaPlanList);
                
                component.set('v.mediaTypes', res.mediaTypes);
                if(component.get('v.selectMediaType') == '') {
                    component.set('v.selectMediaType', 'All');
                }
                const params = {"mediaPlanList": res.objList, "ioStatus": component.get('v.selectIOStatus')};
                return helper.fetchData(component, helper, 'getMediaPlanInfoAndDetails', params);
            })).then($A.getCallback(function(response) {
                var planDetails = [];
                if (!$A.util.isEmpty(response)) {
                    let mediaPlanDetailList = response;
                    for (let plan of mediaPlanDetailList){
                        if(plan.MediaPlanDetail__r != null) {
                            for(let planDetail of plan.MediaPlanDetail__r) {
                                planDetails.push(planDetail);
                                if(planDetail.IO__c != null) {
                                    var status = planDetail.IO__r.Status__c;
                                    if(status != 'Draft' && status != 'Under Approval') {
                                        planDetail.IsDisable__c = true;
                                    }
                                } else {
                                    planDetail.IsDisable__c = true;
                                }
                            }
                        }
                    }
                    component.set("v.mediaPlanDetailList", mediaPlanDetailList);
                }
                component.set('v.AttachedPlanDetails', planDetails);
                const params = {"planDetails": planDetails};
                return helper.fetchData(component, helper, 'getIOFiles', params);
            })).then($A.getCallback(function(response) {
                if (!$A.util.isEmpty(response)) {
                    let fileInfoList = response;
                    component.set('v.fileList',fileInfoList);
                }
                component.set('v.isLoading', false);
            })).catch($A.getCallback(function(error) {
                console.error(' 1 ' + error);
                component.set('v.isLoading', false);
            }))
        }))
    },

    // Table Toggle
    handleTableOpen: function(component, event, helper) {
        var index = event.currentTarget.dataset.index;
        var planList = component.get("v.mediaPlanList");

        planList[index].Detailopen = !planList[index].Detailopen;
        component.set("v.mediaPlanList", planList);
    },

    doSendEmail : function (component, event, helper) {
        component.set('v.IOIds', '');
        helper.setIOIds(component, event, helper);
        if(component.get('v.IOIds') != '') {
            var action = component.get("c.chkSendEmail");
            action.setParams({
                recordIds : component.get('v.IOIds')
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
        }

        //f(component.get('v.IOIds') != '') component.set('v.openSendEmail', true);
    },
    handleChecked: function(component, event, helper) {
        const recordIdx = event.getSource().get('v.name');
        let mediaPlanList = component.get("v.mediaPlanList");
        if ($A.util.isEmpty(mediaPlanList)) {
            return;
        }
        // if (!mediaPlanList[recordIdx].IsChecked__c){
        //     mediaPlanList[recordIdx].IsChecked__c = true;
        // }
        // component.find('totalCheck').set('v.value', false);
        component.set("v.mediaPlanList", mediaPlanList);
    },

    onAllCheck : function(component, event, helper){
        const allCheckObj = event.getSource().get('v.value');
        const mediaPlanIdx = event.getSource().get('v.name');
        let mediaPlanDetailList = component.get("v.mediaPlanDetailList");
        for(let planDetail of mediaPlanDetailList[mediaPlanIdx].MediaPlanDetail__r) {
            if(!planDetail.IsDisable__c) {
                planDetail.IsChecked__c = allCheckObj;
            }
        }
        
        
        component.set("v.mediaPlanDetailList", mediaPlanDetailList);
    },

    AllCheck : function(component, event, helper){
        
        const allCheckObj = event.getSource().get('v.value');
        
        let mediaPlanDetailList = component.get('v.mediaPlanDetailList');
        
        for(let planDetails of mediaPlanDetailList){
            if(planDetails.MediaPlanDetail__r != null){
                for(let detail of planDetails.MediaPlanDetail__r){                    
                    if(!detail.IsDisable__c){
                        detail.IsChecked__c = allCheckObj;
                    }
                }    
            }            
        }
        component.set("v.mediaPlanDetailList", mediaPlanDetailList);
    },

    setIOIds : function(component, param) {

        let mediaPlanDetailList = component.get("v.mediaPlanDetailList");
        var vendorId = '';
        var mediaType = '';
        let IOIds = '';
        for (let plan of mediaPlanDetailList){
            if(plan.MediaPlanDetail__r != null) {
                for(let planDetail of plan.MediaPlanDetail__r) {
                    if(!planDetail.IsDisable__c) {
                        if(planDetail.IsChecked__c) {
                            if(vendorId != '' && vendorId != null && vendorId != undefined) {
                                if(vendorId != planDetail.Vendor__c) {
                                    // 24.08.09 수정
                                    // helper.showToast(component, 'error', "Vendors must match.");
                                    helper.showToast(component, 'warning', "Vendors must match.");
                                    return;
                                }
                            } else {
                                vendorId = planDetail.Vendor__c;
                            }

                            if(mediaType != '' && mediaType != null && mediaType != undefined) {
                                if(mediaType != planDetail.MediaType__c) {
                                    // 24.08.09 수정
                                    // helper.showToast(component, 'error', "Media Type must match.");
                                    helper.showToast(component, 'warning', "Media Type must match.");
                                    return;
                                }
                            } else {
                                mediaType = planDetail.MediaType__c;
                            }
                            IOIds += planDetail.Id + ',';
                        }
                    }
                }
            }
        }
        if(IOIds == '') {
            helper.showToast(component, 'Info', "Please select I.O records.");
            return;
        } else {
            IOIds = IOIds.substring(0,IOIds.length-1);
        }
        component.set('v.IOIds', IOIds);
    },

    openIOPDF: function (component, event, helper) {
        component.set('v.IOIds', '');
        helper.setIOIds(component, event, helper);
        if(component.get('v.IOIds') != '') component.set('v.openIOPDF', true);
    },

    doSearch : function(component, event, helper) {
        var startDate = component.get('v.startDate');
        var endDate = component.get('v.endDate');
        // 2023-11-21
        // var selectVendor = component.get('v.MediaVendorMapping');
        let isOrderBy = '';
        if(component.get('v.isOrderBy') != undefined && component.get('v.isOrderBy') != null && component.get('v.isOrderBy') != ''){
            isOrderBy = component.get('v.isOrderBy');
        }
        var selectVendor = component.get('v.searchCampaignObj.MediaVendor__c');
        var selectClient = component.get('v.searchCampaignObj.Client__c');
        var selectObj = component.get('v.selectObj');
        var searchFields = [];
        searchFields.push({'Start Date' : startDate});
        searchFields.push({'End Date' : endDate});
        searchFields.push({'Vendor' : selectVendor});
        searchFields.push({'Client' : selectClient});
        searchFields.push({'Item Type' : selectObj});
        var skiploop = false;
        try {
            Object.keys(searchFields).forEach(function(key) {
                var innerMapObject =searchFields[key];
                Object.keys(innerMapObject).forEach(function(label) {
                    var value = innerMapObject[label];
                    if(value == '' || value == null) {
                        // 24.08.09 수정
                        // helper.showToast(component, 'error', "Error message: " + label + ' is empty.');
                        helper.showToast(component, 'warning', "Warning message: " + label + ' is empty.');
                        skiploop = true;
                    }
                });
                if(skiploop) {
                    throw BreakError;
                }
            })
            let jsonParam = JSON.stringify(searchFields);
            component.set('v.isLoading', true);
            helper.fetchData(component, helper, 'getSearchData', {
                jsonParam: jsonParam,isOrderBy:isOrderBy
            }).then($A.getCallback(function(res) {

                if (!$A.util.isEmpty(res)) {
                    component.set('v.mediaPlanList', res.objList);

                    let objList = res.objList;
                    let fieldList = res.fieldList;

                    var columsArray = [];
                    for (const element of fieldList) {
                        var fieldTypeSet = '';
                        var singleColums;

                        if(element.fieldName == 'FM_ClientDetail__c') {
                            singleColums = {
                                label: element.label, fieldName: element.fieldName, type: 'url', sortable: true,
                                typeAttributes: {label: { fieldName: 'FM_ClientName__c' }, target : '_blank'}
                            }
                        } else if(element.fieldName == 'FM_MediaDetail__c') {
                            singleColums = {
                                label: element.label, fieldName: element.fieldName, type: 'url', sortable: true,
                                typeAttributes: {label: { fieldName: 'FM_MediaName__c' }, target : '_blank'}
                            }
                        } else if(element.fieldName == 'FM_VendorDetail__c') {
                            singleColums = {
                                label: element.label, fieldName: element.fieldName, type: 'url', sortable: true,
                                typeAttributes: {label: { fieldName: 'FM_VendorName__c' }, target : '_blank'}
                            }
                        } else {
                            singleColums = {
                                label: element.label, fieldName: element.fieldName, type: element.fieldType, sortable: true
                            }
                        }
                        columsArray.push(singleColums);
                    }

                    component.set('v.fieldList', columsArray);
                    // Category(file 목록) 순서 정렬
                    if (objList.length > 0) {
                        component.set('v.objList', objList);
                    } else {
                        component.set('v.objList', []);
                    }

                }
                component.set('v.isLoading', false);

            })).catch($A.getCallback(function(error) {
                console.error(error);
                component.set('v.isLoading', false);
            }))
        } catch(err) {
            if(err !== BreakError) throw err;
        }
    },

    handleUploadFinished: function(component, event, helper) {
        //let recordId = component.get('v.recordId');
        let uploadedFiles = event.getParam("files");
        let targetId = event.getSource().get('v.name');
        targetId = targetId.split('_')[1];

        if (!$A.util.isEmpty(uploadedFiles)) {
            helper.fetchData(component, helper, 'updateContentVersion', {
                files: uploadedFiles
            }).then($A.getCallback(function(res) {

                const params = {"planDetails": component.get('v.AttachedPlanDetails')};
                return helper.fetchData(component, helper, 'getIOFiles', params);

            })).then($A.getCallback(function(res) {
                if (!$A.util.isEmpty(res)) {
                    let fileInfoList = res;
                    component.set('v.fileList',fileInfoList);
                }
            })).catch($A.getCallback(function(error) {
                console.error(error);
            }));
        }
    },

    openFileView: function(component, event, helper) {

        let documentId = event.getSource().get('v.name');

        $A.get('e.lightning:openFiles').fire({
            recordIds: [documentId]
        });
    },

    handleDelete : function(component, event, helper) {
        let documentId = event.getSource().get('v.value');
        let param = {
            documentId: documentId,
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

        helper.createModal(component, '삭제 하시겠습니까?', param, btnInfo, 'Delete', '', function() {});
    },

    handleConfirm: function(component, event, helper) {
        let params = event.getParams('param');
        if (!$A.util.isEmpty(params)) {
            let isConfirm = params.isConfirm;
            let param = params.param;
            let actionType = params.actionType;
            let fromGlobalId = params.globalId;
            if (actionType === 'delete') component.deleteAction(param, fromGlobalId);
        }
    },


    deleteTarget: function(component, event, helper) {
        let param = event.getParam('arguments').delParam;
        let fromGlobalId = event.getParam('arguments').globalId;
        let documentId = param.documentId;

        if (fromGlobalId === component.getGlobalId()) {
            helper.fetchData(component, helper, 'deleteContent', {
                content: documentId
            }).then($A.getCallback(function(res) {
                if (!$A.util.isEmpty(res)) {
                    if (res.status === 'SUCCESS') {
                        helper.showToast(component, 'success', "It has been deleted.");
                    }
                }
                const params = {"planDetails": component.get('v.AttachedPlanDetails')};
                return helper.fetchData(component, helper, 'getIOFiles', params);
            })).then($A.getCallback(function(res) {
                if (!$A.util.isEmpty(res)) {
                    let fileInfoList = res;
                    component.set('v.fileList',fileInfoList);
                }
            })).catch($A.getCallback(function(error) {
                console.error(error);
            }));
        } else {
            console.log('component id differ');
        }
    },


    handleSave : function(component, event, helper) {
        let targetId = event.getSource().get('v.value');
        targetId = targetId.split('_')[1];

        var planDetails = component.get('v.AttachedPlanDetails');
        planDetails.forEach(function (plan) {
            if(plan.IO__c == targetId) {
                if (!/^[^|]*$/.test(plan.IO__r.Description__c)) {
                    // 24.08.09 수정
                    // helper.showToast(component, 'error', 'You cannot include the | symbol in the Media Plan Detail Remark.');
                    helper.showToast(component, 'warning', 'You cannot include the | symbol in the Media Plan Detail Remark.');
                    return;
                }
                helper.fetchData(component, helper, 'saveDescription', {
                    IOId : plan.IO__c,
                    description : plan.IO__r.Description__c
                }).then($A.getCallback(function(res) {
                    if (!$A.util.isEmpty(res)) {
                        helper.showToast(component, 'success', "It has been saved.");
                    }
                })).catch($A.getCallback(function(error) {
                    console.error(error);
                }));
            }
        });
    },

    handleChange : function(component, event, helper){
        var changeValue = component.get('v.selectOptionIO');
        if(changeValue == 'Has IO'){
            component.set('v.isReadOnly',false);
        }else{
            component.set('v.isReadOnly', true);
            component.set('v.selectIOStatus', 'ALL')
        }
    },

    handleCampaignSort : function(component, event, helper){
        var sortCam = component.get('v.sortCampaign');
        var mpList = component.get('v.mediaPlanList');
        if(sortCam){
            component.set('v.sortCampaign', false);
            mpList.sort(function(a, b){
                return b.Campaign__r.Name.localeCompare(a.Campaign__r.Name);
            });
            component.set('v.mediaPlanList',mpList);
        }else{
            component.set('v.sortCampaign', true);
            mpList.sort(function(a, b){
                return a.Campaign__r.Name.localeCompare(b.Campaign__r.Name);
            });
            component.set('v.mediaPlanList',mpList);
        }
    },

    handleProductSort : function(component, event, helper){
        var sortCam = component.get('v.sortProduct');
        var mpList = component.get('v.mediaPlanList');
        if(sortCam){
            component.set('v.sortProduct', false);
            mpList.sort(function(a, b){
                return b.Product__r.Name.localeCompare(a.Product__r.Name);
            });
            component.set('v.mediaPlanList',mpList);
        }else{
            component.set('v.sortProduct', true);
            mpList.sort(function(a, b){
                return a.Product__r.Name.localeCompare(b.Product__r.Name);
            });
            component.set('v.mediaPlanList',mpList);
        }
    },


    handleClientSort : function(component, event, helper){
        var sortCam = component.get('v.sortClient');
        var mpList = component.get('v.mediaPlanList');
        if(sortCam){
            component.set('v.sortClient', false);
            mpList.sort(function(a, b){
                return b.Client__r.Name.localeCompare(a.Client__r.Name);
            });
            component.set('v.mediaPlanList',mpList);
        }else{
            component.set('v.sortClient', true);
            mpList.sort(function(a, b){
                return a.Client__r.Name.localeCompare(b.Client__r.Name);
            });
            component.set('v.mediaPlanList',mpList);
        }
    },

    handleMediaTypeSort : function(component, event, helper){
        var sortCam = component.get('v.sortMediaType');
        var mpList = component.get('v.mediaPlanList');
        if(sortCam){
            component.set('v.sortMediaType', false);
            mpList.sort(function(a, b){
                return b.MediaType__c.localeCompare(a.MediaType__c);
            });
            component.set('v.mediaPlanList',mpList);
        }else{
            component.set('v.sortMediaType', true);
            mpList.sort(function(a, b){
                return a.MediaType__c.localeCompare(b.MediaType__c);
            });
            component.set('v.mediaPlanList',mpList);
        }
    },

    handleMediaSort : function(component, event, helper){
        var sortCam = component.get('v.sortMedia');
        var mpList = component.get('v.mediaPlanList');
        if(sortCam){
            component.set('v.sortMedia', false);
            mpList.sort(function(a, b){
                return b.Media__r.Name.localeCompare(a.Media__r.Name);
            });
            component.set('v.mediaPlanList',mpList);
        }else{
            component.set('v.sortMedia', true);
            mpList.sort(function(a, b){
                return a.Media__r.Name.localeCompare(b.Media__r.Name);
            });
            component.set('v.mediaPlanList',mpList);
        }
    },

    handleVendorSort : function(component, event, helper){
        var sortCam = component.get('v.sortVendor');
        var mpList = component.get('v.mediaPlanList');
        if(sortCam){
            component.set('v.sortVendor', false);
            mpList.sort(function(a, b){
                return b.Vendor__r.Name.localeCompare(a.Vendor__r.Name);
            });
            component.set('v.mediaPlanList',mpList);
        }else{
            component.set('v.sortVendor', true);
            mpList.sort(function(a, b){
                return a.Vendor__r.Name.localeCompare(b.Vendor__r.Name);
            });
            component.set('v.mediaPlanList',mpList);
        }
    },

    handleStartDateSort : function(component, event, helper){
        var sortCam = component.get('v.sortStartDate');
        var mpList = component.get('v.mediaPlanList');
        if(sortCam){
            component.set('v.sortStartDate', false);
            mpList.sort(function(a, b){
                return b.StartDate__c.localeCompare(a.StartDate__c);
            });
            component.set('v.mediaPlanList',mpList);
        }else{
            component.set('v.sortStartDate', true);
            mpList.sort(function(a, b){
                return a.StartDate__c.localeCompare(b.StartDate__c);
            });
            component.set('v.mediaPlanList',mpList);
        }
    },

    handleEndDateSort : function(component, event, helper){
        var sortCam = component.get('v.sortEndDate');
        var mpList = component.get('v.mediaPlanList');
        if(sortCam){
            component.set('v.sortEndDate', false);
            mpList.sort(function(a, b){
                return b.EndDate__c.localeCompare(a.EndDate__c);
            });
            component.set('v.mediaPlanList',mpList);
        }else{
            component.set('v.sortEndDate', true);
            mpList.sort(function(a, b){
                return a.EndDate__c.localeCompare(b.EndDate__c);
            });
            component.set('v.mediaPlanList',mpList);
        }
    },

    handleLookupClear: function(component, event, helper){
        component.find('vendorLookup').clearData();
    },

    doSorting : function(component, event, helper){        
        let sortList = component.get('v.sortList');
        sortList.push(
            {'label':'Campaign', 'value':'Campaign__r.Name'},
            {'label':'Product', 'value':'Product__r.Name'},
            {'label':'Client', 'value':'Client__r.Name'},
            {'label':'Media Type', 'value':'MediaType__c'},
            {'label':'Subtype', 'value':'MediaSubtype__c'},
            {'label':'Media', 'value':'Media__r.Name'},
            {'label':'Vendor', 'value':'Vendor__r.Name'},
            {'label':'Start Date', 'value':'StartDate__c'},
            {'label':'End Date', 'value':'EndDate__c'},
            {'label':'Status', 'value':'Status__c'},
            {'label':'Estimate', 'value':'Estimate__r.Name'},
            {'label':'Gross Cost', 'value':'GrossCost__c'},
            {'label':'MC', 'value':'MC__c'},
            {'label':'Media Net', 'value':'MediaNet__c'},
            {'label':'AC Type', 'value':'ACType__c'},
            {'label':'AC', 'value':'AC__c'},
            {'label':'Agency Commission', 'value':'AgencyCommission__c'},
            {'label':'Client Cost', 'value':'CTC__c'}            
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
        helper.doInit(component,event,helper);
    }, 

    handleExpand : function(component, event, helper) {
        var expandValue = component.get("v.expandALL");        
        
        let mediaPlanList = component.get("v.mediaPlanList");
        if ($A.util.isEmpty(mediaPlanList)) {
            return;
        }

        if (expandValue) {
            for (let plan of mediaPlanList) {

                plan.Detailopen = false;
            }            
            
        } else {
            for (let plan of mediaPlanList) {
                plan.Detailopen = true;
            }            
        }
        
        component.set("v.mediaPlanList", mediaPlanList);
    },
})