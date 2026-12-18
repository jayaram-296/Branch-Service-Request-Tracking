/**
 * @description Selector class encapsulating relationship and aggregate SOQL queries
 *              for Service_Request__c using bind variables and user-mode security.
 */
public with sharing class ServiceRequestSelector {

    /**
     * @description Fetches Service Requests with related Customer, Branch, and Owner fields.
     * @param statusFilter Optional Status__c filter ('All' or blank returns all statuses).
     * @param limitSize Maximum number of records to return.
     * @return List of Service_Request__c records.
     */
    public static List<Service_Request__c> selectWithDetails(String statusFilter, Integer limitSize) {
        Integer rowLimit = (limitSize != null && limitSize > 0) ? Math.min(limitSize, 200) : 50;

        if (String.isNotBlank(statusFilter) && statusFilter != 'All') {
            return [
                SELECT
                    Id,
                    Name,
                    Request_Category__c,
                    Priority__c,
                    Status__c,
                    Opened_Date__c,
                    Due_Date__c,
                    Closed_Date__c,
                    Days_Open__c,
                    Is_Overdue__c,
                    Is_Overdue_Flag__c,
                    Resolution_Notes__c,
                    Customer__c,
                    Customer__r.Name,
                    Customer__r.Customer_Reference__c,
                    Branch__c,
                    Branch__r.Name,
                    Branch__r.Branch_Code__c,
                    Owner.Name
                FROM Service_Request__c
                WHERE Status__c = :statusFilter
                WITH USER_MODE
                ORDER BY CreatedDate DESC
                LIMIT :rowLimit
            ];
        }

        return [
            SELECT
                Id,
                Name,
                Request_Category__c,
                Priority__c,
                Status__c,
                Opened_Date__c,
                Due_Date__c,
                Closed_Date__c,
                Days_Open__c,
                Is_Overdue__c,
                Is_Overdue_Flag__c,
                Resolution_Notes__c,
                Customer__c,
                Customer__r.Name,
                Customer__r.Customer_Reference__c,
                Branch__c,
                Branch__r.Name,
                Branch__r.Branch_Code__c,
                Owner.Name
            FROM Service_Request__c
            WITH USER_MODE
            ORDER BY CreatedDate DESC
            LIMIT :rowLimit
        ];
    }

    /**
     * @description Returns aggregated request counts grouped by Status__c.
     */
    public static List<AggregateResult> selectCountsByStatus() {
        return [
            SELECT Status__c status, COUNT(Id) total
            FROM Service_Request__c
            WITH USER_MODE
            GROUP BY Status__c
        ];
    }

    /**
     * @description Returns aggregated request counts grouped by Request_Category__c.
     */
    public static List<AggregateResult> selectCountsByCategory() {
        return [
            SELECT Request_Category__c category, COUNT(Id) total
            FROM Service_Request__c
            WITH USER_MODE
            GROUP BY Request_Category__c
        ];
    }
}
