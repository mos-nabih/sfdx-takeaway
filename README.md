# SFDX Leave Management App

## Abstract Application Architecture

This application is build declaratively as well as a programmatically.

The following things are good to have:

- [Trigger Framework](https://github.com/krigi/Lightweight-Trigger-Framework) (implemented).
- Persistent logger object for error handling (not implemented).
- PMD static code analysis (not implemented).

The point of enty for the user is an app with the following:

- `Leave_Managment` -> an app that is the point of entry for user.
- `applyForLeave` -> LWC to create a record of `ApplicationForLeave__c`.
- `ApplicationForLeaveTrigger` -> a trigger to handle validations and submit a record for approval.
- `ApplicationForLeave__c.Application_For_Leave_Request` -> an approval process to handle the approval steps and notify the user via email about the approval or rejection.

- `approvedLeavesExport` -> LWC to redirect to a visual force PDF page.
- `YearlyApprovedApplicationsForLeave` -> a visualforce page to handle the pdf rendering.
- `ApplicationForLeaveController` -> a visualforce page controller to get a list of records for the PDF.

## Demo

Imagine we have a user called John doe, he wants to apply for a leave or export his approved leaves!

### Step 1: He goes to the app...

![app](docs/img/app.png)

### Step 2: Request 5 days off... (notice also the export functionality)

![lwc](docs/img/lwc.png)

### Step 3: Anyone in the approval managers queue gets notified via email...

![approver notification](docs/img/approver_notification.png)

### Step 4: An approval manager can review the application for leave...

![request pending](docs/img/request_pending.png)

### Step 5.a: If the request is approved by the approval manager...

![approved request](docs/img/request_approved.png)

### Step 6.a: John Doe gets notified via email about the approval...

![approved notification](docs/img/approved_notification.png)

### Step 5.b: If the request is NOT approved by the approval manager...

![rejected request](docs/img/request_rejected.png)

### Step 6.b: John Doe gets notified via email about the rejection...

![rejected notification](docs/img/rejected_notification.png)

### Step 7: Finally John Doe can export a list of all approved leaves for the past year... (this is just test data)

![pdf export](docs/img/approved_leaves_pdf.png)
