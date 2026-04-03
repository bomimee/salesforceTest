({
    editStartAndEnd : function(component) {
        // 今のページ数
        var pageNo = component.get("v.pageNo");
        // ページごと行数
        var pageRows = component.get("v.pageRowsOK");
        // 行総数
        var rowsTotal = component.get("v.rowsTotal");

        // 開始インデックス
        var start = component.get("v.start");
        start = (pageNo - 1) * pageRows;
        // 結束インデックス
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
        // データはない場合、何もしない
        var rowsTotal = component.get("v.rowsTotal");
        return (rowsTotal == 0 || $A.util.isEmpty(rowsTotal));
    },
    upRecord : function(arr, _index) {
        if(_index == 0) {
            return;
        }
        this.swapItems(arr, _index, _index - 1);
    },
    downRecord : function(arr, _index) {
        if(_index == arr.length -1) {
            return;
        }
        this.swapItems(arr, _index + 1, _index);
    },
    swapItems : function(arr, index1, index2) {
        arr.splice(index2, 2, arr[index1], arr[index2]);
    }
})