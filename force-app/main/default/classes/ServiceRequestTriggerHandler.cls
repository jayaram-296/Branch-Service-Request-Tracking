/**
 * @description Bulkified trigger handler for Service_Request__c lifecycle, SLA routing,
 *              closure date stamping, and high-priority follow-up task creation.
 */
public with sharing class ServiceRequestTriggerHandler {
    @TestVisible
    private static Boolean bypassTrigger = false;
    private static Set<Id> processedAfterUpdateIds = new Set<Id>();

    private final IServiceRequestRouter router;

    public ServiceRequestTriggerHandler() {
        this(new ServiceRequestRoutingService());
    }

    public ServiceRequestTriggerHandler(IServiceRequestRouter router) {
        this.router = router;
    }

    public void handleBeforeInsert(List<Service_Request__c> newList) {
        if (bypassTrigger) {
            return;
        }
        router.applyRoutingAndSla(newList);
        stampClosureDates(newList, null);
    }

    public void handleBeforeUpdate(List<Service_Request__c> newList, Map<Id, Service_Request__c> oldMap) {
        if (bypassTrigger) {
            return;
        }
        stampClosureDates(newList, oldMap);
    }

    public void handleAfterInsert(List<Service_Request__c> newList) {
        if (bypassTrigger) {
            return;
        }
        createPriorityFollowUpTasks(newList);
    }

    public void handleAfterUpdate(List<Service_Request__c> newList, Map<Id, Service_Request__c> oldMap) {
        if (bypassTrigger) {
            return;
        }
        List<Service_Request__c> newlyEscalated = new List<Service_Request__c>();
        for (Service_Request__c req : newList) {
            if (processedAfterUpdateIds.contains(req.Id)) {
                continue;
            }
            Service_Request__c oldReq = oldMap.get(req.Id);
            Boolean escalatedToCritical = req.Priority__c == 'Critical' && oldReq.Priority__c != 'Critical';
            if (escalatedToCritical && req.Status__c != 'Closed') {
                newlyEscalated.add(req);
            }
            processedAfterUpdateIds.add(req.Id);
        }
        if (!newlyEscalated.isEmpty()) {
            createPriorityFollowUpTasks(newlyEscalated);
        }
    }

    private void stampClosureDates(List<Service_Request__c> requests, Map<Id, Service_Request__c> oldMap) {
        for (Service_Request__c req : requests) {
            Service_Request__c oldReq = oldMap != null ? oldMap.get(req.Id) : null;
            Boolean isClosed = req.Status__c == 'Closed';
            Boolean wasClosed = oldReq != null && oldReq.Status__c == 'Closed';

            if (isClosed) {
                if (req.Closed_Date__c == null) {
                    req.Closed_Date__c = Date.today();
                }
                req.Is_Overdue_Flag__c = false;
            } else if (wasClosed) {
                req.Closed_Date__c = null;
            }
        }
    }

    private void createPriorityFollowUpTasks(List<Service_Request__c> requests) {
        List<Task> tasksToInsert = new List<Task>();
        for (Service_Request__c req : requests) {
            if (req.Priority__c != 'High' && req.Priority__c != 'Critical') {
                continue;
            }
            // Task.OwnerId requires a User ID; fall back to CreatedById when request is owned by a Queue.
            Id taskOwnerId = String.valueOf(req.OwnerId).startsWith('005')
                ? req.OwnerId
                : req.CreatedById;

            tasksToInsert.add(new Task(
                Subject = 'Priority Follow-Up (' + req.Priority__c + '): ' + req.Request_Category__c,
                WhatId = req.Id,
                OwnerId = taskOwnerId,
                Priority = req.Priority__c == 'Critical' ? 'High' : 'Normal',
                Status = 'Not Started',
                ActivityDate = req.Due_Date__c != null ? req.Due_Date__c : Date.today().addDays(1)
            ));
        }

        if (!tasksToInsert.isEmpty()) {
            insert tasksToInsert;
        }
    }

    @TestVisible
    private static void resetRecursionGuard() {
        processedAfterUpdateIds.clear();
    }
}
