({
    fetchData: function(component, helper, method, param) {
        return new Promise($A.getCallback(function(resolve, reject) {
            try {
                console.log('fetchData.param : ' + JSON.stringify(param));
                console.log('fetchData.method : ' + method);

                let action = component.get('c.' + method);
                action.setParams(param);
                action.setCallback(this, function(res) {

                    let state = res.getState();
                    console.log(state);
                    if (state === 'SUCCESS') {
                        resolve(res.getReturnValue());
                    } else if (state === 'ERROR') {
                        var proxy = res.getError();
                        var errorMessage = JSON.stringify(proxy[0].message);
                        let toastEvent = $A.get("e.force:showToast");
                        toastEvent.setParams({
                            "title": 'Error',
                            "message": errorMessage,
                            "type": 'Error'
                        });
                        toastEvent.fire();
                        reject(res.getError());
                    }
                });
                $A.enqueueAction(action);
                console.log('---------end fetch');
            } catch (ex) {
                console.log('------------------------', ex);
            }

        }));
    },

    fileSizeTranslate : function(filesize) {
		/* 
			file size Byte 를 KB or MB 로 변환
		*/
		let tmp = {}
		let tmpsize = filesize
		let unit
		
		if( tmpsize >= 1024){
			unit = 'KB'
			tmpsize = tmpsize / 1024

			if(tmpsize >= 1024){
				unit = 'MB'
				tmpsize = tmpsize / 1024
			}
		}

		tmp.fileSize = tmpsize
		tmp.unit = unit

		return {'size': tmpsize.toFixed(2), 'unit':unit}

	},

    showToast : function(component, title, message, type) {
        component.find('notifLib').showToast({
            "title": title,
            "message": message,
            "variant": type
        });
    },
    spinnerToggle: function (component) {
        let spinner = component.find("mySpinner");
        $A.util.toggleClass(spinner, "slds-hide");
    },
    showActionErrorMessage: function (res) {
        let message = "error.";
        console.log(res.getError());
        for (let errorObj of res.getError()) {
            if (errorObj.pageErrors) {
                for (let pageErrorObj of errorObj.pageErrors) {
                    message = pageErrorObj.message;
                    break;
                }
            } else {
                message = errorObj.message;
                break;
            }
        }
        this.showMessage(message, "error");
    },
    showMessage: function (message, type) {
        let title = "Success!";
        if (type == "error") {
            title = "Error!";
        }
        let toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": title,
            "message": message,
            "type": type
        });
        toastEvent.fire();
    },
})