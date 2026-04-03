({
    searchUsers : function(component, keyword) {
        component.set("v.isLoading", true);

        var action = component.get("c.searchUsers");
        action.setParams({ keyword : keyword });

        action.setCallback(this, function(response) {
            component.set("v.isLoading", false);

            var state = response.getState();
            if (state === "SUCCESS") {
                component.set("v.results", response.getReturnValue());
                component.set("v.isDropdownOpen", true);
            } else {
                component.set("v.results", []);
                var toast = $A.get("e.force:showToast");
                if (toast) {
                    var msg = '검색 중 오류가 발생했습니다.';
                    var errors = response.getError();
                    if (errors && errors[0] && errors[0].message) {
                        msg = errors[0].message;
                    }
                    toast.setParams({
                        title: 'Error',
                        message: msg,
                        type: 'error'
                    });
                    toast.fire();
                }
            }
        });

        $A.enqueueAction(action);
    },

    handleClickOutside: function(component, event) {
        try {
            const lookupElement = component.find("lookupBox").getElement();

            // 클릭 대상이 lookupElement 내부일 경우 return
            if (lookupElement && lookupElement.contains(event.target)) {
                return;
            }

            // 외부 클릭이면 dropdown close
            component.set("v.isDropdownOpen", false);
        } catch (e) {}
    }
})