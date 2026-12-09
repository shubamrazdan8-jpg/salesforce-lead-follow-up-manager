# Salesforce Lead Follow-up Manager

A hands-on Salesforce DX learning project built with Apex and Lightning Web Components (LWC). It is designed for practice and portfolio demonstration; it contains only synthetic demo data and no employer code or customer data.

## Features

- Search Leads by name, company, or email.
- Display Leads in an LWC datatable.
- Update a Lead to Qualified.
- Apex controller uses sharing-aware access, user-mode SOQL and user-mode DML.
- Test class covers search and status updates.
- Follow-on learning examples: Batch Apex and Platform Events (see `docs/advanced-patterns.md`).

## Prerequisites

- Salesforce CLI (`sf`)
- A Salesforce Developer Edition org or Trailhead Playground
- Standard Lead object access

## Deploy

```bash
sf org login web --alias practice-org
sf project deploy start --target-org practice-org
```

In Lightning App Builder, add **Lead Follow-up Manager** to a Home Page or App Page and activate the page.

## Run Apex tests

```bash
sf apex run test --target-org practice-org --class-names LeadFollowUpControllerTest --result-format human --code-coverage
```

## Project layout

```
force-app/main/default/
  classes/
  lwc/leadFollowUpManager/
  objects/Lead_Follow_Up_Alert__e/
docs/
```

## Security notes

This project demonstrates a few Salesforce security patterns, but it is not a complete production security review. Test with users who have different object, field, and record access. Do not add real personal data, credentials, tokens, or employer code.

## Next practice tasks

1. Add server-side pagination and Lead Status filters.
2. Add an LWC Jest test for search and row actions.
3. Add a scheduled batch job and verify its behavior in a sandbox.
4. Add a subscriber for the demo Platform Event.
5. Add permission sets and negative security tests.
