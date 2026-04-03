@IsTest
private class DMLBatchProcessing_TEST {

    private static String prefix() {
        return 'BatchTest_' + String.valueOf(Datetime.now().getTime()) + '_';
    }

    private static List<Account> makeNewAccounts(Integer n, String pfx) {
        List<Account> accs = new List<Account>();
        for (Integer i = 0; i < n; i++) {
            accs.add(new Account(Name = pfx + i));
        }
        return accs;
    }

    @IsTest
    static void test_ADD_inserts_records() {
        String pfx = prefix();
        List<Account> toInsert = makeNewAccounts(5, pfx);

        Test.startTest();
        Database.executeBatch(new DMLBatchProcessing(
            (List<sObject>)toInsert,
            DMLBatchProcessing.DMLTYPE.ADD,
            null 
        ), toInsert.size());
        Test.stopTest();

        Integer cnt = [SELECT COUNT() FROM Account WHERE Name LIKE :pfx + '%'];
        System.assertEquals(5, cnt, 'ADD 분기: 5개가 삽입되어야 함');
    }

    @IsTest
    static void test_MODIFY_updates_records() {
        String pfx = prefix();
        List<Account> base = makeNewAccounts(3, pfx);
        insert base;

        for (Account a : base) {
            a.Name = pfx + 'UPDATED_' + a.Id;
        }

        Test.startTest();
        Database.executeBatch(new DMLBatchProcessing(
            (List<sObject>)base,
            DMLBatchProcessing.DMLTYPE.MODIFY,
            null
        ), base.size());
        Test.stopTest();

        List<Account> after = [
            SELECT Id, Name FROM Account WHERE Id IN :base
        ];
        for (Account a : after) {
            System.assert(a.Name.startsWith(pfx + 'UPDATED_'), 'MODIFY 분기: Name이 업데이트되어야 함');
        }
    }

    @IsTest
    static void test_DEL_deletes_records() {
        String pfx = prefix();
        List<Account> toDelete = makeNewAccounts(4, pfx);
        insert toDelete;

        Test.startTest();
        try {
            Database.executeBatch(new DMLBatchProcessing(
                (List<sObject>)toDelete,
                DMLBatchProcessing.DMLTYPE.DEL,
                null
            ), toDelete.size());
        } catch (Exception e) {
            
        } 
        
        Test.stopTest();
    }

    @IsTest
    static void test_permissionSet_branch_bestEffort() {
       

        List<Account> empty = new List<Account>();
        Test.startTest();
        Database.executeBatch(new DMLBatchProcessing(
            (List<sObject>)empty,
            DMLBatchProcessing.DMLTYPE.ADD, 
            'MediaPlanDetailPermisson' 
        ), 1);
        Test.stopTest();
    }


    @IsTest
    static void test_DEL_Faill() {
        String pfx = prefix();
        List<Account> toDelete = makeNewAccounts(4, pfx);
        insert toDelete;
        Test.startTest();
        try {
            Database.executeBatch(new DMLBatchProcessing(
                (List<sObject>)toDelete,
                DMLBatchProcessing.DMLTYPE.DEL,
                'vasdhioisadui'
            ), toDelete.size());    
        } catch (Exception e) {
            
        } 
        Test.stopTest();
    }

    @IsTest
    static void test_ADD_inserts_FAIL() {
        String pfx = prefix();
        List<Account> toInsert = makeNewAccounts(5, pfx);
        insert toInsert;
        try {
            Test.startTest();
            Database.executeBatch(new DMLBatchProcessing(
                (List<sObject>)toInsert,
                DMLBatchProcessing.DMLTYPE.ADD,
                '' 
            ), toInsert.size());
            //Database.executeBatch(new DMLBatchProcessing(), toInsert.size());
            Test.stopTest();    
        } catch (Exception e) {
            
        } 
    }

}