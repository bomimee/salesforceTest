/**
 * @description       :
 * @author            : sangil.park@sobetec.com
 * @group             :
 * @last modified on  : 01-05-2026
 * @last modified by  : JangJunHee
**/
public without sharing class BillingPublishController {

    /*
     * 	@Description
     * 	- 세금계산서 취소 항목 List Data Getter
     *
     * 	@Parameter
     * 	- bdIDS 	: Billing Detail IDS
     *  - costType 	: 취소 할 비용 Type
     */
    @AuraEnabled
    public static List<BillingCancelPreview> getCancelData(List<String> bdIDS, String costType){
        List<BillingCancelPreview> resList 	= new List<BillingCancelPreview>();
        List<BillingDetail__c> bdList 		= [SELECT ID, Name, DeadlineDate__c, AgencyCommissionForBilling__c, MediaCommissionForBilling__c, BillingCost__c,
                                               FM_Vendor__c, FM_Client__c, BillingType__c, ACBillingNumber__c, MCBillingNumber__c, GCBillingNumber__c,
                                               ACCustomerTypeFinal__c, MCCustomerTypeFinal__c, GCCustomerTypeFinal__c,
                                               ACBillingNumberFinal__c, MCBillingNumberFinal__c, GCBillingNumberFinal__c,
                                               IsACBillingFinal__c, IsMCBillingFinal__c, IsGCBillingFinal__c
                                               FROM BillingDetail__c
                                               WHERE ID IN: bdIDS];

        try{
            String billingKey = '';
            Boolean isEditBilling = false;

            // 수정 된 계산서
            if(costType == 'AC_O_M' || costType == 'G_AC_O_M' || costType == 'AC_O_T' || costType == 'G_AC_O_T'){
                if(bdList[0].IsACBillingFinal__c){
                    isEditBilling = true;
                    billingKey = bdList[0].ACBillingNumberFinal__c;
                }
                else{
                    billingKey = bdList[0].ACBillingNumber__c;
                }
            }
            else if(costType == 'MC_O_M' || costType == 'G_MC_O_M'){
                if(bdList[0].IsMCBillingFinal__c){
                    isEditBilling = true;
                    billingKey = bdList[0].MCBillingNumberFinal__c;
                }
                else{
                    billingKey = bdList[0].MCBillingNumber__c;
                }
            }
            else if(costType == 'GC_O_M' || costType == 'GC_O_T' || costType == 'G_GC_O_M' || costType == 'G_GC_O_T' ||
                    costType == 'GC_AC_T' || costType == 'GC_AC_T' || costType == 'G_GC_AC_T' || costType == 'G_GC_AC_T' || 
                    costType == 'GC_M_AC_M' || costType == 'GC_T_AC_T' || costType == 'GC_M_AC_T' || costType == 'GC_AC_CN_T' || 
                    costType == 'G_GC_M_AC_M' || costType == 'G_GC_T_AC_T' || costType == 'G_GC_M_AC_T' || costType == 'G_GC_AC_CN_T' || 
                    costType == 'PNG' || costType == 'GC' || costType == 'GCT'){
                if(bdList[0].IsGCBillingFinal__c){
                    isEditBilling = true;
                    billingKey = bdList[0].GCBillingNumberFinal__c;
                }
                else{
                    billingKey = bdList[0].GCBillingNumber__c;
                }
            }

            String sQuery = 'SELECT ID, Name, DeadlineDate__c, AgencyCommissionForBilling__c, MediaCommissionForBilling__c, BillingCost__c, FM_Vendor__c, FM_Client__c, BillingType__c, ACBillingNumber__c, MCBillingNumber__c, GCBillingNumber__c FROM BillingDetail__c';
            String wQuery = ' WHERE ';
            if(isEditBilling){
                if(costType == 'AC_O_M' || costType == 'G_AC_O_M' || costType == 'AC_O_T' || costType == 'G_AC_O_T'){
                    wQuery += 'ACBillingNumberFinal__c =: billingKey';
                }else if(costType == 'MC_O_M' || costType == 'G_MC_O_M'){
                    wQuery += 'MCBillingNumberFinal__c =: billingKey';
                }else{
                    wQuery += 'GCBillingNumberFinal__c =: billingKey';
                }
            }else{
                if(costType == 'AC_O_M' || costType == 'G_AC_O_M' || costType == 'AC_O_T' || costType == 'G_AC_O_T'){
                    wQuery += 'ACBillingNumber__c =: billingKey';
                }else if(costType == 'MC_O_M' || costType == 'G_MC_O_M'){
                    wQuery += 'MCBillingNumber__c =: billingKey';
                }else{
                    wQuery += 'GCBillingNumber__c =: billingKey';
                }                
            }

            System.debug('totQuery : ' + sQuery + wQuery);
            List<sObject> sObjectList = Database.query(sQuery + wQuery);

            if(sObjectList.size() == 0){
                return resList;
            }else{
				SET<ID> vendorIDS 			= new SET<ID>();
                SET<ID> clientIDS 			= new SET<ID>();
                Map<ID, String> customerMap = new Map<ID, String>();

                List<BillingDetail__c> targetList = (List<BillingDetail__c>) sObjectList;
                for(BillingDetail__c obj : targetList){
                    // Vendor, Client Mapping 을 위한 ID ADD
                    if(String.isNotEmpty(obj.FM_Vendor__c)) vendorIDS.add(obj.FM_Vendor__c);
                    if(String.isNotEmpty(obj.FM_Client__c)) clientIDS.add(obj.FM_Client__c);

                    // Preview Data Mapping
                    BillingCancelPreview data 	= new BillingCancelPreview();
                    data.ApprovalNumber			= billingKey;
                    data.DeadLineDate			= obj.DeadlineDate__c;
                    data.ACCost					= obj.AgencyCommissionForBilling__c;
                    data.MCCost					= obj.MediaCommissionForBilling__c;
                    data.GCcost					= obj.BillingCost__c;
                    // Vendor, Client ID 값으로 임시 매핑
                    data.Vendor					= obj.FM_Vendor__c;
                    data.Client					= obj.FM_Client__c;
                    data.BillingType			= obj.BillingType__c;
                    resList.add(data);
                }

                System.debug('>> resList ' + resList);

                List<Vendor__c> vendorList = [SELECT ID, Name FROM Vendor__c WHERE ID IN : vendorIDS];
                for(Vendor__c obj : vendorList){
                    customerMap.put(obj.Id, obj.Name);
                }

				List<Client__c> clientList = [SELECT ID, Name FROM Client__c WHERE ID IN : clientIDS];
                for(Client__c obj : clientList){
                    customerMap.put(obj.Id, obj.Name);
                }

				// Vendor, Client 재 매핑
                for(BillingCancelPreview obj : resList){
                    obj.Vendor		= String.isEmpty(customerMap.get(obj.Vendor)) ? '' : customerMap.get(obj.Vendor);
                    obj.Client		= String.isEmpty(customerMap.get(obj.Client)) ? '' : customerMap.get(obj.Client);
                }
            }
        }catch(Exception e){
            System.debug('Exception Error : ' + e.getMessage());
        }
        return resList;
    }

    /*
     *	@Description
     * 	- 세금계산서 취소 Validation
     *
     * 	@Parameter
     * 	- bdIDS : Billing Detail IDS
     *
     */
    @AuraEnabled
    public static cancelSelectOption billingCancelValidation(List<String> bdIDS, String samartBillingNumber){
        cancelSelectOption res = new cancelSelectOption();
        try{
            if(bdIDS.size() > 1){
                res.resWrapper.isSuccess = false;
                res.resWrapper.errMsg	 = 'Only one billing detail can be selected.';
                return res;
            }else{
                BillingDetail__c bd	= [SELECT ID, Name, FM_Client__c, FM_Vendor__c, Tax__c, InvoiceDescription__c, BillingCost__c, MediaCommissionForBilling__c, AgencyCommissionForBilling__c,
                                       ACBillingNumber__c, MCBillingNumber__c, GCBillingNumber__c, ACBillingType__c, MCBillingType__c, GCBillingType__c, ACConversationID__c, MCConversationID__c, GCConversationID__c,
                                       ACCustomerType__c, MCCustomerType__c, GCCustomerType__c, ACBillingNumberFinal__c,  MCBillingNumberFinal__c, GCBillingNumberFinal__c, 
                                       Cost_Type__c, Cost_Type_Final__c, AC_Cost_Type__c, AC_Cost_Type_Final__c, MC_Cost_Type__c, MC_Cost_Type_Final__c
                                       FROM BillingDetail__c
                                       WHERE ID =: bdIDS[0]];
                System.debug(bdIDS[0]);
                String costType = bd.Cost_Type__c;
                String costTypeFinal = bd.Cost_Type_Final__c;
                String ACCostType = bd.AC_Cost_Type__c;
                String ACCostTypeFinal = bd.AC_Cost_Type_Final__c;
                String MCCostType = bd.MC_Cost_Type__c;
                String MCCostTypeFinal = bd.MC_Cost_Type_Final__c;                
                if((String.isNotEmpty(bd.ACBillingNumber__c) || String.isNotEmpty(bd.ACBillingNumberFinal__c)) && (String.isNotEmpty(bd.GCBillingNumber__c) || String.isNotEmpty(bd.GCBillingNumberFinal__c))){                    
                    if(bd.ACBillingNumber__c != null && bd.GCBillingNumber__c != null){
                        if(bd.ACBillingNumberFinal__c != null && bd.GCBillingNumberFinal__c != null){
                            if(bd.ACBillingNumberFinal__c == bd.GCBillingNumberFinal__c){
                                if(String.isNotEmpty(costTypeFinal) && String.isNotEmpty(ACCostTypeFinal)){
                                    switch on costTypeFinal {                                        
                                        when 'GC_AC_T' {
                                            res.Options.add(new CustomSelectOption('GroupM-Centric Media cost + AC Total (Multi-Line)', costTypeFinal));
                                        }
                                        when 'G_GC_AC_T' {
                                            res.Options.add(new CustomSelectOption('Client-Centric Media cost + AC Total (Multi-Line)', costTypeFinal));
                                        }
                                        when 'GC_M_AC_M' {
                                            res.Options.add(new CustomSelectOption('GroupM-Centric Media cost Multi-Line + AC Multi-Line', costTypeFinal));
                                        }
                                        when 'G_GC_M_AC_M' {
                                            res.Options.add(new CustomSelectOption('Client-Centric Media cost Multi-Line + AC Multi-Line', costTypeFinal));
                                        }
                                        when 'GC_T_AC_T' {
                                            res.Options.add(new CustomSelectOption('GroupM-Centric Media cost Total (Single-Line) + AC Total (Single-Line)', costTypeFinal));
                                        }
                                        when 'G_GC_T_AC_T' {
                                            res.Options.add(new CustomSelectOption('Client-Centric Media cost Total (Single-Line) + AC Total (Single-Line)', costTypeFinal));
                                        }
                                        when 'GC_M_AC_T' {
                                            res.Options.add(new CustomSelectOption('GroupM-Centric Media cost Multi-Line + AC Total (Single-Line)', costTypeFinal));
                                        }
                                        when 'G_GC_M_AC_T' {
                                            res.Options.add(new CustomSelectOption('Client-Centric Media cost Multi-Line + AC Total (Single-Line)', costTypeFinal));
                                        }
                                        when 'GC_AC_CN_T' {
                                            res.Options.add(new CustomSelectOption('GroupM-Centric Media cost + Agency Commission + Credit Note (Single-Line)', costTypeFinal));
                                        }
                                        when 'G_GC_AC_CN_T' {
                                            res.Options.add(new CustomSelectOption('Client-Centric Media cost + Agency Commission + Credit Note (Single-Line)', costTypeFinal));
                                        }
                                        when 'PNG' {
                                            res.Options.add(new CustomSelectOption('GroupM-Centric Media Cost, Agency Commission, Amec fee, Coupang fee, Employee fee', costTypeFinal));
                                        }                                        
                                    }
                                }else{
                                    res.Options.add(new CustomSelectOption('Media Cost + Agency Commission', 'GC_M_AC_T'));
                                }
                            }
                        }else{
                            if(bd.ACBillingNumber__c == bd.GCBillingNumber__c){
                                if(String.isNotEmpty(costType) && String.isNotEmpty(ACCostType)){
                                    switch on costType {
                                        when 'GC_AC_T' {
                                            res.Options.add(new CustomSelectOption('GroupM-Centric Media cost + AC Total (Multi-Line)', costType));
                                        }
                                        when 'G_GC_AC_T' {
                                            res.Options.add(new CustomSelectOption('Client-Centric Media cost + AC Total (Multi-Line)', costType));
                                        }
                                        when 'GC_M_AC_M' {
                                            res.Options.add(new CustomSelectOption('GroupM-Centric Media cost Multi-Line + AC Multi-Line', costType));
                                        }
                                        when 'G_GC_M_AC_M' {
                                            res.Options.add(new CustomSelectOption('Client-Centric Media cost Multi-Line + AC Multi-Line', costType));
                                        }
                                        when 'GC_T_AC_T' {
                                            res.Options.add(new CustomSelectOption('GroupM-Centric Media cost Total (Single-Line) + AC Total (Single-Line)', costType));
                                        }
                                        when 'G_GC_T_AC_T' {
                                            res.Options.add(new CustomSelectOption('Client-Centric Media cost Total (Single-Line) + AC Total (Single-Line)', costType));
                                        }
                                        when 'GC_M_AC_T' {
                                            res.Options.add(new CustomSelectOption('GroupM-Centric Media cost Multi-Line + AC Total (Single-Line)', costType));
                                        }
                                        when 'G_GC_M_AC_T' {
                                            res.Options.add(new CustomSelectOption('Client-Centric Media cost Multi-Line + AC Total (Single-Line)', costType));
                                        }
                                        when 'GC_AC_CN_T' {
                                            res.Options.add(new CustomSelectOption('GroupM-Centric Media cost + Agency Commission + Credit Note (Single-Line)', costType));
                                        }
                                        when 'G_GC_AC_CN_T' {
                                            res.Options.add(new CustomSelectOption('Client-Centric Media cost + Agency Commission + Credit Note (Single-Line)', costType));
                                        }
                                        when 'PNG' {
                                            res.Options.add(new CustomSelectOption('GroupM-Centric Media Cost, Agency Commission, Amec fee, Coupang fee, Employee fee', costType));
                                        }
                                    }
                                }else{
                                    res.Options.add(new CustomSelectOption('Media Cost + Agency Commission', 'GC_M_AC_T'));
                                }
                            }
                        }
                    }else if(bd.ACBillingNumber__c != null || bd.GCBillingNumber__c != null){
                        if(bd.ACBillingNumberFinal__c != null && bd.GCBillingNumberFinal__c != null){
                            if(bd.ACBillingNumberFinal__c == bd.GCBillingNumberFinal__c){
                                if(String.isNotEmpty(costTypeFinal) && String.isNotEmpty(ACCostTypeFinal)){
                                    switch on costTypeFinal {
                                        when 'GC_AC_T' {
                                            res.Options.add(new CustomSelectOption('GroupM-Centric Media cost + AC Total (Multi-Line)', costTypeFinal));
                                        }
                                        when 'G_GC_AC_T' {
                                            res.Options.add(new CustomSelectOption('Client-Centric Media cost + AC Total (Multi-Line)', costTypeFinal));
                                        }
                                        when 'GC_M_AC_M' {
                                            res.Options.add(new CustomSelectOption('GroupM-Centric Media cost Multi-Line + AC Multi-Line', costTypeFinal));
                                        }
                                        when 'G_GC_M_AC_M' {
                                            res.Options.add(new CustomSelectOption('Client-Centric Media cost Multi-Line + AC Multi-Line', costTypeFinal));
                                        }
                                        when 'GC_T_AC_T' {
                                            res.Options.add(new CustomSelectOption('GroupM-Centric Media cost Total (Single-Line) + AC Total (Single-Line)', costTypeFinal));
                                        }
                                        when 'G_GC_T_AC_T' {
                                            res.Options.add(new CustomSelectOption('Client-Centric Media cost Total (Single-Line) + AC Total (Single-Line)', costTypeFinal));
                                        }
                                        when 'GC_M_AC_T' {
                                            res.Options.add(new CustomSelectOption('GroupM-Centric Media cost Multi-Line + AC Total (Single-Line)', costTypeFinal));
                                        }
                                        when 'G_GC_M_AC_T' {
                                            res.Options.add(new CustomSelectOption('Client-Centric Media cost Multi-Line + AC Total (Single-Line)', costTypeFinal));
                                        }
                                        when 'GC_AC_CN_T' {
                                            res.Options.add(new CustomSelectOption('GroupM-Centric Media cost + Agency Commission + Credit Note (Single-Line)', costTypeFinal));
                                        }
                                        when 'G_GC_AC_CN_T' {
                                            res.Options.add(new CustomSelectOption('Client-Centric Media cost + Agency Commission + Credit Note (Single-Line)', costTypeFinal));
                                        }
                                        when 'PNG' {
                                            res.Options.add(new CustomSelectOption('GroupM-Centric Media Cost, Agency Commission, Amec fee, Coupang fee, Employee fee', costTypeFinal));
                                        }                                        
                                    }
                                }else{
                                    res.Options.add(new CustomSelectOption('Media Cost + Agency Commission', 'GC_M_AC_T'));
                                }
                            }
                        }
                    }
                }
                
                if((String.isNotEmpty(bd.ACBillingNumber__c) || String.isNotEmpty(bd.ACBillingNumberFinal__c)) && (bd.ACBillingNumber__c == samartBillingNumber || bd.ACBillingNumberFinal__c == samartBillingNumber)){
                    if(String.isNotEmpty(ACCostType) && String.isEmpty(ACCostTypeFinal)){
                        switch on ACCostType {
                            when 'AC_O_M' {
                                res.Options.add(new CustomSelectOption('GroupM-Centric Agency Commission Multi-Line', ACCostType));
                            }
                            when 'G_AC_O_M' {
                                res.Options.add(new CustomSelectOption('Client-Centric Agency Commission Multi-Line', ACCostType));
                            }
                            when 'AC_O_T' {
                                res.Options.add(new CustomSelectOption('GroupM-Centric Agency Commission Total(Single-Line)', ACCostType));
                            }
                            when 'G_AC_O_T' {
                                res.Options.add(new CustomSelectOption('Client-Centric Agency Commission Total(Single-Line)', ACCostType));
                            }
                        }
                    }else if(String.isNotEmpty(ACCostType) && String.isNotEmpty(ACCostTypeFinal)){
                        switch on ACCostTypeFinal {
                            when 'AC_O_M' {
                                res.Options.add(new CustomSelectOption('GroupM-Centric Agency Commission Multi-Line', ACCostTypeFinal));
                            }
                            when 'G_AC_O_M' {
                                res.Options.add(new CustomSelectOption('Client-Centric Agency Commission Multi-Line', ACCostTypeFinal));
                            }
                            when 'AC_O_T' {
                                res.Options.add(new CustomSelectOption('GroupM-Centric Agency Commission Total(Single-Line)', ACCostTypeFinal));
                            }
                            when 'G_AC_O_T' {
                                res.Options.add(new CustomSelectOption('Client-Centric Agency Commission Total(Single-Line)', ACCostTypeFinal));
                            }
                        }
                    }else{
                        if(String.isEmpty(ACCostType) && String.isEmpty(ACCostTypeFinal)){
                            if((String.isNotEmpty(bd.ACBillingNumber__c) && String.isNotEmpty(bd.GCBillingNumber__c)) && (bd.ACBillingNumber__c != bd.GCBillingNumber__c)){
                                res.Options.add(new CustomSelectOption('Agency Commission', 'AC_O_M'));
                            }else if((String.isNotEmpty(bd.ACBillingNumberFinal__c) && String.isNotEmpty(bd.GCBillingNumberFinal__c)) && (bd.ACBillingNumberFinal__c != bd.GCBillingNumberFinal__c)){
                                res.Options.add(new CustomSelectOption('Agency Commission', 'AC_O_M'));
                            }else if(String.isNotEmpty(bd.ACBillingNumber__c) && String.isEmpty(bd.GCBillingNumber__c)){
                                res.Options.add(new CustomSelectOption('Agency Commission', 'AC_O_M'));
                            }
                        }else{
                            switch on ACCostTypeFinal {
                                when 'AC_O_M' {
                                    res.Options.add(new CustomSelectOption('GroupM-Centric Agency Commission Multi-Line', ACCostTypeFinal));
                                }
                                when 'G_AC_O_M' {
                                    res.Options.add(new CustomSelectOption('Client-Centric Agency Commission Multi-Line', ACCostTypeFinal));
                                }
                                when 'AC_O_T' {
                                    res.Options.add(new CustomSelectOption('GroupM-Centric Agency Commission Total(Single-Line)', ACCostTypeFinal));
                                }
                                when 'G_AC_O_T' {
                                    res.Options.add(new CustomSelectOption('Client-Centric Agency Commission Total(Single-Line)', ACCostTypeFinal));
                                }
                            }
                        }
                    }
                }
                
                if((String.isNotEmpty(bd.GCBillingNumber__c) || String.isNotEmpty(bd.GCBillingNumberFinal__c)) && (bd.GCBillingNumber__c == samartBillingNumber || bd.GCBillingNumberFinal__c == samartBillingNumber)){
                    if(String.isNotEmpty(costType) && String.isEmpty(costTypeFinal)){
                        switch on costType {
                            when 'GC_O_M' {
                                res.Options.add(new CustomSelectOption('GroupM-Centric Media Cost Multi-Line', costType));
                            }
                            when 'G_GC_O_M' {
                                res.Options.add(new CustomSelectOption('Client-Centric Media Cost Multi-Line', costType));
                            }
                            when 'GC_O_T' {
                                res.Options.add(new CustomSelectOption('GroupM-Centric Media Cost Total(Single-Line)', costType));
                            }
                            when 'G_GC_O_T' {
                                res.Options.add(new CustomSelectOption('Client-Centric Media Cost Total(Single-Line)', costType));
                            }
                            when 'GC' {
                                res.Options.add(new CustomSelectOption('Consignment Media Cost', costType));
                            }
                            when 'GCT' {
                                res.Options.add(new CustomSelectOption('Consignment Media Cost(Total)', costType));
                            }
                        }
                    }else if(String.isNotEmpty(costType) && String.isNotEmpty(costTypeFinal)){
                        switch on costTypeFinal {
                            when 'GC_O_M' {
                                res.Options.add(new CustomSelectOption('GroupM-Centric Media Cost Multi-Line', costTypeFinal));
                            }
                            when 'G_GC_O_M' {
                                res.Options.add(new CustomSelectOption('Client-Centric Media Cost Multi-Line', costTypeFinal));
                            }
                            when 'GC_O_T' {
                                res.Options.add(new CustomSelectOption('GroupM-Centric Media Cost Total(Single-Line)', costTypeFinal));
                            }
                            when 'G_GC_O_T' {
                                res.Options.add(new CustomSelectOption('Client-Centric Media Cost Total(Single-Line)', costTypeFinal));
                            }
                            when 'GC' {
                                res.Options.add(new CustomSelectOption('Consignment Media Cost', costTypeFinal));
                            }
                            when 'GCT' {
                                res.Options.add(new CustomSelectOption('Consignment Media Cost(Total)', costTypeFinal));
                            }
                        }
                    }else{
                        if(String.isEmpty(costType) && String.isEmpty(costTypeFinal)){
                            if((String.isNotEmpty(bd.GCBillingNumber__c) && String.isNotEmpty(bd.ACBillingNumber__c)) && (bd.GCBillingNumber__c != bd.ACBillingNumber__c)){
                                res.Options.add(new CustomSelectOption('Media Cost', 'GC_O_M'));
                            }else if((String.isNotEmpty(bd.GCBillingNumberFinal__c) && String.isNotEmpty(bd.ACBillingNumberFinal__c)) && (bd.GCBillingNumberFinal__c != bd.ACBillingNumberFinal__c)){
                                res.Options.add(new CustomSelectOption('Media Cost', 'GC_O_M'));
                            }else if(String.isNotEmpty(bd.GCBillingNumber__c) && String.isEmpty(bd.ACBillingNumber__c)){
                                res.Options.add(new CustomSelectOption('Media Cost', 'GC_O_M'));
                            }
                        }else{
                            switch on costTypeFinal {
                                when 'GC_O_M' {
                                    res.Options.add(new CustomSelectOption('GroupM-Centric Media Cost Multi-Line', costTypeFinal));
                                }
                                when 'G_GC_O_M' {
                                    res.Options.add(new CustomSelectOption('Client-Centric Media Cost Multi-Line', costTypeFinal));
                                }
                                when 'GC_O_T' {
                                    res.Options.add(new CustomSelectOption('GroupM-Centric Media Cost Total(Single-Line)', costTypeFinal));
                                }
                                when 'G_GC_O_T' {
                                    res.Options.add(new CustomSelectOption('Client-Centric Media Cost Total(Single-Line)', costTypeFinal));
                                }
                                when 'GC' {
                                    res.Options.add(new CustomSelectOption('Consignment Media Cost', costTypeFinal));
                                }
                                when 'GCT' {
                                    res.Options.add(new CustomSelectOption('Consignment Media Cost(Total)', costTypeFinal));
                                }
                            }
                        }
                        
                    }
                } 
                
                if((String.isNotEmpty(bd.MCBillingNumber__c) || String.isNotEmpty(bd.MCBillingNumberFinal__c)) && (bd.MCBillingNumber__c == samartBillingNumber || bd.MCBillingNumberFinal__c == samartBillingNumber)){
                    if(String.isNotEmpty(MCCostType) && String.isEmpty(MCCostTypeFinal)){
                        switch on MCCostType {
                            when 'MC_O_M' {
                                res.Options.add(new CustomSelectOption('GroupM-Centric Media Commission Multi-Line', MCCostType));
                            }
                            when 'G_MC_O_M' {
                                res.Options.add(new CustomSelectOption('Client-Centric Media Commission Multi-Line', MCCostType));
                            }
                        }
                    }else if(String.isNotEmpty(MCCostType) && String.isNotEmpty(MCCostTypeFinal)){
                        switch on MCCostTypeFinal {
                            when 'MC_O_M' {
                                res.Options.add(new CustomSelectOption('GroupM-Centric Media Commission Multi-Line', MCCostTypeFinal));
                            }
                            when 'G_MC_O_M' {
                                res.Options.add(new CustomSelectOption('Client-Centric Media Commission Multi-Line', MCCostTypeFinal));
                            }
                        }
                    }else{
                        res.Options.add(new CustomSelectOption('Media Commission', 'MC_O_M'));
                    }                    
                }
                System.debug('res.Options :: ' + res.Options);
                if(res.Options.size() == 0){
                    res.resWrapper.isSuccess = false;
                    res.resWrapper.errMsg	 = 'There are no cancelable tax invoices.';
                    return res;
                }
            }
        }catch(Exception e){
            res.resWrapper.isSuccess = false;
            res.resWrapper.errMsg	 = e.getMessage();
        }
        return res;
    }

    /*
     * @Description
     * 	- 세금계산서 발행용 Wrapper Initialize
     */
    @AuraEnabled
    public Static BillingSendWrapper InitSubmitWrapper(){
        return new BillingSendWrapper();
    }

    /*
     * @Description
     * 	- XML 특수문자 이슈 방지를 위한  CDATA 처리
     *  - 2025.11.20 특수문자 공백 처리 (\u200B)
     *
     * @Parameter
     * 	- keyword	: 처리할 키워드
     */
    @AuraEnabled
    public Static String formatedCDATA(String keyword){
        if(!String.isEmpty(keyword)) keyword.replace('\u200B', ' ');  
        return '<![CDATA[' + keyword + ']]>';
    }

    /*
     * @Description
     * 	- Billing Preview에 표출되는 사업자 등록번호 formated
     *
     * @Parameter
     * 	- businessNumber	: 사업자 등록번호
     */
    @AuraEnabled
    public Static String formatedBusinessNum(String businessNumber){
        String formatStr 	= '';
        formatStr			= String.isBlank(businessNumber) ? '' : businessNumber.replaceAll('-', '');
        if(formatStr.length() == 10){
            formatStr		= formatStr.left(3) + '-' + formatStr.subString(3,5) + '-' + formatStr.right(5);
            return formatStr;
        }else{
            return businessNumber;
        }
    }

    /*
     * @Description
     * 	- Billing Preview를 위한 Getter
     *
     * @Parameter
     * 	- BillingSendWrapper	: 발행 할 세금계산서 정보 Wrapper
     */
    @AuraEnabled
    public Static BillingSendWrapper getPreviewData(BillingSendWrapper wrapper, String type){
        ResultWrapper calloutResult = new ResultWrapper();
        try{
            // Tot 금액 누적으로 인한 금액 Initialize
            wrapper.totTax 		= 0;
            wrapper.totAmount 	= 0;

            System.debug('wrapper.bdIDS : ' + wrapper.bdIDS);
            if(wrapper.bdIDS.size() > 0){
                List<String> newBdIDS = wrapper.bdIDS;
                String strSql = 'SELECT \n';
                strSql += ' ID, Name, FM_Client__c, FM_Vendor__c, Tax__c, InvoiceDescription__c, BillingCost__c, MediaCommissionForBilling__c, AgencyCommissionForBilling__c, \n';
                strSql += ' ACBillingNumber__c, MCBillingNumber__c, GCBillingNumber__c, PO_Number__c, Billing__r.Name, Billing__r.PO_Number__c, MediaPlanDetail__r.Client_Name__c, MediaPlanDetail__r.Product_Name__c, MediaPlanDetail__r.Media_Type__c, \n';
                strSql += ' IsACBillingFinal__c, IsMCBillingFinal__c, IsGCBillingFinal__c, BillDescription1__c, BillDescription2__c, BillDescription3__c, BillDescription4__c, \n';
                strSql += ' ACBillingNumberFinal__c, MCBillingNumberFinal__c, GCBillingNumberFinal__c, Billing__r.Campaign__r.RecordType.Name, Agency_commission_narration__c, Media_cost_narration__c, \n';
                strSql += ' ACBillingType__c, MCBillingType__c, GCBillingType__c, ACConversationID__c, MCConversationID__c, GCConversationID__c, MediaPlan__r.MediaSubtype__c, \n';
                strSql += ' ACCustomerType__c, MCCustomerType__c, GCCustomerType__c, DeadlineDate__c, ACCustomerTypeFinal__c, MCCustomerTypeFinal__c, GCCustomerTypeFinal__c, ACBillingTypeFinal__c, Line_Number__c, \n';
                strSql += ' MCBillingTypeFinal__c, GCBillingTypeFinal__c, ACConversationIDFinal__c, MCConversationIDFinal__c, GCConversationIDFinal__c, Billing__r.Invoice_Date__c, \n';
                strSql += ' Billing__r.TaxBillContactName1__c, Billing__r.TaxBillContactEmail1__c, Billing__r.TaxBillContactName2__c, Billing__r.TaxBillContactEmail2__c, Billing__r.InvoiceProduct__c, Billing__r.Campaign__r.Product__r.Name,\n';
                strSql += ' Billing__r.BillingClient__r.Name, MediaPlanDetail__r.Vendor__r.Tax__c, Credit_Note__c, Credit_Note_Tax__c, PNG_Remark__c \n';
                strSql += ' FROM \n';
                strSql += ' BillingDetail__c \n';
                strSql += ' WHERE \n';
                strSql += ' ID IN :newBdIDS AND ((Credit_Note__c = true AND Credit_Note_Tax__c = true) OR Credit_Note__c = false)\n';
                if(wrapper.costType.contains('G_')){
                    strSql += ' ORDER BY \n';
                    strSql += ' Line_Number__c';
                }
                System.debug(strSql);
                List<BillingDetail__c> bdList = new List<BillingDetail__c>();
                bdList = Database.query(strSql);                
                
                System.debug(bdList);
                
                String desc1 = String.isNotEmpty(bdList[0].Billing__r.Name) ? bdList[0].Billing__r.Name : '';
                if(bdList.size() > 1){
                    for(BillingDetail__c obj : bdList){
                        if(String.isNotBlank(obj.BillDescription1__c)){
                            desc1 += ', ' + obj.BillDescription1__c;
                        }
                    }
                }else if(bdList.size() == 1 && String.isNotBlank(bdList[0].BillDescription1__c)){
                    desc1 += ', ' + bdList[0].BillDescription1__c;
                }
                wrapper.Description1			= desc1;
                wrapper.InitDescription1        = String.isNotEmpty(bdList[0].Billing__r.Name) 			? bdList[0].Billing__r.Name : '';
                String desc2 = String.isNotEmpty(bdList[0].Billing__r.PO_Number__c) 			? bdList[0].Billing__r.PO_Number__c : '';
                if(bdList.size() > 1){
                    for(BillingDetail__c obj : bdList){
                        if(String.isNotBlank(obj.BillDescription2__c)){
                            desc2 += ', ' + obj.BillDescription2__c;
                        }
                    }
                }else if(bdList.size() == 1 && String.isNotBlank(bdList[0].BillDescription2__c)){
                    desc2 += ', ' + bdList[0].BillDescription2__c;
                }
                wrapper.Description2			= desc2 != null ? desc2.removeStart(', ') : '';
                String desc3 = '';
                if(bdList.size() > 1){
                    for(BillingDetail__c obj : bdList){
                        if(String.isNotBlank(obj.BillDescription3__c)){
                            desc3 += ', ' + obj.BillDescription3__c;
                        }
                    }
                }else if(bdList.size() == 1 && String.isNotBlank(bdList[0].BillDescription3__c)){
                    desc3 += ', ' + bdList[0].BillDescription3__c;
                }
                wrapper.Description3            = desc3 != null ? desc3.removeStart(', ') : '';
                Datetime convertDateTime;
                // if(!Test.isRunningTest()){
                    if(bdList[0].Billing__r.Invoice_Date__c != null){
                        convertDateTime = (DateTime) bdList[0].Billing__r.Invoice_Date__c;
                        wrapper.RequestDate = convertDateTime.format('yyyy-MM-dd');
                        wrapper.RequestMonth = convertDateTime.format('MM');
                        wrapper.RequestDay = convertDateTime.format('dd');
                    }
                // }

                // BillingDetail__c billingDetail = bdList[0];
                Map<String, Object> isEditMap = isBillingEditCheck(wrapper.bdIDS, wrapper.costType);
                Set<String> bdIdSet = new Set<String>();
                System.debug(isEditMap.get('isEdit'));
                Set<String> OriginalIssueIDSet = new Set<String>();
                if(Boolean.valueOf(isEditMap.get('isEdit'))){
                    Map<String, Object> detailInfoMap = getDetailInfo(wrapper.costType, bdList, wrapper.billingType);
                    OriginalIssueIDSet  = (Set<String>) detailInfoMap.get('OriginalIssueIDSet');
                    bdList              = (List<BillingDetail__c>) detailInfoMap.get('bdList');

                    Integer count = 0;
                    wrapper.OriginalIssueID = '';
                    for(String OriginalIssueID : OriginalIssueIDSet){
                        if(count != 0){
                            OriginalIssueID = ', ' + OriginalIssueID;
                        }
                        wrapper.OriginalIssueID += OriginalIssueID;
                        count ++;
                    }
                    wrapper.isEdit = true;
                }
                List<SmartBill_Billing__c> sbbList = new List<SmartBill_Billing__c>();
                if(OriginalIssueIDSet.size() > 0 ){
                    sbbList = [SELECT Id, Manager__c, Email__c, Manager2__c, Email2__c, bdIDS__c FROM SmartBill_Billing__c WHERE Name IN :OriginalIssueIDSet];
                    System.debug('sbbList ::: ' + sbbList);
                }
                System.debug('isEdit : ' + wrapper.isEdit);

                System.debug('OriginalIssueID : ' + wrapper.OriginalIssueID);
                System.debug('billingType : ' + wrapper.billingType);
                // 양자 세금계산서
                if(wrapper.billingType == 'Bilateral'){
                    // Vendor Type으로 세금계산서 발행시 Validation Check
                    if(wrapper.customerType == 'Vendor' && bdList[0].FM_Vendor__c != null){
                        String VendorID_Temp 	= '';
                        Integer cnt				= 0;
                        for(BillingDetail__c obj : bdList){
                            if(cnt == 0){
                                VendorID_Temp = obj.FM_Vendor__c;
                                continue;
                            }

                            if(VendorID_Temp != obj.FM_Vendor__c || String.isEmpty(VendorID_Temp)){
                                calloutResult.isSuccess 	= False;
                                calloutResult.errMsg		= 'Invalid Vendor Information!!';
                                wrapper.calloutResult 		= calloutResult;
                                return wrapper;
                            }
                        }

                        // Vendor 정보 매핑
                        Vendor__c vendor 				= [SELECT ID, Business_Registration_No__c, Name, CEO__c, Person_in_charge_Name__c, Person_in_charge_Tel__c, Person_in_charge_Email__c, Address__c, Business_type__c, Sectors__c, Vendor_Place_Code__c
                                                           FROM Vendor__c WHERE ID =: bdList[0].FM_Vendor__c];

                        VendorWrapper 	vWrapper		= new VendorWrapper();
                        vWrapper.BusinessNumber			= formatedBusinessNum(vendor.Business_Registration_No__c);
                        vWrapper.Name					= vendor.Name;
                        vWrapper.CEO					= vendor.CEO__c;
                        vWrapper.Manager				= vendor.Person_in_charge_Name__c;
                        vWrapper.TEL					= vendor.Person_in_charge_Tel__c;
                        vWrapper.Email					= vendor.Person_in_charge_Email__c;
                        vWrapper.Address				= vendor.Address__c;
                        vWrapper.Department				= vendor.Business_type__c;
                        vWrapper.Industry				= vendor.Sectors__c;
                        vWrapper.PlaceNumber            = vendor.Vendor_Place_Code__c;
                        wrapper.Vendor					= vWrapper;
                        wrapper.Manager                 = vendor.Person_in_charge_Name__c;
                        wrapper.Email                   = vendor.Person_in_charge_Email__c;
                        if(wrapper.isEdit){
                            wrapper.Manager                 = sbbList[0].Manager__c;
                            wrapper.Email                   = sbbList[0].Email__c;
                            wrapper.Manager2                = sbbList[0].Manager2__c;
                            wrapper.Email2                  = sbbList[0].Email2__c;
                        }else{
                            if(!wrapper.costType.contains('MC')){
                                wrapper.Manager                 = bdList[0].Billing__r.TaxBillContactName1__c;
                                wrapper.Email                   = bdList[0].Billing__r.TaxBillContactEmail1__c;
                                wrapper.Manager2                = bdList[0].Billing__r.TaxBillContactName2__c;
                                wrapper.Email2                  = bdList[0].Billing__r.TaxBillContactEmail2__c;
                            }else{
                                wrapper.Manager = '';
                                wrapper.Email = '';
                                wrapper.Manager2 = '';
                                wrapper.Email2 = '';
                            }
                        }

                        // 2024-04-02, RQ-0739
                        vWrapper = BillingPublishController.getGroupMVendor(bdList[0].FM_Vendor__c, vWrapper);

                    }else if(wrapper.customerType == 'Client' && bdList[0].FM_Client__c != null){
                        Client__c client 				= [SELECT ID, Business_Registration_No__c, Name, CEO__c, PersoninchargeDepartmentTitle__c, Person_in_charge_Name__c, Person_in_charge_Name2__c, Tel__c, Person_in_charge_Email__c, Person_in_charge_Email2__c, Address__c, Business_type__c, Sectors__c, Client_Place_Code__c
                                                           FROM Client__c WHERE ID =: bdList[0].FM_Client__c];

                        ClientWrapper 	cWrapper		= new ClientWrapper();
                        cWrapper.BusinessNumber			= formatedBusinessNum(client.Business_Registration_No__c);
                        cWrapper.Name					= client.Name;
                        cWrapper.CEO					= client.CEO__c;
                        cWrapper.Manager				= client.Person_in_charge_Name__c;
                        cWrapper.TEL					= client.Tel__c;
                        cWrapper.Email					= client.Person_in_charge_Email__c;
                        cWrapper.Address				= client.Address__c;
                        cWrapper.Department				= client.Business_type__c;
                        cWrapper.Industry				= client.Sectors__c;
                        cWrapper.PlaceNumber            = client.Client_Place_Code__c;

                        // 2024-04-15, RQ-0739
                        cWrapper = BillingPublishController.getLVMHClient(bdList[0].FM_Client__c, cWrapper);

                        wrapper.Client					= cWrapper;
                        if(wrapper.isEdit){
                            wrapper.Manager                 = sbbList[0].Manager__c;
                            wrapper.Email                   = sbbList[0].Email__c;
                            wrapper.Manager2                = sbbList[0].Manager2__c;
                            wrapper.Email2                  = sbbList[0].Email2__c;
                        }else{
                            if(!wrapper.costType.contains('MC')){
                                wrapper.Manager                 = bdList[0].Billing__r.TaxBillContactName1__c;
                                wrapper.Email                   = bdList[0].Billing__r.TaxBillContactEmail1__c;
                                wrapper.Manager2                = bdList[0].Billing__r.TaxBillContactName2__c;
                                wrapper.Email2                  = bdList[0].Billing__r.TaxBillContactEmail2__c;
                            }else{
                                wrapper.Manager = '';
                                wrapper.Email = '';
                                wrapper.Manager2 = '';
                                wrapper.Email2 = '';
                            }
                        }
                        // wrapper.Manager                 = client.Person_in_charge_Name__c;
                        // wrapper.Email                   = client.Person_in_charge_Email__c;
                        // wrapper.Manager2                = client.Person_in_charge_Name2__c;
                        // wrapper.Email2                  = client.Person_in_charge_Email2__c;
                    }
                    // 위수탁 세금계산서 발행
                }else if(wrapper.billingType == 'Consignment'){
                    // Vendor Validation Check
                    String VendorID_Temp 	= '';
                    Integer cnt				= 0;
                    for(BillingDetail__c obj : bdList){
                        if(cnt == 0){
                            VendorID_Temp = obj.FM_Vendor__c;
                            continue;
                        }

                        if(VendorID_Temp != obj.FM_Vendor__c || String.isEmpty(VendorID_Temp)){
                            calloutResult.isSuccess 	= False;
                            calloutResult.errMsg		= 'Invalid Vendor Information!!';
                            wrapper.calloutResult 		= calloutResult;
                            return wrapper;
                        }
                    }

                    // Vendor 정보 매핑
                    Vendor__c vendor 				= [SELECT ID, Business_Registration_No__c, Name, CEO__c, Person_in_charge_Name__c, Person_in_charge_Tel__c, Person_in_charge_Email__c, Address__c, Business_type__c, Sectors__c, Vendor_Place_Code__c
                                                       FROM Vendor__c WHERE ID =: bdList[0].FM_Vendor__c];

                    VendorWrapper 	vWrapper		= new VendorWrapper();
                    vWrapper.BusinessNumber			= formatedBusinessNum(vendor.Business_Registration_No__c);
                    vWrapper.Name					= vendor.Name;
                    vWrapper.CEO					= vendor.CEO__c;
                    vWrapper.Manager				= vendor.Person_in_charge_Name__c;
                    vWrapper.TEL					= vendor.Person_in_charge_Tel__c;
                    vWrapper.Email					= vendor.Person_in_charge_Email__c;
                    vWrapper.Address				= vendor.Address__c;
                    vWrapper.Department				= vendor.Business_type__c;
                    vWrapper.Industry				= vendor.Sectors__c;
                    vWrapper.PlaceNumber            = vendor.Vendor_Place_Code__c;
                    wrapper.Vendor					= vWrapper;
                    wrapper.Manager                 = vendor.Person_in_charge_Name__c;
                    wrapper.Email                   = vendor.Person_in_charge_Email__c;

                    Client__c client 				= [SELECT ID, Business_Registration_No__c, Name, CEO__c, PersoninchargeDepartmentTitle__c, Person_in_charge_Name__c, Tel__c, Person_in_charge_Name2__c, Person_in_charge_Email__c, Person_in_charge_Email2__c, Address__c, Business_type__c, Sectors__c, Client_Place_Code__c
                                                       FROM Client__c WHERE ID =: bdList[0].FM_Client__c];

                    ClientWrapper 	cWrapper		= new ClientWrapper();
                    cWrapper.BusinessNumber			= formatedBusinessNum(client.Business_Registration_No__c);
                    cWrapper.Name					= client.Name;
                    cWrapper.CEO					= client.CEO__c;
                    cWrapper.Manager				= client.Person_in_charge_Name__c;
                    cWrapper.TEL					= client.Tel__c;
                    cWrapper.Email					= client.Person_in_charge_Email__c;
                    cWrapper.Address				= client.Address__c;
                    cWrapper.Department				= client.Business_type__c;
                    cWrapper.Industry				= client.Sectors__c;
                    cWrapper.PlaceNumber            = client.Client_Place_Code__c;

                    // 2024-04-02, RQ-0739
                    cWrapper = BillingPublishController.getLVMHClient(bdList[0].FM_Client__c, cWrapper);

                    wrapper.Client					= cWrapper;
                    if(wrapper.isEdit){
                        wrapper.Manager                 = sbbList[0].Manager__c;
                        wrapper.Email                   = sbbList[0].Email__c;
                        wrapper.Manager2                = sbbList[0].Manager2__c;
                        wrapper.Email2                  = sbbList[0].Email2__c;
                    }else{
                        wrapper.Manager                 = bdList[0].Billing__r.TaxBillContactName1__c;
                        wrapper.Email                   = bdList[0].Billing__r.TaxBillContactEmail1__c;
                        wrapper.Manager2                = bdList[0].Billing__r.TaxBillContactName2__c;
                        wrapper.Email2                  = bdList[0].Billing__r.TaxBillContactEmail2__c;
                    }
                    // wrapper.Manager                 = client.Person_in_charge_Name__c;
                    // wrapper.Email                   = client.Person_in_charge_Email__c;
                    // wrapper.Manager2                = client.Person_in_charge_Name2__c;
                    // wrapper.Email2                  = client.Person_in_charge_Email2__c;
                }

                // BillingNumber

                // Detail Mapping
                Map<String, List<BillingDetail__c>> lineNumberMap = new Map<String, List<BillingDetail__c>>();
                for(BillingDetail__c bd : bdList){
                    if(lineNumberMap.get(bd.Line_Number__c) == null){
                        List<BillingDetail__c> lineBdList = new List<BillingDetail__c>();
                        lineBdList.add(bd);
                        lineNumberMap.put(bd.Line_Number__c, lineBdList);
                    }else{
                        List<BillingDetail__c> lineBdList = lineNumberMap.get(bd.Line_Number__c);
                        lineBdList.add(bd);
                        lineNumberMap.put(bd.Line_Number__c, lineBdList);
                    }
                }
                wrapper.bdIDS = new List<String>();
                List<BillingDetailWrapper> bdWrapperList = new List<BillingDetailWrapper>();
                if(wrapper.costType == 'AC_O_M'){
                    for(BillingDetail__c obj : bdList){
                        BillingDetailWrapper bdWrapper 		= new BillingDetailWrapper();
                        Decimal agencyCommission = obj.AgencyCommissionForBilling__c;
                        Decimal costAmount = 0;
                        String acNarration = obj.Agency_commission_narration__c;
                        String prdName     = String.isEmpty(obj.Billing__r.InvoiceProduct__c) ? obj.Billing__r.Campaign__r.Product__r.Name : obj.Billing__r.InvoiceProduct__c;
                        String itemName = '';
                        if(Test.isRunningTest()){
                            itemName    = obj.MediaPlanDetail__r.Client_Name__c + ' ' + obj.MediaPlanDetail__r.Product_Name__c + ' ' + obj.MediaPlanDetail__r.Media_Type__c;
                        }else{
                            itemName    = obj.Billing__r.BillingClient__r.Name.contains('엘브이엠') ? prdName:obj.MediaPlanDetail__r.Client_Name__c; //obj.MediaPlanDetail__r.Client_Name__c + ' ' + obj.MediaPlanDetail__r.Product_Name__c + ' ' + obj.MediaPlanDetail__r.Media_Type__c;
                        }
                        costAmount = agencyCommission;
                        itemName += ' Agency Commission for';
                        itemName += ' ';
                        itemName += convertDateTime != null ? convertDateTime.format('MMM. yy') : Datetime.now().format('MMM. yy');
                        if(costAmount == null) costAmount = 0;
                        if(!String.isEmpty(acNarration)){
                            bdWrapper.ItemName = acNarration;
                        }else{
                            bdWrapper.ItemName = itemName;
                        }
                        bdWrapper.Id						= obj.Id;
                        bdWrapper.Name						= obj.Name;
                        bdWrapper.InvoiceDescription		= obj.InvoiceDescription__c;
                        bdWrapper.CommissionForBilling		= costAmount;
                        bdWrapper.InvoiceDescription		= (obj.PO_Number__c != null ? obj.PO_Number__c: '') + (obj.PO_Number__c != null ? ', ' :'') + (obj.BillDescription4__c != null ? obj.BillDescription4__c : '');
                        bdWrapper.InvoiceDescription        = bdWrapper.InvoiceDescription.removeEnd(', ');
                        if(obj.MediaPlan__r.MediaSubtype__c == 'Penalty' || obj.MediaPlan__r.MediaSubtype__c == 'Media Incentive'){
                            bdWrapper.OriginalTax				= 0;
                            bdWrapper.Tax						= 0;
                        }else{
                            bdWrapper.OriginalTax				= obj.Tax__c;
                            bdWrapper.Tax						= (costAmount * (obj.Tax__c/100)).setScale(0, RoundingMode.HALF_UP);                            
                        }
                        wrapper.TotAmount					+= bdWrapper.CommissionForBilling;
                        wrapper.TotTax						+= bdWrapper.Tax.setScale(0, RoundingMode.HALF_UP);
                        System.debug('bdWrapper : ' + bdWrapper);
                        if(bdWrapper.CommissionForBilling != 0){
                            wrapper.bdIDS.add(bdWrapper.Id);
                            bdWrapperList.add(bdWrapper);
                        }
                    }
                }else if(wrapper.costType == 'G_AC_O_M'){                    
                    for(BillingDetail__c obj : bdList){
                        BillingDetailWrapper bdWrapper 		= new BillingDetailWrapper();
                        Decimal agencyCommission = obj.AgencyCommissionForBilling__c;
                        Decimal costAmount = 0;
                        String acLineNumber = obj.Line_Number__c;
                        String acNarration = obj.Agency_commission_narration__c;
                        String prdName     = String.isEmpty(obj.Billing__r.InvoiceProduct__c) ? obj.Billing__r.Campaign__r.Product__r.Name : obj.Billing__r.InvoiceProduct__c;
                        String itemName = '';
                        if(Test.isRunningTest()){
                            itemName    = obj.MediaPlanDetail__r.Client_Name__c + ' ' + obj.MediaPlanDetail__r.Product_Name__c + ' ' + obj.MediaPlanDetail__r.Media_Type__c;
                        }else{
                            itemName    = obj.Billing__r.BillingClient__r.Name.contains('엘브이엠') ? prdName:obj.MediaPlanDetail__r.Client_Name__c; //obj.MediaPlanDetail__r.Client_Name__c + ' ' + obj.MediaPlanDetail__r.Product_Name__c + ' ' + obj.MediaPlanDetail__r.Media_Type__c;
                        }
                        costAmount = agencyCommission;
                        itemName += ' Agency Commission for';
                        itemName += ' ';
                        itemName += convertDateTime != null ? convertDateTime.format('MMM. yy') : Datetime.now().format('MMM. yy');
                        if(costAmount == null) costAmount = 0;
                        if(!String.isEmpty(acLineNumber)){
                            if(!String.isEmpty(acNarration)){
                                bdWrapper.ItemName = acLineNumber + ' ' + acNarration;
                            }else{
                                bdWrapper.ItemName = acLineNumber + ' Agency Commission for ';
                                bdWrapper.ItemName += convertDateTime != null ? convertDateTime.format('MMM. yy') : Datetime.now().format('MMM. yy');
                            }
                        }else{
                            bdWrapper.ItemName = itemName;
                        }
                        bdWrapper.Id						= obj.Id;
                        bdWrapper.Name						= obj.Name;
                        bdWrapper.InvoiceDescription		= obj.InvoiceDescription__c;
                        bdWrapper.CommissionForBilling		= costAmount;
                        bdWrapper.InvoiceDescription		= (obj.PO_Number__c != null ? obj.PO_Number__c: '') + (obj.PO_Number__c != null ? ', ' :'') + (obj.BillDescription4__c != null ? obj.BillDescription4__c : '');
                        bdWrapper.InvoiceDescription        = bdWrapper.InvoiceDescription.removeEnd(', ');
                        if(obj.MediaPlan__r.MediaSubtype__c == 'Penalty' || obj.MediaPlan__r.MediaSubtype__c == 'Media Incentive'){
                            bdWrapper.OriginalTax				= 0;
                            bdWrapper.Tax						= 0;
                        }else{
                            bdWrapper.OriginalTax				= obj.Tax__c;
                            bdWrapper.Tax						= (costAmount * (obj.Tax__c/100)).setScale(0, RoundingMode.HALF_UP);                            
                        }
                        wrapper.TotAmount					+= bdWrapper.CommissionForBilling;
                        wrapper.TotTax						+= bdWrapper.Tax.setScale(0, RoundingMode.HALF_UP);
                        System.debug('bdWrapper : ' + bdWrapper);
                        if(bdWrapper.CommissionForBilling != 0){
                            wrapper.bdIDS.add(bdWrapper.Id);
                            bdWrapperList.add(bdWrapper);
                        }
                    }
                }else if(wrapper.costType == 'AC_O_T'){
                    Decimal agencyCommissionTotal = 0;
                    String acItemName = '';
                    String acName = '';
                    String bdIds = '';
                    Decimal tax = 0;
                    Set<String> narSet = new Set<String>();
                    BillingDetailWrapper bdWrapper = new BillingDetailWrapper();
                    for(BillingDetail__c obj : bdList){
                        Decimal agencyCommission = obj.AgencyCommissionForBilling__c;
                        String prdName     = String.isEmpty(obj.Billing__r.InvoiceProduct__c) ? obj.Billing__r.Campaign__r.Product__r.Name : obj.Billing__r.InvoiceProduct__c;
                        String itemName = '';
                        if(Test.isRunningTest()){
                            itemName    = obj.MediaPlanDetail__r.Client_Name__c + ' ' + obj.MediaPlanDetail__r.Product_Name__c + ' ' + obj.MediaPlanDetail__r.Media_Type__c;
                        }else{
                            itemName    = obj.Billing__r.BillingClient__r.Name.contains('엘브이엠') ? prdName:obj.MediaPlanDetail__r.Client_Name__c; //obj.MediaPlanDetail__r.Client_Name__c + ' ' + obj.MediaPlanDetail__r.Product_Name__c + ' ' + obj.MediaPlanDetail__r.Media_Type__c;
                        }
                        if(agencyCommission != 0){
                            bdIds += obj.Id + ',';
                        }
                        agencyCommissionTotal += agencyCommission;
                        itemName += ' Agency Commission for';
                        itemName += ' ';
                        itemName += convertDateTime != null ? convertDateTime.format('MMM. yy') : Datetime.now().format('MMM. yy');
                        if(agencyCommission == null) agencyCommission = 0;                        
                        acItemName += itemName;
                        if(obj.Agency_commission_narration__c != null)narSet.add(obj.Agency_commission_narration__c);
                        if(obj.Agency_commission_narration__c == null)narSet.add('blank');
                        if(obj.MediaPlan__r.MediaSubtype__c == 'Penalty' || obj.MediaPlan__r.MediaSubtype__c == 'Media Incentive'){
                            tax += 0;
                        }else{                            
                            tax += (agencyCommission * (obj.Tax__c/100)).setScale(0, RoundingMode.HALF_UP);                            
                        }
                        acItemName = itemName;
                        acName += (obj.Name + ',');
                    }
                    if(!String.isEmpty(acName) && acName.contains(',')){
                        acName = acName.substring(0, acName.length()-1);
                    }

                    String acNar = '';
                    if(narSet.size() == 1){
                        for(String ac : narSet){
                            if(ac != 'blank'){
                                acNar = ac;
                            }
                        }
                        if(acNar != ''){
                            acItemName = acNar;
                        }
                    }
                    
                    bdWrapper.Id = bdIds.removeEnd(',');
                    bdWrapper.ItemName = acItemName;
                    bdWrapper.Name = acName;
                    bdWrapper.Tax = tax;
                    bdWrapper.CommissionForBilling = agencyCommissionTotal;
                    bdWrapper.InvoiceDescription = '';
                    if(bdList.size() > 1){
                        String billDesc4 = bdList[0].PO_Number__c != null ? bdList[0].PO_Number__c: '';
                        for(BillingDetail__c obj : bdList){
                            if(obj.BillDescription4__c != null){
                                billDesc4 += ', ' + obj.BillDescription4__c;
                            }                            
                        }
                        bdWrapper.InvoiceDescription = bdList[0].PO_Number__c == null ? billDesc4.removeStart(', '):billDesc4;
                    }else if(bdList.size() == 1){
                        bdWrapper.InvoiceDescription    = (bdList[0].PO_Number__c != null ? bdList[0].PO_Number__c: '') + (bdList[0].PO_Number__c != null ? ', ' :'') + (bdList[0].BillDescription4__c != null ? bdList[0].BillDescription4__c : '');
                        bdWrapper.InvoiceDescription    = bdWrapper.InvoiceDescription.removeEnd(', ');
                    }
                    wrapper.TotAmount   += bdWrapper.CommissionForBilling;
                    wrapper.TotTax      += bdWrapper.Tax.setScale(0, RoundingMode.HALF_UP);                    
                    if(bdWrapper.CommissionForBilling != 0){
                        bdWrapperList.add(bdWrapper);
                    }
                    List<String> idsList = bdWrapper.Id.split(',');
                    Set<String> idSet = new Set<String>();
                    for(String Ids : idsList){
                        idSet.add(Ids);
                    }
                    for(String Id : idSet){
                        wrapper.bdIDS.add(Id);
                    }                        
                }else if(wrapper.costType == 'G_AC_O_T'){
                    for(String lineNumber : lineNumberMap.keySet()){
                        Decimal agencyCommissionTotal = 0;
                        String acItemName = '';
                        String acName = '';
                        String bdIds = '';
                        Decimal tax = 0;
                        String acLineNumber = '';
                        Set<String> narSet = new Set<String>();
                        List<BillingDetail__c> newBdList = lineNumberMap.get(lineNumber);
                        BillingDetailWrapper bdWrapper = new BillingDetailWrapper();
                        for(BillingDetail__c obj : newBdList){
                            Decimal agencyCommission = obj.AgencyCommissionForBilling__c;
                            String prdName     = String.isEmpty(obj.Billing__r.InvoiceProduct__c) ? obj.Billing__r.Campaign__r.Product__r.Name : obj.Billing__r.InvoiceProduct__c;
                            String itemName = '';
                            if(Test.isRunningTest()){
                                itemName    = obj.MediaPlanDetail__r.Client_Name__c + ' ' + obj.MediaPlanDetail__r.Product_Name__c + ' ' + obj.MediaPlanDetail__r.Media_Type__c;
                            }else{
                                itemName    = obj.Billing__r.BillingClient__r.Name.contains('엘브이엠') ? prdName:obj.MediaPlanDetail__r.Client_Name__c; //obj.MediaPlanDetail__r.Client_Name__c + ' ' + obj.MediaPlanDetail__r.Product_Name__c + ' ' + obj.MediaPlanDetail__r.Media_Type__c;
                            }
                            if(agencyCommission != 0){
                                bdIds += obj.Id + ',';
                            }
                            if(obj.Line_Number__c != null){
                                acLineNumber = obj.Line_Number__c;
                                itemName = obj.Line_Number__c;
                            }
                            if(obj.Agency_commission_narration__c != null)narSet.add(obj.Agency_commission_narration__c);
                            if(obj.Agency_commission_narration__c == null)narSet.add('blank');
                            agencyCommissionTotal += agencyCommission;
                            itemName += ' Agency Commission for';
                            itemName += ' ';
                            itemName += convertDateTime != null ? convertDateTime.format('MMM. yy') : Datetime.now().format('MMM. yy');
                            if(agencyCommission == null) agencyCommission = 0;                        
                            
    
                            if(obj.MediaPlan__r.MediaSubtype__c == 'Penalty' || obj.MediaPlan__r.MediaSubtype__c == 'Media Incentive'){
                                tax += 0;
                            }else{                            
                                tax += (agencyCommission * (obj.Tax__c/100)).setScale(0, RoundingMode.HALF_UP);                            
                            }
                            acItemName = itemName;
                            acName += (obj.Name + ',');
                        }
                        if(!String.isEmpty(acName) && acName.contains(',')){
                            acName = acName.substring(0, acName.length()-1);
                        }
                        
                        System.debug('narSet :: ' + narSet);
                        String acNar = '';
                        if(String.isNotBlank(acLineNumber) && narSet.size() == 1){
                            for(String ac : narSet){
                                acNar = ac;
                            }
                            acItemName = acLineNumber + ' ' + acNar;
                        }

                        if(String.isNotBlank(acLineNumber) && narSet.size() == 1){
                            for(String ac : narSet){
                                if(ac != 'blank'){
                                    acNar = ac;
                                }
                            }
                            if(acNar != ''){
                                acItemName = acLineNumber + ' ' + acNar;
                            }
                        }
                        bdWrapper.Id = bdIds.removeEnd(',');
                        bdWrapper.ItemName = acItemName;
                        bdWrapper.Name = acName;
                        bdWrapper.Tax = tax;
                        bdWrapper.CommissionForBilling = agencyCommissionTotal;
                        bdWrapper.InvoiceDescription = '';
                        if(newBdList.size() > 1){
                            String billDesc4 = newBdList[0].PO_Number__c != null ? newBdList[0].PO_Number__c: '';
                            for(BillingDetail__c obj : newBdList){
                                if(obj.BillDescription4__c != null){
                                    billDesc4 += ', ' + obj.BillDescription4__c;
                                }                            
                            }
                            bdWrapper.InvoiceDescription = newBdList[0].PO_Number__c == null ? billDesc4.removeStart(', '):billDesc4;
                        }else if(newBdList.size() == 1){
                            bdWrapper.InvoiceDescription    = (newBdList[0].PO_Number__c != null ? newBdList[0].PO_Number__c: '') + (newBdList[0].PO_Number__c != null ? ', ' :'') + (newBdList[0].BillDescription4__c != null ? newBdList[0].BillDescription4__c : '');
                            bdWrapper.InvoiceDescription    = bdWrapper.InvoiceDescription.removeEnd(', ');
                        }
                        wrapper.TotAmount   += bdWrapper.CommissionForBilling;
                        wrapper.TotTax      += bdWrapper.Tax.setScale(0, RoundingMode.HALF_UP);                    
                        if(bdWrapper.CommissionForBilling != 0){
                            bdWrapperList.add(bdWrapper);
                        }
                        List<String> idsList = bdWrapper.Id.split(',');
                        Set<String> idSet = new Set<String>();
                        for(String Ids : idsList){
                            idSet.add(Ids);
                        }
                        for(String Id : idSet){
                            wrapper.bdIDS.add(Id);
                        } 
                    }
                }else if(wrapper.costType == 'MC_O_M'){
                    for(BillingDetail__c obj : bdList){
                        BillingDetailWrapper bdWrapper 		= new BillingDetailWrapper();                        
                        Decimal costAmount = 0;                        
                        String prdName     = String.isEmpty(obj.Billing__r.InvoiceProduct__c) ? obj.Billing__r.Campaign__r.Product__r.Name : obj.Billing__r.InvoiceProduct__c;
                        String itemName = '';
                        if(Test.isRunningTest()){
                            itemName    = obj.MediaPlanDetail__r.Client_Name__c + ' ' + obj.MediaPlanDetail__r.Product_Name__c + ' ' + obj.MediaPlanDetail__r.Media_Type__c;
                        }else{
                            itemName    = obj.Billing__r.BillingClient__r.Name.contains('엘브이엠') ? prdName:obj.MediaPlanDetail__r.Client_Name__c; //obj.MediaPlanDetail__r.Client_Name__c + ' ' + obj.MediaPlanDetail__r.Product_Name__c + ' ' + obj.MediaPlanDetail__r.Media_Type__c;
                        }
                        costAmount = obj.MediaCommissionForBilling__c.setScale(0, RoundingMode.HALF_UP);
                        itemName += ' Media Commission for';
                        itemName += ' ';
                        itemName += convertDateTime != null ? convertDateTime.format('MMM. yy') : Datetime.now().format('MMM. yy');
                        if(costAmount == null) costAmount = 0;
                        
                        bdWrapper.ItemName = itemName;
                        
                        bdWrapper.Id						= obj.Id;
                        bdWrapper.Name						= obj.Name;
                        bdWrapper.InvoiceDescription		= obj.InvoiceDescription__c;
                        bdWrapper.CommissionForBilling		= costAmount;
                        bdWrapper.InvoiceDescription		= (obj.PO_Number__c != null ? obj.PO_Number__c: '') + (obj.PO_Number__c != null ? ', ' :'') + (obj.BillDescription4__c != null ? obj.BillDescription4__c : '');
                        bdWrapper.InvoiceDescription        = bdWrapper.InvoiceDescription.removeEnd(', ');
                        if(obj.MediaPlan__r.MediaSubtype__c == 'Penalty' || obj.MediaPlan__r.MediaSubtype__c == 'Media Incentive'){
                            bdWrapper.OriginalTax				= 0;
                            bdWrapper.Tax						= 0;
                        }else{
                            // Media Commission은 Tax 불러오는게 다름           
                            bdWrapper.OriginalTax				= obj.MediaPlanDetail__r.Vendor__r.Tax__c == '10' ? Integer.valueOf(obj.MediaPlanDetail__r.Vendor__r.Tax__c) : obj.Tax__c;
                            bdWrapper.Tax						= obj.MediaPlanDetail__r.Vendor__r.Tax__c == '10' ? (costAmount * (bdWrapper.OriginalTax/100)).setScale(0, RoundingMode.HALF_UP) : (costAmount * (obj.Tax__c/100)).setScale(0, RoundingMode.HALF_UP);
                        }
                        wrapper.TotAmount					+= bdWrapper.CommissionForBilling;
                        wrapper.TotTax						+= bdWrapper.Tax.setScale(0, RoundingMode.HALF_UP);
                        System.debug('bdWrapper : ' + bdWrapper);
                        if(bdWrapper.CommissionForBilling != 0){
                            wrapper.bdIDS.add(bdWrapper.Id);
                            bdWrapperList.add(bdWrapper);
                        }
                    }
                }else if(wrapper.costType == 'G_MC_O_M'){
                    for(BillingDetail__c obj : bdList){
                        BillingDetailWrapper bdWrapper 		= new BillingDetailWrapper();                        
                        Decimal costAmount = 0;
                        String lineNumber = obj.Line_Number__c;
                        String prdName     = String.isEmpty(obj.Billing__r.InvoiceProduct__c) ? obj.Billing__r.Campaign__r.Product__r.Name : obj.Billing__r.InvoiceProduct__c;
                        String itemName = '';
                        if(Test.isRunningTest()){
                            itemName    = obj.MediaPlanDetail__r.Client_Name__c + ' ' + obj.MediaPlanDetail__r.Product_Name__c + ' ' + obj.MediaPlanDetail__r.Media_Type__c;
                        }else{
                            itemName    = obj.Billing__r.BillingClient__r.Name.contains('엘브이엠') ? prdName:obj.MediaPlanDetail__r.Client_Name__c; //obj.MediaPlanDetail__r.Client_Name__c + ' ' + obj.MediaPlanDetail__r.Product_Name__c + ' ' + obj.MediaPlanDetail__r.Media_Type__c;
                        }
                        costAmount = obj.MediaCommissionForBilling__c.setScale(0, RoundingMode.HALF_UP);
                        itemName += ' Media Commission for';
                        itemName += ' ';
                        itemName += convertDateTime != null ? convertDateTime.format('MMM. yy') : Datetime.now().format('MMM. yy');
                        if(costAmount == null) costAmount = 0;
                        if(!String.isEmpty(lineNumber)){
                            bdWrapper.ItemName = lineNumber + ' Media Commission for ';
                            bdWrapper.ItemName += convertDateTime != null ? convertDateTime.format('MMM. yy') : Datetime.now().format('MMM. yy');
                        }else{
                            bdWrapper.ItemName = itemName;
                        }
                        bdWrapper.Id						= obj.Id;
                        bdWrapper.Name						= obj.Name;
                        bdWrapper.InvoiceDescription		= obj.InvoiceDescription__c;
                        bdWrapper.CommissionForBilling		= costAmount;
                        bdWrapper.InvoiceDescription		= (obj.PO_Number__c != null ? obj.PO_Number__c: '') + (obj.PO_Number__c != null ? ', ' :'') + (obj.BillDescription4__c != null ? obj.BillDescription4__c : '');
                        bdWrapper.InvoiceDescription        = bdWrapper.InvoiceDescription.removeEnd(', ');
                        if(obj.MediaPlan__r.MediaSubtype__c == 'Penalty' || obj.MediaPlan__r.MediaSubtype__c == 'Media Incentive'){
                            bdWrapper.OriginalTax				= 0;
                            bdWrapper.Tax						= 0;
                        }else{                            
                            // Media Commission은 Tax 불러오는게 다름
                            bdWrapper.OriginalTax				= obj.MediaPlanDetail__r.Vendor__r.Tax__c == '10' ? Integer.valueOf(obj.MediaPlanDetail__r.Vendor__r.Tax__c) : obj.Tax__c;
                            bdWrapper.Tax						= obj.MediaPlanDetail__r.Vendor__r.Tax__c == '10' ? (costAmount * (bdWrapper.OriginalTax/100)).setScale(0, RoundingMode.HALF_UP) : (costAmount * (obj.Tax__c/100)).setScale(0, RoundingMode.HALF_UP);
                        }
                        wrapper.TotAmount					+= bdWrapper.CommissionForBilling;
                        wrapper.TotTax						+= bdWrapper.Tax.setScale(0, RoundingMode.HALF_UP);
                        System.debug('bdWrapper : ' + bdWrapper);
                        if(bdWrapper.CommissionForBilling != 0){
                            wrapper.bdIDS.add(bdWrapper.Id);
                            bdWrapperList.add(bdWrapper);
                        }
                    }
                }else if(wrapper.costType == 'GC_O_M' || wrapper.costType == 'GC'){
                    for(BillingDetail__c obj : bdList){
                        BillingDetailWrapper bdWrapper 		= new BillingDetailWrapper();
                        Decimal agencyCommission = obj.AgencyCommissionForBilling__c;
                        Decimal costAmount = 0;
                        String gcNarration = obj.Media_cost_narration__c;
                        String prdName     = String.isEmpty(obj.Billing__r.InvoiceProduct__c) ? obj.Billing__r.Campaign__r.Product__r.Name : obj.Billing__r.InvoiceProduct__c;
                        String itemName = '';
                        if(Test.isRunningTest()){
                            itemName    = obj.MediaPlanDetail__r.Client_Name__c + ' ' + obj.MediaPlanDetail__r.Product_Name__c + ' ' + obj.MediaPlanDetail__r.Media_Type__c;
                        }else{
                            itemName    = obj.Billing__r.BillingClient__r.Name.contains('엘브이엠') ? prdName:obj.MediaPlanDetail__r.Client_Name__c; //obj.MediaPlanDetail__r.Client_Name__c + ' ' + obj.MediaPlanDetail__r.Product_Name__c + ' ' + obj.MediaPlanDetail__r.Media_Type__c;
                        }
                        costAmount = obj.BillingCost__c;
                        itemName += ' Media Cost for ';
                        itemName += ' ';
                        itemName += convertDateTime != null ? convertDateTime.format('MMM. yy') : Datetime.now().format('MMM. yy');
                        if(costAmount == null) costAmount = 0;
                        if(!String.isEmpty(gcNarration)){
                            bdWrapper.ItemName = gcNarration;
                        }else{
                            bdWrapper.ItemName = itemName;
                        }
                        bdWrapper.Id						= obj.Id;
                        bdWrapper.Name						= obj.Name;
                        bdWrapper.InvoiceDescription		= obj.InvoiceDescription__c;
                        bdWrapper.CommissionForBilling		= costAmount;
                        bdWrapper.InvoiceDescription		= (obj.PO_Number__c != null ? obj.PO_Number__c: '') + (obj.PO_Number__c != null ? ', ' :'') + (obj.BillDescription4__c != null ? obj.BillDescription4__c : '');
                        bdWrapper.InvoiceDescription        = bdWrapper.InvoiceDescription.removeEnd(', ');
                        if(obj.MediaPlan__r.MediaSubtype__c == 'Penalty' || obj.MediaPlan__r.MediaSubtype__c == 'Media Incentive'){
                            bdWrapper.OriginalTax				= 0;
                            bdWrapper.Tax						= 0;
                        }else{
                            bdWrapper.OriginalTax				= obj.Tax__c;
                            bdWrapper.Tax						= (costAmount * (obj.Tax__c/100)).setScale(0, RoundingMode.HALF_UP);                            
                        }
                        wrapper.TotAmount					+= bdWrapper.CommissionForBilling;
                        wrapper.TotTax						+= bdWrapper.Tax.setScale(0, RoundingMode.HALF_UP);
                        System.debug('bdWrapper : ' + bdWrapper);
                        if(bdWrapper.CommissionForBilling != 0){
                            wrapper.bdIDS.add(bdWrapper.Id);
                            bdWrapperList.add(bdWrapper);
                        }
                    }
                }else if(wrapper.costType == 'G_GC_O_M'){
                    for(BillingDetail__c obj : bdList){
                        BillingDetailWrapper bdWrapper 		= new BillingDetailWrapper();
                        Decimal agencyCommission = obj.AgencyCommissionForBilling__c;
                        Decimal costAmount = 0;
                        String gcLineNumber = obj.Line_Number__c;
                        String gcNarration = obj.Media_cost_narration__c;
                        String prdName     = String.isEmpty(obj.Billing__r.InvoiceProduct__c) ? obj.Billing__r.Campaign__r.Product__r.Name : obj.Billing__r.InvoiceProduct__c;
                        String itemName = '';
                        if(Test.isRunningTest()){
                            itemName    = obj.MediaPlanDetail__r.Client_Name__c + ' ' + obj.MediaPlanDetail__r.Product_Name__c + ' ' + obj.MediaPlanDetail__r.Media_Type__c;
                        }else{
                            itemName    = obj.Billing__r.BillingClient__r.Name.contains('엘브이엠') ? prdName:obj.MediaPlanDetail__r.Client_Name__c; //obj.MediaPlanDetail__r.Client_Name__c + ' ' + obj.MediaPlanDetail__r.Product_Name__c + ' ' + obj.MediaPlanDetail__r.Media_Type__c;
                        }
                        costAmount = obj.BillingCost__c;
                        itemName += ' Media Cost for ';
                        itemName += ' ';
                        itemName += convertDateTime != null ? convertDateTime.format('MMM. yy') : Datetime.now().format('MMM. yy');
                        if(costAmount == null) costAmount = 0;
                        if(!String.isEmpty(gcLineNumber)){
                            if(!String.isEmpty(gcNarration)){
                                bdWrapper.ItemName = gcLineNumber + ' ' + gcNarration;
                            }else{
                                bdWrapper.ItemName = gcLineNumber + ' Media Cost for ';
                                bdWrapper.ItemName += convertDateTime != null ? convertDateTime.format('MMM. yy') : Datetime.now().format('MMM. yy');
                            }
                        }else{
                            bdWrapper.ItemName = itemName;
                        }
                        bdWrapper.Id						= obj.Id;
                        bdWrapper.Name						= obj.Name;
                        bdWrapper.CommissionForBilling		= costAmount;
                        bdWrapper.InvoiceDescription		= obj.InvoiceDescription__c;
                        bdWrapper.InvoiceDescription		= (obj.PO_Number__c != null ? obj.PO_Number__c: '') + (obj.PO_Number__c != null ? ', ' :'') + (obj.BillDescription4__c != null ? obj.BillDescription4__c : '');
                        bdWrapper.InvoiceDescription        = bdWrapper.InvoiceDescription.removeEnd(', ');
                        if(obj.MediaPlan__r.MediaSubtype__c == 'Penalty' || obj.MediaPlan__r.MediaSubtype__c == 'Media Incentive'){
                            bdWrapper.OriginalTax				= 0;
                            bdWrapper.Tax						= 0;
                        }else{
                            bdWrapper.OriginalTax				= obj.Tax__c;
                            bdWrapper.Tax						= (costAmount * (obj.Tax__c/100)).setScale(0, RoundingMode.HALF_UP);                            
                        }
                        wrapper.TotAmount					+= bdWrapper.CommissionForBilling;
                        wrapper.TotTax						+= bdWrapper.Tax.setScale(0, RoundingMode.HALF_UP);
                        System.debug('bdWrapper : ' + bdWrapper);
                        if(bdWrapper.CommissionForBilling != 0){
                            wrapper.bdIDS.add(bdWrapper.Id);
                            bdWrapperList.add(bdWrapper);
                        }
                    }
                }else if(wrapper.costType == 'GC_O_T'){
                    Decimal mediaCostTotal = 0;
                    String mediaCostItemName = '';
                    String mediaCostName = '';
                    String bdIds = '';
                    Decimal tax = 0;
                    Set<String> narSet = new Set<String>();
                    BillingDetailWrapper bdWrapper = new BillingDetailWrapper();
                    for(BillingDetail__c obj : bdList){
                        Decimal mediaCost = obj.BillingCost__c;
                        String prdName     = String.isEmpty(obj.Billing__r.InvoiceProduct__c) ? obj.Billing__r.Campaign__r.Product__r.Name : obj.Billing__r.InvoiceProduct__c;
                        String itemName = '';
                        if(Test.isRunningTest()){
                            itemName    = obj.MediaPlanDetail__r.Client_Name__c + ' ' + obj.MediaPlanDetail__r.Product_Name__c + ' ' + obj.MediaPlanDetail__r.Media_Type__c;
                        }else{
                            itemName    = obj.Billing__r.BillingClient__r.Name.contains('엘브이엠') ? prdName:obj.MediaPlanDetail__r.Client_Name__c; //obj.MediaPlanDetail__r.Client_Name__c + ' ' + obj.MediaPlanDetail__r.Product_Name__c + ' ' + obj.MediaPlanDetail__r.Media_Type__c;
                        }
                        if(mediaCost != 0){
                            bdIds += obj.Id + ',';
                        }
                        mediaCostTotal += mediaCost;
                        itemName += ' Media Cost for ';
                        itemName += ' ';
                        itemName += convertDateTime != null ? convertDateTime.format('MMM. yy') : Datetime.now().format('MMM. yy');
                        if(mediaCost == null) mediaCost = 0;
                        if(obj.Media_cost_narration__c != null)narSet.add(obj.Media_cost_narration__c);
                        if(obj.Media_cost_narration__c == null)narSet.add('blank');
                        if(obj.MediaPlan__r.MediaSubtype__c == 'Penalty' || obj.MediaPlan__r.MediaSubtype__c == 'Media Incentive'){
                            tax += 0;
                        }else{                            
                            tax += (mediaCost * (obj.Tax__c/100)).setScale(0, RoundingMode.HALF_UP);                            
                        }
                        mediaCostItemName = itemName;
                        mediaCostName += (obj.Name + ',');
                    }
                    if(!String.isEmpty(mediaCostName) && mediaCostName.contains(',')){
                        mediaCostName = mediaCostName.substring(0, mediaCostName.length()-1);
                    }

                    String gcNar = '';
                    if(narSet.size() == 1){
                        for(String gc : narSet){
                            if(gc != 'blank'){
                                gcNar = gc;
                            }
                        }
                        if(gcNar != ''){
                            mediaCostItemName = gcNar;
                        }
                    }
                    
                    bdWrapper.Id = bdIds.removeEnd(',');
                    bdWrapper.ItemName = mediaCostItemName;
                    bdWrapper.Name = mediaCostName;
                    bdWrapper.Tax = tax;
                    bdWrapper.CommissionForBilling = mediaCostTotal;
                    bdWrapper.InvoiceDescription = '';
                    if(bdList.size() > 1){
                        String billDesc4 = bdList[0].PO_Number__c != null ? bdList[0].PO_Number__c: '';
                        for(BillingDetail__c obj : bdList){
                            if(obj.BillDescription4__c != null){
                                billDesc4 += ', ' + obj.BillDescription4__c;
                            }                            
                        }
                        bdWrapper.InvoiceDescription = bdList[0].PO_Number__c == null ? billDesc4.removeStart(', '):billDesc4;
                    }else if(bdList.size() == 1){
                        bdWrapper.InvoiceDescription    = (bdList[0].PO_Number__c != null ? bdList[0].PO_Number__c: '') + (bdList[0].PO_Number__c != null ? ', ' :'') + (bdList[0].BillDescription4__c != null ? bdList[0].BillDescription4__c : '');
                        bdWrapper.InvoiceDescription    = bdWrapper.InvoiceDescription.removeEnd(', ');
                    }
                    wrapper.TotAmount   += bdWrapper.CommissionForBilling;
                    wrapper.TotTax      += bdWrapper.Tax.setScale(0, RoundingMode.HALF_UP);                    
                    if(bdWrapper.CommissionForBilling != 0){                        
                        bdWrapperList.add(bdWrapper);
                    }
                    List<String> idsList = bdWrapper.Id.split(',');
                    Set<String> idSet = new Set<String>();
                    for(String Ids : idsList){
                        idSet.add(Ids);
                    }
                    for(String Id : idSet){
                        wrapper.bdIDS.add(Id);
                    } 
                }else if(wrapper.costType == 'G_GC_O_T'){
                    for(String lineNumber : lineNumberMap.keySet()){
                        Decimal mediaCostTotal = 0;
                        String mediaCostItemName = '';
                        String mediaCostName = '';
                        String bdIds = '';
                        Decimal tax = 0;
                        String gcLineNumber = '';
                        Set<String> narSet = new Set<String>();
                        List<BillingDetail__c> newBdList = lineNumberMap.get(lineNumber);
                        BillingDetailWrapper bdWrapper = new BillingDetailWrapper();
                        for(BillingDetail__c obj : newBdList){
                            Decimal mediaCost = obj.BillingCost__c;
                            String prdName     = String.isEmpty(obj.Billing__r.InvoiceProduct__c) ? obj.Billing__r.Campaign__r.Product__r.Name : obj.Billing__r.InvoiceProduct__c;
                            String itemName = '';
                            if(Test.isRunningTest()){
                                itemName    = obj.MediaPlanDetail__r.Client_Name__c + ' ' + obj.MediaPlanDetail__r.Product_Name__c + ' ' + obj.MediaPlanDetail__r.Media_Type__c;
                            }else{
                                itemName    = obj.Billing__r.BillingClient__r.Name.contains('엘브이엠') ? prdName:obj.MediaPlanDetail__r.Client_Name__c; //obj.MediaPlanDetail__r.Client_Name__c + ' ' + obj.MediaPlanDetail__r.Product_Name__c + ' ' + obj.MediaPlanDetail__r.Media_Type__c;
                            }
                            if(mediaCost != 0){
                                bdIds += obj.Id + ',';
                            }
                            if(obj.Line_Number__c != null){
                                gcLineNumber = obj.Line_Number__c;
                                itemName = obj.Line_Number__c;
                            }
                            if(obj.Media_cost_narration__c != null)narSet.add(obj.Media_cost_narration__c);
                            if(obj.Media_cost_narration__c == null)narSet.add('blank');
                            mediaCostTotal += mediaCost;
                            itemName += ' Media Cost for ';
                            itemName += ' ';
                            itemName += convertDateTime != null ? convertDateTime.format('MMM. yy') : Datetime.now().format('MMM. yy');
                            if(mediaCost == null) mediaCost = 0;                        
                            
    
                            if(obj.MediaPlan__r.MediaSubtype__c == 'Penalty' || obj.MediaPlan__r.MediaSubtype__c == 'Media Incentive'){
                                tax += 0;
                            }else{                            
                                tax += (mediaCost * (obj.Tax__c/100)).setScale(0, RoundingMode.HALF_UP);                            
                            }
                            mediaCostItemName = itemName;
                            mediaCostName += (obj.Name + ',');
                        }
                        if(!String.isEmpty(mediaCostName) && mediaCostName.contains(',')){
                            mediaCostName = mediaCostName.substring(0, mediaCostName.length()-1);
                        }
                        System.debug('narSet :: ' + narSet);
                        System.debug('gcLineNumber :::' + gcLineNumber);
                        String gcNar = '';
                        if(String.isNotBlank(gcLineNumber) && narSet.size() == 1){
                            for(String gc : narSet){
                                if(gc != 'blank'){
                                    gcNar = gc;
                                }
                            }
                            if(gcNar != ''){
                                mediaCostItemName = gcLineNumber + ' ' + gcNar;
                            }
                        }
                        bdWrapper.Id = bdIds.removeEnd(',');
                        bdWrapper.ItemName = mediaCostItemName;
                        bdWrapper.Name = mediaCostName;
                        bdWrapper.Tax = tax;
                        bdWrapper.CommissionForBilling = mediaCostTotal;
                        bdWrapper.InvoiceDescription = '';
                        if(newBdList.size() > 1){
                            String billDesc4 = newBdList[0].PO_Number__c != null ? newBdList[0].PO_Number__c: '';
                            for(BillingDetail__c obj : newBdList){
                                if(obj.BillDescription4__c != null){
                                    billDesc4 += ', ' + obj.BillDescription4__c;
                                }                            
                            }
                            bdWrapper.InvoiceDescription = newBdList[0].PO_Number__c == null ? billDesc4.removeStart(', '):billDesc4;
                        }else if(newBdList.size() == 1){
                            bdWrapper.InvoiceDescription    = (newBdList[0].PO_Number__c != null ? newBdList[0].PO_Number__c: '') + (newBdList[0].PO_Number__c != null ? ', ' :'') + (newBdList[0].BillDescription4__c != null ? newBdList[0].BillDescription4__c : '');
                            bdWrapper.InvoiceDescription    = bdWrapper.InvoiceDescription.removeEnd(', ');
                        }
                        wrapper.TotAmount   += bdWrapper.CommissionForBilling;
                        wrapper.TotTax      += bdWrapper.Tax.setScale(0, RoundingMode.HALF_UP);
                        if(bdWrapper.CommissionForBilling != 0){
                            bdWrapperList.add(bdWrapper);
                        }
                        List<String> idsList = bdWrapper.Id.split(',');
                        Set<String> idSet = new Set<String>();
                        for(String Ids : idsList){
                            idSet.add(Ids);
                        }
                        for(String Id : idSet){
                            wrapper.bdIDS.add(Id);
                        } 
                    }
                }else if(wrapper.costType == 'GC_T_AC_T'){
                    Decimal mediaCostTotal = 0;
                    Decimal agencyCommTotal = 0;
                    String mediaCostItemName = '';
                    String mediaCostName = '';
                    String acCommItemName = '';
                    String acCommName = '';
                    String bdIds = '';
                    String acBdIds = '';
                    Decimal tax = 0;
                    Decimal acTax = 0;
                    Set<String> gcNarSet = new Set<String>();
                    Set<String> acNarSet = new Set<String>();
                    BillingDetailWrapper bdWrapper = new BillingDetailWrapper();
                    BillingDetailWrapper bdWrapper_AC = new BillingDetailWrapper();
                    for(BillingDetail__c obj : bdList){
                        Decimal mediaCost = obj.BillingCost__c;
                        Decimal agencyComm = obj.AgencyCommissionForBilling__c;
                        String prdName     = String.isEmpty(obj.Billing__r.InvoiceProduct__c) ? obj.Billing__r.Campaign__r.Product__r.Name : obj.Billing__r.InvoiceProduct__c;
                        String itemName = '';
                        String itemName_AC = '';
                        if(Test.isRunningTest()){
                            itemName    = obj.MediaPlanDetail__r.Client_Name__c + ' ' + obj.MediaPlanDetail__r.Product_Name__c + ' ' + obj.MediaPlanDetail__r.Media_Type__c;
                        }else{
                            itemName    = obj.Billing__r.BillingClient__r.Name.contains('엘브이엠') ? prdName:obj.MediaPlanDetail__r.Client_Name__c; //obj.MediaPlanDetail__r.Client_Name__c + ' ' + obj.MediaPlanDetail__r.Product_Name__c + ' ' + obj.MediaPlanDetail__r.Media_Type__c;
                        }
                        itemName_AC = itemName;
                        if(mediaCost != 0){
                            bdIds += obj.Id + ',';
                        }
                        if(agencyComm != 0){
                            acBdIds += obj.Id + ',';
                        }
                        mediaCostTotal += mediaCost;
                        agencyCommTotal += agencyComm;
                        if(obj.Agency_commission_narration__c != null)acNarSet.add(obj.Agency_commission_narration__c);
                        if(obj.Agency_commission_narration__c == null)acNarSet.add('blank');
                        if(obj.Media_cost_narration__c != null)gcNarSet.add(obj.Media_cost_narration__c);
                        if(obj.Media_cost_narration__c == null)gcNarSet.add('blank');
                        itemName_AC += ' Agency Commission for ';
                        itemName_AC += ' ';
                        itemName_AC += convertDateTime != null ? convertDateTime.format('MMM. yy') : Datetime.now().format('MMM. yy');
                        itemName += ' Media Cost for ';
                        itemName += ' ';
                        itemName += convertDateTime != null ? convertDateTime.format('MMM. yy') : Datetime.now().format('MMM. yy');
                        if(mediaCost == null) mediaCost = 0;
                        if(agencyComm == null) agencyComm = 0;
                        if(obj.MediaPlan__r.MediaSubtype__c == 'Penalty' || obj.MediaPlan__r.MediaSubtype__c == 'Media Incentive'){
                            tax += 0;
                        }else{                            
                            tax += (mediaCost * (obj.Tax__c/100)).setScale(0, RoundingMode.HALF_UP);
                            acTax += (agencyComm * (obj.Tax__c/100)).setScale(0, RoundingMode.HALF_UP);
                        }
                        mediaCostItemName = itemName;
                        acCommItemName = itemName_AC;
                        mediaCostName += (obj.Name + ',');
                        acCommName += (obj.Name + ',');
                    }
                    if(!String.isEmpty(mediaCostName) && mediaCostName.contains(',')){
                        mediaCostName = mediaCostName.substring(0, mediaCostName.length()-1);
                    }
                    if(!String.isEmpty(acCommName) && acCommName.contains(',')){
                        acCommName = acCommName.substring(0, acCommName.length()-1);
                    }
                    String gcNar = '';
                    if(gcNarSet.size() == 1){
                        for(String gc : gcNarSet){
                            if(gc != 'blank'){
                                gcNar = gc;
                            }
                        }
                        if(gcNar != ''){
                            mediaCostItemName = gcNar;
                        }
                    }

                    String acNar = '';
                    if(acNarSet.size() == 1){
                        for(String ac : acNarSet){
                            if(ac != 'blank'){
                                acNar = ac;
                            }
                        }
                        if(acNar != ''){
                            acCommItemName = acNar;
                        }
                    }

                    bdWrapper.Id = bdIds.removeEnd(',');
                    bdWrapper.ItemName = mediaCostItemName;
                    bdWrapper.Name = mediaCostName;
                    bdWrapper.Tax = tax;
                    bdWrapper.CommissionForBilling = mediaCostTotal;
                    bdWrapper.InvoiceDescription = '';
                    bdWrapper_AC.Id = acBdIds.removeEnd(',');
                    bdWrapper_AC.ItemName = acCommItemName;
                    bdWrapper_AC.Name = acCommName;
                    bdWrapper_AC.Tax = acTax;
                    bdWrapper_AC.CommissionForBilling = agencyCommTotal;
                    bdWrapper_AC.InvoiceDescription = '';

                    if(bdList.size() > 1){
                        String billDesc4 = bdList[0].PO_Number__c != null ? bdList[0].PO_Number__c: '';
                        for(BillingDetail__c obj : bdList){
                            if(obj.BillDescription4__c != null){
                                billDesc4 += ', ' + obj.BillDescription4__c;
                            }                            
                        }
                        bdWrapper.InvoiceDescription = bdList[0].PO_Number__c == null ? billDesc4.removeStart(', '):billDesc4;
                        bdWrapper_AC.InvoiceDescription = bdList[0].PO_Number__c == null ? billDesc4.removeStart(', '):billDesc4;
                    }else if(bdList.size() == 1){
                        bdWrapper.InvoiceDescription    = (bdList[0].PO_Number__c != null ? bdList[0].PO_Number__c: '') + (bdList[0].PO_Number__c != null ? ', ' :'') + (bdList[0].BillDescription4__c != null ? bdList[0].BillDescription4__c : '');
                        bdWrapper.InvoiceDescription    = bdWrapper.InvoiceDescription.removeEnd(', ');
                        bdWrapper_AC.InvoiceDescription    = (bdList[0].PO_Number__c != null ? bdList[0].PO_Number__c: '') + (bdList[0].PO_Number__c != null ? ', ' :'') + (bdList[0].BillDescription4__c != null ? bdList[0].BillDescription4__c : '');
                        bdWrapper_AC.InvoiceDescription    = bdWrapper_AC.InvoiceDescription.removeEnd(', ');
                    }
                    wrapper.TotAmount   += bdWrapper.CommissionForBilling;
                    wrapper.TotAmount   += bdWrapper_AC.CommissionForBilling;
                    wrapper.TotTax      += bdWrapper.Tax.setScale(0, RoundingMode.HALF_UP);                    
                    wrapper.TotTax      += bdWrapper_AC.Tax.setScale(0, RoundingMode.HALF_UP);                    
                    if(bdWrapper.CommissionForBilling != 0) bdWrapperList.add(bdWrapper);
                    if(bdWrapper_AC.CommissionForBilling != 0){
                        List<String> idsList = bdWrapper.Id.split(',');
                        List<String> idsList_AC = bdWrapper_AC.Id.split(',');
                        Set<String> idSet = new Set<String>();
                        for(String Ids : idsList){
                            idSet.add(Ids);
                        }                  
                        for(String Ids_AC : idsList_AC){
                            idSet.add(Ids_AC);
                        }
                        String newIds = '';
                        for(String Id : idSet){
                            wrapper.bdIDS.add(Id);
                        }
                        bdWrapperList.add(bdWrapper_AC);
                    }
                    System.debug('bdWrapper :: ' + bdWrapper);
                    System.debug('bdWrapper_AC :: ' + bdWrapper_AC);
                    System.debug('wrapper :: ' + wrapper);
                    System.debug('bdWrapperList :: ' + bdWrapperList);
                }else if(wrapper.costType == 'G_GC_T_AC_T'){
                    for(String lineNumber : lineNumberMap.keySet()){
                        Decimal mediaCostTotal = 0;
                        Decimal agencyCommTotal = 0;
                        String mediaCostItemName = '';
                        String mediaCostName = '';
                        String acCommItemName = '';
                        String acCommName = '';
                        String bdIds = '';
                        String acBdIds = '';
                        Decimal tax = 0;
                        Decimal acTax = 0;
                        String acLineNumber = '';
                        String gcLineNumber = '';
                        Set<String> gcNarSet = new Set<String>();
                        Set<String> acNarSet = new Set<String>();
                        
                        List<BillingDetail__c> newBdList = lineNumberMap.get(lineNumber);
                        BillingDetailWrapper bdWrapper = new BillingDetailWrapper();
                        BillingDetailWrapper bdWrapper_AC = new BillingDetailWrapper();
                        for(BillingDetail__c obj : newBdList){
                            Decimal mediaCost = obj.BillingCost__c;
                            Decimal agencyComm = obj.AgencyCommissionForBilling__c;
                            
                            String prdName     = String.isEmpty(obj.Billing__r.InvoiceProduct__c) ? obj.Billing__r.Campaign__r.Product__r.Name : obj.Billing__r.InvoiceProduct__c;
                            String itemName = '';
                            String itemName_AC = '';
                            if(Test.isRunningTest()){
                                itemName    = obj.MediaPlanDetail__r.Client_Name__c + ' ' + obj.MediaPlanDetail__r.Product_Name__c + ' ' + obj.MediaPlanDetail__r.Media_Type__c;
                            }else{
                                itemName    = obj.Billing__r.BillingClient__r.Name.contains('엘브이엠') ? prdName:obj.MediaPlanDetail__r.Client_Name__c; //obj.MediaPlanDetail__r.Client_Name__c + ' ' + obj.MediaPlanDetail__r.Product_Name__c + ' ' + obj.MediaPlanDetail__r.Media_Type__c;
                            }
                            if(mediaCost != 0){
                                bdIds += obj.Id + ',';
                            }
                            if(agencyComm != 0){
                                acBdIds += obj.Id + ',';
                            }
                            if(String.isNotBlank(obj.Line_Number__c)){
                                gcLineNumber = obj.Line_Number__c;
                                acLineNumber = obj.Line_Number__c;
                                itemName = obj.Line_Number__c;
                            }
                            if(obj.Agency_commission_narration__c != null)acNarSet.add(obj.Agency_commission_narration__c);
                            if(obj.Agency_commission_narration__c == null)acNarSet.add('blank');
                            if(obj.Media_cost_narration__c != null)gcNarSet.add(obj.Media_cost_narration__c);
                            if(obj.Media_cost_narration__c == null)gcNarSet.add('blank');
                            itemName_AC = itemName;
                            mediaCostTotal += mediaCost;
                            agencyCommTotal += agencyComm;
                            itemName += ' Media Cost for ';
                            itemName_AC += ' Agency Commission for ';
                            itemName += ' ';
                            itemName_AC += ' ';
                            itemName += convertDateTime != null ? convertDateTime.format('MMM. yy') : Datetime.now().format('MMM. yy');
                            itemName_AC += convertDateTime != null ? convertDateTime.format('MMM. yy') : Datetime.now().format('MMM. yy');
                            if(mediaCost == null) mediaCost = 0;
                            if(agencyComm == null) agencyComm = 0;
    
                            if(obj.MediaPlan__r.MediaSubtype__c == 'Penalty' || obj.MediaPlan__r.MediaSubtype__c == 'Media Incentive'){
                                tax += 0;
                                acTax += 0;
                            }else{                            
                                tax += (mediaCost * (obj.Tax__c/100)).setScale(0, RoundingMode.HALF_UP);
                                acTax += (agencyComm * (obj.Tax__c/100)).setScale(0, RoundingMode.HALF_UP);
                            }
                            mediaCostItemName = itemName;
                            acCommItemName = itemName_AC;
                            mediaCostName += (obj.Name + ',');
                            acCommName += (obj.Name + ',');
                        }
                        if(!String.isEmpty(mediaCostName) && mediaCostName.contains(',')){
                            mediaCostName = mediaCostName.substring(0, mediaCostName.length()-1);
                        }
                        if(!String.isEmpty(acCommName) && acCommName.contains(',')){
                            acCommName = acCommName.substring(0, acCommName.length()-1);
                        }

                        String gcNar = '';
                        if(String.isNotBlank(gcLineNumber) && gcNarSet.size() == 1){
                            for(String gc : gcNarSet){
                                if(gc != 'blank'){
                                    gcNar = gc;
                                }
                            }
                            if(gcNar != ''){
                                mediaCostItemName = gcLineNumber + ' ' + gcNar;
                            }
                        }
                        
                        bdWrapper.Id = bdIds.removeEnd(',');
                        bdWrapper.ItemName = mediaCostItemName;
                        bdWrapper.Name = mediaCostName;
                        bdWrapper.Tax = tax;
                        bdWrapper.CommissionForBilling = mediaCostTotal;
                        bdWrapper.InvoiceDescription = '';

                        
                        String acNar = '';
                        if(String.isNotBlank(acLineNumber) && acNarSet.size() == 1){
                            for(String ac : acNarSet){
                                if(ac != 'blank'){
                                    acNar = ac;
                                }
                            }
                            if(acNar != ''){
                                acCommItemName = acLineNumber + ' ' + acNar;
                            }
                        }

                        bdWrapper_AC.Id = acBdIds.removeEnd(',');
                        bdWrapper_AC.ItemName = acCommItemName;
                        bdWrapper_AC.Name = acCommName;
                        bdWrapper_AC.Tax = acTax;
                        bdWrapper_AC.CommissionForBilling = agencyCommTotal;
                        bdWrapper_AC.InvoiceDescription = '';

                        if(newBdList.size() > 1){
                            String billDesc4 = newBdList[0].PO_Number__c != null ? newBdList[0].PO_Number__c: '';
                            for(BillingDetail__c obj : newBdList){
                                if(obj.BillDescription4__c != null){
                                    billDesc4 += ', ' + obj.BillDescription4__c;
                                }                            
                            }
                            bdWrapper.InvoiceDescription = newBdList[0].PO_Number__c == null ? billDesc4.removeStart(', '):billDesc4;
                            bdWrapper_AC.InvoiceDescription = newBdList[0].PO_Number__c == null ? billDesc4.removeStart(', '):billDesc4;
                        }else if(newBdList.size() == 1){
                            bdWrapper.InvoiceDescription    = (newBdList[0].PO_Number__c != null ? newBdList[0].PO_Number__c: '') + (newBdList[0].PO_Number__c != null ? ', ' :'') + (newBdList[0].BillDescription4__c != null ? newBdList[0].BillDescription4__c : '');
                            bdWrapper.InvoiceDescription    = bdWrapper.InvoiceDescription.removeEnd(', ');
                            bdWrapper_AC.InvoiceDescription    = (newBdList[0].PO_Number__c != null ? newBdList[0].PO_Number__c: '') + (newBdList[0].PO_Number__c != null ? ', ' :'') + (newBdList[0].BillDescription4__c != null ? newBdList[0].BillDescription4__c : '');
                            bdWrapper_AC.InvoiceDescription    = bdWrapper_AC.InvoiceDescription.removeEnd(', ');
                        }
                        wrapper.TotAmount   += bdWrapper.CommissionForBilling;
                        wrapper.TotAmount   += bdWrapper_AC.CommissionForBilling;
                        wrapper.TotTax      += bdWrapper.Tax.setScale(0, RoundingMode.HALF_UP);                    
                        wrapper.TotTax      += bdWrapper_AC.Tax.setScale(0, RoundingMode.HALF_UP);
                        if(bdWrapper.CommissionForBilling != 0) bdWrapperList.add(bdWrapper);
                        if(bdWrapper_AC.CommissionForBilling != 0){
                            List<String> idsList = bdWrapper.Id.split(',');
                            List<String> idsList_AC = bdWrapper_AC.Id.split(',');
                            Set<String> idSet = new Set<String>();
                            for(String Ids : idsList){
                                idSet.add(Ids);
                            }                  
                            for(String Ids_AC : idsList_AC){
                                idSet.add(Ids_AC);
                            }
                            String newIds = '';
                            for(String Id : idSet){
                                wrapper.bdIDS.add(Id);
                            }
                            bdWrapperList.add(bdWrapper_AC);
                        }
                    }
                }else if(wrapper.costType == 'GC_M_AC_T'){                    
                    Decimal agencyCommTotal = 0;
                    String acCommItemName = '';
                    String acCommName = '';
                    String bdIds = '';
                    String acBdIds = '';                    
                    Decimal acTax = 0;
                    BillingDetailWrapper bdWrapper_AC = new BillingDetailWrapper();
                    for(BillingDetail__c obj : bdList){
                        BillingDetailWrapper bdWrapper = new BillingDetailWrapper();
                        Decimal mediaCost = obj.BillingCost__c;
                        Decimal tax = 0;
                        String gcNarration = obj.Media_cost_narration__c;
                        Decimal agencyComm = obj.AgencyCommissionForBilling__c;
                        String prdName     = String.isEmpty(obj.Billing__r.InvoiceProduct__c) ? obj.Billing__r.Campaign__r.Product__r.Name : obj.Billing__r.InvoiceProduct__c;
                        String itemName = '';
                        String itemName_AC = '';
                        if(Test.isRunningTest()){
                            itemName    = obj.MediaPlanDetail__r.Client_Name__c + ' ' + obj.MediaPlanDetail__r.Product_Name__c + ' ' + obj.MediaPlanDetail__r.Media_Type__c;
                        }else{
                            itemName    = obj.Billing__r.BillingClient__r.Name.contains('엘브이엠') ? prdName:obj.MediaPlanDetail__r.Client_Name__c; //obj.MediaPlanDetail__r.Client_Name__c + ' ' + obj.MediaPlanDetail__r.Product_Name__c + ' ' + obj.MediaPlanDetail__r.Media_Type__c;
                        }
                        itemName_AC = itemName;
                        if(mediaCost != 0){
                            bdIds += obj.Id + ',';
                        }
                        if(agencyComm != 0){
                            acBdIds += obj.Id + ',';
                        }
                        
                        agencyCommTotal += agencyComm;
                        itemName_AC += ' Agency Commission for ';
                        itemName_AC += ' ';
                        itemName_AC += convertDateTime != null ? convertDateTime.format('MMM. yy') : Datetime.now().format('MMM. yy');
                        itemName += ' Media Cost for ';
                        itemName += ' ';
                        itemName += convertDateTime != null ? convertDateTime.format('MMM. yy') : Datetime.now().format('MMM. yy');
                        if(mediaCost == null) mediaCost = 0;
                        if(agencyComm == null) agencyComm = 0;
                        if(obj.MediaPlan__r.MediaSubtype__c == 'Penalty' || obj.MediaPlan__r.MediaSubtype__c == 'Media Incentive'){
                            bdWrapper.OriginalTax = 0;
                            tax = 0;
                            acTax += 0;
                        }else{                 
                            bdWrapper.OriginalTax = obj.Tax__c;           
                            tax = (mediaCost * (obj.Tax__c/100)).setScale(0, RoundingMode.HALF_UP);
                            acTax += (agencyComm * (obj.Tax__c/100)).setScale(0, RoundingMode.HALF_UP);
                        }                        
                        acCommItemName = itemName_AC;                        
                        acCommName += (obj.Name + ',');
                        
                        if(!String.isEmpty(gcNarration)){
                            bdWrapper.ItemName = gcNarration;
                        }else{
                            bdWrapper.ItemName = itemName;
                        }

                        bdWrapper.Id = obj.Id;
                        bdWrapper.ItemName = ItemName;
                        bdWrapper.Name = obj.Name;
                        bdWrapper.Tax = tax;
                        bdWrapper.CommissionForBilling = mediaCost;
                        bdWrapper.InvoiceDescription		= obj.InvoiceDescription__c;
                        bdWrapper.InvoiceDescription		= (obj.PO_Number__c != null ? obj.PO_Number__c: '') + (obj.PO_Number__c != null ? ', ' :'') + (obj.BillDescription4__c != null ? obj.BillDescription4__c : '');
                        bdWrapper.InvoiceDescription        = bdWrapper.InvoiceDescription.removeEnd(', ');
                        
                        wrapper.TotAmount   += bdWrapper.CommissionForBilling;
                        wrapper.TotTax      += bdWrapper.Tax.setScale(0, RoundingMode.HALF_UP); 
                        if(bdWrapper.CommissionForBilling != 0) bdWrapperList.add(bdWrapper);
                    }
                    if(!String.isEmpty(acCommName) && acCommName.contains(',')){
                        acCommName = acCommName.substring(0, acCommName.length()-1);
                    }
                    bdWrapper_AC.Id = acBdIds.removeEnd(',');
                    bdWrapper_AC.ItemName = acCommItemName;
                    bdWrapper_AC.Name = acCommName;
                    bdWrapper_AC.Tax = acTax;
                    bdWrapper_AC.CommissionForBilling = agencyCommTotal;
                    bdWrapper_AC.InvoiceDescription = '';

                    if(bdList.size() > 1){
                        String billDesc4 = bdList[0].PO_Number__c != null ? bdList[0].PO_Number__c: '';
                        for(BillingDetail__c obj : bdList){
                            if(obj.BillDescription4__c != null){
                                billDesc4 += ', ' + obj.BillDescription4__c;
                            }                            
                        }                        
                        bdWrapper_AC.InvoiceDescription = bdList[0].PO_Number__c == null ? billDesc4.removeStart(', '):billDesc4;
                    }else if(bdList.size() == 1){                        
                        bdWrapper_AC.InvoiceDescription    = (bdList[0].PO_Number__c != null ? bdList[0].PO_Number__c: '') + (bdList[0].PO_Number__c != null ? ', ' :'') + (bdList[0].BillDescription4__c != null ? bdList[0].BillDescription4__c : '');
                        bdWrapper_AC.InvoiceDescription    = bdWrapper_AC.InvoiceDescription.removeEnd(', ');
                    }
                    
                    wrapper.TotAmount   += bdWrapper_AC.CommissionForBilling;                    
                    wrapper.TotTax      += bdWrapper_AC.Tax.setScale(0, RoundingMode.HALF_UP);
                    
                    
                    if(bdWrapper_AC.CommissionForBilling != 0){
                        List<String> idsList = bdIds.split(',');
                        List<String> idsList_AC = bdWrapper_AC.Id.split(',');
                        Set<String> idSet = new Set<String>();
                        for(String Ids : idsList){
                            idSet.add(Ids);
                        }                  
                        for(String Ids_AC : idsList_AC){
                            idSet.add(Ids_AC);
                        }
                        String newIds = '';
                        for(String Id : idSet){
                            wrapper.bdIDS.add(Id);
                        }
                        bdWrapperList.add(bdWrapper_AC);
                    }
                }else if(wrapper.costType == 'G_GC_M_AC_T'){
                    BillingDetailWrapper bdWrapper_AC = new BillingDetailWrapper();
                    String acBdIds = '';                        
                    Decimal acTax = 0;
                    Decimal agencyCommTotal = 0;
                    String acCommItemName = '';
                    String acCommName = '';
                    String bdIds = '';
                    String invoiceDescription = '';
                    for(String lineNumber : lineNumberMap.keySet()){
                        
                        List<BillingDetail__c> newBdList = lineNumberMap.get(lineNumber);
                        for(BillingDetail__c obj : newBdList){
                            BillingDetailWrapper bdWrapper = new BillingDetailWrapper();
                            Decimal mediaCost = obj.BillingCost__c;
                            Decimal tax = 0;
                            String gcLineNumber = obj.Line_Number__c;
                            String gcNarration = obj.Media_cost_narration__c;
                            Decimal agencyComm = obj.AgencyCommissionForBilling__c;
                            String prdName     = String.isEmpty(obj.Billing__r.InvoiceProduct__c) ? obj.Billing__r.Campaign__r.Product__r.Name : obj.Billing__r.InvoiceProduct__c;
                            String itemName = '';
                            String itemName_AC = '';
                            if(Test.isRunningTest()){
                                itemName    = obj.MediaPlanDetail__r.Client_Name__c + ' ' + obj.MediaPlanDetail__r.Product_Name__c + ' ' + obj.MediaPlanDetail__r.Media_Type__c;
                            }else{
                                itemName    = obj.Billing__r.BillingClient__r.Name.contains('엘브이엠') ? prdName:obj.MediaPlanDetail__r.Client_Name__c; //obj.MediaPlanDetail__r.Client_Name__c + ' ' + obj.MediaPlanDetail__r.Product_Name__c + ' ' + obj.MediaPlanDetail__r.Media_Type__c;
                            }
                            if(mediaCost != 0){
                                bdIds += obj.Id + ',';
                            }
                            if(agencyComm != 0){
                                acBdIds += obj.Id + ',';
                            }
                            itemName_AC = itemName;
                            if(!String.isEmpty(gcLineNumber)){
                                if(!String.isEmpty(gcNarration)){
                                    bdWrapper.ItemName = gcLineNumber + ' ' + gcNarration;
                                }else{
                                    itemName = obj.Line_Number__c;
                                    itemName += ' Media Cost for ';
                                    itemName += ' ';
                                    itemName += convertDateTime != null ? convertDateTime.format('MMM. yy') : Datetime.now().format('MMM. yy');
                                }
                            }
                            agencyCommTotal += agencyComm;
                            itemName_AC += ' Agency Commission for ';
                            itemName_AC += ' ';
                            itemName_AC += convertDateTime != null ? convertDateTime.format('MMM. yy') : Datetime.now().format('MMM. yy');
                            if(mediaCost == null) mediaCost = 0;
                            if(agencyComm == null) agencyComm = 0;
    
                            if(obj.MediaPlan__r.MediaSubtype__c == 'Penalty' || obj.MediaPlan__r.MediaSubtype__c == 'Media Incentive'){
                                tax = 0;
                                acTax += 0;
                            }else{
                                tax = (mediaCost * (obj.Tax__c/100)).setScale(0, RoundingMode.HALF_UP);
                                acTax += (agencyComm * (obj.Tax__c/100)).setScale(0, RoundingMode.HALF_UP);
                            }                            
                            acCommItemName = itemName_AC;                            
                            acCommName += (obj.Name + ',');

                            bdWrapper.Id = obj.Id;
                            bdWrapper.ItemName = itemName;
                            bdWrapper.Name = obj.Name;
                            bdWrapper.Tax = tax;
                            bdWrapper.CommissionForBilling = mediaCost;
                            bdWrapper.InvoiceDescription		= obj.InvoiceDescription__c;
                            bdWrapper.InvoiceDescription		= (obj.PO_Number__c != null ? obj.PO_Number__c: '') + (obj.PO_Number__c != null ? ', ' :'') + (obj.BillDescription4__c != null ? obj.BillDescription4__c : '');
                            bdWrapper.InvoiceDescription        = bdWrapper.InvoiceDescription.removeEnd(', ');
                            if(agencyComm != 0){
                                invoiceDescription += bdWrapper.InvoiceDescription + ', ';
                            }
                            wrapper.TotAmount   += bdWrapper.CommissionForBilling;
                            wrapper.TotTax      += bdWrapper.Tax.setScale(0, RoundingMode.HALF_UP);

                            if(bdWrapper.CommissionForBilling != 0) bdWrapperList.add(bdWrapper);

                        }
                    }
                    if(!String.isEmpty(acCommName) && acCommName.contains(',')){
                        acCommName = acCommName.substring(0, acCommName.length()-1);
                    }
                    bdWrapper_AC.Id = acBdIds.removeEnd(',');
                    bdWrapper_AC.ItemName = acCommItemName;
                    bdWrapper_AC.Name = acCommName;
                    bdWrapper_AC.Tax = acTax;
                    bdWrapper_AC.CommissionForBilling = agencyCommTotal;
                    bdWrapper_AC.InvoiceDescription = invoiceDescription.removeEnd(', ');
                    
                    wrapper.TotAmount   += bdWrapper_AC.CommissionForBilling;
                    wrapper.TotTax      += bdWrapper_AC.Tax.setScale(0, RoundingMode.HALF_UP);
                    
                    if(bdWrapper_AC.CommissionForBilling != 0){
                        List<String> idsList = bdIds.split(',');
                        List<String> idsList_AC = bdWrapper_AC.Id.split(',');
                        Set<String> idSet = new Set<String>();
                        for(String Ids : idsList){
                            idSet.add(Ids);
                        }                  
                        for(String Ids_AC : idsList_AC){
                            idSet.add(Ids_AC);
                        }
                        String newIds = '';
                        for(String Id : idSet){
                            wrapper.bdIDS.add(Id);
                        }
                        bdWrapperList.add(bdWrapper_AC);
                    }
                }else if(wrapper.costType == 'GC_AC_T'){
                    for(BillingDetail__c obj : bdList){
                        Decimal tax = 0;
                        Decimal acTax = 0;
                        BillingDetailWrapper bdWrapper = new BillingDetailWrapper();                    
                        Decimal mediaCost = obj.BillingCost__c;
                        Decimal agencyComm = obj.AgencyCommissionForBilling__c;
                        String prdName     = String.isEmpty(obj.Billing__r.InvoiceProduct__c) ? obj.Billing__r.Campaign__r.Product__r.Name : obj.Billing__r.InvoiceProduct__c;
                        String itemName = '';                        
                        if(Test.isRunningTest()){
                            itemName    = obj.MediaPlanDetail__r.Client_Name__c + ' ' + obj.MediaPlanDetail__r.Product_Name__c + ' ' + obj.MediaPlanDetail__r.Media_Type__c;
                        }else{
                            itemName    = obj.Billing__r.BillingClient__r.Name.contains('엘브이엠') ? prdName:obj.MediaPlanDetail__r.Client_Name__c; //obj.MediaPlanDetail__r.Client_Name__c + ' ' + obj.MediaPlanDetail__r.Product_Name__c + ' ' + obj.MediaPlanDetail__r.Media_Type__c;
                        }                        
                        
                        itemName += ' Total Cost for ';
                        itemName += ' ';
                        itemName += convertDateTime != null ? convertDateTime.format('MMM. yy') : Datetime.now().format('MMM. yy');
                        if(mediaCost == null) mediaCost = 0;
                        if(agencyComm == null) agencyComm = 0;
                        if(obj.MediaPlan__r.MediaSubtype__c == 'Penalty' || obj.MediaPlan__r.MediaSubtype__c == 'Media Incentive'){
                            tax = 0;
                            acTax = 0;
                        }else{                            
                            tax = (mediaCost * (obj.Tax__c/100)).setScale(0, RoundingMode.HALF_UP);
                            acTax = (agencyComm * (obj.Tax__c/100)).setScale(0, RoundingMode.HALF_UP);
                        }
                        bdWrapper.Id = obj.Id;
                        bdWrapper.ItemName = itemName;
                        bdWrapper.Name = obj.Name;
                        bdWrapper.Tax = tax + acTax;
                        bdWrapper.CommissionForBilling = mediaCost + agencyComm;
                        bdWrapper.InvoiceDescription		= obj.InvoiceDescription__c;
                        bdWrapper.InvoiceDescription		= (obj.PO_Number__c != null ? obj.PO_Number__c: '') + (obj.PO_Number__c != null ? ', ' :'') + (obj.BillDescription4__c != null ? obj.BillDescription4__c : '');
                        bdWrapper.InvoiceDescription        = bdWrapper.InvoiceDescription.removeEnd(', ');
                        
                        
                        wrapper.TotAmount   += bdWrapper.CommissionForBilling;                    
                        wrapper.TotTax      += bdWrapper.Tax.setScale(0, RoundingMode.HALF_UP);
                        if(bdWrapper.CommissionForBilling != 0){
                            bdWrapperList.add(bdWrapper);
                            wrapper.bdIDS.add(bdWrapper.Id);
                        } 
                        
                    }
                    
                    
                }else if(wrapper.costType == 'G_GC_AC_T'){
                    for(String lineNumber : lineNumberMap.keySet()){
                        List<BillingDetail__c> newBdList = lineNumberMap.get(lineNumber);
                        for(BillingDetail__c obj : newBdList){
                            BillingDetailWrapper bdWrapper = new BillingDetailWrapper();
                            Decimal tax = 0;
                            Decimal acTax = 0;
                            Decimal mediaCost = obj.BillingCost__c;
                            Decimal agencyComm = obj.AgencyCommissionForBilling__c;
                            String prdName     = String.isEmpty(obj.Billing__r.InvoiceProduct__c) ? obj.Billing__r.Campaign__r.Product__r.Name : obj.Billing__r.InvoiceProduct__c;
                            String itemName = '';
                            if(Test.isRunningTest()){
                                itemName    = obj.MediaPlanDetail__r.Client_Name__c + ' ' + obj.MediaPlanDetail__r.Product_Name__c + ' ' + obj.MediaPlanDetail__r.Media_Type__c;
                            }else{
                                itemName    = obj.Billing__r.BillingClient__r.Name.contains('엘브이엠') ? prdName:obj.MediaPlanDetail__r.Client_Name__c; //obj.MediaPlanDetail__r.Client_Name__c + ' ' + obj.MediaPlanDetail__r.Product_Name__c + ' ' + obj.MediaPlanDetail__r.Media_Type__c;
                            }
                            if(obj.Line_Number__c != null){
                                itemName = obj.Line_Number__c;
                            }

                            itemName += ' Total Cost for ';   
                            itemName += ' ';
                            itemName += convertDateTime != null ? convertDateTime.format('MMM. yy') : Datetime.now().format('MMM. yy');                            
                            
                            if(mediaCost == null) mediaCost = 0;
                            if(agencyComm == null) agencyComm = 0;
    
                            if(obj.MediaPlan__r.MediaSubtype__c == 'Penalty' || obj.MediaPlan__r.MediaSubtype__c == 'Media Incentive'){
                                tax = 0;
                                acTax = 0;
                            }else{
                                tax = (mediaCost * (obj.Tax__c/100)).setScale(0, RoundingMode.HALF_UP);
                                acTax = (agencyComm * (obj.Tax__c/100)).setScale(0, RoundingMode.HALF_UP);
                            }
                            
                            bdWrapper.Id = obj.Id;
                            bdWrapper.ItemName = itemName;
                            bdWrapper.Name = obj.Name;
                            bdWrapper.Tax = tax + acTax;
                            bdWrapper.CommissionForBilling = mediaCost + agencyComm;
                            bdWrapper.InvoiceDescription		= obj.InvoiceDescription__c;
                            bdWrapper.InvoiceDescription		= (obj.PO_Number__c != null ? obj.PO_Number__c: '') + (obj.PO_Number__c != null ? ', ' :'') + (obj.BillDescription4__c != null ? obj.BillDescription4__c : '');
                            bdWrapper.InvoiceDescription        = bdWrapper.InvoiceDescription.removeEnd(', ');

                            wrapper.TotAmount   += bdWrapper.CommissionForBilling;
                            wrapper.TotTax      += bdWrapper.Tax.setScale(0, RoundingMode.HALF_UP);
                            if(bdWrapper.CommissionForBilling != 0){
                                bdWrapperList.add(bdWrapper);
                                wrapper.bdIDS.add(bdWrapper.Id);
                            }
                        }
                    }
                }else if(wrapper.costType == 'GC_M_AC_M'){
                    String bdIds = '';
                    String acBdIds = '';
                    for(BillingDetail__c obj : bdList){
                        BillingDetailWrapper bdWrapper = new BillingDetailWrapper();
                        BillingDetailWrapper bdWrapper_AC = new BillingDetailWrapper();
                        Decimal mediaCost = obj.BillingCost__c;
                        Decimal tax = 0;
                        Decimal acTax = 0;
                        String gcNarration = obj.Media_cost_narration__c;
                        String acNarration = obj.Agency_commission_narration__c;
                        Decimal agencyComm = obj.AgencyCommissionForBilling__c;
                        String prdName     = String.isEmpty(obj.Billing__r.InvoiceProduct__c) ? obj.Billing__r.Campaign__r.Product__r.Name : obj.Billing__r.InvoiceProduct__c;
                        String itemName = '';
                        String itemName_AC = '';
                        if(Test.isRunningTest()){
                            itemName    = obj.MediaPlanDetail__r.Client_Name__c + ' ' + obj.MediaPlanDetail__r.Product_Name__c + ' ' + obj.MediaPlanDetail__r.Media_Type__c;
                        }else{
                            itemName    = obj.Billing__r.BillingClient__r.Name.contains('엘브이엠') ? prdName:obj.MediaPlanDetail__r.Client_Name__c; //obj.MediaPlanDetail__r.Client_Name__c + ' ' + obj.MediaPlanDetail__r.Product_Name__c + ' ' + obj.MediaPlanDetail__r.Media_Type__c;
                        }
                        itemName_AC = itemName;
                        if(mediaCost != 0){
                            bdIds += obj.Id + ',';
                        }
                        if(agencyComm != 0){
                            acBdIds += obj.Id + ',';
                        }                        
                        
                        itemName_AC += ' Agency Commission for ';
                        itemName_AC += ' ';
                        itemName_AC += convertDateTime != null ? convertDateTime.format('MMM. yy') : Datetime.now().format('MMM. yy');
                        itemName += ' Media Cost for ';
                        itemName += ' ';
                        itemName += convertDateTime != null ? convertDateTime.format('MMM. yy') : Datetime.now().format('MMM. yy');
                        if(mediaCost == null) mediaCost = 0;
                        if(agencyComm == null) agencyComm = 0;
                        if(obj.MediaPlan__r.MediaSubtype__c == 'Penalty' || obj.MediaPlan__r.MediaSubtype__c == 'Media Incentive'){
                            bdWrapper.OriginalTax = 0;
                            tax = 0;
                            acTax += 0;
                        }else{                 
                            bdWrapper.OriginalTax = obj.Tax__c;           
                            tax = (mediaCost * (obj.Tax__c/100)).setScale(0, RoundingMode.HALF_UP);
                            acTax += (agencyComm * (obj.Tax__c/100)).setScale(0, RoundingMode.HALF_UP);
                        }
                        
                        if(!String.isEmpty(gcNarration)){
                            bdWrapper.ItemName = gcNarration;
                        }else{
                            bdWrapper.ItemName = itemName;
                        }
                        if(!String.isEmpty(acNarration)){
                            bdWrapper_AC.ItemName = acNarration;
                        }else{
                            bdWrapper_AC.ItemName = itemName_AC;
                        }

                        bdWrapper.Id = obj.Id;                        
                        bdWrapper.Name = obj.Name;
                        bdWrapper.Tax = tax;
                        bdWrapper.CommissionForBilling = mediaCost;
                        bdWrapper.InvoiceDescription		= obj.InvoiceDescription__c;
                        bdWrapper.InvoiceDescription		= (obj.PO_Number__c != null ? obj.PO_Number__c: '') + (obj.PO_Number__c != null ? ', ' :'') + (obj.BillDescription4__c != null ? obj.BillDescription4__c : '');
                        bdWrapper.InvoiceDescription        = bdWrapper.InvoiceDescription.removeEnd(', ');
                        bdWrapper_AC.Id = obj.Id;                        
                        bdWrapper_AC.Name = obj.Name;
                        bdWrapper_AC.Tax = acTax;
                        bdWrapper_AC.CommissionForBilling = agencyComm;
                        bdWrapper_AC.InvoiceDescription		= obj.InvoiceDescription__c;
                        bdWrapper_AC.InvoiceDescription		= (obj.PO_Number__c != null ? obj.PO_Number__c: '') + (obj.PO_Number__c != null ? ', ' :'') + (obj.BillDescription4__c != null ? obj.BillDescription4__c : '');
                        bdWrapper_AC.InvoiceDescription        = bdWrapper_AC.InvoiceDescription.removeEnd(', ');
                        
                        wrapper.TotAmount   += bdWrapper.CommissionForBilling;
                        wrapper.TotTax      += bdWrapper.Tax.setScale(0, RoundingMode.HALF_UP); 
                        wrapper.TotAmount   += bdWrapper_AC.CommissionForBilling;                    
                        wrapper.TotTax      += bdWrapper_AC.Tax.setScale(0, RoundingMode.HALF_UP);
                        if(bdWrapper.CommissionForBilling != 0) bdWrapperList.add(bdWrapper);
                        if(bdWrapper_AC.CommissionForBilling != 0) bdWrapperList.add(bdWrapper_AC);
                    }
                    
                    if(String.isNotBlank(acBdIds)){
                        List<String> idsList = bdIds.split(',');
                        List<String> idsList_AC = acBdIds.split(',');
                        Set<String> idSet = new Set<String>();
                        for(String Ids : idsList){
                            idSet.add(Ids);
                        }                  
                        for(String Ids_AC : idsList_AC){
                            idSet.add(Ids_AC);
                        }
                        String newIds = '';
                        for(String Id : idSet){
                            wrapper.bdIDS.add(Id);
                        }                        
                    }
                    
                }else if(wrapper.costType == 'G_GC_M_AC_M'){
                    for(String lineNumber : lineNumberMap.keySet()){
                        String bdIds = '';
                        String acBdIds = '';
                        List<BillingDetail__c> newBdList = lineNumberMap.get(lineNumber);
                        for(BillingDetail__c obj : newBdList){
                            BillingDetailWrapper bdWrapper = new BillingDetailWrapper();
                            BillingDetailWrapper bdWrapper_AC = new BillingDetailWrapper();
                            Decimal mediaCost = obj.BillingCost__c;
                            Decimal acTax = 0;
                            Decimal tax = 0;
                            Decimal agencyComm = obj.AgencyCommissionForBilling__c;
                            String prdName     = String.isEmpty(obj.Billing__r.InvoiceProduct__c) ? obj.Billing__r.Campaign__r.Product__r.Name : obj.Billing__r.InvoiceProduct__c;
                            String itemName = '';
                            String itemName_AC = '';
                            if(Test.isRunningTest()){
                                itemName    = obj.MediaPlanDetail__r.Client_Name__c + ' ' + obj.MediaPlanDetail__r.Product_Name__c + ' ' + obj.MediaPlanDetail__r.Media_Type__c;
                            }else{
                                itemName    = obj.Billing__r.BillingClient__r.Name.contains('엘브이엠') ? prdName:obj.MediaPlanDetail__r.Client_Name__c; //obj.MediaPlanDetail__r.Client_Name__c + ' ' + obj.MediaPlanDetail__r.Product_Name__c + ' ' + obj.MediaPlanDetail__r.Media_Type__c;
                            }
                            if(mediaCost != 0){
                                bdIds += obj.Id + ',';
                            }
                            if(agencyComm != 0){
                                acBdIds += obj.Id + ',';
                            }
                            if(obj.Line_Number__c != null){
                                itemName = obj.Line_Number__c;
                            }
                            itemName_AC = itemName;                            
                            itemName += ' Media Cost for ';
                            itemName += ' ';
                            itemName_AC += ' Agency Commission for ';
                            itemName_AC += ' ';
                            itemName += convertDateTime != null ? convertDateTime.format('MMM. yy') : Datetime.now().format('MMM. yy');
                            itemName_AC += convertDateTime != null ? convertDateTime.format('MMM. yy') : Datetime.now().format('MMM. yy');
                            if(mediaCost == null) mediaCost = 0;
                            if(agencyComm == null) agencyComm = 0;
    
                            if(obj.MediaPlan__r.MediaSubtype__c == 'Penalty' || obj.MediaPlan__r.MediaSubtype__c == 'Media Incentive'){
                                tax = 0;
                                acTax += 0;
                            }else{
                                tax = (mediaCost * (obj.Tax__c/100)).setScale(0, RoundingMode.HALF_UP);
                                acTax += (agencyComm * (obj.Tax__c/100)).setScale(0, RoundingMode.HALF_UP);
                            }                            
                            
                            bdWrapper.Id = obj.Id;
                            bdWrapper.ItemName = itemName;
                            bdWrapper.Name = obj.Name;
                            bdWrapper.Tax = tax;
                            bdWrapper.CommissionForBilling = mediaCost;
                            bdWrapper.InvoiceDescription		= obj.InvoiceDescription__c;
                            bdWrapper.InvoiceDescription		= (obj.PO_Number__c != null ? obj.PO_Number__c: '') + (obj.PO_Number__c != null ? ', ' :'') + (obj.BillDescription4__c != null ? obj.BillDescription4__c : '');
                            bdWrapper.InvoiceDescription        = bdWrapper.InvoiceDescription.removeEnd(', ');
                            bdWrapper_AC.Id = obj.Id;
                            bdWrapper_AC.ItemName = itemName_AC;
                            bdWrapper_AC.Name = obj.Name;
                            bdWrapper_AC.Tax = acTax;
                            bdWrapper_AC.CommissionForBilling = agencyComm;
                            bdWrapper_AC.InvoiceDescription		= obj.InvoiceDescription__c;
                            bdWrapper_AC.InvoiceDescription		= (obj.PO_Number__c != null ? obj.PO_Number__c: '') + (obj.PO_Number__c != null ? ', ' :'') + (obj.BillDescription4__c != null ? obj.BillDescription4__c : '');
                            bdWrapper_AC.InvoiceDescription     = bdWrapper_AC.InvoiceDescription.removeEnd(', ');

                            wrapper.TotAmount   += bdWrapper.CommissionForBilling;
                            wrapper.TotTax      += bdWrapper.Tax.setScale(0, RoundingMode.HALF_UP);
                            wrapper.TotAmount   += bdWrapper_AC.CommissionForBilling;
                            wrapper.TotTax      += bdWrapper_AC.Tax.setScale(0, RoundingMode.HALF_UP);

                            if(bdWrapper.CommissionForBilling != 0) bdWrapperList.add(bdWrapper);
                            if(bdWrapper_AC.CommissionForBilling != 0) bdWrapperList.add(bdWrapper_AC);

                        }
                        
                        if(String.isNotBlank(acBdIds)){
                            List<String> idsList = bdIds.split(',');
                            List<String> idsList_AC = acBdIds.split(',');
                            Set<String> idSet = new Set<String>();
                            for(String Ids : idsList){
                                idSet.add(Ids);
                            }                  
                            for(String Ids_AC : idsList_AC){
                                idSet.add(Ids_AC);
                            }
                            String newIds = '';
                            for(String Id : idSet){
                                wrapper.bdIDS.add(Id);
                            }
                        }
                    }
                }else if(wrapper.costType == 'GC_AC_CN_T'){
                    Decimal mediaCostTotal = 0;
                    Decimal agencyCommTotal = 0;
                    String mediaCostItemName = '';
                    String mediaCostName = '';                    
                    String bdIds = '';
                    String acBdIds = '';
                    Decimal tax = 0;
                    Decimal acTax = 0;                    
                    BillingDetailWrapper bdWrapper = new BillingDetailWrapper();                    
                    for(BillingDetail__c obj : bdList){
                        Decimal mediaCost = 0;
                        Decimal agencyComm = 0;
                        if(!obj.Credit_Note__c){
                            mediaCost = obj.BillingCost__c;
                            agencyComm = obj.AgencyCommissionForBilling__c;
                        }else{
                            if(obj.Credit_Note_Tax__c){
                                mediaCost = obj.BillingCost__c;
                                agencyComm = obj.AgencyCommissionForBilling__c;
                            }
                        }
                        String prdName     = String.isEmpty(obj.Billing__r.InvoiceProduct__c) ? obj.Billing__r.Campaign__r.Product__r.Name : obj.Billing__r.InvoiceProduct__c;
                        String itemName = '';                        
                        if(Test.isRunningTest()){
                            itemName    = obj.MediaPlanDetail__r.Client_Name__c + ' ' + obj.MediaPlanDetail__r.Product_Name__c + ' ' + obj.MediaPlanDetail__r.Media_Type__c;
                        }else{
                            itemName    = obj.Billing__r.BillingClient__r.Name.contains('엘브이엠') ? prdName:obj.MediaPlanDetail__r.Client_Name__c; //obj.MediaPlanDetail__r.Client_Name__c + ' ' + obj.MediaPlanDetail__r.Product_Name__c + ' ' + obj.MediaPlanDetail__r.Media_Type__c;
                        }                        
                        if(mediaCost != 0){
                            if(!obj.Credit_Note__c){
                                bdIds += obj.Id + ',';
                            }else{
                                if(obj.Credit_Note_Tax__c){
                                    bdIds += obj.Id + ',';
                                }
                            }
                        }
                        if(agencyComm != 0){
                            if(!obj.Credit_Note__c){
                                acBdIds += obj.Id + ',';
                            }else{
                                if(obj.Credit_Note_Tax__c){
                                    acBdIds += obj.Id + ',';
                                }
                            }                                
                        }
                        mediaCostTotal += mediaCost;
                        agencyCommTotal += agencyComm;                        
                        itemName += ' Total Cost for ';
                        itemName += ' ';
                        itemName += convertDateTime != null ? convertDateTime.format('MMM. yy') : Datetime.now().format('MMM. yy');
                        if(mediaCost == null) mediaCost = 0;
                        if(agencyComm == null) agencyComm = 0;
                        if(obj.MediaPlan__r.MediaSubtype__c == 'Penalty' || obj.MediaPlan__r.MediaSubtype__c == 'Media Incentive'){
                            tax += 0;
                            acTax += 0;
                        }else{                            
                            tax += (mediaCost * (obj.Tax__c/100)).setScale(0, RoundingMode.HALF_UP);
                            acTax += (agencyComm * (obj.Tax__c/100)).setScale(0, RoundingMode.HALF_UP);
                        }
                        mediaCostItemName = itemName;                        
                        if(!obj.Credit_Note__c){
                            mediaCostName += (obj.Name + ',');
                        }else{
                            if(obj.Credit_Note_Tax__c){
                                mediaCostName += (obj.Name + ',');
                            }
                        }
                        
                    }
                    if(!String.isEmpty(mediaCostName) && mediaCostName.contains(',')){
                        mediaCostName = mediaCostName.substring(0, mediaCostName.length()-1);
                    }

                    bdWrapper.Id = bdIds.removeEnd(',');
                    bdWrapper.ItemName = mediaCostItemName;
                    bdWrapper.Name = mediaCostName;
                    bdWrapper.Tax = tax + acTax;
                    bdWrapper.CommissionForBilling = mediaCostTotal + agencyCommTotal;
                    bdWrapper.InvoiceDescription = '';                    

                    if(bdList.size() > 1){
                        String billDesc4 = bdList[0].PO_Number__c != null ? bdList[0].PO_Number__c: '';
                        for(BillingDetail__c obj : bdList){
                            if(obj.BillDescription4__c != null){
                                billDesc4 += ', ' + obj.BillDescription4__c;
                            }                            
                        }
                        bdWrapper.InvoiceDescription = bdList[0].PO_Number__c == null ? billDesc4.removeStart(', '):billDesc4;                        
                    }else if(bdList.size() == 1){
                        bdWrapper.InvoiceDescription    = (bdList[0].PO_Number__c != null ? bdList[0].PO_Number__c: '') + (bdList[0].PO_Number__c != null ? ', ' :'') + (bdList[0].BillDescription4__c != null ? bdList[0].BillDescription4__c : '');
                        bdWrapper.InvoiceDescription    = bdWrapper.InvoiceDescription.removeEnd(', ');                        
                    }
                    wrapper.TotAmount   += bdWrapper.CommissionForBilling;                    
                    wrapper.TotTax      += bdWrapper.Tax.setScale(0, RoundingMode.HALF_UP);                                        
                    
                    if(bdWrapper.CommissionForBilling != 0) bdWrapperList.add(bdWrapper);
                    if(String.isNotEmpty(acBdIds)){
                        List<String> idsList = bdWrapper.Id.split(',');
                        List<String> idsList_AC = acBdIds.split(',');
                        Set<String> idSet = new Set<String>();
                        for(String Ids : idsList){
                            idSet.add(Ids);
                        }                  
                        for(String Ids_AC : idsList_AC){
                            idSet.add(Ids_AC);
                        }
                        String newIds = '';
                        for(String Id : idSet){
                            wrapper.bdIDS.add(Id);
                        }                        
                    }else{
                        wrapper.bdIDS.add(bdWrapper.Id);
                    }
                }else if(wrapper.costType == 'G_GC_AC_CN_T'){
                    for(String lineNumber : lineNumberMap.keySet()){
                        Decimal mediaCostTotal = 0;
                        Decimal agencyCommTotal = 0;
                        String mediaCostItemName = '';
                        String mediaCostName = '';                        
                        String bdIds = '';
                        String acBdIds = '';
                        Decimal tax = 0;
                        Decimal acTax = 0;
                        BillingDetailWrapper bdWrapper = new BillingDetailWrapper();                        
                        List<BillingDetail__c> newBdList = lineNumberMap.get(lineNumber);
                        for(BillingDetail__c obj : newBdList){
                            Decimal mediaCost = 0;
                            Decimal agencyComm = 0;
                            if(!obj.Credit_Note__c){
                                mediaCost = obj.BillingCost__c;
                                agencyComm = obj.AgencyCommissionForBilling__c;
                            }else{
                                if(obj.Credit_Note_Tax__c){
                                    mediaCost = obj.BillingCost__c;
                                    agencyComm = obj.AgencyCommissionForBilling__c;
                                }
                            }
                            String prdName     = String.isEmpty(obj.Billing__r.InvoiceProduct__c) ? obj.Billing__r.Campaign__r.Product__r.Name : obj.Billing__r.InvoiceProduct__c;
                            String itemName = '';                            
                            if(Test.isRunningTest()){
                                itemName    = obj.MediaPlanDetail__r.Client_Name__c + ' ' + obj.MediaPlanDetail__r.Product_Name__c + ' ' + obj.MediaPlanDetail__r.Media_Type__c;
                            }else{
                                itemName    = obj.Billing__r.BillingClient__r.Name.contains('엘브이엠') ? prdName:obj.MediaPlanDetail__r.Client_Name__c; //obj.MediaPlanDetail__r.Client_Name__c + ' ' + obj.MediaPlanDetail__r.Product_Name__c + ' ' + obj.MediaPlanDetail__r.Media_Type__c;
                            }
                            if(mediaCost != 0){
                                if(!obj.Credit_Note__c){
                                    bdIds += obj.Id + ',';
                                }else{
                                    if(obj.Credit_Note_Tax__c){
                                        bdIds += obj.Id + ',';
                                    }
                                }
                            }
                            if(agencyComm != 0){
                                if(!obj.Credit_Note__c){
                                    acBdIds += obj.Id + ',';
                                }else{
                                    if(obj.Credit_Note_Tax__c){
                                        acBdIds += obj.Id + ',';
                                    }
                                }                                
                            }
                            if(obj.Line_Number__c != null){
                                itemName = obj.Line_Number__c;
                            }                            
                            mediaCostTotal += mediaCost;
                            agencyCommTotal += agencyComm;
                            itemName += ' Total Cost for ';   
                            itemName += ' ';                            
                            itemName += convertDateTime != null ? convertDateTime.format('MMM. yy') : Datetime.now().format('MMM. yy');                            
                            if(mediaCost == null) mediaCost = 0;
                            if(agencyComm == null) agencyComm = 0;
    
                            if(obj.MediaPlan__r.MediaSubtype__c == 'Penalty' || obj.MediaPlan__r.MediaSubtype__c == 'Media Incentive'){
                                tax += 0;
                                acTax += 0;
                            }else{                            
                                tax += (mediaCost * (obj.Tax__c/100)).setScale(0, RoundingMode.HALF_UP);
                                acTax += (agencyComm * (obj.Tax__c/100)).setScale(0, RoundingMode.HALF_UP);
                            }
                            mediaCostItemName = itemName;
                            if(!obj.Credit_Note__c){
                                mediaCostName += (obj.Name + ',');
                            }else{
                                if(obj.Credit_Note_Tax__c){
                                    mediaCostName += (obj.Name + ',');
                                }
                            }
                        }
                        if(!String.isEmpty(mediaCostName) && mediaCostName.contains(',')){
                            mediaCostName = mediaCostName.substring(0, mediaCostName.length()-1);
                        }
                        
                        bdWrapper.Id = bdIds.removeEnd(',');
                        bdWrapper.ItemName = mediaCostItemName;
                        bdWrapper.Name = mediaCostName;
                        bdWrapper.Tax = tax + acTax;
                        bdWrapper.CommissionForBilling = mediaCostTotal + agencyCommTotal;
                        bdWrapper.InvoiceDescription = '';

                        if(bdList.size() > 1){
                            String billDesc4 = newBdList[0].PO_Number__c != null ? newBdList[0].PO_Number__c: '';
                            for(BillingDetail__c obj : newBdList){
                                if(obj.BillDescription4__c != null){
                                    billDesc4 += ', ' + obj.BillDescription4__c;
                                }                            
                            }
                            bdWrapper.InvoiceDescription = newBdList[0].PO_Number__c == null ? billDesc4.removeStart(', '):billDesc4;                        
                        }else if(bdList.size() == 1){
                            bdWrapper.InvoiceDescription    = (newBdList[0].PO_Number__c != null ? newBdList[0].PO_Number__c: '') + (newBdList[0].PO_Number__c != null ? ', ' :'') + (newBdList[0].BillDescription4__c != null ? newBdList[0].BillDescription4__c : '');
                            bdWrapper.InvoiceDescription    = bdWrapper.InvoiceDescription.removeEnd(', ');                        
                        }
                        wrapper.TotAmount   += bdWrapper.CommissionForBilling;                    
                        wrapper.TotTax      += bdWrapper.Tax.setScale(0, RoundingMode.HALF_UP);                                        
                        
                        if(bdWrapper.CommissionForBilling != 0) bdWrapperList.add(bdWrapper);
                        if(String.isNotEmpty(acBdIds)){
                            List<String> idsList = bdWrapper.Id.split(',');
                            List<String> idsList_AC = acBdIds.split(',');
                            Set<String> idSet = new Set<String>();
                            for(String Ids : idsList){
                                idSet.add(Ids);
                            }                  
                            for(String Ids_AC : idsList_AC){
                                idSet.add(Ids_AC);
                            }
                            String newIds = '';
                            for(String Id : idSet){
                                wrapper.bdIDS.add(Id);
                            }                        
                        }else{
                            wrapper.bdIDS.add(bdWrapper.Id);
                        }
                    }
                }else if(wrapper.costType == 'PNG'){
                    bdWrapperList = CreatePNGWrapper(bdList, convertDateTime);
                    List<String> idsList = new List<String>();
                    Decimal costTotal = 0;
                    String idsStr = '';
                    for(BillingDetailWrapper bdw : bdWrapperList){
                        wrapper.TotAmount   += bdw.CommissionForBilling;
                        wrapper.TotTax      += bdw.Tax.setScale(0, RoundingMode.HALF_UP);
                        idsStr += bdw.Id + ',';
                    }
                    idsStr = idsStr.removeEnd(',');
                    idsList = idsStr.split(',');

                    Set<String> idSet = new Set<String>();
                    for(String Ids : idsList){
                        idSet.add(Ids);
                    }
                    for(String Id : idSet){
                        wrapper.bdIDS.add(Id);
                    }
                    
                }
                
                
                if(wrapper.costType == 'GCT'){
                    
                    bdWrapperList = CreateGCTWrapper(bdList, convertDateTime);
                    List<String> idsList = new List<String>();
                    Decimal costTotal = 0;
                    String idsStr = '';
                    for(BillingDetailWrapper bdw : bdWrapperList){
                        wrapper.TotAmount   += bdw.CommissionForBilling;
                        wrapper.TotTax      += bdw.Tax.setScale(0, RoundingMode.HALF_UP);
                        idsStr += bdw.Id + ',';
                    }
                    idsStr = idsStr.removeEnd(',');
                    idsList = idsStr.split(',');

                    Set<String> idSet = new Set<String>();
                    for(String Ids : idsList){
                        idSet.add(Ids);
                    }
                    for(String Id : idSet){
                        wrapper.bdIDS.add(Id);
                    }
                }

                wrapper.TotCost			= wrapper.TotAmount + wrapper.TotTax;
                
                wrapper.BillingDetails	= bdWrapperList;

            }else{
                calloutResult.isSuccess 	= false;
                calloutResult.errMsg		= 'Billing Details are empty';
            }
        }catch(Exception e){
            System.debug('Exception : ' + e.getMessage());
            calloutResult.isSuccess 	= False;
            calloutResult.errMsg		= e.getMessage();
        }
        System.debug('wrapper : ' + JSON.serialize(wrapper));
        wrapper.calloutResult 			= calloutResult;
        return wrapper;
    }

    /*
     * @Description
     * 	- 세금계산서 취소
     *
     * @Parameter
     * 	- bdIDS			: 취소할 Billing Detail ID
     *  - costType		: 취소할 비용 Type
     *  - cancelReason 	: 취소 사유
     */
    @AuraEnabled
    public Static ResultWrapper cancelBilling(List<String> bdIDS, String costType, String cancelReason){
        ResultWrapper res = new ResultWrapper();
        List<InterfaceCommonLog.interfaceLog> interfaceLog = new List<InterfaceCommonLog.interfaceLog>();
        InterfaceCommonLog commonlog 					= new InterfaceCommonLog();
        try{
            if(bdIDS.size() > 0){
                // 현재 Org 정보에 따른 고정값 Get
                Organization currentOrg 		= [SELECT Id, Name, IsSandbox FROM Organization LIMIT 1];
                InterfaceVariable__mdt gmInfo 	= [SELECT Id, DeveloperName, isSandbox__c, SmartBillDomain__c, GroupMBusinessNumber__c, GroupMName__c, GroupMIndustry__c, GroupMIndustryDetail__c,
                                                   SmartBillAuthToken__c, GroupMAddress__c, GroupMCertNumber__c, GroupMCode__c
                                                   FROM InterfaceVariable__mdt
                                                   WHERE isSandbox__c =: currentOrg.IsSandbox LIMIT 1];

                List<BillingDetail__c> bdList	= [SELECT ID, Name, FM_Client__c, FM_Vendor__c, Tax__c, InvoiceDescription__c, BillingCost__c, MediaCommissionForBilling__c, AgencyCommissionForBilling__c,
                                                   ACBillingNumber__c, MCBillingNumber__c, GCBillingNumber__c, ACBillingType__c, MCBillingType__c, GCBillingType__c, ACConversationID__c, MCConversationID__c, GCConversationID__c,
                                                   ACCustomerType__c, MCCustomerType__c, GCCustomerType__c, MinusConversationID__c, ACMinusConversationID__c, MCMinusConversationID__c, GCMinusConversationID__c,
                                                   IsACBillingFinal__c, IsMCBillingFinal__c, IsGCBillingFinal__c, 
                                                   Cost_Type__c, Cost_Type_Final__c, AC_Cost_Type__c, AC_Cost_Type_Final__c, MC_Cost_Type__c, MC_Cost_Type_Final__c,
                                                   ACCustomerTypeFinal__c, MCCustomerTypeFinal__c, GCCustomerTypeFinal__c,
                                                   ACBillingNumberFinal__c, MCBillingNumberFinal__c, GCBillingNumberFinal__c,
                                                   ACConversationIDFinal__c, MCConversationIDFinal__c, GCConversationIDFinal__c
                                                   FROM BillingDetail__c
                                                   WHERE ID IN :bdIDS];
                String minusConversationId = '';
                String minusConversationIdSplit = '';
                if(CostType == 'AC_O_M' || costType == 'G_AC_O_M' || costType == 'AC_O_T' || costType == 'G_AC_O_T'){
                    if(bdList[0].ACMinusConversationID__c != null && bdList[0].ACMinusConversationID__c != '') minusConversationId = bdList[0].ACMinusConversationID__c;
                }else if(costType == 'MC_O_M' || costType == 'G_MC_O_T'){
                    if(bdList[0].MCMinusConversationID__c != null && bdList[0].MCMinusConversationID__c != '') minusConversationId = bdList[0].MCMinusConversationID__c;
                }else if(costType == 'GC_O_M' || costType == 'G_GC_O_M' || costType == 'GC_O_T' || costType == 'G_GC_O_T' || costType == 'GC' || costType == 'GCT'){
                    if(bdList[0].GCMinusConversationID__c != null && bdList[0].GCMinusConversationID__c != '') minusConversationId = bdList[0].GCMinusConversationID__c;
                }else{
                    if(bdList[0].ACMinusConversationID__c != null && bdList[0].ACMinusConversationID__c != '') minusConversationIdSplit = bdList[0].ACMinusConversationID__c + ', ';
                    if(bdList[0].GCMinusConversationID__c != null && bdList[0].GCMinusConversationID__c != '') minusConversationIdSplit = bdList[0].GCMinusConversationID__c + ', ';
                    minusConversationIdSplit = minusConversationIdSplit.removeEnd(', ');
                }
                IF_SmartBillWrapper.BillingCancelReqWrapper ifWrapper;
                String customerType = '';
                Boolean isEditBilling = false;
                System.debug('Cost Type : ' + costType);
                // 수정 된 계산서
                if(CostType == 'AC_O_M' || costType == 'G_AC_O_M' || costType == 'AC_O_T' || costType == 'G_AC_O_T'){
                    if(bdList[0].IsACBillingFinal__c){
                        isEditBilling = true;
                        customerType = bdList[0].ACCustomerTypeFinal__c;
                    }
                    else{
                        customerType = bdList[0].ACCustomerType__c;
                    }
                }
                else if(costType == 'MC_O_M' || costType == 'G_MC_O_T'){
                    if(bdList[0].IsMCBillingFinal__c){
                        isEditBilling = true;
                        customerType = bdList[0].MCCustomerTypeFinal__c;
                    }
                    else{
                        customerType = bdList[0].MCCustomerType__c;
                    }
                }
                else if(costType == 'GC_O_M' || costType == 'G_GC_O_M' || costType == 'GC_O_T' || costType == 'G_GC_O_T' || costType == 'GC' || costType == 'GCT'){
                    if(bdList[0].IsGCBillingFinal__c){
                        isEditBilling = true;
                        customerType = bdList[0].GCCustomerTypeFinal__c;
                    }
                    else{
                        customerType = bdList[0].GCCustomerType__c;
                    }
                }
                // 이주현 2024-02-25
                else{
                    if(bdList[0].IsGCBillingFinal__c){
                        isEditBilling = true;
                        customerType = bdList[0].GCCustomerTypeFinal__c;
                    }
                    else{
                        customerType = bdList[0].GCCustomerType__c;
                    }
                }

                // if(bdList[0].IsACBillingFinal__c || bdList[0].IsMCBillingFinal__c || bdList[0].IsGCBillingFinal__c){
                //     isEditBilling = true;
                //     customerType = costType == 'AC' ? bdList[0].ACCustomerTypeFinal__c : costType == 'MC' ? bdList[0].MCCustomerTypeFinal__c : bdList[0].GCCustomerTypeFinal__c;
                // }
                // // 수정이 안 된 계산서
                // else customerType = costType == 'AC' ? bdList[0].ACCustomerType__c : costType == 'MC' ? bdList[0].MCCustomerType__c : bdList[0].GCCustomerType__c;

                if(customerType == 'Vendor'){
                    Vendor__c vendor = new Vendor__c();
                    Vendor__c vendorTemp = [SELECT ID, Master_Vendor_Code__c FROM Vendor__c WHERE ID =: bdList[0].FM_Vendor__c];
                    if(String.isNotEmpty(vendorTemp.Master_Vendor_Code__c)){
                        String masterVendorCode = vendorTemp.Master_Vendor_Code__c;
                        vendor = [SELECT ID, Business_Registration_No__c, Name, CEO__c, Person_in_charge_Name__c, Person_in_charge_Tel__c, Person_in_charge_Email__c, Address__c, Business_type__c, Sectors__c
                                FROM Vendor__c WHERE Vendor_Code__c =: masterVendorCode];
                        System.debug('gmkr 사업자번호 :: ' + gmInfo.GroupMBusinessNumber__c);
                        System.debug('공급받는자 사업자번호 :: ' + Vendor.Business_Registration_No__c);
                    }else{
                        Vendor = [SELECT ID, Business_Registration_No__c, Name, CEO__c, Person_in_charge_Name__c, Person_in_charge_Tel__c, Person_in_charge_Email__c, Address__c
                                                           FROM Vendor__c WHERE ID =: bdList[0].FM_Vendor__c];
                        System.debug('gmkr 사업자번호 :: ' + gmInfo.GroupMBusinessNumber__c);
                        System.debug('공급받는자 사업자번호 :: ' + Vendor.Business_Registration_No__c);
                    }
                    ifWrapper = new IF_SmartBillWrapper.BillingCancelReqWrapper(gmInfo.GroupMBusinessNumber__c, Vendor.Business_Registration_No__c);
                }else{
                    Client__c client = new Client__c();
                    Client__c clientTemp = [SELECT ID, Client_Code__c, Master_Client_Code__c FROM Client__c WHERE ID =: bdList[0].FM_Client__c];
                    if(String.isNotEmpty(clientTemp.Master_Client_Code__c)){
                        String masterClientCode = clientTemp.Master_Client_Code__c;
                        client = [SELECT ID, Business_Registration_No__c, Name, CEO__c, PersoninchargeDepartmentTitle__c, Person_in_charge_Name__c, Tel__c, Email__c, Address__c
                                         FROM Client__c WHERE Client_Code__c =: masterClientCode];
                        System.debug('gmkr 사업자번호 :: ' + gmInfo.GroupMBusinessNumber__c);
                        System.debug('공급받는자 사업자번호 :: ' + client.Business_Registration_No__c);
                    }else{
                        client = [SELECT ID, Business_Registration_No__c, Name, CEO__c, PersoninchargeDepartmentTitle__c, Person_in_charge_Name__c, Tel__c, Email__c, Address__c
                                                           FROM Client__c WHERE ID =: bdList[0].FM_Client__c];
                        System.debug('gmkr 사업자번호 :: ' + gmInfo.GroupMBusinessNumber__c);
                        System.debug('공급받는자 사업자번호 :: ' + client.Business_Registration_No__c);
                    }
                    ifWrapper = new IF_SmartBillWrapper.BillingCancelReqWrapper(gmInfo.GroupMBusinessNumber__c, client.Business_Registration_No__c);
                }
                
                Boolean isMinusCancel = false;
                // 수정 된 계산서
                if(isEditBilling){
                    if(CostType == 'AC_O_M' || costType == 'G_AC_O_M' || costType == 'AC_O_T' || costType == 'G_AC_O_T'){
                        ifWrapper.ConversationId.add(bdList[0].ACConversationIDFinal__c);
                    }else if(costType == 'MC_O_M' || costType == 'G_MC_O_T'){
                        ifWrapper.ConversationId.add(bdList[0].MCConversationIDFinal__c);
                    }else{
                        ifWrapper.ConversationId.add(bdList[0].GCConversationIDFinal__c);
                    }
                    // ifWrapper.ConversationID.add(CostType == 'AC' ? bdList[0].ACConversationIDFinal__c : CostType == 'MC' ? bdList[0].MCConversationIDFinal__c : bdList[0].GCConversationIDFinal__c);
                    if(minusConversationId != null && minusConversationId != ''){
                        System.debug('minusConversationId ::: ' + 'Cost Type :: ' +costType + ' ' + minusConversationId );
                        isMinusCancel = true;
                        ifWrapper.ConversationId.add(minusConversationId);
                    }
                    if(minusConversationIdSplit != null && minusConversationIdSplit != ''){
                        isMinusCancel = true;
                        List<String> minusConList = minusConversationIdSplit.split(', ');
                        for(String con : minusConList){
                            ifWrapper.ConversationId.add(con);
                        }
                    }
                    System.debug('ifWrapper.ConversationId ::: ' + 'Cost Type :: ' +costType + ' ' + ifWrapper.ConversationId );
                }
                // 수정이 안 된 계산서
                else{
                    if(CostType == 'AC_O_M' || costType == 'G_AC_O_M' || costType == 'AC_O_T' || costType == 'G_AC_O_T'){
                        ifWrapper.ConversationId.add(bdList[0].ACConversationID__c);
                    }else if(costType == 'MC_O_M' || costType == 'G_MC_O_T'){
                        ifWrapper.ConversationId.add(bdList[0].MCConversationID__c);
                    }else{
                        ifWrapper.ConversationId.add(bdList[0].GCConversationID__c);
                    }
                    // ifWrapper.ConversationID.add(CostType == 'AC' ? bdList[0].ACConversationID__c : CostType == 'MC' ? bdList[0].MCConversationID__c : bdList[0].GCConversationID__c);
                }
                ifWrapper.StatusSignal							= 'CANCELALL';
                ifWrapper.AuthToken								= gmInfo.SmartBillAuthToken__c;
                ifWrapper.StatusReason							= cancelReason;
                IF_SmartBillWrapper.BillingResWrapper  ifRes 	= IF_SmartBill.cancelBilling(ifWrapper);
                System.debug(ifRes);
                interfaceLog.add(ifRes.logData);
                if(isMinusCancel){
                    ifWrapper.ConversationId.remove(0);
                    System.debug(ifWrapper.ConversationId);
                    IF_SmartBillWrapper.BillingResWrapper  ifResMinus 	= IF_SmartBill.cancelBilling(ifWrapper);
                    interfaceLog.add(ifResMinus.logData);
                }

                if(ifRes.ResultCode != '30000'){
                    res.isSuccess 	= false;
                    res.errMsg		= ifRes.ResultMessage;
                    System.debug(ifRes.ResultMessage);
                }else {
                    // bdList는 1개 지만 엮여있는 Detail의 모든 세금계산서 정보 삭제처리
                    String billingKey = '';

                    // 수정 된 계산서
                    if(isEditBilling){
                        if(CostType == 'AC_O_M' || costType == 'G_AC_O_M' || costType == 'AC_O_T' || costType == 'G_AC_O_T'){
                            billingKey = bdList[0].ACBillingNumberFinal__c;
                        }else if(costType == 'MC_O_M' || costType == 'G_MC_O_T'){
                            billingKey = bdList[0].MCBillingNumberFinal__c;
                        }else{
                            billingKey = bdList[0].GCBillingNumberFinal__c;
                        }
                        // billingKey = costType == 'AC' ? bdList[0].ACBillingNumberFinal__c : costType == 'MC' ? bdList[0].MCBillingNumberFinal__c : bdList[0].GCBillingNumberFinal__c;
                    }else{
                        if(CostType == 'AC_O_M' || costType == 'G_AC_O_M' || costType == 'AC_O_T' || costType == 'G_AC_O_T'){
                            billingKey = bdList[0].ACBillingNumber__c;
                        }else if(costType == 'MC_O_M' || costType == 'G_MC_O_T'){
                            billingKey = bdList[0].MCBillingNumber__c;
                        }else{
                            billingKey = bdList[0].GCBillingNumber__c;
                        }
                    }
                    // billingKey = costType == 'AC' ? bdList[0].ACBillingNumber__c : costType == 'MC' ? bdList[0].MCBillingNumber__c : bdList[0].GCBillingNumber__c;

                    String sQuery = 'SELECT ID, Name, DeadlineDate__c, AgencyCommissionForBilling__c, MediaCommissionForBilling__c, BillingCost__c, FM_Vendor__c, FM_Client__c, BillingType__c, ACBillingNumber__c, MCBillingNumber__c, GCBillingNumber__c FROM BillingDetail__c';
                    String wQuery = ' WHERE ';
                    if(isEditBilling){
                        if(CostType == 'AC_O_M' || costType == 'G_AC_O_M' || costType == 'AC_O_T' || costType == 'G_AC_O_T'){
                            wQuery += 'ACBillingNumberFinal__c =: billingKey';
                        }else if(costType == 'MC_O_M' || costType == 'G_MC_O_T'){
                            wQuery += 'MCBillingNumberFinal__c =: billingKey';
                        }else{
                            wQuery += 'GCBillingNumberFinal__c =: billingKey';
                        }
                    }else{
                        if(CostType == 'AC_O_M' || costType == 'G_AC_O_M' || costType == 'AC_O_T' || costType == 'G_AC_O_T'){
                            wQuery += 'ACBillingNumber__c =: billingKey';
                        }else if(costType == 'MC_O_M' || costType == 'G_MC_O_T'){
                            wQuery += 'MCBillingNumber__c =: billingKey';
                        }else{
                            wQuery += 'GCBillingNumber__c =: billingKey';
                        }
                    }
                    // wQuery += costType == 'AC' ? 'ACBillingNumberFinal__c =: billingKey' : costType == 'MC' ? 'MCBillingNumberFinal__c =: billingKey' : 'GCBillingNumberFinal__c =: billingKey';
                    // wQuery	+= costType == 'AC' ? 'ACBillingNumber__c =: billingKey' : costType == 'MC' ? 'MCBillingNumber__c =: billingKey' : 'GCBillingNumber__c =: billingKey';

                    System.debug('totQuery : ' + sQuery + wQuery);
                    List<sObject> sObjectList = Database.query(sQuery + wQuery);

					List<BillingDetail__c> updateList =  (List<BillingDetail__c>) sObjectList;

                    for(BillingDetail__c obj : updateList){
                        if(isEditBilling){
                            if(costType == 'AC_O_M' || costType == 'G_AC_O_M' || costType == 'AC_O_T' || costType == 'G_AC_O_T' ||
                                costType == 'GC_AC_T' || costType == 'G_GC_AC_T' || 
                                costType == 'GC_M_AC_M' || costType == 'GC_T_AC_T' || costType == 'GC_M_AC_T' || costType == 'GC_AC_CN_T' || 
                                costType == 'G_GC_M_AC_M' || costType == 'G_GC_T_AC_T' || costType == 'G_GC_M_AC_T' || costType == 'G_GC_AC_CN_T' ||
                                costType == 'PNG'){
                                obj.ACCustomerTypeFinal__c      = '';
                                obj.ACBillingNumberFinal__c     = '';
                                obj.ACBillingTypeFinal__c       = '';
                                obj.ACConversationIDFinal__c    = '';
                                obj.Cost_Type_Final__c = '';
                                obj.AC_Cost_Type_Final__c = '';
                            }else if(costType == 'MC_O_M' || costType == 'G_MC_O_M'){
                                obj.MCCustomerTypeFinal__c      = '';
                                obj.MCBillingNumberFinal__c     = '';
                                obj.MCBillingTypeFinal__c       = '';
                                obj.MCConversationIDFinal__c    = '';
                                obj.MC_Cost_Type_Final__c = '';
                            }
                            if(costType == 'GC_O_M' || costType == 'GC_O_T' || costType == 'G_GC_O_M' || costType == 'G_GC_O_T' ||
                                costType == 'GC_AC_T' || costType == 'G_GC_AC_T' || 
                                costType == 'GC_M_AC_M' || costType == 'GC_T_AC_T' || costType == 'GC_M_AC_T' || costType == 'GC_AC_CN_T' || 
                                costType == 'G_GC_M_AC_M' || costType == 'G_GC_T_AC_T' || costType == 'G_GC_M_AC_T' || costType == 'G_GC_AC_CN_T' || 
                                costType == 'PNG' || costType == 'GCT' || costType == 'GC'){
                                obj.GCCustomerTypeFinal__c      = '';
                                obj.GCBillingNumberFinal__c     = '';
                                obj.GCBillingTypeFinal__c       = '';
                                obj.GCConversationIDFinal__c    = '';
                                obj.Cost_Type_Final__c = '';
                            }
                        }
                        else{
                            if(costType == 'AC_O_M' || costType == 'G_AC_O_M' || costType == 'AC_O_T' || costType == 'G_AC_O_T' ||
                                costType == 'GC_AC_T' || costType == 'G_GC_AC_T' || 
                                costType == 'GC_M_AC_M' || costType == 'GC_T_AC_T' || costType == 'GC_M_AC_T' || costType == 'GC_AC_CN_T' || 
                                costType == 'G_GC_M_AC_M' || costType == 'G_GC_T_AC_T' || costType == 'G_GC_M_AC_T' || costType == 'G_GC_AC_CN_T' ||
                                costType == 'PNG'){
                                obj.ACMinusConversationID__c = '';
                                obj.ACCustomerType__c	    =   '';
                                obj.ACBillingNumber__c		=	'';
                                obj.ACBillingType__c		= 	'';
                                obj.ACConversationID__c  	=  	'';
                                obj.ACRequestDate__c        =   '';
                                obj.AC_Cost_Type__c = '';
                            }else if(costType == 'MC_O_M' || costType == 'G_MC_O_M'){
                                obj.MCMinusConversationID__c = '';
                                obj.MCCustomerType__c	    =   '';
                                obj.MCBillingNumber__c		=	'';
                                obj.MCBillingType__c		= 	'';
                                obj.MCConversationID__c  	=  	'';
                                obj.MCRequestDate__c        =   '';
                                obj.MC_Cost_Type__c = '';
                            }
                            if(costType == 'GC_O_M' || costType == 'GC_O_T' || costType == 'G_GC_O_M' || costType == 'G_GC_O_T' ||
                                costType == 'GC_AC_T' || costType == 'G_GC_AC_T' || 
                                costType == 'GC_M_AC_M' || costType == 'GC_T_AC_T' || costType == 'GC_M_AC_T' || costType == 'GC_AC_CN_T' || 
                                costType == 'G_GC_M_AC_M' || costType == 'G_GC_T_AC_T' || costType == 'G_GC_M_AC_T' || costType == 'G_GC_AC_CN_T' || 
                                costType == 'PNG' || costType == 'GCT' || costType == 'GC'){
                                obj.GCMinusConversationID__c = '';
                                obj.GCCustomerType__c	    =   '';
                                obj.GCBillingNumber__c		=	'';
                                obj.GCBillingType__c		= 	'';
                                obj.GCConversationID__c  	=  	'';
                                obj.GCRequestDate__c        =   '';
                                obj.Cost_Type__c = '';
                            }
                        }
                    }
                    update updateList;
                }
            }
        }catch(Exception e){
            System.debug('Exception : ' + e.getMessage());
            res.isSuccess 	= false;
            res.errMsg		= e.getMessage();
        }
        commonlog.insertLog(interfaceLog);
        return res;
    }

    /*
     * @Description
     * 	- Billing IF를 위한 사전 매핑작업
     *
     * @Parameter
     * 	- BillingSendWrapper	: 발행 할 세금계산서 정보 Wrapper
     */
    @AuraEnabled
    public Static ResultWrapper sendBilling(BillingSendWrapper wrapper, Boolean isMinus){
        System.debug('wrapper : ' + Json.serialize(wrapper));
        ResultWrapper res = new ResultWrapper();
        IF_SmartBillWrapper.BillingXmlWrapper reqWrapper 						= new IF_SmartBillWrapper.BillingXmlWrapper();
        IF_SmartBillWrapper.BillingReqWrapper ifWrapper;

        Try{

            if(wrapper.bdIDS.size() > 0){
                // 현재 Org 정보에 따른 고정값 Get
                Organization currentOrg 		= [SELECT Id, Name, IsSandbox FROM Organization LIMIT 1];
                System.debug('currentOrg line 1141 ::: ' + currentOrg);
                InterfaceVariable__mdt gmInfo 	= [SELECT Id, DeveloperName, isSandbox__c, SmartBillDomain__c, GroupMBusinessNumber__c, GroupMName__c, GroupMIndustry__c, GroupMIndustryDetail__c,
                                                   SmartBillAuthToken__c, GroupMAddress__c, GroupMCertNumber__c, GroupMCode__c, GroupMManager__c, GroupM_Place_Code__c
                                                   FROM InterfaceVariable__mdt
                                                   WHERE isSandbox__c =: currentOrg.IsSandbox LIMIT 1];
                System.debug('gmInfo line 1146 ::: ' + gmInfo);
                List<BillingDetail__c> bdList	= [SELECT ID, Name, FM_Client__c, FM_Vendor__c, Tax__c, InvoiceDescription__c, BillingCost__c, MediaCommissionForBilling__c, AgencyCommissionForBilling__c,
                                                    ACBillingNumber__c, MCBillingNumber__c, GCBillingNumber__c, PO_Number__c, Billing__r.Name, Billing__r.PO_Number__c, MediaPlanDetail__r.Client_Name__c, MediaPlanDetail__r.Product_Name__c, MediaPlanDetail__r.Media_Type__c,
                                                    IsACBillingFinal__c, IsMCBillingFinal__c, IsGCBillingFinal__c, ACMinusConversationID__c, MCMinusConversationID__c, GCMinusConversationID__c,
                                                    ACBillingNumberFinal__c, MCBillingNumberFinal__c, GCBillingNumberFinal__c, Billing__r.Campaign__r.RecordType.Name, Agency_commission_narration__c, Media_cost_narration__c,
                                                    ACBillingType__c, MCBillingType__c, GCBillingType__c, ACConversationID__c, MCConversationID__c, GCConversationID__c, 
                                                    Cost_Type__c, Cost_Type_Final__c, AC_Cost_Type__c, AC_Cost_Type_Final__c, MC_Cost_Type__c, MC_Cost_Type_Final__c,
                                                    ACCustomerType__c, MCCustomerType__c, GCCustomerType__c, MinusConversationID__c, DeadlineDate__c, ACCustomerTypeFinal__c, MCCustomerTypeFinal__c, GCCustomerTypeFinal__c, ACBillingTypeFinal__c,
                                                    MCBillingTypeFinal__c, GCBillingTypeFinal__c, ACConversationIDFinal__c, MCConversationIDFinal__c, GCConversationIDFinal__c
                                                   FROM BillingDetail__c
                                                   WHERE ID IN :wrapper.bdIDS];
                System.debug('bdList line 1156 ::: ' + bdList);
                System.debug('wrapper.bdIDS : ' + wrapper.bdIDS);
                System.debug('isMinus : ' + isMinus);
                // 세금계산서 발급한적이 있는지 확인
                SET<String> dupleSET	= new SET<String>();
                for(BillingDetail__c obj : bdList){
                    if(isMinus) break;
                    if((wrapper.costType == 'AC_O_M' || wrapper.CostType == 'AC_O_T' || wrapper.costType == 'G_AC_O_M' || wrapper.costType == 'G_AC_O_T' ||
                        wrapper.CostType == 'GC_AC_T' || wrapper.CostType == 'G_GC_AC_T' || 
                        wrapper.costType == 'GC_M_AC_M' || wrapper.costType == 'GC_T_AC_T' || wrapper.costType == 'GC_M_AC_T' || wrapper.costType == 'GC_AC_CN_T' || 
                        wrapper.costType == 'G_GC_M_AC_M' || wrapper.costType == 'G_GC_T_AC_T' || wrapper.costType == 'G_GC_M_AC_T' || wrapper.costType == 'G_GC_AC_CN_T' || wrapper.costType == 'PNG')
                        && String.isNotEmpty(obj.ACBillingNumber__c)) {
                        dupleSET.add(obj.Name);
                    }
                    else if((wrapper.costType == 'MC_O_M' || wrapper.costType == 'G_MC_O_M') && String.isNotEmpty(obj.MCBillingNumber__c)) {
                        dupleSET.add(obj.Name);
                    }
                    else if((wrapper.costType == 'GC_O_M' || wrapper.CostType == 'GC_O_T' || wrapper.costType == 'G_GC_O_M' || wrapper.costType == 'G_GC_O_T' ||
                            wrapper.CostType == 'GC_AC_T' || wrapper.CostType == 'G_GC_AC_T' || wrapper.costType == 'GCT' || 
                            wrapper.costType == 'GC_M_AC_M' || wrapper.costType == 'GC_T_AC_T' || wrapper.costType == 'GC_M_AC_T' || wrapper.costType == 'GC_AC_CN_T' || 
                            wrapper.costType == 'G_GC_M_AC_M' || wrapper.costType == 'G_GC_T_AC_T' || wrapper.costType == 'G_GC_M_AC_T' || wrapper.costType == 'G_GC_AC_CN_T' || wrapper.costType == 'PNG')
                            && String.isNotEmpty(obj.GCBillingNumber__c)) {
                        dupleSET.add(obj.Name);
                    }
                }
                System.debug('dupleSET : ' + dupleSET);

                if(dupleSET.size() > 0 && String.isEmpty(wrapper.AmendCode)){
                    res.errMsg 		= '수정 세금계산서 발급 시 수정사유를 입력하셔야 합니다.';
                    res.isSuccess 	= false;
                    return res;
                }else if (dupleSET.size() > 0){
                    Map<String, Object> detailInfoMap = getDetailInfo(wrapper.costType, bdList, wrapper.billingType);
                    bdList              = (List<BillingDetail__c>) detailInfoMap.get('bdList');
                }
                System.debug('bdList ::: ' + bdList);
                if(wrapper.TotAmount == 0){
                    res.errMsg 		= '공급가액 0원인 세금계산서가 발행될 수 없습니다.';
                    res.isSuccess 	= false;
                    return res;
                }

                // 요청일자 Formmat
                Date IssuDate		   = Date.newInstance(Integer.valueOf(wrapper.RequestDate.split('-')[0]), Integer.valueOf(wrapper.RequestDate.split('-')[1]), Integer.valueOf(wrapper.RequestDate.split('-')[2])); //Date.valueOf(dateToString(wrapper.RequestDate));
                DateTime IssueDateTime = DateTime.newInstance(IssuDate, Time.newInstance(0,0,0,0));

                Date minusIssuDate		   = Date.newInstance(Integer.valueOf(wrapper.MinusRequestDate.split('-')[0]), Integer.valueOf(wrapper.MinusRequestDate.split('-')[1]), Integer.valueOf(wrapper.MinusRequestDate.split('-')[2])); //Date.valueOf(dateToString(wrapper.RequestDate));
                DateTime minusIssueDateTime = DateTime.newInstance(minusIssuDate, Time.newInstance(0,0,0,0));

                if(wrapper.OriginalIssueID != null && wrapper.OriginalIssueID != '') reqWrapper.TaxInvoiceDocument_OriginalIssueID = wrapper.OriginalIssueID.split(',')[0];
                else reqWrapper.TaxInvoiceDocument_OriginalIssueID = wrapper.OriginalIssueID;

                Datetime requestDatetime = isMinus ? minusIssueDateTime :IssueDateTime;
                // 양자 세금계산서
                if(wrapper.billingType == 'Bilateral'){

                    // Vendor Type으로 세금계산서 발행시 Validation Check
                    if(wrapper.customerType == 'Vendor'){
                        System.debug('Vendor Type');
                        ifWrapper = new IF_SmartBillWrapper.BillingReqWrapper(gmInfo.GroupMBusinessNumber__c, wrapper.Vendor.BusinessNumber.replaceAll('-',''), requestDatetime);
                        System.debug('Vendor ::: ' + wrapper.Vendor);
                        // 공급받는자 정보 Vendor
                        reqWrapper.InvoiceeParty_ID												= wrapper.Vendor.BusinessNumber.replaceAll('-','');
                        reqWrapper.InvoiceeParty_NameText										= String.isEmpty(wrapper.Vendor.Name) ? '' : formatedCDATA(wrapper.Vendor.Name);
                        reqWrapper.InvoiceeParty_SpecifiedOrganization_BusinessTypeCode			= '01';
                        if(String.isNotEmpty(wrapper.Vendor.PlaceNumber)){
                            reqWrapper.InvoiceeParty_SpecifiedOrganization_TaxRegistrationID    = wrapper.Vendor.PlaceNumber;                            
                        }
                        reqWrapper.InvoiceeParty_SpecifiedPerson_NameText						= String.isEmpty(wrapper.Vendor.CEO) ? '' : formatedCDATA(wrapper.Vendor.CEO);
                        reqWrapper.InvoiceeParty_TypeCode						                = String.isEmpty(wrapper.Vendor.Department) ? '' : formatedCDATA(wrapper.Vendor.Department);
                        reqWrapper.InvoiceeParty_ClassificationCode						        = String.isEmpty(wrapper.Vendor.Industry) ? '' : formatedCDATA(wrapper.Vendor.Industry);
                        // reqWrapper.InvoiceeParty_PrimaryDefinedContact_DepartmentNameText		= String.isEmpty(wrapper.Vendor.Department) 	? '' : formatedCDATA(wrapper.Vendor.Department);
                        reqWrapper.InvoiceeParty_PrimaryDefinedContact_PersonNameText			= String.isEmpty(wrapper.Manager) 		? '' : formatedCDATA(wrapper.Manager);
                        // reqWrapper.InvoiceeParty_PrimaryDefinedContact_TelephoneCommunication	= String.isEmpty(wrapper.Vendor.TEL) 			? '' : formatedCDATA(wrapper.Vendor.TEL);
                        reqWrapper.InvoiceeParty_PrimaryDefinedContact_URICommunication			= String.isEmpty(wrapper.Email) 			? '' : formatedCDATA(wrapper.Email);
                        // reqWrapper.InvoiceeParty_SecondaryDefinedContact_DepartmentNameText		= String.isEmpty(wrapper.Vendor.Department) 	? '' : formatedCDATA(wrapper.Vendor.Department);
                        reqWrapper.InvoiceeParty_SecondaryDefinedContact_PersonNameText			= String.isEmpty(wrapper.Manager2) 		? '' : formatedCDATA(wrapper.Manager2);
                        // reqWrapper.InvoiceeParty_SecondaryDefinedContact_TelephoneCommunication	= String.isEmpty(wrapper.Vendor.TEL) 			? '' : formatedCDATA(wrapper.Vendor.TEL);
                        reqWrapper.InvoiceeParty_SecondaryDefinedContact_URICommunication		= String.isEmpty(wrapper.Email2) 			? '' : formatedCDATA(wrapper.Email2);
                        reqWrapper.InvoiceeParty_SpecifiedAddress_LineOneText					= String.isEmpty(wrapper.Vendor.Address) 		? '' : formatedCDATA(wrapper.Vendor.Address);
                        System.debug('reqWrapper line 1226 ::: ' + reqWrapper);
                    }else{
                        System.debug('Client Type');
                        ifWrapper = new IF_SmartBillWrapper.BillingReqWrapper(gmInfo.GroupMBusinessNumber__c, wrapper.Client.BusinessNumber.replaceAll('-',''), requestDatetime);

                        // 공급받는자 정보 Client
                        reqWrapper.InvoiceeParty_ID												= wrapper.Client.BusinessNumber.replaceAll('-','');
                        reqWrapper.InvoiceeParty_NameText										= String.isEmpty(wrapper.Client.Name) ? '' : formatedCDATA(wrapper.Client.Name);
                        reqWrapper.InvoiceeParty_SpecifiedOrganization_BusinessTypeCode			= '01';
                        if(String.isNotEmpty(wrapper.Client.PlaceNumber)){
                            reqWrapper.InvoiceeParty_SpecifiedOrganization_TaxRegistrationID    = wrapper.Client.PlaceNumber;
                        }
                        reqWrapper.InvoiceeParty_SpecifiedPerson_NameText						= String.isEmpty(wrapper.Client.CEO) ? '' :formatedCDATA(wrapper.Client.CEO);
                        reqWrapper.InvoiceeParty_TypeCode						                = String.isEmpty(wrapper.Client.Department) ? '' : formatedCDATA(wrapper.Client.Department);
                        reqWrapper.InvoiceeParty_ClassificationCode						        = String.isEmpty(wrapper.Client.Industry) ? '' : formatedCDATA(wrapper.Client.Industry);
                        // reqWrapper.InvoiceeParty_PrimaryDefinedContact_DepartmentNameText		= String.isEmpty(wrapper.Client.Department) 	? '' : formatedCDATA(wrapper.Client.Department);
                        reqWrapper.InvoiceeParty_PrimaryDefinedContact_PersonNameText			= String.isEmpty(wrapper.Manager) 		? '' : formatedCDATA(wrapper.Manager);
                        // reqWrapper.InvoiceeParty_PrimaryDefinedContact_TelephoneCommunication	= String.isEmpty(wrapper.Client.TEL) 			? '' : formatedCDATA(wrapper.Client.TEL);
                        reqWrapper.InvoiceeParty_PrimaryDefinedContact_URICommunication			= String.isEmpty(wrapper.Email) 			? '' : formatedCDATA(wrapper.Email);
                        // reqWrapper.InvoiceeParty_SecondaryDefinedContact_DepartmentNameText		= String.isEmpty(wrapper.Client.Department) 	? '' : formatedCDATA(wrapper.Client.Department);
                        reqWrapper.InvoiceeParty_SecondaryDefinedContact_PersonNameText			= String.isEmpty(wrapper.Manager2) 		? '' : formatedCDATA(wrapper.Manager2);
                        // reqWrapper.InvoiceeParty_SecondaryDefinedContact_TelephoneCommunication	= String.isEmpty(wrapper.Client.TEL) 			? '' : formatedCDATA(wrapper.Client.TEL);
                        reqWrapper.InvoiceeParty_SecondaryDefinedContact_URICommunication		= String.isEmpty(wrapper.Email2) 			? '' : formatedCDATA(wrapper.Email2);
                        reqWrapper.InvoiceeParty_SpecifiedAddress_LineOneText					= String.isEmpty(wrapper.Client.Address) 		? '' : formatedCDATA(wrapper.Client.Address);

                    }

                    // Interface Request Body Mapping
                    reqWrapper.ExchangedDocument_IssueDateTime		 						= Datetime.now().format('yyyyMMddHHmmss');
                    reqWrapper.TaxInvoiceDocument_TypeCode									= String.isEmpty(wrapper.AmendCode) ? '0101' : '0201'; // 일반 세금계산서
                    reqWrapper.TaxInvoiceDocument_IssueID									= requestDatetime.format('yyyyMMdd') + gmInfo.GroupMCertNumber__c + gmInfo.GroupMCode__c + '0' + ifWrapper.SequanceNum_STR;

                    if(String.isNotEmpty(wrapper.AmendCode)) reqWrapper.TaxInvoiceDocument_AmendmentStatusCode	= '<AmendmentStatusCode>' + wrapper.AmendCode + '</AmendmentStatusCode>';
                    if(String.isNotEmpty(wrapper.Description1)) reqWrapper.TaxInvoiceDocument_DescriptionText 	+= '<DescriptionText>' + formatedCDATA(wrapper.Description1) + '</DescriptionText>';
                    if(String.isNotEmpty(wrapper.Description2)) reqWrapper.TaxInvoiceDocument_DescriptionText 	+= '<DescriptionText>' + formatedCDATA(wrapper.Description2) + '</DescriptionText>';
                    if(String.isNotEmpty(wrapper.Description3)) reqWrapper.TaxInvoiceDocument_DescriptionText 	+= '<DescriptionText>' + formatedCDATA(wrapper.Description3) + '</DescriptionText>';

                    reqWrapper.TaxInvoiceDocument_IssueDateTime								= requestDatetime.format('yyyyMMdd');
                    reqWrapper.TaxInvoiceDocument_PurposeCode								= wrapper.ReceiptOption;

                    // 공급자 정보 GroupM
                    reqWrapper.InvoicerParty_ID												= gmInfo.GroupMBusinessNumber__c;
                    reqWrapper.InvoicerParty_TypeCode										= gmInfo.GroupMIndustry__c;
                    reqWrapper.InvoicerParty_NameText										= gmInfo.GroupMName__c;
                    reqWrapper.InvoicerParty_ClassificationCode								= gmInfo.GroupMIndustryDetail__c;
                    if(String.isNotEmpty(gmInfo.GroupM_Place_Code__c)){
                        reqWrapper.BrokerParty_SpecifiedOrganization_TaxRegistrationID    = gmInfo.GroupM_Place_Code__c;
                    }
                    reqWrapper.InvoicerParty_SpecifiedPerson_NameText						= gmInfo.GroupMManager__c;
                    reqWrapper.InvoicerParty_DefinedContact_PersonNameText					= gmInfo.GroupMManager__c;
                    reqWrapper.InvoicerParty_DefinedContact_TelephoneCommunication			= '';
                    reqWrapper.InvoicerParty_DefinedContact_URICommunication				= '';
                    reqWrapper.InvoicerParty_SpecifiedAddress_LineOneText					= formatedCDATA(gmInfo.GroupMAddress__c);

                    System.debug('reqWrapper ::: ' + reqWrapper);
                // 위수탁 세금계산서 발행
                }else if(wrapper.billingType == 'Consignment'){

                    System.debug('wrapper.Client.BusinessNumber : ' + wrapper);

                    // Interface Request Body Mapping
                    ifWrapper 																= new IF_SmartBillWrapper.BillingReqWrapper(gmInfo.GroupMBusinessNumber__c,wrapper.Client.BusinessNumber.replaceAll('-',''), requestDatetime);
                    reqWrapper.ExchangedDocument_IssueDateTime		 						= Datetime.now().format('yyyyMMddHHmmss');
                    reqWrapper.TaxInvoiceDocument_TypeCode									= String.isEmpty(wrapper.AmendCode) ? '0103' : '0203'; // 일반 위수탁
                    reqWrapper.TaxInvoiceDocument_IssueID									= requestDatetime.format('yyyyMMdd') + gmInfo.GroupMCertNumber__c + gmInfo.GroupMCode__c + '0' + ifWrapper.SequanceNum_STR;

                    reqWrapper.TaxInvoiceDocument_IssueDateTime								= requestDatetime.format('yyyyMMdd');
                    reqWrapper.TaxInvoiceDocument_PurposeCode								= wrapper.ReceiptOption;

                    if(String.isNotEmpty(wrapper.AmendCode))reqWrapper.TaxInvoiceDocument_AmendmentStatusCode	= '<AmendmentStatusCode>' + wrapper.AmendCode + '</AmendmentStatusCode>';
                    if(String.isNotEmpty(wrapper.Description1)) reqWrapper.TaxInvoiceDocument_DescriptionText 	+= '<DescriptionText>' + formatedCDATA(wrapper.Description1) + '</DescriptionText>';
                    if(String.isNotEmpty(wrapper.Description2)) reqWrapper.TaxInvoiceDocument_DescriptionText 	+= '<DescriptionText>' + formatedCDATA(wrapper.Description2) + '</DescriptionText>';
                    if(String.isNotEmpty(wrapper.Description3)) reqWrapper.TaxInvoiceDocument_DescriptionText 	+= '<DescriptionText>' + formatedCDATA(wrapper.Description3) + '</DescriptionText>';

                    // 공급자 정보 Vendor
                    reqWrapper.InvoicerParty_ID												= wrapper.Vendor.BusinessNumber.replaceAll('-','');
                    reqWrapper.InvoicerParty_NameText										= String.isEmpty(wrapper.Vendor.Name) ? '' : formatedCDATA(wrapper.Vendor.Name);
                    reqWrapper.InvoicerParty_TypeCode						                = String.isEmpty(wrapper.Vendor.Department) ? '' : formatedCDATA(wrapper.Vendor.Department);
                    reqWrapper.InvoicerParty_ClassificationCode						        = String.isEmpty(wrapper.Vendor.Industry) ? '' : formatedCDATA(wrapper.Vendor.Industry);
                    if(String.isNotEmpty(wrapper.Vendor.PlaceNumber)){
                            reqWrapper.InvoiceeParty_SpecifiedOrganization_TaxRegistrationID    = wrapper.Vendor.PlaceNumber;
                        }
                    // reqWrapper.InvoicerParty_DefinedContact_DepartmentNameText				= String.isEmpty(wrapper.Vendor.Department) 			? '' : formatedCDATA(wrapper.Vendor.Department);
                    reqWrapper.InvoicerParty_SpecifiedPerson_NameText						= String.isEmpty(wrapper.Vendor.CEO) ? '' : formatedCDATA(wrapper.Vendor.CEO);
                    reqWrapper.InvoicerParty_DefinedContact_PersonNameText					= String.isEmpty(wrapper.Vendor.Manager) 				? '' : formatedCDATA(wrapper.Vendor.Manager);
                    reqWrapper.InvoicerParty_DefinedContact_TelephoneCommunication			= String.isEmpty(wrapper.Vendor.TEL) 					? '' : formatedCDATA(wrapper.Vendor.TEL);
                    reqWrapper.InvoicerParty_DefinedContact_URICommunication				= String.isEmpty(wrapper.Vendor.Email) 					? '' : formatedCDATA(wrapper.Vendor.Email);
                    reqWrapper.InvoicerParty_SpecifiedAddress_LineOneText					= String.isEmpty(wrapper.Vendor.Address) 				? '' : formatedCDATA(wrapper.Vendor.Address);

                    // 공급받는자 정보 Client
                    reqWrapper.InvoiceeParty_ID												= wrapper.Client.BusinessNumber.replaceAll('-','');
					reqWrapper.InvoiceeParty_NameText										= String.isEmpty(wrapper.Client.Name) ? '' : formatedCDATA(wrapper.Client.Name);
                    reqWrapper.InvoiceeParty_TypeCode						                = String.isEmpty(wrapper.Client.Department) ? '' : formatedCDATA(wrapper.Client.Department);
                    reqWrapper.InvoiceeParty_ClassificationCode						        = String.isEmpty(wrapper.Client.Industry) ? '' : formatedCDATA(wrapper.Client.Industry);
                    reqWrapper.InvoiceeParty_SpecifiedOrganization_BusinessTypeCode			= '01';
                    if(String.isNotEmpty(wrapper.Client.PlaceNumber)){
                            reqWrapper.InvoiceeParty_SpecifiedOrganization_TaxRegistrationID    = wrapper.Client.PlaceNumber;
                        }
					reqWrapper.InvoiceeParty_SpecifiedPerson_NameText						= String.isEmpty(wrapper.Client.CEO) ? '' : formatedCDATA(wrapper.Client.CEO);
					// reqWrapper.InvoiceeParty_PrimaryDefinedContact_DepartmentNameText		= String.isEmpty(wrapper.Client.Department) 			? '' : formatedCDATA(wrapper.Client.Department);
					reqWrapper.InvoiceeParty_PrimaryDefinedContact_PersonNameText			= String.isEmpty(wrapper.Manager) 				? '' : formatedCDATA(wrapper.Manager);
                    reqWrapper.InvoiceeParty_PrimaryDefinedContact_TelephoneCommunication	= String.isEmpty(wrapper.Client.TEL) 					? '' : formatedCDATA(wrapper.Client.TEL);
                    reqWrapper.InvoiceeParty_PrimaryDefinedContact_URICommunication			= String.isEmpty(wrapper.Email) 					? '' : formatedCDATA(wrapper.Email);
                    reqWrapper.InvoiceeParty_SpecifiedAddress_LineOneText					= String.isEmpty(wrapper.Client.Address) 				? '' : formatedCDATA(wrapper.Client.Address);
                    reqWrapper.InvoiceeParty_SecondaryDefinedContact_PersonNameText			= String.isEmpty(wrapper.Manager2) 		? '' : formatedCDATA(wrapper.Manager2);
                    reqWrapper.InvoiceeParty_SecondaryDefinedContact_URICommunication		= String.isEmpty(wrapper.Email2) 			? '' : formatedCDATA(wrapper.Email2);


					// 수탁사업자 정보
					reqWrapper.BrokerParty_ID												= gmInfo.GroupMBusinessNumber__c;
                    reqWrapper.BrokerParty_TypeCode											= gmInfo.GroupMIndustry__c;
                    reqWrapper.BrokerParty_NameText											= gmInfo.GroupMName__c;
                    reqWrapper.BrokerParty_ClassificationCode								= gmInfo.GroupMIndustryDetail__c;
                    if(String.isNotEmpty(gmInfo.GroupM_Place_Code__c)){
                        reqWrapper.BrokerParty_SpecifiedOrganization_TaxRegistrationID    = gmInfo.GroupM_Place_Code__c;
                    }
                    reqWrapper.BrokerParty_SpecifiedPerson_NameText							= gmInfo.GroupMManager__c;
                    reqWrapper.BrokerParty_DefinedContact_DepartmentNameText				= '';
                    reqWrapper.BrokerParty_DefinedContact_PersonNameText					= gmInfo.GroupMManager__c;
                    reqWrapper.BrokerParty_DefinedContact_TelephoneCommunication			= '';
                    reqWrapper.BrokerParty_DefinedContact_URICommunication					= '';
                    reqWrapper.BrokerParty_SpecifiedAddress_LineOneText						= formatedCDATA(gmInfo.GroupMAddress__c);

                }

                // 상품정보
                Integer cnt = 1;
                for(BillingDetailWrapper obj : wrapper.BillingDetails){
                    reqWrapper.TaxInvoiceTradeLineItem += '<TaxInvoiceTradeLineItem>';
                    reqWrapper.TaxInvoiceTradeLineItem += '<SequenceNumeric>' + cnt + '</SequenceNumeric>';
                    reqWrapper.TaxInvoiceTradeLineItem += String.isNotEmpty(obj.InvoiceDescription) ? '	<DescriptionText>' + formatedCDATA(obj.InvoiceDescription) + '</DescriptionText>' : '';
                    reqWrapper.TaxInvoiceTradeLineItem += '<InvoiceAmount>';
                    reqWrapper.TaxInvoiceTradeLineItem += obj.CommissionForBilling;
                    reqWrapper.TaxInvoiceTradeLineItem += '</InvoiceAmount>';
                    // System.debug('wrapper ::: ' + wrapper.Client.Name);
                    if(wrapper.Client != null && wrapper.Client.Name.contains('지멘스(주)')){
                        reqWrapper.TaxInvoiceTradeLineItem += '<ChargeableUnitQuantity>1</ChargeableUnitQuantity>';
                    }
                    reqWrapper.TaxInvoiceTradeLineItem += '<InformationText>' + formatedCDATA(obj.Name) +'</InformationText>';
                    reqWrapper.TaxInvoiceTradeLineItem += '<NameText>' + formatedCDATA(obj.ItemName) + '</NameText>';
                    reqWrapper.TaxInvoiceTradeLineItem += '<PurchaseExpiryDateTime>' + requestDatetime.format('yyyyMMdd') +'</PurchaseExpiryDateTime>';
                    // if(isMinus) reqWrapper.TaxInvoiceTradeLineItem += '<PurchaseExpiryDateTime>' + minusIssueDateTime.format('yyyyMMdd') +'</PurchaseExpiryDateTime>';
                    // else reqWrapper.TaxInvoiceTradeLineItem += '<PurchaseExpiryDateTime>' + IssueDateTime.format('yyyyMMdd') +'</PurchaseExpiryDateTime>';
                    reqWrapper.TaxInvoiceTradeLineItem += '<TotalTax>';
                    reqWrapper.TaxInvoiceTradeLineItem += '<CalculatedAmount>';
                    reqWrapper.TaxInvoiceTradeLineItem += obj.Tax;
                    reqWrapper.TaxInvoiceTradeLineItem += '</CalculatedAmount>';
                    reqWrapper.TaxInvoiceTradeLineItem += '</TotalTax>';
                    //reqWrapper.TaxInvoiceTradeLineItem += '<UnitPrice><UnitAmount></UnitAmount></UnitPrice>';
                    reqWrapper.TaxInvoiceTradeLineItem += '</TaxInvoiceTradeLineItem>';
                    cnt++;
                }
                reqWrapper.SpecifiedMonetarySummation_ChargeTotalAmount = String.valueOf(wrapper.TotAmount);
                reqWrapper.SpecifiedMonetarySummation_TaxTotalAmount	= String.valueOf(wrapper.TotTax.setScale(0, RoundingMode.HALF_UP));
                reqWrapper.SpecifiedMonetarySummation_GrandTotalAmount 	= String.valueOf(wrapper.TotCost);

                //Email Tamplate 치환
                System.debug('wrapper.billingType : ' + wrapper.billingType);
                EmailTemplate et 			= [SELECT Name, Body From EmailTemplate WHERE Name =: ('INF_SFDC_SB_0002_' + wrapper.billingType) Limit 1];
                String xmlBody				= et.Body;
                Map<String, Object> JsonMap = (Map<String, Object>)Json.deserializeUntyped(Json.serialize(reqWrapper));
                for(String Key : JsonMap.keySet()){                    
                    
                    if(JsonMap.get(Key) != null){
                        if(String.isNotEmpty(String.valueOf(JsonMap.get(Key)))){
                            String replaceValue = String.valueOf(JsonMap.get(Key));
                            if(Key == 'TaxInvoiceDocument_OriginalIssueID') replaceValue = '<OriginalIssueID>' + replaceValue +  '</OriginalIssueID>';                            
                            xmlBody = xmlBody.replace('#' + Key, replaceValue);
                        }
                        else xmlBody = xmlBody.replace('#' + Key, '');
                    }else{                        
                        if(key == 'InvoicerParty_SpecifiedOrganization_TaxRegistrationID' || key == 'InvoiceeParty_SpecifiedOrganization_TaxRegistrationID' || key == 'BrokerParty_SpecifiedOrganization_TaxRegistrationID'){
                            if(key == 'InvoicerParty_SpecifiedOrganization_TaxRegistrationID' && JsonMap.get(Key) == null){
                                xmlBody = xmlBody.replaceAll(
                                                                '<SpecifiedOrganization>\\s*<TaxRegistrationID>#InvoicerParty_SpecifiedOrganization_TaxRegistrationID</TaxRegistrationID>\\s*</SpecifiedOrganization>',
                                                                ''
                                                            );
                            }
                            if(key == 'InvoiceeParty_SpecifiedOrganization_TaxRegistrationID' && JsonMap.get(Key) == null){
                                xmlBody = xmlBody.replace('<TaxRegistrationID>#InvoiceeParty_SpecifiedOrganization_TaxRegistrationID</TaxRegistrationID>','');                                
                            }
                            if(key == 'BrokerParty_SpecifiedOrganization_TaxRegistrationID' && JsonMap.get(Key) == null){
                                xmlBody = xmlBody.replaceAll(
                                                                '<SpecifiedOrganization>\\s*<TaxRegistrationID>#BrokerParty_SpecifiedOrganization_TaxRegistrationID</TaxRegistrationID>\\s*</SpecifiedOrganization>',
                                                                ''
                                                            );
                            }
                        }
                        else{
                            xmlBody = xmlBody.replace('#' + Key, '');
                        }
                    }
                }
                System.debug('xmlBody : ' + xmlBody);

                ifWrapper.AuthToken									= gmInfo.SmartBillAuthToken__c;
                ifWrapper.CertPassword								= '5TpM+hW1hsPBNQhh493jaw==';
                ifWrapper.SignedXML									= xmlBody.replaceAll('\r\n','').replaceAll('"','\'').replaceAll('\t','');//.replace('&','&amp;');
                IF_SmartBillWrapper.BillingResWrapper response 		= IF_SmartBill.sendBilling(ifWrapper);

                if(response.ResultCode != '30000'){
                    res.isSuccess 	= false;
                    res.errMsg		= response.ResultMessage;
                    System.debug(response.ResultMessage);
                }else {
                    String billingType_Kor 	= Wrapper.billingType == 'Bilateral' ? '양자' : '위수탁';
                    for(BillingDetail__c obj : bdList){
                        Decimal mediaCostForBilling = 0;
                        Decimal commissionForBilling = 0;
                        if (wrapper.CostType == 'GC_O_T' || wrapper.costType == 'G_GC_O_T' || wrapper.CostType == 'AC_O_T' || wrapper.costType == 'G_AC_O_T' || wrapper.CostType == 'GC_AC_T' ||
                            wrapper.CostType == 'G_GC_AC_T' || wrapper.costType == 'GC_T_AC_T' || wrapper.costType == 'GC_M_AC_T' || 
                            wrapper.costType == 'GC_AC_CN_T' || wrapper.costType == 'G_GC_T_AC_T' || wrapper.costType == 'G_GC_M_AC_T' || wrapper.costType == 'G_GC_AC_CN_T' ||
                            wrapper.costType == 'PNG' || wrapper.costType == 'GCT'){
                            for(BillingDetailWrapper detail : wrapper.BillingDetails){
                                System.debug('>>> detail : ' + detail);
                                if(detail.Id != null){
                                    List<String> idList = detail.Id.split(',');
                                    for(String id : idList){
                                        if(obj.Id == Id){
                                            if (detail.ItemName.contains('Media Cost')){
                                                mediaCostForBilling = detail.CommissionForBilling;
                                            }else{
                                                commissionForBilling = detail.CommissionForBilling;
                                            }
                                       }
                                    }
                                }
                            }
                        }else{
                            for(BillingDetailWrapper detail : wrapper.BillingDetails){
                                if(obj.Id == detail.Id){                                    
                                    //  commissionForBilling = detail.CommissionForBilling;
                                     if (detail.ItemName.contains('Media Cost')){
                                        mediaCostForBilling = detail.CommissionForBilling;
                                    }else{
                                        commissionForBilling = detail.CommissionForBilling;
                                    }
                                }
                            }
                        }
                        if(isMinus){
                            if(wrapper.costType == 'AC_O_M' || wrapper.CostType == 'AC_O_T' || wrapper.costType == 'G_AC_O_M' || wrapper.costType == 'G_AC_O_T' ||
                                wrapper.CostType == 'GC_AC_T' || wrapper.CostType == 'G_GC_AC_T' || 
                                wrapper.costType == 'GC_M_AC_M' || wrapper.costType == 'GC_T_AC_T' || wrapper.costType == 'GC_M_AC_T' || wrapper.costType == 'GC_AC_CN_T' || 
                                wrapper.costType == 'G_GC_M_AC_M' || wrapper.costType == 'G_GC_T_AC_T' || wrapper.costType == 'G_GC_M_AC_T' || wrapper.costType == 'G_GC_AC_CN_T' ||
                                wrapper.costType == 'PNG'){
                                obj.ACMinusConversationID__c = response.ConversationId[0];
                                if(wrapper.CostType == 'GC_AC_T' || wrapper.CostType == 'G_GC_AC_T' || 
                                    wrapper.costType == 'GC_M_AC_M' || wrapper.costType == 'GC_T_AC_T' || wrapper.costType == 'GC_M_AC_T' || wrapper.costType == 'GC_AC_CN_T' || 
                                    wrapper.costType == 'G_GC_M_AC_M' || wrapper.costType == 'G_GC_T_AC_T' || wrapper.costType == 'G_GC_M_AC_T' || wrapper.costType == 'G_GC_AC_CN_T' ||
                                    wrapper.costType == 'PNG'){
                                    obj.GCMinusConversationID__c = response.ConversationId[0];
                                }
                            }else if(wrapper.CostType == 'MC_O_M' || wrapper.costType == 'G_MC_O_M'){
                                obj.MCMinusConversationID__c = response.ConversationId[0];
                            }
                            if(wrapper.costType == 'GC_O_M' || wrapper.CostType == 'GC_O_T' || wrapper.costType == 'G_GC_O_M' || wrapper.costType == 'G_GC_O_T' ||
                                wrapper.CostType == 'GC_AC_T' || wrapper.CostType == 'G_GC_AC_T' || 
                                wrapper.costType == 'GC_M_AC_M' || wrapper.costType == 'GC_T_AC_T' || wrapper.costType == 'GC_M_AC_T' || wrapper.costType == 'GC_AC_CN_T' || 
                                wrapper.costType == 'G_GC_M_AC_M' || wrapper.costType == 'G_GC_T_AC_T' || wrapper.costType == 'G_GC_M_AC_T' || wrapper.costType == 'G_GC_AC_CN_T' || 
                                wrapper.costType == 'PNG' || wrapper.costType == 'GC' || wrapper.costType == 'GCT'){
                                obj.GCMinusConversationID__c = response.ConversationId[0];
                                if(wrapper.CostType == 'GC_AC_T' || wrapper.CostType == 'G_GC_AC_T' || 
                                    wrapper.costType == 'GC_M_AC_M' || wrapper.costType == 'GC_T_AC_T' || wrapper.costType == 'GC_M_AC_T' || wrapper.costType == 'GC_AC_CN_T' || 
                                    wrapper.costType == 'G_GC_M_AC_M' || wrapper.costType == 'G_GC_T_AC_T' || wrapper.costType == 'G_GC_M_AC_T' || wrapper.costType == 'G_GC_AC_CN_T' || 
                                    wrapper.costType == 'PNG'){
                                    obj.ACMinusConversationID__c = response.ConversationId[0];
                                }
                            }
                            if(wrapper.costType == 'AC_O_M' || wrapper.CostType == 'AC_O_T' || wrapper.costType == 'G_AC_O_M' || wrapper.costType == 'G_AC_O_T' ||
                                wrapper.CostType == 'GC_AC_T' || wrapper.CostType == 'G_GC_AC_T' || 
                                wrapper.costType == 'GC_M_AC_M' || wrapper.costType == 'GC_T_AC_T' || wrapper.costType == 'GC_M_AC_T' || wrapper.costType == 'GC_AC_CN_T' || 
                                wrapper.costType == 'G_GC_M_AC_M' || wrapper.costType == 'G_GC_T_AC_T' || wrapper.costType == 'G_GC_M_AC_T' || wrapper.costType == 'G_GC_AC_CN_T' ||
                                wrapper.costType == 'PNG'){
                                //obj.ACCustomerType__c		    = 	'';
                                //obj.ACBillingNumber__c		=	'';
                                //obj.ACBillingType__c		    = 	'';
                                //obj.ACConversationID__c  	    =  	'';
                                obj.ACCustomerTypeFinal__c		= 	'';
                                obj.ACBillingNumberFinal__c		=	'';
                                obj.ACBillingTypeFinal__c		= 	'';
                                obj.ACConversationIDFinal__c  	=  	'';
                            }else if(wrapper.CostType == 'MC_O_M' || wrapper.costType == 'G_MC_O_M'){
                                //obj.MCCustomerType__c		    = 	'';
                                //obj.MCBillingNumber__c		=	'';
                                //obj.MCBillingType__c		    = 	'';
                                //obj.MCConversationID__c  	    =  	'';
                                obj.MCCustomerTypeFinal__c		= 	'';
                                obj.MCBillingNumberFinal__c		=	'';
                                obj.MCBillingTypeFinal__c		= 	'';
                                obj.MCConversationIDFinal__c  	=  	'';
                            }
                            if(wrapper.costType == 'GC_O_M' || wrapper.CostType == 'GC_O_T' || wrapper.costType == 'G_GC_O_M' || wrapper.costType == 'G_GC_O_T' ||
                                wrapper.CostType == 'GC_AC_T' || wrapper.CostType == 'G_GC_AC_T' || 
                                wrapper.costType == 'GC_M_AC_M' || wrapper.costType == 'GC_T_AC_T' || wrapper.costType == 'GC_M_AC_T' || wrapper.costType == 'GC_AC_CN_T' || 
                                wrapper.costType == 'G_GC_M_AC_M' || wrapper.costType == 'G_GC_T_AC_T' || wrapper.costType == 'G_GC_M_AC_T' || wrapper.costType == 'G_GC_AC_CN_T' || 
                                wrapper.costType == 'PNG' || wrapper.costType == 'GC' || wrapper.costType == 'GCT'){
                                //obj.GCCustomerType__c		    = 	'';
                                //obj.GCBillingNumber__c		=	'';
                                //obj.GCBillingType__c		    = 	'';
                                //obj.GCConversationID__c  	    =  	'';
                                obj.GCCustomerTypeFinal__c		= 	'';
                                obj.GCBillingNumberFinal__c		=	'';
                                obj.GCBillingTypeFinal__c		= 	'';
                                obj.GCConversationIDFinal__c  	=  	'';
                            }
                        }                        
                        else if(wrapper.AmendCode == '04' || wrapper.AmendCode == '06'){
                            if(wrapper.costType == 'AC_O_M' || wrapper.CostType == 'AC_O_T' || wrapper.costType == 'G_AC_O_M' || wrapper.costType == 'G_AC_O_T' ||
                                wrapper.CostType == 'GC_AC_T' || wrapper.CostType == 'G_GC_AC_T' || 
                                wrapper.costType == 'GC_M_AC_M' || wrapper.costType == 'GC_T_AC_T' || wrapper.costType == 'GC_M_AC_T' || wrapper.costType == 'GC_AC_CN_T' || 
                                wrapper.costType == 'G_GC_M_AC_M' || wrapper.costType == 'G_GC_T_AC_T' || wrapper.costType == 'G_GC_M_AC_T' || wrapper.costType == 'G_GC_AC_CN_T' ||
                                wrapper.costType == 'PNG'){
                                obj.ACCustomerType__c		    = 	'';
                                obj.ACBillingNumber__c		    =	'';
                                obj.ACBillingType__c		    = 	'';
                                obj.ACConversationID__c  	    =  	'';
                                obj.ACCustomerTypeFinal__c		= 	'';
                                obj.ACBillingNumberFinal__c		=	'';
                                obj.ACBillingTypeFinal__c		= 	'';
                                obj.ACConversationIDFinal__c  	=  	'';
                                obj.AC_Cost_Type__c = '';
                            }else if(wrapper.CostType == 'MC_O_M' || wrapper.costType == 'G_MC_O_M'){
                                obj.MCCustomerType__c		    = 	'';
                                obj.MCBillingNumber__c		    =	'';
                                obj.MCBillingType__c		    = 	'';
                                obj.MCConversationID__c  	    =  	'';
                                obj.MCCustomerTypeFinal__c		= 	'';
                                obj.MCBillingNumberFinal__c		=	'';
                                obj.MCBillingTypeFinal__c		= 	'';
                                obj.MCConversationIDFinal__c  	=  	'';
                                obj.MC_Cost_Type__c = '';
                            }
                            if(wrapper.costType == 'GC_O_M' || wrapper.CostType == 'GC_O_T' || wrapper.costType == 'G_GC_O_M' || wrapper.costType == 'G_GC_O_T' ||
                                wrapper.CostType == 'GC_AC_T' || wrapper.CostType == 'G_GC_AC_T' || 
                                wrapper.costType == 'GC_M_AC_M' || wrapper.costType == 'GC_T_AC_T' || wrapper.costType == 'GC_M_AC_T' || wrapper.costType == 'GC_AC_CN_T' || 
                                wrapper.costType == 'G_GC_M_AC_M' || wrapper.costType == 'G_GC_T_AC_T' || wrapper.costType == 'G_GC_M_AC_T' || wrapper.costType == 'G_GC_AC_CN_T' || 
                                wrapper.costType == 'PNG' || wrapper.costType == 'GC' || wrapper.costType == 'GCT'){
                                obj.GCCustomerType__c		    = 	'';
                                obj.GCBillingNumber__c		    =	'';
                                obj.GCBillingType__c		    = 	'';
                                obj.GCConversationID__c  	    =  	'';
                                obj.GCCustomerTypeFinal__c		= 	'';
                                obj.GCBillingNumberFinal__c		=	'';
                                obj.GCBillingTypeFinal__c		= 	'';
                                obj.GCConversationIDFinal__c  	=  	'';
                                obj.Cost_Type__c = '';
                            }
                        }
                        else if(String.isEmpty(wrapper.AmendCode)){
                            if(wrapper.costType == 'AC_O_M' || wrapper.CostType == 'AC_O_T' || wrapper.costType == 'G_AC_O_M' || wrapper.costType == 'G_AC_O_T' ||
                                wrapper.CostType == 'GC_AC_T' || wrapper.CostType == 'G_GC_AC_T' || 
                                wrapper.costType == 'GC_M_AC_M' || wrapper.costType == 'GC_T_AC_T' || wrapper.costType == 'GC_M_AC_T' || wrapper.costType == 'GC_AC_CN_T' || 
                                wrapper.costType == 'G_GC_M_AC_M' || wrapper.costType == 'G_GC_T_AC_T' || wrapper.costType == 'G_GC_M_AC_T' || wrapper.costType == 'G_GC_AC_CN_T' ||
                                wrapper.costType == 'PNG'){
                                obj.ACCustomerType__c		= 	billingType_Kor == '양자' ? wrapper.customerType : 'Client';
                                obj.ACBillingNumber__c		=	reqWrapper.TaxInvoiceDocument_IssueID;
                                obj.ACBillingType__c		= 	billingType_Kor;
                                obj.ACConversationID__c  	=  	ifWrapper.ConversationID[0];
                                obj.ACRequestDate__c      	=  	wrapper.RequestDate;
                                obj.AC_Cost_Type__c = wrapper.costType;
                                // obj.AgencyCommissionForBilling__c = commissionForBilling;
                            }else if(wrapper.CostType == 'MC_O_M' || wrapper.costType == 'G_MC_O_M'){
                                obj.MCCustomerType__c		= 	billingType_Kor == '양자' ? wrapper.customerType : 'Client';
                                obj.MCBillingNumber__c		=	reqWrapper.TaxInvoiceDocument_IssueID;
                                obj.MCBillingType__c		= 	billingType_Kor;
                                obj.MCConversationID__c  	=  	ifWrapper.ConversationID[0];
                                obj.MCRequestDate__c      	=  	wrapper.RequestDate;
                                obj.MC_Cost_Type__c = wrapper.costType;
                                // obj.MediaCommissionForBilling__c = commissionForBilling;
                            }
                            if(wrapper.costType == 'GC_O_M' || wrapper.CostType == 'GC_O_T' || wrapper.costType == 'G_GC_O_M' || wrapper.costType == 'G_GC_O_T' ||
                                wrapper.CostType == 'GC_AC_T' || wrapper.CostType == 'G_GC_AC_T' || 
                                wrapper.costType == 'GC_M_AC_M' || wrapper.costType == 'GC_T_AC_T' || wrapper.costType == 'GC_M_AC_T' || wrapper.costType == 'GC_AC_CN_T' || 
                                wrapper.costType == 'G_GC_M_AC_M' || wrapper.costType == 'G_GC_T_AC_T' || wrapper.costType == 'G_GC_M_AC_T' || wrapper.costType == 'G_GC_AC_CN_T' || 
                                wrapper.costType == 'PNG' || wrapper.CostType == 'GCT' || wrapper.costType == 'GC'){
                                obj.GCCustomerType__c		= 	billingType_Kor == '양자' ? wrapper.customerType : 'Client';
                                obj.GCBillingNumber__c		=	reqWrapper.TaxInvoiceDocument_IssueID;
                                obj.GCBillingType__c		= 	billingType_Kor;
                                obj.GCConversationID__c  	=  	ifWrapper.ConversationID[0];
                                obj.GCRequestDate__c      	=  	wrapper.RequestDate;
                                obj.Cost_Type__c = wrapper.costType;
                                // obj.BillingCost__c			= 	mediaCostForBilling; //commissionForBilling;
                            }
                            // if(wrapper.CostType == 'GC_AC_T'){
                            //     obj.ACCustomerType__c		= 	billingType_Kor == '양자' ? wrapper.customerType : 'Client';
                            //     obj.ACBillingNumber__c		=	reqWrapper.TaxInvoiceDocument_IssueID;
                            //     obj.ACBillingType__c		= 	billingType_Kor;
                            //     obj.ACConversationID__c  	=  	ifWrapper.ConversationID[0];
                            //     obj.ACRequestDate__c      	=  	wrapper.RequestDate;
                            //     obj.GCCustomerType__c		= 	billingType_Kor == '양자' ? wrapper.customerType : 'Client';
                            //     obj.GCBillingNumber__c		=	reqWrapper.TaxInvoiceDocument_IssueID;
                            //     obj.GCBillingType__c		= 	billingType_Kor;
                            //     obj.GCConversationID__c  	=  	ifWrapper.ConversationID[0];
                            //     obj.GCRequestDate__c      	=  	wrapper.RequestDate;
                            // }
                        }else{
                            if(wrapper.costType == 'AC_O_M' || wrapper.CostType == 'AC_O_T' || wrapper.costType == 'G_AC_O_M' || wrapper.costType == 'G_AC_O_T' ||
                                wrapper.CostType == 'GC_AC_T' || wrapper.CostType == 'G_GC_AC_T' || 
                                wrapper.costType == 'GC_M_AC_M' || wrapper.costType == 'GC_T_AC_T' || wrapper.costType == 'GC_M_AC_T' || wrapper.costType == 'GC_AC_CN_T' || 
                                wrapper.costType == 'G_GC_M_AC_M' || wrapper.costType == 'G_GC_T_AC_T' || wrapper.costType == 'G_GC_M_AC_T' || wrapper.costType == 'G_GC_AC_CN_T' ||
                                wrapper.costType == 'PNG'){
                                obj.ACCustomerTypeFinal__c		= 	billingType_Kor == '양자' ? wrapper.customerType : 'Client';
                                obj.ACBillingNumberFinal__c		=	reqWrapper.TaxInvoiceDocument_IssueID;
                                obj.ACBillingTypeFinal__c		= 	billingType_Kor;
                                obj.ACConversationIDFinal__c  	=  	ifWrapper.ConversationID[0];
                                obj.AC_Cost_Type_Final__c = wrapper.costType;
                                // obj.AgencyCommissionForBilling__c  = commissionForBilling;
                            }else if(wrapper.CostType == 'MC_O_M' || wrapper.costType == 'G_MC_O_M'){
                                obj.MCCustomerTypeFinal__c		= 	billingType_Kor == '양자' ? wrapper.customerType : 'Client';
                                obj.MCBillingNumberFinal__c		=	reqWrapper.TaxInvoiceDocument_IssueID;
                                obj.MCBillingTypeFinal__c		= 	billingType_Kor;
                                obj.MCConversationIDFinal__c  	=  	ifWrapper.ConversationID[0];
                                obj.MC_Cost_Type_Final__c = wrapper.costType;
                                // obj.MediaCommissionForBilling__c = 	commissionForBilling;
                            }
                            if(wrapper.costType == 'GC_O_M' || wrapper.CostType == 'GC_O_T' || wrapper.costType == 'G_GC_O_M' || wrapper.costType == 'G_GC_O_T' ||
                                wrapper.CostType == 'GC_AC_T' || wrapper.CostType == 'G_GC_AC_T' || 
                                wrapper.costType == 'GC_M_AC_M' || wrapper.costType == 'GC_T_AC_T' || wrapper.costType == 'GC_M_AC_T' || wrapper.costType == 'GC_AC_CN_T' || 
                                wrapper.costType == 'G_GC_M_AC_M' || wrapper.costType == 'G_GC_T_AC_T' || wrapper.costType == 'G_GC_M_AC_T' || wrapper.costType == 'G_GC_AC_CN_T' || 
                                wrapper.costType == 'PNG' || wrapper.CostType == 'GCT' || wrapper.costType == 'GC'){
                                obj.GCCustomerTypeFinal__c		= 	billingType_Kor == '양자' ? wrapper.customerType : 'Client';
                                obj.GCBillingNumberFinal__c		=	reqWrapper.TaxInvoiceDocument_IssueID;
                                obj.GCBillingTypeFinal__c		= 	billingType_Kor;
                                obj.GCConversationIDFinal__c  	=  	ifWrapper.ConversationID[0];
                                obj.Cost_Type_Final__c = wrapper.costType;
                                // obj.BillingCost__c				= 	commissionForBilling;
                            }
                            // if(wrapper.CostType == 'GC_AC_T'){
                            //     obj.ACCustomerTypeFinal__c		= 	billingType_Kor == '양자' ? wrapper.customerType : 'Client';
                            //     obj.ACBillingNumberFinal__c		=	reqWrapper.TaxInvoiceDocument_IssueID;
                            //     obj.ACBillingTypeFinal__c		= 	billingType_Kor;
                            //     obj.ACConversationIDFinal__c  	=  	ifWrapper.ConversationID[0];
                            //     obj.GCCustomerTypeFinal__c		= 	billingType_Kor == '양자' ? wrapper.customerType : 'Client';
                            //     obj.GCBillingNumberFinal__c		=	reqWrapper.TaxInvoiceDocument_IssueID;
                            //     obj.GCBillingTypeFinal__c		= 	billingType_Kor;
                            //     obj.GCConversationIDFinal__c  	=  	ifWrapper.ConversationID[0];
                            // }
                        }
                        obj.DeadlineDate__c				= 	IssuDate;
                        system.debug('>>> obj : ' + obj);
                    }
                    update bdList;

                    convertToObject(wrapper, reqWrapper.TaxInvoiceDocument_IssueID, ifWrapper.ConversationId[0]);
                }
            }else{
                res.isSuccess 	= false;
                res.errMsg		= 'Billing Details are empty';
            }
        }Catch(Exception e){
            System.debug('Exception : ' + e.getMessage());
            System.debug('Exception : ' + e.getStackTraceString());
            res.isSuccess 	= false;
            res.errMsg		= e.getMessage();
        }
        return res;
    }

        /*
     * @Description
     * 	- Billing IF를 위한 사전 매핑작업
     *
     * @Parameter
     * 	- BillingSendWrapper	: 발행 할 세금계산서 정보 Wrapper
     */
    @AuraEnabled
    public Static ResultWrapper reSendBilling(List<String> conversationIdList, List<String> emailList){
        // System.debug('wrapper : ' + Json.serialize(wrapper));
        ResultWrapper res = new ResultWrapper();
        System.debug('conversationIdList : ' + conversationIdList);
        System.debug('emailList : ' + emailList);
        try{
            Organization currentOrg       = [SELECT Id, Name, IsSandbox FROM Organization LIMIT 1];
            InterfaceVariable__mdt gmInfo    = [SELECT Id, DeveloperName, isSandbox__c, SmartBillDomain__c, GroupMBusinessNumber__c, GroupMName__c, GroupMIndustry__c, GroupMIndustryDetail__c,
                                                   SmartBillAuthToken__c, GroupMAddress__c, GroupMCertNumber__c, GroupMCode__c
                                                   FROM InterfaceVariable__mdt
                                                   WHERE isSandbox__c =: currentOrg.IsSandbox LIMIT 1];
            IF_SmartBillWrapper.BillingReqWrapper ifWrapper = new IF_SmartBillWrapper.BillingReqWrapper(gmInfo.GroupMBusinessNumber__c);
            ifWrapper.ConversationId                     = conversationIdList;
            ifWrapper.Email                              = emailList;
            ifWrapper.AuthToken                          = gmInfo.SmartBillAuthToken__c;
            IF_SmartBillWrapper.BillingResWrapper response       = IF_SmartBill.sendBilling(ifWrapper);

            if(response.ResultCode != '30000'){
                res.isSuccess 	= false;
                res.errMsg		= response.ResultMessage;
                System.debug(response.ResultMessage);
            }

        }catch(Exception e){
            System.debug('Exception : ' + e.getMessage());
            System.debug('Exception : ' + e.getLineNumber());
            res.isSuccess 	= false;
            res.errMsg		= e.getMessage();
        }
        return res;
    }

    @AuraEnabled
    public static Map<String, Object> isBillingEditCheck(List<String> bdIDS, String costType){
        System.debug('wrapper.bdIDS : ' + bdIDS);
        List<BillingDetail__c> bdList	= [SELECT ID, Name
                                                ,ACBillingNumber__c, MCBillingNumber__c, GCBillingNumber__c
                                                ,ACBillingNumberFinal__c, MCBillingNumberFinal__c, GCBillingNumberFinal__c
                                                ,IsACBillingFinal__c, IsMCBillingFinal__c, IsGCBillingFinal__c
                                                ,ACRequestDate__c, MCRequestDate__c, GCRequestDate__c
                                            FROM BillingDetail__c
                                            WHERE ID IN :bdIDS];

        System.debug('bdList : ' + bdList);
        System.debug('wrapper.costType : ' + costType);
        // 세금계산서 발급한적이 있는지 확인
        Map<String, String> billingNumberMap = new Map<String, String>();
        String firstRequestDate = '';
        for(BillingDetail__c obj : bdList){
            if(costType == 'AC_O_M' || costType == 'AC_O_T' || costType == 'G_AC_O_M' || costType == 'G_AC_O_T'){
                if(obj.IsACBillingFinal__c && String.isNotEmpty(obj.ACBillingNumberFinal__c)){
                    billingNumberMap.put(obj.Id, obj.ACBillingNumberFinal__c);
                }
                else if(String.isNotEmpty(obj.ACBillingNumber__c)){
                    billingNumberMap.put(obj.Id, obj.ACBillingNumber__c);
                }
                firstRequestDate = obj.ACRequestDate__c;
            }
            else if(costType == 'MC_O_M' || costType == 'G_MC_O_M'){
                if(obj.IsMCBillingFinal__c && String.isNotEmpty(obj.MCBillingNumberFinal__c)){
                    billingNumberMap.put(obj.Id, obj.MCBillingNumberFinal__c);
                }
                else if(String.isNotEmpty(obj.MCBillingNumber__c)){
                    billingNumberMap.put(obj.Id, obj.MCBillingNumber__c);
                }
                firstRequestDate = obj.MCRequestDate__c;
            }
            else if(costType == 'GC_O_M' || costType == 'GC_O_T' || costType == 'G_GC_O_M' || costType == 'G_GC_O_T' ||
                    costType == 'GC' || costType == 'GCT'){
                if(obj.IsGCBillingFinal__c && String.isNotEmpty(obj.GCBillingNumberFinal__c)){
                    billingNumberMap.put(obj.Id, obj.GCBillingNumberFinal__c);
                }
                else if(String.isNotEmpty(obj.GCBillingNumber__c)){
                    billingNumberMap.put(obj.Id, obj.GCBillingNumber__c);
                }
                firstRequestDate = obj.GCRequestDate__c;
            }
            else if(costType == 'GC_T_AC_T' || costType == 'GC_M_AC_T' || costType == 'GC_AC_M' || costType == 'GC_AC_CN_T' ||
                    costType == 'G_GC_T_AC_T' || costType == 'G_GC_M_AC_T' || costType == 'G_GC_AC_M' || costType == 'G_GC_AC_CN_T' ||
                    costType == 'GC_AC_T' || costType == 'G_GC_AC_T' || costType == 'GC_M_AC_M' || costType == 'G_GC_M_AC_M' || costType == 'PNG'){
                    
                if(obj.IsACBillingFinal__c && String.isNotEmpty(obj.ACBillingNumberFinal__c)){
                    billingNumberMap.put(obj.Id, obj.ACBillingNumberFinal__c);
                }
                else if(String.isNotEmpty(obj.ACBillingNumber__c)){
                    billingNumberMap.put(obj.Id, obj.ACBillingNumber__c);
                }
                firstRequestDate = obj.ACRequestDate__c;

                if(billingNumberMap.get(obj.Id) == null && String.isBlank(firstRequestDate)){
                    if(obj.IsGCBillingFinal__c && String.isNotEmpty(obj.GCBillingNumberFinal__c)){
                        billingNumberMap.put(obj.Id, obj.GCBillingNumberFinal__c);
                    }
                    else if(String.isNotEmpty(obj.GCBillingNumber__c)){
                        billingNumberMap.put(obj.Id, obj.GCBillingNumber__c);
                    }
                    firstRequestDate = obj.GCRequestDate__c;
                }
            }
        }

        Map<String, Object> result = new Map<String, Object>();
        result.put('billingNumberMap', billingNumberMap);
        result.put('isEdit', billingNumberMap.size() > 0 ? true : false);
        result.put('firstRequestDate', firstRequestDate);
        System.debug(result);

        return result;
    }

    /*
     * @Description
     * 	- 수정여부 확인()
     *
     * @Parameter
     * 	- BillingSendWrapper	: 발행 할 세금계산서 정보 Wrapper
     */
    @AuraEnabled
    public Static Map<String, Object> isBillingMinusCreateCheck(BillingSendWrapper wrapper){
        System.debug('wrapper.bdIDS : ' + wrapper.bdIDS);
        Map<String, Object> resultMap = new Map<String, Object>();
        resultMap.put('Status', false);

        System.debug('wrapper.costType : ' + wrapper.costType);
        System.debug('wrapper.AmendCode : ' + wrapper.AmendCode);
        String costType = wrapper.costType;
        String amendCode = wrapper.AmendCode;

        // 세금계산서 발급한적이 있는지 확인
        Map<String, Object> editCheckResult = isBillingEditCheck(wrapper.bdIDS, costType);
        Map<String, String> billingNumberMap = (Map<String, String>) editCheckResult.get('billingNumberMap');
        Boolean isEdit = (Boolean) editCheckResult.get('isEdit');
        System.debug('editCheckResult' + editCheckResult);
        if(!isEdit) return resultMap;

        System.debug('billingNumberMap : ' + billingNumberMap);

        List<BillingDetail__c> billingDetailList  = [SELECT Id, Billing__c, ACBillingNumber__c, MCBillingNumber__c, GCBillingNumber__c,
                                                        ACBillingNumberFinal__c, MCBillingNumberFinal__c, GCBillingNumberFinal__c,
                                                        IsACBillingFinal__c, IsMCBillingFinal__c, IsGCBillingFinal__c
                                                        FROM BillingDetail__c
                                                        WHERE ACBillingNumber__c IN :billingNumberMap.values() OR ACBillingNumberFinal__c  IN :billingNumberMap.values()
                                                        OR MCBillingNumber__c IN :billingNumberMap.values() OR MCBillingNumberFinal__c IN :billingNumberMap.values()
                                                        OR GCBillingNumber__c IN :billingNumberMap.values() OR GCBillingNumberFinal__c IN :billingNumberMap.values()
                                                        ];

        System.debug('billingDetailList : ' + billingDetailList);
        Map<String, List<String>> billingNumberListMap = new Map<String, List<String>>();
        List<String> billingIdList = new List<String>();
        for(BillingDetail__c obj : billingDetailList){
            List<String> numberList = new List<String>();
            String billingNumber = '';
            if(costType == 'AC_O_M' || costType == 'AC_O_T' || costType == 'G_AC_O_M' || costType == 'G_AC_O_T'){
                if(obj.IsACBillingFinal__c && String.isNotEmpty(obj.ACBillingNumberFinal__c)) billingNumber = obj.ACBillingNumberFinal__c;
                else if(String.isNotEmpty(obj.ACBillingNumber__c)) billingNumber = obj.ACBillingNumber__c;
            }
            else if(costType == 'MC_O_M' || costType == 'G_MC_O_M'){
                if(obj.IsMCBillingFinal__c && String.isNotEmpty(obj.MCBillingNumberFinal__c)) billingNumber = obj.MCBillingNumberFinal__c;
                else if(String.isNotEmpty(obj.MCBillingNumber__c)) billingNumber = obj.MCBillingNumber__c;
            }
            else if(costType == 'GC_O_M' || costType == 'GC_O_T' || costType == 'G_GC_O_M' || costType == 'G_GC_O_T' ||
                    costType == 'GC' || costType == 'GCT'){
                if(obj.IsGCBillingFinal__c && String.isNotEmpty(obj.GCBillingNumberFinal__c)) billingNumber = obj.GCBillingNumberFinal__c;
                else if(String.isNotEmpty(obj.GCBillingNumber__c)) billingNumber = obj.GCBillingNumber__c;
            }
            else if(wrapper.CostType == 'GC_AC_T' || wrapper.CostType == 'GC_AC_T' || wrapper.CostType == 'G_GC_AC_T' || wrapper.CostType == 'G_GC_AC_T' || 
                    wrapper.costType == 'GC_M_AC_M' || wrapper.costType == 'GC_T_AC_T' || wrapper.costType == 'GC_M_AC_T' || wrapper.costType == 'GC_AC_CN_T' || 
                    wrapper.costType == 'G_GC_M_AC_M' || wrapper.costType == 'G_GC_T_AC_T' || wrapper.costType == 'G_GC_M_AC_T' || wrapper.costType == 'G_GC_AC_CN_T' || 
                    wrapper.costType == 'PNG'){
                if(obj.IsACBillingFinal__c && String.isNotEmpty(obj.ACBillingNumberFinal__c)) billingNumber = obj.ACBillingNumberFinal__c;
                else if(String.isNotEmpty(obj.ACBillingNumber__c)) billingNumber = obj.ACBillingNumber__c;

                if(String.isBlank(billingNumber)){
                    if(obj.IsGCBillingFinal__c && String.isNotEmpty(obj.GCBillingNumberFinal__c)) billingNumber = obj.GCBillingNumberFinal__c;
                    else if(String.isNotEmpty(obj.GCBillingNumber__c)) billingNumber = obj.GCBillingNumber__c;
                }
            }

            if(String.isNotEmpty(billingNumber)){
                billingIdList.add(obj.Billing__c);
                if(billingNumberListMap.get(billingNumber) != null){
                    numberList = billingNumberListMap.get(billingNumber);
                }
                numberList.add(obj.Id);
                billingNumberListMap.put(billingNumber, numberList);
            }
        }

        Boolean result = false;
        for(Id dbId : wrapper.bdIDS){
            // bdIDS와 BillingDetail__c의 사이즈가 같지 않을때
            String billingNumber = billingNumberMap.get(dbId);
            Integer billingNumberListMapSize = billingNumberListMap.get(billingNumber) == null ? 0: billingNumberListMap.get(billingNumber).size();
            System.debug('wrapper.bdIDS.size() : ' + wrapper.bdIDS.size());
            System.debug('billingNumberListMapSize : ' + billingNumberListMapSize);
            if(wrapper.bdIDS.size() != billingNumberListMapSize){
                result = true;
                break;
            }

            if(billingNumberListMap.get(billingNumber) != null){
                List<String> billingDetailIdList = billingNumberListMap.get(billingNumber);
                System.debug('billingDetailIdList : ' + billingDetailIdList);
                for(String billingDetailId : billingDetailIdList){
                    System.debug('billingNumberMap : ' + billingNumberMap);
                    System.debug('billingDetailId : ' + billingDetailId);
                    if(!billingNumberMap.keySet().contains(billingDetailId)){
                        result = true;
                        break;
                    }
                }
            }

            if(result) break;

        }

        if(!result && !(amendCode == '01' || amendCode == '05')) return resultMap;

        List<SmartBill_Billing__c> smarbillBillingList = [SELECT Id, Vendor_BusinessNumber__c, Vendor_Name__c, Vendor_CEO__c, Vendor_Department__c, Vendor_Manager__c, Vendor_TEL__c, Vendor_PlaceNumber__c,
                                                                Vendor_Email__c, Vendor_Address__c, Client_BusinessNumber__c, Client_Name__c, Client_CEO__c, Client_Department__c, Client_Manager__c, Client_TEL__c, Client_PlaceNumber__c,
                                                                Client_Email__c, Client_Address__c, AmendCode__c, Description1__c, Description2__c, Description3__c, ReceiptOption__c, TotAmount__c, TotTax__c, TotCost__c,
                                                                bdIDS__c, costType__c, customerType__c, RequestMonth__c, RequestDay__c, billingType__c, ConversationId__c, Vendor_Industry__c, Client_Industry__c, Email__c, Email2__c, Manager__c, Manager2__c, isMinus__c,
                                                                GroupM_Address__c, GroupM_BusinessNumber__c, GroupM_Industry__c, GroupM_IndustryDetail__c, GroupM_Manager__c, GroupM_Name__c, GroupM_PlaceNumber__c, RequestDate__c
                                                            FROM SmartBill_Billing__c
                                                            WHERE Name IN :billingNumberListMap.keySet()
                                                            ];

        Map<String, SmartBill_Billing__c> smartbillBillingMap = new Map<String, SmartBill_Billing__c>();
        for(SmartBill_Billing__c smartbillBilling : smarbillBillingList){
            smartbillBillingMap.put(smartbillBilling.Id, smartbillBilling);
        }

        List<SmartBill_Billing_Details__c> smarbillBillingDetailList= [SELECT Name__c, ItemName__c, InvoiceDescription__c, CommissionForBilling__c, Tax__c, SmartBill_Billing__c
                    FROM SmartBill_Billing_Details__c
                    WHERE SmartBill_Billing__c IN :smartbillBillingMap.keySet()];

        Map<String, List<SmartBill_Billing_Details__c>> smartbillBillingDetailMap = new Map<String, List<SmartBill_Billing_Details__c>>();
        for(SmartBill_Billing_Details__c smartbillBillingDetail : smarbillBillingDetailList){
            List<SmartBill_Billing_Details__c> values = new List<SmartBill_Billing_Details__c>();
            String key = smartbillBillingDetail.SmartBill_Billing__c;
            if(smartbillBillingDetailMap.get(key) != null){
                values = smartbillBillingDetailMap.get(key);
            }
            values.add(smartbillBillingDetail);
            smartbillBillingDetailMap.put(key, values);
        }

        List<BillingSendWrapper> billingObjList = new List<BillingSendWrapper>();
        for(String key : smartbillBillingMap.keySet()){
            SmartBill_Billing__c billing = smartbillBillingMap.get(key);
            List<SmartBill_Billing_Details__c> billingDetaileList = smartbillBillingDetailMap.get(key);
            BillingSendWrapper minusWrapper = convertToWrapper(billing, billingDetaileList, true);
            minusWrapper.Email = wrapper.Email;
            minusWrapper.Email2 = wrapper.Email2;
            minusWrapper.Manager = wrapper.Manager;
            minusWrapper.Manager2 = wrapper.Manager2;
            minusWrapper.AmendCode = wrapper.AmendCode;
            minusWrapper.OriginalIssueID = wrapper.OriginalIssueID;
            System.debug('>>> minusWrapper ' + minusWrapper);
            billingObjList.add(minusWrapper);
        }

        resultMap.put('Status', true);
        resultMap.put('billingObjList', billingObjList);

        return resultMap;
    }

    @AuraEnabled
    public Static Map<String, Object> isSingleBilling(List<String> wrapper, String billingType, String costType){
        System.debug('isSingleBilling wrapper : ' + wrapper);
        // System.debug('isSingleBilling wrapper.bdIDS : ' + wrapper.bdIDS);
        Map<String, Object> resultMap = new Map<String, Object>();
        List<BillingDetail__c> billingDetailList = [SELECT Id, FM_Client__c, FM_Vendor__c FROM BillingDetail__c WHERE Id IN :wrapper];
        // List<List<Id>> singleBillingList = new List<List<Id>>();
        Map<String, List<Id>> singleBillingMap = new Map<String, List<Id>>();
        for(BillingDetail__c billingDetail : billingDetailList){
            String key;
            List<Id> value = new List<Id>();
            if(billingType == 'Consignment'){
                key = billingDetail.FM_Client__c + billingDetail.FM_Vendor__c;
            }
            else{
                if(costType == 'AC_O_M' || costType == 'AC_O_T' || costType == 'G_AC_O_M' || costType == 'G_AC_O_T' ||
                    costType == 'GC_O_M' || costType == 'GC_O_T' || costType == 'G_GC_O_M' || costType == 'G_GC_O_T' ||
                    costType == 'GC_AC_T' || costType == 'GC_AC_T' || costType == 'G_GC_AC_T' || costType == 'G_GC_AC_T' || 
                    costType == 'GC_M_AC_M' || costType == 'GC_T_AC_T' || costType == 'GC_M_AC_T' || costType == 'GC_AC_CN_T' || 
                    costType == 'G_GC_M_AC_M' || costType == 'G_GC_T_AC_T' || costType == 'G_GC_M_AC_T' || costType == 'G_GC_AC_CN_T' ||
                    costType == 'PNG'){
                    //Client
                    key = billingDetail.FM_Client__c;
                }
                else if(costType == 'MC_O_M' || costType == 'G_MC_O_M'){
                    //Vendor
                    key = billingDetail.FM_Vendor__c;
                }
            }
            value = singleBillingMap.get(key) != null ? singleBillingMap.get(key) : new List<Id>();
            value.add(billingDetail.Id);
            singleBillingMap.put(key, value);
        }

        resultMap.put('result', singleBillingMap.values());
        System.debug('resultMap : ' + resultMap);
        return resultMap;
    }

    /*
     * @Description
     * 	- BillingSendWrapper -> SmartBill Billing / SmartBill Billing Detailes Object
     *
     * @Parameter
     * 	- BillingSendWrapper	: 발행 할 세금계산서 정보 Wrapper
     */
    @AuraEnabled
    public Static void convertToObject(BillingSendWrapper wrapper, String IssueID, String ConversationId){

        // Billing
        SmartBill_Billing__c billing = new SmartBill_Billing__c();
        billing.Name = IssueID;
        billing.billingType__c = wrapper.billingType;
        billing.ConversationId__c = ConversationId;
        billing.Email__c                   = wrapper.Email;
        billing.Email2__c                  = wrapper.Email2;
        billing.Manager__c                 = wrapper.Manager;
        billing.Manager2__c                = wrapper.Manager2;
        billing.isMinus__c                 = wrapper.isMinus;

        // GroupM
        if(wrapper.GroupM != null){
            billing.GroupM_Address__c              = wrapper.GroupM.Address;
            billing.GroupM_BusinessNumber__c       = wrapper.GroupM.BusinessNumber;
            billing.GroupM_Industry__c             = wrapper.GroupM.Industry;
            billing.GroupM_IndustryDetail__c       = wrapper.GroupM.IndustryDetail;
            billing.GroupM_Manager__c              = wrapper.GroupM.Manager;
            billing.GroupM_Name__c                 = wrapper.GroupM.Name;
            billing.GroupM_PlaceNumber__c          = wrapper.GroupM.PlaceNumber;
        }

        // Vendor
        if(wrapper.Vendor != null){
            billing.Vendor_BusinessNumber__c    = wrapper.Vendor.BusinessNumber;
            billing.Vendor_Name__c              = wrapper.Vendor.Name;
            billing.Vendor_CEO__c               = wrapper.Vendor.CEO;
            billing.Vendor_Department__c        = wrapper.Vendor.Department;
            billing.Vendor_Manager__c           = wrapper.Vendor.Manager;
            billing.Vendor_TEL__c               = wrapper.Vendor.TEL;
            billing.Vendor_Email__c             = wrapper.Vendor.Email;
            billing.Vendor_Address__c           = wrapper.Vendor.Address;
            billing.Vendor_Industry__c          = wrapper.Vendor.Industry;
            billing.Vendor_PlaceNumber__c       = wrapper.Vendor.PlaceNumber;
        }

        // Client
        if(wrapper.Client != null){
            billing.Client_BusinessNumber__c    = wrapper.Client.BusinessNumber;
            billing.Client_Name__c              = wrapper.Client.Name;
            billing.Client_CEO__c               = wrapper.Client.CEO;
            billing.Client_Department__c        = wrapper.Client.Department;
            billing.Client_Manager__c           = wrapper.Client.Manager;
            billing.Client_TEL__c               = wrapper.Client.TEL;
            billing.Client_Email__c             = wrapper.Client.Email;
            billing.Client_Address__c           = wrapper.Client.Address;
            billing.Client_Industry__c          = wrapper.Client.Industry;
            billing.Client_PlaceNumber__c       = wrapper.CLient.PlaceNumber;
        }

        billing.AmendCode__c    = wrapper.AmendCode;
        billing.Description1__c = wrapper.Description1;
        billing.Description2__c = wrapper.Description2;
        billing.Description3__c = wrapper.Description3;

        billing.ReceiptOption__c    = wrapper.ReceiptOption;

        billing.TotAmount__c    = wrapper.TotAmount;
        billing.TotTax__c       = wrapper.TotTax;
        billing.TotCost__c      = wrapper.TotCost;

        billing.bdIDS__c = wrapper.bdIDS == null ? null : wrapper.bdIDS.toString().replaceAll('\\(', '').replaceAll('\\)', '').replaceAll(' ', '');

        billing.costType__c     = wrapper.costType;
        billing.customerType__c = wrapper.customerType;

        billing.RequestDate__c  = wrapper.RequestDate;
        billing.RequestMonth__c = wrapper.RequestMonth;
        billing.RequestDay__c   = wrapper.RequestDay;

        if(IssueID != null) insert billing;

        // Billing Detailes
        if(billing.id != null){
            List<SmartBill_Billing_Details__c> billingDetaileList = new List<SmartBill_Billing_Details__c>();
            for(BillingDetailWrapper billingDetailWrapper : wrapper.BillingDetails){
                SmartBill_Billing_Details__c billingDetaile = new SmartBill_Billing_Details__c();
                billingDetaile.Name__c                  = billingDetailWrapper.Name;
                billingDetaile.ItemName__c              = billingDetailWrapper.ItemName;
                billingDetaile.InvoiceDescription__c    = billingDetailWrapper.InvoiceDescription;
                billingDetaile.CommissionForBilling__c  = billingDetailWrapper.CommissionForBilling;
                billingDetaile.Tax__c                   = billingDetailWrapper.Tax;
                billingDetaile.SmartBill_Billing__c     = billing.Id;
                billingDetaileList.add(billingDetaile);
            }

            if(billingDetaileList.size() > 0) insert billingDetaileList;
        }
    }


    /*
     * @Description
     * 	- SmartBill Billing / SmartBill Billing Detailes Object -> BillingSendWrapper
     *
     * @Parameter
     * 	- BillingSendWrapper	: 발행 할 세금계산서 정보 Wrapper
     */
    @AuraEnabled
    public Static BillingSendWrapper convertToWrapper(SmartBill_Billing__c billing, List<SmartBill_Billing_Details__c> billingDetaileList, Boolean isMinus){
        BillingSendWrapper wrapper = new BillingSendWrapper();
        wrapper.ConversationId  = billing.ConversationId__c;
        wrapper.billingType     = billing.billingType__c;
        // wrapper.OriginalIssueID = billing.Name;

        wrapper.Email       = billing.Email__c;
        wrapper.Email2      = billing.Email2__c;
        wrapper.Manager     = billing.Manager__c;
        wrapper.Manager2    = billing.Manager2__c;
        wrapper.isMinus     = billing.isMinus__c ;

        // GroupM
        GroupMWrapper GroupM = new GroupMWrapper();
        GroupM.Address          = billing.GroupM_Address__c;
        GroupM.BusinessNumber   = billing.GroupM_BusinessNumber__c;
        GroupM.Industry         = billing.GroupM_Industry__c;
        GroupM.IndustryDetail   = billing.GroupM_IndustryDetail__c;
        GroupM.Manager          = billing.GroupM_Manager__c;
        GroupM.Name             = billing.GroupM_Name__c;

        wrapper.GroupM			= GroupM;

        VendorWrapper 	Vendor	= new VendorWrapper();
        Vendor.BusinessNumber   = billing.Vendor_BusinessNumber__c;
        Vendor.Name             = billing.Vendor_Name__c;
        Vendor.CEO              = billing.Vendor_CEO__c;
        Vendor.Department       = billing.Vendor_Department__c;
        Vendor.Manager          = billing.Vendor_Manager__c;
        Vendor.TEL              = billing.Vendor_TEL__c;
        Vendor.Email            = billing.Vendor_Email__c;
        Vendor.Address          = billing.Vendor_Address__c;
        Vendor.Industry         = billing.Vendor_Industry__c;
        Vendor.PlaceNumber      = billing.Vendor_PlaceNumber__c;

        wrapper.Vendor			= Vendor;

        ClientWrapper 	Client	= new ClientWrapper();
        Client.BusinessNumber   = billing.Client_BusinessNumber__c;
        Client.Name             = billing.Client_Name__c;
        Client.CEO              = billing.Client_CEO__c;
        Client.Department       = billing.Client_Department__c;
        Client.Manager          = billing.Client_Manager__c;
        Client.TEL              = billing.Client_TEL__c;
        Client.Email            = billing.Client_Email__c;
        Client.Address          = billing.Client_Address__c;
        Client.Industry         = billing.Client_Industry__c;
        Client.PlaceNumber      = billing.Client_PlaceNumber__c;

        wrapper.Client			= Client;

        wrapper.AmendCode       = billing.AmendCode__c;
        wrapper.Description1    = billing.Description1__c;
        wrapper.Description2    = billing.Description2__c;
        wrapper.Description3    = billing.Description3__c;
        wrapper.ReceiptOption   = billing.ReceiptOption__c;

        wrapper.TotAmount       = isMinus == true ? billing.TotAmount__c * -1 : billing.TotAmount__c;
        wrapper.TotTax          = isMinus == true ? billing.TotTax__c * -1  : billing.TotTax__c;
        wrapper.TotCost         = isMinus == true ? billing.TotCost__c * -1 : billing.TotCost__c;

        if(billing.bdIDS__c != null){
            List<String> bdIsList = billing.bdIDS__c.split(',');
            wrapper.bdIDS         = bdIsList;
        }

        wrapper.costType        = billing.costType__c == 'GC_AC_S' ? 'GC_M_AC_T':billing.costType__c == 'AC'?'AC_O_M':billing.costType__c == 'MC'? 'MC_O_M':billing.costType__c == 'GC_AC_M'?'GC_M_AC_M':billing.costType__c;
        wrapper.customerType    = billing.customerType__c;
        wrapper.RequestDate     = billing.RequestDate__c;
        wrapper.RequestMonth    = billing.RequestMonth__c;
        wrapper.RequestDay      = billing.RequestDay__c;

        List<BillingDetailWrapper> BillingDetailWrapperList = new List<BillingDetailWrapper>();
        for(SmartBill_Billing_Details__c billingDetaile : billingDetaileList){
            BillingDetailWrapper billingDetailWrapper = new BillingDetailWrapper();
            billingDetailWrapper.Name                   = billingDetaile.Name__c;
            billingDetailWrapper.ItemName               = billingDetaile.ItemName__c;
            billingDetailWrapper.InvoiceDescription     = billingDetaile.InvoiceDescription__c;
            billingDetailWrapper.CommissionForBilling   = isMinus == true ? billingDetaile.CommissionForBilling__c * -1 : billingDetaile.CommissionForBilling__c;
            billingDetailWrapper.Tax                    = isMinus == true ? billingDetaile.Tax__c * -1 : billingDetaile.Tax__c;
            BillingDetailWrapperList.add(billingDetailWrapper);
        }

        wrapper.BillingDetails = BillingDetailWrapperList;

        if(!String.isEmpty(wrapper.AmendCode)){
            String value = '';
            if(wrapper.AmendCode == '01')      value = '기재사항의 착오·정정';
            else if(wrapper.AmendCode == '02') value = '공급가액 변동';
            else if(wrapper.AmendCode == '03') value = '환입';
            else if(wrapper.AmendCode == '04') value = '계약의 해제';
            else if(wrapper.AmendCode == '05') value = '내국신용장 사후 개설';
            else if(wrapper.AmendCode == '06') value = '착오에 의한 이중발생';
            wrapper.AmendTxt = value;
        }

        return wrapper;
    }

    @AuraEnabled
    public Static BillingSendWrapper getReSendWrapper(String SmartBillingNumber){
        Map<String, Object> resultMap = new Map<String, Object>();

        SmartBill_Billing__c billing = [SELECT Id, billingType__c, Vendor_BusinessNumber__c, Vendor_Name__c, Vendor_CEO__c, Vendor_Department__c, Vendor_Manager__c, Vendor_TEL__c, Vendor_Email__c, Vendor_PlaceNumber__c,
                                                Vendor_Address__c, Client_BusinessNumber__c, Client_Name__c , Client_CEO__c , Client_Department__c , Client_Manager__c , Client_TEL__c , Client_Email__c , Client_PlaceNumber__c,
                                                Client_Address__c , AmendCode__c, Description1__c, Description2__c, Description3__c, ReceiptOption__c, TotAmount__c, TotTax__c, TotCost__c, costType__c,
                                                customerType__c, RequestMonth__c, RequestDay__c, bdIDS__c, ConversationId__c, Vendor_Industry__c, Client_Industry__c, Email__c, Email2__c, Manager__c, Manager2__c, isMinus__c,
                                                GroupM_Address__c, GroupM_BusinessNumber__c, GroupM_Industry__c, GroupM_IndustryDetail__c, GroupM_Manager__c, GroupM_Name__c, GroupM_PlaceNumber__c, RequestDate__c
                                        FROM SmartBill_Billing__c
                                        WHERE Name = :SmartBillingNumber][0];
        System.debug(billing);
        List<SmartBill_Billing_Details__c> billingDetaileList = [SELECT Id, Name__c, ItemName__c, InvoiceDescription__c, CommissionForBilling__c, Tax__c
                                                                    FROM SmartBill_Billing_Details__c
                                                                    WHERE SmartBill_Billing__c = :billing.Id];
        System.debug(billingDetaileList);
        return convertToWrapper(billing, billingDetaileList, false);
    }

    @AuraEnabled
    public Static Map<String, Object> getDetailInfo(String costType, List<BillingDetail__c> bdList, String billingType){
        System.debug('costType : ' + costType);
        System.debug('billingType : ' + billingType);
        System.debug('bdList : ' + bdList);
        Set<String> bdIdSet = new Set<String>();
        Set<String> OriginalIssueIDSet = new Set<String>();
        String OriginalIssueID = '';

        for(BillingDetail__c billingDetail : bdList){
            bdIdSet.add(billingDetail.Id);
            if(billingType != 'Consignment'){
                if(costType == 'AC_O_M' || costType == 'AC_O_T' || costType == 'G_AC_O_M' || costType == 'G_AC_O_T'){
                    if(billingDetail.IsACBillingFinal__c && String.isNotEmpty(billingDetail.ACBillingNumberFinal__c)) {
                        OriginalIssueID = billingDetail.ACBillingNumberFinal__c;
                    }
                    else if(String.isNotEmpty(billingDetail.ACBillingNumber__c)) {
                        OriginalIssueID = billingDetail.ACBillingNumber__c;
                    }
                }
                else if(costType == 'MC_O_M' || costType == 'G_MC_O_M'){
                    if(billingDetail.IsMCBillingFinal__c && String.isNotEmpty(billingDetail.MCBillingNumberFinal__c)) OriginalIssueID = billingDetail.MCBillingNumberFinal__c;
                    else if(String.isNotEmpty(billingDetail.MCBillingNumber__c)) OriginalIssueID = billingDetail.MCBillingNumber__c;
                }
                else if(costType == 'GC_O_M' || CostType == 'GC_O_T' || costType == 'G_GC_O_M' || costType == 'G_GC_O_T' ||
                        CostType == 'GC_AC_T' || CostType == 'G_GC_AC_T' || 
                        costType == 'GC_M_AC_M' || costType == 'GC_T_AC_T' || costType == 'GC_M_AC_T' || costType == 'GC_AC_CN_T' || 
                        costType == 'G_GC_M_AC_M' || costType == 'G_GC_T_AC_T' || costType == 'G_GC_M_AC_T' || costType == 'G_GC_AC_CN_T' || 
                        costType == 'PNG'){

                    if(billingDetail.IsGCBillingFinal__c && String.isNotEmpty(billingDetail.GCBillingNumberFinal__c)) {
                        OriginalIssueID = billingDetail.GCBillingNumberFinal__c;
                    }
                    else if(billingDetail.IsACBillingFinal__c && String.isNotEmpty(billingDetail.ACBillingNumberFinal__c)) {
                        OriginalIssueID = billingDetail.ACBillingNumberFinal__c;
                    }
                    else if(String.isNotEmpty(billingDetail.GCBillingNumber__c)) {
                        OriginalIssueID = billingDetail.GCBillingNumber__c;
                    }
                    else if(String.isNotEmpty(billingDetail.ACBillingNumber__c )) {
                        OriginalIssueID = billingDetail.ACBillingNumber__c ;
                    }
                }
            }else{
                if(billingDetail.IsGCBillingFinal__c && String.isNotEmpty(billingDetail.GCBillingNumberFinal__c)) {
                    OriginalIssueID = billingDetail.GCBillingNumberFinal__c;
                }else if(String.isNotEmpty(billingDetail.GCBillingNumber__c)) {
                    OriginalIssueID = billingDetail.GCBillingNumber__c;
                }
            }
            if(String.isNotEmpty(OriginalIssueID)) OriginalIssueIDSet.add(OriginalIssueID);
        }
        System.debug('OriginalIssueIDSet : ' + OriginalIssueIDSet);

        List<BillingDetail__c> bdOtherList	= [SELECT ID, Name, FM_Client__c, FM_Vendor__c, Tax__c, InvoiceDescription__c, BillingCost__c, MediaCommissionForBilling__c, AgencyCommissionForBilling__c,
                                                ACBillingNumber__c, MCBillingNumber__c, GCBillingNumber__c, PO_Number__c, Billing__r.Name, Billing__r.PO_Number__c, MediaPlanDetail__r.Client_Name__c, MediaPlanDetail__r.Product_Name__c, MediaPlanDetail__r.Media_Type__c,
                                                IsACBillingFinal__c, IsMCBillingFinal__c, IsGCBillingFinal__c, BillDescription1__c, BillDescription2__c, BillDescription3__c, BillDescription4__c,
                                                ACBillingNumberFinal__c, MCBillingNumberFinal__c, GCBillingNumberFinal__c, Billing__r.Campaign__r.RecordType.Name, Agency_commission_narration__c, Media_cost_narration__c,
                                                ACBillingType__c, MCBillingType__c, GCBillingType__c, ACConversationID__c, MCConversationID__c, GCConversationID__c, Line_Number__c,
                                                ACCustomerType__c, MCCustomerType__c, GCCustomerType__c, DeadlineDate__c, ACCustomerTypeFinal__c, MCCustomerTypeFinal__c, GCCustomerTypeFinal__c, ACBillingTypeFinal__c,
                                                MCBillingTypeFinal__c, GCBillingTypeFinal__c, ACConversationIDFinal__c, MCConversationIDFinal__c, GCConversationIDFinal__c, 
                                                Billing__r.TaxBillContactName1__c, Billing__r.TaxBillContactEmail1__c, Billing__r.TaxBillContactName2__c, Billing__r.TaxBillContactEmail2__c, Billing__r.InvoiceProduct__c, Billing__r.Campaign__r.Product__r.Name,
                                                Billing__r.Invoice_Date__c, Billing__r.BillingClient__r.Name, MediaPlan__r.MediaSubtype__c, MediaPlanDetail__r.Vendor__r.Tax__c, Credit_Note__c, Credit_Note_tax__c, PNG_Remark__c,
                                                Cost_Type__c, Cost_Type_Final__c, AC_Cost_Type__c, AC_Cost_Type_Final__c, MC_Cost_Type__c, MC_Cost_Type_Final__c
                                                FROM BillingDetail__c
                                                WHERE (ACBillingNumberFinal__c IN :OriginalIssueIDSet OR ACBillingNumber__c IN :OriginalIssueIDSet)
                                                OR (MCBillingNumberFinal__c IN :OriginalIssueIDSet OR MCBillingNumber__c IN :OriginalIssueIDSet)
                                                OR (GCBillingNumberFinal__c IN :OriginalIssueIDSet OR GCBillingNumber__c IN :OriginalIssueIDSet)];
        System.debug('bdOtherList : ' + bdOtherList);

        for(BillingDetail__c billingDetail : bdOtherList){
            if(!bdIdSet.contains(billingDetail.Id)) bdList.add(billingDetail);
        }
        System.debug('bdList : ' + bdList);


        return new Map<String, Object>{
            'OriginalIssueIDSet' => OriginalIssueIDSet,
            'bdList'             => bdList
        };
    }

    @AuraEnabled
    public static Map<String, String> getBillingStatus(String bdIDS, String costType){
        List<BillingDetail__c> bdList = [SELECT ID, Name, FM_Client__c, Billing__r.Status__c, FM_Vendor__c, Tax__c, InvoiceDescription__c, BillingCost__c, MediaCommissionForBilling__c, AgencyCommissionForBilling__c,
                                            ACBillingNumber__c, MCBillingNumber__c, GCBillingNumber__c, PO_Number__c, Billing__r.Name, Billing__r.PO_Number__c, MediaPlanDetail__r.Client_Name__c,
                                            MediaPlanDetail__r.Product_Name__c, MediaPlanDetail__r.Media_Type__c, IsACBillingFinal__c, IsMCBillingFinal__c, IsGCBillingFinal__c,
                                            ACBillingNumberFinal__c, MCBillingNumberFinal__c, GCBillingNumberFinal__c, Billing__r.Campaign__r.RecordType.Name, Agency_commission_narration__c, Media_cost_narration__c,
                                            ACBillingType__c, MCBillingType__c, GCBillingType__c, ACConversationID__c, MCConversationID__c, GCConversationID__c, MediaPlan__r.MediaSubtype__c,
                                            ACCustomerType__c, MCCustomerType__c, GCCustomerType__c, DeadlineDate__c, ACCustomerTypeFinal__c, MCCustomerTypeFinal__c, GCCustomerTypeFinal__c, ACBillingTypeFinal__c,
                                            MCBillingTypeFinal__c, GCBillingTypeFinal__c, ACConversationIDFinal__c, MCConversationIDFinal__c, GCConversationIDFinal__c, MediaPlanDetail__r.Vendor__r.Tax__c,
                                            Billing__r.TaxBillContactName1__c, Billing__r.TaxBillContactEmail1__c, Billing__r.TaxBillContactName2__c, Billing__r.TaxBillContactEmail2__c
                                        FROM BillingDetail__c WHERE Id =:bdIds LIMIT 1];
        System.debug('bdIDS:::' + bdIDS);
        System.debug('costType:::' + costType);

        Map<String, String> statusTarget = new Map<String, String>();
        String OriginalIssueID = '';

        for(BillingDetail__c billingDetail : bdList){
            if(costType == 'AC_O_M' || costType == 'AC_O_T' || costType == 'G_AC_O_M' || costType == 'G_AC_O_T'){
                // if(billingDetail.IsACBillingFinal__c && String.isNotEmpty(billingDetail.ACBillingNumberFinal__c)) {
                //     OriginalIssueID = billingDetail.ACBillingNumberFinal__c;
                // }
                if(String.isNotEmpty(billingDetail.ACBillingNumber__c)) {
                    OriginalIssueID = billingDetail.ACBillingNumber__c;
                }
            }
            else if(costType == 'MC_O_M' || costType == 'G_MC_O_M'){
                // if(billingDetail.IsMCBillingFinal__c && String.isNotEmpty(billingDetail.MCBillingNumberFinal__c)) OriginalIssueID = billingDetail.MCBillingNumberFinal__c;
                if(String.isNotEmpty(billingDetail.MCBillingNumber__c)) OriginalIssueID = billingDetail.MCBillingNumber__c;
            }
            else if(costType == 'GC_O_M' || CostType == 'GC_O_T' || costType == 'G_GC_O_M' || costType == 'G_GC_O_T' ||
                    costType == 'GC_AC_T' || costType == 'G_GC_AC_T' || 
                    costType == 'GC_M_AC_M' || costType == 'GC_T_AC_T' || costType == 'GC_M_AC_T' || costType == 'GC_AC_CN_T' || 
                    costType == 'G_GC_M_AC_M' || costType == 'G_GC_T_AC_T' || costType == 'G_GC_M_AC_T' || costType == 'G_GC_AC_CN_T' || 
                    costType == 'PNG'){
                // if(billingDetail.IsGCBillingFinal__c && String.isNotEmpty(billingDetail.GCBillingNumberFinal__c)) {
                //     OriginalIssueID = billingDetail.GCBillingNumberFinal__c;
                // }
                // else if(billingDetail.IsACBillingFinal__c && String.isNotEmpty(billingDetail.ACBillingNumberFinal__c)) {
                //     OriginalIssueID = billingDetail.ACBillingNumberFinal__c;
                // }
                if(String.isNotEmpty(billingDetail.GCBillingNumber__c)) {
                    OriginalIssueID = billingDetail.GCBillingNumber__c;
                }
                else if(String.isNotEmpty(billingDetail.ACBillingNumber__c )) {
                    OriginalIssueID = billingDetail.ACBillingNumber__c ;
                }
            }
        }

        if(bdList.size()>0){
            statusTarget.put('StatusValue', bdList[0].Billing__r.Status__c);
            statusTarget.put('IssuedId', OriginalIssueID);
        }
        return statusTarget;
    }

    public Static ClientWrapper getLVMHClient(String clientId, ClientWrapper cWrapper){
        Client__c clientTemp = [SELECT ID, Client_Code__c, Master_Client_Code__c FROM Client__c WHERE ID =: clientId];
        if(String.isNotEmpty(clientTemp.Master_Client_Code__c)){
            String masterClientCode = clientTemp.Master_Client_Code__c;
            // Master Client
            Client__c client = [SELECT ID, Business_Registration_No__c, Name, CEO__c, PersoninchargeDepartmentTitle__c, Tel__c,
                                        Person_in_charge_Name__c, Person_in_charge_Name2__c, Person_in_charge_Email__c, Person_in_charge_Email2__c,
                                        Address__c, Business_type__c, Sectors__c, Client_Code__c
                                FROM Client__c WHERE Client_Code__c =: masterClientCode];

            cWrapper.BusinessNumber			= formatedBusinessNum(client.Business_Registration_No__c);
            cWrapper.Name					= client.Name;
            cWrapper.CEO					= client.CEO__c;
            cWrapper.Manager				= client.Person_in_charge_Name__c;
            cWrapper.TEL					= client.Tel__c;
            cWrapper.Email					= client.Person_in_charge_Email__c;
            cWrapper.Address				= client.Address__c;
            cWrapper.Department				= client.Business_type__c;
            cWrapper.Industry				= client.Sectors__c;
        }
        return cWrapper;
    }

    public Static VendorWrapper getGroupMVendor(String vendorId, VendorWrapper vWrapper){
        Vendor__c vendorTemp = [SELECT ID, Master_Vendor_Code__c FROM Vendor__c WHERE ID =: vendorId];
        if(String.isNotEmpty(vendorTemp.Master_Vendor_Code__c)){
            String masterVendorCode = vendorTemp.Master_Vendor_Code__c;
            // GroupM Information
            Vendor__c vendor = [SELECT ID, Business_Registration_No__c, Name, CEO__c, Person_in_charge_Name__c, Person_in_charge_Tel__c, Person_in_charge_Email__c, Address__c, Business_type__c, Sectors__c
                                FROM Vendor__c WHERE Vendor_Code__c =: masterVendorCode];

            vWrapper.BusinessNumber			= formatedBusinessNum(vendor.Business_Registration_No__c);
            vWrapper.Name					= vendor.Name;
            vWrapper.CEO					= vendor.CEO__c;
            vWrapper.Manager				= vendor.Person_in_charge_Name__c;
            vWrapper.TEL					= vendor.Person_in_charge_Tel__c;
            vWrapper.Email					= vendor.Person_in_charge_Email__c;
            vWrapper.Address				= vendor.Address__c;
            vWrapper.Department				= vendor.Business_type__c;
            vWrapper.Industry				= vendor.Sectors__c;
        }
        return vWrapper;
    }

    @auraEnabled
    public static String confirmationOfCancellation(String issueId){

        List<SmartBill_Info__c> sbiList = [SELECT Id, Billing_Detail__c, NTS_SEND_STATUS__c, DOC_STATUS__c FROM SmartBill_Info__c WHERE ISSUE_ID__c =:issueId];

        System.debug('sbiList::: ' + sbiList);
        if(sbiList.size() > 0){
            String value = '';
            if(sbiList[0].DOC_STATUS__c == '수신미승인' && sbiList[0].NTS_SEND_STATUS__c == '미전송'){
                // || (sbiList[0].DOC_STATUS__c == '수신거부' && sbiList[0].NTS_SEND_STATUS__c == '미전송')
                value = 'SUCCESS';
            }else if(sbiList[0].DOC_STATUS__c == '취소완료'){
                value = 'alreadyCancel';
            }else{
                value = 'Fail';
            }
            System.debug('value::: ' + value);
            return value;
        }else{
            // return 'null';
            return 'SUCCESS';
        }
    }

    /**
    * @description
    * @author geonsang.park@sobetec.com | 04-30-2024
    * @return List<contactWrapper>
    * getPreviewData 를 통해서 가져온 BillingDetail의 정보를 통하여
    * Client와 Product의 Finance Contact의 정보를 내보냄
    **/
    @auraEnabled
    public static List<contactWrapper> getContactList(List<String> bdIDS){
        List<BillingDetail__c> bdList = [SELECT Id,
                                                MediaPlan__r.Campaign__r.Product__r.Person_in_charge_Name__c,MediaPlan__r.Campaign__r.Product__r.Person_in_charge_Email__c,
                                                MediaPlan__r.Campaign__r.Product__r.Person_in_charge_Name2__c,MediaPlan__r.Campaign__r.Product__r.Person_in_charge_Email2__c,
                                                MediaPlan__r.Client__r.Person_in_charge_Name__c,MediaPlan__r.Client__r.Person_in_charge_Email__c, MediaPlan__r.MediaSubtype__c,
                                                MediaPlan__r.Client__r.Person_in_charge_Name2__c,MediaPlan__r.Client__r.Person_in_charge_Email2__c,
                                                Billing__r.Product__r.Id, Billing__r.BillingClient__r.Id
                                        FROM BillingDetail__c
                                        WHERE Id IN :bdIDS];

        System.debug('bdIDS::: ' + bdIDS);
        System.debug('bdList::: ' + bdList);
        List<Contact> proConList = [SELECT Id, Name, Email, Product__r.Id FROM Contact WHERE Product__r.Id =:bdList[0].Billing__r.Product__r.Id];
        List<Contact> clientConList = [SELECT Id, Name, Email, Client__r.Id FROM Contact WHERE Client__r.Id =:bdList[0].Billing__r.BillingClient__r.Id];
        List<contactWrapper> cwList = new List<contactWrapper>();
        if(proConList.size() > 0){
            for(Contact con : proConList){
                if(con.Email != null){
                    contactWrapper cw = new contactWrapper();
                    cw.manager = con.Name;
                    cw.email = con.Email;
                    cwList.add(cw);
                }
            }
        }
        if(clientConList.size() > 0){
            for(Contact con : clientConList){
                if(con.Email != null){
                    contactWrapper cw = new contactWrapper();
                    cw.manager = con.Name;
                    cw.email = con.Email;
                    cwList.add(cw);
                }
            }
        }
        if(String.isNotEmpty(bdList[0].MediaPlan__r.Campaign__r.Product__r.Person_in_charge_Email__c)){
            contactWrapper cw = new contactWrapper();
            cw.manager = bdList[0].MediaPlan__r.Campaign__r.Product__r.Person_in_charge_Name__c == null ? '' : bdList[0].MediaPlan__r.Campaign__r.Product__r.Person_in_charge_Name__c;
            cw.email = bdList[0].MediaPlan__r.Campaign__r.Product__r.Person_in_charge_Email__c == null ? '' : bdList[0].MediaPlan__r.Campaign__r.Product__r.Person_in_charge_Email__c;
            cwList.add(cw);
        }
        if(String.isNotEmpty(bdList[0].MediaPlan__r.Campaign__r.Product__r.Person_in_charge_Email2__c)){
            contactWrapper cw = new contactWrapper();
            cw.manager = bdList[0].MediaPlan__r.Campaign__r.Product__r.Person_in_charge_Name2__c == null ? '' : bdList[0].MediaPlan__r.Campaign__r.Product__r.Person_in_charge_Name2__c;
            cw.email = bdList[0].MediaPlan__r.Campaign__r.Product__r.Person_in_charge_Email2__c == null ? '' : bdList[0].MediaPlan__r.Campaign__r.Product__r.Person_in_charge_Email2__c;
            cwList.add(cw);
        }
        if(String.isNotEmpty(bdList[0].MediaPlan__r.Client__r.Person_in_charge_Email__c)){
            contactWrapper cw = new contactWrapper();
            cw.manager = bdList[0].MediaPlan__r.Client__r.Person_in_charge_Name__c == null ? '' : bdList[0].MediaPlan__r.Client__r.Person_in_charge_Name__c;
            cw.email = bdList[0].MediaPlan__r.Client__r.Person_in_charge_Email__c == null ? '' : bdList[0].MediaPlan__r.Client__r.Person_in_charge_Email__c;
            cwList.add(cw);
        }
        if(String.isNotEmpty(bdList[0].MediaPlan__r.Client__r.Person_in_charge_Email2__c)){
            contactWrapper cw = new contactWrapper();
            cw.manager = bdList[0].MediaPlan__r.Client__r.Person_in_charge_Name2__c == null ? '' : bdList[0].MediaPlan__r.Client__r.Person_in_charge_Name2__c;
            cw.email = bdList[0].MediaPlan__r.Client__r.Person_in_charge_Email2__c == null ? '' : bdList[0].MediaPlan__r.Client__r.Person_in_charge_Email2__c;
            cwList.add(cw);
        }


        System.debug('cwList::: ' + cwList);

        return cwList;
    }

    private static List<BillingDetailWrapper> CreatePNGWrapper(List<BillingDetail__c> bdList, Datetime convertDateTime){
        List<BillingDetailWrapper> bdWrapperList = new List<BillingDetailWrapper>();
        Decimal mediaCostTotal = 0;
        Decimal agencyCommTotal = 0;
        Decimal amecFeeTotal = 0;
        Decimal coupangFeeTotal = 0;
        Decimal employeeFeeTotal = 0;
        Decimal blockFeeTotal = 0;
        String mediaCostItemName = '';
        String acItemName = '';
        String amecFeeItemName = '';
        String coupangFeeItemName = '';
        String employeeFeeItemName = '';
        String blockFeeItemName = '';
        String mediaCostName = '';
        String acName = '';    
        String amecFeeName = '';    
        String coupangFeeName = '';    
        String employeeFeeName = '';    
        String blockFeeName = '';    
        String mediaCostIds = '';
        String acAmountIds = '';
        String amecFeeIds = '';
        String coupangFeeIds = '';
        String empFeeIds = '';
        String blockFeeIds = '';
        String mediaCostInvoiceDescription = '';
        String acAmountInvoiceDescription = '';
        String amecFeeInvoiceDescription = '';
        String coupangFeeInvoiceDescription = '';
        String employeeFeeInvoiceDescription = '';
        String blockFeeInvoiceDescription = '';
        Decimal tax = 0;
        Decimal acTax = 0;
        Decimal amecFeeTax = 0;
        Decimal coupangFeeTax = 0;
        Decimal empFeeTax = 0;
        Decimal blockFeeTax = 0;
        BillingDetailWrapper mediaCostWrapper = new BillingDetailWrapper();
        BillingDetailWrapper acAmountWrapper = new BillingDetailWrapper();
        BillingDetailWrapper amecFeeWrapper = new BillingDetailWrapper();
        BillingDetailWrapper coupangFeeWrapper = new BillingDetailWrapper();
        BillingDetailWrapper employeeFeeWrapper = new BillingDetailWrapper();
        BillingDetailWrapper blockFeeWrapper = new BillingDetailWrapper();
        Set<String> gcNarSet = new Set<String>();
        Set<String> acNarSet = new Set<String>();
        Set<String> amecNarSet = new Set<String>();
        Set<String> copNarSet = new Set<String>();
        Set<String> empNarSet = new Set<String>();
        Set<String> blockNarSet = new Set<String>();
        for(BillingDetail__c obj : bdList){
            Decimal mediaCost = 0;
            Decimal agencyComm = 0;
            String pngRemark = obj.PNG_Remark__c;
            String converDate = convertDateTime != null ? convertDateTime.format('MMM. yy') : Datetime.now().format('MMM. yy');
            if(!obj.Credit_Note__c){
                mediaCost = obj.BillingCost__c;
                agencyComm = obj.AgencyCommissionForBilling__c;                            
                // mediaCostName += (obj.Name + ',');
            }else{
                if(obj.Credit_Note_Tax__c){
                    mediaCost = obj.BillingCost__c;
                    agencyComm = obj.AgencyCommissionForBilling__c;                                
                    // mediaCostName += (obj.Name + ',');
                }
            }
            if(mediaCost == null) mediaCost = 0;
            if(agencyComm == null) agencyComm = 0;
            String prdName     = String.isEmpty(obj.Billing__r.InvoiceProduct__c) ? obj.Billing__r.Campaign__r.Product__r.Name : obj.Billing__r.InvoiceProduct__c;
            String itemName = '';
            if(Test.isRunningTest()){
                itemName    = obj.MediaPlanDetail__r.Client_Name__c + ' ' + obj.MediaPlanDetail__r.Product_Name__c + ' ' + obj.MediaPlanDetail__r.Media_Type__c;
            }else{
                itemName    = obj.Billing__r.BillingClient__r.Name.contains('엘브이엠') ? prdName:obj.MediaPlanDetail__r.Client_Name__c; //obj.MediaPlanDetail__r.Client_Name__c + ' ' + obj.MediaPlanDetail__r.Product_Name__c + ' ' + obj.MediaPlanDetail__r.Media_Type__c;
            }
            mediaCostItemName = itemName + ' Media Cost for  ' + converDate;
            acItemName = itemName + ' Agency Commission for  ' + converDate;                        
            amecFeeItemName = itemName + ' AMEC fee for  ' + converDate;
            coupangFeeItemName = itemName + ' Coupang Fee for  ' + converDate;
            employeeFeeItemName = itemName + ' employee fee for ' + converDate;
            blockFeeItemName = itemName + ' G&O Block Fee ' + converDate;
            
            if(obj.MediaPlan__r.MediaSubtype__c == 'Penalty' || obj.MediaPlan__r.MediaSubtype__c == 'Media Incentive'){
                tax += 0;
                acTax += 0;
                amecFeeTax += 0;
                coupangFeeTax += 0;
                empFeeTax += 0;
                blockFeeTax += 0;
            }else{
                if(pngRemark != null){                    
                    if(pngRemark.toLowerCase().contains('amec')) amecFeeTax += ((mediaCost * (obj.Tax__c/100)).setScale(0, RoundingMode.HALF_UP) + (agencyComm * (obj.Tax__c/100)).setScale(0, RoundingMode.HALF_UP));
                    else if(pngRemark.toLowerCase().contains('coupang')) coupangFeeTax += ((mediaCost * (obj.Tax__c/100)).setScale(0, RoundingMode.HALF_UP) + (agencyComm * (obj.Tax__c/100)).setScale(0, RoundingMode.HALF_UP));
                    else if(pngRemark.toLowerCase().contains('employee')) empFeeTax += ((mediaCost * (obj.Tax__c/100)).setScale(0, RoundingMode.HALF_UP) + (agencyComm * (obj.Tax__c/100)).setScale(0, RoundingMode.HALF_UP));
                    else if(pngRemark.toLowerCase().contains('block')) blockFeeTax += ((mediaCost * (obj.Tax__c/100)).setScale(0, RoundingMode.HALF_UP) + (agencyComm * (obj.Tax__c/100)).setScale(0, RoundingMode.HALF_UP));
                    else{
                        tax += (mediaCost * (obj.Tax__c/100)).setScale(0, RoundingMode.HALF_UP);
                        acTax += (agencyComm * (obj.Tax__c/100)).setScale(0, RoundingMode.HALF_UP);
                    }
                }else{
                    tax += (mediaCost * (obj.Tax__c/100)).setScale(0, RoundingMode.HALF_UP);
                    acTax += (agencyComm * (obj.Tax__c/100)).setScale(0, RoundingMode.HALF_UP);
                }
                
            }
            Decimal feeTotal = mediaCost + agencyComm;
            
            
            if(pngRemark != null){
                if(pngRemark.toLowerCase().contains('amec')){
                    amecFeeTotal += (mediaCost + agencyComm);
                    if(pngRemark.equals(obj.Agency_commission_narration__c)){
                        if(obj.Agency_commission_narration__c != null)amecNarSet.add(obj.Agency_commission_narration__c);
                        if(obj.Agency_commission_narration__c == null)amecNarSet.add('blank');
                    }
                    if(feeTotal != 0)amecFeeIds += obj.Id + ',';
                    if(feeTotal != 0)amecFeeName += obj.Name + ',';
                    if(feeTotal != 0)amecFeeInvoiceDescription = obj.BillDescription4__c != null ? obj.BillDescription4__c + ', ' : '';
                }else if(pngRemark.toLowerCase().contains('coupang')){
                    coupangFeeTotal += (mediaCost + agencyComm);
                    if(pngRemark.equals(obj.Agency_commission_narration__c)){
                        if(obj.Agency_commission_narration__c != null)copNarSet.add(obj.Agency_commission_narration__c);
                        if(obj.Agency_commission_narration__c == null)copNarSet.add('blank');
                    }
                    if(feeTotal != 0)coupangFeeIds += obj.Id + ',';
                    if(feeTotal != 0)coupangFeeName += obj.Name + ',';
                    if(feeTotal != 0)coupangFeeInvoiceDescription = obj.BillDescription4__c != null ? obj.BillDescription4__c + ', ' : '';
                }else if(pngRemark.toLowerCase().contains('employee')){
                    employeeFeeTotal += (mediaCost + agencyComm);
                    if(pngRemark.equals(obj.Agency_commission_narration__c)){
                        if(obj.Agency_commission_narration__c != null)empNarSet.add(obj.Agency_commission_narration__c);
                        if(obj.Agency_commission_narration__c == null)empNarSet.add('blank');
                    }
                    if(feeTotal != 0)empFeeIds += obj.Id + ',';
                    if(feeTotal != 0)employeeFeeName += obj.Name + ',';
                    if(feeTotal != 0)employeeFeeInvoiceDescription = obj.BillDescription4__c != null ? obj.BillDescription4__c + ', ' : '';
                }else if(pngRemark.toLowerCase().contains('block')){
                    blockFeeTotal += (mediaCost + agencyComm);
                    if(pngRemark.equals(obj.Agency_commission_narration__c)){
                        if(obj.Agency_commission_narration__c != null)blockNarSet.add(obj.Agency_commission_narration__c);
                        if(obj.Agency_commission_narration__c == null)blockNarSet.add('blank');
                    }
                    if(feeTotal != 0)blockFeeIds += obj.Id + ',';
                    if(feeTotal != 0)blockFeeName += obj.Name + ',';
                    if(feeTotal != 0)blockFeeInvoiceDescription = obj.BillDescription4__c != null ? obj.BillDescription4__c + ', ' : '';
                }else{
                    mediaCostTotal += mediaCost;
                    agencyCommTotal += agencyComm;
                    if(obj.Agency_commission_narration__c != null)acNarSet.add(obj.Agency_commission_narration__c);
                    if(obj.Agency_commission_narration__c == null)acNarSet.add('blank');
                    if(obj.Media_cost_narration__c != null)gcNarSet.add(obj.Media_cost_narration__c);
                    if(obj.Media_cost_narration__c == null)gcNarSet.add('blank');
                    if(mediaCost != 0)mediaCostIds += obj.Id + ',';
                    if(agencyComm != 0)acAmountIds += obj.Id + ',';
                    if(mediaCost != 0)mediaCostName += obj.Name + ',';
                    if(agencyComm != 0)acName += obj.Name + ',';
                    if(mediaCost != 0)mediaCostInvoiceDescription = obj.BillDescription4__c != null ? obj.BillDescription4__c + ', ' : '';
                    if(agencyComm != 0)acAmountInvoiceDescription = obj.BillDescription4__c != null ? obj.BillDescription4__c + ', ' : '';
                }
            }else{
                mediaCostTotal += mediaCost;
                agencyCommTotal += agencyComm;
                if(mediaCost != 0)mediaCostIds += obj.Id + ',';
                if(agencyComm != 0)acAmountIds += obj.Id + ',';
                if(mediaCost != 0)mediaCostName += obj.Name + ',';
                if(agencyComm != 0)acName += obj.Name + ',';
                if(mediaCost != 0)mediaCostInvoiceDescription = obj.BillDescription4__c != null ? obj.BillDescription4__c + ', ' : '';
                if(agencyComm != 0)acAmountInvoiceDescription = obj.BillDescription4__c != null ? obj.BillDescription4__c + ', ' : '';
            }
            
            

        }
        if(!String.isEmpty(mediaCostName) && mediaCostName.contains(',')){
            mediaCostName = mediaCostName.substring(0, mediaCostName.length()-1);
        }
        if(!String.isEmpty(acName) && acName.contains(',')){
            acName = acName.substring(0, acName.length()-1);
        }
        if(!String.isEmpty(amecFeeName) && amecFeeName.contains(',')){
            amecFeeName = amecFeeName.substring(0, amecFeeName.length()-1);
        }
        if(!String.isEmpty(coupangFeeName) && coupangFeeName.contains(',')){
            coupangFeeName = coupangFeeName.substring(0, coupangFeeName.length()-1);
        }
        if(!String.isEmpty(employeeFeeName) && employeeFeeName.contains(',')){
            employeeFeeName = employeeFeeName.substring(0, employeeFeeName.length()-1);
        }
        if(!String.isEmpty(blockFeeName) && blockFeeName.contains(',')){
            blockFeeName = blockFeeName.substring(0, blockFeeName.length()-1);
        }
        String billDesc4 = bdList[0].PO_Number__c != null ? bdList[0].PO_Number__c: '';
        mediaCostInvoiceDescription = billDesc4 != '' ? billDesc4 + ', ' + mediaCostInvoiceDescription : mediaCostInvoiceDescription;
        acAmountInvoiceDescription = billDesc4 != '' ? billDesc4 + ', ' + acAmountInvoiceDescription : acAmountInvoiceDescription;
        amecFeeInvoiceDescription = billDesc4 != '' ? billDesc4 + ', ' + amecFeeInvoiceDescription : amecFeeInvoiceDescription;
        coupangFeeInvoiceDescription = billDesc4 != '' ? billDesc4 + ', ' + coupangFeeInvoiceDescription : coupangFeeInvoiceDescription;
        employeeFeeInvoiceDescription = billDesc4 != '' ? billDesc4 + ', ' + employeeFeeInvoiceDescription : employeeFeeInvoiceDescription;
        blockFeeInvoiceDescription = billDesc4 != '' ? billDesc4 + ', ' + blockFeeInvoiceDescription : blockFeeInvoiceDescription;
        
        String gcNar = '';
        if(gcNarSet.size() == 1){
            for(String gc : gcNarSet){
                if(gc != 'blank'){
                    gcNar = gc;
                }
            }
            if(gcNar != ''){
                mediaCostItemName = gcNar;
            }
        }

        mediaCostWrapper.Id = mediaCostIds.removeEnd(',');
        mediaCostWrapper.ItemName = mediaCostItemName;
        mediaCostWrapper.Name = mediaCostName;
        mediaCostWrapper.Tax = tax;
        mediaCostWrapper.CommissionForBilling = mediaCostTotal;
        mediaCostWrapper.InvoiceDescription = mediaCostInvoiceDescription.removeEnd(', ');

        String acNar = '';
        if(acNarSet.size() == 1){
            for(String ac : acNarSet){
                if(ac != 'blank'){
                    acNar = ac;
                }
            }
            if(acNar != ''){
                acItemName = acNar;
            }
        }

        acAmountWrapper.Id = acAmountIds.removeEnd(',');
        acAmountWrapper.ItemName = acItemName;
        acAmountWrapper.Name = acName;
        acAmountWrapper.Tax = acTax;
        acAmountWrapper.CommissionForBilling = agencyCommTotal;
        acAmountWrapper.InvoiceDescription = acAmountInvoiceDescription.removeEnd(', ');

        String amecNar = '';
        if(amecNarSet.size() == 1){
            for(String ac : amecNarSet){
                if(ac != 'blank'){
                    amecNar = ac;
                }
            }
            if(amecNar != ''){
                amecFeeItemName = amecNar;
            }
        }

        amecFeeWrapper.Id = amecFeeIds.removeEnd(',');
        amecFeeWrapper.ItemName = amecFeeItemName;
        amecFeeWrapper.Name = amecFeeName;
        amecFeeWrapper.Tax = amecFeeTax;
        amecFeeWrapper.CommissionForBilling = amecFeeTotal;
        amecFeeWrapper.InvoiceDescription = amecFeeInvoiceDescription.removeEnd(', ');

        String copNar = '';
        if(copNarSet.size() == 1){
            for(String ac : copNarSet){
                if(ac != 'blank'){
                    copNar = ac;
                }
            }
            if(copNar != ''){
                coupangFeeItemName = copNar;
            }
        }

        coupangFeeWrapper.Id = coupangFeeIds.removeEnd(',');
        coupangFeeWrapper.ItemName = coupangFeeItemName;
        coupangFeeWrapper.Name = coupangFeeName;
        coupangFeeWrapper.Tax = coupangFeeTax;
        coupangFeeWrapper.CommissionForBilling = coupangFeeTotal;
        coupangFeeWrapper.InvoiceDescription = coupangFeeInvoiceDescription.removeEnd(', ');

        String empNar = '';
        if(empNarSet.size() == 1){
            for(String ac : empNarSet){
                if(ac != 'blank'){
                    empNar = ac;
                }
            }
            if(empNar != ''){
                employeeFeeItemName = empNar;
            }
        }

        employeeFeeWrapper.Id = empFeeIds.removeEnd(',');
        employeeFeeWrapper.ItemName = employeeFeeItemName;
        employeeFeeWrapper.Name = employeeFeeName;
        employeeFeeWrapper.Tax = empFeeTax;
        employeeFeeWrapper.CommissionForBilling = employeeFeeTotal;
        employeeFeeWrapper.InvoiceDescription = employeeFeeInvoiceDescription.removeEnd(', ');

        String blockNar = '';
        if(blockNarSet.size() == 1){
            for(String ac : blockNarSet){
                if(ac != 'blank'){
                    blockNar = ac;
                }
            }
            if(blockNar != ''){
                blockFeeItemName = blockNar;
            }
        }

        blockFeeWrapper.Id = blockFeeIds.removeEnd(',');
        blockFeeWrapper.ItemName = blockFeeItemName;
        blockFeeWrapper.Name = blockFeeName;
        blockFeeWrapper.Tax = blockFeeTax;
        blockFeeWrapper.CommissionForBilling = blockFeeTotal;
        blockFeeWrapper.InvoiceDescription = blockFeeInvoiceDescription.removeEnd(', ');

        if(mediaCostWrapper.CommissionForBilling != 0) bdWrapperList.add(mediaCostWrapper);
        if(acAmountWrapper.CommissionForBilling != 0) bdWrapperList.add(acAmountWrapper);
        if(amecFeeWrapper.CommissionForBilling != 0) bdWrapperList.add(amecFeeWrapper);
        if(coupangFeeWrapper.CommissionForBilling != 0) bdWrapperList.add(coupangFeeWrapper);
        if(employeeFeeWrapper.CommissionForBilling != 0) bdWrapperList.add(employeeFeeWrapper);
        if(blockFeeWrapper.CommissionForBilling != 0) bdWrapperList.add(blockFeeWrapper);

        return bdWrapperList;
    }

    private static List<BillingDetailWrapper> CreateGCTWrapper(List<BillingDetail__c> bdList, Datetime convertDateTime){
        List<BillingDetailWrapper> bdWrapperList = new List<BillingDetailWrapper>();
        Decimal mediaCost = 0;
        Decimal orignalTax = 0;
        Decimal mediaCostTax = 0;                    
        String mediaCostItemName = '';
        String mediaCostAcItemName = '';                    
        String bdIds = '';                    
        Set<String> poSet = new Set<String>();
        Set<String> narSet = new Set<String>();
        
        for(BillingDetail__c obj : bdList){
            Decimal mediaCostTemp = obj.BillingCost__c == null ? 0 : obj.BillingCost__c;                        
            String prdNameStr     = String.isEmpty(obj.Billing__r.InvoiceProduct__c) ? obj.Billing__r.Campaign__r.Product__r.Name : obj.Billing__r.InvoiceProduct__c;
            
            String itemNameStr    = '';
            if(Test.isRunningTest()){
                itemNameStr = obj.MediaPlanDetail__r.Client_Name__c;
            }else{
                itemNameStr    = obj.Billing__r.BillingClient__r.Name.contains('엘브이엠') ? prdNameStr:obj.MediaPlanDetail__r.Client_Name__c;
            }
            
            if(obj.Media_cost_narration__c != null)narSet.add(obj.Media_cost_narration__c);
            if(obj.Media_cost_narration__c == null)narSet.add('blank');
            if(obj.PO_Number__c != null)poSet.add(obj.PO_Number__c);
            if(mediaCostTemp != 0){
                bdIds += obj.Id+ ',';
            }
            mediaCost += mediaCostTemp;
            
            if(obj.MediaPlan__r.MediaSubtype__c == 'Penalty' || obj.MediaPlan__r.MediaSubtype__c == 'Media Incentive'){
                mediaCostTax += 0;                            
            }else{
                mediaCostTax += (mediaCostTemp * (obj.Tax__c/100)).setScale(0, RoundingMode.HALF_UP);                            
            }

            mediaCostItemName = itemNameStr;
            mediaCostAcItemName += mediaCostTemp != 0 ? (obj.Name + ',') : '';
        }
        mediaCostAcItemName = mediaCostAcItemName.removeEnd(',');
        if (!String.isEmpty(mediaCostItemName) && mediaCostItemName.contains(',') ){
            mediaCostItemName = mediaCostItemName.substring(0, mediaCostItemName.length()-1);
        }                    
        
        mediaCostItemName += ' Media Cost for ';
        mediaCostItemName += convertDateTime != null ? convertDateTime.format('MMM. yy') : Datetime.now().format('MMM. yy');
        
        String gcNar = '';
        if(poSet.size() == 1 && narSet.size() == 1){
            for(String gc : narSet){
                if(gc != 'blank'){
                    gcNar = gc;
                }
            }
            if(gcNar != ''){
                mediaCostItemName = gcNar;
            }
        }
        BillingDetailWrapper bdWrapperMediaCost 	= new BillingDetailWrapper();                    
        bdWrapperMediaCost.ItemName                 = mediaCostItemName;
        bdWrapperMediaCost.CommissionForBilling		= mediaCost;
        bdWrapperMediaCost.Tax						= mediaCostTax;
        bdWrapperMediaCost.Name						= mediaCostAcItemName;
        bdWrapperMediaCost.Id                       = bdIds.removeEnd(',');

        bdWrapperMediaCost.InvoiceDescription = '';
        if(bdList.size() > 1){

            String billDesc4 = bdList[0].PO_Number__c != null ? bdList[0].PO_Number__c: '';
            for(BillingDetail__c obj : bdList){
                if(obj.BillDescription4__c != null){
                    billDesc4 += ', ' + obj.BillDescription4__c;
                }
            }
            bdWrapperMediaCost.InvoiceDescription = bdList[0].PO_Number__c == null ? billDesc4.removeStart(', ') : billDesc4;
        }else if(bdList.size() == 1){
            bdWrapperMediaCost.InvoiceDescription    = (bdList[0].PO_Number__c != null ? bdList[0].PO_Number__c: '') + (bdList[0].PO_Number__c != null ? ', ' :'') + (bdList[0].BillDescription4__c != null ? bdList[0].BillDescription4__c : '');
            bdWrapperMediaCost.InvoiceDescription    = bdWrapperMediaCost.InvoiceDescription.removeEnd(', ');
        }
        
        if(bdWrapperMediaCost.CommissionForBilling != 0){
            bdWrapperList.add(bdWrapperMediaCost);
        }                     
        System.debug('bdWrapperMediaCost : ' + bdWrapperMediaCost);

        return bdWrapperList;
    }

    /*
    *   Client의 Contact Finance 정보
    *   Product의 Finance Contact 정보
    *   두가지를 담는 Wrapper
    */
    public class contactWrapper{
        @auraEnabled public String manager{get;set;}
        @auraEnabled public String email{get;set;}
    }

    /*
     * @Description
     * 	- Callout Result Wrapper
     *
     * @Variable
     * 	- isSuccess			: 성공여부
     *  - errMsg			: 실패 시 에러메세지
     */
    public class ResultWrapper{
        @AuraEnabled public Boolean	 isSuccess		{get; set;}
        @AuraEnabled public String	 errMsg			{get; set;}
        public ResultWrapper(){
            this.isSuccess		= true;
            this.errMsg			= '';
        }
    }

    /*
     * @Description
     * 	- Billing 발행을 위한 Wrapper
     *
     * @Variable
     * 	- bdIDS			: BillingDetil List
     * 	- billingType 	: 세금계산서 종류 (Bilateral, Consignment)
     *  - costType		: 금액 Target (AC, MC, GC)
     *  - customerType  : 발행할 고객 종류 (Vendor, Client)
     */
    /*public class BillingSubmitWrapper{
        @AuraEnabled public List<ID> bdIDS 			{get; set;}
        @AuraEnabled public String	 billingType	{get; set;}
        @AuraEnabled public String	 costType		{get; set;}
        @AuraEnabled public String	 customerType	{get; set;}

        public BillingSubmitWrapper(){
            this.bdIDS			= new List<ID>();
            this.billingType	= '';
            this.costType		= '';
            this.customerType	= '';
        }
    }*/


    /*
     * @Description
     * 	- 세금계산서 Preview 를 위한 조회성 Wrapper (Inline Edit 기능 추가로 인해 Preview와 Send를 같이씀 통합)
     *
     * @Variable
     *  - RequestDate	 : 요청일
     * 	- ResultWrapper	 : API 호출 결과
     * 	- BillingDetails : 세금계산서 품목
     *  - Client		 : Client 정보
     *  - Vendor  		 : Vendor 정보
     *  - TotAmount		 : 총 금액
     *  - TotTax		 : 총 세액
     *  - TotCost		 : 금액 + 세액
     * 	- Description1	 : 비고 1
     * 	- Description2	 : 비고 2
     * 	- Description3	 : 비고 3
     * 	- ReceiptOption	 : 영수/청구 구분 01 영수 02 청구
     *  - AmendCode		 : 수정사유
     *  - OriginalIssueID: 당초승인번호
			01 : 기재사항의 착오·정정, 02: 공급가액 변동, 03: 환입, 04 : 계약의 해제, 05 : 내국신용장 사후 개설, 06 : 착오에 의한 이중발행
     */
    public Class BillingSendWrapper{
        @AuraEnabled public String						RequestDate		{get; set;}
        @AuraEnabled public ResultWrapper				CalloutResult	{get; set;}
        @AuraEnabled public List<BillingDetailWrapper> 	BillingDetails 	{get; set;}
        @AuraEnabled public ClientWrapper 				Client 			{get; set;}
        @AuraEnabled public VendorWrapper	 			Vendor 			{get; set;}
        @AuraEnabled public GroupMWrapper				GroupM			{get; set;}
        @AuraEnabled public Decimal						TotAmount		{get; set;}
        @AuraEnabled public Decimal						TotTax			{get; set;}
        @AuraEnabled public Decimal						TotCost			{get; set;}
        @AuraEnabled public List<String> 				bdIDS 			{get; set;}
        @AuraEnabled public String	 					billingType		{get; set;}
        @AuraEnabled public String	 					costType		{get; set;}
        @AuraEnabled public String	 					customerType	{get; set;}
        @AuraEnabled public String	 					Description1	{get; set;}
        @AuraEnabled public String	 					Description2	{get; set;}
        @AuraEnabled public String	 					Description3	{get; set;}
        @AuraEnabled public String						ReceiptOption	{get; set;}
        @AuraEnabled public String						RequestMonth	{get; set;}
        @AuraEnabled public String						RequestDay		{get; set;}
        @AuraEnabled public String						AmendCode		{get; set;}
        @AuraEnabled public String						OriginalIssueID {get; set;}
        @AuraEnabled public String						Email           {get; set;}
        @AuraEnabled public String						Email2          {get; set;}
        @AuraEnabled public String						Manager         {get; set;}
        @AuraEnabled public String						Manager2        {get; set;}
        @AuraEnabled public String						ConversationId  {get; set;}
        @AuraEnabled public String						AmendTxt        {get; set;}
        @AuraEnabled public String						InitRequestDate {get; set;}
        @AuraEnabled public String						InitDescription1{get; set;}
        @AuraEnabled public Boolean						isMinus         {get; set;}
        @AuraEnabled public String						MinusRequestDate{get; set;}
        @AuraEnabled public Boolean						isEdit          {get; set;}

        public BillingSendWrapper(){
            this.RequestDate	= Datetime.now().format('yyyy-MM-dd');
            this.GroupM 		= new GroupMWrapper();
            this.CalloutResult 	= new ResultWrapper();
            this.TotAmount		= 0;
            this.TotTax			= 0;
            this.TotCost		= 0;
            this.bdIDS			= new List<ID>();
            this.billingType	= '';
            this.costType		= '';
            this.customerType	= '';
            this.ReceiptOption	= '02';
            this.RequestMonth	= Datetime.now().format('MM');
            this.RequestDay		= Datetime.now().format('dd');
            this.AmendCode		= '';
            this.OriginalIssueID  = '';
            this.Email		= '';
            this.Email2  = '';
            this.Manager = '';
            this.Manager2 = '';
            this.ConversationId = '';
            this.AmendTxt = '';
            this.InitRequestDate = Datetime.now().format('yyyy-MM-dd');
            this.MinusRequestDate = Datetime.now().format('yyyy-MM-dd');
            this.Description1 = '';
            this.InitDescription1 = '';
            this.isMinus = false;
            this.isEdit = false;
        }
    }

    /*
     * @Description
     * 	- 세금계산서 Preview - 상품정보 위한 Wrapper
     *
     * @Variable
     *  - Name							: bd No
     *  - ItemName						: 품목명
     * 	- InvoiceDescription       		: 물품별 비고
     * 	- CommissionForBilling 	       	: 공급가액
     *  - Tax		                    : 세액
     */
    public class BillingDetailWrapper{
        @AuraEnabled public String 		Id						{get; set;}
        @AuraEnabled public String 		Name					{get; set;}
        @AuraEnabled public String 		ItemName				{get; set;}
        @AuraEnabled public String 		InvoiceDescription 		{get; set;}
        @AuraEnabled public Decimal 	CommissionForBilling 	{get; set;}
        @AuraEnabled public Decimal 	Tax 					{get; set;}
        @AuraEnabled public Decimal 	OriginalTax 			{get; set;}
        public BillingDetailWrapper(){}
    }


    /*
     * @Description
     * 	- 세금계산서 Preview Client 정보
     *
     * @Variable
     * 	- BusinessNumber       		: 사업자번호
     * 	- Name 	       				: 기업 명
     *  - CEO		                : 대표 명
     *  - Mananger		            : 담당자
     *  - TEL		                : 담당자 전화번호
     *  - Email		                : 담당자 메일
     *  - Address		            : 주소
     *  - PlaceNumber				: 종사업장 번호
     *  - Department				: 업태
     *  - Industry					: 업종
     */
    public class ClientWrapper{
        @AuraEnabled public String 	BusinessNumber			{get; set;}
        @AuraEnabled public String 	Name					{get; set;}
        @AuraEnabled public String 	CEO						{get; set;}
        @AuraEnabled public String 	Manager					{get; set;}
        @AuraEnabled public String 	TEL						{get; set;}
        @AuraEnabled public String 	Email					{get; set;}
        @AuraEnabled public String 	Address					{get; set;}
        @AuraEnabled public String 	PlaceNumber				{get; set;}
        @AuraEnabled public String 	Department				{get; set;}
        @AuraEnabled public String 	Industry				{get; set;}
        public ClientWrapper (){}
    }

    /*
     * @Description
     * 	- 세금계산서 Preview Vendor 정보
     *
     * @Variable
     * 	- BusinessNumber       		: 사업자번호
     * 	- Name 	       				: 기업 명
     *  - CEO		                : 대표 명
     *  - Mananger		            : 담당자
     *  - TEL		                : 담당자 전화번호
     *  - Email		                : 담당자 메일
     *  - Address		            : 주소
     *  - PlaceNumber				: 종사업장 번호
     *  - Department				: 업태
     *  - Industry					: 업종
     */
    public class VendorWrapper{
        @AuraEnabled public String 	BusinessNumber			{get; set;}
        @AuraEnabled public String 	Name					{get; set;}
        @AuraEnabled public String 	CEO						{get; set;}
        @AuraEnabled public String 	Manager					{get; set;}
        @AuraEnabled public String 	TEL						{get; set;}
        @AuraEnabled public String 	Email					{get; set;}
        @AuraEnabled public String 	Address					{get; set;}
        @AuraEnabled public String 	PlaceNumber				{get; set;}
        @AuraEnabled public String 	Department				{get; set;}
        @AuraEnabled public String 	Industry				{get; set;}

        public VendorWrapper (){}
    }


    /*
     * @Description
     * 	- 세금계산서 Preview GroupM 정보
     *
     * @Variable
     * 	- BusinessNumber       		: 사업자번호
     * 	- Name 	       				: 기업 명
     *  - Mananger		            : 담당자
     *  - Industry		            : 사업분야
     *  - IndustryDetail		    : 사업분야 상세
     *  - Address					: 주소
     *  - PlaceNumber				: 종사업장번호
     */
    public class GroupMWrapper{
        @AuraEnabled public String 	BusinessNumber			{get; set;}
        @AuraEnabled public String 	Name					{get; set;}
        @AuraEnabled public String 	Manager					{get; set;}
        @AuraEnabled public String 	Industry				{get; set;}
        @AuraEnabled public String 	IndustryDetail			{get; set;}
        @AuraEnabled public String  Address					{get; set;}
        @AuraEnabled public String 	PlaceNumber				{get; set;}
        public GroupMWrapper(){
            // 현재 Org 정보에 따른 고정값 Get
            Organization currentOrg 		= [SELECT Id, Name, IsSandbox FROM Organization LIMIT 1];
            InterfaceVariable__mdt gmInfo 	= [SELECT Id, DeveloperName, isSandbox__c, SmartBillDomain__c, GroupMBusinessNumber__c, GroupMName__c, GroupMIndustry__c, GroupMIndustryDetail__c, SmartBillAuthToken__c, GroupMAddress__c, GroupMManager__c, GroupM_Place_Code__c
                                               FROM InterfaceVariable__mdt
                                               WHERE isSandbox__c =: currentOrg.IsSandbox LIMIT 1];

            this.BusinessNumber				= formatedBusinessNum(gmInfo.GroupMBusinessNumber__c);
            this.Name						= gmInfo.GroupMName__c;
            this.Manager					= gmInfo.GroupMManager__c;
            this.Industry					= gmInfo.GroupMIndustry__c;
            this.IndustryDetail				= gmInfo.GroupMIndustryDetail__c;
            this.Address					= gmInfo.GroupMAddress__c;
            this.PlaceNumber                = gmInfo.GroupM_Place_Code__c;
        }
    }

	/*
     * @Description
     * 	- 세금계산서 취소 Preview Wrapper
     *
     * @Variable
     * 	- ApprovalNumber: 세금계산서 승인번호
     *  - DeadLineDate	: DeadLineDate
     *  - ACCost		: AC Amount
     *  - MCCost		: MC Amount
     *  - GCcost		: GC Amount
     *  - Vendor		: Vendor Name
     *  - Client		: Client Name
     *  - BillingType	: 세금계산서 종류
     */
    public class BillingCancelPreview{
        @AuraEnabled public String	ApprovalNumber 	{get;set;}
        @AuraEnabled public Date	DeadLineDate 	{get;set;}
        @AuraEnabled public Decimal	ACCost 			{get;set;}
        @AuraEnabled public Decimal	MCCost 			{get;set;}
        @AuraEnabled public Decimal	GCCost 			{get;set;}
        @AuraEnabled public String	Vendor 			{get;set;}
        @AuraEnabled public String	Client 			{get;set;}
        @AuraEnabled public String	BillingType		{get;set;}
        public BillingCancelPreview(){}
    }

    /*
     * @Description
     * 	- 세금계산서 취소 InitializeWrapper
     *
     * @Variable
     * 	- ResultWrapper	: Callout 결과
     *  - Options		: Select Option Wrapper
     */
    public class cancelSelectOption{
        @AuraEnabled public ResultWrapper 					ResWrapper				{get; set;}
        @AuraEnabled public List<CustomSelectOption> 		Options					{get; set;}
        public cancelSelectOption(){
            this.ResWrapper = new ResultWrapper();
            this.Options	= new List<CustomSelectOption>();
        }
    }

    public class CustomSelectOption{
        @AuraEnabled public String label			{get; set;}
        @AuraEnabled public String value			{get; set;}
        public CustomSelectOption(String Label, String Value){
            this.Label	= Label;
            this.Value	= Value;
        }
    }

}