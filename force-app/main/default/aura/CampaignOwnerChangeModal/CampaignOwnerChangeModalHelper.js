({
    callApex : function(component, methodName, params, callback) {
        console.log('callApex');
        // methodName: 'getAccounts', 'saveAccount' 등 Apex 메소드 이름
        let action = component.get('c.' + methodName);

        if (params) {
            action.setParams(params);
        }

        action.setCallback(this, function(response) {
            let state = response.getState();

            if (state === 'SUCCESS') {
                if (callback) {
                    callback(response.getReturnValue());
                }
            } else if (state === 'ERROR') {
                let errors = response.getError();
                console.error(errors);
                // 필요 시 공통 에러 처리 로직
                // 예: toast 호출
            }
        });

        $A.enqueueAction(action);
    },

    // 예: 계정 목록 조회
    updateOwner : function(component) {
        console.log('updateOwner');
        let recordIds = component.get('v.selectedCampaignIds');
        let userId = component.get('v.changeOwnerId');
        console.log('recordIds', recordIds);
        this.callApex(
            component,
            'updateOwner',                // Apex 메소드명
            { "recordIds" : recordIds,
                "userId" : userId
            },          // 파라미터
            function(result) {            // 콜백
                console.log(result);
                console.log(result.status);
                console.log(result.message);
                let toastEvent = $A.get("e.force:showToast");
                if(result.status = 'success'){
                    if (toastEvent) {
                        toastEvent.setParams({
                            title   : "성공",
                            message : "정상적으로 처리되었습니다.",
                            type    : "success",
                            mode    : "dismissible" // 또는 'sticky'
                        });
                        toastEvent.fire();
                    }
                }else{
                    if (toastEvent) {
                        toastEvent.setParams({
                            title   : "실패",
                            message : result.message,
                            type    : "error",
                            mode    : "dismissible" // 또는 'sticky'
                        });
                        toastEvent.fire();
                    }
                }
                
            }
        );
    },

    getUnifiedTable : function(component) {
        console.log('getUnifiedTable');
        let records = component.get('v.records');
        let userId = component.get('v.changeOwnerId');
        this.callApex(
            component,
            'getUnifiedTable',                // Apex 메소드명
            { "records" : records
            },          // 파라미터
            function(result) {            // 콜백
                component.set('v.mediaPlanList', result);
            }
        );
    }

})