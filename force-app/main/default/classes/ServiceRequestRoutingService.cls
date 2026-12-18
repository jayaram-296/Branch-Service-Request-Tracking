/**
 * @description Service class that routes Service Requests to queues and computes SLA Due Dates
 *              using Service_Request_Routing__mdt custom metadata rules.
 */
public with sharing class ServiceRequestRoutingService implements IServiceRequestRouter {

    /**
     * @description Applies queue assignment and default SLA due dates in bulk.
     * @param requests List of new Service_Request__c records.
     */
    public void applyRoutingAndSla(List<Service_Request__c> requests) {
        if (requests == null || requests.isEmpty()) {
            return;
        }

        Map<String, Service_Request_Routing__mdt> rulesByCategory = loadActiveRoutingRules();
        Set<String> queueDevNames = new Set<String>();
        for (Service_Request_Routing__mdt rule : rulesByCategory.values()) {
            if (String.isNotBlank(rule.Queue_Developer_Name__c)) {
                queueDevNames.add(rule.Queue_Developer_Name__c);
            }
        }

        Map<String, Id> queueIdsByDevName = loadQueueIds(queueDevNames);

        for (Service_Request__c req : requests) {
            if (req.Opened_Date__c == null) {
                req.Opened_Date__c = Date.today();
            }

            Service_Request_Routing__mdt rule = rulesByCategory.get(req.Request_Category__c);
            if (rule == null) {
                continue;
            }

            if (req.Due_Date__c == null && rule.Default_SLA_Days__c != null) {
                req.Due_Date__c = req.Opened_Date__c.addDays(Integer.valueOf(rule.Default_SLA_Days__c));
            }

            // Route newly submitted requests to the configured queue when not already assigned to another user/queue.
            if (req.Status__c == 'New' && queueIdsByDevName.containsKey(rule.Queue_Developer_Name__c)) {
                req.OwnerId = queueIdsByDevName.get(rule.Queue_Developer_Name__c);
                req.Status__c = 'Assigned';
            }
        }
    }

    private Map<String, Service_Request_Routing__mdt> loadActiveRoutingRules() {
        Map<String, Service_Request_Routing__mdt> rulesMap = new Map<String, Service_Request_Routing__mdt>();
        for (Service_Request_Routing__mdt rule : Service_Request_Routing__mdt.getAll().values()) {
            if (rule.Is_Active__c && String.isNotBlank(rule.Request_Category__c)) {
                rulesMap.put(rule.Request_Category__c, rule);
            }
        }
        return rulesMap;
    }

    private Map<String, Id> loadQueueIds(Set<String> developerNames) {
        Map<String, Id> queueMap = new Map<String, Id>();
        if (developerNames.isEmpty()) {
            return queueMap;
        }
        for (Group grp : [
            SELECT Id, DeveloperName
            FROM Group
            WHERE Type = 'Queue' AND DeveloperName IN :developerNames
        ]) {
            queueMap.put(grp.DeveloperName, grp.Id);
        }
        return queueMap;
    }
}
