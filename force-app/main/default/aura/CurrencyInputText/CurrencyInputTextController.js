/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 02-28-2024
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   02-13-2024   geonsang.park@sobetec.com   Initial Version
**/
({
    doInit: function(component) {
        let currencyText = component.get("v.value");
        if (currencyText != undefined && !isNaN(currencyText)) {
            if (component.get("v.markView")) {
                let krw = new Intl.NumberFormat("ko-KR", { style: 'currency', currency: 'KRW' });
                component.set("v.valueText", krw.format(Number(currencyText)));
            } else {
                var krw = new Intl.NumberFormat();
                component.set("v.valueText", krw.format(currencyText));
            }
        }
    },
    onBlurText : function(component, event, helper) {
        let currencyText = event.getSource().get("v.value");

        if ($A.util.isEmpty(currencyText)) {
            component.set("v.value", null);
        } else {
            // 通貨のフォマット
            currencyText = currencyText.toString().replace(/[,\s₩$€]/g, "");

            if (currencyText != undefined && !isNaN(currencyText)) {

                if (component.get("v.markView")) {
                    let krw = new Intl.NumberFormat("ko-KR", { style: 'currency', currency: 'KRW' });
                    currencyText = Math.round(Number(currencyText));
                    event.getSource().set("v.value", krw.format(currencyText));
                } else {
                    var krw = new Intl.NumberFormat();

                    if (currencyText.indexOf(".") > 0) {
                        currencyText = Math.round(currencyText * 100) / 100;
                    }
                    event.getSource().set("v.value", krw.format(currencyText));
                }

                component.set("v.value", currencyText);
            }
        }

        var changeEvent = component.getEvent('change');
        if (!$A.util.isEmpty(changeEvent)) {
            changeEvent.fire();
        }
    },
    onFocusText : function(component, event, helper) {
        let currencyText = event.getSource().get("v.value");
        if ($A.util.isEmpty(currencyText)) {
            return;
        }
        
        // 通貨のフォマット
        currencyText = currencyText.toString().replace(/[₩$€]/g, "");        
        // if(currencyText == '0'){
        //     currencyText = '';
        // }
        event.getSource().set("v.value", currencyText);

    },
    changeValue : function(component, event, helper) {
        let currencyText = event.getSource().get("v.value");
        if (currencyText != undefined && !isNaN(currencyText)) {
            if (component.get("v.markView")) {
                let krw = new Intl.NumberFormat("ko-KR", { style: 'currency', currency: 'KRW' });
                component.set("v.valueText", krw.format(Number(currencyText)));
            } else {
                let krw = new Intl.NumberFormat();
                component.set("v.valueText", krw.format(currencyText));
            }
        } else {
            component.set("v.valueText", '');
        }
    }
})