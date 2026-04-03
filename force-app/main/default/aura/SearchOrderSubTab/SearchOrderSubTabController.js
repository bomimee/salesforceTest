({
    // Init
    init : function(component, event, helper) {
        let campaignId = component.get("v.campaignId");
        console.log('campaignId : ' + campaignId);

    },
    // Search Tab 열고 닫기
    handleClick : function(component, event, helper) {
        let istoggle = component.get("v.doOpenSearchBox");
        if(istoggle){
            component.set('v.doOpenSearchBox', false);
        }else{
            component.set('v.doOpenSearchBox', true);
        }
    },
    // Custom Sort 창 열기
    doSorting : function(component, event, helper) {
        let sortList = component.get('v.sortList');
        sortList.push(
            {'label':'Media Type','value':'MediaType__c'},
            {'label':'Media','value':'Media_Name__c'},
            {'label':'Vendor','value':'Vendor_Name__c'},
            {'label':'Start Date','value':'StartDate__c'},
            {'label':'End Date','value':'EndDate__c'}
        )

        if(sortList.length != 0){
            component.set('v.isOpen', true);
            var modalBody;
            $A.createComponent( 'c:multiSorted', {
                'isOpen' : component.get('v.isOpen'),
                'sortList' : component.get('v.sortList'),
                'orderBy' : component.getReference('c.handleOrderBy')
            },
            function(modalComponent, status, errorMessage) {
                console.log(modalComponent);
                console.log(status);
                if (status === "SUCCESS") {

                    modalBody = modalComponent;
                    component.find('overlayLib').showCustomModal({
                        body: modalBody,
                        showCloseButton: false,
                        cssClass: "mymodal",
                        closeCallback: function() {
                            component.set('v.sortList',[]);
                            component.set('v.isOpen', false);
                            console.log('close');

                        }
                    }).then(function(overlay){

                    });

                } else if (status === "INCOMPLETE") {
                    console.log('Server issue or client is offline.');
                } else if (status === "ERROR") {
                    console.log('error');
                    console.log(errorMessage);
                }
            });
        }
    },
    // Search 실행
    doSearch : function(component, event, helper) {
        component.set("v.isLoaded", false);
        helper.searchPlan(component);
    },
    handleOrderBy : function(component, event, helper){
        var params = event.getParam('strOrderBy');
        console.log(params);
        component.set('v.isOrderBy',params);
        helper.searchPlan(component);
    },
    // changeTotalCost : function(component, event, helper) {
    //     console.log('changeTotalCost');
        
    //     component.set("v.selectedTotalCost", event.getParam("selectedTotalCost"));
    //     component.set("v.selectedTotalRows", event.getParam("selectedTotalRows"));
    //     component.set("v.selectedTotalGrossCost", event.getParam("selectedTotalGrossCost"));
    //     component.set("v.selectedTotalAgencyCommission", event.getParam("selectedTotalAgencyCommission"));
    //     component.set("v.selectedTotalMediaCommission", event.getParam("selectedTotalMediaCommission"));
    // },
})