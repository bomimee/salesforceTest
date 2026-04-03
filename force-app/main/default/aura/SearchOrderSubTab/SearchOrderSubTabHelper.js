({
    fetchData: function(component, method, param) {
        return new Promise($A.getCallback(function(resolve, reject) {
            try {
                let action = component.get('c.' + method);
                if(param != undefined)  {
                    action.setParams(param);
                }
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
    searchPlan : function(component) {
        const that = this;

        // custom sort 이후 사용 => 2025.12.24 변경 component.get 으로 직접 사용
        // let isOrderBy = '';

        console.log('searchPlan console log start');
        console.log(component.get("v.seaConMediaTypeObj").Name == undefined ? '' : component.get("v.seaConMediaTypeObj").Name);

        const params = {
            "searchType": component.get("v.seaConSearchType"),
            "mediaPlanNo": component.get("v.seaConMediaPlanNo"),
            "mediaPlanStatus": component.get("v.seaConMediaPlanStatus"),
            "mediaPlanDetailNo": component.get("v.seaConMediaPlanDetailNo"),
            "mediaPlanDetailStatus": component.get("v.seaConMediaPlanDetailStatus"),
            "mediaType": component.get("v.seaConMediaTypeObj").Name == undefined ? '' : component.get("v.seaConMediaTypeObj").Name,
            "startDate": component.get("v.seaConStartDate"),
            "endDate": component.get("v.seaConEndDate"),
            "campaignObj": component.get("v.seaConCampaignObj"),
            
            "mediaPlanObj": component.get("v.seaConMediaPlanObj"),
            // 2026.01.05 수정 기존 seaConMediaPlanObj 에 정보를 전부 넣어서 가는 방식에서 따로 보내는걸로 수정
            // "mediaPlanObj": component.get("v.seaConMediaPlanObj"),

            'isOrderBy':component.get("v.isOrderBy")
        };
        
        console.log('params : ', JSON.stringify(params));
        
        that.fetchData(component, 'getMediaPlans', params)
        .then($A.getCallback(function(response) {
            console.log('getMediaPlans response : ', JSON.stringify(response));
            let searchEvt = component.getEvent("searchEvent");
            searchEvt.setParams({ "variables": response });
            searchEvt.fire();
            component.set("v.isLoaded", true);
        })).catch(function(error){
            $A.log("callback error", error);
            component.set("v.isLoaded", true);
            console.error(error);
		})
    },
})