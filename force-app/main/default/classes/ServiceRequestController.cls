/**
 * @description Apex Controller for the serviceRequestSummary LWC (MVC Controller layer).
 */
public with sharing class ServiceRequestController {

    public class SummaryWrapper {
        @AuraEnabled public List<Service_Request__c> requests;
        @AuraEnabled public Integer totalCount;
        @AuraEnabled public Integer openCount;
        @AuraEnabled public Integer overdueCount;
        @AuraEnabled public Integer closedCount;
        @AuraEnabled public Map<String, Integer> countsByCategory;
    }

    /**
     * @description Retrieves filtered Service Requests and summary KPI metrics.
     * @param statusFilter Status__c value or 'All'.
     * @return SummaryWrapper payload for the LWC.
     */
    @AuraEnabled(cacheable=true)
    public static SummaryWrapper getDashboardData(String statusFilter) {
        try {
            SummaryWrapper wrapper = new SummaryWrapper();
            wrapper.requests = ServiceRequestSelector.selectWithDetails(statusFilter, 50);
            wrapper.totalCount = 0;
            wrapper.openCount = 0;
            wrapper.closedCount = 0;
            wrapper.overdueCount = 0;
            wrapper.countsByCategory = new Map<String, Integer>();

            for (AggregateResult ar : ServiceRequestSelector.selectCountsByStatus()) {
                String statusVal = (String) ar.get('status');
                Integer cnt = (Integer) ar.get('total');
                wrapper.totalCount += cnt;
                if (statusVal == 'Closed') {
                    wrapper.closedCount += cnt;
                } else {
                    wrapper.openCount += cnt;
                }
            }

            wrapper.overdueCount = [
                SELECT COUNT()
                FROM Service_Request__c
                WHERE Is_Overdue__c = true
                WITH USER_MODE
            ];

            for (AggregateResult ar : ServiceRequestSelector.selectCountsByCategory()) {
                String catVal = (String) ar.get('category');
                Integer cnt = (Integer) ar.get('total');
                wrapper.countsByCategory.put(catVal, cnt);
            }

            return wrapper;
        } catch (Exception ex) {
            throw new AuraHandledException('Unable to load Service Request summary: ' + ex.getMessage());
        }
    }

    /**
     * @description Updates the status (and optional resolution notes) of a Service Request.
     * @param requestId Id of the Service_Request__c record.
     * @param newStatus Target Status__c picklist value.
     * @param resolutionNotes Optional Resolution_Notes__c text (required when closing).
     */
    @AuraEnabled
    public static void updateRequestStatus(Id requestId, String newStatus, String resolutionNotes) {
        if (requestId == null || String.isBlank(newStatus)) {
            throw new AuraHandledException('Request ID and target status are required.');
        }

        try {
            Service_Request__c reqToUpdate = new Service_Request__c(
                Id = requestId,
                Status__c = newStatus
            );
            if (String.isNotBlank(resolutionNotes)) {
                reqToUpdate.Resolution_Notes__c = resolutionNotes;
            }
            Database.update(reqToUpdate, AccessLevel.USER_MODE);
        } catch (DmlException dmlEx) {
            throw new AuraHandledException(dmlEx.getDmlMessage(0));
        } catch (Exception ex) {
            throw new AuraHandledException('Unable to update status: ' + ex.getMessage());
        }
    }
}
