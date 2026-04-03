({
    injectComponent: function (name, attribute, target) {
        $A.createComponent(
            name,
            attribute,
            function (component, status, error) {
                if (status === "SUCCESS") {
                    target.set('v.body', component);
                } else {
                    throw new Error(error);
                }
            }
        );
    },
})