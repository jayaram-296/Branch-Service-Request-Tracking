# Step-by-Step Implementation & Screenshot Guide (Epics A–I)

This guide walks you through deploying the project in `force-app/`, completing the declarative Setup configurations in Salesforce, running tests, and capturing **every screenshot placeholder** for your Google Doc (`Branch Service Request Tracking – Implementation Documentation`).

---

## Step 0: Deploy Metadata & Code to Your Salesforce Org

1. Open VS Code in `c:\Users\Jayaram\Desktop\salesforce` (with **Salesforce Extension Pack** and **Salesforce CLI** installed).
2. Authorize your Developer Edition / Trailhead Playground org:
   ```bash
   sf org login web -a mnb-dev
   ```
3. Deploy all metadata, objects, fields, queues, permission sets, Apex classes, triggers, and LWC:
   ```bash
   sf project deploy start -o mnb-dev
   ```
4. Open the org in your browser:
   ```bash
   sf org open -o mnb-dev
   ```

---

## Section 3: Personas, Licences & Architecture Placeholders

- **What to fill in the Persona table (Pages 2–3):**
  - `System Administrator`: Your admin username (`Salesforce` licence)
  - `Branch Service Agent` (Test User A): `agent.meridian@<your-domain>.com` (`Salesforce Platform` licence)
  - `Branch Supervisor` (Test User B): `supervisor.meridian@<your-domain>.com` (`Salesforce Platform` licence)
  - `Service Operations Manager` (Test User C): `manager.meridian@<your-domain>.com` (`Salesforce` licence — uses the 2nd standard Salesforce licence in Developer Edition)
- **[SCREENSHOT – Figure 3-1]:** Go to **Setup → Schema Builder**, select `Branch`, `Customer`, and `Service Request`, arrange cleanly so the lookup lines are visible, and take a screenshot.
- **[SCREENSHOT – Figure 3-2]:** Go to **Setup → Company Information**, scroll to the **User Licenses** related list (showing `Salesforce` and `Salesforce Platform` licences), and screenshot.

---

## Epic A: Data Modelling and Relational Database Design

Everything for Epic A is deployed by `force-app/main/default/objects/` and `tabs/`. Verify in Setup and capture:

1. **A.1 Objects and tabs:**
   - Objects created: `Branch__c`, `Customer__c`, `Service_Request__c` (`Request Number` Auto Number `SR-{0000}`).
   - Tabs created: `Branches`, `Customers`, `Service Requests`.
   - **[SCREENSHOT – A.1]:**
     - *Setup:* **Setup → Object Manager** filtered by `Branch` / `Customer` / `Service Request` (or **Setup → Tabs** showing the 3 Custom Object Tabs).
     - *Working result:* App Launcher → `Branch Service Request Tracking` showing the `Service Requests`, `Customers`, `Branches` tabs.
2. **A.2 Fields and data types:**
   - **[SCREENSHOT – A.2]:**
     - *Setup:* **Setup → Object Manager → Service Request → Fields & Relationships** showing `Request_Category__c`, `Priority__c`, `Status__c`, `Opened_Date__c`, `Due_Date__c`, `Resolution_Notes__c`, `Internal_Escalation_Notes__c`.
     - *Working result:* A created `Service_Request__c` record detail screen showing populated fields.
3. **A.3 Relationships:**
   - Lookup relationships (`Customer__c`, `Branch__c`) with `Restrict` delete constraint; ownership uses standard `OwnerId` (supports Users & Queues); no junction object needed (1:N relationship).
   - **[SCREENSHOT – A.3]:**
     - *Setup:* Field detail page of `Service_Request__c.Customer__c` (or `Branch__c`) showing `Lookup(Customer)` and delete behavior.
     - *Working result:* A `Customer` or `Branch` record's **Related** tab showing the `Service Requests` related list.
4. **A.4 Formula and roll-up summary fields:**
   - `Days_Open__c` (`Number(18,0)`) and `Is_Overdue__c` (`Checkbox`).
   - *Reason no Roll-Up Summary:* Native Roll-Up Summary fields require Master-Detail relationships, whereas Lookup relationships were chosen to keep `Branch__c` and `Customer__c` independent and allow Queue ownership + Private OWD on `Service_Request__c`.
   - **[SCREENSHOT – A.4]:**
     - *Setup:* Formula editor/detail page of `Days_Open__c` (and `Is_Overdue__c`).
     - *Working result:* A Service Request record showing calculated `Days Open` and `Is Overdue` values.
5. **A.5 Data model diagram:**
   - **[SCREENSHOT – A.5]:** **Setup → Schema Builder** view showing `Branch__c`, `Customer__c`, `Service_Request__c` with all key fields expanded and cardinality lines visible.

---

## Epic B: Solution Configuration and Data Management

1. **B.1 Lightning app setup:**
   - Deployed: `Branch_Service_Request_Tracking` Lightning App.
   - *UI check:* **Setup → App Manager → Branch Service Request Tracking → Edit → User Profiles** — ensure `System Administrator` and `Standard Platform User` (or cloned profiles) are assigned.
   - **[SCREENSHOT – B.1]:**
     - *Setup:* App Manager edit screen (Navigation Items & User Profiles).
     - *Working result:* App Launcher search / open app showing the Meridian header and navigation tabs.
2. **B.2 Record types and page layouts:**
   - Deployed: `Account_Service` and `Card_Service` Record Types on `Service_Request__c`.
   - *UI step:* **Setup → Object Manager → Service Request → Page Layouts**:
     - Create `Service Request - Account Layout` and `Service Request - Card Layout` (organize sections: *Request Overview*, *Assignment & Dates*, *Resolution & Escalation*, *System Information*; add `Service Request History` and `Open Activities` related lists).
     - Click **Page Layout Assignment** and assign `Account Service` → `Account Layout`, `Card Service` → `Card Layout`.
   - **[SCREENSHOT – B.2]:**
     - *Setup:* **Record Types** page and **Page Layout Assignment** table.
     - *Working result:* Clicking **New** on Service Requests showing the Record Type selection modal (`Account Service` vs `Card Service`).
3. **B.3 Lightning pages, Dynamic Forms and Path:**
   - *UI step (Path):* **Setup → Path Settings → Enable** → **New Path** (`SR_Status_Path`, Object: `Service Request`, Record Type: `Account Service` / `Card Service`, Picklist: `Status__c`). Add key fields and Guidance for Success for `New`, `Assigned`, `In Progress`, `Waiting for Customer`, `Closed`, and **Activate**.
   - *UI step (Lightning Record Page & Dynamic Forms):* Open any `Service Request` record → Gear icon → **Edit Page**:
     1. Drag the **Path** component above the Record Detail area.
     2. Click the **Record Detail** component → click **Upgrade Now** (Dynamic Forms) → organize fields into *Request Details*, *Tracking & SLA*, and *Resolution & Escalation* Field Sections.
     3. Drag the custom LWC **`Service Request Summary`** onto the Home Page (`Branch Service Request Tracking` Home) or a side/tab region.
     4. Save and **Activate** as Org Default (or App Default for `Branch Service Request Tracking`).
   - **[SCREENSHOT – B.3]:**
     - *Setup:* Lightning App Builder canvas showing Dynamic Forms + Path component.
     - *Working result:* Live `Service Request` record page displaying the Status Path chevron bar and Dynamic Forms sections.
4. **B.4 Business-process setup:**
   - Deployed: `Branch_Service_Queue` and `Card_Operations_Queue`.
   - *UI step:* **Setup → Queues** → edit both queues and add your **Branch Service Agent** and **Branch Supervisor** users as Queue Members.
   - **[SCREENSHOT – B.4]:**
     - *Setup:* **Setup → Queues → Card Operations Queue** showing Supported Object `Service Request` and Queue Members.
     - *Working result:* A `Debit Card Issue` Service Request automatically owned by `Card Operations Queue` (or list view `Card Operations Queue`).
5. **B.5 Data loading:**
   - *UI step:*
     1. **Setup → Data Import Wizard → Launch Wizard** → **Custom objects → Branches** → **Add new and update existing records** → Match by `Branch Code (External ID)` → upload `data/branches.csv` → Start Import.
     2. Repeat for **Customers** → Match by `Customer Reference (External ID)` → upload `data/customers.csv`.
     3. **Repeat the import once** with the exact same CSV to verify **0 duplicate records** are created (upsert updates existing rows).
   - **[SCREENSHOT – B.5]:**
     - *Setup:* **Setup → Bulk Data Load Jobs** (or Import Result screen showing `Records Processed: 8 / 12`, `Records Failed: 0`).
     - *Working result:* `Branches` and `Customers` list views displaying the imported fictional records.
6. **B.6 Duplicate and storage management:**
   - *UI step:* **Setup → Matching Rules → New Rule** on `Customer` (`Customer_Ref_Matching_Rule`, `Customer Reference` Exact Match) → **Activate**. Then **Setup → Duplicate Rules → New Rule** on `Customer` (`Block_Duplicate_Customer_Ref`, Action on Create/Edit: `Block`, Alert text: `"A Customer with this Reference ID already exists."`) → **Activate**.
   - **[SCREENSHOT – B.6]:**
     - *Setup:* Active Duplicate Rule + **Setup → Storage Usage** page.
     - *Working result:* Attempting to create a second `Customer` with `CUST-1001` showing the duplicate block alert.

---

## Epic C: Multi-tier Security Model

1. **C.1 User management:**
   - *UI step:* **Setup → Users → New User** and create:
     1. `Branch Service Agent` (Test User A) — Profile: `Standard Platform User`, Role: `Branch Service Agent`, Licence: `Salesforce Platform`.
     2. `Branch Supervisor` (Test User B) — Profile: `Standard Platform User`, Role: `Branch Supervisor`, Licence: `Salesforce Platform`.
     3. `Service Operations Manager` (Test User C) — Profile: `Standard User`, Role: `Service Operations Manager`, Licence: `Salesforce`.
   - **[SCREENSHOT – C.1]:** **Setup → Users** list showing all 4 active users with their Roles, Profiles, and Licences.
2. **C.2 Profiles and permission sets:**
   - Deployed: `Branch_Service_Agent_PS`, `Branch_Supervisor_PS`, `Service_Operations_Manager_PS`.
   - *UI step:* Open each Permission Set → **Manage Assignments** → assign to Test User A, B, and C respectively. (Also enable **Login Access Policies** → *"Administrators Can Log in as Any User"* if not already enabled).
   - **[SCREENSHOT – C.2]:**
     - *Setup:* Permission Set **Object Settings** / **Manage Assignments** screen.
     - *Working result:* Assigned user successfully opening the `Branch Service Request Tracking` app.
3. **C.3 Field-level security:**
   - `Internal_Escalation_Notes__c` is hidden from `Branch_Service_Agent_PS`, Read/Edit for `Branch_Supervisor_PS`, Read-Only for `Service_Operations_Manager_PS`.
   - *Important:* Also ensure `Standard Platform User` / `Standard User` base profile does NOT grant access to `Internal_Escalation_Notes__c`! Go to **Setup → Object Manager → Service Request → Fields & Relationships → Internal Escalation Notes → Set Field-Level Security** and uncheck `Visible` for `Standard Platform User` and `Standard User` (keep `System Administrator` checked).
   - **[SCREENSHOT – C.3]:**
     - *Setup:* **Set Field-Level Security** table for `Internal_Escalation_Notes__c` (and Permission Set field permissions).
     - *Working result:* Side-by-side comparison showing `Internal Escalation Notes` visible to Supervisor but absent for Agent.
4. **C.4 OWD and role hierarchy:**
   - *UI step (Role Hierarchy):* **Setup → Roles → Set Up Roles**: create `Service Operations Manager` → underneath it `Branch Supervisor` → underneath it `Branch Service Agent`. Assign each test user to their matching role.
   - *UI step (OWD):* **Setup → Sharing Settings** → verify `Service Request` is `Private` (`Grant Access Using Hierarchies` checked) and `Branch` & `Customer` are `Public Read Only`.
   - **[SCREENSHOT – C.4]:**
     - *Setup:* **Sharing Settings** OWD table + **Role Hierarchy** tree.
     - *Working result:* Supervisor can view records owned by Agent via Role Hierarchy.
5. **C.5 Sharing rules and teams:**
   - *UI step:* **Setup → Public Groups** → create `Branch_Supervisors_Group` (add Test User B). In **Setup → Sharing Settings → Service Request Sharing Rules → New**:
     - Rule Name: `Share_Queue_And_High_Priority_With_Supervisors`
     - Criteria: `Priority equals High,Critical` → Share with `Branch_Supervisors_Group` → Access: `Read/Write`.
     - Create a second Owner-based rule (if desired): `Owned by Queue: Branch Service Queue` → Share with `Role: Branch Service Agent` (Read/Write) so agents can pick up queue requests!
   - **[SCREENSHOT – C.5]:**
     - *Setup:* **Service Request Sharing Rules** section in Sharing Settings.
     - *Working result:* Agent viewing and claiming a request from `Branch Service Queue`.
6. **C.6 Field history tracking:**
   - Already enabled in metadata (`Status__c`, `Priority__c`, `Due_Date__c`, `Request_Category__c`).
   - *UI check:* **Setup → Object Manager → Service Request → Fields & Relationships → Set History Tracking** → also check **Owner** and Save. Ensure `Service Request History` related list is on the Page Layout.
   - **[SCREENSHOT – C.6]:**
     - *Setup:* **Set History Tracking** configuration page.
     - *Working result:* Edit `Status__c` or `Priority__c` on a test record and capture the **Service Request History** related list showing Old Value → New Value.
7. **C.7 Security proof:**
   - *UI step:* Create one `Service_Request__c` owned by `System Administrator` with `Priority = Low` and text in `Internal_Escalation_Notes__c`.
   - Use **Setup → Users → Login** as **Branch Service Agent (Test User A)**:
     1. Confirm the Admin-owned private `Low` request does NOT appear in the Agent's view (or gives insufficient privileges if opened by URL).
     2. Open an Agent-owned request and confirm `Internal Escalation Notes` is NOT visible.
   - **[SCREENSHOT – C.7]:** Screenshot logged in as `Branch Service Agent` showing restricted visibility (missing private record & missing `Internal Escalation Notes` field).

---

## Epic D: Business Logic Automation, Declarative

1. **D.1 Validation rules:**
   - Deployed: `Require_Resolution_Notes_On_Close`, `Due_Date_Not_Before_Opened_Date`, `Require_Description_On_Request` (all supporting `$Permission.Bypass_SR_Validation`).
   - **[SCREENSHOT – D.1]:**
     - *Setup:* **Object Manager → Service Request → Validation Rules** showing all 3 active rules and formula view.
     - *Working result:* Attempting to change `Status` to `Closed` with blank `Resolution Notes` showing the red inline error message.
2. **D.2 Record-triggered flows:**
   - *UI step:* **Setup → Flows → New Flow → Record-Triggered Flow**:
     - Object: `Service Request`, Trigger: *A record is updated* (or *created or updated*), Condition: `Status__c Equals Waiting for Customer` (or `Is_Overdue_Flag__c Equals True`), Optimize for: **Actions and Related Records** (After-Save).
     - Add a **Decision** (*Check Request Category / Escalation*) → **Create Records** (`Task`: Subject `Customer Follow-Up Required`, `WhatId = {!$Record.Id}`, `OwnerId = {!$Record.CreatedById}`, `ActivityDate = {!$Flow.CurrentDate}`).
     - Connect a **Fault Path** from Create Records to a **Send Custom Error / Email Alert** or **Create Chatter Post** element.
     - Save as `SR_After_Save_FollowUp_Flow` and **Activate**.
   - *(Note: Queue routing & High/Critical Task creation are handled in bulkified Apex via Custom Metadata in Epic E; keeping the Flow for `Waiting for Customer` follow-up tasks demonstrates declarative After-Save Flow + Fault Path cleanly without conflicting with the Apex Trigger!)*
   - **[SCREENSHOT – D.2]:**
     - *Setup:* Flow Builder canvas showing Trigger, Decision, Create Records, and Fault Path.
     - *Working result:* A Service Request moved to `Waiting for Customer` with the auto-created Follow-Up `Task` in the Activity timeline.
3. **D.3 Screen Flow:**
   - *UI step:* **Setup → Flows → New Flow → Screen Flow** (`Guided_Service_Request_Intake`):
     1. **Screen 1 (`Request_Intake_Screen`):** Add Lookup (`Customer__c`), Lookup (`Branch__c`), Picklists (`Request_Category__c`, `Priority__c`), Date (`Due_Date__c`), Long Text Area (`Description__c`). Add Component Validation on `Due_Date__c`: `{!Due_Date} >= {!$Flow.CurrentDate}`.
     2. **Create Records (`Create_SR_Record`):** Object `Service_Request__c`, map all inputs, store created ID in `{!varCreatedRequestId}`.
     3. **Get Records (`Get_Created_SR`):** Fetch `Name` (`Request Number`) where `Id = {!varCreatedRequestId}`.
     4. **Screen 2 (`Confirmation_Screen`):** Display Text: `"Service Request {!Get_Created_SR.Name} has been created and routed automatically."`
     5. Save & **Activate**. Add the Flow component to the **Branch Service Request Tracking** Home Page or Utility Bar (`New Service Request` Flow)!
   - **[SCREENSHOT – D.3]:**
     - *Setup:* Screen Flow canvas in Flow Builder.
     - *Working result:* Running the guided intake form in the Lightning App and capturing the Confirmation Screen with the generated `SR-XXXX` number.
4. **D.4 Scheduled Flow / scheduled path:**
   - *UI step:* **Setup → Flows → New Flow → Schedule-Triggered Flow** (`SR_Daily_Overdue_Check`):
     - Schedule: Start Today, `08:00 AM`, Frequency: **Daily**.
     - Object: `Service Request`, Condition: `Status__c Does Not Equal Closed` AND `Is_Overdue_Flag__c Equals False`.
     - Add **Decision**: `{!$Record.Due_Date__c} < {!$Flow.CurrentDate}` → **Update Triggering Record** (`Is_Overdue_Flag__c = True`).
     - Save & **Activate**.
   - **[SCREENSHOT – D.4]:**
     - *Setup:* Schedule-Triggered Flow Start node & canvas (and **Setup → Scheduled Jobs**).
     - *Working result:* Flow Debug run (or Batch run) updating `Is_Overdue_Flag__c = True` on an overdue test record.
5. **D.5 Approval process:**
   - *UI step:* **Setup → Approval Processes** → Manage Approval Processes For: `Service Request` → **Create New Approval Process → Use Jump Start Wizard**:
     - Name: `Critical_Priority_Approval`
     - Entry Criteria: `Service Request: Priority EQUALS Critical`
     - Approver: Manually chosen or `Branch Supervisor` test user (`User: Test Supervisor`)
     - Save → **View Approval Process Detail Page** → Edit **Final Approval Actions**: add Field Update setting `Internal_Escalation_Notes__c` or `Status__c = In Progress`; **Final Rejection Actions**: unlock record and set `Status__c = Waiting for Customer`. **Activate**.
   - **[SCREENSHOT – D.5]:**
     - *Setup:* Active Approval Process detail page showing Entry Criteria, Approver, and Actions.
     - *Working result:* Submitting a `Critical` request via **Submit for Approval** and viewing the pending Approval History related list.
6. **D.6 Bulk test:**
   - *Step:* Open **Developer Console → Debug → Open Execute Anonymous Window** and run:
     ```apex
     Branch__c b = [SELECT Id FROM Branch__c LIMIT 1];
     Customer__c c = [SELECT Id FROM Customer__c LIMIT 1];
     List<Service_Request__c> bulkReqs = new List<Service_Request__c>();
     for (Integer i = 1; i <= 200; i++) {
         bulkReqs.add(new Service_Request__c(
             Customer__c = c.Id,
             Branch__c = b.Id,
             Request_Category__c = (Math.mod(i, 2) == 0) ? 'Debit Card Issue' : 'Contact Update',
             Priority__c = 'Medium',
             Status__c = 'New',
             Description__c = 'Bulk UAT test record #' + i,
             Opened_Date__c = Date.today()
         ));
     }
     insert bulkReqs;
     System.debug('Inserted bulk count: ' + bulkReqs.size());
     ```
   - *(Tip: Delete those 200 test records afterward if you want clean charts in Epic H, or keep a clean subset!)*
   - **[SCREENSHOT – D.6]:**
     - *Setup:* Debug Log execution showing `Inserted bulk count: 200` and `Number of SOQL queries: ... out of 100` / `Number of DML statements: ... out of 150` with **0 errors**.
     - *Working result:* `Service Requests` list view / SOQL query result confirming 200 records routed cleanly.

---

## Epic E: Apex Programming and Platform Fundamentals

All classes, triggers, and Custom Metadata are deployed in `force-app/main/default/`.

1. **E.1 Object-oriented design:** `IServiceRequestRouter.cls` + `ServiceRequestRoutingService.cls`.
   - **[SCREENSHOT – E.1]:** Code view in VS Code / Setup Apex Classes + brief execution result.
2. **E.2 Custom metadata/settings:** `Service_Request_Routing__mdt` + 6 metadata records (`Debit_Card_Issue`, `Contact_Update`, `Account_Statement`, `Account_Services`, `Cheque_Book`, `Digital_Banking`).
   - **[SCREENSHOT – E.2]:**
     - *Setup:* **Setup → Custom Metadata Types → Service Request Routing → Manage Service Request Routings** showing the 6 rows.
     - *Working result:* Newly created `Debit Card Issue` record receiving `Due_Date__c = Opened_Date__c + 2` and `Owner = Card Operations Queue`.
3. **E.3 Trigger and handler:** `ServiceRequestTrigger.trigger` + `ServiceRequestTriggerHandler.cls`.
   - **[SCREENSHOT – E.3]:**
     - *Setup:* **Setup → Apex Triggers → ServiceRequestTrigger** (Active) & Handler class.
     - *Working result:* Created `High`/`Critical` request showing auto-generated follow-up `Task`.
4. **E.4 SOQL:** `ServiceRequestSelector.cls` (relationship query + `GROUP BY` aggregate queries with bind variables).
   - *Run in Developer Console Query Editor:*
     `SELECT Name, Customer__r.Name, Branch__r.Name, Status__c FROM Service_Request__c LIMIT 10`
     and `SELECT Status__c, COUNT(Id) FROM Service_Request__c GROUP BY Status__c`
   - **[SCREENSHOT – E.4]:** Developer Console Query Editor showing both queries and live returned rows.
5. **E.5 Asynchronous Apex:** `OverdueServiceRequestBatch.cls` (`Database.Batchable` + `Schedulable`).
   - *Run in Execute Anonymous:* `Database.executeBatch(new OverdueServiceRequestBatch(), 200);`
   - **[SCREENSHOT – E.5]:**
     - *Setup:* **Setup → Apex Jobs** showing `OverdueServiceRequestBatch` status `Completed` with `Total Batches` and `0 Failures`.
     - *Working result:* Overdue test record showing `Overdue Flagged = true` and reminder Task created.
6. **E.6 Governor limits:**
   - **[SCREENSHOT – E.6]:** Developer Console Debug Log `LIMIT_USAGE_FOR_NS` summary from the 200-record run showing low SOQL/DML counts (e.g., 2/100 SOQL, 1/150 DML).
7. **E.7 UML class diagram:**
   - **[SCREENSHOT – E.7]:** Render the Mermaid UML Class Diagram from `README.md` (on GitHub or Mermaid Live Editor) and screenshot/insert it.

---

## Epic F: Testing and Analytical Problem Solving

1. **F.1 Test data factory and test classes:** `TestDataFactory`, `ServiceRequestTriggerHandlerTest`, `ServiceRequestControllerTest`, `OverdueServiceRequestBatchTest`.
   - **[SCREENSHOT – F.1]:** **Setup → Apex Classes** / VS Code showing the test classes.
2. **F.2 Test results and code coverage:**
   - Run:
     ```bash
     sf apex run test -n ServiceRequestTriggerHandlerTest -n ServiceRequestControllerTest -n OverdueServiceRequestBatchTest --code-coverage --result-format human -o mnb-dev
     ```
     (Or in Developer Console: **Test → Run All**).
   - **[SCREENSHOT – F.2]:** Developer Console **Tests** tab + **Overall Code Coverage** panel (and/or CLI output) showing all tests passing and exact % per class.
   - **[SCREENSHOT – Apex Test Execution (Page 12)]:** Same coverage summary screenshot placed in Section 5.
3. **F.3 Debug logs and Flow debug:**
   - *UI step:* **Setup → Debug Logs → New** (User: your admin user, Debug Level: `SFDC_DevConsole`). Also open `SR_After_Save_FollowUp_Flow` in Flow Builder → click **Debug** and run on a test record.
   - **[SCREENSHOT – F.3]:** Setup Debug Logs list / opened log + Flow Builder Debug details panel on the right.
4. **F.4 Root-cause analysis:**
   - Document a real defect caught/prevented during development (for example, `FIELD_INTEGRITY_EXCEPTION` when assigning `Task.OwnerId` to a Queue `00G` ID instead of a User `005` ID during priority follow-up Task creation, or `MIXED_DML_OPERATION` in `TestDataFactory` when inserting `User` + `Service_Request__c`).
   - **[SCREENSHOT – F.4]:** Screenshot of the diagnostic log/test assertion verifying the fix.

---

## Epic G: Web UI, Lightning Web Components and MVC

Deployed LWC: `force-app/main/default/lwc/serviceRequestSummary`.

1. **G.1 Component overview:** Placed on the **Branch Service Request Tracking** App Home Page.
   - **[SCREENSHOT – G.1]:** App Home Page showing the rendered `Branch Service Request Summary` LWC card with KPI counters and table.
2. **G.2 JavaScript, HTML and CSS:**
   - **[SCREENSHOT – G.2]:** VS Code view of `serviceRequestSummary.js`, `.html`, `.css`, and `ServiceRequestController.cls`.
3. **G.3 Loading, empty and error states:**
   - *How to capture Empty state:* Select a status filter (e.g., `Waiting for Customer`) when no records have that status → shows `"No Service Requests Found"`.
   - *How to capture Error state:* Click **Close** on an open request and click **Confirm Close** with blank Resolution Notes → shows Validation Error toast!
   - **[SCREENSHOT – G.3]:** Screenshot of the Empty State message (and/or spinner/error banner).
4. **G.4 Action, toast and refresh:**
   - Click **Start** on an `Assigned` request → capture the green `"Status Updated"` toast notification and refreshed table row (`In Progress`).
   - **[SCREENSHOT – G.4]:** LWC showing the green `ShowToastEvent` banner and updated KPI/table row.
5. **G.5 MVC mapping:**
   - Document: **Model** (`Service_Request__c`, `ServiceRequestSelector`), **View** (`serviceRequestSummary.html/.css`), **Controller** (`serviceRequestSummary.js`, `ServiceRequestController.cls`).
   - **[SCREENSHOT – G.5]:** Component architecture / VS Code bundle folder alongside the live rendered UI.

---

## Epic H: Custom Reporting and Analytics

1. **H.1 Report types and reports:**
   - *UI step:* Open **Reports → New Folder** (`Meridian Service Operations Reports`). Create 4 reports on `Service Requests` (or `Service Requests with Branch` / `Customer`):
     1. `Open Requests by Branch`: Summary report, Filter `Status not equal to Closed`, Group Rows by `Branch`.
     2. `Requests by Status`: Summary report, Group Rows by `Status`, add Bar/Donut Chart.
     3. `Overdue Requests`: Summary report, Filter `Is Overdue equals True`, Group Rows by `Branch` (or `Owner`).
     4. `Completed Requests by Category`: Matrix/Summary report, Filter `Status equals Closed`, Group Rows by `Request Category` & Columns by `Priority`.
   - **[SCREENSHOT – H.1]:** Report Builder + saved report output showing totals and groupings.
2. **H.2 Report features and sharing:**
   - *UI step:* In `Open Requests by Branch`:
     - Add a **Bucket Column** (`Age Bucket` on `Days Open`: `0–2 Days`, `3–5 Days`, `6+ Days`).
     - Add a **Summary Formula** (`Overdue Count` or `Avg Days Open`).
     - On `Meridian Service Operations Reports` folder → **Share** → share with `Service Operations Manager` (Manage/View) and `Branch Supervisor` (View).
     - Click **Subscribe** on `Overdue Requests` for a weekly/daily supervisor summary.
   - **[SCREENSHOT – H.2]:** Folder Sharing modal + Bucket Column / Subscribe screen.
3. **H.3 Dashboard:**
   - *UI step:* **Dashboards → New Dashboard** (`Service Operations Dashboard` in a shared folder `Meridian Operations Dashboards`):
     1. `Open Requests by Status` (Donut Chart)
     2. `Requests by Category` (Horizontal Bar Chart)
     3. `Overdue Requests by Branch` (Vertical Column Chart)
     4. `Completed Requests Over Time` (Line Chart grouped by `Closed Date` by Week)
   - **[SCREENSHOT – H.3]:** Full `Service Operations Dashboard` showing all 4 components.
4. **H.4 Dynamic dashboard:**
   - *UI step:* Edit `Service Operations Dashboard` → Gear icon (**Properties**) → **View Dashboard As**: select **`The dashboard viewer`** (Dynamic Dashboard) → Save.
   - View the dashboard as **Service Operations Manager** (sees all branches/records) vs **Branch Service Agent** (Login As Test User A — sees only Agent's assigned/shared records).
   - **[SCREENSHOT – H.4]:** Two side-by-side screenshots showing the Dynamic Dashboard counts as Manager vs Agent.

---

## Epic I: Documentation, Presentation and Communication

1. **I.1 Solution design document:** Complete all placeholders in your Google Doc (`Figure 3-1` through `Appendix E`).
   - **[SCREENSHOT – I.1]:** Completed Google Doc outline / ERD + Security Matrix page.
2. **I.2 Git repository and README:**
   - Initialize/push to `https://github.com/jayaram-296/Branch-Service-Request-Tracking.git`:
     ```bash
     git init
     git remote add origin https://github.com/jayaram-296/Branch-Service-Request-Tracking.git
     git add .
     git commit -m "Implement Branch Service Request Tracking CRM (Epics A-I)"
     git push -u origin main
     ```
   - **[SCREENSHOT – I.2]:** GitHub repository homepage showing `force-app/`, `data/`, `docs/`, and rendered `README.md`.
3. **I.3 Demo video:**
   - Record an unlisted walkthrough covering:
     1. Intro & App Overview (`Branch Service Request Tracking`)
     2. Guided Screen Flow Intake (`SR-XXXX` creation) & automatic Queue/SLA routing
     3. Validation Rules (`T-02`, `T-03`) & LWC quick actions (`serviceRequestSummary`)
     4. Security Proof (Login As `Branch Service Agent` hiding `Internal Escalation Notes` & private records)
     5. Reports & Dynamic Dashboard (`Manager` vs `Agent`)
     6. Apex Test Coverage & Debug Log highlights
   - **[SCREENSHOT – I.3]:** Upload video to YouTube (Unlisted) / Google Drive and screenshot the uploaded video/folder link.
4. **I.4 Technical questions (ready-to-use concise answers for your Doc):**
   - **Multi-tenancy & governor limits:** Salesforce runs multiple customers on shared infrastructure, enforcing per-transaction limits (100 sync / 200 async SOQL queries, 150 DML statements, 10,000 DML rows, 10s CPU time). Our Apex trigger handler and `ServiceRequestRoutingService` query Custom Metadata via `getAll()` (0 SOQL) and Queues once per batch, performing zero SOQL or DML inside `for` loops, while `OverdueServiceRequestBatch` processes large volumes in chunks of 200.
   - **Object relationships:** `Service_Request__c` uses **Lookup** relationships to `Branch__c` and `Customer__c` rather than Master-Detail so branches and customers maintain independent ownership and delete protection (`Restrict`), while `Service_Request__c` uses `OwnerId` (supporting both Users and Queues) and `Private` OWD.
   - **Flow vs Apex:** Declarative Flows handle UI-driven guided intake (`Guided_Service_Request_Intake`), simple field-triggered follow-ups (`SR_After_Save_FollowUp_Flow`), and scheduled checks, whereas Apex (`ServiceRequestTriggerHandler` + `ServiceRequestRoutingService`) handles configurable Custom Metadata routing (`Service_Request_Routing__mdt`), SLA date math, bulkified 200-record processing, Batch Apex, and LWC data aggregation (`ServiceRequestController`).
   - **Security layers:** 4-layer defense: (1) Profile/Permission Sets (`Branch_Service_Agent_PS`, `Branch_Supervisor_PS`, `Service_Operations_Manager_PS`) for Object/App/Apex access; (2) Field-Level Security hiding `Internal_Escalation_Notes__c` from agents; (3) OWD `Private` on `Service_Request__c` + 3-tier Role Hierarchy; (4) Criteria/Owner Sharing Rules for supervisor escalation & queue access.
   - **Defect fixed during testing:** During high-priority Task creation in `ServiceRequestTriggerHandler`, assigning `Task.OwnerId` directly to a Queue-owned `Service_Request__c.OwnerId` (`00G...`) would fail with `FIELD_INTEGRITY_EXCEPTION` because Salesforce Tasks require a User owner (`005...`). Fixed by checking the `005` prefix and falling back to `req.CreatedById`, verified by `ServiceRequestTriggerHandlerTest`.

---

## Section 5: Testing Checklist (T-01 to T-10)

For each test below, capture **1 Input screenshot** (`T-0X input`) and **1 Output screenshot** (`T-0X output`):

| Test ID | How to Execute | Expected Output to Capture |
|---|---|---|
| **T-01** | Open `Service Requests → New` (or Guided Screen Flow), pick `Aarav Sharma` & `Visakhapatnam Main`, Category `Debit Card Issue`, Priority `High`, Description `"Card blocked at ATM"` | Saved `SR-0001` with `Owner = Card Operations Queue`, `Status = Assigned`, `Due Date = Today + 2`, and Priority Follow-Up Task |
| **T-02** | Click `New`, leave `Description` (or `Customer`) blank and click `Save` | Save blocked with inline error `"Please enter a Description explaining the customer service request."` |
| **T-03** | Open `SR-0001`, change `Status` to `Closed` while `Resolution Notes` is blank, click `Save` | Blocked with `"Resolution Notes are required before closing a Service Request."` |
| **T-04** | Create one `Debit Card Issue` and one `Contact Update` request with `Status = New` | Routed to `Card Operations Queue` (2-day SLA) and `Branch Service Queue` (3-day SLA) respectively |
| **T-05** | Create a request with `Opened Date = 5 days ago` and `Due Date = 2 days ago`, then run `OverdueServiceRequestBatch` | `Is Overdue` formula = `true`, `Overdue Flagged = true`, appears in `Overdue Requests` report & LWC `OVERDUE` badge |
| **T-06** | Login As `Branch Service Agent` (Test User A) and try to view an Admin-owned private `Low` request vs Queue-shared request | Private request hidden/blocked; `Internal Escalation Notes` field not visible |
| **T-07** | Login As `Branch Supervisor` (Test User B) | Sees agent/team requests via Role Hierarchy + `High/Critical` sharing rule, and can edit `Internal Escalation Notes` |
| **T-08** | Open `Meridian Service Operations Reports` and `Service Operations Dashboard` | Report groupings & dashboard charts match actual record counts |
| **T-09** | Run the 200-record Anonymous Apex script (Epic D.6) | 200 records inserted & routed with 0 governor limit or automation errors |
| **T-10** | Run all 3 Apex test classes in Developer Console / `sf apex run test` | All tests pass; record exact actual coverage % per class |
