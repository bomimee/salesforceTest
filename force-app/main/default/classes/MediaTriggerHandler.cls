/**
 * @description       : 
 * @author            : geonsang.park@sobetec.com
 * @group             : 
 * @last modified on  : 02-13-2024
 * @last modified by  : geonsang.park@sobetec.com
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   02-06-2024   geonsang.park@sobetec.com   Initial Version
**/
public with sharing class MediaTriggerHandler extends TriggerHandler {
    public MediaTriggerHandler() {

    }

    public override void onBeforeInsert(List<sObject> news){
        List<Media__c> mediaList = (List<Media__c>) news;
        Set<String> mediaTypePickSet = new Set<String>();
        for(Media__c media : mediaList){
            mediaTypePickSet.add(media.MediaType__c);
        }

        List<MediaType__c> mediaTypeList = [SELECT Id, Name FROM MediaType__c WHERE Name IN :mediaTypePickSet];
        Map<String, MediaType__c> mediaTypeMap = new Map<String, MediaType__c>();
        for(MediaType__c mediaType : mediaTypeList){
            mediaTypeMap.put(mediaType.Name, mediaType);
        }

        for(Media__c media : mediaList){
            if(media.MediaType__c != null){
                if(mediaTypeMap.get(media.MediaType__c) != null) {
                    MediaType__c mediaType = mediaTypeMap.get(media.MediaType__c);
                    media.Media_Type__c = mediaType.Id;
                    media.Media_Type_Code__c = media.Media_Type__c;
                }else{
                    media.addError('Please Contact Your Administrator');
                }
            }
        }
    }



    public override void onBeforeUpdate(List<sObject> olds, List<sObject> news, Map<Id, sObject> oldMap, Map<Id, sObject> newMap){
        List<Media__c> mediaList = (List<Media__c>) news;
        Set<String> mediaTypePickSet = new Set<String>();
        for(Media__c media : mediaList){
            Media__c oldMedia = (Media__c)oldMap.get(media.Id);
            if(oldMedia.MediaType__c != media.MediaType__c){
                if(media.MediaType__c == null){
                    media.Media_Type__c = null;
                }else{
                    mediaTypePickSet.add(media.MediaType__c);
                }
            }            
        }
        
        List<MediaType__c> mediaTypeList = [SELECT Id, Name FROM MediaType__c WHERE Name IN :mediaTypePickSet];
        Map<String, MediaType__c> mediaTypeMap = new Map<String, MediaType__c>();

        for(MediaType__c mediaType : mediaTypeList){
            mediaTypeMap.put(mediaType.Name, mediaType);
        }
        
        if(mediaTypeList.size() > 0){
            for(Media__c media : mediaList){
                if(media.MediaType__c != null){                
                    if(mediaTypeMap.get(media.MediaType__c) != null){
                        MediaType__c mediaType = mediaTypeMap.get(media.MediaType__c);
                        media.Media_Type__c = mediaType.Id;
                        media.Media_Type_Code__c = mediaType.Id;
                    }else{
                        media.addError('Please Contact Your Administrator');
                    }
                }
            }            
        }
    }
}