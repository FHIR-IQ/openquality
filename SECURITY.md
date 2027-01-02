# Security policy

## Reporting a vulnerability

Please do not open a public issue for a security problem. Report it in private with GitHub's
[Report a vulnerability](https://github.com/FHIR-IQ/openquality/security/advisories/new) form. You need a GitHub
account. Without one, write to conduct@fhiriq.com.

Say what you found, how to reproduce it, and which part it affects. Do not send real patient data. This is a small
project, so we do not promise a response time.

## What is covered

Fixes are made on `main`. There are no older versions with separate security updates.

- **The hosted MCP server** at `https://openquality.us/mcp` and the website run from a commit on `main`.
- **The `oq` tools** are used from a clone. Update the clone to get a fix.
- **The npm package `@openquality/mcp`** can be older than `main`. Only its latest version gets fixes.

For a licensing concern about content, see the takedown process in [GOVERNANCE](GOVERNANCE.md).
