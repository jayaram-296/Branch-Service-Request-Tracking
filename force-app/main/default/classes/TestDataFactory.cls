/**
 * @description Reusable test data factory generating fictional Meridian National Bank records.
 */
@isTest
public class TestDataFactory {

    public static Branch__c createBranch(String code, Boolean doInsert) {
        Branch__c branch = new Branch__c(
            Name = 'Branch ' + code,
            Branch_Code__c = code,
            Branch_Location__c = 'Test Location ' + code,
            Region__c = 'South',
            Is_Active__c = true
        );
        if (doInsert) {
            insert branch;
        }
        return branch;
    }

    public static Customer__c createCustomer(String refCode, Id branchId, Boolean doInsert) {
        Customer__c customer = new Customer__c(
            Name = 'Test Customer ' + refCode,
            Customer_Reference__c = refCode,
            Email__c = refCode.toLowerCase() + '@example.com',
            Phone__c = '9848000000',
            Primary_Branch__c = branchId,
            Customer_Segment__c = 'Retail'
        );
        if (doInsert) {
            insert customer;
        }
        return customer;
    }

    public static List<Service_Request__c> createServiceRequests(
        Integer count,
        Id customerId,
        Id branchId,
        String category,
        String priority,
        Boolean doInsert
    ) {
        List<Service_Request__c> requests = new List<Service_Request__c>();
        for (Integer i = 0; i < count; i++) {
            requests.add(new Service_Request__c(
                Customer__c = customerId,
                Branch__c = branchId,
                Request_Category__c = category,
                Priority__c = priority,
                Status__c = 'New',
                Description__c = 'Fictional test request #' + i + ' for ' + category,
                Opened_Date__c = Date.today()
            ));
        }
        if (doInsert) {
            insert requests;
        }
        return requests;
    }

    public static User createTestUser(String alias, String permSetName) {
        Profile p = [
            SELECT Id
            FROM Profile
            WHERE Name IN ('Standard Platform User', 'Standard User')
            ORDER BY Name ASC
            LIMIT 1
        ];
        String uniqueSuffix = String.valueOf(DateTime.now().getTime()) + String.valueOf(Math.abs(Crypto.getRandomInteger()));
        User usr = new User(
            FirstName = 'Test',
            LastName = 'Agent_' + alias,
            Email = alias + '.' + uniqueSuffix + '@example.com',
            Username = alias + '.' + uniqueSuffix + '@meridian.test.org',
            Alias = alias.left(8),
            TimeZoneSidKey = 'Asia/Kolkata',
            LocaleSidKey = 'en_IN',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            ProfileId = p.Id
        );
        insert usr;

        if (String.isNotBlank(permSetName)) {
            List<PermissionSet> psList = [SELECT Id FROM PermissionSet WHERE Name = :permSetName LIMIT 1];
            if (!psList.isEmpty()) {
                insert new PermissionSetAssignment(
                    AssigneeId = usr.Id,
                    PermissionSetId = psList[0].Id
                );
            }
        }
        return usr;
    }
}
