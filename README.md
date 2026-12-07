# *SUNNNY* plugins

Connects your AI assistant to your *SUNNNY* data (CRM, support, and call records) and adds skills that write an executive overview of any customer and identify business insights across all customers.

On a company plan of Claude or ChatGPT, your workspace admin may need to add or allow the *SUNNNY* plugin or MCP connector first.

## Install in Claude

Works in Claude Desktop and on claude.ai.

1. In Claude, open Customize › Plugins.
2. Search for *SUNNNY* and install it.
3. When asked, complete *SUNNNY* sign-in.
4. Get started by prompting with /sunnny

In Claude Code, run:

```
/plugin install sunnny --marketplace groupargus/plugins
```

## Install in ChatGPT

Works in ChatGPT Desktop and on chatgpt.com.

Setup has two parts: a custom connector that gives ChatGPT your *SUNNNY* data, and a plugin that adds the *SUNNNY* skills. You need both. Download the plugin from the AI assistants page in *SUNNNY* (app.sunnny.com/settings/mcp).

1. In ChatGPT, open Plugins, then click the Add button, and Add custom MCP server.
2. Name it *SUNNNY* MCP, then set the Connection URL to https://api.sunnny.com/mcp.
3. Expand Advanced OAuth settings and set the OAuth Client ID to mcp-client.
4. Check I understand and want to continue, then click Create as a plugin and complete *SUNNNY* sign-in.
5. Download the *SUNNNY* plugin (sunnny-chatgpt-plugin.zip).
6. Open Plugins, click Add, then Upload plugin archive, and choose the file you downloaded.
7. Open the *SUNNNY* plugin and click Install plugin.
8. Get started by typing @SUNNNY

## Usage

In Claude, skills start with a slash. In ChatGPT, type @SUNNNY and then the skill or your question, such as @SUNNNY insights.

* sunnny - Check your data connections and see what *SUNNNY* can do.
* overview - A one-page summary of a corporate family or standalone company. For example: /overview LVMH.
* insights - Five checks across every company active in the last year. Each result shows the data behind it and a question to dig further.

You can also ask questions about your data, such as "What is the most recently closed deal?". If the data isn't in your account, your assistant says so.

## Data

Your assistant connects to the *SUNNNY* MCP server at https://api.sunnny.com/mcp. The plugin holds the AI assistant skills. The Claude plugin also holds that server's address, so it can connect for you.

To answer a question, your assistant queries that server and gets back records from your *SUNNNY* account, such as companies, contacts, deals, meetings, calls, and support tickets. It can't create, change, or delete those records. It can start a report run, which loads the latest data from your connectors. If you're a *SUNNNY* admin, it can also set up a Zendesk connector, which you approve in Zendesk.

You sign in through *SUNNNY’s* OAuth page at auth.sunnny.com, so your assistant never sees your password. The plugin stores no data itself and sends data to no other service.
