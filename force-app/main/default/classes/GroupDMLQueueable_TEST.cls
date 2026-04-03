@IsTest
private class GroupDMLQueueable_TEST {

    // ---- Helpers ----------------------------------------------------------

    private static User newUser(String alias){
        Profile p = [SELECT Id FROM Profile WHERE Name LIKE 'System Administrator' LIMIT 1];
        return new User(
            LastName = 'User_' + alias,
            Alias = alias.left(8),
            Email = alias + '@test.example.com',
            Username = alias + DateTime.now().getTime() + '@test.example.com',
            TimeZoneSidKey = 'Asia/Seoul',
            LocaleSidKey = 'ko_KR',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'ko',
            ProfileId = p.Id
        );
    }

    private static Group newPublicGroup(String devName){
        Group g = new Group(
            Name = 'PG_' + devName,
            DeveloperName = devName,
            Type = 'Regular' // Public Group
        );
        insert g;
        return g;
    }
    private static Group newPublicGroup2(String devName){
        Group g = new Group(
            Name = 'PG_' + devName,
            DeveloperName = devName,
            Type = 'Regular' // Public Group
        );
        insert g;
        return g;
    }

    // 공용 준비 데이터
    @testSetup
    static void setup(){
        insert newUser('u_apr_1');
        insert newUser('u_apr_2');
        newPublicGroup('PG_FOR_TEST');
        newPublicGroup2('PG_FOR_TEST2');
    }

    // ---- Tests ------------------------------------------------------------

    @IsTest
    static void test_insert_group_members(){
        // 준비: 유저 2명, Public Group
        User u1 = [SELECT Id FROM User WHERE Alias = 'u_apr_1' LIMIT 1];
        User u2 = [SELECT Id FROM User WHERE Alias = 'u_apr_2' LIMIT 1];
        Group g  = [SELECT Id FROM Group WHERE DeveloperName='PG_FOR_TEST' LIMIT 1];

        // 실행: insert 분기 (isNextQueued=false)
        Set<String> userIds = new Set<String>{ u1.Id, u2.Id };

        Test.startTest();
        Id jobId = System.enqueueJob(new GroupDMLQueueable(
            /*recordId*/ null,
            /*approvalGroupId*/ g.Id,
            /*userIds*/ userIds,
            /*dmlType*/ 'insert'
        ));
        Test.stopTest();
    }

    @IsTest
    static void test_delete_group_members(){
        // 준비: 기존 멤버가 있는 상태를 만든다
        User u1 = [SELECT Id FROM User WHERE Alias = 'u_apr_1' LIMIT 1];
        User u2 = [SELECT Id FROM User WHERE Alias = 'u_apr_2' LIMIT 1];
        Group g  = [SELECT Id FROM Group WHERE DeveloperName='PG_FOR_TEST' LIMIT 1];

        // 선행: insert 멤버
        List<GroupMember> seed = new List<GroupMember>{
            new GroupMember(GroupId=g.Id, UserOrGroupId=u1.Id),
            new GroupMember(GroupId=g.Id, UserOrGroupId=u2.Id)
        };
        insert seed;

        Test.startTest();
        Id jobId = System.enqueueJob(new GroupDMLQueueable(
            /*recordId*/ null,
            /*approvalGroupId*/ g.Id,
            /*userIds*/ new Set<String>(), // 사용 안 함
            /*dmlType*/ 'delete'
        ));
        Test.stopTest();
    }

    @IsTest
    static void test_update_branch_noop(){
        // 준비
        Group g  = [SELECT Id FROM Group WHERE DeveloperName='PG_FOR_TEST' LIMIT 1];

        Test.startTest();
        Id jobId = System.enqueueJob(new GroupDMLQueueable(
            /*recordId*/ null,
            /*approvalGroupId*/ g.Id,
            /*userIds*/ new Set<String>(),
            /*dmlType*/ 'update'
        ));
        Test.stopTest();
    }

    @IsTest
    static void test_insert_isNextQueued_false_explicit_ctor(){
        // 이 케이스는 풀 파라미터 생성자 사용 + isNextQueued=false 경로 확인
        User u1 = [SELECT Id FROM User WHERE Alias = 'u_apr_1' LIMIT 1];
        Group g  = [SELECT Id FROM Group WHERE DeveloperName='PG_FOR_TEST' LIMIT 1];

        Set<String> userIds = new Set<String>{ u1.Id };
        List<String> emails = new List<String>();

        Test.startTest();
        Id jobId = System.enqueueJob(new GroupDMLQueueable(
            /*recordId*/ 'a0Xfake000000001AAA', // 레코드 의존 없음
            /*approvalGroupId*/ g.Id,
            /*emailList*/ emails,
            /*processDefinitionNameOrId*/ null,
            /*userIds*/ userIds,
            /*dmlType*/ 'insert',
            /*isNextQueued*/ false // 핵심: 후속 Queueable 미실행
        ));
        Test.stopTest();

        System.assertNotEquals(null, jobId);
        Integer cnt = [SELECT COUNT() FROM GroupMember WHERE GroupId = :g.Id AND UserOrGroupId IN :userIds];
        System.assertEquals(1, cnt, '한 명이 그룹 멤버로 추가되어야 함');
    }

    @isTest
    static void test1(){ 
        User u1 = [SELECT Id FROM User WHERE Alias = 'u_apr_1' LIMIT 1];
        User u2 = [SELECT Id FROM User WHERE Alias = 'u_apr_2' LIMIT 1];
        Group g  = [SELECT Id FROM Group WHERE DeveloperName='PG_FOR_TEST' LIMIT 1];

        // 실행: insert 분기 (isNextQueued=false)
        Set<String> userIds = new Set<String>{ 'asdasd', 'testetest' };

        // 실행: update 분기(현재는 로그만 남김)
        Test.startTest();
        try {
            Id jobId = System.enqueueJob(new GroupDMLQueueable(
                /*recordId*/ null,
                /*approvalGroupId*/ g.Id,
                /*userIds*/ userIds,
                /*dmlType*/ 'insert'
            ));
        } catch (Exception e) {
            System.debug('test111');
        }
        
        Test.stopTest();
    }
}