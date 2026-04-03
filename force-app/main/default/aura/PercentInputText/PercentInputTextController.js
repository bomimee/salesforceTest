/**
 * @description       :
 * @author            : geonsang.park@sobetec.com
 * @group             :
 * @last modified on  : 02-13-2024
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   02-13-2024   geonsang.park@sobetec.com   Initial Version
**/
({
    // onBlurText : function(component, event, helper) {
    //     let percentNum = event.getSource().get("v.value");
    //     if ($A.util.isEmpty(percentNum)) {
    //         component.set("v.value", percentNum);
    //     } else {
    //         // Percent Format
    //         percentNum = percentNum.toString().replace(/[,\s%％]/g, "");

    //         let formatNum = component.get("v.formatNum");
    //         console.log('formatNum:::', formatNum);
    //         if (formatNum != 0) {
    //             percentNum = Math.round(percentNum * formatNum) / formatNum;
    //         } else {
    //             percentNum = Math.round(percentNum);
    //         }
    //         console.log('percentNum:::', percentNum);

    //         if (percentNum != undefined && !isNaN(percentNum)) {
    //             event.getSource().set("v.value", percentNum);
    //             component.set("v.value", percentNum);
    //         }
    //     }

    //     let changeEvent = component.getEvent('change');
    //     if (!$A.util.isEmpty(changeEvent)) {
    //         changeEvent.fire();
    //     }
    // },

    onBlurText : function(component, event, helper) {
        let percentNum = event.getSource().get("v.value");
        if ($A.util.isEmpty(percentNum)) {
            component.set("v.value", percentNum);
        } else {
            percentNum = percentNum.toString().replace(/[,\s%％]/g, "");
            percentNum = parseFloat(percentNum);

            if (percentNum != undefined && !isNaN(percentNum)) {
                percentNum = parseFloat(percentNum.toFixed(13));
                event.getSource().set("v.value", percentNum);
                component.set("v.value", percentNum);
            }
        }

        let changeEvent = component.getEvent('change');
        if (!$A.util.isEmpty(changeEvent)) {
            changeEvent.fire();
        }
    },

    onFocusText : function(component, event, helper) {
        let percentNum = event.getSource().get("v.value");
        if ($A.util.isEmpty(percentNum)) {
            return;
        }
        // Percent Format
        percentNum = percentNum.toString().replace(/[,\s%％]/g, "");
        event.getSource().set("v.value", percentNum);
    }
})