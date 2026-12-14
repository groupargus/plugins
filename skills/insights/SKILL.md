---
name: insights
description: Scans every corporate family and standalone company active in the last 12 months with five fixed checks and points at the companies worth a look, each with the records behind it. Use when asked what to look into across customers, which accounts need attention, or whether anything is worth investigating.
---

# SUNNNY Insights

Commands below use Claude's syntax. In ChatGPT, write `/overview` as `@sunnny overview` and `/insights` as `@sunnny insights`.

## Steps

1. **Text after the command.** None: run. A company name such as Adobe: reply only "For one company, run `/overview Adobe`. `/insights` on its own scans the whole portfolio." and call nothing. If unsure, it's other text. Other text: run, and after the opening sentence say `/insights` doesn't filter by Owner or date yet, so this covers the whole portfolio.
2. **Connector.** Call tools by bare name. With several SUNNNY MCP servers (not data sources), use the one named or ask which first, then use only that one. It needs `list_types` and `list_records`, so search for them first where tools load on demand. If either is missing, say `/insights` needs a newer SUNNNY server, and stop.
3. **Connection.** Call `list_types`. If every `record_count` is 0, offer to help connect a system. If it fails, call `list_connectors`: if that fails too, say to reconnect, if it lists no connectors, offer to help connect a system, and otherwise say the data hasn't loaded yet, which happens on the next run. Then stop.
4. **Today** is the run's date. Every window counts from it.
5. **Read.** Page `list_organizations` with `has_activity_since` today minus 12 months and `limit` 50. M is page 1's `filtered_count`. A top-level company and its `child_organizations` are one Family. Then page `list_records` with `limit` 200 and `offset` until `has_more` is false, in this order:
   - Every `opportunity`: name, stage, amount, currency code, close date, created date.
   - Every `ticket`, priority only, to find each source's highest stored priority.
   - Tickets with `organization_ids` set to the companies with an open deal closing within 60 days and Check 5's candidates: subject, status, priority, opened date.
   - `meeting` for Check 5's candidates with no ticket in 12 months: title, start.
   - The contract type's records for Check 2's candidates with no opportunity.
   - Tickets with `search` set to the buy-more terms and `search_fields` subject and description: subject, description, opened date.

   Pass `fields` with each type's stored field names from `list_types`, plus `__organization_id` and `__source`, which every record has but `list_types` doesn't list. `__source` holds `view_url`. Drop records whose company isn't in a Family. `Amount` is a number in major units (for example, 85000 is $85,000), paired with `CurrencyCode`. Read with no call budget of your own, until you can't go on.
6. **Rank** by each Check's lead rule, ties by name from A to Z. First leads, next 5 are similar. Keep the full list for "Ask me for the rest".

## The Checks

1. **Deal closing soon, open high-priority tickets.** An open deal closing within 60 days, at a company that itself has unresolved tickets at the highest priority. Lead: largest deal.
2. **Went quiet recently.** `last_activity_date` 3 to 12 months ago, with an opportunity or contract record. Lead: largest won total, 0 for none.
3. **Failure to launch.** A deal won 30 days to 12 months ago whose close date equals the company's `last_activity_date`. The Fact says the two dates match, not that nothing followed. Lead: largest such deal.
4. **Buying signal, no opportunity added.** A ticket matching buy-more terms, opened over 60 days ago, with no opportunity created in its Family from its opened date to 60 days after. Lead: longest wait to the Family's next opportunity or to today, one per company.
5. **Corporate families with potential whitespace.** In a corporate family, a company with a `source` entry, no opportunities, and its own ticket or meeting in 12 months, while a sibling has a won deal. Lead: largest sibling win.

Compare stored values case-insensitively. Unresolved: status not meaning solved or closed. Highest priority: the top value that ticket's source stores, ranked urgent, high, normal or medium, low. Won: a stage meaning won, such as `Closed Won`. Open: a stage not starting with "Closed". Buy-more terms, in subject plus description: "add seats", "upgrad", "enterprise tier", "more licenses", "expand", or "additional" then seats, users or licenses. Search "additional" and check what follows yourself. Contract record: a Custom record whose type describes a contract or subscription.

Not run when `list_types` shows no records of a Check's data: opportunities for 1, 3, 4 and 5, tickets for 1 and 4, tickets or meetings for 3 and 5. Name what to connect: a CRM for opportunities, support data such as Zendesk for tickets, a call system for meetings.

## Reply

Write nothing until reading stops, then open with only "I ran all 5 checks over the M companies in the corporate families and standalone companies active in the last 12 months on <connector>." (partial: "I read N of the M companies..."), plus step 1's sentence if any, and no other caveat. Then a `---` line, the five Checks, and nothing after. A partial read still reports all five Checks.

Each Insight is a `### <n>. <Check>: <company>` heading, exactly three #, then bold-labeled Fact, Worth asking and Similar companies bullets, then `Explore deeper: /overview <company>`. A Check with no Insight gets `### <n>. <Check>`, no colon, and `- **Not run:** this check needs <data>. It would show <what>. Connect <system> to turn it on.` or `- **Found none:** I looked at <what> and found no <what>.`

- Add ` (<Family>)` after a company, in headings and Similar companies, only when its top-level company has another name.
- Call a Family with subsidiaries a corporate family and a Family of one a standalone company. Never write Family on its own.
- Fact: served data only, each record dated and under its own company, status, priority and stage as stored, never open, unresolved or won. A count names the stored statuses it covers. No inference.
- Worth asking: one or two questions, the only interpretation.
- Similar companies: up to 5, each with the value it ranked on, such as days waited, then "Ask me for the rest." if more exist.
- Link each company (its CRM entry), deal, meeting and ticket at first mention per Insight to its source's `view_url`, placeholder hosts too. Null stays plain. No app.sunnny.com.
- No names of people, emails, phones, field codes or underscores. Concrete dates.

**Example.** Take every company and number from the data, never from this example:

```
### 4. Buying signal, no opportunity added: Deutsche Bank

- **Fact:** [Deutsche Bank](view_url) asked support to add seats in [#243 Add seats to the Deutsche Bank plan](view_url) on 2025-10-22. No opportunity was logged in its corporate family until [Deutsche Bank - Seat Expansion](view_url) ($230,000) on 2026-08-02, 284 days later.
- **Worth asking:** Did anyone on sales see #243 before August? Its description is about renewal pricing.
- **Similar companies:** [BMW of North America](view_url) (BMW Group), waited 85 days. Ask me for the rest.

Explore deeper: `/overview Deutsche Bank`
```
