# Bhedan Claude Plugin Marketplace

This is the public marketplace for Bhedan's Claude plugins. It currently lists one plugin,
**bhedan-smriti** (version 2.3.0): a connector that gives Claude security answers from Bhedan
Smriti while you code, plus the `bhedan-smriti-secure-code` skill.

## Add it in claude.ai or Claude Desktop

Open **Customize > Plugins > Add > Add marketplace** and enter:

```
bhedan-ai/claude-plugins
```

Then add **Bhedan Smriti** from the marketplace. When prompted, connect it with **Sign in with
Bhedan**. No API key is needed.

## Add it in Claude Code

In a session:

```
/plugin marketplace add bhedan-ai/claude-plugins
/plugin install bhedan-smriti@bhedan
```

Or from your shell:

```
claude plugin marketplace add bhedan-ai/claude-plugins
claude plugin install bhedan-smriti@bhedan
```

## Updates

When Bhedan publishes a new plugin version to this repository, Claude installs the update from
the source automatically once the marketplace syncs. In claude.ai or Claude Desktop you can turn
on **Sync automatically** (or select **Check for updates**) for this marketplace. In Claude Code,
turn on auto-update for the marketplace under **Marketplaces** in `/plugin`, or run
`claude plugin update bhedan-smriti@bhedan`.

## Fallback

If you cannot add the marketplace, download the plugin zip from
[app.bhedan.com/keys](https://app.bhedan.com/keys) and add it in Claude with **Add > Upload
plugin**.
