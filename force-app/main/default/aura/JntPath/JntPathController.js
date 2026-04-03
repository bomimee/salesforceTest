({
    doSetCuurPathIdx: function(component, event, helper) {
        var pathOptions = component.get("v.pathOptions");
        var currPathVal = component.get("v.currPathVal");
        if ($A.util.isEmpty(pathOptions) || $A.util.isEmpty(currPathVal)) {
            component.set("v.cuurPathIdx", 0);
            return;
        }
        var cuurPathIdx = 0;
        for (var pathOption of pathOptions) {
            if (currPathVal == pathOption) {
                break;
            }
            cuurPathIdx++;
        }
        component.set("v.cuurPathIdx", cuurPathIdx);
    }
})