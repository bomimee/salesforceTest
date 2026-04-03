@isTest
public with sharing class CommonConstants_TEST {
    @TestSetup
    static void makeData(){
        //UTIL_TestDataFactory.setData();
    }
    @IsTest
    static void unitTest(){
        
        Test.startTest();
        
   
        CommonConstants.CAMPAIGN_RECORD_TYPE_FEE = 'Fee';

        // Campaign
        CommonConstants.CAMPAIGN_STATUS_PLANNING = 'Planning';
        CommonConstants.CAMPAIGN_STATUS_ORDER = 'Order';
        CommonConstants.CAMPAIGN_STATUS_EXECUTING = 'Executing';
        CommonConstants.CAMPAIGN_STATUS_BILLING = 'Billing';

        // Media
        CommonConstants.MEDIA_STATUS_UNAPPROVED = 'Unapproved';
        CommonConstants.MEDIA_STATUS_APPROVED = 'Approved';

        // Vendor
        CommonConstants.VENDOR_STATUS_DRAFT = 'Draft';
        CommonConstants.VENDOR_STATUS_APPROVED_BY_MANAGER = 'Manager Approval';
        CommonConstants.VENDOR_STATUS_APPROVED_BY_FINANCE = 'Finance Approval';

        // Media Plan
        CommonConstants.MEDIA_PLAN_STATUS_DRAFT = 'Draft';
        CommonConstants.MEDIA_PLAN_STATUS_ESTIMATE = 'Estimate';
        CommonConstants.MEDIA_PLAN_STATUS_IN_PROGRESS = 'In Progress';
        CommonConstants.MEDIA_PLAN_STATUS_CANCEL = 'Canceled';
        CommonConstants.MEDIA_PLAN_STATUS_COMPLETED = 'Completed';
        CommonConstants.MEDIA_PLAN_STATUS_REVISING = 'Revising';

        // Media Plan Detail
        CommonConstants.MEDIA_PLAN_DETAIL_STATUS_ORDERED_TO_BUYER = 'Ordered to Buyer';
        CommonConstants.MEDIA_PLAN_DETAIL_STATUS_IO_CREATED = 'IO Created';
        CommonConstants.MEDIA_PLAN_DETAIL_STATUS_VENDOR_CONFIRMED = 'Vendor Confirmed';
        CommonConstants.MEDIA_PLAN_DETAIL_STATUS_EXECUTING = 'Executing';
        CommonConstants.MEDIA_PLAN_DETAIL_STATUS_EXECUTING_COMPLETED = 'Execution Completed';
        CommonConstants.MEDIA_PLAN_DETAIL_STATUS_BILLING = 'Billing (In Progress)';
        CommonConstants.MEDIA_PLAN_DETAIL_STATUS_BILLING_COMPLETED = 'Billing Completed';
        CommonConstants.MEDIA_PLAN_DETAIL_STATUS_REVISING = 'Revising';
        CommonConstants.MEDIA_PLAN_DETAIL_STATUS_CANCEL = 'Canceled';

        // Client
        CommonConstants.CLIENT_STATUS_DRAFT = 'Draft';
        CommonConstants.CLIENT_STATUS_APPROVED_BY_MANAGER = 'Manager Approval';
        CommonConstants.CLIENT_STATUS_APPROVED_BY_FINANCE = 'Finance Approval';

        // Order
        CommonConstants.ORDER_STATUS_ORDERED_TO_BUYER = 'Ordered to Buyer';
        CommonConstants.ORDER_STATUS_IO_CREATED = 'IO Created';
        CommonConstants.ORDER_STATUS_REQUEST_TO_REVISE = 'Request To Revise';

        // IO
        CommonConstants.IO_STATUS_DRAFT = 'Draft';
        CommonConstants.IO_STATUS_REQUEST_TO_REVISE = 'Request To Revise';
        CommonConstants.IO_STATUS_UNDER_APPROVAL = 'Under Approval';
        CommonConstants.IO_STATUS_VENDOR_CONFIRMED = 'Vendor Confirmed';

        //Estimate
        CommonConstants.ESTIMATE_STATUS_CREATING_PLAN = 'Draft';
        CommonConstants.ESTIMATE_STATUS_REVIEWING_PLAN = 'Manager Approval';
        CommonConstants.ESTIMATE_STATUS_CREATING_ESTIMATE = 'Client Approval';
        CommonConstants.ESTIMATE_STATUS_ORDER = 'Order';
        CommonConstants.ESTIMATE_STATUS_REQUEST_TO_REVISE = 'Request To Revise';

        // Billing
        CommonConstants.BILLING_STATUS_ACTUALIZED = 'Actualized';
        CommonConstants.BILLING_STATUS_CREATE_PLAN_REVIEW = 'Manager Approval';
        CommonConstants.BILLING_STATUS_SEND_ACTUAL = 'Client Approval';
        CommonConstants.BILLING_STATUS_REVIEWING_BILL = 'Finance Approval';
        CommonConstants.BILLING_STATUS_BILLING_ACCEPTED = 'Billing Accepted';

        // Billing Detail
        CommonConstants.BILLING_DETAIL_STATUS_ACTUALIZED = 'Actualized';
        CommonConstants.BILLING_DETAIL_STATUS_CREATE_PLAN_REVIEW = 'Manager Approval';
        CommonConstants.BILLING_DETAIL_STATUS_SEND_ACTUAL = 'Client Approval';
        CommonConstants.BILLING_DETAIL_STATUS_REVIEWING_BILL = 'Finance Approval';
        CommonConstants.BILLING_DETAIL_STATUS_BILLING_ACCEPTED = 'Billing Accepted';

        // Billing Type
        CommonConstants.BILLING_TYPE_ACCRUAL = 'Accrual';
        CommonConstants.BILLING_TYPE_BILLING = 'Billing';
        CommonConstants.BILLING_TYPE_PREBILL = 'Prebill';
        
        // Approve
        CommonConstants.APPROVED = 'Approved';
        CommonConstants.REJECTED = 'Rejected';
        
        // From Approval
        CommonConstants.FROM_CLIENT = 'From Client';
        CommonConstants.FROM_VENDOR = 'From Vendor';
        CommonConstants.FROM_INTERNAL_USER = 'From Internal User';

        // Success
        CommonConstants.SUCCESS = 'SUCCESS';
        CommonConstants.FAIL = 'FAIL';

        // IO Type
        CommonConstants.IO_TYPE_CABLE_TV = 'Cable TV';
        CommonConstants.IO_TYPE_CABLE_TV_XAXIS = 'Cable TV-Xaxis';
        CommonConstants.IO_TYPE_MAGAZINE = 'Magazine';
        CommonConstants.IO_TYPE_NEWSPAPER = 'Newspaper';
        CommonConstants.IO_TYPE_OUTDOOR = 'Outdoor';
        CommonConstants.IO_TYPE_SEO = 'SEO';
        CommonConstants.IO_TYPE_STANDARD = 'Standard';

        // [Search] - Search Condition
        CommonConstants.SEARCH_RANGE_ALL = 'All';
        CommonConstants.SEARCH_RANGE_HAS_IO = 'Has IO';
        CommonConstants.SEARCH_RANGE_DRAFT = 'Draft';

        // AC Type
        CommonConstants.AC_TYPE_NET = 'On Net';
        CommonConstants.AC_TYPE_GROSS = 'On Gross';

        // Type
        CommonConstants.TYPE_NET = 'On Net';
        CommonConstants.TYPE_GROSS = 'On Gross';
       
        
        Test.stopTest();
        
    }
}