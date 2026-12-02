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
| Overview | `/overview [company name]` | An executive report on one company and its subsidiaries, covering overview, revenue, engagement, support, and product activity. |
| Insights | `/insights` | The few active companies worth a look, each with the records behind it. |

## Connect the first system

The goal is a first report on their own data, fast. To start, load only the files `get_connector_requirements` marks required. Everything else can come later. Give one step at a time and wait for the user to confirm before the next.

1. Ask whether they're an admin in Salesforce or Zendesk, or a Super Admin in HubSpot.
2. Pick one system to start with:
   - Admin in one: start there. Admin in more than one: let them pick. Use the `api` connector when `get_connector_requirements` returns one, since there's nothing to export, but offer file upload if they prefer it.
   - Admin in none: ask whether they have export permission in Salesforce (Weekly Data Export) or HubSpot (Export under CRM Tools), and start with whichever they do. A Zendesk agent can also connect Zendesk, with partial data (see step 3).
   - Neither: follow "No admin or export permission" below.
3. Call `get_connector_requirements` for that system. Before they export anything, check they have what it needs. If the requirements include a "Before you start" section, follow that instead of this table.

   | System | They need |
   |---|---|
   | Salesforce | Weekly Data Export permission. The Organization ID is under Setup > Company Information, which needs View Setup and Configuration, or their admin can tell them the ID. |
   | HubSpot | Export permission (CRM > Tools > Export in their user permissions). The Users file is required and its export needs Super Admin, so a non-admin asks a Super Admin to export it for them. |
   | Zendesk | An admin gets full data. An agent can approve too, but SUNNNY then sees only what that agent can see. |
4. Take them through the rest of its steps. For Salesforce file upload, have them start the Data Export first, since Salesforce emails it when it's ready and they can do the other steps meanwhile. For any export, explain how to produce it from your own knowledge or a web search.
5. Who finishes the setup:
   - Zendesk: call `connect_connector` once they've confirmed the config values. It returns a link where they approve access.
   - Anything else: you can't create the connector or upload a file through the tools. Say so plainly, and send them to the `webapp_url` from `get_connector_requirements` to finish there.
   - If you don't have `connect_connector`, follow `connect_access_note` instead.
6. Once they've finished, offer to start a run with `run_report`, or they can click Run Report on the connectors page. A run takes a few minutes, and the data tools show nothing until it completes. Check with `get_run_status` and tell them when it has SUCCEEDED. Then offer `/insights` or `/overview [company name]` as their first report.
7. If something looks stuck or the run FAILED, call `list_connectors` and explain any status other than `active`.

### No admin or export permission

They have two options:

- Ask their admin for the permission listed for that system in step 3. Offer to draft the message.
- Start with the Universal connector (`generic`) instead. Any list of accounts and contacts works, such as a CRM report or a spreadsheet. Offer to reshape it into the columns `get_connector_requirements` lists for `generic`, and ask before guessing how a column maps. When they connect the CRM later, SUNNNY merges these records with the CRM's by ID, name, website, or email.

### After the first report

Suggest adding more: deals and tickets from the CRM, Zendesk if they skipped it, and Gong, which needs the CRM connected first. Each needs another run.
