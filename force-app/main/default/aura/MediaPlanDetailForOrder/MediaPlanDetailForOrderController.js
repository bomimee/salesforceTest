/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 03-27-2024
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   03-27-2024   geonsang.park@sobetec.com   Initial Version
**/
({
    init : function(component, event, helper) {
        const recordId = component.get('v.recordId');
        console.log('init>>');

        if(recordId){
            helper.fetchData(component, 'getMediaPlanDetailList', {
                "orderId" : recordId
            }).then($A.getCallback(function(response){
                component.set("v.mediaPlanDetailList", response);
                console.log(response);
                if (response.length > 0) {
                    component.set("v.mediaType", response[0].MediaPlan__r.MediaType__c);
                    console.log(component.get('v.mediaType'));
                    
                }
                return helper.fetchData(component, 'getMediaViewType',{mediaType:component.get('v.mediaType')
            }).then($A.getCallback(function(res){
                if(!$A.util.isEmpty(res)){             
                    console.log(res);       
                    if(res.includes('Digital')){
                        component.set('v.digitalMediaTypeCheck',true);
                    }
                }
            }))
                
            })).catch($A.getCallback(function(error) {
                console.error(error);
            })).then($A.getCallback(function(){
                helper.fetchFieldListDisplay(component);
            }));
        }
    },
})