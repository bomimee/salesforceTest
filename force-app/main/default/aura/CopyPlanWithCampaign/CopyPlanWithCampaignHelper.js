({
    // Default ==================================================================================

    /* ===========================
     * Apex 호출 공통 함수
     * =========================== */
    apexCall: function(component, event, helper, methodName, params) {
        return new Promise($A.getCallback((resolve, reject) => {
            // 1. Apex Controller 메서드 가져오기
            const action = component.get('c.' + methodName);
            if(!action) {
                // 메서드 미발견 시 즉시 reject
                return reject({
                    state: 'ERROR',
                    errors: [{ message: `Apex method not found: ${methodName}` }]
                });
            }

            // 2. 서버 호출 파라미터 설정 (있을 때만)
            if (params) action.setParams(params);

            // 3. 콜백 등록 
            action.setCallback(this, response => {
                const state = response.getState();

                if(state === 'SUCCESS') {
                    // 정상 응답 → resolve로 결과 반환
                    resolve({
                        c: component,
                        h: helper,
                        r: response.getReturnValue(),
                        state: state
                    });
                }else {
                    // 오류 발생 → reject 호출
                    const errors = response.getError();
                    console.error(`[apexCall] ${methodName}`, errors);
                    reject({ state, errors });
                }
            });

            // 4. 서버 요청 실행
            $A.enqueueAction(action);
        }));
    },

    /* ===========================
     * 토스트 메시지 표시
     * ===========================
     * - mode: 'dismissible' → 사용자가 닫을 수 있음
     * - duration: ms 단위 노출 시간
     */
    toast: function(title, message, type) {
        const evt = $A.get('e.force:showToast');
        evt.setParams({
            title,
            message,
            type,
            mode: 'dismissible',
            duration: 10000
        });
        evt.fire();
    },

    /* ===========================
     * 모달 닫기
     * =========================== */
    closeModal: function(component) {
        var CopyPlanWithCampaignEvent = component.getEvent("copyMediaPlanWithCampaignEvent");

        CopyPlanWithCampaignEvent.setParams({
            "mediaPlanList": [],
        });
        CopyPlanWithCampaignEvent.fire();
    },

    /* ===========================
     * 화면 새로고침
     * =========================== */
    refreshView: function() {
        $A.get('e.force:refreshView').fire();
    },

    // ===========================
    // 표준 에러 파서
    // ===========================
    parseError: function(error, fallback) {
        var defaultMsg = fallback || 'An unexpected error occurred. Please contact your administrator.';

        try {
            if(error && error.errors && error.errors.length && error.errors[0] && error.errors[0].message) {
                return error.errors[0].message;
            }
            if(error && error.body && error.body.message) {
                return error.body.message;
            }
            if(error && error.message) {
                return error.message;
            }
            return defaultMsg;
        } catch (e) {
            return defaultMsg;
        }
    },

    // ===========================
    // 표준 에러 핸들러
    // ===========================
    handleError: function(context, error, options) {
        options = options || {};
        var after = options.after;
        var message = this.parseError(error);

        console.error('[' + context + ']', JSON.stringify(error, null, 2));
        this.toast('Error', message, 'error');

        if(typeof after === 'function') {
            after();
        }
    },

    // =========================================================================================
    // Additional ==============================================================================
    // =========================================================================================
    runSearch: function(component, helper) {
        const term = (component.get('v.campaignName') || '');
        component.set('v.hasSearched', true);

        // if(!term) {
        //     component.set('v.rows', []);
        //     return;
        // }

        component.set('v.isLoading', true);
        helper.apexCall(component, null, helper, 'searchCampaignName', { 
            campaignName: term, 
            originCampaignId : component.get('v.originCampaignId')
        })
        .then($A.getCallback(function(result) {
            var r = result.r;
            console.log('searchCampaignName result:', r);

            const list = (r && r.resultMap && r.resultMap.campaigns) || [];
            const rows = list.map(d => Object.assign({}, d, {
                CreatedDateLocal : d.CreatedDate,
                ProductName : d.Product__r.Name,
                OwnerName   : d.Owner.Name,
            }));

            component.set('v.rows', rows);
        }))
        .catch(error => {
            helper.toast('Run Search Error', error, 'error');
        })
        .finally($A.getCallback(() => {
            component.set('v.isLoading', false);
        }));
    },

    goNextPage: function (component, helper) {
        const selected = component.get('v.selectedRows') || [];
        const campaignId    = selected[0].Id;

        console.log('campaignId : ' + campaignId);
        
        helper.apexCall(component, null, helper, 'getMediaPlanList', {"campaignId": campaignId})
            .then($A.getCallback(function(result) {
                var r = result.r;

                if (r.length > 0){
                    
                    console.log('searchCampaignName result:', r);

                    const rows = r.map(d => Object.assign({}, d, {
                        ProductName : d.Product__r.Name,
                        MediaName   : d.Media__r.Name,
                        VendorName  : d.Vendor__r.Name,
                        MCView      : d.MC__c / 100,
                        ACView      : d.AC__c / 100,
                        PartnerView : d.Partner__c / 100,
                    }));

                    component.set('v.mediaPlanRows', rows);
                    component.set('v.isNextPage', true);

                    

                    var nextBtn     = component.find('nextBtn'),
                        prevBtn     = component.find('prevBtn'),
                        saveBtn		= component.find('saveBtn');

                    $A.util.addClass(nextBtn, 'hideCls'); 
                    $A.util.removeClass(prevBtn, 'hideCls'); 
                    $A.util.removeClass(saveBtn, 'hideCls'); 
                }else{
                    helper.toast('Error', "No Exist Media Plan", 'error');
                }
            }))
    },
    goPrevPage: function (component, helper) {
        component.set('v.isLoading', true);

        component.set('v.selectedRows', []);
        component.set('v.mediaPlanRows', []);
        component.set('v.isNextPage', false);
        component.set('v.hasSearched', true);
        
        var nextBtn     = component.find('nextBtn'),
            prevBtn     = component.find('prevBtn'),
            saveBtn		= component.find('saveBtn');

        $A.util.removeClass(nextBtn, 'hideCls'); 
        $A.util.addClass(prevBtn, 'hideCls'); 
        $A.util.addClass(saveBtn, 'hideCls'); 

        component.set('v.selectedMediaPlanRowsCount', 0);

        component.set('v.isLoading', false);
    },

    saveSelectedMediaPlanList: function (component, helper) {
        const selected = component.get('v.selectedMediaPlanRows') || [];

        if (selected.length > 0) {
            var copyPlanWithCampaignEvent = component.getEvent("copyMediaPlanWithCampaignEvent");

            copyPlanWithCampaignEvent.setParams({
                "mediaPlanList": selected,
            });
            copyPlanWithCampaignEvent.fire();
        }else{
            helper.toast('Error', "Please Select Row", 'error');
        }
    }
})