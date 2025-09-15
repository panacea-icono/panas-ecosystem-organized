#!/bin/zsh
set -e

BASE="$HOME/Desktop/PANAS-ECOSYSTEM-ORGANIZED/repos"
mkdir -p "$BASE" && cd "$BASE"

cl(){ [ -d "$2/.git" ] || git clone "$1" "$2"; }

# 1) Clones principales (idempotente)
cl https://github.com/panacea-icono/panas-landing.git                 panas-landing
cl https://github.com/panacea-icono/panas-token-estable.git           panas-token-estable
cl https://github.com/panacea-icono/panas-ecosystem-organized.git     panas-ecosystem-organized
cl https://github.com/panacea-icono/Facebook-telegram-Docker-bot.git  Facebook-telegram-Docker-bot
cl https://github.com/panacea-icono/panas-real-estate-tokenization.git panas-real-estate-tokenization
cl https://github.com/panacea-icono/kuchiuyasM.git                    kuchiuyasM
cl https://github.com/panacea-icono/Ton-telegram.git                  Ton-telegram
cl https://github.com/panacea-icono/panas-exchange.git                panas-exchange

# 2) Scaffold si vacío (panas-exchange)
cd "$BASE/panas-exchange"
[ -f package.json ] || cat > package.json <<'EOF'
{
  "name": "panas-exchange",
  "version": "0.1.0",
  "private": true,
  "scripts": {"dev":"node server.js","start":"node server.js"},
  "dependencies": {"express": "^4.19.2"}
}
EOF

[ -f server.js ] || cat > server.js <<'EOF'
const express = require("express");
const app = express();
app.get("/health", (req,res)=>res.json({ok:true, name:"panas-exchange"}));
app.listen(process.env.PORT||3000, ()=>console.log("panas-exchange up"));
EOF

[ -f Dockerfile ] || cat > Dockerfile <<'EOF'
FROM node:20-alpine
WORKDIR /app
COPY package.json ./
RUN npm i --omit=dev
COPY . .
EXPOSE 3000
CMD ["npm","start"]
EOF

[ -f .env.example ] || cat > .env.example <<'EOF'
# Rellena localmente; no commitees .env real
PORT=3000
EOF

git add . && git commit -m "Scaffold inicial panas-exchange" || true
git push origin main || git push -u origin main || true

# 3) Docker compose para local (landing + exchange)
cd "$BASE"
cat > docker-compose.yml <<'EOF'
services:
  landing:
    build: ./panas-landing
    ports: ["5173:5173"]
    environment:
      - NODE_ENV=development
  exchange:
    build: ./panas-exchange
    ports: ["3000:3000"]
    environment:
      - PORT=3000
EOF

docker compose up -d --build

echo "✅ Setup local listo. Health: http://localhost:3000/health y (si aplica) http://localhost:5173/"

