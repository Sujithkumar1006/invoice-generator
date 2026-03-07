# Project Overview And Phases

## Project Summary

This project is a Rails 7 application for generating export-style sales invoices from structured form input.

The long-term goal is:
- authenticated users log in
- each user works inside one business
- business master data is reused automatically
- users create invoices from structured fields
- invoices are saved and visible later
- invoices can be previewed
- invoices can be exported as PDF and DOCX

The current application is being built phase by phase to avoid mixing:
- authentication
- business data
- invoice persistence
- invoice numbering
- invoice layout/rendering
- file export

## MVP Idea

The MVP is intentionally narrow.

It is based on one invoice format only, not a generic document builder.

### MVP goals

- support one business-scoped invoice workflow
- support one-page invoice data entry
- save invoices in the database
- generate invoice numbers automatically
- allow multiple goods rows per invoice
- later preview the invoice
- later export PDF and DOCX

### MVP non-goals

- no multi-template editor
- no drag-and-drop PDF builder
- no multi-business switching per user
- no public signup flow
- no advanced role system
- no broad document engine yet

## Why The Data Model Looks This Way

The project started with a JSON-style invoice payload, but the invoice structure is now normalized because the invoice format is known and stable enough.

The current design uses:

- `Business` for business master data
- `BankDetail` for banking information
- `Invoice` for all single-value invoice fields
- `InvoiceItem` for repeatable goods rows

This is the right MVP compromise because:
- business data is reused across invoices
- invoice numbering belongs to business
- consignee/notify/shipment values belong to the invoice
- goods are naturally repeatable and should not live in a single text field

## Current Product Flow

Current flow in the app:

1. user logs in with email and password
2. user lands on dashboard
3. dashboard shows business details
4. dashboard lists saved invoices
5. user clicks `Create Invoice`
6. user fills structured invoice fields
7. user fills one or more goods rows
8. invoice number is generated automatically
9. invoice is saved
10. user can open the saved invoice

Current missing steps:

11. preview invoice in final format
12. export PDF
13. export DOCX

## Invoice Numbering Idea

Invoice numbers are generated from business configuration plus invoice date.

Format:

- `business code`
- `series code`
- `sequence`
- `financial year`

Example:

- `SCS-EX-03/25-26`

Meaning:

- `SCS` = business code
- `EX` = export invoice series
- `03` = running invoice serial for that business series
- `25-26` = financial year derived from invoice date

## Current MVP Scope

Already supported:

- email/password login
- one business per user
- business master data
- business bank details
- invoice persistence
- invoice history
- automatic invoice numbering
- structured invoice form
- multiple goods rows
- currency and item rates
- computed line amount and invoice total on show page

Not yet supported:

- visual preview matching the final invoice
- PDF export
- DOCX export

## Why Phase-by-Phase Delivery

This project has several distinct responsibilities:

- auth
- tenancy/business scoping
- business master data
- invoice persistence
- numbering rules
- document input
- repeatable goods rows
- visual layout
- PDF rendering
- DOCX rendering

If these are implemented all at once, the app becomes hard to debug and hard to evolve.

Phase-by-phase delivery makes it easier to:
- verify each layer
- keep migrations sane
- keep data model changes intentional
- avoid building export logic before the invoice structure is stable

## Status Legend

- `Completed`
- `Pending`
- `In Progress`

## Completed Phases

### Phase 0: Foundation Reset
Status: `Completed`

Scope:
- reset to clean Rails scaffolding
- remove earlier invoice/PDF MVP code
- keep the app bootable

Delivered:
- Rails app scaffold restored
- repo cleaned back to baseline before phased build

### Phase 1: Authentication
Status: `Completed`

Scope:
- email/password login only
- protected app area
- logout support

Delivered:
- `User` model with `has_secure_password`
- login route and session handling
- protected root page

### Phase 2: Business Ownership
Status: `Completed`

Scope:
- one user belongs to one business
- business master data
- bank details associated to business

Delivered:
- `Business` model
- `BankDetail` model
- `User belongs_to :business`
- structured business address fields
- bank fields split into a dedicated table
- dashboard top section showing business details

Current business fields:
- name
- address line 1
- address line 2
- city
- state
- pincode
- country
- GST
- IEC
- invoice business code
- invoice series code
- next invoice sequence

Current bank detail fields:
- bank name
- account number
- IFSC code
- branch
- swift code

### Phase 3: Invoice Persistence
Status: `Completed`

Scope:
- persist invoices
- list invoices on dashboard
- create invoice entry point
- show saved invoice

Delivered:
- `Invoice` model
- invoice list on home/dashboard
- create invoice page
- invoice show page
- invoices scoped to business and user

### Phase 4: Invoice Number Generation
Status: `Completed`

Scope:
- generate invoice number server-side
- increment business sequence safely
- derive financial year from invoice date

Delivered:
- format like `SCS-EX-03/25-26`
- sequence increment stored on business
- transactional number generation

### Phase 5: Structured Invoice Form
Status: `Completed`

Scope:
- replace raw JSON entry with structured fields
- collect invoice details section by section
- validate required document data

Delivered:
- header fields
- consignee fields
- notify party fields
- shipment fields
- goods form section

### Phase 5A: Invoice Normalization
Status: `Completed`

Scope:
- move invoice data from JSON structure to real columns
- move goods into separate table

Delivered:
- normalized `Invoice` columns for:
  - buyer order fields
  - consignee fields
  - notify party fields
  - shipment/logistics fields
- `InvoiceItem` model and table

### Phase 5B: Goods, Rates, Currency
Status: `Completed`

Scope:
- support multiple goods rows
- add package/container count per row
- add rate per row
- add invoice currency
- compute item and invoice totals

Delivered:
- multiple `InvoiceItem` rows per invoice
- item fields:
  - package count
  - packaging kind
  - goods description
  - HSN code
  - quantity in MT
  - rate
- invoice currency
- computed line amount and invoice total on show page

### Phase 5C: Consignee Master Data
Status: `Completed`

Scope:
- move consignee and notify party into reusable business-owned master data
- select saved consignee on invoice creation
- preserve invoice snapshot fields for historical document accuracy

Delivered:
- `Consignee` model scoped to `Business`
- notify party fields stored on the same consignee record
- invoice `belongs_to :consignee`
- consignee CRUD screens
- invoice form dropdown for saved consignees
- backfill of existing invoices to linked consignee records

## Current Data Model

### User
Status: `Completed`

Fields:
- email
- password_digest
- business_id

### Business
Status: `Completed`

Fields:
- name
- address_line_1
- address_line_2
- city
- state
- pincode
- country
- gst_number
- iec_number
- invoice_business_code
- invoice_series_code
- next_invoice_sequence

### BankDetail
Status: `Completed`

Fields:
- business_id
- bank_name
- account_number
- ifsc_code
- branch
- swift_code

### Invoice
Status: `Completed`

Fields:
- business_id
- consignee_id
- user_id
- invoice_number
- invoice_date
- currency
- buyer_order_number
- buyer_order_date
- other_references
- consignee_name
- consignee_address_line_1
- consignee_address_line_2
- consignee_city
- consignee_country
- notify_party_name
- notify_party_address_line_1
- notify_party_address_line_2
- notify_party_city
- notify_party_country
- pre_carriage_by
- country_of_origin
- terms_of_delivery
- mode_of_shipment
- payment_terms
- vessel_number
- port_of_loading
- port_of_discharge
- final_destination
- number_of_containers

### Consignee
Status: `Completed`

Fields:
- business_id
- name
- address line 1
- address line 2
- city
- country
- notify party name
- notify party address line 1
- notify party address line 2
- notify party city
- notify party country

### InvoiceItem
Status: `Completed`

Fields:
- invoice_id
- package_count
- packaging_kind
- goods_description
- hsn_code
- quantity_mt
- rate

## Pending Phases

### Phase 6: Invoice Preview
Status: `Pending`

Goal:
- render a preview page that visually matches the target invoice format closely

Planned scope:
- build the one-page invoice layout in HTML
- use normalized `Invoice` and `InvoiceItem` data
- show business fixed data and invoice document data in final arrangement
- prepare the layout for later PDF export

### Phase 7: Exact PDF Export
Status: `Pending`

Goal:
- generate a PDF that matches the sample invoice format as closely as possible

Planned scope:
- export from saved invoice data
- use the preview/final layout as the basis
- ensure business data and multiple goods rows are rendered correctly

### Phase 8: DOCX Export
Status: `Pending`

Goal:
- generate Word download for the same invoice data

Planned scope:
- export `.docx`
- use the same saved invoice and item data as PDF
- preserve document content and section structure

### Phase 9: Export UX
Status: `Pending`

Goal:
- make preview and export usable from invoice pages

Planned scope:
- preview action
- PDF download action
- DOCX download action
- export actions from invoice show page

### Phase 10: Hardening
Status: `Pending`

Goal:
- stabilize validation, authorization, and UX edges

Planned scope:
- tighten invoice validation rules
- improve error states
- ensure business scoping on every invoice path
- polish dashboard and invoice UI

## Seeded Local Data

Status: `Completed`

Current seed includes:
- 1 business
- 1 bank detail
- 1 user: `test@gmail.com`
- 1 sample invoice

## Current Overall Status

- authentication: `Completed`
- business setup: `Completed`
- invoice persistence: `Completed`
- invoice numbering: `Completed`
- normalized invoice schema: `Completed`
- multi-goods support: `Completed`
- invoice preview: `Pending`
- PDF export: `Pending`
- DOCX export: `Pending`
