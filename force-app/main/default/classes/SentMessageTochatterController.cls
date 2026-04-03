public class SentMessageTochatterController {

    @AuraEnabled
    public static String getCampaignURL(String campaignId, String campaignRType, String estimateId) {
        String strURL = URL.getSalesforceBaseUrl().toExternalForm() + '/one/one.app#/n/Campaign?c__CampaignId=' + campaignId + '\n';
        if (String.isNotBlank(estimateId)) {
            if (campaignRType == CommonConstants.CAMPAIGN_RECORD_TYPE_FEE){
                strURL = URL.getSalesforceBaseUrl().toExternalForm() + '/one/one.app#/n/Campaign?c__CampaignId=' + campaignId + '&c__CampaignType=Fee' + '&c__EstimateId=' + estimateId + '\n';
            }else{
                strURL = URL.getSalesforceBaseUrl().toExternalForm() + '/one/one.app#/n/Campaign?c__CampaignId=' + campaignId + '&c__EstimateId=' + estimateId + '\n';
            }
        }
        
        return strURL;
    }

    @AuraEnabled
    public static void sentMessagetToChatter(String textBody, String toUserId) {

        ConnectApi.FeedItemInput feedItemInput = new ConnectApi.FeedItemInput();
        ConnectApi.MentionSegmentInput mentionSegmentInput = new ConnectApi.MentionSegmentInput();
        ConnectApi.MessageBodyInput messageBodyInput = new ConnectApi.MessageBodyInput();
        ConnectApi.TextSegmentInput textSegmentInput = new ConnectApi.TextSegmentInput();
        
        messageBodyInput.messageSegments = new List<ConnectApi.MessageSegmentInput>();
        //
        mentionSegmentInput.id = toUserId;
        messageBodyInput.messageSegments.add(mentionSegmentInput);

        //
        textSegmentInput.text = '\n' + textBody;
        messageBodyInput.messageSegments.add(textSegmentInput);
        feedItemInput.body = messageBodyInput;
        //
        feedItemInput.subjectId = UserInfo.getUserId();
        if(!Test.isRunningTest()) {
            ConnectApi.FeedElement feedElement =  
                ConnectApi.ChatterFeeds.postFeedElement(Network.getNetworkId(), feedItemInput);            
        }
        
    }
}