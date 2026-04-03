/**
 * @description       : 
 * @author            : deokjun.kim@sobetec.com
 * @group             : 
 * @last modified on  : 03-29-2023
 * @last modified by  : deokjun.kim@sobetec.com
**/
public with sharing class InterfaceCommonUtil {

    public class InterfaceController{
        public String recodeId {get;set;}
        public String objectName {get;set;}
        public String interfaceId{get;set;}
        public Boolean isCompelte {get;set;}
        public Boolean isDelete {get;set;}

        public InterfaceController(String recodeId, String objectName, String interfaceId){
            this.recodeId       = recodeId;
            this.objectName     = objectName;
            this.interfaceId    = interfaceId;
            this.isCompelte     = false;
            this.isDelete       = false;
        }

        public InterfaceController(String recodeId, String objectName, String interfaceId, Boolean isDelete){
            this.recodeId       = recodeId;
            this.objectName     = objectName;
            this.interfaceId    = interfaceId;
            this.isCompelte     = false;
            this.isDelete       = isDelete;
        }

        public Interface_Controller__c convert(){
            Interface_Controller__c interfaceController =  new Interface_Controller__c();            
            interfaceController.RecordId__c	            = this.recodeId;    
            interfaceController.ObjectName__c           = this.objectName;
            interfaceController.interface__c            = this.interfaceId;
            interfaceController.IsCompelted__c          = this.isCompelte;
            interfaceController.IsDeleted__c            = this.isDelete;

            return interfaceController;
        }
    }

    public static String getInterfaceId(String interfaceName){
        List<Interface__c> interfaceList = [SELECT Id FROM Interface__c WHERE Name = :interfaceName LIMIT 1];
        
        return interfaceList.size() > 0 ? interfaceList[0].Id : null;
    }

    public static Interface_Class__c getInterfaceClass(String interfaceName){
        List<Interface_Class__c> interfaceClassList = [SELECT Id FROM Interface_Class__c WHERE Name = :interfaceName LIMIT 1];
        Interface_Class__c interfaceClass = new Interface_Class__c();
        if(interfaceClassList.size() > 0 ){
            interfaceClass = interfaceClassList[0];        
        }
        
        return interfaceClass;
    }

    public static String datetimeToString(Datetime dt){
        //yyyyMMddHHmmss                
        if(dt == null) return '';

        return dt.format('yyyyMMdd');
    }

    public static String datetToString(Date d){

        if(d == null ) return '';

        String year     = String.valueOf(d.year());
        String month    = String.valueOf(d.month());
        String day      = String.valueOf(d.day());
        
        if(month.length() == 1){
            month = '0' + month;
        }

        if(day.length() == 1){
            day = '0' + day;
        }

        return year+month+day;
    }

    public static Date StringToDate(String d){
        if(d != null && d != ''){
            if(d.length() == 8){
                try{
                    return date.newInstance(Integer.valueOf( d.substring(0, 4) ),
                                        Integer.valueOf( d.substring(4, 6) ), 
                                        Integer.valueOf( d.substring(6) ));
                }                  
                catch(Exception e){
                    throw new MyException(' \''+d+'\' 날짜 데이터 형식에 맞게 보내주세요 예시) 20220101 ');    
                }
            }else{
                throw new MyException(' \''+d+'\' 날짜 데이터 형식에 맞게 보내주세요 예시) 20220101 ');
            }            
        }else{
            return null;    
        }
    }

    public static Decimal decimalCheck(String  d){
        //yyyyMMddHHmmss          
        try{
            return Decimal.valueOf(d);
        }      
        catch(Exception e){
            return 0;
        }
        
    }

    public class ResultMessage{
        public String error{get;set;}
        public String id{get;set;}
        public String resultcd{get;set;}

        public ResultMessage(){
            this.error = '';
            this.id = '';
            this.resultcd = '000';
        }

        public void setError(String error){
            this.error = error;
            this.resultcd = '999';
        }

        public void setId(String id){
            this.id = id;            
        }

        public void setResultCode(String resultcd){
            this.resultcd = resultcd;            
        }
    }   
}