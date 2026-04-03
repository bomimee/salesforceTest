({
    doInit : function(component, event, helper) {
    component.set('v.btnClick','');
    helper.fetchKobacoVendor(component);
    
    var action = component.get('c.getMediaPlanForExcelUpload');
        action.setParams({
            "orderId":component.get('v.recordId'),
        });
        action.setCallback(this, function(res){
          var state = res.getState();
          if(state == 'SUCCESS'){
            var value = res.getReturnValue();
            console.log(value);
            component.set('v.campaignId',value.Campaign__r.Id);
            component.set('v.mediaPlanListForOrder',value);
            component.set('v.taxBillingType', value.Client__r.TaxType__c);
            component.set('v.mediaType', value.MediaType__c); 
            
            var today = new Date();
            var currentYear = today.getFullYear();
            var yearList = [];
            var monthList = [
              "01", "02", "03", "04", "05", "06",
              "07", "08", "09", "10", "11", "12"];
                
            for (var i = currentYear-1; i <= currentYear + 1; i++) {
                yearList.push(i.toString());
            }
            component.set('v.billingMonth',value.MediaPlanDetail__r[0].BillingMonth__c);
            component.set('v.billingYear',value.MediaPlanDetail__r[0].BillingYear__c);
            
            console.log(component.get('v.billingYear'));
            console.log(component.get('v.billingMonth'));
            var mplfo = component.get('v.mediaPlanListForOrder');
            console.log(mplfo);
            component.set('v.mediaPlanListForOrderModal',mplfo);
            console.log(component.get('v.mediaPlanListForOrderModal'));
            component.set('v.file','{}');
            component.set('v.file2','{}');
            component.set("v.monthList", monthList);
            component.set("v.yearList", yearList);
            component.set('v.isOpenPopUp',true);
          }else{
            helper.showMessage('Check the Order or MediaPlan Infomation.', 'error', 'Failed');
            component.find("overlayLib").notifyClose();
          }
        });
        $A.enqueueAction(action);
    
    },
    onTableImport: function (component, evt, helper) {
      // 소재별 거래명세표 업로드
      component.set('v.message','');
      component.set('v.btnClick','firstBtnClick');
      helper.disableExcelInput(component);
      helper.importTableAndThrowEvent(component, evt, helper);
    },
    onTableSecondImport: function (component, evt, helper) {        
      console.log('upload click');
      component.set('v.btnClick','secondBtnClick');
      console.log(component.get('v.btnClick'));
      helper.disableExcelInput(component);
      helper.secondImportTableAndThrowEvent(component, evt, helper);
    },

    modalClose : function(component, event, helper) {       
        component.find("overlayLib").notifyClose();
    },
    
    
    handleChange : function(component, event, helper){
      var changeValue = event.getParam('value');      
      console.log('changeValue',changeValue);
      if(changeValue == 'Radio'){
        component.set('v.file','{}');
        component.set('v.file2','{}');
        component.set('v.content','[]');
        component.set('v.mediaPlanListForOrderModal','[]');
        component.set('v.newMediaPlanListForOrderModal','[]');
        component.set('v.firstFileName','');
        component.set('v.secondFileName','');
        component.set('v.bookingYear','');
        component.set('v.bookingMonth','');
        var mplfo = component.get('v.mediaPlanListForOrder');
        console.log(mplfo);
        component.set('v.isOpenPopUp',false);
        component.set('v.isTbodyOpen',false);
        console.log('remove Finish');
        helper.doInit(component);
        console.log('call doInit');
      }else{
        component.set('v.file','{}');
        component.set('v.file2','{}');
        component.set('v.content','[]');
        component.set('v.mediaPlanListForOrderModal','[]');
        component.set('v.newMediaPlanListForOrderModal','[]');
        component.set('v.firstFileName','');
        component.set('v.secondFileName','');
        component.set('v.bookingYear','');
        component.set('v.bookingMonth','');
        var mplfo = component.get('v.mediaPlanListForOrder');
        console.log(mplfo);
        component.set('v.isOpenPopUp',false);
        component.set('v.isTbodyOpen',false);
        console.log('remove Finish');
        helper.doInit(component);
        console.log('call doInit');
      }
    },    
    
    backToDetail: function(component, event, helper) {
      var content = component.get('v.content');
      console.log('content',content);
      component.set("v.isNext", false);
      component.set("v.selectedBuyer", {});
      component.set("v.selectedBuyers", []);
    },

    handleRemoveFile: function(component, event, helper){
      component.set('v.file','{}');
      component.set('v.file2','{}');
      component.set('v.content','[]');
      component.set('v.mediaPlanListForOrderModal','[]');
      component.set('v.firstFileName','');
      component.set('v.secondFileName','');
      component.set('v.bookingYear','');
      component.set('v.bookingMonth','');
      component.set('v.isOpenPopUp',false);
      component.set('v.isTbodyOpen',false);
      helper.doInit(component);
      component.set('v.newMediaPlanListForOrderModal','[]');
    },
    
    onClickCreate: function(component, event, helper) {
      component.set('v.buttonDisabled', true);
      component.set('v.cancelButtonDisabled', true);
      helper.BeforeClickEvent(component);
      
      if (component.get("v.newMediaPlanListForOrderModal").length == 0){
        helper.showMessage("No Date - Media Plan Detail.", "error", null);
        component.set('v.buttonDisabled', false);
        component.set('v.cancelButtonDisabled', false);
        return;
      }
      if (component.get("v.newMediaPlanListForOrderModal")[0] == '[]'){
        helper.showMessage("No Date - Media Plan Detail.", "error", null);
        component.set('v.buttonDisabled', false);
        component.set('v.cancelButtonDisabled', false);
        return;
      }      
      helper.doNext(component, helper);
    },    

    onPlanTaxTypeChange:  function(component, event, helper){
      console.log('Start chagne');
      const taxType = event.getSource().get("v.value");
      component.set('v.taxBillingType',taxType);
    },
    handleChangeCommission: function(component, event, helper){
      var totalMcValue = 0;
      const mc = component.find('inputMc');
      var content = component.get('v.content');
      if(mc.length != undefined){
        for (let i = 0; i < mc.length; i++) {        
          var mcc = mc[i].get("v.value");
          content[i].mediaCommission = Number(mcc);
          totalMcValue += Number(mcc);
        }
      }else{
        var mcc = mc.get('v.value');
        content.mediaCommission = Number(mcc);
        totalMcValue += Number(mcc);
      }
      
      component.set('v.content',content);
      var mdpmData = component.get('v.mediaPlanListForOrderModal');
      var checkValue = mdpmData[0].MediaCommission__c;   
      
      var checkCostClass = component.get("v.checkCost2Class");
      if(checkValue < totalMcValue){
        component.set('v.totalMediaCommissions',totalMcValue);
        component.set("v.checkCost2Class", checkCostClass + " checkFont");
        helper.showMessage("The Plan Media Commission cannot be Exeed than the 13.5% of GrossCost", "error", "Check the Media Commission")
      }else{
        component.set("v.checkCost2Class", checkCostClass.replace("checkFont", ""));
        component.set('v.totalMediaCommissions',totalMcValue);
      }
    },

})