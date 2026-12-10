# VEBHOST Cloud backend foundation

This directory contains the first database/security layer for the VEBHOST customer platform.

## Current scope

- Supabase Auth is the planned identity provider.
- PostgreSQL tables for customer profiles, service catalogue, orders and support tickets.
- Row Level Security (RLS) is enabled on all application tables.
- Customers can read only their own profile, orders and tickets.
- Customer order and ticket creation uses authenticated database functions; customers cannot submit an arbitrary customer ID or choose an order status.
- Administrator permissions are checked against the trusted JWT `app_metadata.role` claim.
- The initial service catalogue is deliberately not orderable.

## Setup (free-tier starting point)

1. Create a Supabase project at https://supabase.com/ (a project/account is required; free-tier availability and limits are controlled by Supabase).
2. Open the project's SQL Editor.
3. Run `schema.sql`.
4. In Authentication settings, configure the allowed site URL and redirect URLs for the VEBHOST GitHub Pages address.
5. Enable email confirmation before accepting real customer accounts.
6. Create the first administrator only after verifying the owner's identity. Set `app_metadata.role = "admin"` using a trusted server-side Admin API or the Supabase dashboard's supported user-management controls. Never put a service-role key in website JavaScript, GitHub, or a public repository.
7. Record the project URL and publishable/anon key for the frontend integration. These are public client configuration values; RLS is the security boundary. Never expose a secret/service-role key.
8. Test with two ordinary customer accounts and one admin account before storing any real customer information.

## Important security notes

- Do not add a `role` field to user-editable metadata. Admin role must come from trusted `app_metadata`.
- Do not disable RLS.
- Do not mark a service as `available` until the supplier/registrar relationship, pricing, support, fulfilment, customer terms and legal requirements have been checked.
- The public GitHub Pages site is static. The SQL schema alone does not create a connected backend. Frontend authentication and data calls still need to be configured with the project's public URL and publishable/anon key.
- Do not store card numbers, CVVs, banking passwords or identity documents in these tables. A compliant payment provider should handle payment details.
- This is a foundation, not a security certification or production launch approval. Test policies and functions before going live.

## Files

- `schema.sql` — database tables, functions, triggers, indexes and RLS policies.
