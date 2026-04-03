/**
 * @description       : 
 * @author            : GeonSang.Park@sobetec.com
 * @group             : 
 * @last modified on  : 04-29-2024
 * @last modified by  : geonsang.park@sobetec.com
**/
@isTest
public with sharing class SearchForBuyerController_TEST {
    @TestSetup
    static void makeData(){
        
    }

    @isTest
    static void unitTest(){
        
        Test.startTest();

        Agency__c agency = UTIL_TestDataFactory.createAgency();
        insert agency;
        Client__c client = UTIL_TestDataFactory.createClient(agency.Id);
        insert client;
        Product__c productCustom = UTIL_TestDataFactory.createProduct(client.Id);
        insert productCustom;
        Currency__c CurrencyCustom = UTIL_TestDataFactory.createCurrency();
        insert CurrencyCustom;
        Media__c media = UTIL_TestDataFactory.createMedia('Outdoor');
        insert media;
        Vendor__c vendor = UTIL_TestDataFactory.createVendor(false);
        insert vendor;
        MediaVendorMapping__c mapping = UTIL_TestDataFactory.createMediaVendorMapping(media.Id, vendor.Id);
        insert mapping;
        Campaign__c campaign = UTIL_TestDataFactory.createCampaign('Campaign', client.Id, productCustom.Id, CurrencyCustom.Id);
        insert campaign;
        MediaPlan__c mediaPlan = UTIL_TestDataFactory.createMediaPlan('Outdoor', campaign.Id, client.Id, productCustom.Id, media.Id, mapping.Id);
        insert mediaPlan;
        Estimate__c estimate = UTIL_TestDataFactory.createEstimate(campaign.Id);
        insert estimate;
        Estimate__c estimateWithPlans = UTIL_TestDataFactory.createEstimateWithPlans(campaign.Id, new List<Mediaplan__c>{mediaPlan});
        //insert estimateWithPlans;
        Order__c orderCustom = UTIL_TestDataFactory.createOrder(UserInfo.getUserId(), estimateWithPlans.Id);
        insert orderCustom;
        IO_Generate__c ioGenerate = UTIL_TestDataFactory.createIOGenerate(vendor.Id);
        insert ioGenerate;
        MediaPlanDetail__c mediaPlanDetail = UTIL_TestDataFactory.createMediaPlanDetail(mediaPlan.Id, orderCustom.Id, media.Id, vendor.Id, 'TV', campaign.Id, 'MINDSHARE');
        insert mediaPlanDetail;
        IO__c io = UTIL_TestDataFactory.createIO(client.Id, orderCustom.Id, productCustom.Id, vendor.Id, mediaPlanDetail.Id, campaign.Id);
        io.IO_Generate__c = ioGenerate.Id;
        insert io;
        Order__c orderUpdate = UTIL_TestDataFactory.createOrderWithMediaPlanDetailAndIO(orderCustom.Id, mediaPlanDetail.Id, io.Id);
        update orderUpdate;
        MediaPlanDetail__c mediaPlanDetailUpdate = UTIL_TestDataFactory.createMediaPlanDetailWithIO(mediaPlanDetail.Id, io.Id);
        update mediaPlanDetailUpdate;
        String textData = '테스트 데이터 입니다.';
        Blob convertData = Blob.valueOf(textData);
        ContentVersion cv = new ContentVersion(title='title');
        cv.PathOnClient='Test';
        cv.VersionData = convertData;
        insert cv;  
        List<ContentDocument> documents = [SELECT Id, Title, LatestPublishedVersionId FROM ContentDocument];
     
        ContentDocumentLink cdl = new ContentDocumentLink(ContentDocumentId=documents[0].Id,LinkedEntityId=ioGenerate.Id);
        insert cdl;
        

        SearchForBuyerController.getAgencyList();
        // parameter 순서
        // Integer year, Integer month, String mediaType, String vendorId, String range, 
        // String ioStatus, String clientId, String agency, String productId, String mediaId
        SearchForBuyerController.getSearchData(
        2023,99,'','All',vendor.Id,'All','All',client.Id,'All',productCustom.Id,media.Id,'name asc'
        );
        SearchForBuyerController.getSearchData(
        2023,99,'','All',vendor.Id,'Has IO','Draft',client.Id,agency.Name,productCustom.Id,media.Id,'name asc'
        );
        List<MediaPlan__c> mpList = new List<MediaPlan__c>{mediaPlan};
        SearchForBuyerController.getMediaPlanInfoAndDetails(mpList,'Draft');
        SearchForBuyerController.chkSendEmail(io.Id);
        List<MediaPlanDetail__c> mpdList = new List<MediaPlanDetail__c>{mediaPlanDetailUpdate};
        SearchForBuyerController.getIOFiles(mpdList);
        SearchForBuyerController.getPickListValuesIntoList();
        SearchForBuyerController.saveDescription(io.Id,'Test');
        SearchForBuyerController.checkVendor(mpdList);
        List<Map<String,String>> files = new List<Map<String,String>>();
        Map<String,String> cvMap = new Map<String,String>();
        cvMap.put('contentVersionId',cv.Id);
        cvMap.put('documentId', '');
        cvMap.put('name', '');
        files.add(cvMap);
        SearchForBuyerController.updateContentVersion(files);
        SearchForBuyerController.deleteContent(io.Id,cv.Id);
        SearchForBuyerController.getSortList();

        Test.stopTest();

    }

}