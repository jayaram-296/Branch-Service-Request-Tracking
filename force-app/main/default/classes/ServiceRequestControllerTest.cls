@isTest
private class ServiceRequestControllerTest {

    @TestSetup
    static void setupData() {
        Branch__c branch = TestDataFactory.createBranch('MNB-C01', true);
        Customer__c customer = TestDataFactory.createCustomer('CUST-C01', branch.Id, true);

        List<Service_Request__c> requests = new List<Service_Request__c>();
        Service_Request__c openReq = TestDataFactory.createServiceRequests(
            1, customer.Id, branch.Id, 'Contact Update', 'Medium', false
        )[0];
        openReq.Opened_Date__c = Date.today().addDays(-4);
        openReq.Due_Date__c = Date.today().addDays(-1);
        requests.add(openReq);

        Service_Request__c closedReq = TestDataFactory.createServiceRequests(
            1, customer.Id, branch.Id, 'Account Statement', 'Low', false
        )[0];
        closedReq.Status__c = 'Closed';
        closedReq.Resolution_Notes__c = 'Issued statement at counter.';
        requests.add(closedReq);

        insert requests;
    }

    @isTest
    static void testGetDashboardDataAndFilter() {
        Test.startTest();
        ServiceRequestController.SummaryWrapper allData = ServiceRequestController.getDashboardData('All');
        ServiceRequestController.SummaryWrapper closedData = ServiceRequestController.getDashboardData('Closed');
        Test.stopTest();

        System.assertEquals(2, allData.totalCount, 'Total count should be 2.');
        System.assertEquals(1, allData.openCount, 'Open count should be 1.');
        System.assertEquals(1, allData.closedCount, 'Closed count should be 1.');
        System.assertEquals(1, allData.overdueCount, 'Overdue count should be 1.');
        System.assertEquals(2, allData.requests.size(), 'All filter should return 2 records.');
        System.assertEquals(1, closedData.requests.size(), 'Closed filter should return 1 record.');
    }

    @isTest
    static void testUpdateRequestStatusValidAndInvalid() {
        Service_Request__c openReq = [
            SELECT Id, Status__c
            FROM Service_Request__c
            WHERE Status__c != 'Closed'
            LIMIT 1
        ];

        Test.startTest();
        // 1. Valid status move
        ServiceRequestController.updateRequestStatus(openReq.Id, 'In Progress', null);
        Service_Request__c updatedReq = [SELECT Status__c FROM Service_Request__c WHERE Id = :openReq.Id];
        System.assertEquals('In Progress', updatedReq.Status__c);

        // 2. Invalid closure without Resolution Notes throws AuraHandledException
        Boolean threwAuraError = false;
        try {
            ServiceRequestController.updateRequestStatus(openReq.Id, 'Closed', '');
        } catch (AuraHandledException ex) {
            threwAuraError = true;
        }
        System.assert(threwAuraError, 'Closing without Resolution Notes via controller must throw AuraHandledException.');

        // 3. Valid closure with Resolution Notes
        ServiceRequestController.updateRequestStatus(openReq.Id, 'Closed', 'Completed via LWC quick action.');
        Test.stopTest();

        Service_Request__c closedReq = [SELECT Status__c, Resolution_Notes__c FROM Service_Request__c WHERE Id = :openReq.Id];
        System.assertEquals('Closed', closedReq.Status__c);
        System.assertEquals('Completed via LWC quick action.', closedReq.Resolution_Notes__c);
    }
}
