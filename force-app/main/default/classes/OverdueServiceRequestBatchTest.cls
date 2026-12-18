@isTest
private class OverdueServiceRequestBatchTest {

    @TestSetup
    static void setupData() {
        Branch__c branch = TestDataFactory.createBranch('MNB-B01', true);
        Customer__c customer = TestDataFactory.createCustomer('CUST-B01', branch.Id, true);

        List<Service_Request__c> requests = new List<Service_Request__c>();
        for (Integer i = 0; i < 5; i++) {
            Service_Request__c overdueReq = TestDataFactory.createServiceRequests(
                1, customer.Id, branch.Id, 'Digital Banking', 'Medium', false
            )[0];
            overdueReq.Opened_Date__c = Date.today().addDays(-5);
            overdueReq.Due_Date__c = Date.today().addDays(-2);
            requests.add(overdueReq);
        }

        Service_Request__c closedReq = TestDataFactory.createServiceRequests(
            1, customer.Id, branch.Id, 'Contact Update', 'Low', false
        )[0];
        closedReq.Opened_Date__c = Date.today().addDays(-5);
        closedReq.Due_Date__c = Date.today().addDays(-2);
        closedReq.Status__c = 'Closed';
        closedReq.Resolution_Notes__c = 'Already resolved.';
        requests.add(closedReq);

        insert requests;
    }

    @isTest
    static void testBatchFlagsOverdueOpenRequestsOnly() {
        Test.startTest();
        Database.executeBatch(new OverdueServiceRequestBatch(), 200);
        Test.stopTest();

        List<Service_Request__c> flagged = [
            SELECT Id, Status__c, Is_Overdue_Flag__c
            FROM Service_Request__c
            WHERE Is_Overdue_Flag__c = true
        ];
        System.assertEquals(5, flagged.size(), 'Only the 5 open overdue requests should be flagged.');

        List<Task> reminderTasks = [SELECT Id, Subject FROM Task WHERE Subject LIKE 'Overdue Service Request Reminder%'];
        System.assertEquals(5, reminderTasks.size(), '5 reminder tasks should be created for the 5 overdue requests.');
    }

    @isTest
    static void testSchedulableExecution() {
        Test.startTest();
        String cronExpr = '0 0 8 * * ?';
        String jobId = System.schedule('Daily Overdue SR Check Test', cronExpr, new OverdueServiceRequestBatch());
        Test.stopTest();

        CronTrigger ct = [SELECT Id, State FROM CronTrigger WHERE Id = :jobId];
        System.assertNotEquals(null, ct.Id, 'Scheduled job should be registered.');
    }
}
