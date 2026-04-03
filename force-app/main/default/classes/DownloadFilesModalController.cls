public with sharing class DownloadFilesModalController {
    
    @AuraEnabled
    public static List<BillingDetailWrapper> getBillingDetailsWithFiles(String billingId) {
        List<BillingDetailWrapper> resultList = new List<BillingDetailWrapper>();
        
        // 해당 Billing과 연결된 Billing Detail 조회 (첨부파일은 IO__c 또는 BillingDetail__c에 저장될 수 있음)
        List<BillingDetail__c> detailList = [SELECT Id, Name, IO__c FROM BillingDetail__c WHERE Billing__c = :billingId];
        
        if(detailList.isEmpty()) {
            return resultList;
        }
        
        Map<Id, BillingDetailWrapper> wrapperMap = new Map<Id, BillingDetailWrapper>();
        Map<Id, List<Id>> ioToBillingDetailMap = new Map<Id, List<Id>>();
        Set<Id> linkedEntityIdsToSearch = new Set<Id>();
        
        for(BillingDetail__c bd : detailList) {
            BillingDetailWrapper wrap = new BillingDetailWrapper();
            wrap.billingDetailId = bd.Id;
            wrap.billingDetailName = bd.Name;
            wrap.files = new List<FileWrapper>();
            wrapperMap.put(bd.Id, wrap);
            
            linkedEntityIdsToSearch.add(bd.Id);
            if(String.isNotBlank(bd.IO__c)) {
                linkedEntityIdsToSearch.add(bd.IO__c);
                if(!ioToBillingDetailMap.containsKey(bd.IO__c)) {
                    ioToBillingDetailMap.put(bd.IO__c, new List<Id>());
                }
                ioToBillingDetailMap.get(bd.IO__c).add(bd.Id);
            }
        }
        
        // Billing Detail 및 IO에 첨부된 파일 링크(ContentDocumentLink) 조회
        List<ContentDocumentLink> linkList = [
            SELECT LinkedEntityId, ContentDocumentId
            FROM ContentDocumentLink
            WHERE LinkedEntityId IN :linkedEntityIdsToSearch
        ];
        
        if(!linkList.isEmpty()) {
            Map<Id, List<Id>> docIdToLinkedEntityMap = new Map<Id, List<Id>>();
            Set<Id> docIds = new Set<Id>();
            
            for(ContentDocumentLink link : linkList) {
                if(!docIdToLinkedEntityMap.containsKey(link.ContentDocumentId)) {
                    docIdToLinkedEntityMap.put(link.ContentDocumentId, new List<Id>());
                }
                docIdToLinkedEntityMap.get(link.ContentDocumentId).add(link.LinkedEntityId);
                docIds.add(link.ContentDocumentId);
            }
            
            // 파일의 최신 버전 세부정보 조회
            List<ContentVersion> cvList = [
                SELECT ContentDocumentId, Title, FileExtension, ContentSize 
                FROM ContentVersion 
                WHERE ContentDocumentId IN :docIds AND IsLatest = true
            ];
            
            for(ContentVersion cv : cvList) {
                FileWrapper fw = new FileWrapper();
                fw.documentId = cv.ContentDocumentId;
                fw.title = cv.Title;
                fw.extension = cv.FileExtension;
                fw.size = cv.ContentSize;
                
                Set<Id> targetBdIds = new Set<Id>();
                List<Id> linkedEntityIds = docIdToLinkedEntityMap.get(cv.ContentDocumentId);
                
                if(linkedEntityIds != null) {
                    for(Id entityId : linkedEntityIds) {
                        // 만약 파일이 BillingDetail__c에 직접 연결된 경우
                        if(wrapperMap.containsKey(entityId)) {
                            targetBdIds.add(entityId);
                        }
                        // 만약 파일이 IO__c에 연결된 경우 (해당 IO__c를 참조하는 모든 BillingDetail에 추가)
                        if(ioToBillingDetailMap.containsKey(entityId)) {
                            targetBdIds.addAll(ioToBillingDetailMap.get(entityId));
                        }
                    }
                }
                
                for(Id bdId : targetBdIds) {
                    wrapperMap.get(bdId).files.add(fw);
                }
            }
        }
        
        // List 형태로 반환 (파일이 없는 Detail도 화면에 표시될 수 있도록 모두 반환)
        for(BillingDetailWrapper wrap : wrapperMap.values()) {
            resultList.add(wrap);
        }
        
        return resultList;
    }
    
    // UI로 보낼 Wrapper 클래스
    public class BillingDetailWrapper {
        @AuraEnabled public String billingDetailId { get; set; }
        @AuraEnabled public String billingDetailName { get; set; } // BillingDetail No.
        @AuraEnabled public List<FileWrapper> files { get; set; }
    }
    
    public class FileWrapper {
        @AuraEnabled public String documentId { get; set; }
        @AuraEnabled public String title { get; set; }
        @AuraEnabled public String extension { get; set; }
        @AuraEnabled public Integer size { get; set; }
    }
}
