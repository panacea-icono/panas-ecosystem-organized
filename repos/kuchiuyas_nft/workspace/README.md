Kuchiuyas Bots and API

Monorepo-style workspace with:
- `discord-example-app`: Discord interactions (Express)
- `services/telegram-bot`: Telegram bot (Telegraf)
- `services/backend-fastapi`: FastAPI backend
- `docker-compose.yml`: Local orchestration

Setup

1) Discord App
- Copy `discord-example-app/.env.example` to `.env` and set:
  - `DISCORD_TOKEN`, `PUBLIC_KEY`, `APP_ID`, `PORT=3000`
- Register commands (global): `cd workspace/discord-example-app && npm run register`
- Register commands (guild - faster while desarrollando): set `GUILD_ID` in `.env` y corre `npm run register:guild`
- Run locally: `npm run dev` or Docker Compose below

2) Telegram Bot
- Copy `services/telegram-bot/.env.example` to `.env` and set:
  - Single: `TELEGRAM_BOT_TOKEN`
  - Multiple: `TELEGRAM_BOT_TOKENS` (coma) o `TELEGRAM_BOTS_JSON` (e.g. `[{"token":"...","name":"ALINA"}]`)
- Local run: `cd workspace/services/telegram-bot && npm install && npm run dev`

3) FastAPI Backend
- Build/run with Docker or locally:
  - Docker: `docker build -t kuchiuyas-api workspace/services/backend-fastapi && docker run -p 8000:8000 kuchiuyas-api`
  - Local (Python 3.11): `pip install -r workspace/services/backend-fastapi/requirements.txt && uvicorn app.main:app --reload`

Docker Compose (all services)

From `workspace/`:

cp discord-example-app/.env.example discord-example-app/.env
cp services/telegram-bot/.env.example services/telegram-bot/.env
# fill the .env files with your tokens

docker compose up --build

- Discord bot: `http://localhost:3000` (exposes `/interactions`)
- Telegram bot: long-polling (no port exposed)
- FastAPI: `http://localhost:8000`

Deploy

- Heroku (Discord app)
  - Add `Procfile` already present: `web: node app.js`
  - Set Config Vars: `DISCORD_TOKEN`, `PUBLIC_KEY`, `APP_ID`, `PORT`
  - Set Interactions Endpoint URL in Discord Developer Portal to your Heroku URL + `/interactions`

- Heroku (FastAPI)
  - `Procfile` included: `web: uvicorn app.main:app --host 0.0.0.0 --port ${PORT:-8000}`
  - Set `PORT` via Heroku (provided automatically)

- Docker
  - Both services have `Dockerfile`s; push to your registry or Heroku Container Registry as desired.

- Vercel
  - Alternativa sin servidor: `workspace/vercel-discord-api` contiene `api/interactions.js` listo para Vercel.
  - En Vercel, añade env `PUBLIC_KEY`, `DISCORD_TOKEN` si usas API calls salientes, y configura el “Interactions Endpoint URL” a `https://<tu-deploy>.vercel.app/api/interactions`.

CI/CD

- GitHub Actions: `.github/workflows/deploy-heroku.yml` despliega `workspace/discord-example-app` a Heroku al hacer push a `main`.
  - Añade secretos del repo: `HEROKU_API_KEY`, `HEROKU_APP_NAME`, `HEROKU_EMAIL`.

- GitHub Actions: `.github/workflows/deploy-telegram-heroku.yml` despliega `workspace/services/telegram-bot` como `worker`.
  - Secretos: `HEROKU_API_KEY`, `HEROKU_APP_NAME_TELEGRAM`, `HEROKU_EMAIL`.

- GitHub Actions: `.github/workflows/deploy-backend-heroku.yml` despliega `workspace/services/backend-fastapi` a Heroku (web).
  - Secretos: `HEROKU_API_KEY`, `HEROKU_APP_NAME_BACKEND`, `HEROKU_EMAIL`.

- GitHub Actions: `.github/workflows/discord-register-commands.yml` permite registrar comandos (guild/global) manualmente.
  - Secretos: `DISCORD_APP_ID`, `DISCORD_BOT_TOKEN`, `DISCORD_GUILD_ID` (guild).

- GitHub Actions: `.github/workflows/build-and-push-docker.yml` construye y publica imágenes Docker en GHCR.
  - Publica: `ghcr.io/<owner>/kuchiuyas-discord|telegram|backend` con `latest` y `SHA`.
  - Requiere permisos `packages: write` (ya configurado por defecto con `GITHUB_TOKEN`).

- GitHub Actions: `.github/workflows/deploy-vercel.yml` despliega `workspace/vercel-discord-api` a Vercel (prod).
  - Secretos: `VERCEL_TOKEN`, `VERCEL_ORG_ID`, `VERCEL_PROJECT_ID`.

Security

Do not commit real tokens. Use `.env` locally and platform secrets (Heroku Config Vars, Vercel Environment Variables, GitHub Secrets, Docker secrets). Rotate any tokens previously shared in plaintext.
