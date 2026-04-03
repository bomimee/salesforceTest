/**
 * @description       : 
 * @author            : 
 * @last modified on  : 2024-09-11
 * @last modified by  : chungwoo.lee@sobetec.com
**/
public with sharing class UserTriggerHandler extends TriggerHandler{

    public UserTriggerHandler() {

    }

    public override void onAfterInsert(List<sObject> news){
        if(isExecuting){

            

            List<User> userList = (List<User>) news;
            List<Employee__c> empList = new List<Employee__c>();

            // System.debug('userList :: ' + userList);

            Map<Id, String> roleIdToNameMap = new Map<Id, String>();
            Map<Id, String> profileIdToNameMap = new Map<Id, String>();

            for (UserRole role : [SELECT Id, DeveloperName FROM UserRole]) {
                roleIdToNameMap.put(role.Id, role.DeveloperName);
            }

            for (Profile profile : [SELECT Id, Name FROM Profile]) {
                profileIdToNameMap.put(profile.Id, profile.Name);
            }


            for (User newUser : userList) {

                Employee__c newEmp = new Employee__c();

                newEmp.User__c = newUser.ID;

                if (newUser.FirstName != null) {
                    newEmp.Name = newUser.LastName + newUser.FirstName;
                    }else{
                        newEmp.Name = newUser.LastName;
                    }

                newEmp.Username__c = newUser.Username;
                newEmp.Title__c = newUser.Title;


                String userRoleName = roleIdToNameMap.get(newUser.UserRoleId);
                if (userRoleName != null) {
                    newEmp.Role__c = userRoleName;
                }
            
                String profileName = profileIdToNameMap.get(newUser.ProfileId);
                if (profileName != null) {
                    newEmp.Profile__c = profileName;
                }

                newEmp.Phone__c = newUser.Phone;
                newEmp.Nickname__c = newUser.CommunityNickname;
                newEmp.Mobile__c = newUser.MobilePhone;
                newEmp.Fax__c = newUser.Fax;
                newEmp.EmployeeNo__c = newUser.EmployeeNumber;
                newEmp.Email__c = newUser.Email;
                newEmp.Division__c = newUser.Division;
                newEmp.Department__c = newUser.Department;
                newEmp.Company__c = newUser.CompanyName;
                newEmp.Alias__c = newUser.Alias;
                //newEmp.IsActive__c = newUser.IsActive;

                empList.add(newEmp);


            }

            String empListJson = JSON.serialize(empList);
            createEmpFuture(empListJson);


        }
    }
    

    @future
    public static void createEmpFuture(String empListJson) {
        try {
            List<Employee__c> empList = (List<Employee__c>) JSON.deserialize(empListJson, List<Employee__c>.class);
            insert empList;

            //에러 발생 테스트
            throw new applicationException('에러 발생!!!!');


        } catch (Exception e) {
            System.debug('Exception : ' + e.getMessage());
    
            List<EmployeeHistory__c> empHistoryList = new List<EmployeeHistory__c>();
            List<Employee__c> empList = (List<Employee__c>) JSON.deserialize(empListJson, List<Employee__c>.class);
    
            for (Employee__c emp : empList) {
                
                EmployeeHistory__c newEmp = new EmployeeHistory__c();
    
                if (emp.Name != null) {
                    newEmp.Name = emp.Name;
                }
    
                newEmp.Alias__c = emp.Alias__c;
                newEmp.Username__c = emp.Username__c;
                newEmp.EmployeeNo__c = emp.EmployeeNo__c;
                newEmp.ReasonOfFailure__c = e.getMessage();
                newEmp.User__c = emp.User__c;
    
                empHistoryList.add(newEmp);
            }
    
            insert empHistoryList;
        }
    }
    public override void onBeforeUpdate(List<sObject> olds, List<sObject> news, Map<Id, sObject> oldMap, Map<Id, sObject> newMap){		
        List<User> uList = (List<User>) news;
        Set<String> uIds = new Set<String>();
        for(User u : uList) {
            User oldUser = (User)oldMap.get(u.Id);
            if(u.IsActive == false && oldUser.IsActive == true) {
                uIds.add(u.Id);
            }
        }
        if(uIds.size() > 0) {
            List<User> ManagerList = [SELECT Id FROM User WHERE ManagerId IN :uIds AND IsActive = true]; 
            if(ManagerList != null && ManagerList.size() > 0) {
                for(User u : uList) {
                    u.addError('The user is registered as the manager of another user.');
                }
            }
        }
    }

    public override void onAfterUpdate(List<sObject> olds, List<sObject> news, Map<Id, sObject> oldMap, Map<Id, sObject> newMap) {
        if(isExecuting){
            System.debug('===== Update User Trigger =====');
            List<User> userList = (List<User>) news;
            System.debug('New User List ========== '+userList);

            Set<Id> userIds = new Set<Id>();
            List<Employee__c> empUpdateList = new List<Employee__c>();
        
            for (User user : userList) {
                userIds.add(user.Id);
            }

            List<User> queryUsers = [
                SELECT Id, FirstName, LastName, Username, Title, Phone, CommunityNickname, MobilePhone, 
                    Fax, EmployeeNumber, Email, Division, Department, CompanyName, Alias, UserRole.Name, Profile.Name
                FROM User
                WHERE Id IN :userIds
            ];
        
            Map<Id, Employee__c> empMap = new Map<Id, Employee__c>([
                SELECT 
                    Id, User__c, Name, Username__c, Title__c, Phone__c, Nickname__c, Mobile__c, 
                    Fax__c, EmployeeNo__c, Email__c, Division__c, Department__c, Company__c, Alias__c, Role__c
                FROM Employee__c
                WHERE User__c IN :userIds
            ]);

            System.debug('empMap ========== '+empMap);
        
            for (User user : queryUsers) {
                for(Employee__c emp : empMap.values()) {
                    if (emp.User__c == user.Id) {
                        if (user.FirstName != null && user.LastName != null) {
                            emp.Name = user.LastName + user.FirstName;
                        } else if (user.LastName != null) {
                            emp.Name = user.LastName;
                        }
                        emp.Username__c = user.Username;
                        emp.Title__c = user.Title;
                        emp.Phone__c = user.Phone;
                        emp.Nickname__c = user.CommunityNickname;
                        emp.Mobile__c = user.MobilePhone;
                        emp.Fax__c = user.Fax;
                        emp.EmployeeNo__c = user.EmployeeNumber;
                        emp.Email__c = user.Email;
                        emp.Division__c = user.Division;
                        emp.Department__c = user.Department;
                        emp.Company__c = user.CompanyName;
                        emp.Alias__c = user.Alias;
                        emp.Role__c = user.UserRole.Name;
                        emp.Profile__c = user.Profile.Name;
                        
                        System.debug('New Employee ========= '+emp);
                        empUpdateList.add(emp);
                    }
                }
            }

            System.debug('Update List ========== '+empUpdateList);

            if (!empUpdateList.isEmpty()) {
                updateEmpFuture(JSON.serialize(empUpdateList));
            }
        }
    }
    
    @future
    public static void updateEmpFuture(String empListJson) {
        try {
            List<Employee__c> empList = (List<Employee__c>) JSON.deserialize(empListJson, List<Employee__c>.class);
            update empList;

            //에러 발생 테스트
            // throw new applicationException('Error Set');


        } catch (Exception e) {
            System.debug('Exception : ' + e.getMessage());
    
            List<EmployeeHistory__c> empHistoryList = new List<EmployeeHistory__c>();
            List<Employee__c> empList = (List<Employee__c>) JSON.deserialize(empListJson, List<Employee__c>.class);
    
            for (Employee__c emp : empList) {
                
                EmployeeHistory__c newEmp = new EmployeeHistory__c();
    
                if (emp.Name != null) {
                    newEmp.Name = emp.Name;
                }
    
                newEmp.Alias__c = emp.Alias__c;
                newEmp.Username__c = emp.Username__c;
                newEmp.EmployeeNo__c = emp.EmployeeNo__c;
                newEmp.ReasonOfFailure__c = e.getMessage();
                newEmp.User__c = emp.User__c;
    
                empHistoryList.add(newEmp);
            }
    
            update empHistoryList;
        }
    }

    
    public class applicationException extends Exception {}
    
}

// @future
// public static void createEmpFuture(String empListJson) {

    //     try{
    //         List<Employee__c> empList = (List<Employee__c>) JSON.deserialize(empListJson, List<Employee__c>.class);
    //         insert empList;

    //     }catch(Exception e){
    //         System.debug('Exception : ' + e.getMessage());

    //             EmployeeHistory__c newEmp = new EmployeeHistory__c();

    //             if (newUser.FirstName != null) {
    //                 newEmp.Name = newUser.LastName + newUser.FirstName;
    //                 }else{
    //                     newEmp.Name = newUser.LastName;
    //                 }

    //             newEmp.Alias__c = newUser.Alias;
    //             newEmp.Username__c = newUser.Username;
    //             newEmp.EmployeeNo__c = newUser.EmployeeNumber;
    //             newEmp.ReasonOfFailure__c = e.getMessage();
    //             newEmp.User__c = newUser.ID;

    //             empHistoryList.add(newEmp);

    //         insert empHistoryList;

    //     }
    // }


// }