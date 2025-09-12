# cspell:ignore KUCHIUYAS etapa Incluye ETAPA addgroup adduser kuchiuyas pyproject fuente directorios instaladas aplicación estáticos Establecer Cambiar puertos ipython nodemon vuelta herramientas monitoreo asyncio libsndfile torchvision torchaudio safetensors soundfile
# ===========================================
# KUCHIUYAS NFT ECOSYSTEM - Dockerfile
# ===========================================
# Imagen Docker multi-etapa para el ecosistema Panacea Icono S.A.
# Incluye: Python, Node.js, Blockchain, IA, y más

# ===========================================
# ETAPA 1: BUILDER BASE (con toolchain)
# ===========================================
FROM node:20-alpine AS builder-base

# Instalar dependencias del sistema (builder)
RUN apk add --no-cache \
    python3 python3-dev py3-pip \
    build-base linux-headers \
    libffi-dev openssl-dev \
    git curl wget bash jq \
    ca-certificates \
    && update-ca-certificates \
    && apk upgrade --no-cache \
    && rm -rf /var/cache/apk/*

# Crear usuario no-root para etapas de build
RUN addgroup -g 1001 -S nodejs && adduser -S kuchiuyas -u 1001

# ===========================================
# ETAPA 2: DEPENDENCIAS NODE.JS
# ===========================================
FROM builder-base AS node-deps

WORKDIR /app

# Copiar archivos de dependencias
COPY package*.json ./
COPY yarn.lock* ./
COPY pnpm-lock.yaml* ./

# Instalar dependencias Node.js
RUN npm ci --only=production && \
    npm cache clean --force

# ===========================================
# ETAPA 3: DEPENDENCIAS PYTHON
# ===========================================
FROM node-deps AS python-deps

# Instalar Poetry
RUN pip3 install poetry

# Configurar Poetry
ENV POETRY_NO_INTERACTION=1 \
    POETRY_VENV_IN_PROJECT=1 \
    POETRY_CACHE_DIR=/tmp/poetry_cache

# Copiar archivos de dependencias Python
COPY pyproject.toml poetry.lock* ./
COPY requirements*.txt ./

# Instalar dependencias Python
RUN poetry install --no-dev && \
    pip3 install -r requirements.txt && \
    rm -rf /tmp/poetry_cache

# ===========================================
# ETAPA 4: BUILD FRONTEND
# ===========================================
FROM python-deps AS frontend-build

WORKDIR /app/frontend

# Copiar archivos del frontend
COPY frontend/package*.json ./
RUN npm ci

# Copiar código fuente del frontend
COPY frontend/ ./

# Build del frontend
RUN npm run build

# ===========================================
# ETAPA 5: BUILD BACKEND
# ===========================================
FROM frontend-build AS backend-build

WORKDIR /app/backend

# Copiar archivos del backend
COPY backend/ ./

# Build del backend (si es necesario)
RUN if [ -f "setup.py" ]; then pip3 install -e .; fi

# ===========================================
# ETAPA 6: IMAGEN FINAL
# ===========================================
FROM node:20-alpine AS production

# Variables de entorno
ENV NODE_ENV=production \
    PYTHON_ENV=production \
    PYTHONPATH=/app \
    PYTHONUNBUFFERED=1 \
    PORT=8000

# Paquetes runtime mínimos
RUN apk add --no-cache \
    python3 py3-pip \
    libffi openssl \
    ca-certificates \
    curl bash jq \
    && update-ca-certificates \
    && apk upgrade --no-cache \
    && rm -rf /var/cache/apk/*

# Crear directorios
RUN mkdir -p /app /app/logs /app/data /app/models /app/uploads /app/backups

# Copiar entorno virtual de Python (aislado)
COPY --from=python-deps /app/.venv /app/.venv
ENV PATH="/app/.venv/bin:${PATH}"
# Copiar dependencias Node instaladas
COPY --from=node-deps /app/node_modules /app/node_modules

# Copiar aplicación
COPY --from=backend-build /app/backend /app/backend
COPY --from=frontend-build /app/frontend/dist /app/frontend/dist
COPY --from=frontend-build /app/frontend/build /app/frontend/build

# Copiar archivos de configuración
COPY package*.json ./
COPY pyproject.toml ./
COPY requirements*.txt ./
COPY main.py ./
COPY scripts/ ./scripts/
COPY config/ ./config/

# Copiar archivos estáticos
COPY static/ ./static/
COPY templates/ ./templates/

# Establecer permisos
RUN chown -R kuchiuyas:nodejs /app && \
    chmod -R 755 /app

# Cambiar a usuario no-root
USER kuchiuyas

# Directorio de trabajo
WORKDIR /app

# Exponer puertos
EXPOSE 8000 3000 9090

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:8000/health || exit 1

# Comando por defecto
CMD ["python3", "main.py"]

# ===========================================
# ETAPA 7: DESARROLLO
# ===========================================
FROM production AS development

# Instalar dependencias de desarrollo
USER root
RUN pip3 install \
    pytest \
    black \
    isort \
    flake8 \
    mypy \
    pre-commit \
    jupyter \
    ipython

# Instalar dependencias Node.js de desarrollo
RUN npm install -g \
    nodemon \
    typescript \
    ts-node \
    @types/node

# Cambiar de vuelta al usuario
USER kuchiuyas

# Comando de desarrollo
CMD ["python3", "-m", "uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000", "--reload"]

# ===========================================
# ETAPA 8: TESTING
# ===========================================
FROM development AS testing

# Instalar dependencias de testing
USER root
RUN pip3 install \
    pytest-cov \
    pytest-asyncio \
    pytest-mock \
    factory-boy \
    faker

# Cambiar de vuelta al usuario
USER kuchiuyas

# Comando de testing
CMD ["python3", "-m", "pytest", "tests/", "-v", "--cov=src", "--cov-report=html"]

# ===========================================
# ETAPA 9: BLOCKCHAIN
# ===========================================
FROM production AS blockchain

# Instalar herramientas de blockchain
USER root
RUN apk add --no-cache \
    go \
    rust \
    cargo

# Instalar Algorand CLI
RUN wget https://github.com/algorand/go-algorand/releases/download/v3.21.0/node_3.21.0_linux-amd64.tar.gz && \
    tar -xzf node_3.21.0_linux-amd64.tar.gz && \
    mv node_3.21.0_linux-amd64/bin/* /usr/local/bin/ && \
    rm -rf node_3.21.0_linux-amd64*

# Instalar Solana CLI
RUN sh -c "$(curl -sSfL https://release.solana.com/v1.17.0/install)" && \
    export PATH="/root/.local/share/solana/install/active_release/bin:$PATH" && \
    echo 'export PATH="/root/.local/share/solana/install/active_release/bin:$PATH"' >> /root/.bashrc

# Instalar Ethereum tools
RUN npm install -g \
    truffle \
    ganache-cli \
    hardhat

# Cambiar de vuelta al usuario
USER kuchiuyas

# Comando de blockchain
CMD ["python3", "blockchain/main.py"]

# ===========================================
# ETAPA 10: AI/ML
# ===========================================
FROM production AS ai-ml

# Instalar dependencias de IA/ML
USER root
RUN apk add --no-cache \
    opencv \
    opencv-dev \
    ffmpeg \
    libsndfile

# Instalar PyTorch
RUN pip3 install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cpu

# Instalar dependencias de IA
RUN pip3 install \
    transformers \
    diffusers \
    accelerate \
    safetensors \
    opencv-python \
    librosa \
    soundfile \
    moviepy

# Cambiar de vuelta al usuario
USER kuchiuyas

# Comando de IA/ML
CMD ["python3", "ai/main.py"]

# ===========================================
# ETAPA 11: MONITORING
# ===========================================
FROM production AS monitoring

# Instalar herramientas de monitoreo
USER root
RUN apk add --no-cache \
    prometheus \
    grafana

# Copiar configuraciones de monitoreo
COPY monitoring/ /app/monitoring/

# Cambiar de vuelta al usuario
USER kuchiuyas

# Comando de monitoreo
CMD ["python3", "monitoring/main.py"]

# ===========================================
# END OF Dockerfile
# ===========================================
