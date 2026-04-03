/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 02-26-2026
 * @last modified by  : JangJunHee
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   03-05-2024   geonsang.park@sobetec.com   Initial Version
**/
({
    doInit: function(component) {
        console.log('1');
        console.log('additionalCondition from lookup CMP ::: ' + component.get('v.additionalCondition'));
        
        // var action = component.get("c.getInfo");
        // action.setParams({
        //     'objectType'    : component.get("v.objectType")
        // });
        // action.setCallback(this, function(response) {
        //     var state = response.getState();
        //     if (state === "SUCCESS") {
        //         var storeResponse = response.getReturnValue();
        //         if (component.get("v.label") != "") {
        //             // component.set("v.label", storeResponse.objectLabel);
        //             component.set("v.objectPluralLabel", component.get("v.label"));
        //         }
        //         // component.set("v.objectPluralLabel", storeResponse.objectPluralLabel);
        //         component.set("v.objectIconPath", storeResponse.iconPath);
        //         component.set("v.objectIconColor", storeResponse.iconColor);
        //     }
        // });
        // // $A.enqueueAction(action);

        if (component.get("v.label") != "") {
            component.set("v.objectPluralLabel", component.get("v.label"));
        }

        if (component.get("v.selectedRecordId") != null && component.get("v.selectedRecordId") != "") {
            
            if(component.get("v.objectType") == 'MediaSubType__c'){
                console.log('액션 전');
                var action2 = component.get("c.getMediaSubTypeId");
                console.log('액션 후');
                action2.setParams({'searchByName'    : component.get("v.selectedRecordId")});
                console.log('액션 후후');

                action2.setCallback(this, function(response) {
                    var state = response.getState();
                    if (state === "SUCCESS") {
                        var storeResponse = response.getReturnValue();
                        
                        console.log('storeResponse.Name ::: ' + storeResponse.Name);

                        if (storeResponse && storeResponse != null) {
                            component.set("v.selectedRecord", storeResponse);
                            component.set("v.selectedRecordTitle", storeResponse.Name);

                            var forclose = component.find("lookup-pill");
                            $A.util.addClass(forclose, 'slds-show');
                            $A.util.removeClass(forclose, 'slds-hide');
                            
                            var lookUpTarget = component.find("lookupField");
                            $A.util.addClass(lookUpTarget, 'slds-hide');
                            $A.util.removeClass(lookUpTarget, 'slds-show'); 
                            
                            var forclose = component.find("searchRes");
                            $A.util.addClass(forclose, 'slds-is-close');
                            $A.util.removeClass(forclose, 'slds-is-open');
                        }
                        
                    }
                });
                $A.enqueueAction(action2);

            }else{
                var action1 = component.get("c.obtainObjectById");

                action1.setParams({
                    'searchById'    : component.get("v.selectedRecordId"),
                    'objectType'    : component.get("v.objectType")
                });
                action1.setAbortable();
                action1.setCallback(this, function(response) {
                    var state = response.getState();
                    if (state === "SUCCESS") {
                        var storeResponse = response.getReturnValue();
                        
                        console.log('storeResponse.Name ::: ' + storeResponse.Name);
                        
                        if (storeResponse && storeResponse != null) {
                            component.set("v.selectedRecord", storeResponse);
                            component.set("v.selectedRecordTitle", storeResponse.Name);
                            
                            var forclose = component.find("lookup-pill");
                            $A.util.addClass(forclose, 'slds-show');
                            $A.util.removeClass(forclose, 'slds-hide');
                            
                            var lookUpTarget = component.find("lookupField");
                            $A.util.addClass(lookUpTarget, 'slds-hide');
                            $A.util.removeClass(lookUpTarget, 'slds-show'); 
                            
                            var forclose = component.find("searchRes");
                            $A.util.addClass(forclose, 'slds-is-close');
                            $A.util.removeClass(forclose, 'slds-is-open');
                        }
                        
                    }
                });
                $A.enqueueAction(action1);
            }
        }
    },
    
    undoObject : function(component, event, helper) {
        console.log('2');
        
        var prevSelectedId = component.get("v.prevSelectedRecordId");
        component.set("v.searchKeyWord", "");

        if (prevSelectedId && prevSelectedId.length > 0) {
            
            component.set("v.searchIsActive", false);
            
            component.set("v.selectedRecord", component.get("v.prevSelectedRecord")); 
            component.set("v.selectedRecordId", component.get("v.prevSelectedRecordId"));
            
            
            var forclose = component.find("lookup-pill");
            $A.util.addClass(forclose, 'slds-show');
            $A.util.removeClass(forclose, 'slds-hide');
            
            var lookUpTarget = component.find("lookupField");
            $A.util.addClass(lookUpTarget, 'slds-hide');
            $A.util.removeClass(lookUpTarget, 'slds-show'); 
            
        }
        
        var forclose = component.find("searchRes");
        $A.util.addClass(forclose, 'slds-is-close');
        $A.util.removeClass(forclose, 'slds-is-open');
        
        
    },
    
    keyPressController : function(component, event, helper) {
        console.log('3');
        var getInputkeyWord = component.get("v.searchKeyWord");
        
        if (component.get("v.prevSelectedRecordId") != null || component.get("v.prevSelectedRecordId") != '')
            component.set("v.searchIsActive", true );  
        if( getInputkeyWord.length > 0 ){
            var forOpen = component.find("searchRes");
            $A.util.addClass(forOpen, 'slds-is-open');
            $A.util.removeClass(forOpen, 'slds-is-close');
            helper.searchHelper(component,event,getInputkeyWord);
        }
        else{  
            helper.showRecentViewesHlp(component, event, helper);         
            var forclose = component.find("searchRes");
            $A.util.addClass(forclose, 'slds-is-close');
            $A.util.removeClass(forclose, 'slds-is-open');
        }
        
    },
    
    clear :function(component,event,heplper){
        console.log('4');
        component.set("v.searchIsActive", true );  
        
        var pillTarget = component.find("lookup-pill");
        var lookUpTarget = component.find("lookupField"); 
        
        $A.util.addClass(pillTarget, 'slds-hide');
        $A.util.removeClass(pillTarget, 'slds-show');
        
        $A.util.addClass(lookUpTarget, 'slds-show');
        $A.util.removeClass(lookUpTarget, 'slds-hide');
        
        component.set("v.prevSelectedRecord", component.get("v.selectedRecord")); 
        component.set("v.prevSelectedRecordId", component.get("v.selectedRecordId")); 
        
        component.set("v.selectedRecord", null); 
        component.set("v.selectedRecordId", null); 
        
        component.set("v.searchKeyWord", null);
        component.set("v.listOfSearchRecords", null );  
        var lookupData = component.getEvent('lookupDataClear');
        lookupData.fire();
    },
    
    handleComponentEvent : function(component, event, helper) {
        console.log('5');

        var selectedItemFromEvent = event.getParam("selectedSObject");
        component.set("v.searchIsActive", false ); 

        console.log(event.getParam("titleName"));
        console.log(selectedItemFromEvent.Id);
        
        component.set("v.selectedRecord" , selectedItemFromEvent); 
        component.set("v.selectedRecordId" , selectedItemFromEvent.Id); 
        component.set("v.selectedRecordTitle", event.getParam("titleName"))
        component.set("v.objectIconPath", event.getParam("pathToIcon")); 
        component.set("v.objectIconColor", event.getParam("colorIcon"));
        component.set("v.searchKeyWord", "");
        
        var forclose = component.find("lookup-pill");
        $A.util.addClass(forclose, 'slds-show');
        $A.util.removeClass(forclose, 'slds-hide');
        
        
        var forclose = component.find("searchRes");
        $A.util.addClass(forclose, 'slds-is-close');
        $A.util.removeClass(forclose, 'slds-is-open');
        
        var lookUpTarget = component.find("lookupField");
        $A.util.addClass(lookUpTarget, 'slds-hide');
        $A.util.removeClass(lookUpTarget, 'slds-show');  

        // 変更する場合、処理コールバック
        var changeEvent = component.getEvent('change');
        changeEvent.setParams({
            "selectRecordId" :  component.get("v.selectedRecordId"), 
            'selectRecordName' : component.get('v.selectedRecordTitle'),
            'selectedRecord' : component.get('v.selectedRecord'),
            'label' : component.get('v.label'),
        });
        if (!$A.util.isEmpty(changeEvent)) {
            changeEvent.fire();
        }
    },

    changeRecordId : function(component, event, helper) {
        console.log('6');
        if ($A.util.isEmpty(component.get("v.selectedRecordId")) || $A.util.isEmpty(component.get("v.selectedRecordTitle"))){
            if ($A.util.isEmpty(component.get("v.selectedRecordId"))) {
                helper.doClear(component);
            }

            return;
        }
        component.set("v.searchIsActive", false );
        component.set("v.searchKeyWord", "");

        // 元々エラーある場合、エラー
        var errorMsg = component.get("v.errorMsg");
        var errorNum = component.get("v.errorNum");
        if (!$A.util.isEmpty(errorMsg)) {
            component.set("v.errorMsg", "");
            component.set("v.errorNum", --errorNum);
        }

        var forclose = component.find("lookup-pill");
        $A.util.addClass(forclose, 'slds-show');
        $A.util.removeClass(forclose, 'slds-hide');

        var lookUpTarget = component.find("lookupField");
        $A.util.addClass(lookUpTarget, 'slds-hide');
        $A.util.removeClass(lookUpTarget, 'slds-show');
    },

    onblur:function(component,event,helper)　{
        console.log('7');
        // window.setTimeout(
        //     $A.getCallback(function() {
        //         var forclose = component.find("searchRes");
        //         $A.util.addClass(forclose, 'slds-is-close');
        //         $A.util.removeClass(forclose, 'slds-is-open');
        //     }),200
        // );
        component.set("v.unClose", false);

        // // 検索文字ある、選択したマスタデータ無しの場合、エラー
        // window.setTimeout(
        //     $A.getCallback(function() {
        //         var searchKeyWord = component.get("v.searchKeyWord");
        //         var selectedRecordId = component.get("v.selectedRecordId");
        //         var errorMsg = component.get("v.errorMsg");
        //         var errorNum = component.get("v.errorNum");
        //         // 検索文字ある、選択したマスタデータ無しの場合
        //         if (!$A.util.isEmpty(searchKeyWord) && $A.util.isEmpty(selectedRecordId)) {
        //             // 元々エラーない場合
        //             if ($A.util.isEmpty(errorMsg)) {
        //                 component.set("v.errorMsg", "An invalid option has been chosen.");
        //                 component.set("v.errorNum", ++errorNum);
        //             }
        //         } else {
        //             // 元々エラーある場合
        //             if (!$A.util.isEmpty(errorMsg)) {
        //                 component.set("v.errorMsg", "");
        //                 component.set("v.errorNum", --errorNum);
        //             }
        //         }
        //     }),200
        // );
    },

    showRecentViewes : function(component, event, helper) {
        console.log('8');
        helper.showRecentViewesHlp(component, event, helper);
        component.set("v.unClose", true);

        // body clickの場合、表示しない
        var bodyElement = document.getElementsByTagName('body')[0];
        var colseHandler = function() {
            window.setTimeout(
                $A.getCallback(function() {
                    var forclose = component.find("searchRes");
                    var unClose = component.get("v.unClose");

                    if (!unClose) {
                        if (!$A.util.isEmpty(forclose) && $A.util.hasClass(forclose, 'slds-is-open')) {
                            $A.util.addClass(forclose, 'slds-is-close');
                            $A.util.removeClass(forclose, 'slds-is-open');
                        }

                        // 入力間違ったチェック
                        var searchKeyWord = component.get("v.searchKeyWord");
                        var selectedRecordId = component.get("v.selectedRecordId");
                        var errorMsg = component.get("v.errorMsg");
                        var errorNum = component.get("v.errorNum");
                        // 検索文字ある、選択したマスタデータ無しの場合
                        if (!$A.util.isEmpty(searchKeyWord) && $A.util.isEmpty(selectedRecordId)) {
                            // 元々エラーない場合
                            if ($A.util.isEmpty(errorMsg)) {
                                component.set("v.errorMsg", "An invalid option has been chosen.");
                                component.set("v.errorNum", ++errorNum);
                            }
                        } else {
                            // 元々エラーある場合
                            if (!$A.util.isEmpty(errorMsg)) {
                                component.set("v.errorMsg", "");
                                component.set("v.errorNum", --errorNum);
                            }
                        }

                        bodyElement.removeEventListener("click", colseHandler, false);
                    }
                }),200
            );
        }
        if (bodyElement) {
            bodyElement.addEventListener('click', colseHandler, false);
        }
    },
    hideRecentList : function(component, event, helper) {
        console.log('9');
        var forOpen = component.find("searchRes");
        $A.util.addClass(forOpen, 'slds-is-close');
        $A.util.removeClass(forOpen, 'slds-is-open'); 
    }
})