/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 07-31-2024
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   07-24-2024   geonsang.park@sobetec.com   Initial Version
**/
public class SmartBillDocStatusCheckBatch implements Database.Batchable<sObject>{
    public SmartBillDocStatusCheckBatch() {

    }

    public Database.QueryLocator start(Database.BatchableContext BC){
        String strSql = 'SELECT ';
        strSql += 'Id, Name,  BYR_COM_NAME__c, BYR_COM_REGNO__c,  \n';
        strSql += 'Billing_Detail__c, DIRECTION__c,  DTI_TYPE__c, DTI_WDAY__c, ETC_PCS_NO__c, \n';
        strSql += 'ISSUE_ID__c, NTS_SEND_STATUS__c,  DTI_WDAY_Change__c, SUP_COM_NAME__c,\n ';
        strSql += 'SUP_COM_REGNO__c, Billing_Detail_NO__c,  SmartBill_Billing__c, REPORT_TYPE_CODE__c, \n';
        strSql += 'IS_ARAP__c, PUBLISH_WDAY__c, APPROVAL_WDAY__c, SUP_BIZ_PLACE_CODE__c, SUP_REP_NAME__c, BYR_BIZ_PLACE_CODE__c, \n';
        strSql += 'BYR_REP_NAME__c, BYR_REP_NAME2__c, BRK_COM_REGNO__c, BRK_COM_NAME__c, BRK_BIZ_PLACE_CODE__c, BRK_REP_NAME__c, \n';
        strSql += 'DOC_STATUS__c, DESCRIPTION1__c, DESCRIPTION2__c, DESCRIPTION3__c, VOL_NO__c, \n';
        strSql += 'PAGE_NO__c, SERIAL_NO__c, ATTACHED_TRADE_DOC__c, PRINT_STATUS__c, ATTACHED_FILE__c, MEMBER_TYPE__c, \n'; 
        strSql += 'AMEND_REASON__c, NTS_PROCESS_STATUS__c, SUP_AMT__c, TOT_AMT__c, TAX_AMT__c \n';
        strSql += 'FROM \n';
        strSql += ' SmartBill_Info__c \n';
        strSql += 'WHERE \n';
        strSql += 'DOC_STATUS__c =\'수신거부\' AND Billing_Detail__c != null';

        System.debug('strSql ::: ' + strSql);
        return Database.getQueryLocator(strSql);
    }

    public void execute(Database.BatchableContext BC, List<SmartBill_Info__c> scope){
        System.debug('scope ::: ' + scope);
        System.debug('scope size ::: ' + scope.size());
        if(scope.size() > 0){
            Set<Id> bdIds = new Set<Id>();
            Set<String> etcChk = new Set<String>();
            Map<String,Smartbill_Info__c> sbiMap = new Map<String, Smartbill_Info__c>();
            for(Smartbill_Info__c sbi : scope){
                sbiMap.put(sbi.Billing_Detail__c, sbi);
                bdIds.add(sbi.Billing_Detail__c);
                etcChk.add(sbi.ETC_PCS_NO__c);
            }
            List<BillingDetail__c> bdList = [SELECT Id, ACBillingNumber__c, ACBillingNumberFinal__c, ACBillingType__c, ACBillingTypeFinal__c, ACConversationID__c, ACConversationIDFinal__c,
                                                    ACRequestDate__c, ACCustomerType__c, ACCustomerTypeFinal__c, GCBillingNumber__c, GCBillingNumberFinal__c, GCBillingType__c,
                                                    GCBillingTypeFinal__c, GCConversationID__c, GCConversationIDFinal__c, GCCustomerType__c, GCCustomerTypeFinal__c, GCRequestDate__c,
                                                    MCBillingNumber__c, MCBillingNumberFinal__c, MCBillingType__c, MCBillingTypeFinal__c, MCConversationID__c, MCConversationIDFinal__c,
                                                    MCCustomerType__c, MCCustomerTypeFinal__c, MCRequestDate__c
                                             FROM BillingDetail__c
                                             WHERE (ACConversationID__c IN :etcChk) OR (ACConversationIDFinal__c IN :etcChk) OR (GCConversationID__c IN :etcChk) OR (GCConversationIDFinal__c IN :etcChk)
                                                    OR (MCConversationID__c IN :etcChk) OR (MCCustomerTypeFinal__c IN :etcChk)
                                            ];
            
            System.debug(bdList);
            System.debug(sbiMap);
            if(bdList.size() > 0){
                try {
                    List<BillingDetail__c> updateBdList = new List<BillingDetail__c>();
                    List<Smartbill_Info__c> updateSbiList = new List<Smartbill_Info__c>();
                    for(SmartBill_Info__c sbi : scope){
                        for(BillingDetail__c bd : bdList){
                            if((bd.ACConversationID__c != null && bd.ACConversationID__c == sbi.ETC_PCS_NO__c) || (bd.ACConversationIDFinal__c != null && bd.ACConversationIDFinal__c == sbi.ETC_PCS_NO__c)){
                                bd.ACBillingNumber__c = '';
                                bd.ACBillingNumberFinal__c = '';
                                bd.ACBillingType__c = '';
                                bd.ACBillingTypeFinal__c = '';
                                bd.ACConversationID__c = '';
                                bd.ACConversationIDFinal__c = '';
                                bd.ACRequestDate__c = '';
                                bd.ACCustomerType__c = '';
                                bd.ACCustomerTypeFinal__c = '';                                
                            }                    
                            if((bd.GCConversationID__c != null && bd.GCConversationID__c == sbi.ETC_PCS_NO__c) || (bd.GCConversationIDFinal__c != null && bd.GCConversationIDFinal__c == sbi.ETC_PCS_NO__c)){
                                bd.GCBillingNumber__c = '';
                                bd.GCBillingNumberFinal__c = '';
                                bd.GCBillingType__c = '';
                                bd.GCBillingTypeFinal__c = '';
                                bd.GCConversationID__c = '';
                                bd.GCConversationIDFinal__c = '';
                                bd.GCRequestDate__c = '';
                                bd.GCCustomerType__c = '';
                                bd.GCCustomerTypeFinal__c = '';                                
                            }
                            if((bd.MCConversationID__c != null && bd.MCConversationID__c == sbi.ETC_PCS_NO__c) || (bd.MCConversationIDFinal__c != null && bd.MCConversationIDFinal__c == sbi.ETC_PCS_NO__c)){
                                bd.MCBillingNumber__c = '';
                                bd.MCBillingNumberFinal__c = '';
                                bd.MCBillingType__c = '';
                                bd.MCBillingTypeFinal__c = '';
                                bd.MCConversationID__c = '';
                                bd.MCConversationIDFinal__c = '';
                                bd.MCRequestDate__c = '';
                                bd.MCCustomerType__c = '';
                                bd.MCCustomerTypeFinal__c = '';                                
                            }                        
                            updateBdList.add(bd);
                        }
                        sbi.Billing_Detail__c = null;
                        updateSbiList.add(sbi);
                    }
                    System.debug('updateSbiList ::: ' + updateSbiList);
                    System.debug('updateBdList ::: ' + updateBdList);
                    update updateBdList;
                    update updateSbiList;
                }catch(Exception e){
                    System.debug('error : ' + e.getMessage() + ' line : ' + e.getLineNumber());
                }                
            }
        }
    }

    public void finish(Database.BatchableContext BC){
        // SmartBillDocStatusCheckBatch batch = new SmartBillDocStatusCheckBatch();
        // Database.executeBatch(batch, 1);
        if (!Test.isRunningTest()) {
            // system.scheduleBatch(new SmartBillDocStatusCheckBatch(), 'SmartBillDocStatusCheckBatch', 1);
        }
    }



}