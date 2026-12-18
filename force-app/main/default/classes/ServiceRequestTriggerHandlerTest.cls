@isTest
private class ServiceRequestTriggerHandlerTest {

    @TestSetup
    static void setupData() {
        Branch__c branch = TestDataFactory.createBranch('MNB-T01', true);
        TestDataFactory.createCustomer('CUST-T01', branch.Id, true);
    }

    @isTest
    static void testRoutingAndPriorityFollowUpCreation() {
        Branch__c branch = [SELECT Id FROM Branch__c LIMIT 1];
        Customer__c customer = [SELECT Id FROM Customer__c LIMIT 1];

        List<Service_Request__c> requests = new List<Service_Request__c>();
        requests.addAll(TestDataFactory.createServiceRequests(1, customer.Id, branch.Id, 'Debit Card Issue', 'Critical', false));
        requests.addAll(TestDataFactory.createServiceRequests(1, customer.Id, branch.Id, 'Contact Update', 'Medium', false));

        Test.startTest();
        insert requests;
        Test.stopTest();

        Map<String, Id> queueMap = new Map<String, Id>();
        for (Group g : [SELECT Id, DeveloperName FROM Group WHERE Type = 'Queue' AND DeveloperName IN ('Card_Operations_Queue', 'Branch_Service_Queue')]) {
            queueMap.put(g.DeveloperName, g.Id);
        }

        List<Service_Request__c> inserted = [
            SELECT Id, Request_Category__c, Status__c, OwnerId, Due_Date__c
            FROM Service_Request__c
            ORDER BY Request_Category__c
        ];
        System.assertEquals(2, inserted.size(), 'Two service requests should be inserted.');

        for (Service_Request__c req : inserted) {
            System.assertEquals('Assigned', req.Status__c, 'New requests should move to Assigned status.');
            System.assertNotEquals(null, req.Due_Date__c, 'Default SLA Due Date should be populated.');
            if (req.Request_Category__c == 'Debit Card Issue' && queueMap.containsKey('Card_Operations_Queue')) {
                System.assertEquals(queueMap.get('Card_Operations_Queue'), req.OwnerId, 'Card requests should route to Card Operations Queue.');
            } else if (req.Request_Category__c == 'Contact Update' && queueMap.containsKey('Branch_Service_Queue')) {
                System.assertEquals(queueMap.get('Branch_Service_Queue'), req.OwnerId, 'Contact updates should route to Branch Service Queue.');
            }
        }

        List<Task> tasks = [SELECT Id, WhatId, Subject FROM Task];
        System.assertEquals(1, tasks.size(), 'Critical request should generate exactly one follow-up Task.');
    }

    @isTest
    static void testValidationRulesAndClosureLifecycle() {
        Branch__c branch = [SELECT Id FROM Branch__c LIMIT 1];
        Customer__c customer = [SELECT Id FROM Customer__c LIMIT 1];

        Service_Request__c req = TestDataFactory.createServiceRequests(1, customer.Id, branch.Id, 'Account Statement', 'Low', true)[0];

        // 1. Block closure without Resolution Notes
        req.Status__c = 'Closed';
        Boolean failedWithoutNotes = false;
        try {
            update req;
        } catch (DmlException ex) {
            failedWithoutNotes = ex.getMessage().contains('Resolution Notes');
        }
        System.assert(failedWithoutNotes, 'Closing without Resolution Notes must be blocked by validation rule.');

        // 2. Valid closure stamps Closed_Date__c
        req.Resolution_Notes__c = 'Statement emailed to fictional demonstration address.';
        update req;
        Service_Request__c closedReq = [SELECT Status__c, Closed_Date__c FROM Service_Request__c WHERE Id = :req.Id];
        System.assertEquals('Closed', closedReq.Status__c);
        System.assertEquals(Date.today(), closedReq.Closed_Date__c, 'Closed_Date__c should be stamped on closure.');

        // 3. Reopening clears Closed_Date__c; escalation to Critical creates task
        ServiceRequestTriggerHandler.resetRecursionGuard();
        closedReq.Status__c = 'In Progress';
        closedReq.Priority__c = 'Critical';
        update closedReq;
        Service_Request__c reopenedReq = [SELECT Closed_Date__c FROM Service_Request__c WHERE Id = :req.Id];
        System.assertEquals(null, reopenedReq.Closed_Date__c, 'Closed_Date__c should clear when reopened.');

        // 4. Invalid Due Date earlier than Opened Date
        reopenedReq.Due_Date__c = Date.today().addDays(-5);
        Boolean failedDueDate = false;
        try {
            update reopenedReq;
        } catch (DmlException ex) {
            failedDueDate = ex.getMessage().contains('Due Date');
        }
        System.assert(failedDueDate, 'Due Date earlier than Opened Date must be blocked.');
    }

    @isTest
    static void testBulk200RecordsInsert() {
        Branch__c branch = [SELECT Id FROM Branch__c LIMIT 1];
        Customer__c customer = [SELECT Id FROM Customer__c LIMIT 1];

        List<Service_Request__c> bulkList = TestDataFactory.createServiceRequests(
            200, customer.Id, branch.Id, 'Account Services', 'Medium', false
        );

        Test.startTest();
        insert bulkList;
        Test.stopTest();

        Integer countInserted = [SELECT COUNT() FROM Service_Request__c];
        System.assertEquals(200, countInserted, 'All 200 bulk records should insert cleanly within governor limits.');
    }

    @isTest
    static void testAgentPersonaRunAsCreation() {
        Branch__c branch = [SELECT Id FROM Branch__c LIMIT 1];
        Customer__c customer = [SELECT Id FROM Customer__c LIMIT 1];

        User agentUser;
        System.runAs(new User(Id = UserInfo.getUserId())) {
            agentUser = TestDataFactory.createTestUser('mnbagnt', 'Branch_Service_Agent_PS');
        }

        Test.startTest();
        System.runAs(agentUser) {
            Service_Request__c agentReq = TestDataFactory.createServiceRequests(
                1, customer.Id, branch.Id, 'Cheque Book', 'Low', true
            )[0];
            System.assertNotEquals(null, agentReq.Id, 'Branch Service Agent should be able to create a Service Request.');
        }
        Test.stopTest();
    }
}
