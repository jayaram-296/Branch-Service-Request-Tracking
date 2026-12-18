# Branch Service Request Tracking – Meridian National Bank

A Salesforce CRM application built to centralise, route, monitor, and report customer service requests raised at Meridian National Bank branches.

> **Disclaimer:** This project uses fictional demonstration data only. No live banking integrations or real customer records are used.

---

## Key Features

- **Relational Data Model:** Custom `Branch__c`, `Customer__c`, and `Service_Request__c` objects linked via Lookup relationships with independent ownership (`OwnerId`) and formula-driven SLA tracking (`Days_Open__c`, `Is_Overdue__c`).
- **Lightning Experience App:** Custom `Branch Service Request Tracking` Lightning App featuring Record Types (`Account Service`, `Card Service`), Dynamic Forms, Status Path, and Service Queues (`Branch Service Queue`, `Card Operations Queue`).
- **Multi-Tier Security:** Private OWD on `Service_Request__c`, Public Read Only on `Branch__c` and `Customer__c`, 3-tier Role Hierarchy, Criteria/Owner Sharing Rules, Permission Sets, and Field-Level Security hiding `Internal_Escalation_Notes__c` from agents.
- **Declarative & Programmatic Automation:**
  - Validation Rules (`Require_Resolution_Notes_On_Close`, `Due_Date_Not_Before_Opened_Date`, `Require_Description_On_Request`) with `Bypass_SR_Validation` Custom Permission.
  - Record-Triggered, Screen, and Scheduled Flows plus Supervisor Approval Process.
  - Custom Metadata (`Service_Request_Routing__mdt`), Trigger + Bulkified Handler (`ServiceRequestTriggerHandler`), Strategy/Service interface (`IServiceRequestRouter` / `ServiceRequestRoutingService`), Selector (`ServiceRequestSelector`), and Batch/Schedulable Apex (`OverdueServiceRequestBatch`).
- **Lightning Web Component (LWC):** `serviceRequestSummary` displaying live KPI cards, status filtering, loading/empty/error states, and quick status updates with toast notifications.
- **Analytics:** Operational Reports (`Open Requests by Branch`, `Requests by Status`, `Overdue Requests`, `Completed Requests by Category`) and a Dynamic `Service Operations Dashboard`.

---

## Data Model (ERD)

```mermaid
erDiagram
    BRANCH ||--o{ CUSTOMER : "Primary_Branch__c"
    BRANCH ||--o{ SERVICE_REQUEST : "Branch__c"
    CUSTOMER ||--o{ SERVICE_REQUEST : "Customer__c"
    USER_OR_QUEUE ||--o{ SERVICE_REQUEST : "OwnerId"

    BRANCH {
        string Name
        string Branch_Code__c PK
        string Branch_Location__c
        picklist Region__c
        boolean Is_Active__c
    }
    CUSTOMER {
        string Name
        string Customer_Reference__c PK
        email Email__c
        phone Phone__c
        picklist Customer_Segment__c
    }
    SERVICE_REQUEST {
        autonumber Name "SR-{0000}"
        picklist Request_Category__c
        picklist Priority__c
        picklist Status__c
        date Opened_Date__c
        date Due_Date__c
        date Closed_Date__c
        number Days_Open__c "Formula"
        boolean Is_Overdue__c "Formula"
    }
```

---

## Apex Architecture (UML)

```mermaid
classDiagram
    class ServiceRequestTrigger {
        <<trigger>>
    }
    class ServiceRequestTriggerHandler {
        -IServiceRequestRouter router
        -Set~Id~ processedAfterUpdateIds
        +handleBeforeInsert(List~Service_Request__c~)
        +handleBeforeUpdate(List~Service_Request__c~, Map)
        +handleAfterInsert(List~Service_Request__c~)
        +handleAfterUpdate(List~Service_Request__c~, Map)
    }
    class IServiceRequestRouter {
        <<interface>>
        +applyRoutingAndSla(List~Service_Request__c~)
    }
    class ServiceRequestRoutingService {
        +applyRoutingAndSla(List~Service_Request__c~)
    }
    class ServiceRequestSelector {
        +selectWithDetails(String, Integer)
        +selectCountsByStatus()
        +selectCountsByCategory()
    }
    class ServiceRequestController {
        +getDashboardData(String)
        +updateRequestStatus(Id, String, String)
    }
    class OverdueServiceRequestBatch {
        +start(BatchableContext)
        +execute(BatchableContext, List~Service_Request__c~)
        +finish(BatchableContext)
        +execute(SchedulableContext)
    }

    ServiceRequestTrigger --> ServiceRequestTriggerHandler : delegates
    ServiceRequestTriggerHandler --> IServiceRequestRouter : uses
    IServiceRequestRouter <|.. ServiceRequestRoutingService : implements
    ServiceRequestController --> ServiceRequestSelector : queries
```

---

## Deployment & Setup

1. **Authenticate to your Salesforce Org:**
   ```bash
   sf org login web -a mnb-dev
   ```
2. **Deploy Metadata & Code:**
   ```bash
   sf project deploy start -o mnb-dev
   ```
3. **Run Apex Tests & Check Coverage:**
   ```bash
   sf apex run test -n ServiceRequestTriggerHandlerTest -n ServiceRequestControllerTest -n OverdueServiceRequestBatchTest --code-coverage --result-format human -o mnb-dev
   ```
4. **Load Sample Fictional Data:** Import `data/branches.csv` and `data/customers.csv` via **Setup -> Data Import Wizard** using `Branch_Code__c` and `Customer_Reference__c` as external IDs.
5. **Complete Declarative Steps:** Follow `docs/IMPLEMENTATION_AND_SCREENSHOT_GUIDE.md` to configure Flows, Dynamic Forms/Path, Users, Sharing Rules, Reports, and the Dynamic Dashboard.

---

## Known Limitations

- Uses fictional demonstration data; no live core-banking or SMS/email gateway integration.
- Standard Salesforce Developer Edition licence limits restrict concurrent active `Salesforce` users to 2 (supplemented by 3 `Salesforce Platform` licences).
- Dynamic Dashboards are limited to 5 per Developer Edition org.
