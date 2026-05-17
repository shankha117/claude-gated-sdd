# No Secrets Rule
Always active. Non-negotiable.

- Never write API keys, tokens, passwords, or credentials to any file.
- Never hardcode connection strings with credentials.
- Never log sensitive values even in debug output.
- Use environment variables for all secrets. Reference them by name only.
- If you encounter a secret in existing code, flag it. Do not copy it.
- .env files must never be committed. Verify .gitignore covers them.
