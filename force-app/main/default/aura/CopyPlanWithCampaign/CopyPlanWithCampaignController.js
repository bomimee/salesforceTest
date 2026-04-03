({
    /*
     * doInit
     * - 컴포넌트 초기 구동 시, 서버에서 데이터 로드
     */
    doInit: function(component, event, helper) {
        // 필요한 columns 추가
        component.set('v.columns', [
            {label:'Name', fieldName:'Name', type:'text', initialWidth:295},
            {label:'Owner', fieldName:'OwnerName', type:'text', initialWidth:145},
            {label:'Client', fieldName:'ClientName__c', type:'text', initialWidth:285},
            // Product__r.Name
            {label:'Product', fieldName:'ProductName', type:'text', initialWidth:145}, 
            {label:'Start Date', fieldName:'StartDate__c', type:'date', typeAttributes:{
                day:'2-digit', month:'2-digit', year:'numeric'
            }, initialWidth:145},
            {label:'End Date', fieldName:'EndDate__c', type:'date', typeAttributes:{
                day:'2-digit', month:'2-digit', year:'numeric'
            }, initialWidth:145},
            {label:'Created Date', fieldName:'CreatedDateLocal', type:'date', typeAttributes:{
                day:'2-digit', month:'2-digit', year:'numeric', hour:'2-digit', minute:'2-digit'
            }, initialWidth:185},
            {label:'Agency', fieldName:'Agency__c', type:'text', initialWidth:206},
        ]);
        // 필요한 columns 추가
        component.set('v.mediaPlanColumns', [
            {label:'Media Plan Name', fieldName:'Name', type:'text', initialWidth:160},
            {label:'Status', fieldName:'Status__c', type:'text', initialWidth:120},

            {label:'Media Type', fieldName:'MediaType__c', type:'text', initialWidth:120},
            {label:'Media Subtype', fieldName:'MediaSubtype__c', type:'text', initialWidth:160},
            // Product__r.Name
            {label:'Media Product', fieldName:'ProductName', type:'text', initialWidth:160},
            // Media__r.Name
            {label:'Media', fieldName:'MediaName', type:'text', initialWidth:120},
            
            // Vendor__r.Name
            {label:'Vendor', fieldName:'VendorName', type:'text', initialWidth:160},

            {label:'Start Date', fieldName:'StartDate__c', type:'date', typeAttributes:{
                day:'2-digit', month:'2-digit', year:'numeric'
            }, initialWidth:120},
            {label:'End Date', fieldName:'StartDate__c', type:'date', typeAttributes:{
                day:'2-digit', month:'2-digit', year:'numeric'
            }, initialWidth:120},
            
            {label:'Gross Cost',  fieldName:'GrossCost__c',  type:'currency',  typeAttributes:{
                maximumFractionDigits: '2'
            }, initialWidth:120},

            {label:'MC %',        fieldName:'MCView',         type:'percent',   typeAttributes:{
                maximumFractionDigits: '2'
            }, initialWidth:120,  },
            {label:'MC Amount',   fieldName:'MediaCommission__c',   type:'currency', typeAttributes:{
                maximumFractionDigits: '2'
            }, initialWidth:120},

            {label:'AC %',        fieldName:'ACView',         type:'percent',   typeAttributes:{
                maximumFractionDigits: '2'
            }, initialWidth:120,  },
            {label:'AC Amount',   fieldName:'AgencyCommission__c',   type:'currency', typeAttributes:{
                maximumFractionDigits: '2'
            }, initialWidth:120},
            
            {label:'Media Plan Remark', fieldName:'Description__c', type:'text', initialWidth:200},
            
            {label:'Init Gross Cost',  fieldName:'InitGrossCost__c',  type:'currency',  typeAttributes:{
                maximumFractionDigits: '2'
            }, initialWidth:120},
            
            {label:'Partner Type',  fieldName:'PartnerType__c', type:'text', initialWidth:120},
            {label:'Partner %',        fieldName:'PartnerView',         type:'percent',   typeAttributes:{
                maximumFractionDigits: '2'
            }, initialWidth:120,  },
            {label:'Partner Amount',  fieldName:'PartnerAmount__c',  type:'currency',  typeAttributes:{
                maximumFractionDigits: '2'
            }, initialWidth:120},
            
        ]);
        component.set('v.hasSearched', true);
        helper.runSearch(component, helper);

        // var prevBtn     = component.find('prevBtn');
        // $A.util.addClass(prevBtn, 'hideCls'); 
    },

    /*
     * handleChangeCampaignName
     * - Input 필드 변경 시, 값 갱신
     */
    handleChangeCampaignName: function(component, event, helper) {
        const campaignNameValue = event.getSource().get('v.value');
        component.set('v.campaignName', campaignNameValue);
    },

    /*
     * handleClickSearch
     * - 검색 버튼 클릭 시, helper의 runSearch 실행
     */
    handleClickSearch : function(component, event, helper) {
        console.log('campaignId ::: ' + component.get('v.campaignId'));
        
        helper.runSearch(component, helper);
    },

    /*
     * handleRowSelection
     * - Datatable에서 행 선택 시, 선택된 행을 selectedRows 속성에 저장
     */
    handleRowSelection : function(component, event, helper) {
        const selected = event.getParam('selectedRows') || [];
        component.set('v.selectedRows', selected);
    },

    /*
     * handleMediaPlanRowSelection
     * - Datatable에서 행 선택 시, 선택된 행을 selectedMediaPlanRows 속성에 저장
     */
    handleMediaPlanRowSelection : function(component, event, helper) {
        const selected = event.getParam('selectedRows') || [];
        component.set('v.selectedMediaPlanRows', selected);
        component.set('v.selectedMediaPlanRowsCount', selected.length);
    },

    /*
     * handleClickNext
     * - 다음 버튼 클릭 시, helper의 goNextPage 실행
     */
    handleClickNext: function(component, event, helper) {
        console.log('handleClickNext');
        
        helper.goNextPage(component, helper);
    },

    /*
     * handleClickNext
     * - 다음 버튼 클릭 시, helper의 goPrevPage 실행
     */
    handleClickPrev: function(component, event, helper) {
        console.log('handleClickNext');
        
        helper.goPrevPage(component, helper);
    },

    /*
     * handleClickSave
     * - 저장 버튼 클릭 시, helper의 saveSelectedCampaign 실행
     */
    handleClickSave: function(component, event, helper) {
        helper.saveSelectedMediaPlanList(component, helper);
    },

    /*
     * handleClickClose
     * - 닫기 버튼 클릭 시, 모달 닫기
     */
    handleClickClose: function(component, event, helper) {
        helper.closeModal(component);
    }
})