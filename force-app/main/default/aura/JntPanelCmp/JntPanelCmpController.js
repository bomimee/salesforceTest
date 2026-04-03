/**
 * 
 *
 * @author joohyun lee
 */
({
    doInit : function(component, event, helper) {
        // ボタン行あるかどうか
        var btnRowEnable = component.get("v.btnRowEnable");
        // 一行に列の数
        var columns = component.get("v.columns");
        // ボディ
        var bodyCmps = component.get("v.body");
        var bodyCmpArray = [];
        var bodyCmpRowArray = [];
        var btnCmpArray = [];
        var index = 0;
        for (var bodyCmp of bodyCmps) {
            if (btnRowEnable && bodyCmp.toString().indexOf('button') != -1) {
                btnCmpArray.push(bodyCmp);
                continue;
            }
            if (index % columns == 0) {
                bodyCmpRowArray = [];
                bodyCmpArray.push(bodyCmpRowArray);
            }
            bodyCmpRowArray.push(bodyCmp);
            index++;
        }
        component.set("v.bodyCmps", bodyCmpArray);
        component.set("v.btnCmps", btnCmpArray);
	}
})