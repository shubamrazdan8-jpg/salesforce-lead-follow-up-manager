# Salesforce Lead Follow-up Manager

A hands-on Salesforce DX practice project built with Apex and Lightning Web Components (LWC). It uses synthetic sample records only; it contains no employer code or customer data.

## Features

- Search Leads by name, company, or email.
- Display results in an LWC datatable with server-side keyset pagination.
- Update a Lead to Qualified.
- Use a sharing-aware Apex controller, user-mode SOQL, and user-mode DML.
- Apex tests for search, pagination, input validation, and status updates.
- Batch Apex that publishes a custom Platform Event for stale Leads.
- Jest tests for initial load, search, pagination, and the status update action.
- GitHub Actions workflow to run the LWC Jest suite on pushes and pull requests.

## Prerequisites

- Salesforce CLI (`sf`)
- A Salesforce Developer Edition org or Trailhead Playground
- Node.js LTS and npm for Jest tests
- Standard Lead object access

## Deploy to a Salesforce org

```bash
sf org login web --alias practice-org
sf project deploy start --target-org practice-org
```

In Lightning App Builder, add **Lead Follow-up Manager** to a Home Page or App Page and activate the page.

Run Apex tests:

```bash
sf apex run test --target-org practice-org --class-names LeadFollowUpControllerTest,LeadFollowUpReminderBatchTest --result-format human --code-coverage
```

## Run LWC Jest tests

```bash
npm install
npm run test:lwc
```

To watch tests while developing:

```bash
npm run test:lwc:watch
```

## Run the Batch Apex example

After deploying the custom Platform Event and Apex classes, run from Execute Anonymous:

```apex
Database.executeBatch(new LeadFollowUpReminderBatch(), 100);
```

The batch publishes an alert event for Leads with Status = New that have not been modified for at least seven days. It does not update Leads or send emails.

See [docs/advanced-patterns.md](docs/advanced-patterns.md) for how pagination, Batch Apex, Platform Events, and tests work.

## Project structure

```
force-app/main/default/
  classes/
  lwc/leadFollowUpManager/
    __tests__/
  objects/Lead_Follow_Up_Alert__e/
.github/workflows/
docs/
package.json
sfdx-project.json
```

## Security and limitations

This is a learning project, not production-ready software. The controller uses user-mode operations, but the project has not been tested against a live org or reviewed for every org-specific permission and validation rule. Test with users who have different object, field, and record access. Do not add real personal data, credentials, tokens, or employer code.
