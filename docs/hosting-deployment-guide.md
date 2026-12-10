# VEBHOST Hosting — customer deployment guide

This is the first self-service deployment path for VEBHOST Hosting. It uses the customer's own GitHub repository and GitHub Pages. VEBHOST does not receive repository passwords, personal access tokens, or deployment secrets.

## What this provides

- A repeatable GitHub Actions workflow for static websites.
- Deployment when the customer pushes changes to the main branch.
- A manual workflow run option.
- A GitHub Pages URL managed by GitHub.

This is not VEBHOST-owned hosting infrastructure. GitHub operates the build and hosting service, subject to its plan limits and terms.

## Customer setup

1. Confirm the repository contains a static website with an index.html file in its published folder.
2. In the customer's repository, open Settings → Pages and set Build and deployment → Source to GitHub Actions.
3. Copy the workflow template at [docs/templates/vebhost-pages.yml](templates/vebhost-pages.yml) into the customer's repository at .github/workflows/vebhost-pages.yml.
4. Ensure the default branch is main. If it differs, change the branch name in the workflow's push branch list.
5. Push the workflow file. Open the repository's Actions tab and watch Deploy website to GitHub Pages.
6. When deployment completes, open Settings → Pages to find the published website URL.
7. Return to the VEBHOST customer portal and contact VEBHOST support with the published URL so the hosting project record can be updated.

## Important limitations

- This starter deploys files from the repository root. It supports static HTML, CSS, JavaScript and assets. It does not run PHP, Node.js server processes, databases, mail servers, or backend applications.
- Framework sites need an appropriate build step and output directory before deployment.
- GitHub Pages availability, limits, repository visibility requirements and terms are controlled by GitHub and can change.
- Customers must own or have permission to publish all content and assets.
- Never paste GitHub tokens, passwords, private keys, Supabase service-role keys or other secrets into the VEBHOST portal or public repository.
- Do not promise uptime, backups, custom-domain ownership or commercial hosting SLAs through this starter workflow.

## Path toward VEBHOST automated provisioning

True one-click deployment from the VEBHOST portal requires a GitHub App or OAuth integration, server-side token handling, explicit repository permissions, deployment job isolation, audit logs, abuse controls and support processes. Those components are not enabled by this static starter and must be built and security-tested before launch.


## VEBHOST operator checklist before marking a project live

1. Confirm the customer controls the GitHub repository and has permission to publish its contents.
2. Confirm the repository contains the expected website files and no exposed credentials, private keys, service-role keys or personal customer data.
3. Follow the customer deployment steps and verify the published HTTPS URL in a private browser window.
4. Check the homepage, navigation, contact links and mobile layout. Do not claim uptime or backup guarantees that GitHub Pages does not provide.
5. In the VEBHOST admin console, save the verified HTTPS website URL, a short customer update and the appropriate project status.
6. Confirm the customer can see the status, website link and update in their portal.
7. Keep a support record for unresolved issues. Never ask for passwords, GitHub tokens or private keys.

Only set a project to **live** after the published website has been independently opened and checked. If the customer needs server-side code, databases, email hosting or guaranteed commercial service levels, explain that this starter path does not provide those capabilities and do not accept it as a live hosting order.