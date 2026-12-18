/**
 * @description Batchable and Schedulable Apex job to flag overdue open Service Requests
 *              and create follow-up tasks for assigned user owners.
 */
public with sharing class OverdueServiceRequestBatch implements Database.Batchable<SObject>, Schedulable {

    public Database.QueryLocator start(Database.BatchableContext bc) {
        Date todayDate = Date.today();
        return Database.getQueryLocator([
            SELECT Id, Name, OwnerId, CreatedById, Due_Date__c, Request_Category__c, Is_Overdue_Flag__c
            FROM Service_Request__c
            WHERE Status__c != 'Closed'
              AND Due_Date__c < :todayDate
              AND Is_Overdue_Flag__c = false
        ]);
    }

    public void execute(Database.BatchableContext bc, List<Service_Request__c> scope) {
        List<Service_Request__c> toUpdate = new List<Service_Request__c>();
        List<Task> reminderTasks = new List<Task>();

        for (Service_Request__c req : scope) {
            req.Is_Overdue_Flag__c = true;
            toUpdate.add(req);

            Id taskOwnerId = String.valueOf(req.OwnerId).startsWith('005')
                ? req.OwnerId
                : req.CreatedById;

            reminderTasks.add(new Task(
                Subject = 'Overdue Service Request Reminder: ' + req.Name,
                WhatId = req.Id,
                OwnerId = taskOwnerId,
                Priority = 'High',
                Status = 'Not Started',
                ActivityDate = Date.today()
            ));
        }

        if (!toUpdate.isEmpty()) {
            Database.update(toUpdate, false);
        }
        if (!reminderTasks.isEmpty()) {
            Database.insert(reminderTasks, false);
        }
    }

    public void finish(Database.BatchableContext bc) {
        // Batch completion hook; execution status is visible under Setup -> Apex Jobs.
    }

    public void execute(SchedulableContext sc) {
        Database.executeBatch(new OverdueServiceRequestBatch(), 200);
    }
}
