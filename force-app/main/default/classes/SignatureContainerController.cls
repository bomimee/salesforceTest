public without sharing class SignatureContainerController {
    
    @AuraEnabled
    public static boolean saveSignatureNew(String signatureBody, id parentId) {
        try {
            System.debug('>>>>> saveSignatureNew start >>>>>>>>>>');
            
            // Create Salesforce File
            // Insert ContentVersion
            ContentVersion cVersion = new ContentVersion();
            cVersion.ContentLocation = 'S'; // S-Document is in Salesforce. E-Document is outside of Salesforce. L-Document is on a Social Netork.
            cVersion.PathOnClient = 'Signature-'+System.now() +'.png';//File name with extention
            cVersion.Origin = 'H';// C-Content Origin. H-Chatter Origin.
            // cVersion.OwnerId = attach.OwnerId; // Owner of the file
            String Title = 'Signature-' + System.now();
            cVersion.Title = Title + '.png';// Name of the file
            cVersion.VersionData = EncodingUtil.base64Decode(signatureBody); // File content
            Insert cVersion;
            
            // After saved the Content Verison, get the ContentDocumentId
            Id conDocument = [SELECT ContentDocumentId FROM ContentVersion WHERE Id =:cVersion.Id].ContentDocumentId;
            
            // Insert ContentDocumentLink
            ContentDocumentLink cDocLink = new ContentDocumentLink();
            cDocLink.ContentDocumentId = conDocument; // Add ContentDocumentId
            cDocLink.LinkedEntityId = parentId; // Add attachment parentId
            cDocLink.ShareType = 'I'; // V - Viewer permission. C - Collaborator permission. I - Inferred permission.
            cDocLink.Visibility = 'AllUsers'; // AllUsers, InternalUsers, SharedUsers
            Insert cDocLink;
            
            List<Employee__c> emp = [SELECT Id, Name, hasSignature__c FROM Employee__c WHERE Id = :parentId];
            if(emp != null) {
                emp[0].hasSignature__c = true;
                update emp;
            }
            
            // String sObjName = parentId.getSObjectType().getDescribe().getName();
            // String sObjLabel = parentId.getSObjectType().getDescribe().getLabel();
            // List<SObject> objList = Database.query('SELECT OwnerId FROM ' + sObjName + ' WHERE Id = :parentId');
            
          
            
            return true;
        } catch (Exception e) {
            System.debug('[' + e.getLineNumber() + '] ' + e.getMessage());
            return false;
        }
    }
    
    
    @AuraEnabled
    public static String deleteSignFile(String recordId) {
        System.debug('Delete Sign 진입');
        System.debug('recordId :: ' + recordId);
        String result = '';

        try {
            if (recordId != null) {
                List<Employee__c> emp = [SELECT Id, Name, hasSignature__c FROM Employee__c WHERE Id = :recordId];
                if(emp != null) {
                    emp[0].hasSignature__c = false;
                    update emp;
                }

                List<ContentDocumentLink> lastSignList = [SELECT Id, LinkedEntityId, ContentDocumentId
                                                    FROM ContentDocumentLink
                                                    WHERE LinkedEntityId=: recordId
                                                    ORDER BY SystemModstamp DESC
                                                    LIMIT 1
                                                    ];
                System.debug( 'lastSignList 쿼리 :: ' + lastSignList);                                    
                
                if (lastSignList.size() > 0) {
                    delete lastSignList[0];
                    result = 'SUCCESS';
                    System.debug('Success Zone');
                } else {
                    result = 'ERROR :: No Signature File';
                    System.debug('Error Zone');
                }
            } else {
                result = 'ERROR';
            }
            System.debug('result :: ' + result);
            return result;
        } catch (Exception e) {
            return 'ERROR_MSG :: ' + '[' + e.getLineNumber() + '] ' + e.getMessage();
        }
    }


    // @AuraEnabled
    // public static String deleteSign(String documentId) {
    //     String result = '';
        
    //     try {
    //         Long startingTime = System.now().getTime(); 
    //         Integer delayInMilliseconds = 3000; 
    //         while (System.now().getTime() - startingTime < delayInMilliseconds) {}
            
    //         if (documentId != null) {
    //             List<ContentDocument> cd = [SELECT id FROM ContentDocument WHERE Id = :documentId];
    //             if (cd.size() == 0) result = 'ERROR :: ContentDocument가 없음 ';
    //             if (cd.size() > 0) { delete cd[0]; result = 'SUCCESS'; } 
    //         } else {
    //             result = 'ERROR';
    //         }
 
    //         return result;
    //     } catch (exception e) {
    //         return 'ERROR_MSG :: ' + '[' + e.getLineNumber() + '] ' + e.getMessage();
    //     }
    // }
    
    @auraEnabled
    public static String getSignature(String recordId){
        Set<String> docSet = new Set<String>();
        Map<String, ContentDocumentLink> cdlMap = new Map<String, ContentDocumentLink>();
        String LastestVersionId;
        List<ContentDocumentLink> cdlList = new List<ContentDocumentLink>();

        cdlList = [Select id, ContentDocumentId, ContentDocument.LatestPublishedVersionId, SystemModstamp from ContentDocumentLink 
        where LinkedEntityId = :recordId];
        
        List<ContentDocumentLink> SignList = new List<ContentDocumentLink>();
        if(cdlList.size() > 0) { 
            for(ContentDocumentLink cdlSingle : cdlList) {
                docSet.add(cdlSingle.ContentDocumentId);
                cdlMap.put(cdlSingle.ContentDocumentId, cdlSingle);
            }
            Set<String> customerIds = new Set<String>();
            List<ContentDocument> cdList = new List<ContentDocument>();
            cdList = [SELECT Id,Title FROM ContentDocument WHERE Id IN :docSet];
            for(ContentDocument cd : cdList) {
                customerIds.add(cd.Id);
            }
           
            for(String ids : customerIds) {
                if(cdlMap.get(ids) != null) {
                    SignList.add(cdlMap.get(ids));
                }
            }
        }
        
        String strSign;
        if(SignList.size() > 1) { 
            system.debug('1');
            Datetime LastestCreatedDate;
            for(ContentDocumentLink cdl : SignList) {
                if(LastestCreatedDate == null || cdl.SystemModstamp > LastestCreatedDate) {
                    
                    LastestCreatedDate = cdl.SystemModstamp;
                    system.debug('2' + LastestCreatedDate);
                    LastestVersionId = cdl.ContentDocument.LatestPublishedVersionId;
                    system.debug('3' + LastestVersionId);
                }
            }    
        } else if(SignList.size() == 1){
            LastestVersionId = SignList[0].ContentDocument.LatestPublishedVersionId;
        } else {
            LastestVersionId = '';
        }
        if(SignList.size() > 0) { 
            strSign = '/sfc/servlet.shepherd/version/download/'+LastestVersionId;
        } else {
            strSign = '';
        }

        return strSign;

    }
    
   
   
}