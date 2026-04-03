public with sharing class UTIL_CommonClass {
    public UTIL_CommonClass() {

    }
    // // path 컴포넌트 
    // @AuraEnabled
    // public static Map<String,String> getStage(String recordId, String fieldName){
    //     try {
    //         String objectName = Id.valueOf(recordId).getSObjectType().getDescribe().getName();
    //         String query = 'SELECT' +' Id,'+ fieldName+' FROM ' +objectName + ' WHERE Id =\''+recordId+'\'';  
    //         Map<String,String> fieldMapReturn = new Map<String,String>();
    //         Schema.SObjectType objType = Schema.getGlobalDescribe().get(objectName); 
    //         Schema.DescribeSObjectResult objDescribe = objType.getDescribe();
    //         Map<String, Schema.SObjectField> fieldMap = objDescribe.fields.getMap();
    //         Schema.DescribeFieldResult fieldDescribe = fieldMap.get(fieldName).getDescribe();
    //         List<Schema.PicklistEntry> picklistValues = fieldDescribe.getPicklistValues();
    //         for (Schema.PicklistEntry ple : picklistValues) {
    //             System.debug('Label: ' + ple.getLabel() + ', Value: ' + ple.getValue());
    //             fieldMapReturn.put(ple.getLabel(),ple.getValue());
    //         }
    //         for(sObject obj : Database.query(query)) {
    //             fieldMapReturn.put(fieldName, (String)obj.get(fieldName));    
    //         }
            
    //         return fieldMapReturn;
    //     } catch (Exception e) {
    //         throw new AuraHandledException(e.getMessage());
    //     }
    // }

    public static Boolean hasCustomPermission(String customPermission) {
        List<PermissionSetAssignment> assignment = [SELECT Id 
            FROM PermissionSetAssignment  
            WHERE PermissionSet.Name=:customPermission 
            AND AssigneeId =:UserInfo.getUserId()
        ];

        return assignment.size() > 0 ? true : false;//FeatureManagement.checkPermission(perSet.Name);
    }

    public static String getCustomFieldNames(Schema.SObjectType objType,  Set<String> excludeFields) {
        String s = '';
        String delimiter = '';
        Map<string,Sobjectfield> fieldMap = objType.getDescribe().fields.getmap();
        for (String fieldName : fieldMap.keySet()) {
            if (fieldName.endsWith('__c') && (excludeFields == null || !excludeFields.contains(fieldName))) {
                s += delimiter + fieldName;
                delimiter = ', ';
            }
        }
        return s;
    }
}