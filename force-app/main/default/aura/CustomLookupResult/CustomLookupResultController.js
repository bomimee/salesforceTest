({    
    doInit: function(component) {
        var typeSObject = component.get("v.objectResType");
        var additionalCondition = component.get("v.additionalCondition");
        var fullName = '';
        var lowerCaseFullName = '';
        var additionalInfo = '';
        var lowerCaseAdditionalInfo = '';
        var lowerCaseMach = '';
        var matchPart = '';

        console.log('typeSObject : ' + typeSObject);
        console.log('additionalCondition : ' + additionalCondition);
        

        if (typeSObject.toLowerCase() == 'case') {
            fullName = component.get("v.lookUpItem.CaseNumber");
            matchPart = component.get("v.matchString");
        } else if (typeSObject.toLowerCase() == 'contract') {
            fullName = component.get("v.lookUpItem.ContractNumber");
            matchPart = component.get("v.matchString");
        } else if (typeSObject.toLowerCase() == 'order') {
            fullName = component.get("v.lookUpItem.OrderNumber");
            matchPart = component.get("v.matchString");
        } else if (typeSObject.toLowerCase() == 'orderitem') {
            fullName = component.get("v.lookUpItem.OrderItemNumber");
            matchPart = component.get("v.matchString");
        } else if (typeSObject.toLowerCase() == 'mediaplan__c') {
            switch (additionalCondition) {
                case 'MediaPlan-MediaType':
                    fullName = component.get("v.lookUpItem.MediaType__c");
                    matchPart = component.get("v.matchString");
                    break;
                case 'MediaPlan-Media':
                    fullName = component.get("v.lookUpItem.Media__r.Name");
                    matchPart = component.get("v.matchString");
                    break;
                case 'MediaPlan-Vendor':
                    fullName = component.get("v.lookUpItem.Vendor__r.Name");
                    matchPart = component.get("v.matchString");
                    break;
                default:
                    break;
            }
            
        } else {
            fullName = component.get("v.lookUpItem.Name");
            matchPart = component.get("v.matchString");
        }

        if ( (typeSObject.toLowerCase() == 'contact' || typeSObject.toLowerCase() == 'order' || typeSObject.toLowerCase() == 'contract') && component.get("v.lookUpItem.Account.Name") != null && component.get("v.lookUpItem.Account.Name") != '')
            component.set("v.additionalInfo", component.get("v.lookUpItem.Account.Name"));

        if (typeSObject.toLowerCase() == 'lead' && component.get("v.lookUpItem.Title") != null && component.get("v.lookUpItem.Title") != '')
            component.set("v.additionalInfo", component.get("v.lookUpItem.Title"));

        if (typeSObject.toLowerCase() == 'case' && component.get("v.lookUpItem.Subject") != null && component.get("v.lookUpItem.Subject") != '')
            component.set("v.additionalInfo", component.get("v.lookUpItem.Subject"));

        if (typeSObject.toLowerCase() == 'product2' && component.get("v.lookUpItem.ProductCode") != null && component.get("v.lookUpItem.ProductCode") != '')
            component.set("v.additionalInfo", component.get("v.lookUpItem.ProductCode"));

        if (fullName) {
            lowerCaseMach = matchPart.toLowerCase();
            lowerCaseFullName = fullName.toLowerCase();
            additionalInfo = component.get("v.additionalInfo");
            lowerCaseAdditionalInfo = additionalInfo.toLowerCase();            

            if ((lowerCaseFullName.indexOf(lowerCaseMach) == 0 || (lowerCaseFullName.indexOf(lowerCaseMach) > 0 && lowerCaseFullName[lowerCaseFullName.indexOf(lowerCaseMach)-1] == ' ')) && lowerCaseMach && lowerCaseMach != '') {
                component.set("v.matchResultBold", fullName.substring(lowerCaseFullName.indexOf(lowerCaseMach), lowerCaseFullName.indexOf(lowerCaseMach)+matchPart.length));
                component.set("v.matchResultSimple", fullName.substring(0, lowerCaseFullName.indexOf(lowerCaseMach)));
                component.set("v.matchResultSimple_2", fullName.substring(((lowerCaseFullName.indexOf(lowerCaseMach)) + matchPart.length), fullName.length));
            } else {
                component.set("v.matchResultSimple", fullName);
            }

            if (lowerCaseAdditionalInfo.indexOf(lowerCaseMach) == 0 && lowerCaseMach && lowerCaseMach != '') {
                component.set("v.matchResultAdditionalBold", additionalInfo.substring(0, matchPart.length));
                component.set("v.matchResultAdditionalSimple", additionalInfo.substring(matchPart.length, additionalInfo.length));
            } else {
                component.set("v.matchResultAdditionalSimple", additionalInfo);                
            }
        }
    },

    selectLookUpItem : function(component, event, helper){      
        var objType = component.get("v.objectResType");
        var isAdd = component.get("v.isAdd");
        if (isAdd) {
            // デフォルト値
            var defaultFieldValuesForAdd = component.get("v.defaultFieldValuesForAdd");
            var defaultFieldValuesObj = {};
            // あった場合、デフォルト値設定
            if (!$A.util.isEmpty(defaultFieldValuesForAdd)) {
                var defaultFieldValues = defaultFieldValuesForAdd.split(",");
                for (var defaultFieldValue of defaultFieldValues) {
                    var fieldAndValue = defaultFieldValuesForAdd.split(":");
                    if (fieldAndValue.length == 2 && !$A.util.isEmpty(fieldAndValue[1])) {
                        defaultFieldValuesObj[fieldAndValue[0]]　=　fieldAndValue[1];
                    }
                }
            }
            var windowRedirect = window.location.href;
            var createRecordEvent = $A.get("e.force:createRecord");
            createRecordEvent.setParams({
                "entityApiName": component.get("v.objectResType"),
                "defaultFieldValues": defaultFieldValuesObj,
                "panelOnDestroyCallback": function(event) {
                    window.location.href = windowRedirect;
                }
            });
            createRecordEvent.fire();
        } else {
            var titleStr = "";

            var getSelectItem = component.get("v.lookUpItem");
            var compEvent = component.getEvent("eSelectSObjectEvent");

            if (objType.toLowerCase() == 'case') {
                titleStr = getSelectItem.CaseNumber;
            } else if (objType.toLowerCase() == 'contract') {
                titleStr = getSelectItem.ContractNumber;
            } else if (objType.toLowerCase() == 'order') {
                titleStr = getSelectItem.OrderNumber;
            } else if (objType.toLowerCase() == 'orderitem') {
                titleStr = getSelectItem.OrderItemNumber;
            } else if (objType.toLowerCase() == 'mediaplan__c') {
                var addtionalCondition = component.get('v.additionalCondition');

                console.log('addtionalCondition ::: ' + addtionalCondition);
                
                switch (addtionalCondition) {
                    case 'MediaPlan-MediaType':
                        titleStr        = getSelectItem.MediaType__c;
                        getSelectItem   = getSelectItem;
                        break;
                    case 'MediaPlan-Media':
                        titleStr        = getSelectItem.Media__r.Name;
                        getSelectItem   = getSelectItem.Media__r;
                        break;
                    case 'MediaPlan-Vendor':
                        titleStr        = getSelectItem.Vendor__r.Name;
                        getSelectItem   = getSelectItem.Vendor__r;
                        // Id', 'Name', 'Media__r.Name', 'Media__c', 'MediaType__c', 'Vendor__r', 'Vendor__r.Name'});
                        break;
                    default:
                        break;
                }
                
            } else {
                titleStr = getSelectItem.Name;
            }

            console.log('titleStr ::: ' + titleStr);
            console.log('getSelectItem ::: ' + JSON.stringify(getSelectItem));

            compEvent.setParams({"selectedSObject" : getSelectItem });  
            compEvent.setParams({"pathToIcon" : component.get("v.iconPath") });  
            compEvent.setParams({"colorIcon" : component.get("v.iconColor") });
            compEvent.setParams({"titleName" : titleStr});
            compEvent.fire();
        }
    },
    // showToolTip: function(component, event, helper) {
    //     console.log('show');
    //     component.set('v.tooltip', true);
    // },

    // hideToolTip: function(component, event, helper) {
    //     console.log('hide');
    //     component.set('v.tooltip', false);
    // },
})