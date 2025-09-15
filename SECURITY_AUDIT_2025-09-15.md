# PANAS Ecosystem — Security Audit and Pipelines Review (2025-09-15)

## Executive Summary
- Critical: Multiple live secrets (APIs, bot tokens, wallet mnemonics) are committed in-repo and were shared in plaintext. Immediate rotation and history purge required.
- Scope: Heroku apps (personal + empresa), Vercel project, 25+ Telegram bots, GitHub PATs/SSH, OpenAI projects, Hugging Face, Docker, Google OAuth/API, Facebook App, Shopify, Hostinger VPS API, Blockchain wallets (Algorand/TON/Ethereum).
- Pipelines: GitHub Actions and Jenkins pipelines exist; require secret hardening and validation of app names, matrix targets, and health checks.

## Asset Inventory (Redacted)
- Heroku (Personal):
  - fibonacci …/fibonacci-b33f2f33a8ad.herokuapp.com
  - kuchiuyas-algorand …/kuchiuyas-algorand-d0bd2e62d823.herokuapp.com
  - backend-developer …/backend-developer-d160b40c29bc.herokuapp.com
  - api-panacea …/api-panacea-638dc550fab6.herokuapp.com
  - dashboard: panacea-icono (dashboard link)
- Heroku (Empresa):
  - ton-telegram-orquestador …/ton-telegram-orquestador-185e533131f8.herokuapp.com
  - fibonacci (empresa) …/fibonacci-b33f2f33a8ad.herokuapp.com
  - kuchiuyas (empresa) …/kuchiuyas-72a39bde11fc.herokuapp.com
- Vercel: account `panacea-icono`, team `panas-token`, project id `prj_…Xe6dDAU` (token present).
- Telegram Bots: 25+ bots across medical, TV, education, social, token; all tokens exposed. Duplicates detected for some entries.
- GitHub: 2 PATs (exposed), 2 SSH keys (public keys listed), repo contains sensitive `.env.example` with secrets.
- OpenAI: Multiple project keys exposed (Kuchiuyas, Fibonacci, Ollama, Código, HF, Cirugiaplastica).
- Hugging Face: Access token exposed.
- Docker: Personal access token exposed.
- Google: 2 API keys + 2 OAuth client IDs + 2 client secrets exposed.
- Facebook: App user id + app secret exposed.
- Shopify: 2 tokens and service account email exposed.
- Hostinger VPS API: Bearer token exposed; example curl included.
- Wallets: Algorand mnemonics + private key, TON addresses, ETH address shared; mnemonics/private key are high-risk.

## Critical Findings
- Secrets in repo: `config/credentials/master.env.example` contains live secrets. Other docs also contain raw secrets and mnemonics.
- Token leakage in documentation: `CREDENTIALS_MASTER_INVENTORY.md`, `AUDITORIA_COMPLETA_FINAL.md`, and others include full tokens and wallet mnemonics.
- CI secrets coupling: GitHub Actions expect `HEROKU_API_KEY`, `VERCEL_TOKEN`, `VPS_SSH_KEY`, etc.; ensure they are set only in GitHub Secrets, not committed.
- Heroku app matrix: GA/Jenkins reference generic app names; verify parity with actual app slugs to avoid deploy to wrong app.
- Wallet exposure: Any Algorand accounts with exposed mnemonics/keys must be treated as compromised and migrated.

## Immediate Remediation Checklist
- Rotate and revoke immediately:
  - Heroku API tokens; re-login CLI; recreate machine tokens.
  - All Telegram bot tokens via BotFather; redeploy services with new tokens.
  - Vercel token and team/project tokens.
  - GitHub PATs; ensure repo uses fine-grained PATs only; enable 2FA.
  - OpenAI, Hugging Face, Docker, Google API/OAuth, Facebook App secret, Shopify tokens, Hostinger token.
- Purge secrets from repo history:
  - Use `git filter-repo` or BFG to remove secrets from history for files: `config/credentials/master.env.example`, `CREDENTIALS_MASTER_INVENTORY.md`, `AUDITORIA_COMPLETA_FINAL.md`, and any others discovered.
  - Force-push rewritten history and invalidate all old clones.
- Move secrets to managed stores:
  - GitHub Actions: use `Repository/Org Secrets`.
  - Vercel/Heroku: use platform env vars/Config Vars.
  - Local dev: `.env` files not tracked; distribute via 1Password/Bitwarden/Vault.
- Replace sensitive docs:
  - Keep only redacted inventories; remove plaintext tokens/mnemonics from versioned docs.
- Wallets:
  - Transfer funds from exposed Algorand wallets to new wallets; deprecate addresses. Do not reuse mnemonics.

## Rotation Playbooks (Per Platform)
- Heroku: Account → Account Settings → API Key → Regenerate. For pipelines, create per-app Config Vars, do not store in repo. Re-auth CLI on deployer machine/CI.
- Telegram: Use BotFather → /revoke and /token → update env vars for each service; verify webhooks after rotation.
- Vercel: Settings → Tokens → Revoke + Create. Update GitHub Secrets `VERCEL_TOKEN`, `VERCEL_ORG_ID`, `VERCEL_PROJECT_ID`.
- GitHub: Settings → Developer Settings → Fine-grained PATs; revoke classics. Ensure 2FA; audit SSH keys; restrict PAT scopes.
- OpenAI/HF/Docker: Revoke old keys; create least-privilege tokens; rotate in CI/CD secrets and platform env.
- Google OAuth/API: Regenerate client secrets; restrict API keys by HTTP referers/IPs; rotate service accounts if exposed.
- Facebook: Rotate App Secret; verify webhook URLs/domains; restrict app roles.
- Shopify: Rotate Admin API tokens; restrict scopes; confirm webhook secrets.
- Hostinger: Revoke VPS token; issue new with minimal scopes.

## Pipelines Review
- GitHub Actions: `config/ci-cd/github-actions.yml`
  - Matrix projects: panas-landing, panas-medical-app, panas-real-estate-tokenization, panas-exchange, kuchiuyas_nft.
  - Secrets required: `HEROKU_API_KEY`, `VERCEL_TOKEN`, `VERCEL_ORG_ID`, `VERCEL_PROJECT_ID`, `VPS_SSH_KEY`, `SLACK_WEBHOOK`.
  - Health checks: curl against Heroku app slugs and VPS ports. Verify names match actual Heroku slugs; otherwise set per-project `heroku_app_name`.
  - Actions caching npm by `repos/${{ matrix.project }}/package-lock.json` looks correct.
- Jenkins: `config/ci-cd/jenkins-pipeline.yml`
  - Builds in parallel; deploys to VPS via ssh credential `vps-ssh-key` and to Heroku via `heroku-api-key` credential.
  - Risks: `heroku git:remote` assumes repo layout; recommend Heroku API deploy or container registry with explicit app mapping.
  - Add `withEnv` secrets only from Jenkins Credentials; no plaintext in Jenkinsfile.

## Gaps and Recommendations
- Standardize app-name mapping:
  - Maintain `config/apps.map.json` to map logical project → platform app name/URL. Use in CI to avoid mismatch.
- Secret scanning pre-commit:
  - Add gitleaks/trufflehog to CI; pre-commit hook to block secret commits.
- Redact documentation:
  - Replace all tokens/mnemonics in docs with `REDACTED` and last 4 chars only.
- Access control:
  - Enforce 2FA on all platforms; limit owner roles; audit members quarterly.
- Backups and incident response:
  - Document credential rotation runbook and on-call; schedule rotation cadence (90 days) with calendar reminders.

## Verification Steps (After Rotation)
- CI: Trigger GA workflow on a test commit; ensure deployments succeed; confirm secrets only come from CI secret stores.
- Heroku: `curl -f {app}/health` ok; Config Vars updated; no buildpacks accessing plaintext secrets from repo.
- Telegram: Bot status ok; /start works; webhook set and secured.
- Vercel: Production URL health ok; UI shows new env vars.
- Audit: Run secret scan (gitleaks) on repo to confirm clean history.

## Appendices
- Source references:
  - Heroku apps and URLs: user-provided list; mirrored in `CREDENTIALS_MASTER_INVENTORY.md`.
  - Pipelines: `config/ci-cd/github-actions.yml`, `config/ci-cd/jenkins-pipeline.yml`.
  - Sensitive files to purge: `config/credentials/master.env.example`, `CREDENTIALS_MASTER_INVENTORY.md`, `AUDITORIA_COMPLETA_FINAL.md`, plus any other docs with raw secrets.

> Note: This report intentionally redacts all secret values. Treat every secret that has appeared in this repository or in shared documents as compromised until rotated and purged from history.

