({
    onFocus : function(component, event, helper) {
        component.set("v.isDropdownOpen", true);

        var keyword = component.get("v.searchKey");
        if (keyword && keyword.trim().length > 0) {
            helper.searchUsers(component, keyword);
        }
    },

    onKeyUp : function(component, event, helper) {
        var keyword = component.get("v.searchKey");
        // 간단히: 2글자 이상일 때 검색
        if (keyword && keyword.trim().length >= 2) {
            helper.searchUsers(component, keyword);
        } else {
            component.set("v.results", []);
        }
    },
    onClick : function(component, event, helper) {
        var keyword = component.get("v.searchKey");
        // 간단히: 2글자 이상일 때 검색
        if (keyword && keyword.trim().length >= 0) {
            helper.searchUsers(component, keyword);
        } else {
            component.set("v.results", []);
        }
    },
    selectRecord : function(component, event, helper) {
        // 클릭된 DOM 안의 User Id / Name 가져오기
        console.log('selectRecord');
        var target = event.currentTarget;
        var labelEl = target.querySelector('.slds-listbox__option-text_entity');
        var metaEl  = target.querySelector('.hidden-user-id');

        if (labelEl && metaEl) {
            var name = labelEl.textContent.trim();
            var id   = metaEl.textContent.trim();

            component.set("v.selectedUserId",   id);
            component.set("v.selectedUserName", name);        
        }
        component.set("v.isDropdownOpen",   false);
        console.log('before');

        let evt = component.getEvent("sendValue");        
        evt.setParams({
            "message" : id
        });
        evt.fire();        
    },

    clearSelection : function(component, event, helper) {
        component.set("v.selectedUserId",   null);
        component.set("v.selectedUserName", null);
        component.set("v.searchKey",        null);
        component.set("v.results",          []);
    },
    onblur:function(component,event,helper)　{
        console.log('onblur');
        this.selectRecord(component,event,helper);
    }

})