({
    openModal : function(component, event, helper) {
        component.set("v.isOpen", true);
        component.set("v.isLoading", true);
        console.log(JSON.stringify(component.get("v.records")));
        var selectedRecords =[];
        var records = component.get("v.records");

        var campaignIds = [];
        for (var i = 0; i < records.length; i++) {
            if(records[i].selected){
                records[i].selected = false;
                selectedRecords.push(records[i]);
                campaignIds.push(records[i].campaignId);
            }
        }

        if(selectedRecords.length == 0){
            component.set("v.isLoading", false);
            component.set("v.isOpen", false);
            const toast = $A.get("e.force:showToast");
            toast.setParams({
                title: "No Campaign Selected",
                message: "Please select one or more Campaigns before changing the owner.",
                type: "warning"
            });
            toast.fire();
            return;
        }

        component.set('v.selectedCampaignIds', campaignIds);
        component.set('v.selectedRecords', selectedRecords);
        helper.getUnifiedTable(component);
        console.log(JSON.stringify(component.get("v.selectedRecords")));        
        console.log(JSON.stringify(component.get("v.selectedCampaignIds")));  
        component.set("v.isLoading", false);
    },

    closeModal : function(component, event, helper) {        
        let evt = component.getEvent("sendClose");        
        evt.setParams({
            "message" : "close Modal"
        });
        evt.fire();  
        component.set("v.isOpen", false);
    },

    handleConfirm : function(component, event, helper) {
        component.set("v.isLoading", true);
        // TODO: 확인 버튼 클릭 시 로직 작성
        // 예: 서버 호출, 토스트, 값 저장 등

        // 일단은 모달만 닫도록 처리
        console.log('handleConfirm');
        helper.updateOwner(component);        
        component.set("v.isLoading", false);
        component.set("v.isOpen", false);
    },

    handleValue: function(component, event, helper) {        
        var msg = event.getParam("message");
        component.set('v.changeOwnerId', msg);
        console.log(JSON.stringify(msg));
    },

    handleSelectCampaign : function(component, event, helper) {
        console.log('handleSelectCampaign');
        var selectedId = event.target.value;
        var currentSelectedId = component.get("v.selectedCampaignId");
        console.log(selectedId);
        console.log(currentSelectedId);
        // 같은 캠페인을 다시 클릭하면 접기(toggle) 기능
        if (currentSelectedId === selectedId) {
            component.set("v.selectedCampaignId", null);
            component.set("v.selectedCampaign", null);
            return;
        }

        var list = component.get("v.mediaPlanList");
        console.log('list', JSON.stringify(list));
        var selectedCampaign = null;

        for (var i = 0; i < list.length; i++) {
            console.log('list[i].CampaignId', list[i].Id);
            console.log('selectedId', selectedId);
            if (list[i].Id === selectedId) {
                selectedCampaign = list[i];
                break;
            }
        }
        console.log(JSON.stringify(selectedId));
        console.log(JSON.stringify(selectedCampaign));
        component.set("v.selectedCampaignId", selectedId);
        component.set("v.selectedCampaign", selectedCampaign);
    }


})