# Advanced Apex Practice Patterns

These examples are design exercises. Deploy and test them in a Developer Edition org before relying on them.

## 1. Batch Apex

`LeadFollowUpReminderBatch` demonstrates a batch that finds old Leads still in the New status and publishes a Platform Event for each matching record. It does not send email or change Lead data.

Run from Execute Anonymous:

```apex
Database.executeBatch(new LeadFollowUpReminderBatch(), 100);
```

## 2. Platform Events

The project defines a custom Platform Event named `Lead_Follow_Up_Alert__e` with fields:
- `Lead_Id__c` (Text 18)
- `Lead_Name__c` (Text 255)
- `Reason__c` (Text 255)

The batch publishes this event. A production project should add an event subscriber (Apex trigger or Flow), retry/error handling, monitoring, and an explicit event replay strategy where needed.

## 3. Pagination and Jest

Suggested next work:
- Replace the 100-row query with keyset pagination using an indexed, stable sort key.
- Add tests for users without Lead read/update access.
- Add Jest tests for initial loading, search, empty state, toast behavior, and row actions.
