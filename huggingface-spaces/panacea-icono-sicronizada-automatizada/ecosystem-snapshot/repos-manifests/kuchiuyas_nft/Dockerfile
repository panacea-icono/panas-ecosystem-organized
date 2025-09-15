# 🚀 Dockerfile Principal - Kuchiuyas Bots Ecosystem
# Multi-stage build para optimizar el tamaño de la imagen

# Stage 1: Base con Node.js y Python
FROM node:18-alpine AS base

# Instalar Python y dependencias del sistema
RUN apk add --no-cache \
    python3 \
    py3-pip \
    git \
    curl \
    bash

# Crear directorio de trabajo
WORKDIR /app

# Stage 2: Dependencias Python
FROM base AS python-deps

# Copiar requirements
COPY requirements.txt .
RUN pip3 install --no-cache-dir -r requirements.txt

# Instalar dependencias adicionales para modelos
RUN pip3 install --no-cache-dir \
    huggingface_hub \
    transformers \
    torch \
    numpy \
    pandas

# Stage 3: Dependencias Node.js
FROM base AS node-deps

# Copiar package.json de cada servicio
COPY workspace/gateway/package.json ./workspace/gateway/
COPY workspace/services/telegram-bot/package.json ./workspace/services/telegram-bot/
COPY workspace/services/whatsapp-bot/package.json ./workspace/services/whatsapp-bot/
COPY workspace/services/messenger-bot/package.json ./workspace/services/messenger-bot/
COPY workspace/discord-example-app/package.json ./workspace/discord-example-app/

# Instalar dependencias
RUN cd workspace/gateway && npm ci --only=production
RUN cd workspace/services/telegram-bot && npm ci --only=production
RUN cd workspace/services/whatsapp-bot && npm ci --only=production
RUN cd workspace/services/messenger-bot && npm ci --only=production
RUN cd workspace/discord-example-app && npm ci --only=production

# Stage 4: Build final
FROM base AS final

# Copiar dependencias Python
COPY --from=python-deps /usr/local/lib/python3.9/site-packages /usr/local/lib/python3.9/site-packages
COPY --from=python-deps /usr/local/bin /usr/local/bin

# Copiar dependencias Node.js
COPY --from=node-deps /app/workspace/gateway/node_modules ./workspace/gateway/node_modules
COPY --from=node-deps /app/workspace/services/telegram-bot/node_modules ./workspace/services/telegram-bot/node_modules
COPY --from=node-deps /app/workspace/services/whatsapp-bot/node_modules ./workspace/services/whatsapp-bot/node_modules
COPY --from=node-deps /app/workspace/services/messenger-bot/node_modules ./workspace/services/messenger-bot/node_modules
COPY --from=node-deps /app/workspace/discord-example-app/node_modules ./workspace/discord-example-app/node_modules

# Copiar código fuente
COPY . .

# Crear directorios necesarios
RUN mkdir -p datasets/models datasets/processed logs

# Hacer ejecutables los scripts
RUN chmod +x run-pipeline.sh run-local.sh deploy-heroku.sh
RUN chmod +x datasets/*.sh

# Configurar variables de entorno
ENV NODE_ENV=production
ENV PYTHONUNBUFFERED=1
ENV PORT=3000

# Exponer puerto
EXPOSE 3000

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:3000/health || exit 1

# Comando por defecto (Gateway)
CMD ["node", "workspace/gateway/index.js"]