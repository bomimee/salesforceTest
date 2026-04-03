({
    setMessageDisplay : function(component, event, helper) {
        var chatterMessage = component.find("chatterMessage");

        var action = component.get("c.getCampaignURL");
        action.setParams({
            campaignId : component.get("v.campaignId"),
            campaignRType: component.get('v.campaignRType'),
            estimateId : component.get("v.estimateId")
        });

        action.setCallback(this, function(response){
            if (response.getState() == "SUCCESS") {
                var textMessage = response.getReturnValue();
                chatterMessage.set("v.value", textMessage);
            }
            component.set("v.isOpenSentMessage", true);
        });
        $A.enqueueAction(action);
    },
    doSentMessageToChatter : function(component, event, helper) {
        var action = component.get("c.sentMessagetToChatter");

        if ($A.util.isEmpty(component.get("v.campaignObj.OwnerId"))) {
            // 24.08.09 수정
            // helper.showMessage("Please select USER.","error");
            helper.showMessage("Please select USER.","warning");
            return;
        }
        
        action.setParams({
            "textBody" : component.find("chatterMessage").get("v.value"),
            "toUserId" : component.get("v.campaignObj.OwnerId")
        });
        action.setCallback(this, function(response){
            if (response.getState() == "SUCCESS") {
                helper.showMessage("SUCCESS.","Success");
                component.set("v.isOpenSentMessage", false);
            } else {
                helper.showMessage("ERROR.","error");
            }
            
        });
        $A.enqueueAction(action);
    }
})