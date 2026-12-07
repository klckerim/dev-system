# Security baseline

- Secrets come from environment variables, .NET user-secrets, or a secret store. Never hard-code them; never print them in logs or output.
- Validate all external input at the boundary. Use parameterized queries / ORM; never build SQL by string concatenation.
- Every endpoint that touches user data needs explicit authorization, not just authentication.
- Don't log PII, tokens, or full request bodies.
- New dependencies: prefer well-maintained packages; mention license and maintenance status when adding one.
- Don't disable TLS validation, CSRF protection, or security headers to make something work.
