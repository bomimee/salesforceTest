public class CommonConstants {
    // Campaign Record Type
    public static String CAMPAIGN_RECORD_TYPE_CAMPAIGN = 'Campaign';
    public static String CAMPAIGN_RECORD_TYPE_FEE = 'Fee';

    // Campaign
    public static String CAMPAIGN_STATUS_PLANNING = 'Planning';
    public static String CAMPAIGN_STATUS_ORDER = 'Order';
    public static String CAMPAIGN_STATUS_EXECUTING = 'Executing';
    public static String CAMPAIGN_STATUS_BILLING = 'Billing';

    // Media
    public static String MEDIA_STATUS_UNAPPROVED = 'Unapproved';
    public static String MEDIA_STATUS_APPROVED = 'Approved';

    // Vendor
    public static String VENDOR_STATUS_DRAFT = 'Draft';
    public static String VENDOR_STATUS_APPROVED_BY_MANAGER = 'Manager Approval';
    public static String VENDOR_STATUS_APPROVED_BY_FINANCE = 'Finance Approval';

    // Media Plan
    public static String MEDIA_PLAN_STATUS_DRAFT = 'Draft';
    public static String MEDIA_PLAN_STATUS_ESTIMATE = 'Estimate';
    public static String MEDIA_PLAN_STATUS_IN_PROGRESS = 'In Progress';
    public static String MEDIA_PLAN_STATUS_CANCEL = 'Canceled';
    public static String MEDIA_PLAN_STATUS_COMPLETED = 'Completed';
    public static String MEDIA_PLAN_STATUS_REVISING = 'Revising';

    // Media Plan Detail
    public static String MEDIA_PLAN_DETAIL_STATUS_ORDERED_TO_BUYER = 'Ordered to Buyer';
    public static String MEDIA_PLAN_DETAIL_STATUS_IO_CREATED = 'IO Created';
    public static String MEDIA_PLAN_DETAIL_STATUS_VENDOR_CONFIRMED = 'Vendor Confirmed';
    public static String MEDIA_PLAN_DETAIL_STATUS_EXECUTING = 'Executing';
    public static String MEDIA_PLAN_DETAIL_STATUS_EXECUTING_COMPLETED = 'Execution Completed';
    public static String MEDIA_PLAN_DETAIL_STATUS_BILLING = 'Billing (In Progress)';
    public static String MEDIA_PLAN_DETAIL_STATUS_BILLING_COMPLETED = 'Billing Completed';
    public static String MEDIA_PLAN_DETAIL_STATUS_REVISING = 'Revising';
    public static String MEDIA_PLAN_DETAIL_STATUS_CANCEL = 'Canceled';

    // Client
    public static String CLIENT_STATUS_DRAFT = 'Draft';
    public static String CLIENT_STATUS_APPROVED_BY_MANAGER = 'Manager Approval';
    public static String CLIENT_STATUS_APPROVED_BY_FINANCE = 'Finance Approval';

    // Order
    public static String ORDER_STATUS_ORDERED_TO_BUYER = 'Ordered to Buyer';
    public static String ORDER_STATUS_IO_CREATED = 'IO Created';
    public static String ORDER_STATUS_REQUEST_TO_REVISE = 'Request To Revise';

    // IO
    public static String IO_STATUS_DRAFT = 'Draft';
    public static String IO_STATUS_CANCEL = 'Cancel';
    public static String IO_STATUS_REQUEST_TO_REVISE = 'Request To Revise';
    public static String IO_STATUS_UNDER_APPROVAL = 'Under Approval';
    public static String IO_STATUS_VENDOR_CONFIRMED = 'Vendor Confirmed';

    //Estimate
    public static String ESTIMATE_STATUS_CREATING_PLAN = 'Draft';
    public static String ESTIMATE_STATUS_REVIEWING_PLAN = 'Manager Approval';
    public static String ESTIMATE_STATUS_CREATING_ESTIMATE = 'Client Approval';
    public static String ESTIMATE_STATUS_ORDER = 'Order';
    public static String ESTIMATE_STATUS_REQUEST_TO_REVISE = 'Request To Revise';

    // Billing
    public static String BILLING_STATUS_ACTUALIZED = 'Actualized';
    public static String BILLING_STATUS_CREATE_PLAN_REVIEW = 'Manager Approval';
    public static String BILLING_STATUS_SEND_ACTUAL = 'Client Approval';
    public static String BILLING_STATUS_REVIEWING_BILL = 'Finance Approval';
    public static String BILLING_STATUS_BILLING_ACCEPTED = 'Billing Accepted';

    // Billing Detail
    public static String BILLING_DETAIL_STATUS_ACTUALIZED = 'Actualized';
    public static String BILLING_DETAIL_STATUS_CREATE_PLAN_REVIEW = 'Manager Approval';
    public static String BILLING_DETAIL_STATUS_SEND_ACTUAL = 'Client Approval';
    public static String BILLING_DETAIL_STATUS_REVIEWING_BILL = 'Finance Approval';
    public static String BILLING_DETAIL_STATUS_BILLING_ACCEPTED = 'Billing Accepted';

    // Billing Type
    public static String BILLING_TYPE_ACCRUAL = 'Accrual';
    public static String BILLING_TYPE_BILLING = 'Billing';
    public static String BILLING_TYPE_PREBILL = 'Prebill';
    
    // Approve
    public static String APPROVED = 'Approved';
    public static String REJECTED = 'Rejected';
    
    // From Approval
    public static String FROM_CLIENT = 'From Client';
    public static String FROM_VENDOR = 'From Vendor';
    public static String FROM_INTERNAL_USER = 'From Internal User';

    // Success
    public static String SUCCESS = 'SUCCESS';
    public static String FAIL = 'FAIL';

    // IO Type
    public static String IO_TYPE_CABLE_TV = 'Cable TV';
    public static String IO_TYPE_CABLE_TV_XAXIS = 'Cable TV-Xaxis';
    public static String IO_TYPE_MAGAZINE = 'Magazine';
    public static String IO_TYPE_NEWSPAPER = 'Newspaper';
    public static String IO_TYPE_OUTDOOR = 'Outdoor';
    public static String IO_TYPE_SEO = 'SEO';
    public static String IO_TYPE_STANDARD = 'Standard';

    // [Search] - Search Condition
    public static String SEARCH_RANGE_ALL = 'All';
    public static String SEARCH_RANGE_HAS_IO = 'Has IO';
    public static String SEARCH_RANGE_DRAFT = 'Draft';

    // AC Type
    public static String AC_TYPE_NET = 'On Net';
    public static String AC_TYPE_GROSS = 'On Gross';

    // Type
    public static String TYPE_NET = 'On Net';
    public static String TYPE_GROSS = 'On Gross';

    // Duplicate Possible Campaign Name Team
    // 2024-01-03
    public static String TEAM_WHITE = 'WHITE';

    // Start Year
    public static Integer START_YEAR = 2023;

}