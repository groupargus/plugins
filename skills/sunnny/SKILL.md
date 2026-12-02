---
name: sunnny
description: Lists the SUNNNY skills and checks the SUNNNY connection. Use when the user types SUNNNY on its own, asks what SUNNNY can do, or asks which SUNNNY skills are available.
---

# SUNNNY

Show the user which SUNNNY skills they can run here, once you know SUNNNY answers.

1. **Check the connection.** Call `list_connectors` once.
   - The call fails or asks for sign-in: tell the user SUNNNY isn't connected and to reconnect it and sign in again. Stop here.
   - It lists no connectors: no systems are connected to SUNNNY yet. Say so, and offer to walk them through connecting one. Then continue to step 2.
   - Otherwise call `get_summary` once. If it fails, returns an empty object, or every count in it is 0, say SUNNNY is connected but the data hasn't loaded yet, which happens on the next run. Then continue to step 2.
   - Anything else: say in one line that SUNNNY is connected.
2. **List the skills.** Show every row of the table below, with its command and what it gives the user, worded as written, and write nothing after it. The commands use Claude's syntax. In ChatGPT, write `/overview` as `@sunnny overview` and `/insights` as `@sunnny insights`.

| Skill | Run it with | What it gives you |
|---|---|---|
| Overview | `/overview [company name]` | An executive report on one company and its subsidiaries, covering overview, revenue, engagement, support, and product activity. |
| Insights | `/insights` | The few active companies worth a look, each with the records behind it. |
