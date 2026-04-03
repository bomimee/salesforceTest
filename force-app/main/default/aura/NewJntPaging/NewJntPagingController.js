/**
 * @description       :
 * @author            : geonsang.park@sobetec.com
 * @group             :
 * @last modified on  : 04-12-2024
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   02-14-2024   geonsang.park@sobetec.com   Initial Version
**/
({
    doRecordsChange: function (component, event, helper) {
        var records = component.get("v.records");
        if ($A.util.isEmpty(records)) {
            component.set("v.pageNo", 0);
            component.set("v.pageNoTotal", 0);
            component.set("v.gotoPageNo", 0);
            component.set("v.rowsTotal", 0);
            component.set('v.pageNoTotalList', 1);
        } else {
            var rowsTotal = records.length;
            if (rowsTotal == component.get("v.rowsTotal")) {
                return;
            }
            var pageRows = component.get("v.pageRowsOK");
            var pageNoTotal = Math.ceil(rowsTotal / pageRows);
            var pageNo = component.get("v.pageNo");
            if (pageNo > pageNoTotal) {
                pageNo = pageNoTotal;
            } else if ($A.util.isEmpty(pageNo) || pageNo <= 0) {
                pageNo = 1;
            }
            var gotoPageNo = component.get("v.gotoPageNo");
            if (gotoPageNo > pageNoTotal) {
                gotoPageNo = pageNoTotal;
            } else if ($A.util.isEmpty(gotoPageNo) || gotoPageNo <= 0) {
                gotoPageNo = 1;
            }

            component.set("v.pageNo", pageNo);
            component.set("v.pageNoTotal", pageNoTotal);
            component.set("v.gotoPageNo", gotoPageNo);
            component.set("v.rowsTotal", rowsTotal);

            // 초기 페이지 번호 목록 설정
            var initialPageNoList = [];
            for (var i = 1; i <= Math.min(pageNoTotal, 10); i++) {
                initialPageNoList.push(i);
            }
            component.set("v.pageNoTotalList", initialPageNoList);

            // 페이지 번호 초기화
            component.set("v.pageNo", 1);
            // const pageNoTotalList = Array.from({length:component.get('v.pageNoTotal')},(v,k)=>k+1);
            // component.set('v.pageNoTotalList', pageNoTotalList);
            component.set('v.activePage', 1);
            helper.editStartAndEnd(component);
        }
    },
    doPageRowsChange: function (component, event, helper) {
        let pageRows = event.getSource().get('v.value');
        var rowsTotal = component.get("v.rowsTotal");
        var pageNoTotal = Math.ceil(rowsTotal / pageRows);
        var pageNo = component.get("v.pageNo");
        if (pageNo > pageNoTotal) {
            pageNo = pageNoTotal;
        }

        component.set("v.pageNo", pageNo);
        component.set("v.pageNoTotal", pageNoTotal);
        component.set('v.selectedTotalRows', 0);
        component.set('v.selectedTotalCost', 0);
        component.set("v.pageRowsOK", pageRows);
        // 초기 페이지 번호 목록 설정
        var initialPageNoList = [];
        for (var i = 1; i <= Math.min(pageNoTotal, 10); i++) {
            initialPageNoList.push(i);
        }
        component.set("v.pageNoTotalList", initialPageNoList);

        // 페이지 번호 초기화
        component.set("v.pageNo", 1);
        // const pageNoTotalList = Array.from({length:component.get('v.pageNoTotal')},(v,k)=>k+1);
        // component.set('v.pageNoTotalList', pageNoTotalList);
        helper.isDataClearEvent(component);
        helper.editStartAndEnd(component);
    },
    gotoFirstPage: function (component, event, helper) {
        if (helper.isBlankRows(component)) {
            return;
        }
        component.set("v.pageNo", 1);
        component.set('v.activePage', 1);
        helper.updatePageNoTotalList(component, 1);
        helper.editStartAndEnd(component);

        var pageChangeEvent = component.getEvent('NewPageChangeCallback');
        if (!$A.util.isEmpty(pageChangeEvent)) {
            pageChangeEvent.fire();
        }
        helper.isDataClearEvent(component);
    },
    gotoPrePage: function (component, event, helper) {
        if (helper.isBlankRows(component)) {
            return;
        }

        var pageNo = component.get("v.pageNo");
        pageNo--;
        if (pageNo < 1) {
            pageNo = 1;
        }

        component.set("v.pageNo", pageNo);
        component.set('v.activePage', pageNo);
        helper.updatePageNoTotalList(component, pageNo);
        helper.editStartAndEnd(component);

        var pageChangeEvent = component.getEvent('NewPageChangeCallback');
        if (!$A.util.isEmpty(pageChangeEvent)) {
            pageChangeEvent.fire();
        }
        helper.isDataClearEvent(component);
    },
    gotoNextPage: function (component, event, helper) {
        if (helper.isBlankRows(component)) {
            return;
        }

        var pageNo = component.get("v.pageNo");
        pageNo++;

        var pageNoTotal = component.get("v.pageNoTotal");

        if (pageNo > pageNoTotal) {
            pageNo = pageNoTotal;
        }

        component.set("v.pageNo", pageNo);
        component.set('v.activePage', pageNo);
        helper.updatePageNoTotalList(component, pageNo);
        helper.editStartAndEnd(component);

        var pageChangeEvent = component.getEvent('NewPageChangeCallback');
        if (!$A.util.isEmpty(pageChangeEvent)) {
            pageChangeEvent.fire();
        }
        helper.isDataClearEvent(component);
    },
    gotoLastPage: function (component, event, helper) {
        if (helper.isBlankRows(component)) {
            return;
        }

        var pageNoTotal = component.get("v.pageNoTotal");
        component.set("v.pageNo", pageNoTotal);
        component.set('v.activePage', pageNoTotal);
        helper.updatePageNoTotalList(component, pageNoTotal);
        helper.editStartAndEnd(component);

        var pageChangeEvent = component.getEvent('NewPageChangeCallback');
        if (!$A.util.isEmpty(pageChangeEvent)) {
            pageChangeEvent.fire();
        }
        helper.isDataClearEvent(component);
    },
    handleClick: function (component, event, helper) {
        if (helper.isBlankRows(component)) {
            return;
        }
        let pageNo = event.getSource().get('v.label');
        var pageNoTotal = component.get("v.pageNoTotal");
        if (pageNo > pageNoTotal) {
            pageNo = pageNoTotal;
        }

        component.set("v.pageNo", pageNo);
        component.set('v.activePage', pageNo);

        helper.editStartAndEnd(component);

        var pageChangeEvent = component.getEvent('NewPageChangeCallback');
        if (!$A.util.isEmpty(pageChangeEvent)) {
            pageChangeEvent.fire();
        }
        helper.isDataClearEvent(component);
    },

})