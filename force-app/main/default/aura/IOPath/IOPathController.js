({
    // init : function(component, event, helper) {

    //     var ioStatusList = component.get("v.pathOptions");

    //     var ioObjValue={
    //         'sobjectType' : 'IO__c',
    //         'Status__c' : ioStatusList[0]
    //     };

    //     component.set("v.ioObj", ioObjValue);

    // }
    init: function(component, event, helper) {
        // $A.get('e.force:refreshView').fire();
        var recordId = component.get("v.recordId");

        var action = component.get("c.getIoInfoByIoId");
        action.setParams({ ioId: recordId });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var ioObjList = response.getReturnValue();
                if (ioObjList && ioObjList.length > 0) {
                    var ioObj = ioObjList[0];
                    
                    var ioStatus = ioObj.Status__c;
                    component.set("v.ioObj", ioObj);
                    // $A.get('e.force:refreshView').fire();
                    
                    var jntPathCmp = component.find("jntPathCmp");
                    if (jntPathCmp) {
                        jntPathCmp.setCurrPathVal(ioStatus);
                        // $A.get('e.force:refreshView').fire();
                    }
                }
            } else {
                console.error("Error fetching IO record: ", response.getError());
            }
        });
        $A.enqueueAction(action);
        // $A.get('e.force:refreshView').fire();
    }
})