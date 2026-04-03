/**
 * @description       : 
 * @author            : deokjun.kim@sobetec.com
 * @group             : 
 * @last modified on  : 01-20-2025
 * @last modified by  : geonsang.park@sobetec.com
**/
@isTest
public with sharing class BillingPublishController_TEST {
    @TestSetup
    static void makeData(){
        UTIL_TestDataFactory.setData();        
        Test.setMock(HttpCalloutMock.class, new IF_SamrtBill_Mock());
        
    }

    @isTest
    public static void getCancelDataTest() {
        Test.StartTest();
        List<BillingDetail__c> bdList = [SELECT Id, ACBillingNumberFinal__c,MCBillingNumberFinal__c,GCBillingNumberFinal__c  FROM BillingDetail__c];
        List<String> bdIDS = new List<String>();
        List<SmartBill_Info__c> sbiList = new List<SmartBill_Info__c>();

        for(BillingDetail__c bd : bdList){
            SmartBill_Info__c sbi = new SmartBill_Info__c();
            sbi.Billing_Detail__c = bd.Id;
            sbi.DOC_STATUS__c = '취소완료';
            sbi.ISSUE_ID__c = 'Issue_Id';
            bdIDS.add(bd.Id);
            sbiList.add(sbi);
        }
        insert sbiList;

        BillingPublishController.confirmationOfCancellation(sbiList[0].ISSUE_ID__c);

        
        sbiList[0].DOC_STATUS__c = '수신미승인';
        sbiList[0].NTS_SEND_STATUS__c = '미전송';            
        
        upsert sbiList;

        BillingPublishController.confirmationOfCancellation(sbiList[0].ISSUE_ID__c);

        sbiList[0].DOC_STATUS__c = '수신승인';
        sbiList[0].NTS_SEND_STATUS__c = '미전송';            
        
        upsert sbiList;

        BillingPublishController.confirmationOfCancellation(sbiList[0].ISSUE_ID__c);
        BillingPublishController.getCancelData(bdIDS,'AC_O_M');
        BillingPublishController.getCancelData(bdIDS,'GC_O_M');
        BillingPublishController.getCancelData(bdIDS,'GC_AC_T');
        BillingPublishController.getCancelData(bdIDS,'GC_M_AC_M');
        BillingPublishController.getCancelData(bdIDS,'G_GC_M_AC_M');
        BillingPublishController.getCancelData(bdIDS,'PNG');
        BillingPublishController.getCancelData(bdIDS,'MC_O_M');
        List<BillingDetail__c> updateBdList = new List<BillingDetail__c>();
        List<String> newBdIDS = new List<String>();
        for(BillingDetail__c bd : bdList){
            bd.ACBillingNumberFinal__c = 'ACBillingNumberFinal__c';
            bd.MCBillingNumberFinal__c = 'MCBillingNumberFinal__c';
            bd.GCBillingNumberFinal__c = 'GCBillingNumberFinal__c';
            newBdIDS.add(bd.Id);
            updateBdList.add(bd);
        }
        update updateBdList;
        BillingPublishController.getCancelData(newBdIDS,'AC_O_M');
        BillingPublishController.getCancelData(newBdIDS,'GC');
        BillingPublishController.getCancelData(newBdIDS,'MC_O_M');
        Test.StopTest();
    }

    @isTest
    public static void billingCancelValidationTest() {
        Test.StartTest();
        makeData();
        List<BillingDetail__c> bdList = [SELECT Id,GCBillingNumber__c,GCBillingNumberFinal__c,ACBillingNumber__c,ACBillingNumberFinal__c,MCBillingNumber__c,MCBillingNumberFinal__c,
                                                MediaPlan__r.Campaign__r.Product__r.Person_in_charge_Name__c,MediaPlan__r.Campaign__r.Product__r.Person_in_charge_Email__c,
                                                MediaPlan__r.Campaign__r.Product__r.Person_in_charge_Name2__c,MediaPlan__r.Campaign__r.Product__r.Person_in_charge_Email2__c,
                                                MediaPlan__r.Client__r.Person_in_charge_Name__c,MediaPlan__r.Client__r.Person_in_charge_Email__c, Billing__r.Product__r.Id, Billing__r.BillingClient__r.Id,
                                                MediaPlan__r.Client__r.Person_in_charge_Name2__c,MediaPlan__r.Client__r.Person_in_charge_Email2__c,
                                                MediaPlan__r.Campaign__r.Product__r.Id, MediaPlan__r.Client__r.Id,
                                                Cost_Type__c, Cost_Type_Final__c, AC_Cost_Type__c, AC_Cost_Type_Final__c, MC_Cost_Type__c, MC_Cost_Type_Final__c
                                                FROM BillingDetail__c LIMIT 1];
        List<String> bdIDS = new List<String>();
        
        System.debug(bdList[0].MediaPlan__r.Campaign__r.Product__r.Id);
        Contact con = new Contact(LastName ='Test', Email = 'Test@email.com', Product__c = bdList[0].MediaPlan__r.Campaign__r.Product__r.Id);
        insert con;
        Contact con2 = new Contact(LastName ='Test1', Email = 'Test1@email.com', Client__c = bdList[0].MediaPlan__r.Client__r.Id);
        insert con2;
        Product__c pro = [SELECT Id, Person_in_charge_Name__c, Person_in_charge_Email__c, Person_in_charge_Name2__c, Person_in_charge_Email2__c
                            FROM Product__c
                            WHERE Id =:bdList[0].MediaPlan__r.Campaign__r.Product__r.Id];

        pro.Person_in_charge_Name__c = 'MediaPlan__r.Campaign__r.Product__r.Person_in_charge_Name__c';
        pro.Person_in_charge_Email__c = 'test@naver.com';
        pro.Person_in_charge_Name2__c = 'MediaPlan__r.Campaign__r.Product__r.Person_in_charge_Name2__c';
        pro.Person_in_charge_Email2__c = 'test@naver.com';
        update pro;
        Client__c cli = [SELECT Id, Person_in_charge_Name__c, Person_in_charge_Email__c, Person_in_charge_Name2__c, Person_in_charge_Email2__c
                            FROM Client__c
                            WHERE Id =:bdList[0].MediaPlan__r.Client__r.Id];

        cli.Person_in_charge_Name__c = 'MediaPlan__r.Campaign__r.Product__r.Person_in_charge_Name__c';
        cli.Person_in_charge_Email__c = 'test@naver.com';
        cli.Person_in_charge_Name2__c = 'MediaPlan__r.Campaign__r.Product__r.Person_in_charge_Name2__c';
        cli.Person_in_charge_Email2__c = 'test@naver.com';
        update cli;
        // BillingPublishController.billingCancelValidation(bdIDS, bdList[0].GCBillingNumber__c);
        List<BillingDetail__c> newBdList = new List<BillingDetail__c>();
        for(BillingDetail__c bd : bdList){
            bd.GCBillingNumber__c = 'GCBillingNumber__c';
            bd.ACBillingNumber__c = 'GCBillingNumber__c';
            bd.MCBillingNumber__c = 'MCBillingNumber__c';
            bd.GCBillingNumberFinal__c = 'GCBillingNumberFinal__c';
            bd.ACBillingNumberFinal__c = 'GCBillingNumberFinal__c';
            bd.MCBillingNumberFinal__c = 'MCBillingNumberFinal__c';
            
            bdIDS.add(bd.Id);
            newBdList.add(bd);
        }
        update newBdList;
        BillingPublishController.getContactList(bdIDS);
        List<String> Ids = new List<String>();
        Ids.add(bdIDS[0]);
        BillingPublishController.billingCancelValidation(Ids,newBdList[0].GCBillingNumber__c);
        BillingPublishController.billingCancelValidation(Ids,newBdList[0].ACBillingNumber__c);
        BillingPublishController.billingCancelValidation(Ids,newBdList[0].MCBillingNumber__c);
        BillingPublishController.billingCancelValidation(null,null);
        List<BillingDetail__c> newBdList2 = new List<BillingDetail__c>();
        List<String> ids2 = new List<String>();
        List<String> costTypeList = new List<String>{'AC_O_M','G_AC_O_M','GC_O_M','G_GC_O_M','MC_O_M','G_MC_O_M','AC_O_T','G_AC_O_T',
                                                    'GC_O_T','G_GC_O_T','GC_AC_T','G_GC_AC_T','GC_M_AC_M','G_GC_M_AC_M','GC_T_AC_T',
                                                    'G_GC_T_AC_T','GC_M_AC_T','G_GC_M_AC_T','GC_AC_CN_T','G_GC_AC_CN_T','PNG','GC','GCT'};
        for(BillingDetail__c bd : bdList){
            for(String type : costTypeList){
                bd.Cost_Type__c = type;
                ids2.add(bd.Id);
                update bd;
                BillingPublishController.billingCancelValidation(ids2, newBdList[0].GCBillingNumber__c);
                ids2.remove(0);
            }            
        }
        for(BillingDetail__c bd : bdList){
            for(String type : costTypeList){
                bd.Cost_Type__c = type;  
                bd.Cost_Type_Final__c = type;              
                ids2.add(bd.Id);
                update bd;
                BillingPublishController.billingCancelValidation(ids2, newBdList[0].GCBillingNumberFinal__c);
                ids2.remove(0);
            }            
        }
        Test.StopTest();
    }

    @isTest
    public static void billingCancelValidationTest2() {
        Test.StartTest();
        makeData();
        List<BillingDetail__c> bdList = [SELECT Id,GCBillingNumber__c,GCBillingNumberFinal__c,ACBillingNumber__c,ACBillingNumberFinal__c,MCBillingNumber__c,MCBillingNumberFinal__c,
                                                MediaPlan__r.Campaign__r.Product__r.Person_in_charge_Name__c,MediaPlan__r.Campaign__r.Product__r.Person_in_charge_Email__c,
                                                MediaPlan__r.Campaign__r.Product__r.Person_in_charge_Name2__c,MediaPlan__r.Campaign__r.Product__r.Person_in_charge_Email2__c,
                                                MediaPlan__r.Client__r.Person_in_charge_Name__c,MediaPlan__r.Client__r.Person_in_charge_Email__c, Billing__r.Product__r.Id, Billing__r.BillingClient__r.Id,
                                                MediaPlan__r.Client__r.Person_in_charge_Name2__c,MediaPlan__r.Client__r.Person_in_charge_Email2__c,
                                                MediaPlan__r.Campaign__r.Product__r.Id, MediaPlan__r.Client__r.Id,
                                                Cost_Type__c, Cost_Type_Final__c, AC_Cost_Type__c, AC_Cost_Type_Final__c, MC_Cost_Type__c, MC_Cost_Type_Final__c
                                                FROM BillingDetail__c LIMIT 1];
        List<String> bdIDS = new List<String>();
        
        System.debug(bdList[0].MediaPlan__r.Campaign__r.Product__r.Id);
        Contact con = new Contact(LastName ='Test', Email = 'Test@email.com', Product__c = bdList[0].MediaPlan__r.Campaign__r.Product__r.Id);
        insert con;
        Contact con2 = new Contact(LastName ='Test1', Email = 'Test1@email.com', Client__c = bdList[0].MediaPlan__r.Client__r.Id);
        insert con2;
        Product__c pro = [SELECT Id, Person_in_charge_Name__c, Person_in_charge_Email__c, Person_in_charge_Name2__c, Person_in_charge_Email2__c
                            FROM Product__c
                            WHERE Id =:bdList[0].MediaPlan__r.Campaign__r.Product__r.Id];

        pro.Person_in_charge_Name__c = 'MediaPlan__r.Campaign__r.Product__r.Person_in_charge_Name__c';
        pro.Person_in_charge_Email__c = 'test@naver.com';
        pro.Person_in_charge_Name2__c = 'MediaPlan__r.Campaign__r.Product__r.Person_in_charge_Name2__c';
        pro.Person_in_charge_Email2__c = 'test@naver.com';
        update pro;
        Client__c cli = [SELECT Id, Person_in_charge_Name__c, Person_in_charge_Email__c, Person_in_charge_Name2__c, Person_in_charge_Email2__c
                            FROM Client__c
                            WHERE Id =:bdList[0].MediaPlan__r.Client__r.Id];

        cli.Person_in_charge_Name__c = 'MediaPlan__r.Campaign__r.Product__r.Person_in_charge_Name__c';
        cli.Person_in_charge_Email__c = 'test@naver.com';
        cli.Person_in_charge_Name2__c = 'MediaPlan__r.Campaign__r.Product__r.Person_in_charge_Name2__c';
        cli.Person_in_charge_Email2__c = 'test@naver.com';
        update cli;
        // BillingPublishController.billingCancelValidation(bdIDS, bdList[0].GCBillingNumber__c);
        List<BillingDetail__c> newBdList = new List<BillingDetail__c>();
        for(BillingDetail__c bd : bdList){
            bd.GCBillingNumber__c = 'GCBillingNumber__c';
            bd.ACBillingNumber__c = 'GCBillingNumber__c';
            bd.MCBillingNumber__c = 'MCBillingNumber__c';
            bd.GCBillingNumberFinal__c = 'ACBillingNumberFinal__c';
            bd.ACBillingNumberFinal__c = 'ACBillingNumberFinal__c';
            bd.MCBillingNumberFinal__c = 'MCBillingNumberFinal__c';
            
            bdIDS.add(bd.Id);
            newBdList.add(bd);
        }
        update newBdList;
        BillingPublishController.getContactList(bdIDS);
        List<String> Ids = new List<String>();
        Ids.add(bdIDS[0]);
        
        List<BillingDetail__c> newBdList2 = new List<BillingDetail__c>();
        List<String> ids2 = new List<String>();
        List<String> costTypeList = new List<String>{'AC_O_M','G_AC_O_M','GC_O_M','G_GC_O_M','MC_O_M','G_MC_O_M','AC_O_T','G_AC_O_T',
                                                    'GC_O_T','G_GC_O_T','GC_AC_T','G_GC_AC_T','GC_M_AC_M','G_GC_M_AC_M','GC_T_AC_T',
                                                    'G_GC_T_AC_T','GC_M_AC_T','G_GC_M_AC_T','GC_AC_CN_T','G_GC_AC_CN_T','PNG','GC','GCT'};
        
        for(BillingDetail__c bd : bdList){
            for(String type : costTypeList){
                bd.AC_Cost_Type__c = type;
                ids2.add(bd.Id);
                update bd;
                BillingPublishController.billingCancelValidation(ids2, newBdList[0].ACBillingNumber__c);
                ids2.remove(0);
            }            
        }
        for(BillingDetail__c bd : bdList){
            for(String type : costTypeList){
                bd.AC_Cost_Type__c = type;  
                bd.AC_Cost_Type_Final__c = type;              
                ids2.add(bd.Id);
                update bd;
                BillingPublishController.billingCancelValidation(ids2, newBdList[0].ACBillingNumberFinal__c);
                ids2.remove(0);
            }            
        }
        Test.StopTest();
    }

    @isTest
    public static void billingCancelValidationTest3() {
        Test.StartTest();
        makeData();
        List<BillingDetail__c> bdList = [SELECT Id,GCBillingNumber__c,GCBillingNumberFinal__c,ACBillingNumber__c,ACBillingNumberFinal__c,MCBillingNumber__c,MCBillingNumberFinal__c,
                                                MediaPlan__r.Campaign__r.Product__r.Person_in_charge_Name__c,MediaPlan__r.Campaign__r.Product__r.Person_in_charge_Email__c,
                                                MediaPlan__r.Campaign__r.Product__r.Person_in_charge_Name2__c,MediaPlan__r.Campaign__r.Product__r.Person_in_charge_Email2__c,
                                                MediaPlan__r.Client__r.Person_in_charge_Name__c,MediaPlan__r.Client__r.Person_in_charge_Email__c, Billing__r.Product__r.Id, Billing__r.BillingClient__r.Id,
                                                MediaPlan__r.Client__r.Person_in_charge_Name2__c,MediaPlan__r.Client__r.Person_in_charge_Email2__c,
                                                MediaPlan__r.Campaign__r.Product__r.Id, MediaPlan__r.Client__r.Id,
                                                Cost_Type__c, Cost_Type_Final__c, AC_Cost_Type__c, AC_Cost_Type_Final__c, MC_Cost_Type__c, MC_Cost_Type_Final__c
                                                FROM BillingDetail__c LIMIT 1];
        List<String> bdIDS = new List<String>();
        
        System.debug(bdList[0].MediaPlan__r.Campaign__r.Product__r.Id);
        Contact con = new Contact(LastName ='Test', Email = 'Test@email.com', Product__c = bdList[0].MediaPlan__r.Campaign__r.Product__r.Id);
        insert con;
        Contact con2 = new Contact(LastName ='Test1', Email = 'Test1@email.com', Client__c = bdList[0].MediaPlan__r.Client__r.Id);
        insert con2;
        Product__c pro = [SELECT Id, Person_in_charge_Name__c, Person_in_charge_Email__c, Person_in_charge_Name2__c, Person_in_charge_Email2__c
                            FROM Product__c
                            WHERE Id =:bdList[0].MediaPlan__r.Campaign__r.Product__r.Id];

        pro.Person_in_charge_Name__c = 'MediaPlan__r.Campaign__r.Product__r.Person_in_charge_Name__c';
        pro.Person_in_charge_Email__c = 'test@naver.com';
        pro.Person_in_charge_Name2__c = 'MediaPlan__r.Campaign__r.Product__r.Person_in_charge_Name2__c';
        pro.Person_in_charge_Email2__c = 'test@naver.com';
        update pro;
        Client__c cli = [SELECT Id, Person_in_charge_Name__c, Person_in_charge_Email__c, Person_in_charge_Name2__c, Person_in_charge_Email2__c
                            FROM Client__c
                            WHERE Id =:bdList[0].MediaPlan__r.Client__r.Id];

        cli.Person_in_charge_Name__c = 'MediaPlan__r.Campaign__r.Product__r.Person_in_charge_Name__c';
        cli.Person_in_charge_Email__c = 'test@naver.com';
        cli.Person_in_charge_Name2__c = 'MediaPlan__r.Campaign__r.Product__r.Person_in_charge_Name2__c';
        cli.Person_in_charge_Email2__c = 'test@naver.com';
        update cli;
        // BillingPublishController.billingCancelValidation(bdIDS, bdList[0].GCBillingNumber__c);
        List<BillingDetail__c> newBdList = new List<BillingDetail__c>();
        for(BillingDetail__c bd : bdList){
            bd.GCBillingNumber__c = 'GCBillingNumber__c';
            bd.ACBillingNumber__c = 'ACBillingNumber__c';
            bd.MCBillingNumber__c = 'MCBillingNumber__c';
            bd.GCBillingNumberFinal__c = 'GCBillingNumberFinal__c';
            bd.ACBillingNumberFinal__c = 'ACBillingNumberFinal__c';
            bd.MCBillingNumberFinal__c = 'MCBillingNumberFinal__c';
            
            bdIDS.add(bd.Id);
            newBdList.add(bd);
        }
        update newBdList;
        BillingPublishController.getContactList(bdIDS);
        List<String> Ids = new List<String>();
        Ids.add(bdIDS[0]);
        List<BillingDetail__c> newBdList2 = new List<BillingDetail__c>();
        List<String> ids2 = new List<String>();
        List<String> costTypeList = new List<String>{'AC_O_M','G_AC_O_M','GC_O_M','G_GC_O_M','MC_O_M','G_MC_O_M','AC_O_T','G_AC_O_T',
                                                    'GC_O_T','G_GC_O_T','GC_AC_T','G_GC_AC_T','GC_M_AC_M','G_GC_M_AC_M','GC_T_AC_T',
                                                    'G_GC_T_AC_T','GC_M_AC_T','G_GC_M_AC_T','GC_AC_CN_T','G_GC_AC_CN_T','PNG','GC','GCT'};
        
        for(BillingDetail__c bd : bdList){
            for(String type : costTypeList){
                bd.MC_Cost_Type__c = type;
                ids2.add(bd.Id);
                update bd;
                BillingPublishController.billingCancelValidation(ids2, newBdList[0].MCBillingNumber__c);
                ids2.remove(0);
            }            
        }
        for(BillingDetail__c bd : bdList){
            for(String type : costTypeList){
                bd.MC_Cost_Type__c = type;  
                bd.MC_Cost_Type_Final__c = type;              
                ids2.add(bd.Id);
                update bd;
                BillingPublishController.billingCancelValidation(ids2, newBdList[0].MCBillingNumberFinal__c);
                ids2.remove(0);
            }            
        }
        
        Test.StopTest();
    }

    @isTest
    public static void InitSubmitWrapperTest() {
        Test.StartTest();        
        BillingPublishController_TEST.makeData();

        // BillingPublishController.getGroupMVendor(vendorId, vWrapper);
        BillingPublishController.InitSubmitWrapper();
        BillingPublishController.CustomSelectOption CustomSelectOption = new BillingPublishController.CustomSelectOption('Label', 'Value');        
        Test.StopTest();
    }

    @isTest
    public static void formatedCDATATest() {
        Test.StartTest();        
        BillingPublishController.formatedCDATA('Test');
        Test.StopTest();
    }

    @isTest
    public static void getPreviewDataTest2(){
        Test.StartTest();        
        BillingPublishController.BillingSendWrapper wrapper = new BillingPublishController.BillingSendWrapper();
        List<BillingDetail__c> bdList = [SELECT Id, Billing__r.Invoice_Date__c, ACBillingNumberFinal__c, Agency_commission_narration__c, PNG_Remark__c, Billing__r.TaxBillContactName1__c,Billing__r.TaxBillContactEmail1__c,Billing__r.TaxBillContactName2__c,Billing__r.TaxBillContactEmail2__c,MCBillingNumberFinal__c,GCBillingNumberFinal__c, MediaPlanDetail__c, MediaPlanDetail__r.MediaPlan__c FROM BillingDetail__c];
        MediaPlanDetail__c mediaPlanDetail = [SELECT Id, MediaPlan__c FROM MediaPlanDetail__c LIMIT 1];
        MediaPlan__c mediaPlan = [SELECT Id, Vendor__c, Client__c FROM MediaPlan__c LIMIT 1];
        Vendor__c vendor = [SELECT Id FROM Vendor__c LIMIT 1];        
        mediaPlan.Vendor__c = vendor.Id;        
        
        update mediaPlan;        
        List<SmartBill_Billing__c> sbbList = new List<SmartBill_Billing__c>();

        BillingPublishController.BillingSendWrapper wrapper4 = new BillingPublishController.BillingSendWrapper();
        // costType : GC_AC_M, billingType : Bilateral, CustomerType : Client
        for(BillingDetail__c bd : bdList){
            wrapper.bdIDS.add(bd.Id); 
            bd.GCBillingNumberFinal__c = 'GCBillingNumber__c';          
            bd.MediaPlanDetail__c = mediaPlanDetail.Id;
            bd.Billing__r.Invoice_Date__c = Date.today();
            bd.PNG_Remark__c = 'amec';
            bd.Agency_commission_narration__c = 'amec';
        }
        update bdList;
        SmartBill_Billing__c sbb4 = new SmartBill_Billing__c();
        sbb4.Name = 'GCBillingNumber__c';
        sbb4.Manager__c = 'pgs';
        sbb4.Manager2__c = 'pgs1';
        sbb4.Email__c = 'pgs@test.com';
        sbb4.Email2__c = 'pgs1@test.com';
        sbbList.add(sbb4);
        upsert sbbList;
                
        wrapper.costType = 'GC_AC_CN_T';
        wrapper.billingType = 'Bilateral';
        wrapper.customerType = 'Vendor';
        
        BillingPublishController.getPreviewData(wrapper, '');

        wrapper.costType = 'G_GC_AC_CN_T';
        wrapper.billingType = 'Bilateral';
        wrapper.customerType = 'Vendor';
        
        BillingPublishController.getPreviewData(wrapper, '');
        
        wrapper.costType = 'G_GC_M_AC_M';
        wrapper.billingType = 'Bilateral';
        wrapper.customerType = 'Vendor';
        
        BillingPublishController.getPreviewData(wrapper, '');
        
        wrapper.costType = 'PNG';
        wrapper.billingType = 'Bilateral';
        wrapper.customerType = 'Vendor';
        
        BillingPublishController.getPreviewData(wrapper, '');
        List<BillingDetail__c> newbdList = new List<BillingDetail__c>();
        for(BillingDetail__c bd : bdList){
            bd.PNG_Remark__c = 'coupang';
            bd.Agency_commission_narration__c = 'coupang';
            newbdList.add(bd);
        }

        update newbdList;
        
        wrapper.costType = 'PNG';
        wrapper.billingType = 'Bilateral';
        wrapper.customerType = 'Vendor';
        
        BillingPublishController.getPreviewData(wrapper, '');

        List<BillingDetail__c> newbdList2 = new List<BillingDetail__c>();
        for(BillingDetail__c bd : bdList){
            bd.PNG_Remark__c = 'employee';
            bd.Agency_commission_narration__c = 'employee';
            newbdList2.add(bd);
        }

        update newbdList2;

        wrapper.costType = 'PNG';
        wrapper.billingType = 'Bilateral';
        wrapper.customerType = 'Vendor';
        
        BillingPublishController.getPreviewData(wrapper, '');

        List<BillingDetail__c> newbdList3 = new List<BillingDetail__c>();
        for(BillingDetail__c bd : bdList){
            bd.PNG_Remark__c = null;
            bd.Agency_commission_narration__c = 'media cost';
            newbdList3.add(bd);
        }

        update newbdList3;

        wrapper.costType = 'PNG';
        wrapper.billingType = 'Bilateral';
        wrapper.customerType = 'Vendor';
        
        BillingPublishController.getPreviewData(wrapper, '');

        List<BillingDetail__c> newbdList4 = new List<BillingDetail__c>();
        for(BillingDetail__c bd : bdList){
            bd.PNG_Remark__c = 'media cost';
            bd.Agency_commission_narration__c = 'media cost';
            newbdList4.add(bd);
        }

        update newbdList4;

        wrapper.costType = 'PNG';
        wrapper.billingType = 'Bilateral';
        wrapper.customerType = 'Vendor';
        
        BillingPublishController.getPreviewData(wrapper, '');

        wrapper.costType = 'GCT';
        wrapper.billingType = 'Consignment';
        wrapper.customerType = 'Vendor';
        
        BillingPublishController.getPreviewData(wrapper, '');


        Test.stopTest();
    }

    
    @isTest
    public static void getPreviewDataTest() {
        Test.StartTest();        
        BillingPublishController.BillingSendWrapper wrapper = new BillingPublishController.BillingSendWrapper();
        List<BillingDetail__c> bdList = [SELECT Id, Billing__r.Invoice_Date__c, ACBillingNumberFinal__c,Billing__r.TaxBillContactName1__c,Billing__r.TaxBillContactEmail1__c,
                                                Billing__r.TaxBillContactName2__c,Billing__r.TaxBillContactEmail2__c,MCBillingNumberFinal__c,GCBillingNumberFinal__c, MediaPlanDetail__c,
                                                MediaPlanDetail__r.MediaPlan__c, Billing__r.BillingClient__r.Name 
                                        FROM BillingDetail__c LIMIT 20];
        MediaPlanDetail__c mediaPlanDetail = [SELECT Id, MediaPlan__c FROM MediaPlanDetail__c LIMIT 1];
        MediaPlan__c mediaPlan = [SELECT Id, Vendor__c, Client__c FROM MediaPlan__c LIMIT 1];
        Vendor__c vendor = [SELECT Id FROM Vendor__c LIMIT 1];        
        mediaPlan.Vendor__c = vendor.Id;        
        
        update mediaPlan;        
        List<SmartBill_Billing__c> sbbList = new List<SmartBill_Billing__c>();
        
        
        // costType : AC, billingType : Bilateral, CustomerType : Vendor
        for(BillingDetail__c bd : bdList){
            wrapper.bdIDS.add(bd.Id); 
            bd.ACBillingNumberFinal__c = 'ACBillingNumberFinal__c';           
            bd.MediaPlanDetail__c = mediaPlanDetail.Id;            
            bd.Billing__r.TaxBillContactName1__c = 'pgs';
            bd.Billing__r.TaxBillContactName2__c = 'pgs1';
            bd.Billing__r.TaxBillContactEmail1__c = 'pgs@test.com';
            bd.Billing__r.TaxBillContactEmail2__c = 'pgs1@test.com';
            bd.Billing__r.Invoice_Date__c = Date.today();
        }
        SmartBill_Billing__c sbb = new SmartBill_Billing__c();
        sbb.Name = 'ACBillingNumberFinal__c';
        sbb.Manager__c = 'pgs';
        sbb.Manager2__c = 'pgs1';
        sbb.Email__c = 'pgs@test.com';
        sbb.Email2__c = 'pgs1@test.com';
        sbbList.add(sbb);
        upsert sbbList;
        update bdList;

        wrapper.costType = 'AC_O_M';
        wrapper.billingType = 'Bilateral';
        wrapper.customerType = 'Vendor';
        
        
        BillingPublishController.getPreviewData(wrapper, '');
        
        
        // costType : MC, billingType : Consignment, CustomerType : Vendor
        BillingPublishController.BillingSendWrapper wrapper2 = new BillingPublishController.BillingSendWrapper();
        for(BillingDetail__c bd : bdList){
            wrapper2.bdIDS.add(bd.Id); 
            bd.MCBillingNumberFinal__c = 'MCBillingNumber__c';           
            bd.MediaPlanDetail__c = mediaPlanDetail.Id;
            bd.Billing__r.Invoice_Date__c = Date.today();
        }
        update bdList;
        SmartBill_Billing__c sbb2 = new SmartBill_Billing__c();
        sbb2.Name = 'MCBillingNumber__c';
        sbb2.Manager__c = 'pgs';
        sbb2.Manager2__c = 'pgs1';
        sbb2.Email__c = 'pgs@test.com';
        sbb2.Email2__c = 'pgs1@test.com';
        sbbList.add(sbb2);
        upsert sbbList;
        
        wrapper2.costType = 'G_AC_O_M';
        wrapper2.billingType = 'Bilateral';
        wrapper2.customerType = 'Vendor';
        
        BillingPublishController.getPreviewData(wrapper2, '');
        BillingPublishController.BillingSendWrapper wrapper3 = new BillingPublishController.BillingSendWrapper();
        // costType : GC, billingType : Bilateral, CustomerType : Client
        for(BillingDetail__c bd : bdList){
            wrapper3.bdIDS.add(bd.Id); 
            bd.GCBillingNumberFinal__c = 'GCBillingNumber__c';           
            bd.MediaPlanDetail__c = mediaPlanDetail.Id;
            bd.Billing__r.Invoice_Date__c = Date.today();
        }
        update bdList;
        SmartBill_Billing__c sbb3 = new SmartBill_Billing__c();
        sbb3.Name = 'GCBillingNumber__c';
        sbb3.Manager__c = 'pgs';
        sbb3.Manager2__c = 'pgs1';
        sbb3.Email__c = 'pgs@test.com';
        sbb3.Email2__c = 'pgs1@test.com';
        sbbList.add(sbb3);
        upsert sbbList;
        
        wrapper3.costType = 'AC_O_T';
        wrapper3.billingType = 'Bilateral';
        wrapper3.customerType = 'Client';
        
        BillingPublishController.getPreviewData(wrapper3, '');

        BillingPublishController.BillingSendWrapper wrapper4 = new BillingPublishController.BillingSendWrapper();
        // costType : GC_AC_M, billingType : Bilateral, CustomerType : Client
        for(BillingDetail__c bd : bdList){
            wrapper4.bdIDS.add(bd.Id); 
            bd.GCBillingNumberFinal__c = 'GCBillingNumber__c';          
            bd.MediaPlanDetail__c = mediaPlanDetail.Id;
            bd.Billing__r.Invoice_Date__c = Date.today();
        }
        update bdList;
        SmartBill_Billing__c sbb4 = new SmartBill_Billing__c();
        sbb4.Name = 'GCBillingNumber__c';
        sbb4.Manager__c = 'pgs';
        sbb4.Manager2__c = 'pgs1';
        sbb4.Email__c = 'pgs@test.com';
        sbb4.Email2__c = 'pgs1@test.com';
        sbbList.add(sbb4);
        upsert sbbList;
        
        wrapper4.costType = 'G_AC_O_T';
        wrapper4.billingType = 'Bilateral';
        wrapper4.customerType = 'Client';
        
        BillingPublishController.getPreviewData(wrapper4, '');
        
        wrapper.costType = 'MC_O_M';
        wrapper.billingType = 'Bilateral';
        wrapper.customerType = 'Vendor';
        
        BillingPublishController.getPreviewData(wrapper, '');
        BillingPublishController.BillingSendWrapper wrapper5 = new BillingPublishController.BillingSendWrapper();
        // costType : GC_AC_S, billingType : Bilateral, CustomerType : Client
        for(BillingDetail__c bd : bdList){
            wrapper5.bdIDS.add(bd.Id); 
            bd.GCBillingNumberFinal__c = 'GCBillingNumber__c';           
            bd.MediaPlanDetail__c = mediaPlanDetail.Id;
            bd.Billing__r.Invoice_Date__c = Date.today();
        }
        update bdList;
        SmartBill_Billing__c sbb5 = new SmartBill_Billing__c();
        sbb5.Name = 'GCBillingNumber__c';
        sbb5.Manager__c = 'pgs';
        sbb5.Manager2__c = 'pgs1';
        sbb5.Email__c = 'pgs@test.com';
        sbb5.Email2__c = 'pgs1@test.com';
        sbbList.add(sbb5);
        upsert sbbList;

        wrapper5.costType = 'G_MC_O_M';
        wrapper5.billingType = 'Bilateral';
        wrapper5.customerType = 'Client';
        
        BillingPublishController.getPreviewData(wrapper5, '');

        wrapper.costType = 'GC_O_M';
        wrapper.billingType = 'Bilateral';
        wrapper.customerType = 'Vendor';
        
        BillingPublishController.getPreviewData(wrapper, '');

        wrapper.costType = 'G_GC_O_T';
        wrapper.billingType = 'Bilateral';
        wrapper.customerType = 'Vendor';
        
        BillingPublishController.getPreviewData(wrapper, '');

        wrapper.costType = 'GC_T_AC_T';
        wrapper.billingType = 'Bilateral';
        wrapper.customerType = 'Vendor';
        
        BillingPublishController.getPreviewData(wrapper, '');

        wrapper.costType = 'G_GC_T_AC_T';
        wrapper.billingType = 'Bilateral';
        wrapper.customerType = 'Vendor';
        
        BillingPublishController.getPreviewData(wrapper, '');

        wrapper.costType = 'GC_M_AC_T';
        wrapper.billingType = 'Bilateral';
        wrapper.customerType = 'Vendor';
        
        BillingPublishController.getPreviewData(wrapper, '');
        
        wrapper.costType = 'G_GC_M_AC_T';
        wrapper.billingType = 'Bilateral';
        wrapper.customerType = 'Vendor';
        
        BillingPublishController.getPreviewData(wrapper, '');

        wrapper.costType = 'GC_AC_T';
        wrapper.billingType = 'Bilateral';
        wrapper.customerType = 'Vendor';
        
        BillingPublishController.getPreviewData(wrapper, '');

        wrapper.costType = 'G_GC_AC_T';
        wrapper.billingType = 'Bilateral';
        wrapper.customerType = 'Vendor';
        
        BillingPublishController.getPreviewData(wrapper, '');

        wrapper.costType = 'GC_M_AC_M';
        wrapper.billingType = 'Bilateral';
        wrapper.customerType = 'Vendor';
        
        BillingPublishController.getPreviewData(wrapper, '');

        Test.StopTest();
    }

    @isTest
    public static void getPreviewDataTest3(){
        Test.StartTest();        
        BillingPublishController.BillingSendWrapper wrapper = new BillingPublishController.BillingSendWrapper();
        List<BillingDetail__c> bdList = [SELECT Id, Billing__r.Invoice_Date__c, ACBillingNumberFinal__c,Billing__r.TaxBillContactName1__c,Billing__r.TaxBillContactEmail1__c,
                                                Billing__r.TaxBillContactName2__c,Billing__r.TaxBillContactEmail2__c,MCBillingNumberFinal__c,GCBillingNumberFinal__c, MediaPlanDetail__c,
                                                MediaPlanDetail__r.MediaPlan__c, Billing__r.BillingClient__r.Name 
                                        FROM BillingDetail__c LIMIT 20];
        MediaPlanDetail__c mediaPlanDetail = [SELECT Id, MediaPlan__c FROM MediaPlanDetail__c LIMIT 1];
        MediaPlan__c mediaPlan = [SELECT Id, Vendor__c, Client__c FROM MediaPlan__c LIMIT 1];
        Vendor__c vendor = [SELECT Id FROM Vendor__c LIMIT 1];        
        mediaPlan.Vendor__c = vendor.Id;        
        
        update mediaPlan;        
        List<SmartBill_Billing__c> sbbList = new List<SmartBill_Billing__c>();
        
        
        // costType : AC, billingType : Bilateral, CustomerType : Vendor
        for(BillingDetail__c bd : bdList){
            wrapper.bdIDS.add(bd.Id); 
            bd.ACBillingNumberFinal__c = 'ACBillingNumberFinal__c';           
            bd.MediaPlanDetail__c = mediaPlanDetail.Id;            
            bd.Billing__r.TaxBillContactName1__c = 'pgs';
            bd.Billing__r.TaxBillContactName2__c = 'pgs1';
            bd.Billing__r.TaxBillContactEmail1__c = 'pgs@test.com';
            bd.Billing__r.TaxBillContactEmail2__c = 'pgs1@test.com';
            bd.Billing__r.Invoice_Date__c = Date.today();
        }
        SmartBill_Billing__c sbb = new SmartBill_Billing__c();
        sbb.Name = 'ACBillingNumberFinal__c';
        sbb.Manager__c = 'pgs';
        sbb.Manager2__c = 'pgs1';
        sbb.Email__c = 'pgs@test.com';
        sbb.Email2__c = 'pgs1@test.com';
        sbbList.add(sbb);
        upsert sbbList;
        update bdList;
        
        wrapper.costType = 'G_GC_O_M';
        wrapper.billingType = 'Bilateral';
        wrapper.customerType = 'Vendor';
        
        BillingPublishController.getPreviewData(wrapper, '');

        wrapper.costType = 'GC_O_T';
        wrapper.billingType = 'Bilateral';
        wrapper.customerType = 'Client';
        wrapper.isEdit = true;
        BillingPublishController.getPreviewData(wrapper, '');
        
        wrapper.isEdit = false;
        
        BillingPublishController.getPreviewData(wrapper, '');

        Test.StopTest();
    }
   

    @isTest
    public static void cancelBillingTest() {
        Test.StartTest();               
        Test.setMock(HttpCalloutMock.class, new IF_SamrtBill_Mock()); 
        List<BillingDetail__c> bdList = [SELECT Id FROM BillingDetail__c];
        List<String> bdIDS = new List<String>();
        BillingPublishController.billingCancelValidation(bdIDS,'ACBillingNumber__c');
        for(BillingDetail__c bd : bdList){
            bdIDS.add(bd.Id);
        }
        BillingPublishController.cancelBilling(bdIDS, '', '');
        Test.StopTest();
    }
    
    

    @isTest
    public static void sendBillingTest3(){
        Test.setMock(HttpCalloutMock.class, new IF_SamrtBill_Mock());
        BillingPublishController.BillingSendWrapper wrapper = new BillingPublishController.BillingSendWrapper();
        List<BillingPublishController.BillingDetailWrapper> billingDetailWrapperList = new List<BillingPublishController.BillingDetailWrapper>();
        billingDetailWrapperList.add(new BillingPublishController.BillingDetailWrapper());
        wrapper.BillingDetails = billingDetailWrapperList;

        List<BillingDetail__c> bdList = [SELECT Id, ACBillingNumberFinal__c, MediaPlanDetail__c, MediaPlanDetail__r.MediaPlan__c FROM BillingDetail__c];
        MediaPlanDetail__c mediaPlanDetail = [SELECT Id, MediaPlan__c FROM MediaPlanDetail__c LIMIT 1];
        MediaPlan__c mediaPlan = [SELECT Id, Vendor__c, Client__c FROM MediaPlan__c LIMIT 1];
        Vendor__c vendor = [SELECT Id FROM Vendor__c LIMIT 1];   
        
        mediaPlan.Vendor__c = vendor.Id;        
        
        update mediaPlan;        
        
        // costType : AC, billingType : Bilateral, CustomerType : Vendor
        for(BillingDetail__c bd : bdList){
            wrapper.bdIDS.add(bd.Id); 
            bd.ACBillingNumberFinal__c = 'ACBillingNumberFinal__c';           
            bd.MediaPlanDetail__c = mediaPlanDetail.Id;
        }
        update bdList;
        wrapper.TotAmount = 1;
        wrapper.costType = 'MC';
        wrapper.billingType = 'Bilateral';
        wrapper.customerType = 'Client';        
        BillingPublishController.ClientWrapper ClientWrapper = new BillingPublishController.ClientWrapper();
        ClientWrapper.BusinessNumber = 'b';
        ClientWrapper.Name = '지멘스(주)';        
        wrapper.Client = ClientWrapper;
        Test.startTest();
        BillingPublishController.sendBilling(wrapper, false);        
        Test.stopTest();
    }

    @isTest
    public static void sendBillingTest() {
                      
        Test.setMock(HttpCalloutMock.class, new IF_SamrtBill_Mock());
        BillingPublishController.BillingSendWrapper wrapper = new BillingPublishController.BillingSendWrapper();
        List<BillingPublishController.BillingDetailWrapper> billingDetailWrapperList = new List<BillingPublishController.BillingDetailWrapper>();
        billingDetailWrapperList.add(new BillingPublishController.BillingDetailWrapper());
        wrapper.BillingDetails = billingDetailWrapperList;

        List<BillingDetail__c> bdList = [SELECT Id, ACBillingNumberFinal__c, MediaPlanDetail__c, MediaPlanDetail__r.MediaPlan__c FROM BillingDetail__c];
        MediaPlanDetail__c mediaPlanDetail = [SELECT Id, MediaPlan__c FROM MediaPlanDetail__c LIMIT 1];
        MediaPlan__c mediaPlan = [SELECT Id, Vendor__c, Client__c FROM MediaPlan__c LIMIT 1];
        Vendor__c vendor = [SELECT Id FROM Vendor__c LIMIT 1];   
        
        mediaPlan.Vendor__c = vendor.Id;        
        
        update mediaPlan;        
        
        // costType : AC, billingType : Bilateral, CustomerType : Vendor
        for(BillingDetail__c bd : bdList){
            wrapper.bdIDS.add(bd.Id); 
            bd.ACBillingNumberFinal__c = 'ACBillingNumberFinal__c';           
            bd.MediaPlanDetail__c = mediaPlanDetail.Id;
        }
        update bdList;

        wrapper.TotAmount = 1;
        wrapper.costType = 'AC';
        wrapper.billingType = 'Bilateral';
        wrapper.customerType = 'Vendor';        
        
        BillingPublishController.VendorWrapper VendorWrapper = new BillingPublishController.VendorWrapper();
        VendorWrapper.BusinessNumber = 'b';
        wrapper.Vendor = VendorWrapper;
        Test.StartTest();  
        BillingPublishController.sendBilling(wrapper, false);
        
        wrapper.customerType = 'Client';        
        BillingPublishController.ClientWrapper ClientWrapper = new BillingPublishController.ClientWrapper();
        ClientWrapper.BusinessNumber = 'b';
        ClientWrapper.Name = '지멘스(주)';
        wrapper.Client = ClientWrapper;
        wrapper.AmendCode = '04';
        
        BillingPublishController.sendBilling(wrapper, false);
        
        wrapper.costType = 'GC';
        wrapper.billingType = 'Consignment';        
        BillingPublishController.sendBilling(wrapper, false);

        BillingPublishController.sendBilling(wrapper, true);
        wrapper.costType = 'GC_AC_T';
        wrapper.billingType = 'Consignment';        
        BillingPublishController.sendBilling(wrapper, false);
        wrapper.costType = 'GCT';
        wrapper.billingType = 'Consignment';        
        BillingPublishController.sendBilling(wrapper, true);
        wrapper.costType = 'MC';
        wrapper.billingType = 'Consignment';        
        BillingPublishController.sendBilling(wrapper, false);
        
        Test.StopTest();
    }

    @isTest
    public static void sendBillingTest2(){
        Test.setMock(HttpCalloutMock.class, new IF_SamrtBill_Mock());
        BillingPublishController.BillingSendWrapper wrapper = new BillingPublishController.BillingSendWrapper();
        List<BillingPublishController.BillingDetailWrapper> billingDetailWrapperList = new List<BillingPublishController.BillingDetailWrapper>();
        billingDetailWrapperList.add(new BillingPublishController.BillingDetailWrapper());
        wrapper.BillingDetails = billingDetailWrapperList;

        List<BillingDetail__c> bdList = [SELECT Id, ACBillingNumberFinal__c, MediaPlanDetail__c, MediaPlanDetail__r.MediaPlan__c FROM BillingDetail__c];
        MediaPlanDetail__c mediaPlanDetail = [SELECT Id, MediaPlan__c FROM MediaPlanDetail__c LIMIT 1];
        MediaPlan__c mediaPlan = [SELECT Id, Vendor__c, Client__c FROM MediaPlan__c LIMIT 1];
        Vendor__c vendor = [SELECT Id FROM Vendor__c LIMIT 1];   
        
        mediaPlan.Vendor__c = vendor.Id;        
        
        update mediaPlan;        
        
        // costType : AC, billingType : Bilateral, CustomerType : Vendor
        for(BillingDetail__c bd : bdList){
            wrapper.bdIDS.add(bd.Id); 
            bd.ACBillingNumberFinal__c = 'ACBillingNumberFinal__c';           
            bd.MediaPlanDetail__c = mediaPlanDetail.Id;
        }
        update bdList;

        wrapper.TotAmount = 1;
        wrapper.costType = 'GC_AC_S';
        wrapper.billingType = 'Bilateral';
        wrapper.customerType = 'Client';        
        BillingPublishController.ClientWrapper ClientWrapper = new BillingPublishController.ClientWrapper();
        ClientWrapper.BusinessNumber = 'b';
        ClientWrapper.Name = '지멘스(주)';
        wrapper.Client = ClientWrapper;
        wrapper.AmendCode = '04';
        Test.startTest();
        BillingPublishController.sendBilling(wrapper, false);        
        Test.stopTest();
    }

    @isTest
    public static void reSendBillingTest() {
        Test.StartTest();        
        List<String> conversationIdList = new List<String>();
        List<String> emailList = new List<String>();
        BillingPublishController.reSendBilling(conversationIdList, emailList);
        Test.StopTest();
    }

    @isTest
    public static void isBillingEditCheckTest() {
        Test.StartTest();        
        List<BillingDetail__c> bdList = [SELECT Id, ACBillingNumberFinal__c, MediaPlanDetail__c, MediaPlanDetail__r.MediaPlan__c FROM BillingDetail__c];
        List<String> bdIDS = new List<String>();
        for(BillingDetail__c bd : bdList){
            bdIDS.add(bd.Id);
            bd.ACBillingNumberFinal__c  = 'ACBillingNumberFinal__c';
            bd.MCBillingNumberFinal__c  = 'MCBillingNumberFinal__c';                        
            bd.GCBillingNumberFinal__c  = 'GCBillingNumberFinal__c';             
        }

        update bdList;

        BillingPublishController.isBillingEditCheck(bdIDS, 'AC');
        BillingPublishController.isBillingEditCheck(bdIDS, 'MC');
        BillingPublishController.isBillingEditCheck(bdIDS, 'GC');

        for(BillingDetail__c bd : bdList){
            bdIDS.add(bd.Id);
            bd.ACBillingNumberFinal__c  = '';
            bd.ACBillingNumber__c       = 'ACBillingNumber__c';
            bd.MCBillingNumberFinal__c  = '';            
            bd.MCBillingNumber__c       = 'MCBillingNumber__c'; 
            bd.GCBillingNumberFinal__c  = ''; 
            bd.GCBillingNumber__c       = 'GCBillingNumber__c'; 
        }

        update bdList;

        BillingPublishController.isBillingEditCheck(bdIDS, 'AC');
        BillingPublishController.isBillingEditCheck(bdIDS, 'MC');
        BillingPublishController.isBillingEditCheck(bdIDS, 'GC');
        Test.StopTest();
    }
    

    @isTest
    public static void isBillingMinusCreateCheckTest() {
        Test.StartTest();      
        BillingPublishController.BillingSendWrapper wrapper = new BillingPublishController.BillingSendWrapper();  
        List<BillingPublishController.BillingDetailWrapper> billingDetailWrapperList = new List<BillingPublishController.BillingDetailWrapper>();
        billingDetailWrapperList.add(new BillingPublishController.BillingDetailWrapper());
        wrapper.BillingDetails = billingDetailWrapperList;

        BillingPublishController.BillingSendWrapper wrapper2 = new BillingPublishController.BillingSendWrapper();  
        List<BillingPublishController.BillingDetailWrapper> billingDetailWrapperList2 = new List<BillingPublishController.BillingDetailWrapper>();
        billingDetailWrapperList2.add(new BillingPublishController.BillingDetailWrapper());
        wrapper2.BillingDetails = billingDetailWrapperList2;

        BillingPublishController.BillingSendWrapper wrapper3 = new BillingPublishController.BillingSendWrapper();  
        List<BillingPublishController.BillingDetailWrapper> billingDetailWrapperList3 = new List<BillingPublishController.BillingDetailWrapper>();
        billingDetailWrapperList3.add(new BillingPublishController.BillingDetailWrapper());
        wrapper3.BillingDetails = billingDetailWrapperList3;

        List<BillingDetail__c> bdList = [SELECT Id, ACBillingNumberFinal__c, MediaPlanDetail__c, MediaPlanDetail__r.MediaPlan__c FROM BillingDetail__c];
        MediaPlanDetail__c mediaPlanDetail = [SELECT Id, MediaPlan__c FROM MediaPlanDetail__c LIMIT 1];
        MediaPlan__c mediaPlan = [SELECT Id, Vendor__c, Client__c FROM MediaPlan__c LIMIT 1];
        Vendor__c vendor = [SELECT Id FROM Vendor__c LIMIT 1];        
        mediaPlan.Vendor__c = vendor.Id;        
        
        update mediaPlan;        
        
        // costType : AC, billingType : Bilateral, CustomerType : Vendor
        for(BillingDetail__c bd : bdList){
            wrapper.bdIDS.add(bd.Id);             
            bd.ACBillingNumber__c = 'ACBillingNumber__c';           
            bd.MediaPlanDetail__c = mediaPlanDetail.Id;            
        }

        update bdList;

        List<BillingDetail__c> bdList2 = [SELECT Id, ACBillingNumberFinal__c, MCBillingNumberFinal__c, MediaPlanDetail__c, MediaPlanDetail__r.MediaPlan__c FROM BillingDetail__c];
        MediaPlanDetail__c mediaPlanDetail2 = [SELECT Id, MediaPlan__c FROM MediaPlanDetail__c LIMIT 1];
        MediaPlan__c mediaPlan2 = [SELECT Id, Vendor__c, Client__c FROM MediaPlan__c LIMIT 1];
        Vendor__c vendor2 = [SELECT Id FROM Vendor__c LIMIT 1];        
        mediaPlan2.Vendor__c = vendor2.Id;        
        
        update mediaPlan2;        
        
        // costType : AC, billingType : Bilateral, CustomerType : Vendor
        for(BillingDetail__c bd : bdList2){
            wrapper2.bdIDS.add(bd.Id);             
            bd.MCBillingNumberFinal__c = 'MCBillingNumberFinal__c';           
            bd.MediaPlanDetail__c = mediaPlanDetail2.Id;            
        }

        update bdList2;

        List<BillingDetail__c> bdList3 = [SELECT Id, ACBillingNumberFinal__c, GCBillingNumberFinal__c, MediaPlanDetail__c, MediaPlanDetail__r.MediaPlan__c FROM BillingDetail__c];
        MediaPlanDetail__c mediaPlanDetail3 = [SELECT Id, MediaPlan__c FROM MediaPlanDetail__c LIMIT 1];
        MediaPlan__c mediaPlan3 = [SELECT Id, Vendor__c, Client__c FROM MediaPlan__c LIMIT 1];
        Vendor__c vendor3 = [SELECT Id FROM Vendor__c LIMIT 1];        
        mediaPlan3.Vendor__c = vendor3.Id;        
        
        update mediaPlan3;        
        
        // costType : AC, billingType : Bilateral, CustomerType : Vendor
        for(BillingDetail__c bd : bdList3){
            wrapper3.bdIDS.add(bd.Id);             
            bd.GCBillingNumberFinal__c = 'GCBillingNumberFinal__c';           
            bd.MediaPlanDetail__c = mediaPlanDetail3.Id;            
        }

        update bdList3;

        SmartBill_Billing__c sb = new SmartBill_Billing__c();   
        sb.Name = 'ACBillingNumber__c';
        sb.TotAmount__c = 0;
        sb.TotTax__c = 0;
        sb.TotCost__c = 0;
        insert sb;

        SmartBill_Billing_Details__c sbd = new SmartBill_Billing_Details__c();
        sbd.SmartBill_Billing__c = sb.Id;
        sbd.CommissionForBilling__c = 0;
        sbd.Tax__c = 0;
        insert sbd;

        wrapper.costType = 'AC';
        wrapper.AmendCode = '01';
        BillingPublishController.isBillingMinusCreateCheck(wrapper);

        wrapper2.costType = 'MC';
        wrapper2.AmendCode = '01';
        BillingPublishController.isBillingMinusCreateCheck(wrapper2);

        wrapper3.costType = 'GC';
        wrapper2.AmendCode = '01';
        BillingPublishController.isBillingMinusCreateCheck(wrapper3);

        wrapper3.costType = 'GC_AC_S';
        wrapper2.AmendCode = '01';
        BillingPublishController.isBillingMinusCreateCheck(wrapper3);
        
        Test.StopTest();
    }

    @isTest
    public static void isSingleBillingTest() {
        Test.StartTest();        
        List<BillingDetail__c> bdList = [SELECT Id, ACBillingNumberFinal__c, MediaPlanDetail__c, MediaPlanDetail__r.MediaPlan__c FROM BillingDetail__c];
        List<String> wrapper = new List<String>();
        String costType = 'AC';

        for(BillingDetail__c bd : bdList){
            wrapper.add(bd.Id);             
        }

        BillingPublishController.isSingleBilling(wrapper, 'Consignment', costType);
        BillingPublishController.isSingleBilling(wrapper, 'test', costType);
        costType = 'MC';
        BillingPublishController.isSingleBilling(wrapper, 'test', costType);
        Test.StopTest();
    }

    @isTest
    public static void convertToObjectTest() {
        Test.StartTest();        
        BillingPublishController.BillingSendWrapper wrapper = new BillingPublishController.BillingSendWrapper();
        wrapper.Vendor = new BillingPublishController.VendorWrapper();
        wrapper.Client = new BillingPublishController.ClientWrapper();
        String IssueID;
        String ConversationId;
        BillingPublishController.convertToObject(wrapper, IssueID, ConversationId);
        Test.StopTest();
    }
    
    @isTest
    public static void convertToWrapperTest() {
        Test.StartTest();        
        SmartBill_Billing__c billing = new SmartBill_Billing__c();
        billing.AmendCode__c = '01';
        List<SmartBill_Billing_Details__c> billingDetaileList = new List<SmartBill_Billing_Details__c>();
        Boolean isMinus;
        BillingPublishController.convertToWrapper(billing, billingDetaileList, isMinus);

        billing.AmendCode__c = '02';
        BillingPublishController.convertToWrapper(billing, billingDetaileList, isMinus);

        billing.AmendCode__c = '03';
        BillingPublishController.convertToWrapper(billing, billingDetaileList, isMinus);

        billing.AmendCode__c = '04';
        BillingPublishController.convertToWrapper(billing, billingDetaileList, isMinus);

        billing.AmendCode__c = '05';
        BillingPublishController.convertToWrapper(billing, billingDetaileList, isMinus);

        billing.AmendCode__c = '06';
        BillingPublishController.convertToWrapper(billing, billingDetaileList, isMinus);
        Test.StopTest();
    }

    @isTest
    public static void getReSendWrapperTest() {
        Test.StartTest();  
        SmartBill_Billing__c sb = new SmartBill_Billing__c();   
        sb.Name = 'SmartBillingNumber';
        insert sb;

        SmartBill_Billing_Details__c sbd = new SmartBill_Billing_Details__c();
        sbd.SmartBill_Billing__c = sb.Id;
        insert sbd;

        String SmartBillingNumber = sb.Name;   
        BillingPublishController.getReSendWrapper(SmartBillingNumber);
        Test.StopTest();
    }

    @isTest
    public static void formatedBusinessNumTest() {
        Test.StartTest();     
        String SmartBillingNumber;   
        BillingPublishController.formatedBusinessNum('Sbbsfds');
        Test.StopTest();
    }

    @isTest
    public static void getLVMHClientTest() {
        Test.StartTest();
        List<Client__c> clientList = [SELECT Id FROM Client__c];
        BillingPublishController.ClientWrapper clientWrapper = new BillingPublishController.ClientWrapper();
        clientWrapper.BusinessNumber = 'b';

        BillingPublishController.getLVMHClient(clientList[0].Id, clientWrapper);
        Test.StopTest();
    }

    @isTest
    public static void getGroupMVendorTest() {
        Test.StartTest();
        List<Vendor__c> vendorList = [SELECT Id FROM Vendor__c];
        
        BillingPublishController.VendorWrapper vendorWrapper = new BillingPublishController.VendorWrapper();
        vendorWrapper.BusinessNumber = 'b';

        BillingPublishController.getGroupMVendor(vendorList[0].Id, vendorWrapper);
        Test.StopTest();
    }
}