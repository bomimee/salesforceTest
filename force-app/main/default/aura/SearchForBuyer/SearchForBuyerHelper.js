/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 2024-08-09
 * @last modified by  : chungwoo.lee@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   03-19-2024   geonsang.park@sobetec.com   Initial Version
**/
({
    
    fetchData: function(component, helper, method, param) {
        return new Promise($A.getCallback(function(resolve, reject) {
            try {
                let action = component.get('c.' + method);
                if(param != undefined)  {
                    action.setParams(param);
                }
                //action.setParams(param);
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
            } catch (ex) {
                $A.log("callback error", ex);
                console.error(ex);
            }
        }));
    },
    showToast : function(component, type, message) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            title : '',
            message: message,
            duration:' 3000',
            key: 'info_alt',
            type: type,
            mode: 'pester'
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
    setIOIds : function(component, event, helper) {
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
                            console.log('planDetail ID ', planDetail.Id);
                            IOIds += planDetail.IO__c + ',';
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
    createModal: function(component, modalComent, param, buttonInfo, header, cssClass, callbackFunction) {
        $A.createComponents([
            ['c:FileUploadConfirmModal', {
                coments: modalComent,
                param: param,
                fromComponentId: component.getGlobalId()
            }],
            ['c:ModalFooter', {}]
        ], function(components, status, error) {
            if (status === "SUCCESS") {
                let modalBody = components[0];
                let modalFooter = components[1];
                modalFooter.createButton(modalBody, buttonInfo);

                component.find('overlayLib').showCustomModal({
                    header: header,
                    body: modalBody,
                    footer: modalFooter,
                    showCloseButton: true,
                    cssClass: cssClass,
                    closeCallback: callbackFunction
                });
            }
        });
    },
    getRowsPerPage: function(component){
        const that = this;
        let param = {key : component.get('v.target')};
        that.fetchData(component, that, 'getRowsPerPageFromKey', param)
        .then($A.getCallback(function(response) {
            component.set('v.pageRows', response);
        }))
    },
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
                component.set('v.mediaPlanList', res.objList);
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
    
})