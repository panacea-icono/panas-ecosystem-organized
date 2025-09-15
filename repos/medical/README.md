# VASER Token Medical Platform (Panacea Icono S.A.)

English / Español

## Overview

This repository contains the WordPress-based medical NFT token platform for VASER Token, including a Telegram/AI Bot plugin under `panas-medical-tokens/wp-content/plugins/vaser-token-telegram-bot`. The site will be served at [token.drtapiavargas.com](https://token.drtapiavargas.com).

## Quick start (Docker)

1. Copy environment file

   ```bash
   cp .env.example .env
   ```

2. Start services

   ```bash
   docker compose up -d --build
   ```

3. Open [http://localhost:8080](http://localhost:8080) and complete WordPress install. The `wp-content` is mapped to `panas-medical-tokens/wp-content`.

## Services

- WordPress (php8.2-apache)
- MariaDB 10.6
- Adminer (DB UI) at [http://localhost:8081](http://localhost:8081)

## Environment

See `.env.example` for variables: DB credentials, site URLs, Telegram, OpenAI, and Algorand settings. Configure these also inside WordPress Settings > Vaser Token Bot.

## Deploy to Heroku (Container)

1. Login and create app:

   ```bash
   heroku login
   heroku create vaser-token
   ```

2. Push with container stack or via `heroku.yml` (recommended):

   ```bash
   heroku stack:set container -a vaser-token
   git push heroku main
   ```

3. Configure DB add-on (JawsDB Maria) and set env vars to match `.env.example`.

## Telegram/AI Bot Plugin

Location: `panas-medical-tokens/wp-content/plugins/vaser-token-telegram-bot`

Configure in WP Admin > Vaser Token Bot. Set Telegram Bot token and AI key.

---

## Resumen (Español)

Plataforma médica NFT para el token VASER basada en WordPress con plugin de Bot de Telegram/IA. Dominio objetivo: [token.drtapiavargas.com](https://token.drtapiavargas.com).

### Inicio rápido (Docker)

1. Copiar variables:

   ```bash
   cp .env.example .env
   ```

2. Levantar servicios:

   ```bash
   docker compose up -d --build
   ```

3. Abrir [http://localhost:8080](http://localhost:8080) y completar instalación de WordPress.

### Despliegue en Heroku

Usa `heroku.yml` y configura JawsDB Maria y las variables de entorno.

### Datos de Panacea

Configura Algorand/Telegram/OpenAI en `.env` y en el panel del plugin.
