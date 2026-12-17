# Bhedan

While you code, Claude can ask Bhedan's Smriti security knowledge how to build a security-sensitive part safely. That covers login and sessions, SQL, file paths, redirects, secrets, cloud config and more. Smriti answers with guidance grounded in real disclosed vulnerability reports, together with how to test the fix. This plugin contains one MCP connector, named smriti, and the bhedan-smriti-secure-code skill, which tells Claude when to ask Smriti and how to use the answer.

## Getting started

Add the plugin to Claude, then choose Connect. Sign in with your Bhedan account at app.bhedan.com and choose Approve. No API key is needed.

## Cost

Listing the tool is free. Each answer is paid per question from your Bhedan credits, roughly USD 0.01 to 0.30 per question.

## Privacy

To produce an answer, the short question Claude sends about your code goes to Bhedan, which uses AI models and a web search service to answer it. The skill tells Claude never to send secrets or whole files. Bhedan saves answers for reuse, with a copy of the question in which things that look like keys or email addresses are replaced (some can be missed), and keeps usage records for your account. Bhedan's Privacy Policy explains what is stored and for how long: https://bhedan.com/privacy-policy/

## Terms

Terms of service: https://bhedan.com/terms-and-conditions/

## Support

For help, visit https://bhedan.com/contact-us/.

## Licence

The files in this plugin are licensed under the MIT licence. Using the Smriti service requires a Bhedan account.
