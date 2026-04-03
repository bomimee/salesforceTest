/**
 * @description       :
 * @author            : deokjun.kim@sobetec.com
 * @group             :
 * @last modified on  : 09-10-2025
 * @last modified by  : JangJunHee
**/
public with sharing class EmailTemplateController {

    @AuraEnabled
    public static initData getTemplate(String recordId, String tempName){
        initData result = new initData();
        result.temp = EmailTemplateController.getTemplateBySomething(tempName);

        return result;
    }


    private static EmailTemplate getTemplateBySomething(String templateName) {
       // String templateDevName = templateName;
        Map<String,String> mapList = new Map<String,String>();
        List<EmailTemplate> temps = [SELECT Id
                                            ,Name
                                            ,DeveloperName
                                            ,Subject
                                            ,HtmlValue
                                        FROM EmailTemplate
                                        WHERE DeveloperName = :templateName LIMIT 1];
        if(!temps.isEmpty()) {
            EmailTemplate temp = temps[0];
            try {
                String tempHtml = temp.HtmlValue;

                // Pattern pat = Pattern.compile('(\\{\\!)(.*?)(\\})');
                // Matcher mat = pat.matcher(tempHtml);
                // Integer idx = 0;
                // system.debug(pat);
                // system.debug(mat);
                // while(mat.find()){
                //     System.debug(mat.group());
                //     tempHtml = tempHtml.replace(mat.group(), '{'+idx+'}');
                //     idx++;
                // }
                // system.debug(tempHtml);
                // for(integer i = 0; i < idx; i++) {
                //     tempHtml = tempHtml.replace('{'+i+'}', 'String1');
                // }

                temp.HtmlValue = tempHtml;
                System.debug('temp?????'+tempHtml);
            } catch (Exception e) {
                system.debug(e);
                system.debug(e.getLineNumber());
            }





            return temp;
        } else return new EmailTemplate();
    }

    @AuraEnabled
    public static String sendEmailForApproval(String recordId, String clientEmail, String ccEmail, String tempName, String htmlBody, String targetObj, String pageName, String pSubject, String pdfType) {
        Savepoint sp = Database.setSavepoint();
            EmailTemplate template = [SELECT Id, DeveloperName, Subject, HtmlValue FROM EmailTemplate WHERE DeveloperName = :tempName];
            //Contact con = [SELECT Id FROM Contact WHERE Is_System__c = TRUE LIMIT 1];
            messaging.SingleEmailMessage mail=new messaging.SingleEmailMessage();
            String pdfTypeRender = '';
           String result = '';
            try {
                switch on pdfType {
                    when  'GC_O_M'{
                        pdfTypeRender = 'GroupM-Centric Media Cost Multi-Line';
                    }
                    when  'GC_O_T'{
                        pdfTypeRender = 'GroupM-Centric Media Cost Total (Single-Line)';
                    }
                    when  'AC_O_M'{
                        pdfTypeRender = 'GroupM-Centric Agency Commission Multi-Line';
                    }
                    when  'AC_O_T'{
                        pdfTypeRender = 'GroupM-Centric Agency Commission Total (Single-Line)';
                    }
                    when  'CN_O_M'{
                        pdfTypeRender = 'GroupM-Centric Credit Note Multi-Line';
                    }
                    when  'CN_O_T'{
                        pdfTypeRender = 'GroupM-Centric Credit Note Total (Single-Line)';
                    }
                    when  'GC_AC_M'{
                        pdfTypeRender = 'GroupM-Centric Media cost Multi-Line + AC Multi-Line';
                    }
                    when  'GC_T_AC_T'{
                        pdfTypeRender = 'GroupM-Centric Media Cost Total (Single-Line) + AC Total (Single-Line)';
                    }
                    when  'G_GC_O_M'{
                        pdfTypeRender = 'Client-Centric Media Cost Multi-Line';
                    }
                    when  'G_GC_O_T'{
                        pdfTypeRender = 'Client-Centric Media Cost Total (Single-Line)';
                    }
                    when  'G_AC_O_M'{
                        pdfTypeRender = 'Client-Centric Agency Commission Multi-Line';
                    }
                    when  'G_AC_O_T'{
                        pdfTypeRender = 'Client-Centric Agency Commission Total (Single-Line)';
                    }
                    when  'G_CN_O_M'{
                        pdfTypeRender = 'Client-Centric Credit Note Multi-Line';
                    }
                    when  'G_CN_O_T'{
                        pdfTypeRender = 'Client-Centric Credit Note Total (Single-Line)';
                    }
                    when  'G_GC_AC_M'{
                        pdfTypeRender = 'Client-Centric Media cost Multi-Line + AC Multi-Line';
                    }
                    when  'G_GC_T_AC_T'{
                        pdfTypeRender = 'Client-Centric Media Cost Total (Single-Line) + AC Total (Single-Line)';
                    }
                }
                System.debug('pdfTypeRender :: ' + pdfTypeRender);
                //깡통 List Setting
                List<IO__c> updateIOList;
                Estimate__c est;
                Billing__c bill;
                String IOIds = '';
                InboundEmailHistory__c IEH;
                String logo = '';
                String IPAdd = getUserIPAddress();
                
                if(targetObj == 'IO') {

                    List<String> ids = new List<String>();
                    if(recordId.contains(',')) {
                        ids = recordId.split(',');
                    } else {
                        ids.add(recordId);
                    }
                    List<IO__c> ioList = [SELECT Id, IO_Generate__c, Vendor__c FROM IO__c WHERE Id IN :ids];
                    updateIOList = ioList;
                    IO_Generate__c IOG = new IO_Generate__c(Send_Date__c = system.today(), IsSend__c = true, Vendor__c = ioList[0].Vendor__c);
                    insert IOG;
                    IOIds = recordId;
                    recordId = IOG.Id;

                    List<IO_Generate__c> masterIOGenerate = [SELECT Id FROM IO_Generate__c WHERE Master_File_Attach__c = TRUE LIMIT 1];
                    List<Id> iogenerateIdList = new List<Id>();
                    iogenerateIdList.add(masterIOGenerate[0].Id);
                    List<ContentVersion> masterCVList = [SELECT Id, ContentDocumentId,From_RecordId_fileupload__c FROM ContentVersion WHERE Person_in_charge__c = :UserInfo.getUserId() AND From_RecordId_fileupload__c IN :iogenerateIdList];
                    if(masterCVList != null) {
                        Set<String> ctDocIds = new Set<String>();
                        for(ContentVersion upCV : masterCVList) {
                            ctDocIds.add(upCV.ContentDocumentId);
                            upCV.From_RecordId_fileupload__c = IOG.Id;
                        }
                        update masterCVList;

                        List<ContentDocumentLink> cdlList = [SELECT Id, LinkedEntityId, ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId IN :iogenerateIdList AND contentdocumentId IN :ctDocIds];
                        if(cdlList != null) {
                            List<ContentDocumentLink> intDocLinks = new List<ContentDocumentLink>();
                            for(ContentDocumentLink cdl : cdlList) {
                                ContentDocumentLink contentlink = new ContentDocumentLink();
                                contentlink.LinkedEntityId = IOG.Id;
                                contentlink.contentdocumentid = cdl.ContentDocumentId;
                                contentlink.ShareType = 'V';
                                intDocLinks.add(contentlink);
                            }
                            insert intDocLinks;
                            delete cdlList;
                        }
                    }
                    IEH = new InboundEmailHistory__c(IO_Generate__c=IOG.Id, Send_Date__c=system.today(), IPAddress__c=IPAdd, TO__c= clientEmail, CC__c = ccEmail, Subject__c = pSubject, Body__c = htmlBody );
                    Insert IEH;
                } else if(targetObj == 'Estimate'){
                    est = [SELECT Id, Campaign__r.Name, EmailSent__c, Client_Approval__c, PDF_Logo__c, Campaign__r.Client__r.AgencyLogo__c FROM Estimate__c WHERE Id = :recordId];
                    IEH = new InboundEmailHistory__c(Estimate__c=est.Id, Send_Date__c=system.today(), IPAddress__c=IPAdd, TO__c= clientEmail, CC__c = ccEmail, Subject__c = pSubject, Body__c = htmlBody);
                    Insert IEH;
                    logo = est.Campaign__r.Client__r.AgencyLogo__c == null ? '' : est.Campaign__r.Client__r.AgencyLogo__c;

                    // logo = est.PDF_Logo__c == null ? '' : est.PDF_Logo__c;
                } else if(targetObj == 'Billing') {
                    bill = [SELECT Id, Campaign__r.Name, PDF_Logo__c, Campaign__r.Client__r.AgencyLogo__c, EmailSent__c FROM Billing__c WHERE Id = :recordId];
                    if(bill.EmailSent__c){
                        bill.EmailSent__c = false;
                        update bill;
                    }
                    IEH = new InboundEmailHistory__c(Billing__c=bill.Id, Send_Date__c=system.today(), IPAddress__c=IPAdd, TO__c= clientEmail, CC__c = ccEmail, Subject__c = pSubject, Body__c = htmlBody, PDF_Type__c = pdfTypeRender);
                    Insert IEH;
                    logo = bill.Campaign__r.Client__r.AgencyLogo__c == null ? '' : bill.Campaign__r.Client__r.AgencyLogo__c;
                    // logo = bill.PDF_Logo__c == null ? '' : bill.PDF_Logo__c;
                }

                String[] toaddresses;
                if(clientEmail.contains(',')) {
                    toaddresses = clientEmail.split(',');
                } else {
                    toaddresses = new string[]{clientEmail};
                }
                system.debug('toaddresses : ' + toaddresses);
                if(targetObj != 'Estimate')  mail.setToAddresses(toaddresses);
                //mail.setSenderDisplayName('Test User');


                String [] ccaddresses = new String[]{};
                if(ccEmail.contains(',')) {
                    ccaddresses = ccEmail.split(',');
                } else {
                         system.debug('not empty 1 ' + ccEmail);
                    if(ccEmail != null && ccEmail != '') {
                           system.debug('not empty 1');
                        ccaddresses = new string[]{ccEmail};
                    }
                }
                system.debug('ccaddresses : ' + ccaddresses);
                if(!ccaddresses.isEmpty()) {
                    system.debug('not empty');
                    if(targetObj != 'Estimate') mail.setCCAddresses(ccaddresses);
                }

                if( !String.isBlank(pSubject) ) {
                    mail.setSubject(pSubject);
				} else {
                    mail.setSubject(template.Subject);
				}

                //mail.setSubject(template.Subject);
                //mail.setSubject(temp.Subject);

                //mail.setHtmlBody(temp.HtmlValue);
                //mail.setReplyTo('answngk1@naver.com');

                //mail.setTemplateId(template.Id);
                //mail.setTargetObjectId(con.Id);
                mail.setBccSender(false);
                mail.setSaveAsActivity(false);

                //String htmlBody = template.HtmlValue;
                //system.debug('htmlBody : ' + htmlBody);
                system.debug(recordId);
                system.debug(targetObj);
                system.debug(IEH.Id);
                if(targetObj != 'Estimate') {
                    htmlBody = htmlBody.replace('{url}', System.Label.CustomerLandingURL + 'recId=' + recordId + '&targetObj=' + targetObj + '&IEH=' + IEH.Id + '&logo=' + logo);
                }
                

                //htmlBody = htmlBody.replace('{approveUrl}', System.Label.CustomerLandingURL + 'recId=' + recordId + '&targetObj=' + targetObj + '&actionFor=approve' + '&IEH=' + IEH.Id);
                // htmlBody = htmlBody.replace('{rejectUrl}', 'https://groupmkoreainc--full.sandbox.my.salesforce-sites.com/ClientEstimateApproval?recId=' + recordId + '&targetObj=' + targetObj + '&actionFor=reject' + '&IEH=' + IEH.Id);
                // htmlBody = htmlBody.replace('{approveUrl}', 'https://groupmkoreainc--full.sandbox.my.salesforce-sites.com/ClientEstimateApproval?recId=' + recordId + '&targetObj=' + targetObj + '&actionFor=approve' + '&IEH=' + IEH.Id);
                // blob pdfCotent = getPDFContent(recordId);
                // htmlBody += pdfCotent;
                // PageReference pdfPage = new PageReference( '/apex/Billing_PDF');
                // pdfPage.getParameters().put('Id', recordId);
                // String pageAsString = pdfPage.getContent().tostring();
                // htmlBody += pageAsString;
                if(targetObj != 'Estimate') mail.setHtmlBody(htmlBody);

                List<Messaging.EmailFileAttachment> attachmentList = new  List<Messaging.EmailFileAttachment>();


                String contentTitle;
                String pageRef = '/apex/' + pageName;
                system.debug('pageRef : '+ pageRef);
                System.debug('pdfType :: ' + pdfType);
                String strYear = String.valueOf(date.today().year());
                String strMonth = String.valueOf(date.today().month()).leftPad(2, '0');
                String strDays = String.valueOf(date.today().day()).leftPad(2, '0');
                PageReference reportPage = new PageReference(pageRef);
                if(targetObj == 'Estimate') {
                    reportPage.getParameters().put('Id', recordId);
                    contentTitle = est.Campaign__r.Name + ' ' + strYear + '_' + strMonth + '_' + strDays + ' (Estimate)';
                } else if(targetObj == 'IO') {
                    reportPage.getParameters().put('Ids', IOIds);
                    contentTitle = updateIOList[0].Vendor__c + ' ' + strYear + '_' + strMonth + '_' + strDays + ' (Insertion Order)';
                } else if(targetObj == 'Billing') {
                    reportPage.getParameters().put('Id', recordId);
                    reportPage.getParameters().put('Type', pdfType);
                    contentTitle = bill.Campaign__r.Name + ' ' + strYear + '_' + strMonth + '_' + strDays + ' (Invoice)';
                }

                System.debug('reportPage ::: ' + reportPage);
                Blob reportPdf = !Test.isRunningTest() ? reportPage.getContentAsPDF() :Blob.valueOf('PDF BLOB FOR TEST');




                List<String> filterIds = new List<String>();
                filterIds.add(recordId);
                List<id> ContentDocumentids = new List<id>();
                for(contentDocumentLink CDLink : [SELECT LinkedEntityid, ContentDocumentid FROM contentDocumentLink WHERE LinkedEntityid IN :filterIds])
                {
                    ContentDocumentids.add(CDLink.ContentDocumentid);
                }

                /* GET Data for the image */
                List<ContentVersion> getCVList = [SELECT title,PathOnClient, FileType, versiondata, From_RecordId_fileupload__c, isAttachingEmail__c
                                            FROM contentversion
                                            WHERE ContentDocumentId IN :ContentDocumentids AND Person_in_charge__c = :UserInfo.getUserId()
                                          ];

                for(ContentVersion cv : getCVList) {
                    Messaging.EmailFileAttachment attachment = new Messaging.EmailFileAttachment();

                    Blob Data = cv.VersionData;
                    if(Data.size()>0)
                    {
                        attachment.setBody(Data);
                        if(cv.fileType.contains('PDF')) {
                            attachment.setFileName(cv.Title+'.pdf');
                            attachment.setContentType('application/pdf');
                        } else if(cv.fileType.contains('EXCEL')) {
                            attachment.setFileName(cv.Title+'.xlsx');
                            attachment.setContentType('application/vnd.ms-excel');
                        } else if(cv.fileType.contains('POWER_POINT')) {
                            attachment.setFileName(cv.Title+'.pptx');
                            attachment.setContentType('application/vnd.ms-powerpoint');
                        } else if (cv.fileType.contains('WORD')) {
                            attachment.setFileName(cv.Title+'.docx');
                            attachment.setContentType('application/msword');
                        } else if (cv.fileType.contains('CSV')) {
                            attachment.setFileName(cv.Title+'.csv');
                            attachment.setContentType('text/csv');
                        } else if (cv.fileType.contains('PNG')) {
                            attachment.setFileName(cv.Title+'.png');
                            attachment.setContentType('image/png');
                        } else if (cv.fileType.contains('ZIP')) {
                            attachment.setFileName(cv.Title+'.zip');
                            attachment.setContentType('application/zip');
                        } else if (cv.fileType.contains('UNKNOWN')) {
                            attachment.setFileName(cv.Title+'.unknown');
                            attachment.setContentType('application/octet-stream;type=unknown');
                        } else if (cv.fileType.contains('TEXT')) {
                            attachment.setFileName(cv.Title+'.txt');
                        }
                        else {
                            attachment.setFileName(cv.Title);
                        }

                        // else if (cv.fileType.contains('LINK')) {
                        //     attachment.setFileName(cv.Title+'.docx');
                        //     attachment.setContentType('application/msword');
                        // }
                        attachmentList.add(attachment);
                    }
                }


                mail.setFileAttachments(attachmentList);
                if(targetObj == 'Estimate') {
                    est.EmailSent__c = true;
                    est.EstimateCreatedDate__c = system.today();
                    update est;
                    Approval.LockResult[] lrList = Approval.lock(new List<Estimate__c>{est} , false);
                } else if(targetObj == 'IO') {
                    for(IO__c io : updateIOList) {
                        io.IO_Generate__c = recordId;
                        io.sendDate__c = system.today();
                        io.Status__c = 'Under Approval';
                    }
                    update updateIOList;
                    //Approval.LockResult[] lrList = Approval.lock(updateIOList, false);
                } else if(targetObj == 'Billing') {
                    bill.EmailSent__c = true;
                    bill.PreparedBy__c = UserInfo.getUserId();
                    bill.PreparedDate__c = system.today();
                    update bill;
                    Approval.LockResult[] lrList = Approval.lock(new List<Billing__c>{bill}, false);
                }
                List<OrgWideEmailAddress> owea = new List<OrgWideEmailAddress>();
                owea = [SELECT Id, Address, DisplayName FROM OrgWideEmailAddress WHERE DisplayName='GMKR'];
                if(owea != null && owea.size() > 0) {
                    mail.setOrgWideEmailAddressId(owea[0].Id);
                }
                if(targetObj != 'Estimate') {
                   messaging.sendEmail(new messaging.SingleEmailMessage[]{mail});
                } else {
                    set<String> totalEmailList = new set<String>();
                    totalEmailList.addAll(toaddresses);
                    totalEmailList.addAll(ccaddresses);
                    
                    for(String email :totalEmailList) {
                        messaging.SingleEmailMessage mailSet = new messaging.SingleEmailMessage();
                        String htmlBodySet = htmlBody;
                        mailSet = mail;
                        
                        htmlBodySet = htmlBodySet.replace('{url}', System.Label.CustomerLandingURL + 'recId=' + recordId + '&targetObj=' + targetObj + '&IEH=' + IEH.Id + '&logo=' + logo + '&Email=' +email);
                        mailSet.setHtmlBody(htmlBodySet);
                        System.debug(email + ' ::: email');
                        mailSet.setToAddresses(new List<String>{email});
                        messaging.sendEmail(new messaging.SingleEmailMessage[]{mail});    
                    }
                }
                

                List<ContentVersion> cvInsertList = new List<ContentVersion>();
                for(ContentVersion cv : getCVList) {
                    if(cv.fileType.contains('PDF')) {
                        if(cv.Title.contains('Quotation') || cv.Title.contains('Insertion') || cv.Title.contains('Invoice')) {
                            ContentVersion estContentVersion = new ContentVersion();
                            estContentVersion.Title = cv.Title + '(Copy)';
                            estContentVersion.PathOnClient = cv.Title + '(Copy).pdf';
                            estContentVersion.VersionData = getPDFContent(recordId, pdfType);
                            estContentVersion.isAttachingEmail__c = false;
                            estContentVersion.From_RecordId_fileupload__c = null;
                            estContentVersion.origin = 'H';
                            insert estContentVersion;
                            cvInsertList.add(estContentVersion);
                        } else {
                            cvInsertList.add(cv);
                        }
                    } else {
                        cvInsertList.add(cv);
                    }

                }
                //insert cvInsertList;
                Set<String> cvIds = new Set<String>();
                for(ContentVersion cvInsert : cvInsertList) {
                    cvIds.add(cvInsert.Id);
                }
                List<ContentVersion> getDocIdVersion = [SELECT Id, Title, ContentDocumentId
                                          FROM ContentVersion WHERE Id IN :cvIds];
                Set<String> cvDocIds = new Set<String>();
                List<ContentDocumentLink> dcLinkList = new List<ContentDocumentLink>();
                for(ContentVersion getDocVersion : getDocIdVersion) {

                    ContentDocumentLink contentlink = new ContentDocumentLink();
                    contentlink.LinkedEntityId = IEH.Id;
                    contentlink.contentdocumentid = getDocVersion.contentdocumentid;
                    contentlink.ShareType = 'V';
                    dcLinkList.add(contentlink);
                    //insert contentlink;
                    //cvDocIds.add(getDocVersion.ContentDocumentId);
                }
                insert dcLinkList;
                result = 'S';
            } catch(exception e) {
                system.debug(e.getLineNumber());
                system.debug(e.getMessage());
                if(e.getMessage().contains('INVALID_EMAIL_ADDRESS')) {
                    result = 'INVALID_EMAIL_ADDRESS';
                } else {
                    result = 'F';
                }
                Database.rollback(sp);

            }

        return result;
    }

    public static Blob getPDFContent (Id recordId, String pdfType) {
        PageReference pdfPage;
        String sObjName = recordId.getSObjectType().getDescribe().getName();
        if(sObjName == 'Estimate__c') {
            pdfPage = new PageReference( '/apex/QuotationPDF');
            pdfPage.getParameters().put('Id', recordId);            
        } else if(sObjName == 'IO_Generate__c') {
            List<IO__c> ioList = [SELECT Id, Vendor__c, Vendor__r.Name, IO_Generate__c FROM IO__c WHERE IO_Generate__c = :recordId];
            String recordIds = '';
            for(IO__c io : ioList) {
                recordIds += io.Id + ',';
            }
            recordIds = recordIds.removeEnd(',');
            pdfPage = new PageReference( '/apex/IOPDF');
            pdfPage.getParameters().put('Ids', recordIds);
        } else if(sObjName == 'Billing__c') {
            Billing__c bill = [SELECT Id, Campaign__c, Campaign__r.RecordType.Name FROM Billing__c WHERE Id = :recordId];
            if(bill.Campaign__r.RecordType.Name.contains('Fee')) {
                pdfPage = new PageReference( '/apex/FeeBilling_PDF');
            } else {
                pdfPage = new PageReference( '/apex/Billing_PDF');
            }
            
            pdfPage.getParameters().put('Id', recordId);
            pdfPage.getParameters().put('Type', pdfType);
        }

        Blob pdfContent;
        if(Test.isRunningTest()) {
            pdfContent = blob.valueOf('Unit.Test');
        } else {
            try {
                pdfContent = pdfPage.getContentAsPDF();
            } catch(exception e) {
                system.debug(e.getMessage());
            }

            system.debug('pdfContent : ' + pdfContent);
        }
        return pdfContent;
    }

    public static List<Object> returnRecordList (Type resListType, List<SObject> records) {

        List<Object> prefEnabled = (List<Object>)resListType.newInstance();
        system.debug(prefEnabled);
        return prefEnabled;
    }

    @Future(callout=true)
    @auraEnabled
    public static void saveEstimatePDF(String recordId, String pageName){
        Estimate__c est = [SELECT
                                  Id, Name, Client__c, Campaign__r.Name, PDF_Title__c
                                  FROM Estimate__c
                                  WHERE id=: recordId];
        String name = est.Name;

        //싸인 docLink
        List<ContentDocumentLink> customerSignList = new List<ContentDocumentLink>();
        List<ContentDocument> cdcustomerSignList = new List<ContentDocument>();
        List<ContentVersion> conVerList = new List<ContentVersion>();

        PageReference pdfPage; //= new PageReference('/apex/QuotationPDF');

        pdfPage = new PageReference( '/apex/' + pageName  );
        system.debug(' recordId : ' + recordId);
        pdfPage.getParameters().put('Id', recordId);

        Blob pdfContent;
        if(Test.isRunningTest()) {
            pdfContent = blob.valueOf('Unit.Test');
        } else {
            try {
                pdfContent = pdfPage.getContentAsPDF();
            } catch(exception e) {
                system.debug(e.getMessage());
            }

            system.debug('pdfContent : ' + pdfContent);
        }

        integer attachNum=0;
        //String contentTitle = 'Quotation';
        String contentTitle = est.PDF_Title__c;
        String strYear = String.valueOf(date.today().year());
        String strMonth = String.valueOf(date.today().month()).leftPad(2, '0');
        String strDays = String.valueOf(date.today().day()).leftPad(2, '0');
        contentTitle = est.Campaign__r.Name + ' ' + strYear + '_' + strMonth + '_' + strDays + ' (' + contentTitle + ')';
        List<ContentVersion> deleteCVList = new List<ContentVersion>();
        deleteCVList = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE isAttachingEmail__c = true AND From_RecordId_fileupload__c = :recordId AND Person_in_charge__c = :Userinfo.getUserId()];
        Set<String> docIds = new Set<String>();
        for(ContentVersion cv : deleteCVList) {
            docIds.add(cv.contentDocumentId);
        }
        if(!deleteCVList.isEmpty()) {
            List<ContentDocument> cdList = [
                select
                id
                from ContentDocument
                WHERE
                Id IN :docIds
            ];
            Database.delete(cdList, false);
        }
        ContentVersion estContentVersion = new ContentVersion();
        estContentVersion.Title = contentTitle;
        estContentVersion.PathOnClient = contentTitle + '.pdf';
        estContentVersion.VersionData = pdfContent;
        // List<NetworkMember> nmList = [SELECT Id, NetworkId, MemberId FROM NetworkMember where MemberId = :UserInfo.getUserId()];
        // estContentVersion.NetworkId = nmList[0].NetworkId;
        estContentVersion.isAttachingEmail__c = true;
        estContentVersion.From_RecordId_fileupload__c = recordId;
        estContentVersion.Person_in_charge__c = Userinfo.getUserId();
        estContentVersion.origin = 'H';
        insert estContentVersion;

        ContentVersion getDocIdVersion = [SELECT Id, Title, ContentDocumentId
                                          FROM ContentVersion WHERE Id = :estContentVersion.Id LIMIT 1];

        ContentDocumentLink contentlink = new ContentDocumentLink();
        contentlink.LinkedEntityId = recordId;
        contentlink.contentdocumentid = getDocIdVersion.contentdocumentid;
        contentlink.ShareType = 'V';

        insert contentlink;
    }



    @Future(callout=true)
    @auraEnabled
    public static void saveIOPDF(String recordId, String pageName){
        List<String> ids = new List<String>();
        if(recordId.contains(',')) {
            ids = recordId.split(',');
        } else {
            ids.add(recordId);
        }
        system.debug('ids : '  + ids);
        List<IO__c> ioList = [SELECT Id, Vendor__c, Vendor__r.Name, IO_Generate__c FROM IO__c WHERE Id IN :ids];
        system.debug('ioList.size() : ' + ioList.size());
        String vendorName = ioList[0].Vendor__r.Name;
        IO_Generate__c masterIOGenerate = [SELECT Id, Master_File_Attach__c FROM IO_Generate__c WHERE Master_File_Attach__c = TRUE LIMIT 1];



        //싸인 docLink
        List<ContentDocumentLink> customerSignList = new List<ContentDocumentLink>();
        List<ContentDocument> cdcustomerSignList = new List<ContentDocument>();
        List<ContentVersion> conVerList = new List<ContentVersion>();



        PageReference pdfPage; //= new PageReference('/apex/QuotationPDF');

        pdfPage = new PageReference( '/apex/' + pageName  );
        system.debug(' recordId : ' + recordId);
        pdfPage.getParameters().put('Ids', recordId);


        Blob pdfContent;
        if(Test.isRunningTest()) {
            pdfContent = blob.valueOf('Unit.Test');
        } else {
            try {
                pdfContent = pdfPage.getContentAsPDF();
            } catch(exception e) {
                system.debug(e.getMessage());
            }

            system.debug('pdfContent : ' + pdfContent);
        }

        integer attachNum=0;
        String contentTitle = 'Insertion Order';

        String strYear = String.valueOf(date.today().year());
        String strMonth = String.valueOf(date.today().month()).leftPad(2, '0');
        String strDays = String.valueOf(date.today().day()).leftPad(2, '0');
        contentTitle = vendorName + ' ' + strYear + '_' + strMonth + '_' + strDays + ' (' + contentTitle + ')';
        List<ContentVersion> deleteCVList = new List<ContentVersion>();
        deleteCVList = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Buyer__c = :UserInfo.getUserId() AND From_RecordId_fileupload__c = :masterIOGenerate.Id];
       	Set<String> docIds = new Set<String>();
        for(ContentVersion cv : deleteCVList) {
            docIds.add(cv.contentDocumentId);
        }
        if(!deleteCVList.isEmpty()) {
            List<ContentDocument> cdList = [
                select
                id
                from ContentDocument
                WHERE
                Id IN :docIds
            ];
            // 2023-11-20
            if (cdList.size() > 0){
                delete cdList;
            }
        }
        ContentVersion estContentVersion = new ContentVersion();
        estContentVersion.Title = contentTitle;
        estContentVersion.PathOnClient = contentTitle + '.pdf';
        estContentVersion.VersionData = pdfContent;
        // List<NetworkMember> nmList = [SELECT Id, NetworkId, MemberId FROM NetworkMember where MemberId = :UserInfo.getUserId()];
        // estContentVersion.NetworkId = nmList[0].NetworkId;
        estContentVersion.Buyer__c = UserInfo.getUserId();
        estContentVersion.Person_in_charge__c = UserInfo.getUserId();
        estContentVersion.From_RecordId_fileupload__c = masterIOGenerate.Id;
        estContentVersion.SelectedIOIds__c = recordId;
        estContentVersion.origin = 'H';
        insert estContentVersion;

        ContentVersion getDocIdVersion = [SELECT Id, Title, ContentDocumentId
                                          FROM ContentVersion WHERE Id = :estContentVersion.Id LIMIT 1];

        ContentDocumentLink contentlink = new ContentDocumentLink();
        contentlink.LinkedEntityId = masterIOGenerate.Id;
        contentlink.contentdocumentid = getDocIdVersion.contentdocumentid;
        contentlink.ShareType = 'V';

        insert contentlink;
    }



    @Future(callout=true)
    @auraEnabled
    public static void saveInvoicePDF(String recordId, String pageName, String pdfType){
        Billing__c bill = [SELECT
                                  Id, Name, BillingClient__c, Campaign__r.Name, Campaign__r.RecordType.Name
                                  FROM Billing__c
                                  WHERE id=: recordId];

        //싸인 docLink
        List<ContentDocumentLink> customerSignList = new List<ContentDocumentLink>();
        List<ContentDocument> cdcustomerSignList = new List<ContentDocument>();
        List<ContentVersion> conVerList = new List<ContentVersion>();

        PageReference pdfPage; //= new PageReference('/apex/QuotationPDF');

        if (bill.Campaign__r.RecordType.Name == 'Fee') {
            pageName = 'FeeBilling_PDF';
        } else {
            pageName = 'Billing_PDF';
        }

        pdfPage = new PageReference( '/apex/' + pageName  );
        system.debug(' recordId : ' + recordId);
        pdfPage.getParameters().put('Id', recordId);
        pdfPage.getParameters().put('Type', pdfType);
        System.debug('pdfType ::' + pdfType);

        Blob pdfContent;
        if(Test.isRunningTest()) {
            pdfContent = blob.valueOf('Unit.Test');
        } else {
            try {
                pdfContent = pdfPage.getContentAsPDF();
            } catch(exception e) {
                system.debug(e.getMessage());
            }

            system.debug('pdfContent : ' + pdfContent);
        }

        integer attachNum=0;
        String contentTitle = 'Invoice';

        String strYear = String.valueOf(date.today().year());
        String strMonth = String.valueOf(date.today().month()).leftPad(2, '0');
        String strDays = String.valueOf(date.today().day()).leftPad(2, '0');
        contentTitle = bill.Campaign__r.Name + ' ' + strYear + '_' + strMonth + '_' + strDays + ' (' + contentTitle + ')';
        List<ContentVersion> deleteCVList = new List<ContentVersion>();
        system.debug('recordId : ' + recordId);
        deleteCVList = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE isAttachingEmail__c = true AND From_RecordId_fileupload__c = :recordId AND Person_in_charge__c = :Userinfo.getUserId()];
        Set<String> docIds = new Set<String>();
        for(ContentVersion cv : deleteCVList) {
            docIds.add(cv.contentDocumentId);
        }
        if(!deleteCVList.isEmpty()) {
            List<ContentDocument> cdList = [
                select
                id
                from ContentDocument
                WHERE
                Id IN :docIds
            ];
            delete cdList;
        }
        ContentVersion billContentVersion = new ContentVersion();
        billContentVersion.Title = contentTitle;
        billContentVersion.PathOnClient = contentTitle + '.pdf';
        billContentVersion.VersionData = pdfContent;
        // List<NetworkMember> nmList = [SELECT Id, NetworkId, MemberId FROM NetworkMember where MemberId = :UserInfo.getUserId()];
        // billContentVersion.NetworkId = nmList[0].NetworkId;
        billContentVersion.isAttachingEmail__c = true;
        billContentVersion.From_RecordId_fileupload__c = recordId;
        billContentVersion.Person_in_charge__c = Userinfo.getUserId();
        billContentVersion.origin = 'H';
        insert billContentVersion;

        ContentVersion getDocIdVersion = [SELECT Id, Title, ContentDocumentId
                                          FROM ContentVersion WHERE Id = :billContentVersion.Id LIMIT 1];

        ContentDocumentLink contentlink = new ContentDocumentLink();
        contentlink.LinkedEntityId = recordId;
        contentlink.contentdocumentid = getDocIdVersion.contentdocumentid;
        contentlink.ShareType = 'I';
        contentlink.Visibility = 'AllUsers';

        insert contentlink;
    }



    @auraEnabled
    public static void savePreviewPDF(String recordId, String pageName, String targetObj, String pdfType){
        if(targetObj == 'Estimate') {
            saveEstimatePDF(recordId, pageName);
        } else if(targetObj == 'IO'){
            saveIOPDF(recordId, pageName);
        } else if(targetObj == 'Billing'){
            saveInvoicePDF(recordId, pageName, pdfType);
        }
    }

   /* @auraEnabled
    public static String getFileId(String recordId, String targetObj){
        if(String.isNotBlank(recordId)){
            if(targetObj == 'IO') {
                IO_Generate__c masterIOGenerate = [SELECT Id, Master_File_Attach__c FROM IO_Generate__c WHERE Master_File_Attach__c = TRUE LIMIT 1];
                recordId = masterIOGenerate.Id;
            }
            Long startingTime = System.now().getTime();
            Integer delayInMilliseconds = 3000;
            while (System.now().getTime() - startingTime < delayInMilliseconds){}

            List<ContentVersion> cvList = new List<ContentVersion>();
            do{
                List<ContentDocumentLink> cdlList = new List<ContentDocumentLink> ();
                startingTime = System.now().getTime();
                delayInMilliseconds = 2000;
                while (System.now().getTime() - startingTime < delayInMilliseconds){}
                cdlList = [
                    select ContentDocumentId from ContentDocumentLink
                    WHERE LinkedEntityId = :recordId
                ];

                Set<String> cdIdSet = new Set<String>();
                for(ContentDocumentLink cdl : cdlList){
                    cdIdSet.add(cdl.ContentDocumentId);
                }
                system.debug('cdIdSet : ' + cdIdSet.size());
                if(targetObj == 'Estimate' || targetObj == 'Billing') {
                    cvList = [
                        select
                            id, Title, ContentSize, ContentDocumentId, FileExtension, CreatedDate
                            from ContentVersion
                        WHERE
                            ContentDocumentId IN :cdIdSet AND isAttachingEmail__c = true AND From_RecordId_fileupload__c = :recordId AND Person_in_charge__c = :Userinfo.getUserId()
                    ];
                } else if(targetObj == 'IO') {
                    cvList = [
                        select
                            id, Title, ContentSize, ContentDocumentId, FileExtension, CreatedDate
                            from ContentVersion
                        WHERE
                            ContentDocumentId IN :cdIdSet AND Buyer__c = :UserInfo.getUserId()
                    ];
                }
                // } else if(targetObj == 'Billing') {
                //     cvList = [
                //         select
                //             id, Title, ContentSize, ContentDocumentId, FileExtension, CreatedDate
                //             from ContentVersion
                //         WHERE
                //             ContentDocumentId IN :cdIdSet AND isAttachingEmail__c = true
                //     ];

                // }

            } while(cvList.isEmpty());


            return cvList[0].ContentDocumentId;


        } else {
            return '';
        }
    }
	*/

    @AuraEnabled
    public static Map<String, Object> deleteContents(String recordId, String content) {
        Map<String, Object> result = new Map<String, Object>();

        if(String.isNotBlank(content)) {
            // content document 삭제여부 확인 필요.
            List<ContentDocument> contentList = [SELECT Id FROM ContentDocument WHERE Id = :content];
            if(contentList.size() > 0) {
                delete contentList;
                result.put('content', contentList[0]);
            }
            result.put('status', 'SUCCESS');
        } else {
            result.put('status', 'ERROR');
            result.put('status', 'content : ['+content+']');
        }
        return result;
    }

    @AuraEnabled
    public static void updateFileFields(List<String> docId, String selectedIds, String targetObj){
        Set<String> cdIdSet = new Set<String>();
        for(String key : docId){
            cdIdSet.add(key);
        }
        List<ContentVersion> updateCV = [SELECT id, Title, ContentSize, ContentDocumentId, FileExtension, CreatedDate, From_RecordId_fileupload__c, isAttachingEmail__c, Person_in_charge__c
                                        FROM ContentVersion
                                        WHERE ContentDocumentId IN :cdIdSet];
        System.debug('updateCV:::' + updateCV.size());
        if(updateCV.size() == 1) {
            //updateCV[0].SelectedIOIds__c = selectedIds;
            updateCV[0].Buyer__c = UserInfo.getUserId();
            updateCV[0].Person_in_charge__c = UserInfo.getUserId();
            updateCV[0].isAttachingEmail__c = true;
            if (targetObj == 'IO'){
                // TODO : IO 일 때
                IO_Generate__c masterIOGenerate = [SELECT id FROM IO_Generate__c WHERE Master_File_Attach__c = true LIMIT 1];
                updateCV[0].From_RecordId_fileupload__c = masterIOGenerate.id;
            } else {
                updateCV[0].From_RecordId_fileupload__c = selectedIds;
            }
            update updateCV[0];
        }
        // 박건상 추가부분 / 기존코드 유지하면서 추가 코드 작성 - Client Approval 상태에서 Send Email할때 파일 추가 첨부하게 되어 0번인덱스 말고도 파일이 있을때 사용해야할거같아서
        else if(updateCV.size() > 1){
            List<ContentVersion> updateCVList = new List<ContentVersion>();
            for(ContentVersion cv : updateCV){
                cv.Buyer__c = UserInfo.getUserId();
                cv.Person_in_charge__c = UserInfo.getUserId();
                cv.isAttachingEmail__c = true;
                if (targetObj == 'IO'){
                    // TODO : IO 일 때
                    IO_Generate__c masterIOGenerate = [SELECT id FROM IO_Generate__c WHERE Master_File_Attach__c = true LIMIT 1];
                    cv.From_RecordId_fileupload__c = masterIOGenerate.id;
                } else {
                    cv.From_RecordId_fileupload__c = selectedIds;
                }
                updateCVList.add(cv);
            }
            update updateCVList;
        }

        // 2023-11-20
        // List<ContentVersion> updateList = new List<ContentVersion>();
        // List<ContentDocumentLink> insertList = new List<ContentDocumentLink>();
        // for(ContentVersion cv : updateCV){
        //     system.debug('>>> ' + cv.Id + ' / ' + String.isBlank(cv.From_RecordId_fileupload__c) + ' / ' + !cv.isAttachingEmail__c);
        //     if ( (targetObj == 'Estimate' || targetObj == 'IO')
        //             && String.isBlank(cv.From_RecordId_fileupload__c) && !cv.isAttachingEmail__c){
                // if (targetObj == 'Estimate' ){
                //     cv.From_RecordId_fileupload__c = selectedIds;
                // }
                // else if (targetObj == 'IO'){
                //     // TODO : IO 일 때
                //     IO_Generate__c masterIOGenerate = [SELECT id FROM IO_Generate__c WHERE Master_File_Attach__c = true];
                //     cv.From_RecordId_fileupload__c = masterIOGenerate.id;
                // }

        //         cv.isAttachingEmail__c = true;
        //         updateList.add(cv);

        //         ContentDocumentLink contentlink = new ContentDocumentLink();
        //         contentlink.LinkedEntityId = selectedIds;
        //         contentlink.contentdocumentid = cv.ContentDocumentId;
        //         // contentlink.ShareType = 'V';
        //         insertList.add(contentlink);
        //     }
        // }
        // if (updateList.size() > 0){
        //     update updateList;
        // }
        // if (insertList.size() > 0){
        //     insert insertList;
        // }
    }
    @AuraEnabled
    public static Map<String, Object> getFileList(String recordId, String targetObj, Boolean isInit){
        Map<String, Object> result = new Map<String, Object>();


        system.debug(recordId);
        try {

            if(String.isNotBlank(recordId)){
                String IO_Id = recordId;
                if(targetObj == 'IO') {
                    IO_Generate__c masterIOGenerate = [SELECT Id, Master_File_Attach__c FROM IO_Generate__c WHERE Master_File_Attach__c = TRUE LIMIT 1];
                    recordId = masterIOGenerate.Id;
                    result.put('IOGId', recordId);
                }

                Long startingTime = System.now().getTime();
                Integer delayInMilliseconds = 3000;
                while (System.now().getTime() - startingTime < delayInMilliseconds){}
                List<Id> linkedRecIds = new List<Id>();
                linkedRecIds.add(recordId);
                List<ContentDocumentLink> cdlList = new List<ContentDocumentLink> ();
                if(isInit) {
                    do{
                        startingTime = System.now().getTime();
                        delayInMilliseconds = 2000;
                        while (System.now().getTime() - startingTime < delayInMilliseconds){}
                        cdlList = [
                            select ContentDocumentId from ContentDocumentLink
                            WHERE LinkedEntityId IN :linkedRecIds
                        ];
                    } while(cdlList.isEmpty());
                } else {
                    cdlList = [
                            select ContentDocumentId from ContentDocumentLink
                            WHERE LinkedEntityId IN :linkedRecIds];
                }

                system.debug('cdlList : ' + cdlList.size());
                Set<String> cdIdSet = new Set<String>();

                for(ContentDocumentLink cdl : cdlList){
                    cdIdSet.add(cdl.ContentDocumentId);
                }
                List<String> cdIdList = new List<String>(cdIdSet);
                system.debug('cdIdList : ' + cdIdList.size());

                List<ContentVersion> cvList = new List<ContentVersion>();
                if(targetObj == 'Estimate' || targetObj == 'Billing') {
                    String userId = Userinfo.getUserId();
                    String strSql = 'SELECT ';
                    strSql += ' Id, Title, ContentSize, ContentDocumentId, FileExtension, CreatedDate ';
                    strSql += ' FROM ContentVersion ';
                    strSql += ' WHERE ContentDocumentId IN :cdIdList AND From_RecordId_fileupload__c = :recordId AND Person_in_charge__c = :userId';
                    // if(isInit) {
                    //     strSql += ' AND isAttachingEmail__c = true';
                    // }
                    cvList = Database.query(strSql);
                } else if(targetObj == 'IO') {
                    cvList = [
                        select
                            id, Title, ContentSize, ContentDocumentId, FileExtension, CreatedDate
                            from ContentVersion
                        WHERE
                            ContentDocumentId IN :cdIdList AND Buyer__c = :UserInfo.getUserId() AND From_RecordId_fileupload__c = :recordId
                    ];
                }


                system.debug('cvList : ' + cvList.size());
                if(! cvList.isEmpty()){
                    List<fileWrapper> fileList = new List<fileWrapper>();
                    List<ContentVersion> contvList = new List<ContentVersion>();
                    //ContentVersion recentCV;
                    Datetime LastCreatedDate;

                    for(ContentVersion cv : cvList){
                        if(targetObj == 'Estimate' || targetObj == 'Billing') {
                            contvList.add(cv);
                        } else if(targetObj == 'IO') {
                            //if(cv.Title.contains('Insertion') ) { //&& !cv.Title.contains('Confirm')
                                contvList.add(cv);
                            //}
                        }
                    }
                    if(contvList != null) {
                        for(ContentVersion recentCV : contvList) {
                            fileWrapper file = new fileWrapper(recentCV.Id, recentCV.Title+'.'+recentCV.FileExtension, null, recentCV.FileExtension, recentCV.ContentSize, recentCV.ContentDocumentId );
                            file.deleteFlag = false;
                            fileList.add( file );
                        }

                    }


                    result.put('fileList', fileList);
                }
                result.put('toEmail', '');
                result.put('toName', '');
                system.debug('targetObj : '+ targetObj);

                if(targetObj == 'IO') {
                    System.debug('recordId : ' + IO_Id);
                    List<String> ioIds = new List<String>();
                    if(IO_Id.contains(',')) {
                        ioIds = IO_Id.split(',');
                    } else {
                        ioIds.add(IO_Id);
                    }
                    List<IO__c> ioList = [SELECT Id, Vendor__c, MediaPlanDetail__r.MediaPlan__r.MediaVendorMapping__c, IO_Generate__c FROM IO__c WHERE Id IN :ioIds ];
                    List<Contact> vendorConList = [SELECT Id, Name, Email FROM Contact WHERE Vendor__c = :ioList[0].Vendor__c AND Assign_Role__c = 'IO'];

                    // 2025.09.10 일부 로직 제거 후 통합
                    // 수정 후
                    if(vendorConList != null && vendorConList.size() > 0) {
                        String mailList = '';
                        String nameList = '';
                        for(Contact con : vendorConList) {
                            mailList += con.Email + ',';
                            nameList += con.Name + ',';
                        }
                        mailList = mailList.removeEnd(',');
                        nameList = nameList.removeEnd(',');
                        //String toEmail = vendorConList[0].Email == null ? '' : vendorConList[0].Email;
                        result.put('toEmail', mailList);
                        result.put('toName', nameList);
                    }
                    // 수정 전
                    // if(ioList.size() > 1) {
                    //     if(vendorConList != null && vendorConList.size() > 0) {
                    //         String mailList = '';
                    //         String nameList = '';
                    //         for(Contact con : vendorConList) {
                    //             mailList += con.Email + ',';
                    //             nameList += con.Name + ',';
                    //         }
                    //         mailList = mailList.removeEnd(',');
                    //         nameList = nameList.removeEnd(',');
                    //         //String toEmail = vendorConList[0].Email == null ? '' : vendorConList[0].Email;
                    //         result.put('toEmail', mailList);
                    //         result.put('toName', nameList);
                    //     }
                    // } else {
                    //     List<Contact> mediaConList = [SELECT Id, Name, Email FROM Contact WHERE MediaVendorMapping__c = :ioList[0].MediaPlanDetail__r.MediaPlan__r.MediaVendorMapping__c AND Assign_Role__c = 'IO'];
                    //     if(mediaConList != null && mediaConList.size() > 0) {
                    //         String mailList = '';
                    //         String nameList = '';
                    //         for(Contact con : mediaConList) {
                    //             mailList += con.Email + ',';
                    //             nameList += con.Name + ',';
                    //         }
                    //         mailList = mailList.removeEnd(',');
                    //         nameList = nameList.removeEnd(',');
                    //         //String toEmail = mailList;
                    //         result.put('toEmail', mailList);
                    //         result.put('toName', nameList);
                    //     } else {
                    //         if(vendorConList != null && vendorConList.size() > 0) {
                    //             String mailList = '';
                    //             String nameList = '';
                    //             for(Contact con : vendorConList) {
                    //                 mailList += con.Email + ',';
                    //                 nameList += con.Name + ',';
                    //             }
                    //             mailList = mailList.removeEnd(',');
                    //             nameList = nameList.removeEnd(',');
                    //             //String toEmail = mailList;
                    //             result.put('toEmail', mailList);
                    //             result.put('toName', nameList);

                    //             // String toEmail = vendorConList[0].Email == null ? '' : vendorConList[0].Email;
                    //             // result.put('toEmail', toEmail);
                    //         }
                    //     }
                    // }

                } else if(targetObj == 'Estimate') {
                    Estimate__c est = [SELECT Id, Campaign__r.Client__c, Campaign__r.Product__c FROM Estimate__c WHERE Id = :recordId];
                    List<Contact> clientConList = [SELECT Id, Name, Email FROM Contact WHERE Client__c = :est.Campaign__r.Client__c];
                    List<Contact> productConList = [SELECT Id, Name, Email FROM Contact WHERE Product__c = :est.Campaign__r.Product__c];
                    system.debug('clientConList : '+ clientConList.size());
                    system.debug('productConList : '+ productConList.size());
                    if(productConList != null && productConList.size() > 0) {
                        String toEmail = '';
                        // conList[0].Email == null ? '' : conList[0].Email;
                        for(Contact con : productConList){
                            toEmail += con.Email + ', ';
                        }
                        toEmail = toEmail.removeEnd(', ');
                        result.put('toEmail', toEmail);
                    }else{
                        String toEmail = '';
                        // conList[0].Email == null ? '' : conList[0].Email;
                        for(Contact con : clientConList){
                            toEmail += con.Email + ', ';
                        }
                        toEmail = toEmail.removeEnd(', ');
                        result.put('toEmail', toEmail);
                    }
                } else if(targetObj == 'Billing') {
                    Billing__c bill = [SELECT Id, BillingClient__c, Product__c FROM Billing__c WHERE Id = :recordId];
                    // List<Contact> conList = [SELECT Id, Name, Email FROM Contact WHERE Client__c = :bill.BillingClient__c];
                    List<Contact> clientConList = [SELECT Id, Name, Email FROM Contact WHERE Client__c = :bill.BillingClient__c];
                    List<Contact> productConList = [SELECT Id, Name, Email FROM Contact WHERE Product__c = :bill.Product__c];
                    system.debug('clientConList : '+ clientConList.size());
                    system.debug('productConList : '+ productConList.size());
                    if(productConList != null && productConList.size() > 0) {
                        String toEmail = '';
                        // conList[0].Email == null ? '' : conList[0].Email;
                        for(Contact con : productConList){
                            toEmail += con.Email + ', ';
                        }
                        toEmail = toEmail.removeEnd(', ');
                        result.put('toEmail', toEmail);
                    }else{
                        String toEmail = '';
                        // conList[0].Email == null ? '' : conList[0].Email;
                        for(Contact con : clientConList){
                            toEmail += con.Email + ', ';
                        }
                        toEmail = toEmail.removeEnd(', ');
                        result.put('toEmail', toEmail);
                    }                    
                }
            }

        } catch (Exception e) {
            system.debug(e.getLineNumber());

            throw new AuraHandledException(e.getMessage());
        }

        return result;
    }

    @AuraEnabled
    public static String chkRecordTypeBilling(Id recordId) {
        String result = '';

        String sqlStr = 'SELECT ID, Campaign__c, Campaign__r.RecordType.Name FROM Billing__c WHERE Id = :recordId';
        List<Billing__c> bill = new List<Billing__c>();
        bill = Database.query(sqlStr);

        //IEHList = [SELECT Id, Estimate__c, Send_Date__c, HasReceived__c FROM InboundEmailHistory__c WHERE Estimate__c = :estimateId];

        if(bill != null) {
           result = bill[0].Campaign__r.RecordType.Name;
        }
        return result;
    }

    @AuraEnabled
    public static String chkSendEmail(Id recordId) {
        String result = 'SUCCESS';
        String objName = recordId.getSObjectType().getDescribe().getName();
        String queryCondition = '';
        if(objName == 'Estimate__c') {
            queryCondition = ' AND Estimate__c = \'' + recordId + '\'';
        } else {
            queryCondition = ' AND Billing__c = \'' + recordId + '\'';
        }
        String sqlStr = 'SELECT Id, Billing__c, Estimate__c, IO_Generate__c, HasReceived__c FROM InboundEmailHistory__c WHERE Cancel__c = false';
        sqlStr += queryCondition;
        List<InboundEmailHistory__c> IEHList = new List<InboundEmailHistory__c>();
        IEHList = Database.query(sqlStr);

        //IEHList = [SELECT Id, Estimate__c, Send_Date__c, HasReceived__c FROM InboundEmailHistory__c WHERE Estimate__c = :estimateId];

        if(IEHList != null) {
            for(InboundEmailHistory__c IEH : IEHList) {
                system.debug(IEH.HasReceived__c);
                if(!IEH.HasReceived__c) {
                    result = 'FAIL';
                }
            }
        }
        return result;
    }

    @AuraEnabled
    public static String updateIOEmailHistory(String recordId) {
        String result = 'SUCCESS';
        List<String> ids = new List<String>();
        if(recordId.contains(',')) {
            ids = recordId.split(',');
        } else {
            ids.add(recordId);
        }
        List<IO__c> IOList = [SELECT Id, IO_Generate__c FROM IO__c WHERE Id IN :ids];
        Set<String> IOGIds = new Set<String>();
        for(IO__c io : IOList) {
            if(io.IO_Generate__c != null) {
                IOGIds.add(io.IO_Generate__c);
                io.IO_Generate__c = null;
            }
        }
        List<InboundEmailHistory__c> IEHList = new List<InboundEmailHistory__c>();
        List<IO_Generate__c> IOGList = new List<IO_Generate__c>();
        if(IOGIds != null) {
            IEHList = [SELECT Id, IO_Generate__c, HasReceived__c FROM InboundEmailHistory__c WHERE Cancel__c = false AND IO_Generate__c IN :IOGIds];
            for(InboundEmailHistory__c IEH : IEHList) {
                System.debug('cancle flag1');
                IEH.Cancel__c = true;
            }
            IOGList = [SELECT  Id, Cancel__c FROM IO_Generate__c WHERE Id IN :IOGIds];
            for(IO_Generate__c IOG : IOGList) {
                System.debug('cancle flag2');
                IOG.Cancel__c = true;
            }
        }

        try {
            if(IEHList.size() > 0) update IEHList;
            if(IOList.size() > 0) update IOList;
            if(IOGList.size() > 0) update IOGList;
        } catch(exception e){
            result = 'Error';
        }
        return result;
    }

    @AuraEnabled
    public static String updateEmailHistory(Id recordId) {
        String result = 'SUCCESS';
        String objName = recordId.getSObjectType().getDescribe().getName();
        String queryCondition = '';
        if(objName == 'Estimate__c') {
            queryCondition = ' AND Estimate__c = \'' + recordId + '\'';
        } else {
            queryCondition = ' AND Billing__c = \'' + recordId + '\'';
        }
        String sqlStr = 'SELECT Id, Billing__c, Estimate__c, IO_Generate__c, Cancel__c FROM InboundEmailHistory__c WHERE Cancel__c = false';
        sqlStr += queryCondition;
        List<InboundEmailHistory__c> IEHList = new List<InboundEmailHistory__c>();
        system.debug(sqlStr);
        IEHList = Database.query(sqlStr);

        //IEHList = [SELECT Id, Estimate__c, Send_Date__c, HasReceived__c FROM InboundEmailHistory__c WHERE Estimate__c = :estimateId];

        if(IEHList != null) {
            for(InboundEmailHistory__c IEH : IEHList) {
                System.debug('cancle flag3');
                IEH.Cancel__c = true;
            }
        }
        try {
            update IEHList;
        } catch(exception e){
            result = 'Error';
        }

        return result;
    }

    @AuraEnabled
    public static String unlockRecords(String recordId, String targetObj){
        String result = 'FAIL';
        system.debug(recordId);
        system.debug(targetObj);
        try {
            if(String.isNotEmpty(recordId) && targetObj == 'IO'){
                String ioId = '';
                if(recordId.contains(',')) {
                    String[] ioIds = recordId.split(',');
                    ioId = ioIds[0];
                } else {
                    ioId = recordId;
                }
                IO__c io = [SELECT Id, IO_Generate__c FROM IO__c WHERE Id =: ioId];
                List<IO__c> ioList = [SELECT Id FROM IO__c WHERE IO_Generate__c = :io.IO_Generate__c];
                //IO__c io = new IO__c(Id = recordId);
                UpdateStatusWithoutSharingClass.unlockRecords(ioList, 'IO__c');
                result = 'SUCCESS';
            } else  if(String.isNotEmpty(recordId) && targetObj == 'Estimate'){
                 Estimate__c est = new Estimate__c(Id = recordId);
                UpdateStatusWithoutSharingClass.unlockRecords(new List<Estimate__c>{est}, 'Estimate__c');
                result = 'SUCCESS';
            }  else if(String.isNotEmpty(recordId) && targetObj == 'Billing'){
                Billing__c bill = new Billing__c(Id = recordId);
                UpdateStatusWithoutSharingClass.unlockRecords(new List<Billing__c>{bill}, 'Billing__c');
                result = 'SUCCESS';
            }
        } catch(exception e) {
            result = e.getMessage();
        }


        return result;
    }

    @AuraEnabled(cacheable=false)
    public static Map<String, Object> checkSisFileConditionsByEstimateId(Id estimateId, String approvalType) {
        Map<String, Object> result = CampaignEditController.checkSisFileConditionsByEstimateId(estimateId, approvalType);
        return result;
    }

    @AuraEnabled
    public static string checkType(String recordId){
        try {
            Billing__c bill = [SELECT Id, Campaign__r.RecordType.name FROM Billing__c WHERE Id =:recordId];
            return bill.Campaign__r.RecordType.name;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    public static String getUserIPAddress() {
        return !Test.isRunningTest() ? Auth.SessionManagement.getCurrentSession().get('SourceIp') : '';
        // Fail:System.UnexpectedException: Current session unavailable (System Code)
        // Map<String, String> session = Auth.SessionManagement.getCurrentSession();
        // return session.get('SourceIp');
    }

    public class fileWrapper{
        @AuraEnabled public String  fileId;
        @AuraEnabled public String  fileName;
        @AuraEnabled public String  base64Data;
        @AuraEnabled public String  contentType;
        @AuraEnabled public Integer size;
        @AuraEnabled public boolean deleteFlag;
        @AuraEnabled public String contentDocumentId;

        public fileWrapper(String fileId, String fileName, String base64Data, String contentType, Integer size, String contentDocumentId){
            this.fileId         =   fileId;
            this.fileName       =   fileName;
            this.base64Data     =   base64Data;
            this.contentType    =   contentType;
            this.size           =   size;
            this.contentDocumentId = contentDocumentId;

        }
    }

    public class selectOption {
        @AuraEnabled public String label {get;set;}
        @AuraEnabled public String value {get;set;}
    }

    public class initData {
        @AuraEnabled public List<selectOption> languageOption {get;set;}
        @AuraEnabled public String defaultLanguage {get;set;}
        @AuraEnabled public EmailTemplate temp {get;set;}
    }

    public class emailInfo {
        @AuraEnabled public String Id {get;set;}
        // @AuraEnabled public String userId {get;set;}
        @AuraEnabled public String userName {get;set;}
        @AuraEnabled public String userEmail {get;set;}
    }

}