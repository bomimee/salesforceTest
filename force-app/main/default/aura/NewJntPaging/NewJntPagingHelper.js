({
    editStartAndEnd : function(component) {
        var pageNo = component.get("v.pageNo");
        var pageRows = component.get("v.pageRowsOK");
        var rowsTotal = component.get("v.rowsTotal");

        var start = component.get("v.start");
        start = (pageNo - 1) * pageRows;
        var end = component.get("v.end");
        end = pageNo * pageRows;
        if (end > rowsTotal) {
            end = rowsTotal;
        }
        component.set("v.start", start);
        component.set("v.end", end);
    },
    showActionErrorMessage : function (res) {
        var message = "error.";
        console.log(res.getError());
        for (var errorObj of res.getError()) {
            if (errorObj.pageErrors) {
                for (var pageErrorObj of errorObj.pageErrors) {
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
    showMessage : function (message, type) {
        var title = "Success!";
        if (type == "error") {
            title = "Error!";
        }
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": title,
            "message": message,
            "type": type
        });
        toastEvent.fire();
    },
    isBlankRows : function(component) {
        // check the rowsTotal
        var rowsTotal = component.get("v.rowsTotal");
        return (rowsTotal == 0 || $A.util.isEmpty(rowsTotal));
    },
    isDataClearEvent: function(component){
        var dataClear = component.getEvent('dataClear');
        dataClear.fire();
    },

    updatePageNoTotalList: function(component, pageNo) {
        var pageNoTotal = component.get("v.pageNoTotal");
        var pageNoTotalList = [];
        var startPage = 1;
        var endPage = pageNoTotal;

        // 페이지가 10페이지 이상일 때, 10 페이지씩 보여줌
        if (pageNoTotal > 10) {
            startPage = Math.floor((pageNo - 1) / 10) * 10 + 1;
            endPage = Math.min(startPage + 9, pageNoTotal);
        }

        for (var i = startPage; i <= endPage; i++) {
            pageNoTotalList.push(i);
        }

        component.set("v.pageNoTotalList", pageNoTotalList);
    },
})