# VEBHOST Cloud

**Your digital world. One cloud. One platform.**

VEBHOST Cloud is an independent South African cloud technology project. This repository is the source-code home for the public website and the platform as it develops.

## Current status

The customer platform and first hosting onboarding workflow are development milestones. The catalogue describes the long-term direction; it does not mean every service is currently available for purchase.

- [x] Brand website and responsive layout
- [x] Customer accounts and portal
- [x] Administrator operations console
- [x] Supabase database foundation and Row Level Security
- [x] Hosting project submissions and customer status tracking
- [x] Customer self-service GitHub Pages workflow template
- [x] Hosting deployment guide
- [ ] One-click GitHub App/OAuth integration from the VEBHOST portal
- [ ] Production hosting infrastructure and operations
- [ ] Billing, invoices and payment integrations
- [ ] Production support, backups, monitoring and service-level processes

## Technology

The public website and portal are static HTML, CSS and JavaScript. Supabase provides the current authentication and database foundation. GitHub Pages is used for the VEBHOST public site and as an optional customer static-site deployment path.

## Hosting status and limitations

The first hosting path is a customer-operated GitHub Pages deployment. Customers copy the workflow template at docs/templates/vebhost-pages.yml into their own repository and follow the hosting deployment guide at docs/hosting-deployment-guide.md. GitHub performs the deployment and controls its own service limits and terms. This is not yet VEBHOST-owned hosting infrastructure or one-click provisioning.

Automated deployment directly from the VEBHOST portal requires a GitHub App or OAuth integration and secure server-side token handling. Do not request or store customer GitHub passwords or personal access tokens in the public frontend.

## Run locally

Open index.html in a browser. No build step or package installation is required.

## Deployment

The VEBHOST static site can be deployed using GitHub Pages. Production deployment should be enabled only after reviewing repository visibility, deployment settings and any required custom-domain configuration.

## Domain status

No VEBHOST domain is claimed or registered by this repository. Any proposed domain must be checked and registered through an accredited registrar before it is used as an official address.

## Principles

1. Build and retain ownership of the VEBHOST brand and software.
2. Be transparent about services that are planned versus operational.
3. Use third-party infrastructure or authorised partners where appropriate while building toward greater independence.
4. Protect customer data and secure the platform before accepting real customer accounts or payments.

## Licence

No open-source licence has been applied yet. Unless a licence is added, all rights remain reserved by the copyright owner.


## GitHub App integration foundation

Server-side installation verification has been scaffolded in supabase/functions/github-app-start and github-app-complete, with database tables in supabase/github-app-migration.sql. Follow docs/github-app-setup.md to create the GitHub App, deploy the Edge Functions and configure secrets. The integration is not active until those owner-controlled setup steps are complete. The first milestone records a verified installation; repository selection and deployment automation are not yet enabled.
