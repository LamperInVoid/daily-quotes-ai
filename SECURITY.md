# Security
Do not commit OpenRouter keys or service account credentials. Use Firebase Secret Manager. Rules and quota logic require adversarial emulator testing. Enable App Check, verified accounts and global spending controls before public release. Report vulnerabilities privately to the repository maintainer.

The local demo suite covers authorization, cache access, quotas and provider failures. Production launch still requires App Check, content moderation and aggregate spending protection.
