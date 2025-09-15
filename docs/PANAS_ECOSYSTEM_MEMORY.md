## Memoria del Ecosistema PANAS (Multi-Repo)

### 1. Información Básica del Proyecto
- **Nombre**: PANAS Ecosystem (multi-repos)
- **Ubicación principal**: `/Users/kuchimac/Desktop/PANAS-ECOSYSTEM-ORGANIZED/repos`
- **Descripción**: Plataforma Web3/Algorand (ASA) para pagos P2P no-custodia, tokenización (médica e inmobiliaria), bots multicanal y orquestación operativa.
- **Organización**: Panacea Icono S.A.
- **Estado**: Repos principales con Docker/Heroku listos; verticales con documentación y scripts de despliegue; algunos módulos en fase de consolidación.

### 2. Arquitectura y Tecnologías
- **Frontend**: React/Vite/TypeScript; WordPress/PHP para landings y verticales.
- **Backend**: Node.js/TypeScript y Python (incluye servicios de bots y gateways). Algunos backends PHP.
- **Blockchain**: Enfoque en Algorand y compatibilidad ASA. Documentación/plantillas para otros chains (TON, Solana, BSC) en módulos de referencia.
- **Infra/DevOps**: Docker y docker-compose; Procfiles para Heroku; scripts de despliegue y orquestación.
- **Datos/Contenido**: Datasets y contenidos empaquetados (campañas, bots, tiendas).

### 3. Estructura del Proyecto (Repos Clave)
- **kuchiuyas_nft**: Suite amplia con `external/` y `workspace/` (bots, gateway, vercel APIs). Python + Node, Docker, Heroku, pipelines y campañas HTML.
- **kuchiuyas-ecosystem**: Monorepo con `kuchiuyas`, `kuchiuyasM`, `packages`, `theme-development`. WordPress/PHP + frontends TS/TSX. Scripts de sync/deploy.
- **panas-token-estable**: Paquete TypeScript con frontends (`panas-dapp-vite`). Base para ASA y DApp.
- **panas-pay-interface**: Interfaz TS para pagos P2P no-custodia (PanasPay).
- **panas-exchange**: Node.js con configuración inicial para exchange.
- **panas-real-estate-tokenization**: WordPress/PHP + JS/CSS y backend Node. Tokenización inmobiliaria.
- **panas-medical-app**: Módulos de interpretación médica, HUGGING_FACE, Ton-telegram, tienda médica, real-estate docs. Node + Python + Docker.
- **medical**: Integración de bots médicos, scripts de configuración, subrepos Heroku (gpt-api, lottery-api).
- **Facebook-telegram-Docker-bot**: Bot multicanal con Docker/Heroku y tests.
- **panas-landing**: Sitio/landing grande (WordPress/PHP/JS).
- **infrastructure**: Documentación de ambientes, Makefile y scripts de automatización.
- **panas-ecosystem-orchestrator**: Orquestación del ecosistema (Node + docker-compose + requirements).

### 4. Funcionalidades Principales
- Pagos P2P no-custodia con reputación de usuario (PanasPay).
- Token ASA y compatibilidad con Algorand (PanasToken).
- Tokenización de verticales: médica e inmobiliaria.
- Orquestación y sincronización multi-app.
- Bots multicanal (Telegram/Messenger/WhatsApp) con pipelines y pruebas.
- Landings y tiendas con foco en Web3/pagos y contenido médico.

### 5. Estado y Roadmap
- **Estado observado**: Repos con "CHECKPOINT/FINAL/RESUMEN" y archivos `*.backup.*` indican consolidaciones recientes. Orquestador y exchange en fase inicial/intermedia. Vertical médica e inmobiliaria avanzadas.
- **Próximos pasos sugeridos**:
  - Normalizar `.env.example` y README de arranque por repo.
  - Pipeline consistente de Heroku/Docker por vertical (preferencia Heroku para visibilidad pública).
  - Tests unitarios básicos en pagos, exchange y operaciones ASA.
  - Documentar runbooks para bots (webhooks, pruebas, rollback).
  - Checklist de seguridad (CORS, rate limiting, validación de payloads, tokens).

### 6. Despliegue y Producción
- **Heroku**: Procfiles presentes; scripts `deploy-heroku.sh`, `HEROKU_DEPLOY.md` en varios repos.
- **Docker**: Dockerfiles y docker-compose por vertical, incluyendo variantes `prod` en algunos casos.
- **CI/CD**: Workflows y scripts de sync; presencia de `pipeline.yml` en módulos seleccionados.
- **Entornos**: Uso de `.env` (plantillas `env.example`, `credentials.example`). Consolidar secretos fuera de VCS.

### 7. Información Técnica Específica
- **Variables de entorno**: Claves de bots, API keys, credenciales Heroku/Hostinger. Centralizar en `.env` por servicio y no versionar valores reales.
- **Endpoints (tipologías)**:
  - Bots y gateways (Node/Python) para Telegram/WhatsApp/Messenger (webhooks REST, colas/eventos).
  - Backends de tokenización y pagos (Node) y endpoints de plataforma/tienda.
  - WordPress REST y hooks en verticales/landings.
- **Seguridad**: Validar entradas, CORS estricto, tokens de servicio, rate limiting, actualizar dependencias vulnerables, auditoría de plugins activos.

---

Documento generado para referencia operativa y técnica. Mantener actualizado con cada release o cambio mayor.

