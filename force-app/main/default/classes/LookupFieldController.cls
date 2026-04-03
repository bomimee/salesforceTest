/**
 * @description       :
 * @author            : geonsang.park@sobetec.com
 * @group             :
 * @last modified on  : 02-26-2026
 * @last modified by  : JangJunHee
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   02-06-2024   geonsang.park@sobetec.com   Initial Version
**/
global with sharing class LookupFieldController {
    // Title        : obtainObjectList
    // Input params : searchKeyWord - String key for search, objectType - type of Lookup
    // Return value : List<SObject>
    // Description  : Method for obtaining records
    @AuraEnabled
    global static List<SObject> obtainObjectList(String searchKeyWord, String objectType, String lookupConditionField, String lookupConditionVal, String lookupConditionField2, String lookupConditionVal2, String lookupSQLFreeCondition, String additionalCondition) {
        List<SObject> obtainList = new List < SObject > ();
        String searchObjectType = objectType;
        if (objectType == 'Vendor__c' && String.isNotBlank(lookupConditionVal)) {
            searchObjectType = 'MediaVendorMapping__c';
        }
        // 20180626 殷 end GroupM業務だけ関連する、別のシステム使用する時に削除したください。
        String query = generateQuery(searchObjectType, searchKeyWord, false, lookupConditionField, lookupConditionVal, lookupConditionField2, lookupConditionVal2, lookupSQLFreeCondition, additionalCondition);
        System.debug('lookupConditionField'+lookupConditionField);
        System.debug('lookupSQLFreeCondition'+lookupSQLFreeCondition);
        System.debug('lookupConditionVal'+lookupConditionVal);
        System.debug(query);
        if (query != '') {
            obtainList = DataBase.query(query);
        }

        if (objectType == 'Vendor__c' && String.isNotBlank(lookupConditionVal) && !obtainList.isEmpty()) {
            return selectMediaVendor(obtainList, false);
        }

        

        return obtainList;
    }

    // Title        : obtainObjectById
    // Input params : searchById - Id for search, objectType - type of Lookup
    // Return value : SObject
    // Description  : Method for obtaining records
    @AuraEnabled
    global static SObject obtainObjectById(String searchById, String objectType) {

        List<SObject> obtainList = new List <SObject> ();
        SObjectType schemaType = Schema.getGlobalDescribe().get(objectType);
        Map<String, SObjectField> fieldMap = schemaType.getDescribe().fields.getMap();
        String query = 'SELECT Id, Name FROM ' + objectType + ' WHERE Id = \'' + searchById + '\' LIMIT 1';

        if (fieldMap.get('Id').getDescribe().isAccessible() && fieldMap.get('Name').getDescribe().isAccessible() && schemaType.getDescribe().isAccessible()) {
            obtainList = DataBase.query(query);

            if (!obtainList.isEmpty()) {
                return obtainList[0];
            }
        }
        return null;
    }

    // Title        : getMediaSubTypeId
    // Input params : searchById - Id for search, objectType - type of Lookup
    // Return value : SObject
    // Description  : Method for obtaining records
    @AuraEnabled
    global static SObject getMediaSubTypeId(String searchByName) {

        List<SObject> obtainList = new List <SObject> ();
        SObjectType schemaType = Schema.getGlobalDescribe().get('MediaSubType__c');
        Map<String, SObjectField> fieldMap = schemaType.getDescribe().fields.getMap();
        String query = 'SELECT Id, Name FROM MediaSubType__c WHERE Name = \'' + searchByName + '\' LIMIT 1';

        if (fieldMap.get('Id').getDescribe().isAccessible() && fieldMap.get('Name').getDescribe().isAccessible() && schemaType.getDescribe().isAccessible()) {
            obtainList = DataBase.query(query);

            if (!obtainList.isEmpty()) {
                return obtainList[0];
            }
        }
        return null;
    }

    // Title        : getInfo
    // Input params : objectType - type of Lookup
    // Return value : InfoWrapper
    // Description  : Method for obtaining info about sObject (color, icon etc.)
    @AuraEnabled
    global static InfoWrapper getInfo(String objectType) {

        InfoWrapper info = new InfoWrapper();
        Map<String, String> classicIconToLighting = new Map<String, String>();

        classicIconToLighting.put('plane32.png',         'custom20');
        classicIconToLighting.put('books32.png',         'custom55');
        classicIconToLighting.put('can32.png',           'custom59');
        classicIconToLighting.put('circle32.png',        'custom12');
        classicIconToLighting.put('dice32.png',          'custom66');
        classicIconToLighting.put('hammer32.png',        'custom44');
        classicIconToLighting.put('hotairBalloon32.png', 'custom74');
        classicIconToLighting.put('padlock32.png',       'custom77');
        classicIconToLighting.put('pda32.png',           'custom29');
        classicIconToLighting.put('redcross32.png',      'custom86');
        classicIconToLighting.put('shoppingCart32.png',  'custom93');
        classicIconToLighting.put('telescope32.png',     'custom39');
        classicIconToLighting.put('tvWidescreen32.png',  'custom100');
        classicIconToLighting.put('alarmClock32.png',    'custom25');
        classicIconToLighting.put('bottle32.png',        'custom56');
        classicIconToLighting.put('car32.png',           'custom31');
        classicIconToLighting.put('compass32.png',       'custom64');
        classicIconToLighting.put('factory32.png',       'custom32');
        classicIconToLighting.put('hands32.png',         'custom14');
        classicIconToLighting.put('insect32.png',        'custom34');
        classicIconToLighting.put('mail32.png',          'custom23');
        classicIconToLighting.put('pencil32.png',        'custom83');
        classicIconToLighting.put('sack32.png',          'custom17');
        classicIconToLighting.put('square32.png',        'custom7');
        classicIconToLighting.put('thermometer32.png',   'custom97');
        classicIconToLighting.put('umbrella32.png',      'custom60');
        classicIconToLighting.put('apple32.png',         'custom51');
        classicIconToLighting.put('box32.png',           'custom13');
        classicIconToLighting.put('castle32.png',        'custom61');
        classicIconToLighting.put('computer32.png',      'custom21');
        classicIconToLighting.put('fan32.png',           'custom2');
        classicIconToLighting.put('handsaw32.png',       'custom70');
        classicIconToLighting.put('ipPhone32.png',       'custom75');
        classicIconToLighting.put('map32.png',           'custom78');
        classicIconToLighting.put('people32.png',        'custom15');
        classicIconToLighting.put('safe32.png',          'custom87');
        classicIconToLighting.put('cash32.png',          'custom41');
        classicIconToLighting.put('ticket32.png',        'custom45');
        classicIconToLighting.put('whistle32.png',       'custom82');
        classicIconToLighting.put('balls32.png',         'custom52');
        classicIconToLighting.put('bridge32.png',        'custom37');
        classicIconToLighting.put('cd32.png',            'custom49');
        classicIconToLighting.put('creditCard32.png',    'custom40');
        classicIconToLighting.put('flag32.png',          'custom26');
        classicIconToLighting.put('headset32.png',       'custom71');
        classicIconToLighting.put('jewel32.png',         'custom43');
        classicIconToLighting.put('measuringTape32.png', 'custom79');
        classicIconToLighting.put('phone32.png',         'custom22');
        classicIconToLighting.put('sailboat32.png',      'custom88');
        classicIconToLighting.put('star32.png',          'custom11');
        classicIconToLighting.put('train32.png',         'custom36');
        classicIconToLighting.put('wrench32.png',        'custom19');
        classicIconToLighting.put('bank32.png',          'custom16');
        classicIconToLighting.put('building32.png',      'custom24');
        classicIconToLighting.put('cellPhone32.png',     'custom28');
        classicIconToLighting.put('tvCTR32.png',         'custom99');
        classicIconToLighting.put('form32.png',          'custom18');
        classicIconToLighting.put('heart32.png',         'custom1');
        classicIconToLighting.put('keys32.png',          'custom76');
        classicIconToLighting.put('microphone32.png',    'custom35');
        classicIconToLighting.put('stamp32.png',         'custom46');
        classicIconToLighting.put('saxophone32.png',     'custom89');
        classicIconToLighting.put('stethoscope32.png',   'custom94');
        classicIconToLighting.put('chest32.png',         'custom42');
        classicIconToLighting.put('bell32.png',          'custom53');
        classicIconToLighting.put('buildingBlock32.png', 'custom57');
        classicIconToLighting.put('chalkboard32.png',    'custom18');
        classicIconToLighting.put('cup32.png',           'custom65');
        classicIconToLighting.put('gears32.png',         'custom67');
        classicIconToLighting.put('helicopter32.png',    'custom72');
        classicIconToLighting.put('laptop32.png',        'custom27');
        classicIconToLighting.put('moon32.png',          'custom10');
        classicIconToLighting.put('presenter32.png',     'custom84');
        classicIconToLighting.put('scales32.png',        'custom90');
        classicIconToLighting.put('stopwatch32.png',     'custom95');
        classicIconToLighting.put('triangle32.png',      'custom6');
        classicIconToLighting.put('bigtop32.png',        'custom50');
        classicIconToLighting.put('boat32.png',          'custom54');
        classicIconToLighting.put('caduceus32.png',      'custom58');
        classicIconToLighting.put('camera32.png',        'custom38');
        classicIconToLighting.put('knight32.png',        'custom47');
        classicIconToLighting.put('chip32.png',          'custom63');
        classicIconToLighting.put('desk32.png',          'custom33');
        classicIconToLighting.put('diamond32.png',       'custom8');
        classicIconToLighting.put('globe32.png',         'custom68');
        classicIconToLighting.put('guitar32.png',        'custom69');
        classicIconToLighting.put('hexagon32.png',       'custom4');
        classicIconToLighting.put('highwaySign32.png',   'custom73');
        classicIconToLighting.put('leaf32.png',          'custom5');
        classicIconToLighting.put('lightning32.png',     'custom9');
        classicIconToLighting.put('motorcycle32.png',    'custom80');
        classicIconToLighting.put('musicalNote32.png',   'custom81');
        classicIconToLighting.put('radarDish32.png',     'custom30');
        classicIconToLighting.put('realEstateSign32.png', 'custom85');
        classicIconToLighting.put('shield32.png',        'custom91');
        classicIconToLighting.put('ship32.png',          'custom92');
        classicIconToLighting.put('streetSign32.png',    'custom96');
        classicIconToLighting.put('sun32.png',           'custom3');
        classicIconToLighting.put('trophy32.png',        'custom48');
        classicIconToLighting.put('truck32.png',         'custom98');
        classicIconToLighting.put('plane32.png',         'custom20');


        try {

            SObjectType sObjectTypeItem = Schema.getGlobalDescribe().get(objectType);
            Schema.DescribeSObjectResult objectDescribeResult =  sObjectTypeItem.getDescribe();

            info.objectLabel = objectDescribeResult.getLabel();
            info.objectPluralLabel = objectDescribeResult.getLabelPlural();
            info.iconPath = '';

            if (info.objectPluralLabel == 'Users') {
                info.iconPath = '/assets/icons/standard/user';
                info.iconColor = '67cbe4';
            } else {

                for (DescribeTabSetResult tsr : Schema.describeTabs()) {
                    for (DescribeTabResult tr : tsr.getTabs()) {

                        if (tr.getLabel() == info.objectPluralLabel) {
                            List<Schema.DescribeIconResult> iconDesc = tr.getIcons();

                            if (!tr.isCustom()) {
                                if (objectType.toLowerCase() == 'product2') {
                                    info.iconPath = '/assets/icons/standard/product';
                                } else if (objectType.toLowerCase() == 'order' || objectType.toLowerCase() == 'orderitem') {
                                    info.iconPath = '/assets/icons/standard/orders';
                                } else {
                                    info.iconPath = '/assets/icons/standard/'+ objectType.toLowerCase();
                                }
                            } else {
                                info.iconPath = '/assets/icons/custom/' + classicIconToLighting.get(iconDesc[0].getUrl().substringAfterLast('/'));
                            }

                            List<Schema.DescribeColorResult> colorDesc = tr.getColors();

                            info.iconColor = colorDesc[0].getColor();
                            break;
                        }
                    }
                }

            }
        } catch (Exception ex) {
            System.debug('Exception. Error: ' + ex.getMessage() + '. Line: ' + ex.getLineNumber());
        }

        return info;
    }

    // Title        : showRecentViewed
    // Input params : objectType - type of Lookup
    // Return value : List<SObject>
    // Description  : Method for obtaining 5 Lastviewed records
    @AuraEnabled
    global static List<SObject> showRecentViewed(String objectType, String lookupConditionField, String lookupConditionVal, String lookupConditionField2, String lookupConditionVal2, String lookupSQLFreeCondition, String additionalCondition) {
        List<SObject> recentRecordsList = new List<SObject>();

        // 20180626 殷 start GroupM業務だけ関連する、別のシステム使用する時に削除したください。
        String searchObjectType = objectType;
        if (objectType == 'MediaVendor__c' && String.isNotBlank(lookupConditionVal)) {
            searchObjectType = 'MediaVendorMapping__c';
        }
        // 20180626 殷 end GroupM業務だけ関連する、別のシステム使用する時に削除したください。

        String query = generateQuery(searchObjectType, '', true, lookupConditionField, lookupConditionVal, lookupConditionField2, lookupConditionVal2, lookupSQLFreeCondition, additionalCondition);

        if (query != '') {
            recentRecordsList = DataBase.query(query);
        }

        // 20180626 殷 start GroupM業務だけ関連する、別のシステム使用する時に削除したください。
        if (objectType == 'MediaVendor__c' && String.isNotBlank(lookupConditionVal) && !recentRecordsList.isEmpty()) {
            return selectMediaVendor(recentRecordsList, true);
        }
        // 20180626 殷 end GroupM業務だけ関連する、別のシステム使用する時に削除したください。

        if (objectType == 'MediaPlan__c') {
            List<SObject> newObtainList = new List < SObject > ();

            // case 별 중복제거
            switch on additionalCondition {
                when 'MediaPlan-MediaType' {
                    Map<String, SObject> mediaTypeMap = new Map<String, SObject>();

                    for (SObject so : recentRecordsList) {
                        String mediaType = (String) so.get('MediaType__c');
                        mediaTypeMap.put(mediaType, so);
                    }
                    recentRecordsList = mediaTypeMap.values();
                }
                when 'MediaPlan-Media' {
                    Map<Id, SObject> mediaMap = new Map<Id, SObject>();

                    for (SObject so : recentRecordsList) {
                        Id mediaId = (Id) so.get('Media__c');
                        mediaMap.put(mediaId, so);
                    }
                    recentRecordsList = mediaMap.values();
                }
                when 'MediaPlan-Vendor' {
                    Map<Id, SObject> mediaVendorMap = new Map<Id, SObject>();

                    for (SObject so : recentRecordsList) {
                        Id vendorId = (Id) so.get('Vendor__c');
                        mediaVendorMap.put(vendorId, so);
                    }
                    recentRecordsList = mediaVendorMap.values();
                }
            }
        }

        return recentRecordsList;
    }


    // Title        : generateQuery
    // Input params : objectType - type of Lookup, searchKeyWord - String key for search, isLastViewed - is it for lastViewed
    // Return value : List<SObject>
    // Description  : Method for obtaining 5 Lastviewed records
    public static String generateQuery(String objectType, String searchKeyWord, Boolean isLastViewed, String lookupConditionField, String lookupConditionVal, String lookupConditionField2, String lookupConditionVal2, String lookupSQLFreeCondition, String additionalCondition) {

        String query = '';
        String clause = obtaineClause (objectType, searchKeyWord, additionalCondition);
        List<String> fieldList = obtainFieldList(objectType);
        SObjectType schemaType = Schema.getGlobalDescribe().get(objectType);

        if (!fieldList.isEmpty() && schemaType.getDescribe().isAccessible()) {
            query = 'SELECT ' + String.join(fieldList, ',');
            // 20180626 殷 end GroupM業務だけ関連する、別のシステム使用する時に削除したください。
            if (objectType == 'MediaVendorMapping__c') {
                query += ',MediaVendor__c ';
            }
            if(objectType == 'Contact'){
                query += ', Vendor__c, Email ';
            }
            // 20180626 殷 end GroupM業務だけ関連する、別のシステム使用する時に削除したください。
            query += ' FROM ' + objectType;
            query += ' ' + clause;

            if (isLastViewed) {  //歴史
                // query += ' WHERE LastViewedDate != null ';
                query += ' WHERE Id != null ';
                if (String.isNotBlank(lookupConditionField) && String.isNotBlank(lookupConditionVal)) {
                    query += ' AND ' + lookupConditionField +' IN (\'' + lookupConditionVal + '\') ';
                }
                if (String.isNotBlank(lookupConditionField2)  && (lookupConditionVal2 == 'true' || lookupConditionVal2 == 'false') ) {
                    query += ' AND ' + lookupConditionField2 +' = ' + lookupConditionVal2 ;
                }
                else if (String.isNotBlank(lookupConditionField2) && String.isNotBlank(lookupConditionVal2)) {
                    query += ' AND ' + lookupConditionField2 +' = \'' + lookupConditionVal2 + '\' ';
                }

                // TODO : 주석 해제
                if (String.isNotBlank(lookupSQLFreeCondition)) {
                    if (objectType.toUpperCase() == 'USER') {
                        List<String> strQuery = query.split('WHERE');
                        String str1 = strQuery[0];
                        String str2 = strQuery[1];
                        String str3 = ' (' + str2;
                        query = str1 + ' WHERE ' + str3;
                        system.debug('lookupSQLFreeCondition :' + lookupSQLFreeCondition);
                        if (lookupSQLFreeCondition.contains('Id')) {
                            system.debug('gege');
                            lookupSQLFreeCondition += '= \'' + UserInfo.getUserId() + '\'';
                        }
                        query += ' AND (Name != \'Test Planner\' AND Name != \'Test_Buyer\')';
                        query += ') OR ' + lookupSQLFreeCondition;
                    }

                }
                if(objectType == 'Contact' && lookupSQLFreeCondition == 'IO'){
                    if(String.isNotBlank(lookupConditionVal2)){
                        IO__c io = [SELECT Id, Name, Vendor__c FROM IO__c WHERE Id =:lookupConditionVal2];
                        query += 'AND Vendor__c = ' + '\'' + io.Vendor__c + '\'';
                    }
                    System.debug('query :: ' + query);
                }
                if(objectType == 'Media__c' || objectType == 'MediaVendorMapping__c'){
                    query += ' AND Closed__c = false ';
                }else if(objectType == 'Product__c' || objectType == 'Client__c' || objectType == 'Vendor__c'){
                    query += ' AND Invalid__c = false ';
                }
                if (objectType == 'Employee__c') {
                    query += ' AND FM_IsActive__c = true AND Profile__c LIKE \'%Planner%\' ';
                }
                // 2018/04/10 劉 Start GroupM業務だけ関連する、別のシステム使用する時に削除したください。
                Set<String> mstSet = new Set<String> {'CLIENTMASTER__C', 'PRODUCT__C', 'MEDIAMASTER__C', 'MEDIAVENDORMAPPING__C', 'MEDIAVENDOR__C'};
                if (mstSet.contains(objectType.toUpperCase())) {
                    //query += ' AND Invalid__c = false ';
                }
                // 2018/04/10 劉 end
                // 2018/05/22 劉 Start GroupM業務だけ関連する、別のシステム使用する時に削除したください。
                if (objectType == 'Billing__c') {
                    query += ' AND BillingForSystem__c = false ';
                }
                // 2018/05/22 劉 end
                // 2018/05/10 GroupM業務にVendorとProductの場合、LIMIT 5 削除、別のシステム使用する時に条件削除してください。
                if (objectType == 'MediaVendorMapping__c' || (objectType == 'Product__c' && lookupConditionField == 'Client__c')) {
                    query += ' ORDER BY LastViewedDate DESC NULLS LAST ';
                    // 20180612　追加 Create Billing と Create MDF　画面に検索条件設定 start
                    if (objectType == 'Product__c') {
                        // 2023-09-15 limit 삭제
                        // query += ' LIMIT 4 ';
                    }
                    // 20180612　追加 end
                } else if (objectType == 'Billing__c' || objectType == 'BillingDetail__c' || objectType == 'MediaPlan__c' || objectType == 'PO__c') {
                    query += ' ORDER BY Name ';
                    // 20220518 劉 Start GROUPMJAPAN-672
                } else {
                    query += ' ORDER BY LastViewedDate DESC NULLS LAST ';
                    // LIMIT 5 ';
                }

            }else{  //検索条件より
                if (String.isNotBlank(lookupConditionField) && String.isNotBlank(lookupConditionVal)) {
                    query += ' AND ' + lookupConditionField +' IN (\'' + lookupConditionVal + '\') ';
                }
                if (String.isNotBlank(lookupConditionField2)  && (lookupConditionVal2 == 'true' || lookupConditionVal2 == 'false') ) {
                    query += ' AND ' + lookupConditionField2 +' = ' + lookupConditionVal2 ;
                }
                else if (String.isNotBlank(lookupConditionField2) && String.isNotBlank(lookupConditionVal2)) {
                    query += ' AND ' + lookupConditionField2 +' = \'' + lookupConditionVal2 + '\' ';
                }
                if (String.isNotBlank(lookupSQLFreeCondition)) {
                    if (objectType.toUpperCase() == 'USER') {
                        List<String> strQuery = query.split('WHERE');
                        String str1 = strQuery[0];
                        String str2 = strQuery[1];
                        String str3 = ' (' + str2;
                        query = str1 + ' WHERE ' + str3;
                        system.debug('lookupSQLFreeCondition :' + lookupSQLFreeCondition);
                        if (lookupSQLFreeCondition.contains('Id')) {
                            system.debug('gege');
                            lookupSQLFreeCondition += '= \'' + UserInfo.getUserId() + '\'';
                        }
                        query += ' AND (Name != \'Test Planner\' AND Name != \'Test_Buyer\')';
                        query += ') OR ' + lookupSQLFreeCondition;
                    }
                }
                if(objectType == 'Media__c' || objectType == 'MediaVendorMapping__c'){
                    query += ' AND Closed__c = false ';
                }else if(objectType == 'Product__c' || objectType == 'Client__c' || objectType == 'Vendor__c'){
                    query += ' AND Invalid__c = false ';
                }
                if (objectType == 'Employee__c') {
                    query += ' AND FM_IsActive__c = true AND Profile__c LIKE \'%Planner%\' ';
                }
                // TODO : 주석 해제
                // if (String.isNotBlank(lookupSQLFreeCondition)) {
                //     if (objectType.toUpperCase() == 'MEDIAMASTER__C') {
                //         if (lookupSQLFreeCondition.contains('@Internet')) {
                //             lookupSQLFreeCondition = lookupSQLFreeCondition.replace('@Internet', '\'' + System.Label.DigitalMediaType.replace(',', '\',\'') + '\',\'Internet\'');
                //         } else if (lookupSQLFreeCondition.contains('@XAXIS')) {
                //             lookupSQLFreeCondition = lookupSQLFreeCondition.replace('@XAXIS', '\'' + System.Label.DigitalMediaType.replace(',', '\',\'') + '\',\'XAXIS\'');
                //         } else if (lookupSQLFreeCondition.contains('@Traditional')) {
                //             lookupSQLFreeCondition = lookupSQLFreeCondition.replace('@Traditional', '\'' + System.Label.TraMediaType.replace(',', '\',\'') + '\'');
                //         }
                //     }
                //     query += ' AND ' + lookupSQLFreeCondition;
                // }
                // 2018/04/10 劉 Start GroupM業務だけ関連する、別のシステム使用する時に削除したください。
                Set<String> mstSet = new Set<String> {'CLIENTMASTER__C', 'PRODUCT__C', 'MEDIAMASTER__C', 'MEDIAVENDORMAPPING__C', 'MEDIAVENDOR__C'};
                if (mstSet.contains(objectType.toUpperCase())) {
                    //query += ' AND Invalid__c = false ';
                }
                // 2018/04/10 劉 end
                // 2018/05/22 劉 Start GroupM業務だけ関連する、別のシステム使用する時に削除したください。
                if (objectType == 'Billing__c') {
                    query += ' AND BillingForSystem__c = false ';
                }
                // 2018/05/22 劉 end
            }
        }
        System.debug(query);

        return query;
    }

    public static List<SObject> runQuery(String objectType, String searchKeyWord, Boolean isLastViewed) {

        String query = '';
        List<SObject> obtainList = new List <SObject> ();

        String clause = obtaineClause (objectType, searchKeyWord);
        List<String> fieldList = obtainFieldList(objectType);
        SObjectType schemaType = Schema.getGlobalDescribe().get(objectType);

        if (!fieldList.isEmpty() && schemaType.getDescribe().isAccessible()) {
            query = 'SELECT ' + String.join(fieldList, ',');
            query += ' FROM ' + objectType;
            query += ' ' + clause;

            if (isLastViewed) {
                query += ' WHERE LastViewedDate != null ORDER BY LastViewedDate DESC ';
                query += ' LIMIT 5';
            }

            obtainList = DataBase.query(query);
        }

        return obtainList;
    }

    private static Set<String> obtainFieldSet(String sObjectType) {

        Set<String> fieldSet = new Set<String>();

        if (sObjectType.toLowerCase() == 'case') {
            fieldSet.addAll(new Set<String>{'Id', 'CaseNumber', 'Subject'});
        } else if (sObjectType.toLowerCase() == 'contract') {
            fieldSet.addAll(new Set<String>{'Id', 'ContractNumber'});
        } else if (sObjectType.toLowerCase() == 'order') {
            fieldSet.addAll(new Set<String>{'Id', 'OrderNumber'});
        } else if (sObjectType.toLowerCase() == 'orderitem') {
            fieldSet.addAll(new Set<String>{'Id', 'OrderItemNumber'});
        } else {
            fieldSet.addAll(new Set<String>{'Id', 'Name'});
        }

        // 2026.01.05 수정 : MediaPlan 관련 필드 추가
        if (sObjectType.toLowerCase() == 'contact' || sObjectType.toLowerCase() == 'user' ) {
            fieldSet.addAll(new Set<String>{'FirstName', 'LastName'});
        }else if (sObjectType.toLowerCase() == 'contact' || sObjectType.toLowerCase() == 'order' || sObjectType.toLowerCase() == 'contract') {
            fieldSet.add('Account.Name');
        }else if (sObjectType.toLowerCase() == 'lead') {
            fieldSet.addAll(new Set<String>{'FirstName', 'LastName', 'Title'});
        }else if (sObjectType.toLowerCase() == 'product2') {
            fieldSet.add('ProductCode');
        }else if (sObjectType.toLowerCase() == 'mediaplan__c') {
            fieldSet.addAll(new Set<String>{'Id', 'Name', 'Media__r.Name', 'Media__c', 'MediaType__c', 'Vendor__c', 'Vendor__r.Name'});
        }

        return fieldSet;
    }

    private static List<String> obtainFieldList(String sObjectType) {

        SObjectType schemaType = Schema.getGlobalDescribe().get(sObjectType);
        Map<String, SObjectField> fieldMap = schemaType.getDescribe().fields.getMap();
        List<String> fieldList = new List<String>();
        SObjectType schemaTypeAccount = Schema.getGlobalDescribe().get('Account');
        Map<String, SObjectField> accountFieldMap = schemaTypeAccount.getDescribe().fields.getMap();

        Set<String> fieldSet = new Set<String>();
        fieldSet = obtainFieldSet(sObjectType);

        if (!fieldSet.isEmpty() && schemaType.getDescribe().isAccessible()) {

            for (String field_i : fieldSet) {
                System.debug('field_i ::: ' + field_i);

                // 2026.01.05 수정 후 : default 를 if 맨 위에 두니 검사해야 할 항목이 너무 많아짐 + MediaPlan 관련 필드 추가
                if (field_i == 'Media__c' || field_i == 'Media__r.Name' || field_i == 'MediaType__c' || field_i == 'Vendor__c' || field_i == 'Vendor__r.Name') {
                    fieldList.add(field_i.trim());
                } else if (field_i != 'Account.Name' && fieldMap.get(field_i).getDescribe().isAccessible()){
                    fieldList.add(field_i.trim());
                } else if (schemaTypeAccount.getDescribe().isAccessible() && fieldMap.get('AccountId').getDescribe().isAccessible() && field_i.contains('Account') && fieldMap.get('AccountId').getDescribe().isAccessible() && accountFieldMap.get('Name').getDescribe().isAccessible()){
                    fieldList.add(field_i.trim());
                }

                // 수정 전 
                // if (field_i != 'Account.Name' && fieldMap.get(field_i).getDescribe().isAccessible()) {
                //     fieldList.add(field_i.trim());
                // } else if (field_i == 'Media__c' || field_i == 'Media__r.Name' || field_i == 'MediaType__c' || field_i == 'Vendor__c' || field_i == 'Vendor__r.Name') {
                //     fieldList.add(field_i.trim());
                // } else if (schemaTypeAccount.getDescribe().isAccessible() && fieldMap.get('AccountId').getDescribe().isAccessible() && field_i.contains('Account') && fieldMap.get('AccountId').getDescribe().isAccessible() && accountFieldMap.get('Name').getDescribe().isAccessible()){
                //     fieldList.add(field_i.trim());
                // }
                System.debug('fieldList ::: ' + fieldList);
            }
        }

        return fieldList;
    }

    private static String obtaineClause (String sObjectType, String searchKeyWord) {
        String clause = '', searchKey = '';

        if (searchKeyWord != null && searchKeyWord != '') {
            searchKey = '%' + searchKeyWord + '%';
            // 2018/06/06 劉 Start GroupM業務だけ関連する、別のシステム使用する時に削除したください。
            if (sObjectType == 'MediaMaster__c') {
                searchKey = searchKeyWord + '%';
            }
            // 2018/06/06 劉 End

            if (sObjectType.toLowerCase() == 'case') {
                clause += ' WHERE CaseNumber Like \'' + searchKey + '\' OR Subject Like \'' + searchKey + '\'';
            } else if (sObjectType.toLowerCase() == 'user') {
                clause += ' WHERE (Name Like \'' + searchKey + '\' OR FirstName Like \'' + searchKey + '\' OR LastName Like \'' + searchKey + '\')';
            } else if (sObjectType.toLowerCase() == 'contact') {
                clause += ' WHERE (Name Like \'' + searchKey + '\' OR Account.Name Like \'' + searchKey + '\' OR FirstName Like\'' + searchKey + '\' OR LastName Like\'' + searchKey + '\')';
            } else if (sObjectType.toLowerCase() == 'lead') {
                clause += ' WHERE Name Like \'' + searchKey + '\' OR Title Like \'' + searchKey + '\' OR FirstName Like\'' + searchKey + '\' OR LastName Like\'' + searchKey + '\'';
            } else if (sObjectType.toLowerCase() == 'product2') {
                clause += ' WHERE Name Like \'' + searchKey + '\' OR ProductCode Like \'' + searchKey + '\'';
            } else if (sObjectType.toLowerCase() == 'contract') {
                clause += ' WHERE ContractNumber Like \'' + searchKey + '\' OR Account.Name Like \'' + searchKey + '\'';
            } else if (sObjectType.toLowerCase() == 'order') {
                clause += ' WHERE OrderNumber Like \'' + searchKey + '\' OR Account.Name Like \'' + searchKey + '\'';
            } else if (sObjectType.toLowerCase() == 'orderitem') {
                clause += ' WHERE OrderItemNumber Like \'' + searchKey + '\'';
            }else {
                clause += ' WHERE Name Like \'' + searchKey + '\'';
            }
        }
        return clause;
    }
    // 2026.01.05 추가 runQuery 까지 수정하려면 너무 오래걸려서 파라미터 additinoalCondition 추가 후 오버로딩
    private static String obtaineClause (String sObjectType, String searchKeyWord, String additinoalCondition) {
        String clause = '', searchKey = '';

        if (searchKeyWord != null && searchKeyWord != '') {
            searchKey = '%' + searchKeyWord + '%';
            // 2018/06/06 劉 Start GroupM業務だけ関連する、別のシステム使用する時に削除したください。
            if (sObjectType == 'MediaMaster__c') {
                searchKey = searchKeyWord + '%';
            }
            // 2018/06/06 劉 End

            if (sObjectType.toLowerCase() == 'case') {
                clause += ' WHERE CaseNumber Like \'' + searchKey + '\' OR Subject Like \'' + searchKey + '\'';
            } else if (sObjectType.toLowerCase() == 'user') {
                clause += ' WHERE (Name Like \'' + searchKey + '\' OR FirstName Like \'' + searchKey + '\' OR LastName Like \'' + searchKey + '\')';
            } else if (sObjectType.toLowerCase() == 'contact') {
                clause += ' WHERE (Name Like \'' + searchKey + '\' OR Account.Name Like \'' + searchKey + '\' OR FirstName Like\'' + searchKey + '\' OR LastName Like\'' + searchKey + '\')';
            } else if (sObjectType.toLowerCase() == 'lead') {
                clause += ' WHERE Name Like \'' + searchKey + '\' OR Title Like \'' + searchKey + '\' OR FirstName Like\'' + searchKey + '\' OR LastName Like\'' + searchKey + '\'';
            } else if (sObjectType.toLowerCase() == 'product2') {
                clause += ' WHERE Name Like \'' + searchKey + '\' OR ProductCode Like \'' + searchKey + '\'';
            } else if (sObjectType.toLowerCase() == 'contract') {
                clause += ' WHERE ContractNumber Like \'' + searchKey + '\' OR Account.Name Like \'' + searchKey + '\'';
            } else if (sObjectType.toLowerCase() == 'order') {
                clause += ' WHERE OrderNumber Like \'' + searchKey + '\' OR Account.Name Like \'' + searchKey + '\'';
            } else if (sObjectType.toLowerCase() == 'orderitem') {
                clause += ' WHERE OrderItemNumber Like \'' + searchKey + '\'';
            } else if (sObjectType.toLowerCase() == 'mediaplan__c') {
                switch on additinoalCondition {
                    when 'MediaPlan-MediaType' {
                        clause += ' WHERE MediaType__c Like \'' + searchKey + '\'';
                    }
                    when 'MediaPlan-Media' {
                        clause += ' WHERE Media__r.Name Like \'' + searchKey + '\'';
                    }
                    when 'MediaPlan-Vendor' {
                        clause += ' WHERE Vendor__r.Name Like \'' + searchKey + '\'';
                    }
                    when else {
                        clause += ' WHERE Name Like \'' + searchKey + '\'';
                    }
                }
            }else {
                clause += ' WHERE Name Like \'' + searchKey + '\'';
            }
        }
        return clause;
    }

    /**
     * MediaVendorデータ取得する
     * GroupM業務だけ関連する、別のシステム使用する時に削除したください。
     */
    private static List<Vendor__c> selectMediaVendor(List<MediaVendorMapping__c> mediaVendorMappingList, Boolean isLastViewed) {

        List<Id> mediaVendorIdList = new List<Id>();
        for (MediaVendorMapping__c mediaVendorMappingObj : mediaVendorMappingList) {
            system.debug(mediaVendorMappingObj);
            mediaVendorIdList.add(mediaVendorMappingObj.MediaVendor__c);
        }

        List<String> fieldList = obtainFieldList('Vendor__c');
        String selectSql = 'SELECT ' + String.join(fieldList, ',');
        selectSql += ' FROM Vendor__c ';
        selectSql += ' WHERE Id IN :mediaVendorIdList ';
        //selectSql += ' AND Invalid__c = false ';
        if (isLastViewed) {
            selectSql += ' ORDER BY LastViewedDate DESC NULLS LAST ';
        }
        return DataBase.query(selectSql);
    }

    global class InfoWrapper {
        @AuraEnabled
        global String objectLabel { get; set; }
        @AuraEnabled
        global String objectPluralLabel { get; set; }
        @AuraEnabled
        global String iconPath { get; set; }
        @AuraEnabled
        global String iconColor { get; set; }
        @AuraEnabled
        global SObject objRecord { get; set; }

    }

}