({
    handleUpdated : function(component, event, helper) {
        var eventParams = event.getParams();
        
        console.log(' handleUpdated - recordId ::: ' + component.get('v.recordId'));
        console.log(' handleUpdated - recordObj ::: ' + component.get('v.recordObj'));
        console.log(' handleUpdated - recordError ::: ' + component.get('v.recordError'));

        if(eventParams.changeType === "LOADED") {
            console.log(' handleUpdated - LOADED ::: ' + eventParams.changeType);
        } else if(eventParams.changeType === "ERROR") {
            console.log(' handleUpdated - ERROR ::: ' + eventParams.changeType);
        }
    },
})