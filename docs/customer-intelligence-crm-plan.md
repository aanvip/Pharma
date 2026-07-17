# Customer Intelligence CRM rollout

## Phase 1: Data foundation

- Segment CRM companies into:
  - Existing customer database
  - Indonesia company universe
  - Target prospects
- Support multiple contact people per company, including designation, department, email, phone, WhatsApp and LinkedIn URL.
- Store structured customer meetings, notes, next steps and follow-up dates.
- Queue provider-neutral enrichment requests without exposing API credentials to the browser.

## Phase 2: Customer 360 interface

The customer profile should combine:

- Company details and classification
- All contact people
- Enquiries and quoted products
- Purchase and sales orders
- Meetings, notes and follow-ups
- Activity history
- Pricing history
- Enrichment status and review workflow

## Phase 3: Dashboard navigation

Add role-aware quick links for:

- CRM / Customer 360
- Procurement / Purchase Orders
- Pricing Dashboard
- Meetings and follow-ups
- Target customer research

## Phase 4: Enrichment integration

Run enrichment through a Supabase Edge Function or other server-side endpoint. Store Apollo and other provider credentials in server-side secrets only. LinkedIn data should be obtained through approved APIs or user-supplied profile links; the application should not scrape LinkedIn pages.

## Deployment notes

1. Review and merge the feature branch.
2. Apply the new Supabase migration.
3. Configure provider credentials in server-side secrets when enrichment is enabled.
4. Add the Customer 360 UI and enrichment worker in follow-up commits.
