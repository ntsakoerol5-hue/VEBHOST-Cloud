# VEBHOST Hosting — first milestone

## What is available now

The customer portal includes a **Hosting projects** area. A signed-in customer can submit a project name and a public GitHub repository URL. The project is saved to Supabase and visible only to that customer and trusted VEBHOST administrators. Administrators can review the repository and update its onboarding status.

This is an early-access onboarding and project-tracking workflow. It is **not** automated hosting, a server control panel, or a commercial hosting product yet.

## Enable the feature

1. Open the VEBHOST Supabase project.
2. Open **SQL Editor**.
3. Run the complete file `supabase/hosting-migration.sql`.
4. Refresh the customer portal and administrator dashboard.

The original `supabase/schema.sql` must already have been run. The migration creates the hosting-project table, row-level security policies, and a customer-safe request function. Customers cannot set their own status, customer ID, or published website URL.

## Free GitHub Pages onboarding

For a public static website repository:

1. Confirm the repository contains an `index.html` file at its publishing root.
2. In that repository, open **Settings → Pages**.
3. Under **Build and deployment**, select **Deploy from a branch**.
4. Select the `main` branch and `/(root)`, then save.
5. Wait for GitHub Pages to publish. The free address normally follows `https://OWNER.github.io/REPOSITORY/`.
6. Share the published URL with VEBHOST support/admin so the project record can be updated when the admin URL-editing workflow is introduced.

GitHub Pages supports static sites. It does not run PHP, Node.js servers, databases, or private backend services. Availability and usage limits are controlled by GitHub and may change.

## Security and honest service status

- Never request or paste a GitHub password, personal access token, or Supabase service-role key into the portal.
- Only public GitHub repositories are accepted in this first milestone.
- Customer project submissions and status visibility are protected by Supabase Row Level Security.
- No billing, paid plan, uptime guarantee, custom domain, server provisioning, or automatic GitHub connection is included.
- Keep the VEBHOST Hosting catalogue status in development until the business has a tested fulfilment process, support process, terms, and any required commercial infrastructure arrangements.

## Next engineering milestones

1. Add secure GitHub OAuth / GitHub App authorisation through a server-side component.
2. Add verified repository access and automated deployment workflows.
3. Add deployment logs, domain configuration, SSL checks, usage monitoring, and rollback.
4. Build VEBHOST-managed hosting infrastructure only when funding and operational capacity are available.
