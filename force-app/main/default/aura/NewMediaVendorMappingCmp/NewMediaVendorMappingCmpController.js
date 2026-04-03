({
    doInit : function(component, event, helper) {
        component.set('v.isOpen',true);
        helper.fetchData(component, 'getInit',{})
        .then($A.getCallback(function(res){
            var host = res;
            console.log(host);
            component.set('v.host',host);
            helper.fetchData(component, 'getMediaTypeCode',{})
            .then($A.getCallback(function(res){
                console.log('res ::: ' ,res);
                
                let mediaTypeCode = component.get('v.mediaTypeCodeOptions');
                for (let mtc of res) {
                    mediaTypeCode.push({ label: mtc.label, value: mtc.value })
                }
                component.set('v.mediaTypeCodeOptions',mediaTypeCode);
            }))
        }));
    },

    onClickCreate : function(component, event, helper){
        console.log('start create');
        
        let media = component.get('v.mediaRecordId');
        let vendor = component.get('v.vendorRecordId');
        let name = component.get('v.name');
        let mediaCode = component.get('v.selectedMediaCode');
        let skipMedia = component.get('v.isSkipMedia');
        let closed = component.get('v.closed');
        let closeDate = component.get('v.endDate');
        let comment = component.get('v.comment');
        let mediaTypeCode = component.get('v.mediaTypeCode');
        let mediaCodeMDF = component.get('v.mediaCodeMDF');
        let mediaTypeCodeMDF = component.get('v.mediaTypeCodeMDF');
        if(media == '' || media == null || media == undefined){
            helper.showMessage('Media를 선택 해주세요', 'warning');
            return;
        }
        if(vendor == '' || vendor == null || vendor == undefined){
            helper.showMessage('Vendor 선택 해주세요', 'warning');
            return;
        }
        if(mediaCode == '' || mediaCode == null || mediaCode == undefined){
            helper.showMessage('Media Code 선택 해주세요', 'warning');
            return;
        }
        if(mediaTypeCode == '' || mediaTypeCode == null || mediaTypeCode == undefined){
            helper.showMessage('Media Type Code 선택 해주세요', 'warning');
            return;
        }
        let params = {
                    media : media,
                    vendor : vendor,
                    name : name,
                    mediaCode : mediaCode,
                    skipMedia : skipMedia,
                    closed : closed,
                    closeDate : closeDate,
                    comment : comment,
                    mediaTypeCode : mediaTypeCode,
                    mediaCodeMDF : mediaCodeMDF,
                    mediaTypeCodeMDF : mediaTypeCodeMDF
                };

        helper.fetchData(component, 'createMediaVendorMapping',params)
        .then($A.getCallback(function(res){            
            component.set("v.isOpen", false);
            var host = component.get('v.host');
            location.href = 'https://'+host+'/lightning/o/MediaVendorMapping__c/list';
        })).catch($A.getCallback(function(error){
            console.log(error);
        }))
        
    },

    onClickCancel : function(component, event, helper) {
        component.set("v.isOpen", false);
        var host = component.get('v.host');
        location.href = 'https://'+host+'/lightning/o/MediaVendorMapping__c/list';
    },

    onChangeMediaTypeCode : function(component, event, helper){
        console.log(component.get('v.mediaTypeCode'));
        
    },

    handleClear : function(component, event, helper){   
        component.set('v.name','');
    },

    handleGetSelectRecordData : function(component, event, helper){
        console.log(JSON.stringify(event.getParam('label')));
        let lookupLabel = event.getParam('label');
        let getSelectRecordId = event.getParam("selectRecordId");
        let getSelectRecordName = event.getParam("selectRecordName");
        component.set('v.selectRecordId',getSelectRecordId);
        if(lookupLabel.includes('Vendor')){
            component.set('v.name',getSelectRecordName);
            component.set('v.vendorRecordId', getSelectRecordId);
            console.log(component.get('v.vendorRecordId'));
        }else if(lookupLabel.includes('Media')){            
            component.set('v.mediaRecordId',getSelectRecordId);                        
        }        
    },

    handleDateChange : function(component, event, helper){
        let endDate = component.get('v.endDate');
        console.log(endDate);
    },
    openModal: function(component, event, helper) {
        component.set("v.mediaCodeName", "");
        component.set("v.errorMessage", "");
        component.set("v.showModal", true);
    },

    closeModal: function(component, event, helper) {
        component.set("v.showModal", false);
        component.set("v.errorMessage", "");
    },

    handleSave: function(component, event, helper) {
        let mediaCodeName = component.find("mediaCodeName").get("v.value").trim();

        if (!mediaCodeName) {
            component.set("v.errorMessage", "Please enter Media Code Name.");
            return; // 이름 없으면 중지
        } else {
            component.set("v.errorMessage", "");
            helper.createMediaCode(component, mediaCodeName);
        }
    }
    
})