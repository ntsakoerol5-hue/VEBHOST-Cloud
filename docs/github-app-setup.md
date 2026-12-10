# VEBHOST GitHub App connection

## Status
The database migration and two server-side Edge Function source files are prepared. The connection is NOT live until the owner creates/configures the GitHub App, deploys the functions and sets the secrets.

## Create the GitHub App
In the GitHub account that owns VEBHOST, open Settings → Developer settings → GitHub Apps → New GitHub App.
- Name: VEBHOST Cloud
- Homepage: https://ntsakoerol5-hue.github.io/VEBHOST-Cloud/
- Setup URL: https://ntsakoerol5-hue.github.io/VEBHOST-Cloud/github-app-setup.html
- Callback URL: same as Setup URL
- Webhook: disabled for this initial milestone
- Repository permissions: Metadata read-only, Contents read-only, Actions read-only
- During private testing choose only the VEBHOST account. Before public customer use, change installation availability to any account and complete GitHub's required checks.

Generate a private key and keep it private. Never commit it or place it in browser code.

## Database
Run supabase/github-app-migration.sql in Supabase SQL Editor after the existing schema and hosting migrations.

## Edge Functions
Deploy supabase/functions/github-app-start and github-app-complete using the Supabase CLI in a trusted environment. Set these Edge Function secrets:
- GITHUB_APP_ID
- GITHUB_APP_SLUG
- GITHUB_APP_PRIVATE_KEY (complete PEM)
- SUPABASE_URL
- SUPABASE_ANON_KEY
- SUPABASE_SERVICE_ROLE_KEY (server-side secret only)
- VEBHOST_PORTAL_ORIGIN = https://ntsakoerol5-hue.github.io

Never place the service-role key or GitHub private key in HTML, repository files, chat, screenshots or browser storage.

## Callback and next stage
The GitHub App Setup URL must point to github-app-setup.html. That callback page must require an active VEBHOST session and call github-app-complete with the installation_id and one-time state returned by GitHub. The function verifies the logged-in customer, one-time state, expiry and installation against GitHub before storing the connection.

This milestone verifies and records an installation only. It does not yet list repositories, create workflow files, dispatch deployments, provide compute hosting or make VEBHOST the infrastructure operator. Those require further permissions and security testing.

## Production checks
Test install and cancellation, ensure users cannot attach another user's pending state, confirm selected-repository access only, verify RLS isolation, and add disconnect/revocation handling and webhook signature validation before broad launch.
