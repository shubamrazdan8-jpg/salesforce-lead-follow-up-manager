# Advanced Apex and LWC Practice Patterns

These examples are learning exercises. Deploy them to a Developer Edition org or sandbox and run the tests before relying on them.

## 1. Server-side keyset pagination

`LeadFollowUpController.getLeadsPage` returns a page of up to 25 Leads by default (maximum 100). It sorts by `CreatedDate DESC, Id DESC` and returns a cursor made of the last row's CreatedDate and Id. The next request uses that cursor to continue after the last displayed row.

This avoids using a large OFFSET for deep pages. The stable Id tie-breaker prevents records with equal CreatedDate values from being skipped or repeated during paging. Records can still move in or out of a search result while a user is paging if their data changes.

## 2. Batch Apex and Platform Events

`LeadFollowUpReminderBatch` finds Leads with Status = New and LastModifiedDate at least seven days old. For each Lead in its scope, it publishes a `Lead_Follow_Up_Alert__e` event. It does not update the Lead or send an email.

Run from Execute Anonymous:

```apex
Database.executeBatch(new LeadFollowUpReminderBatch(), 100);
```

The custom Platform Event has these fields:
- `Lead_Id__c` — Text (18)
- `Lead_Name__c` — Text (255)
- `Reason__c` — Text (255)

The event is published after commit. For a production solution, add a Flow or Apex subscriber, delivery monitoring, retry/error handling, and an explicit plan for replay and duplicate handling.

## 3. Tests and CI

Apex tests:
```bash
sf apex run test --target-org practice-org --class-names LeadFollowUpControllerTest,LeadFollowUpReminderBatchTest --result-format human --code-coverage
```

LWC Jest tests:
```bash
npm install
npm run test:lwc
```

The Jest suite covers initial loading, search changes, loading an additional page, and the Qualified row action. A GitHub Actions workflow runs these Jest tests on pushes and pull requests.

Extend the suite with failure states, empty search results, and rapid search changes. Extend Apex tests with users who lack Lead read or update permissions.

## 4. Further exercises

- Add Lead Status and Rating filters while keeping filters server-side.
- Add permission sets and negative security tests.
- Add an event subscriber and a test for its behavior.
- Add a scheduled Apex class to run the batch daily.
- Add retry handling for individual Platform Event publish failures.
