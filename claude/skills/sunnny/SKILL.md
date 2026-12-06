---
name: sunnny
description: Lists the SUNNNY skills, checks the SUNNNY connection, and walks a new user through connecting their first system. Use when the user types SUNNNY on its own, asks what SUNNNY can do or which SUNNNY skills are available, asks how to connect a system, or SUNNNY has no data yet.
---

# SUNNNY

Show the user which SUNNNY skills they can run here, once you know SUNNNY answers. If no system is connected yet, help them get a first report on their own data.

If the user asked how to connect a system, go straight to "Connect the first system" below.

1. **Check the connection.** Call `list_connectors` once.
   - The call fails or asks for sign-in: tell the user SUNNNY isn't connected and to reconnect it and sign in again. Stop here.
   - It lists no connectors: no systems are connected to SUNNNY yet. Say so, and offer to walk them through connecting one. If they accept, follow "Connect the first system". Then continue to step 2.
   - Otherwise call `get_summary` once. If it fails, returns an empty object, or every count in it is 0, say SUNNNY is connected but the data hasn't loaded yet, which happens on the next run. Explain any connector whose status isn't `active`, and offer to start a run with `run_report`. Then continue to step 2.
   - Anything else: say in one line that SUNNNY is connected.
2. **List the skills.** Show every row of the table below, with its command and what it gives the user, worded as written, and write nothing after it. The commands use Claude's syntax. In ChatGPT, write `/overview` as `@sunnny overview` and `/insights` as `@sunnny insights`.

| Skill | Run it with | What it gives you |
|---|---|---|
| Overview | `/overview [company name]` | An executive report on one corporate family or standalone company, covering overview, revenue, engagement, support, and product activity. |
| Insights | `/insights` | The few active companies worth a look, each with the records behind it. |

## Connect the first system

The goal is a first report on their own data, fast. To start, load only the required files. Everything else can come later. The connector pages in SUNNNY are the source of truth for setup, and the steps below follow them. Give one step at a time and wait for the user to confirm before the next.

1. Ask whether they're an admin in Salesforce, HubSpot, or Zendesk, and whether their team uses Gong.
2. Pick one system to start with:
   - Gong can't come first, since its calls link to Salesforce or HubSpot data. If they want Gong, start with that CRM, then add Gong before the first run so calls show up in the first report.
   - Admin in one: start there. Admin in more than one: let them pick. Salesforce and Zendesk connect by API, which is quickest since there's nothing to export, but offer Salesforce file upload if they prefer it. HubSpot is file upload only.
   - Admin in none: check whether they have the permissions listed for Salesforce or HubSpot in step 3, and start with whichever they do. Zendesk needs an admin, so leave it out.
   - Neither: follow "No admin or export permission" below.
3. Before they export or install anything, check the "Before you start" requirements from that connector's page in SUNNNY:

   | Connector | Before you start |
   |---|---|
   | Salesforce by API | A Salesforce admin, or the Download AppExchange Packages and View all External Client Apps permissions, to install the SUNNNY app. Not an admin: ask the admin to enable those permissions in their profile or a permission set, or to install the SUNNNY app for them. |
   | Salesforce by file upload | A Salesforce admin, or the Weekly Data Export permission. Not an admin: ask the admin to turn that permission on in their profile or a permission set, or to run the export for them. |
   | HubSpot | Permission to export. Quick check: open CRM > Contacts. If the Export button in the bottom right works, they're good to go. Greyed out: ask the admin to go to Settings > Users & Teams, click Edit permissions next to their name, and turn on Export under CRM > CRM Tools. |
   | Zendesk | Sign in to Zendesk as an admin. No admin access: ask the admin to do the sign-in step with them. |
   | Gong | Salesforce or HubSpot connected first, since Gong calls link to that CRM's data. Permission to export calls. Quick check: in Gong, go to Conversations > Search and open the three-dot menu above the call list. If Download call data works, they're good to go. Greyed out: ask the Gong admin to go to Admin Center > Permission Profiles, open their profile, check Calls Data under Data Export, and click Update Profile, or to make them a Business Admin. |
4. Take them through the steps on that connector's page, which is the `webapp_url` from `get_connector_requirements`. If a button or menu is missing or greyed out, have them ask their admin to do that step.
   - Salesforce by API: on the OAuth API tab, paste the Salesforce URL, install the SUNNNY app from the Production or Sandbox ECA link on the page, then click Connect and Allow. Salesforce enforces the signed-in user's permissions, so they can sign in as themselves, as a Salesforce Integration User, or have the admin do it.
   - Salesforce by file upload: start the export first, since Salesforce emails it when it's ready. Setup > Data > Data Export > Export Now, Unicode (UTF-8), with Account, Contact, and User (Opportunity and Case are optional). Meanwhile, paste the Salesforce URL and the Organization ID from Setup > Company Information.
   - HubSpot: paste the account domain and Account ID from the HubSpot URL. Export Contacts and Companies from the CRM as CSV (Customize > All properties and all associations on record), plus Deals and Tickets if they want them. Export users from Settings > Users & Teams > Actions > Export all users. HubSpot emails a download link for each export.
   - Zendesk: enter the subdomain, then sign in as an admin and click Allow.
   - Gong: paste the instance ID, the part of the Gong URL before `.app.gong.io`, and pick the CRM Gong is connected to. Then in Conversations > Search, open the three-dot menu above the call list, choose Download call data, make sure the filter says All calls, check every box, and click Send report via email. Gong emails the CSV.
5. Who finishes the setup:
   - Zendesk: call `connect_connector` once they've confirmed the subdomain. It returns a link where they sign in and approve access.
   - Anything else: you can't create the connector or upload a file through the tools. Say so plainly, and send them to the connector's page to finish there.
   - If you don't have `connect_connector`, follow `connect_access_note` instead.
6. Once they've finished, offer to start a run with `run_report`, or they can click Run Report on the connectors page. A run takes a few minutes, and the data tools show nothing until it completes. Check with `get_run_status` and tell them when it has SUCCEEDED. Then offer `/insights` or `/overview [company name]` as their first report.
7. If something looks stuck or the run FAILED, call `list_connectors` and explain any status other than `active`.

### No admin or export permission

They have two options:

- Ask their admin for the permission listed for that system in step 3. Offer to draft the message.
- Start with the Universal connector (`generic`) instead. Any list of accounts and contacts works, such as a CRM report or a spreadsheet. Offer to reshape it into the columns `get_connector_requirements` lists for `generic`, and ask before guessing how a column maps. When they connect the CRM later, SUNNNY merges these records with the CRM's by ID, name, website, or email.

### After the first report

Suggest adding more: deals and tickets from the CRM, Zendesk if they skipped it, and Gong, which needs Salesforce or HubSpot connected first. For a new system, follow steps 3 to 6 above. Each needs another run.
