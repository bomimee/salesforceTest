/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 02-26-2024
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   02-26-2024   geonsang.park@sobetec.com   Initial Version
**/
trigger IO_AttachmentCopy on ContentDocumentLink (after insert) {

    Set<Id> objId = new Set<Id>();
    for(ContentDocumentLink cdl : trigger.new){
        if(cdl.LinkedEntityId.getSObjectType() == IO_Generate__c.SObjectType){
            objId.add(cdl.LinkedEntityId);
        }
    }
    
    if(objId.size() > 0){
        List<ContentDocumentLink> cdlList = [   SELECT ContentDocumentId, LinkedEntityId, LinkedEntity.Name
                                                FROM ContentDocumentLink
                                                WHERE LinkedEntityId IN :objId
                                                ORDER BY ContentDocument.SystemModstamp DESC
                                                LIMIT 1];
        if(cdlList.size() > 0){
            List<IO__c> ioList = [  SELECT Id, IO_Generate__c
                                    FROM IO__c
                                    WHERE IO_Generate__c IN :objId];
            if(ioList.size() > 0){
                List<ContentDocumentLink> newCdlList = new List<ContentDocumentLink>();
                for(IO__c io : ioList){
                    ContentdocumentLink cdl = new ContentdocumentLink();                    
                    cdl.LinkedEntityId = io.Id;
                    cdl.ContentDocumentId = cdlList[0].ContentDocumentId;
                    newCdlList.add(cdl);
                }
                insert newCdlList;
            }
        }
    }

}