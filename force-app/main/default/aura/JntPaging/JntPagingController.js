({
    doRecordsChange : function(component, event, helper) {
        var records = component.get("v.records");
        if ($A.util.isEmpty(records)) {
            component.set("v.pageNo" , 0);
            component.set("v.pageNoTotal", 0);
            component.set("v.gotoPageNo", 0);
            component.set("v.rowsTotal", 0);
        } else {
            // 行総数
            var rowsTotal = records.length;
            // 行総数を変更しない場合、何もしない
            if (rowsTotal == component.get("v.rowsTotal")) {
                return;
            }
            // ページごと行数
            var pageRows = component.get("v.pageRowsOK");
            // ページ総数
            var pageNoTotal = Math.ceil(rowsTotal / pageRows);
            // 今のページ数
            var pageNo = component.get("v.pageNo");
            if (pageNo > pageNoTotal) {
                pageNo = pageNoTotal;
            } else if ($A.util.isEmpty(pageNo) || pageNo <= 0) {
                pageNo = 1;
            }
            // 遷移ページ総数
            var gotoPageNo = component.get("v.gotoPageNo");
            if (gotoPageNo > pageNoTotal) {
                gotoPageNo = pageNoTotal;
            } else if ($A.util.isEmpty(gotoPageNo) || gotoPageNo <= 0) {
                gotoPageNo = 1;
            }

            component.set("v.pageNo" , pageNo);
            component.set("v.pageNoTotal", pageNoTotal);
            component.set("v.gotoPageNo", gotoPageNo);
            component.set("v.rowsTotal", rowsTotal);

            // 開始インデックスと結束インデックスの編集
            helper.editStartAndEnd(component);
        }
    },
    doPageRowsChange : function(component, event, helper) {
        // ページごと行数
        var pageRows = component.get("v.pageRows");
        if (pageRows <= 0 || $A.util.isEmpty(pageRows)) {
            helper.showMessage("Invalid number of lines input.", "error");
            return;
        }
        // データはない場合、何もしない
        if (helper.isBlankRows(component)) {
            return;
        }
        // 行総数
        var rowsTotal = component.get("v.rowsTotal");
        // ページ総数
        var pageNoTotal = Math.ceil(rowsTotal / pageRows);
        // 今のページ数
        var pageNo = component.get("v.pageNo");
        if (pageNo > pageNoTotal) {
            pageNo = pageNoTotal;
        }

        component.set("v.pageNo" , pageNo);
        component.set("v.pageNoTotal", pageNoTotal);
        component.set("v.pageRowsOK", pageRows);

        // 開始インデックスと結束インデックスの編集
        helper.editStartAndEnd(component);
    },
    gotoThePage : function(component, event, helper) {
        // データはない場合、何もしない
        if (helper.isBlankRows(component)) {
            return;
        }
        // ページ総数
        var pageNoTotal = component.get("v.pageNoTotal");
        // 遷移ページ総数
        var gotoPageNo = component.get("v.gotoPageNo");
        if (gotoPageNo <= 0 || $A.util.isEmpty(gotoPageNo)) {
            gotoPageNo = 1;
        } else if (gotoPageNo > pageNoTotal) {
            gotoPageNo = pageNoTotal;
        }

        component.set("v.pageNo" , gotoPageNo);

        // 開始インデックスと結束インデックスの編集
        helper.editStartAndEnd(component);

        // ページ変更する場合、処理コールバック
        var pageChangeEvent = component.getEvent('pageChangeCallback');
        if (!$A.util.isEmpty(pageChangeEvent)) {
            pageChangeEvent.fire();
        }
    },
    gotoFirstPage : function(component, event, helper) {
        // データはない場合、何もしない
        if (helper.isBlankRows(component)) {
            return;
        }
        component.set("v.pageNo" , 1);

        // 開始インデックスと結束インデックスの編集
        helper.editStartAndEnd(component);

        // ページ変更する場合、処理コールバック
        var pageChangeEvent = component.getEvent('pageChangeCallback');
        if (!$A.util.isEmpty(pageChangeEvent)) {
            pageChangeEvent.fire();
        }
    },
    gotoPrePage : function(component, event, helper) {
        // データはない場合、何もしない
        if (helper.isBlankRows(component)) {
            return;
        }

        // 今のページ数
        var pageNo = component.get("v.pageNo");
        pageNo--;
        if (pageNo < 1) {
            pageNo = 1;
        }

        component.set("v.pageNo" , pageNo);

        // 開始インデックスと結束インデックスの編集
        helper.editStartAndEnd(component);

        // ページ変更する場合、処理コールバック
        var pageChangeEvent = component.getEvent('pageChangeCallback');
        if (!$A.util.isEmpty(pageChangeEvent)) {
            pageChangeEvent.fire();
        }
    },
    gotoNextPage : function(component, event, helper) {
        // データはない場合、何もしない
        if (helper.isBlankRows(component)) {
            return;
        }

        // 今のページ数
        var pageNo = component.get("v.pageNo");
        pageNo++;
        // ページ総数
        var pageNoTotal = component.get("v.pageNoTotal");
        if (pageNo > pageNoTotal) {
            pageNo = pageNoTotal;
        }

        component.set("v.pageNo" , pageNo);

        // 開始インデックスと結束インデックスの編集
        helper.editStartAndEnd(component);

        // ページ変更する場合、処理コールバック
        var pageChangeEvent = component.getEvent('pageChangeCallback');
        if (!$A.util.isEmpty(pageChangeEvent)) {
            pageChangeEvent.fire();
        }
    },
    gotoLastPage : function(component, event, helper) {
        // データはない場合、何もしない
        if (helper.isBlankRows(component)) {
            return;
        }

        // ページ総数
        var pageNoTotal = component.get("v.pageNoTotal");

        component.set("v.pageNo" , pageNoTotal);

        // 開始インデックスと結束インデックスの編集
        helper.editStartAndEnd(component);

        // ページ変更する場合、処理コールバック
        var pageChangeEvent = component.getEvent('pageChangeCallback');
        if (!$A.util.isEmpty(pageChangeEvent)) {
            pageChangeEvent.fire();
        }
    },
    doRecordUp : function(component, event, helper) {
        console.log("in-------------");
        // データはない場合、何もしない
        var records = component.get("v.records");
        if ($A.util.isEmpty(records)) {
            return;
        }
        console.log("in-------------2");
        var selectRecordIdxs = [];
        var _index = 0;
        for (var recordObj of records) {
            if (recordObj.LineCheck__c) {
                selectRecordIdxs.push(_index);
            }
            _index++;
        }
        if ($A.util.isEmpty(selectRecordIdxs)) {
            return;
        }
        console.log(selectRecordIdxs);
        for (var selectRecordIdx of selectRecordIdxs) {
            helper.upRecord(records, selectRecordIdx);
        }
        console.log(records);

        component.set("v.records", records);
    },
    doRecordDown : function(component, event, helper) {
        // データはない場合、何もしない
        var records = component.get("v.records");
        if ($A.util.isEmpty(records)) {
            return;
        }
        var selectRecordIdxs = [];
        for (var i = records.length-1; i >= 0; i--) {
            if (records[i].LineCheck__c) {
                selectRecordIdxs.push(i);
            }
        }
        if ($A.util.isEmpty(selectRecordIdxs)) {
            return;
        }
        for (var selectRecordIdx of selectRecordIdxs) {
            helper.downRecord(records, selectRecordIdx);
        }

        component.set("v.records", records);
    }
})