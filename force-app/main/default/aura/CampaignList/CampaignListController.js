/**
 * Inject Campaigns List Component(CampaignListSubTabForCmp) / Billing List Component using tab
 *
 * @author joohyun lee
 */
({
    handleActive : function(component, event, helper) {
        const tab = event.getSource();
        console.log(tab.get('v.id'),' tab  Id');
        switch (tab.get('v.id')) {
            case 'Campaigns' :
                helper.injectComponent('c:CampaignListSubTabForCmp', {}, tab);
                break;
            case 'Billings' :
                helper.injectComponent('c:CreateBilling', {"isFromCampaign": false}, tab);
                break;
        }


    }
})