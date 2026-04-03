/**
 * @description       : 
 * @author            : GeonSang.Park@sobetec.com
 * @group             : 
 * @last modified on  : 05-16-2024
 * @last modified by  : geonsang.park@sobetec.com
**/
public with sharing class IOPDFController {

    public static String mediaType {get;set;}
    public static String vendorName {get;set;}
    public static String AgencyUser {get;set;}
    public static String sendDate {get;set;} 
	public static List<String> selectedFieldLabels {get;set;}   
    public static List<String> selectedFields{get;set;}
    public List<IO__c> ioList {get;set;}
    public static Integer colspanNumber {get;set;}
  //public List<PDFDataWrapper> itemList {get;set;}
    //public String TotalAmount {get;set;}
    //public List<planWrapper> mWrapper{get;set;}
   // public List<MediaPlanDetail__c> mpList{get;set;}
    private ApexPages.StandardController  controller;
    public IOPDFController(ApexPages.StandardController stdCon) {
        selectedFieldLabels = new List<String>();
        selectedFields = new List<String>();
        system.debug('start');
        String IOIds = apexpages.currentpage().getparameters().get('Ids');
        system.debug(IOIds);

        ioList = getPDFData(IOIds);

        String objectType ='IO__c';
        Map<String, Schema.SObjectType> schemaMap = Schema.getGlobalDescribe();
        Schema.SObjectType leadSchema = schemaMap.get(objectType);
        Map<String, Schema.SObjectField> fieldMap = leadSchema.getDescribe().fields.getMap();
        for(String selectedField : selectedFields) {
            for(String fieldName : fieldMap.keySet()){
                if(selectedField == fieldName) {
                    selectedFieldLabels.add(fieldMap.get(fieldName).getDescribe().getLabel());
                }
            }
        }

        vendorName = ioList[0].Vendor__r.Name;
        User loginUser = [SELECT Name, LastName, FirstName FROM User WHERE Id = :UserInfo.getUserId()];
        AgencyUser = 'GroupM';
        //ioList[0].Agency__c + ' / ' + loginUser.LastName;
        sendDate = Datetime.now().format('yyyy-MM-dd');
 
    }

    @auraEnabled
    public static SelectWrapper getInit(String recordId){
        List<String> ioIds = recordId.split(',');
        List<IO__c> ioList = [SELECT Id, Status__c, SelectField__c, Campaign__r.Client__c FROM IO__c WHERE Id IN :ioIds];
        String urlInstance=String.valueof(System.URL.getSalesforceBaseURL().gethost());
        String domain;
        if(urlInstance.contains('my') || urlInstance.contains('salesforce')) {
            if(urlInstance.contains('my')) {
                domain = urlInstance.replace('my', 'lightning');
            } else {
                domain = urlInstance;
            }
            if(domain.contains('salesforce')) {
                domain = domain.replace('salesforce', 'force');
            }
        }
        
        if(ioList[0].Status__c == 'Draft') {
            Id loginUserId = UserInfo.getUserId();
            List<Client__c> clList = [SELECT Id, IOSelectedFields__c FROM Client__c WHERE Id =:ioList[0].Campaign__r.Client__c];
            String selectedValue = '';
            if(clList.size() > 0 && clList[0].IOSelectedFields__c != null){
                selectedValue = clList[0].IOSelectedFields__c;
            }else{
                selectedValue = ioList[0].SelectField__c;
            }
            if(selectedValue != ioList[0].SelectField__c) {
                ioList[0].SelectField__c = selectedValue;
                update ioList[0];
            }
        }
        SelectWrapper sw = new SelectWrapper(domain, '');
        return sw;
    }

    public static List<IO__c> getPDFData(String recordIds){
        List<String> IOIds = new List<String>();
        if(recordIds.contains(',')) {
            IOIds = recordIds.split(',');
        } else {
            IOIds.add(recordIds);
        }
        List<IO__c> ioList = [SELECT Id, SelectField__c, FM_MediaType__c FROM IO__c WHERE Id IN: IOIds];
        mediaType = ioList[0].FM_MediaType__c;
        system.debug('mediaType : ' + mediaType);
        List<String> categories = Commons.fetchPicklist('IOMediaCategory__mdt', 'Category__c');
        Boolean sameCategory = false;
        for(String category : categories) {
            if(category == mediaType) {
                sameCategory = true;
                break;
            }
        }
        IOMediaCategory__mdt IO_Meta;
        if(sameCategory) {
            IO_Meta = [SELECT DeveloperName, Select_Field__c FROM IOMediaCategory__mdt WHERE Category__c =: mediaType LIMIT 1];
        } else {
            IO_Meta = [SELECT DeveloperName, Select_Field__c FROM IOMediaCategory__mdt WHERE Category__c = 'Standard' LIMIT 1];
        }
        
        String optionFields = '';
        String previousValue = '';
        for(IO__c io : ioList) {
            if(previousValue == '') {
                previousValue = io.SelectField__c;
                optionFields = io.SelectField__c;
            } else {
                if(previousValue != io.SelectField__c) {
                    optionFields = IO_Meta.Select_Field__c;
                    break;
                } else {
                    previousValue = io.SelectField__c;
                }
            }
        }
        selectedFields = optionFields.split(',');
        colspanNumber = selectedFields.size();
        String strSql = ' SELECT Id,';
        strSql += optionFields;
        strSql += ' ,Vendor__r.Name, Agency__c ';
        strSql += '\n       FROM IO__c ';
        strSql += '\n       WHERE Id IN :IOIds';
        strSql += '\n       ORDER BY FM_MediaName__c, CreatedDate';

        List<IO__c> setIOList = new List<IO__c>();
        setIOList = Database.query(strSql);
        return setIOList;
    }

    public static String decimalAmountToString(Decimal param)
    {
        String result = '';
        if(param != null)
        {
            param += (0.00);
            system.debug('param : ' + param);
            if(!param.format().contains('.'))
            {

                result = param.format();        
                system.debug('result1 : ' + result);        
                //result = result.Substring(0,result.length()-4);
            }
            else
            {
                result = param.format();
                system.debug('result2 : ' + result);
                Integer commaIdx     = param.format().lastIndexOf('.');
                Integer formatLength = param.format().length();
                if(formatLength - commaIdx == 2) result = param.format() + '0';
                system.debug('result2 : ' + result);
            }
        } 
        return result; 
    }


    @auraEnabled
    public static Map<String, List<DataWrapper>> getFieldsOptionByRec(String recordIds){
        system.debug('recordIds : ' + recordIds);
        List<String> Ids = new List<String>();
        if(recordIds.contains(',')) {
            Ids = recordIds.split(',');
        } else {
            ids.add(recordIds);
        }
        List<IO__c> ioList = [SELECT SelectField__c, FM_MediaType__c FROM IO__c WHERE Id IN :ids];
        mediaType = ioList[0].FM_MediaType__c;
        system.debug('mediaType : ' + mediaType);
        List<String> categories = Commons.fetchPicklist('IOMediaCategory__mdt', 'Category__c');
        Boolean sameCategory = false;
        for(String category : categories) {
            if(category == mediaType) {
                sameCategory = true;
                break;
            }
        }
        IOMediaCategory__mdt IO_Meta;
        if(sameCategory) {
            IO_Meta = [SELECT DeveloperName, Select_Field__c FROM IOMediaCategory__mdt WHERE Category__c =: mediaType LIMIT 1];
        } else {
            IO_Meta = [SELECT DeveloperName, Select_Field__c FROM IOMediaCategory__mdt WHERE Category__c = 'Standard' LIMIT 1];
        }
        // String mediaType = ioList[0].FM_MediaType__c;
        // IOMediaCategory__mdt IO_Meta = [SELECT DeveloperName, Select_Field__c FROM IOMediaCategory__mdt WHERE Category__c =: mediaType LIMIT 1];
        String optionFields = '';
        String previousValue = '';
        for(IO__c io : ioList) {
            if(previousValue == '') {
                previousValue = io.SelectField__c;
                optionFields = io.SelectField__c;
            } else {
                if(previousValue != io.SelectField__c) {
                    optionFields = IO_Meta.Select_Field__c;
                    break;
                } else {
                    previousValue = io.SelectField__c;
                }
            }
        }


        List<DataWrapper> ablefields = new List<DataWrapper>();
        List<DataWrapper> selectedfields = new List<DataWrapper>();
        Map<String, List<DataWrapper>> dualListMap = new Map<String, List<DataWrapper>>();

        List<Schema.FieldSetMember> fsmList = getFieldSetMembers('IO__c', 'SelectOpions');
        if(fsmList != null && fsmList.size() > 0) {
            for(Schema.FieldSetMember fsm : fsmList){
                DataWrapper aw = new DataWrapper(fsm.getLabel(), fsm.getFieldPath());
                ablefields.add(aw);
            }
            List<String> fieldList = optionFields.split(',');
            for(String field : fieldList) {
                for(Schema.FieldSetMember fsm : fsmList){
                    if(fsm.getFieldPath() == field) {
                        DataWrapper aw = new DataWrapper(fsm.getLabel(), fsm.getFieldPath());
                        selectedfields.add(aw);
                    }
	            }
            }
            
        }
        dualListMap.put('ableOption', ablefields);
        dualListMap.put('selected', selectedfields);
        return dualListMap;

    }



    @AuraEnabled
    public static void updateSelectedFields(String recordIds, List<String> selectedField){
        try {
            String selectedValue = '';
            for (String value : selectedField) {
                if(value != null){
                    selectedValue += value + ',';
                }
            }
            selectedValue = selectedValue.removeEnd(',');

            List<String> Ids = new List<String>();
            if(recordIds.contains(',')) {
                Ids = recordIds.split(',');
            } else {
                ids.add(recordIds);
            }

            List<IO__c> ioList = [SELECT Id, SelectField__c, Campaign__r.Client__c FROM IO__c WHERE Id =: ids];
            Client__c clt = [SELECT Id, IOSelectedFields__c FROM Client__c WHERE Id = :ioList[0].Campaign__r.Client__c ];
            clt.IOSelectedFields__c = selectedValue;
            update clt;
            for(IO__c io : ioList) {
                io.SelectField__c = selectedValue;
            }
            update ioList;
         
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }    

    private static List<Schema.FieldSetMember> getFieldSetMembers(String objectTypeName, String fieldSetName) {
        
        DescribeSObjectResult[] describes = Schema.describeSObjects(new String[] {
            objectTypeName
                });
        
        if (describes != null && describes.size() > 0) {
            System.debug(describes[0].fieldSets);
            System.debug(describes[0].fieldSets.getMap());
            Schema.FieldSet fs = describes[0].fieldSets.getMap().get(fieldSetName);
            if(fs != null){
                System.debug('getFieldSetMembers-fs: '+fs);
                return fs.getFields();
            }else{
                return null;
            }
        } else {
            return null;
        }
    }

    // public class fieldWrapper{
    //     @AuraEnabled
    //     public String label{get;set;}
    //     @AuraEnabled
    //     public String value{get;set;}

    //     public fieldWrapper(){}
    //     public fieldWrapper(String label, String value){
    //         this.label = label;
    //         this.value = value;
    //     }
    // }    

    public class SelectWrapper {
        @AuraEnabled
        public String url {get;set;} 
        @AuraEnabled
        public String Name {get;set;}
        
        public SelectWrapper(String url, String Name) {
            this.url = url;
            this.Name = Name;
        }
    }   

    // public class PDFDataWrapper {

    //     @AuraEnabled
    //     public MediaPlanDetail__c  planDetail {get;set;}
    //     @AuraEnabled
    //     public String executingPeriod {get;set;}
    //     @AuraEnabled
    //     public String billingType {get;set;}
    //     @AuraEnabled
    //     public String bookingAmount {get;set;}
    //     @AuraEnabled
    //     public String description {get;set;}


    //     public PDFDataWrapper(MediaPlanDetail__c  planDetail, String executingPeriod, String billingType, String bookingAmount, String description){
    //         this.planDetail = planDetail;
    //         this.executingPeriod = executingPeriod;
    //         this.billingType = billingType;
    //         this.bookingAmount = bookingAmount;
    //         this.description = description;
    //     }
    // }

    // public class planWrapper {
    //     @AuraEnabled
    //     public MediaPlanDetail__c plan {get;set;}        
    //     @AuraEnabled
    //     public String aCost{get;set;}
    //     @AuraEnabled
    //     public String descript{get;set;}
    //     public planWrapper(){}
    //     public planWrapper(MediaPlanDetail__c plan, String aCost, String descript){
    //         this.plan = plan;            
    //         this.aCost = aCost;
    //         this.descript = descript;
    //     }        

    // }

    // public class mediaPlanDetailWrapper{        
    //     @AuraEnabled
    //     public List<planWrapper> mpList{get;set;}                
    //     public mediaPlanDetailWrapper(){}
    //     public mediaPlanDetailWrapper(List<planWrapper> mpList){
    //         this.mpList = mpList;            
    //     }
    // }

    public class DataWrapper {
        @AuraEnabled
        public String label {get;set;} 
        @AuraEnabled
        public String value {get;set;}
        
        public DataWrapper(String label, String value) {
            this.label = label;
            this.value = value;
        }  
    }   
    
}