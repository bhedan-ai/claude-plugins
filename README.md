# Bhedan Claude Plugin Marketplace

This is the public marketplace for Bhedan's Claude plugins. It lists one plugin,
**bhedan-smriti**, which shows in Claude as **Bhedan**. It gives Claude security answers from
Bhedan Smriti while you code, plus the `bhedan-smriti-secure-code` skill.

## Add it in claude.ai or Claude Desktop

Open **Plugins** in the desktop app's sidebar, or open claude.ai/customize/plugins on the web.
Choose **Add marketplace**, then **Add from a repository**. Type `bhedan-ai/claude-plugins`,
pick it and choose **Sync**. Select **Bhedan** and choose **Add**. Choose **Connect**, sign in
with Bhedan and choose **Approve**. Skip that last step if it already says **Connected**.

If you uploaded the plugin before, remove that copy under **Local uploads**. No API key is
needed.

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

In claude.ai or Claude Desktop, open the plugin's menu and choose **Check for updates**.
Automatic sync is only available to people with admin rights on this repository, so use
**Check for updates**. In Claude Code, turn on auto-update for the marketplace under
**Marketplaces** in `/plugin`, or run `claude plugin update bhedan-smriti@bhedan`.

## Fallback

If you cannot add the marketplace, download the plugin zip from
[app.bhedan.com/keys](https://app.bhedan.com/keys) and add it in Claude with **Add > Upload
plugin**.

## Privacy

To produce an answer, the short question Claude sends about your code goes to Bhedan, which uses AI models and a web search service to answer it. The skill tells Claude never to send secrets or whole files. Bhedan saves answers for reuse, with a copy of the question in which things that look like keys or email addresses are replaced (some can be missed), and keeps usage records for your account. Bhedan's Privacy Policy explains what is stored and for how long: https://bhedan.com/privacy-policy/

## Terms

Terms of service: https://bhedan.com/terms-and-conditions/
