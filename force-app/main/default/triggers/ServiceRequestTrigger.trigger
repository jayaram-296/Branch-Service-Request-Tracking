/**
 * @description Logic-less trigger on Service_Request__c delegating to ServiceRequestTriggerHandler.
 */
trigger ServiceRequestTrigger on Service_Request__c (before insert, before update, after insert, after update) {
    ServiceRequestTriggerHandler handler = new ServiceRequestTriggerHandler();

    if (Trigger.isBefore && Trigger.isInsert) {
        handler.handleBeforeInsert(Trigger.new);
    } else if (Trigger.isBefore && Trigger.isUpdate) {
        handler.handleBeforeUpdate(Trigger.new, Trigger.oldMap);
    } else if (Trigger.isAfter && Trigger.isInsert) {
        handler.handleAfterInsert(Trigger.new);
    } else if (Trigger.isAfter && Trigger.isUpdate) {
        handler.handleAfterUpdate(Trigger.new, Trigger.oldMap);
    }
}
