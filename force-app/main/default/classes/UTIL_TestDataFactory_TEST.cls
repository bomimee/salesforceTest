@isTest
public class UTIL_TestDataFactory_TEST {
    static Account acc;
    static Contact con;
    static User u;
    static {
        acc = new Account(Name = 'test', OwnerId = UserInfo.getUserId());
        insert acc;
        
        con = new Contact(FirstName = 'test', LastName = 'test',  Email = 'test@test.com',  AccountId = acc.Id);
        insert con;

    }
    public static testMethod void testMethod01() {
        Test.startTest();
        String profileName = 'Planner Profile';
        UTIL_TestDataFactory.getProfile(profileName);
        UTIL_TestDataFactory.createTestUser(profileName);
        UTIL_TestDataFactory.createTestUser(profileName, 'CEO');
        UTIL_TestDataFactory.createTestUser(profileName, 'CEO', '');
        UTIL_TestDataFactory.CreateCommunityUser(profileName, con.Id);
        UTIL_TestDataFactory.createNumOfAccounts(1);
        UTIL_TestDataFactory.createNumOfContacts(1);
        UTIL_TestDataFactory.createNumOfContacts(1, acc.Id);
        UTIL_TestDataFactory.createNumOfLeads(1);

        // 데이터 생성 //
        UTIL_TestDataFactory.setData();

        
        Test.stopTest();
    }
}