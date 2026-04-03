public virtual class FileUploadController {
    
    public interface SObj {
        SObjInfo init(Id recordId);
    }
    
    public class SObjInfo {
        @AuraEnabled public Id recordId {get;set;}
        @AuraEnabled public String label {get;set;}
        @AuraEnabled public String name {get;set;}
        public List<SObjectField> fieldList {get;set;}
        
        public SObjInfo(Id recordId) {
            this.recordId = recordId;
            this.label = recordId.getSObjectType().getDescribe().getLabel();
            this.name = recordId.getSObjectType().getDescribe().getName();
            this.fieldList = Schema.getGlobalDescribe().get(name).newSObject().getSObjectType().getDescribe().fields.getMap().values();
        }
    }
    
    // public class SObjInfoCnC implements SObj{
    //     public SObjInfo info;
    
    //     public init(Id recordId) {
    //         this.info = new SObjInfo(recordId);
    //         return this.info;
    //     }
    // }
    
    /*
* 관련된 카테고리 가져옴.
*/
    @AuraEnabled
    public static GetCategorysWrapper getCategorys(String recordId) {	
        return new GetCategorysWrapper(recordId);	
    }	
    
    public without sharing class GetCategorysWrapper {	
        @AuraEnabled public Map<String, Object> result {get;set;}	
        public GetCategorysWrapper(String recordId) {	
            this.result = getCategory(recordId);	
        }	
    }
    
    
    
    @AuraEnabled	
    public static Map<String, Object> getCategory(String recordId) {
        Map<String, Object> result = new Map<String, Object>();
        
        // 현재 오브젝트 정보
        Id myId = Id.valueOf(recordId);
        SObjInfo oInfo = new SObjInfo(myId);
        String sObjName = oInfo.name;
        EntityDefinition objInfo = [SELECT Id, DurableId, QualifiedApiName FROM EntityDefinition WHERE QualifiedApiName = :oInfo.name LIMIT 1];
        
        // 현재 레코드 권한 확인
        Boolean isAccess = false;
        for(Schema.SObjectField field : oInfo.fieldList) {
            isAccess = field.getDescribe().isUpdateable();
            if(isAccess) { break; }
        }
        List<String> categorys = new List<String>();
        // 해당 파일 카테고리 정보 가져옴. (metadata)
        Map<String, ObjCategoryFileSetting__mdt> mMap = new Map<String, ObjCategoryFileSetting__mdt>();
        Map<String, ObjCategoryFileSetting__mdt> metaMap = ObjCategoryFileSetting__mdt.getAll();

        if(sObjName == 'Vendor__c') {
            Vendor__c vendor = [SELECT Id, Expected_Transaction_Amount__c FROM Vendor__c WHERE Id = :recordId LIMIT 1];
            if(vendor.Expected_Transaction_Amount__c != null) {
                
                
                String level = '';
                if(vendor.Expected_Transaction_Amount__c <= 12000000) {
                    level ='1';
                } else if (vendor.Expected_Transaction_Amount__c >= 12000000 && vendor.Expected_Transaction_Amount__c <= 120000000) {
                    level ='2';
                } else {
                    level ='3';
                }
                //categorys 추가
                for(String metaType : metaMap.keySet()){
                    system.debug('objInfo.DurableId : ' + objInfo.DurableId);
                    system.debug('metaMap.get(metaType).SObject__c : ' + metaMap.get(metaType).SObject__c);
                    system.debug('metaMap.get(metaType).Expected_Annual_Revenue__c : ' + metaMap.get(metaType).Expected_Annual_Revenue__c);
                    system.debug('level : ' + level);
                    if(objInfo.DurableId == metaMap.get(metaType).SObject__c && metaMap.get(metaType).Expected_Annual_Revenue__c == level) {
                        String categoryStr = metaMap.get(metaType).Category__c;
                        system.debug(categoryStr);
                        categorys = categoryStr.split(',');
                    }
                }
            } else {
                result.put('status', 'SUCCESS');
                result.put('data', null);
                return result;
            }
        } else if(sObjName == 'Client__c'){
             //categorys 추가
            for(String metaType : metaMap.keySet()){
                system.debug('objInfo.DurableId : ' + objInfo.DurableId);
                system.debug('metaMap.get(metaType).SObject__c : ' + metaMap.get(metaType).SObject__c);
                if(objInfo.DurableId == metaMap.get(metaType).SObject__c) {
                    String categoryStr = metaMap.get(metaType).Category__c;
                    system.debug(categoryStr);
                    categorys = categoryStr.split(',');
                }
            }
        }
        
        // 연관 파일 목록 가져옴.
        List<CategoryFile__c> fileList = [SELECT Id
                                          , Category__c
                                          , ContentsVersion__c
                                          , Title__c
                                          , Upload_User__r.Name
                                          , Uploaded_Date__c
                                          , ContentDocumentId__c
                                          , Description__c
                                          FROM CategoryFile__c 
                                          WHERE SObjectAPI__c = :oInfo.name
                                          AND RelatedRecord__c = :recordId
                                          AND IsDelete__c = false];
        
        Set<String> createCategory = new Set<String>();
        if(fileList.isEmpty()) {
            createCategory = new Set<String>(categorys);
            
        } else {
            for(CategoryFile__c recFile : fileList) {
                createCategory.add(recFile.Category__c);
                for(String category : categorys) {
                    if(category == recFile.Category__c) {
                        createCategory.remove(category);
                    }
                }
            }
        }
        system.debug(createCategory);
        
        if(!createCategory.isEmpty()) {
            List<CategoryFile__c> createFileList = new List<CategoryFile__c>();
            for(String category : createCategory) {
                CategoryFile__c cf = new CategoryFile__c(
                    // AccessCustomer__c = false ,
                    Category__c =  category,
                    RelatedRecord__c = recordId ,
                    SObjectAPI__c = oInfo.name ,
                    IsDelete__c = false 
                );
                
                createFileList.add(cf);
            }
            insert createFileList;
            
            fileList = [SELECT Id
                        , Category__c
                        , ContentsVersion__c
                        , Title__c
                        , ContentDocumentId__c
                        , Upload_User__r.Name
                        , Uploaded_Date__c
                        , Description__c
                        FROM CategoryFile__c 
                        WHERE SObjectAPI__c = :oInfo.name
                        AND RelatedRecord__c = :recordId
                        AND IsDelete__c = false];
        }
        
        
        List<fileInfo> files = new List<fileInfo>();
        for(CategoryFile__c cf : fileList) {
            String fileCategory = cf.Category__c;
            
            
            String uploadUser = '';
            String uploadDate = '';
            Boolean actDelete = false;
            if(cf.Uploaded_Date__c != null) {
                
                
                Datetime dt = cf.Uploaded_Date__c;
                Date uploadDt = date.newInstance(dt.year(), dt.month(), dt.day());
                uploadDate = String.valueOf(uploadDt);
                uploadUser = cf.Upload_User__r.Name;
                actDelete = true;
            }
            
            
            
            fileInfo f = new fileInfo(
                cf.Category__c ,
                cf.Title__c ,
                cf.Description__c , 
                uploadUser ,
                uploadDate ,
                cf.ContentDocumentId__c ,
                cf.Id , 
                actDelete
            );
            
            
            files.add(f);
            
        }
        system.debug(files.size());
        result.put('status', 'SUCCESS');
        result.put('data', files);
        
        // ContentVersionHistory 다운로드 counting
        //List<CategoryFileViewed__c> countUpdates = LGC_FileUploadController.contentDownloadCounting(fileList);
        
        // 현재 User Division
        
        
        // result 생성
        
        
        return result;
    }
    

    public static String getAllFields(String sObjectName) {
        Set<String> SobjectFields = Schema.getGlobalDescribe().get(sObjectName).getDescribe().fields.getMap().keySet();    
        List<String> fieldsInList = new List<String>(SobjectFields);
        String queryFields = String.join(fieldsInList, ',');
        
        return queryFields;
    }

    @AuraEnabled
    public static String saveDescription(String recordId, String description) {
        system.debug(recordId);
        try {
            CategoryFile__c cf = new CategoryFile__c(
                Id = recordId,
                Description__c = description 
            );
            upsert cf Id;
            return 'SUCCESS';
        } catch (Exception e) {
            return e.getMessage();
        }
        
    }

    /*
    * 신규 파일 업로드
    */
    @AuraEnabled
    public static String saveNewFiles(List<Map<String, String>> files, String recordId, String fileId) {   //String category
        String result = '';
        
        try {
            
            // record id로 SObject name, label 가져오기
            Id myId = Id.valueOf(recordId);
            String sObjName = myId.getSObjectType().getDescribe().getName();
            String sObjLabel = myId.getSObjectType().getDescribe().getLabel();
            
            
            List<SObject> objList = Database.query('SELECT OwnerId FROM '+sObjName+' WHERE Id = :recordId');
            String relatedOwner = String.valueOf(objList[0].get('OwnerId'));  
            
            
            // categoryfile 오브젝트 생성
            List<CategoryFile__c> newFiles = new List<CategoryFile__c>();
            //String fileFields = getAllFields('CategoryFile__c');
            //List<CategoryFile__c> newFiles = Database.query('SELECT ' + String.join(fieldsInList, ',') + ' FROM CategoryFile__c WHERE Id = \'' + fieldId + '\'');
            
            // contentdocumentId Set
            Set<Id> contents = new Set<Id>();
            
            
            for(Map<String, String> f : files) {
                String contentId = f.get('contentVersionId');
                String documentId = f.get('documentId');
                String fileName = f.get('name');
                
                contents.add(documentId);
                
                // [filetest.jpg] .뒤에 확장자명 가져오기
                List<String> sList = fileName.split('\\.');
                String fileType = sList[sList.size()-1];
                
                
                
                CategoryFile__c cf = new CategoryFile__c(
                    Id = fileId,
                    ContentsVersion__c = contentId ,
                    Extention__c = fileType ,
                    Title__c = fileName ,
                    ContentDocumentId__c = documentId, 
                    Upload_User__c = UserInfo.getUserId(),
                    Uploaded_Date__c = system.today()
                );
                
                newFiles.add(cf);
            }
            
            if(newFiles.size() > 0) {
                upsert newFiles;
            }
            
            // ContentDocument와 categoryfile 연결
            List<ContentDocumentLink> newLinks = new List<ContentDocumentLink>();
            
            for(CategoryFile__c cf : newFiles) {
                // target record와 ContentDocumentLink 연결 : Content 권한이 레코드 권한을 따라가도록 하기 위함.
                ContentDocumentLink cd1 = new ContentDocumentLink(
                    LinkedEntityId = recordId ,
                    ContentDocumentId = cf.ContentDocumentId__c,
                    Visibility = 'AllUsers'
                );
                ContentDocumentLink cd2 = new ContentDocumentLink(
                    LinkedEntityId = cf.Id ,
                    ContentDocumentId = cf.ContentDocumentId__c,
                    Visibility = 'AllUsers'
                );
                newLinks.add(cd1);
                newLinks.add(cd2);
            }
            
            if(newLinks.size() > 0) {
                insert newLinks;
            }
            
            // distribution 확인
            Map<String, ContentDistribution> dMap = new Map<String, ContentDistribution>();
            List<ContentDistribution> dList = [SELECT Id, ContentDownloadUrl, DistributionPublicUrl, ContentDocumentId FROM ContentDistribution WHERE ContentDocumentId IN :contents];
            
            if(dList.isEmpty()) {
                // distribution이 없을 경우
                List<ContentDistribution> newDis = new List<ContentDistribution>();
                for(CategoryFile__c cf : newFiles) {
                    ContentDistribution cd = new ContentDistribution(
                        Name = cf.Title__c
                        ,ContentVersionId = cf.ContentsVersion__c
                        ,PreferencesAllowViewInBrowser = true
                        ,PreferencesLinkLatestVersion = true
                        ,PreferencesNotifyOnVisit = false
                        ,PreferencesPasswordRequired = false
                        ,PreferencesAllowOriginalDownload = true
                    );
                    newDis.add(cd);
                }
                
                if(!newDis.isEmpty()) {
                    insert newDis;
                    
                    Set<Id> newIds = new Set<Id>();
                    for(ContentDistribution cd : newDis) {
                        newIds.add(cd.Id);
                    }
                    
                    dList = [SELECT Id, ContentDownloadUrl, DistributionPublicUrl, ContentDocumentId FROM ContentDistribution WHERE Id IN :newIds];
                }
            }
            
            // distribution이 존재할 경우
            if(!dList.isEmpty()) {
                for(ContentDistribution cd : dList) {
                    dMap.put(cd.ContentDocumentId, cd);
                }
                
                for(CategoryFile__c cf : newFiles) {
                    ContentDistribution cd = dMap.get(cf.ContentDocumentId__c);
                    cf.PublicUrl__c = cd.DistributionPublicUrl;
                }
                update newFiles;
            }
            
            // MyFiles 유저 권한주기 (분기처리)
            /*  Set<Id> userList = new Set<Id>();
switch on sObjName {
when 'Opportunity' {
List<OpportunityTeamMember > sobjList = [select TeamMemberUser__c  from OpportunityTeamMember  where OpportunityId =: recordId];
if(sobjList.size() > 0) {
for(OpportunityTeamMember sobj : sobjList){
if(sobj.TeamMemberUser__c != null) userList.add(sobj.TeamMemberUser__c);
}
}
}	
when 'LGC_Requirement__c' {	
//20211223 KYJUNG 수정
//List<LGC_Requirement_Team__c > sobjList = [select Requirement__c  from LGC_Requirement_Team__c  where Requirement__c =: recordId];
List<LGC_Requirement_Team__c > sobjList = [select Team_Member__c  from LGC_Requirement_Team__c  where Requirement__c =: recordId];
if(sobjList.size() > 0) {
for(LGC_Requirement_Team__c sobj : sobjList){
if(sobj.Team_Member__c != null) userList.add(sobj.Team_Member__c);
}
}
}
}


if(userList.size() > 0) {
List<LGC_CategoryFile__Share> fileShare = new List<LGC_CategoryFile__Share>();
for(LGC_CategoryFile__c cf : newFiles) {
for(Id user : userList) {
if(user != UserInfo.getUserId()) {
LGC_CategoryFile__Share temp = new LGC_CategoryFile__Share();
temp.ParentId = cf.Id;
temp.UserOrGroupId = user;
temp.AccessLevel = 'Read';
temp.RowCause = 'Manual';
fileShare.add(temp);    
}        
}
}
if(fileShare.size() > 0) Insert fileShare; 
}
*/
            result = 'SUCCESS';
            
        } catch(Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
        
        return result;
    }
    
    
    
    /*
* Delete 버튼으로 content 삭제
*/
    @AuraEnabled
    public static Map<String, Object> deleteContent(String recordId, String content) {
        Map<String, Object> result = new Map<String, Object>();
        
        if(String.isNotBlank(recordId) && String.isNotBlank(content)) {
            CategoryFile__c del = new CategoryFile__c(
                Id = recordId ,
                Upload_User__c = null ,
                Uploaded_Date__c = null ,
                Title__c = '',
                Description__c = ''
            );
            update del;
            
            // content document 삭제여부 확인 필요.
            List<ContentDocument> contentList = [SELECT Id FROM ContentDocument WHERE Id = :content];
            if(contentList.size() > 0) { 
                delete contentList;
                result.put('content', contentList[0]);
            }
            
            result.put('status', 'SUCCESS');
            result.put('categoryFile', del);
            
        } else {
            result.put('status', 'ERROR');
            result.put('status', 'No Id. recordId : ['+recordId+'] | content : ['+content+']');
        }
        
        return result;
    }
    
    public class fileInfo {
        
        @AuraEnabled public Boolean isLoading {get;set;}
        @AuraEnabled public String category {get;set;}
        @AuraEnabled public String title {get;set;}
        @AuraEnabled public String description {get;set;}
        @AuraEnabled public String uploadUser {get;set;}
        @AuraEnabled public String uploadDate {get;set;}
        @AuraEnabled public String documentId {get;set;}
        @AuraEnabled public Boolean actDelete {get;set;}
        @AuraEnabled public Id recordId {get;set;}
        
        public fileInfo(String category, String title, String description, String uploadUser, String uploadDate, String documentId, Id recordId, Boolean actDelete) {
            this.isLoading = false;  
            this.category = category;
            this.title = title;
            this.description = description;
            this.uploadUser = uploadUser;
            this.uploadDate = uploadDate;
            this.documentId = documentId;
            this.recordId = recordId;
            this.actDelete = actDelete;
        }
        
    }
    public class fileWrapper {
        @AuraEnabled public Integer totalCount {get;set;}
        @AuraEnabled public Integer order {get;set;}
        @AuraEnabled public String category {get;set;}
        @AuraEnabled public String icon {get;set;}
        @AuraEnabled public List<fileInfo> datas {get;set;}
        
        public fileWrapper(Boolean isViewCustomerAccess, Integer order, String category, String icon, List<fileInfo> datas) {
            this.totalCount = datas.size();
            this.order = order;
            this.category = category;
            this.icon = icon;
            this.datas = datas;
        }
    }
}