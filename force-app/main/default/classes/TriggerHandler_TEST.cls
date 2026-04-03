@isTest
public with sharing class TriggerHandler_TEST {
    @TestSetup
    static void makeData(){
        TriggerSetting__c ts = new TriggerSetting__c();
        ts.isActive__c = true;
        ts.SetupOwnerId = UserInfo.getOrganizationId();
        insert ts;
    }

    

    @isTest
    static void testBeforeInsertMethod() {
        Test.startTest();
        TriggerManager.prepare();
        TriggerManager.instance.isExecuting = true;
        TriggerManager.instance.operationType = TriggerOperation.BEFORE_INSERT;
        TriggerManager.instance.bind( new testTriggerHanlder() )
        .execute();
        Test.stopTest();
    }
    @isTest
    static void testAfterInsertMethod() {
        Test.startTest();
        TriggerManager.prepare();
        TriggerManager.instance.isExecuting = true;
        TriggerManager.instance.operationType = TriggerOperation.AFTER_INSERT;
        TriggerManager.instance.bind( new testTriggerHanlder() )
        .execute();
        Test.stopTest();
    }
    @isTest
    static void testBeforeUpdateMethod() {
        Test.startTest();
        TriggerManager.prepare();
        TriggerManager.instance.isExecuting = true;
        TriggerManager.instance.operationType = TriggerOperation.BEFORE_UPDATE;
        TriggerManager.instance.bind( new testTriggerHanlder() )
        .execute();
        Test.stopTest();
    }
    @isTest
    static void testAfterUpdateMethod() {
        Test.startTest();
        TriggerManager.prepare();
        TriggerManager.instance.isExecuting = true;
        TriggerManager.instance.operationType = TriggerOperation.AFTER_UPDATE;
        TriggerManager.instance.bind( new testTriggerHanlder() )
        .execute();
        Test.stopTest();
    }
    @isTest
    static void testBeforeDeleteMethod() {
        Test.startTest();
        TriggerManager.prepare();
        TriggerManager.instance.isExecuting = true;
        TriggerManager.instance.operationType = TriggerOperation.BEFORE_DELETE;
        TriggerManager.instance.bind( new testTriggerHanlder() )
        .execute();
        Test.stopTest();
    }
    @isTest
    static void testAfterDeleteMethod() {
        Test.startTest();
        TriggerManager.prepare();
        TriggerManager.instance.isExecuting = true;
        TriggerManager.instance.operationType = TriggerOperation.AFTER_DELETE;
        TriggerManager.instance.bind( new testTriggerHanlder() )
        .execute();
        Test.stopTest();
    }
    @isTest
    static void testAfterUnDeleteMethod() {
        Test.startTest();
        TriggerManager.prepare();
        TriggerManager.instance.isExecuting = true;
        TriggerManager.instance.operationType = TriggerOperation.AFTER_UNDELETE;
        TriggerManager.instance.bind( new testTriggerHanlder() )
        .execute();
        Test.stopTest();
    }
    @isTest
    static void testEtcMethod() {
        Test.startTest();
        new TriggerHandler(true, TriggerOperation.BEFORE_INSERT);
        TriggerHandler th = new TriggerHandler();
        TriggerHandler.bypass('bypassTriggerHandler');
        TriggerHandler.clearBypass('bypassTriggerHandler');
        TriggerHandler.isBypassed('bypassTriggerHandler');
        TriggerHandler.clearAllBypasses();
        th.onBeforeInsert( new Account(Name = 'TEST Account') );
        th.onAfterInsert( new Account(Name = 'TEST Account') );
        th.onBeforeUpdate( new Account(Name = 'TEST Account'), new Account(Name = 'TEST Account2'));
        th.onAfterUpdate( new Account(Name = 'TEST Account'), new Account(Name = 'TEST Account2'));
        th.onBeforeDelete( new Account(Name = 'TEST Account') );
        th.onAfterDelete( new Account(Name = 'TEST Account') );
        th.onAfterUndelete( new Account(Name = 'TEST Account') );


        System.debug( TriggerManager.avoidRecursion() );
        System.debug( TriggerManager.avoidRecursion() );
        // TriggerManager.instance.bind(new TriggerHandler(), false).execute();

        Test.stopTest();
    }
    @isTest
    static void testErrorMethod() {
        Test.startTest();
        TriggerManager.prepare()
        .bind( new testTriggerHanlderError(), false )
        .execute();
        Test.stopTest();
    }

    public with sharing class testTriggerHanlder extends TriggerHandler {}
    public with sharing class testTriggerHanlderError extends TriggerHandler {}

}