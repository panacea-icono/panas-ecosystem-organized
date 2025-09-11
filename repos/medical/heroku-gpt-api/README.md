# 🤖 VASER GPT API

API de inteligencia artificial médica para consultas y simulaciones quirúrgicas integrada con VASER Token.

## 🏥 Clínica Vaser

- **Ubicación**: Calle Colo 526, Sucre, Bolivia
- **Especialista**: Dr. Tapia Vargas
- **Especialidad**: Cirugía Plástica y Reconstructiva

## 🚀 Características

- **Consultas Médicas**: GPT-4 para consultas especializadas
- **Simulaciones Quirúrgicas**: Procedimientos paso a paso
- **Integración Telegram**: Bot médico automatizado
- **VASER Token**: Servicios médicos tokenizados
- **OpenAI**: Modelos de IA avanzados
- **Heroku**: Despliegue en la nube
- **Docker**: Contenedores para desarrollo
- **Hugging Face**: Modelos de IA médica
- **GitHub**: Control de versiones y CI/CD

## 🛠️ Tecnologías

- **Node.js**: Runtime de JavaScript
- **Express**: Framework web
- **OpenAI**: API de GPT-4
- **Telegram Bot**: API de Telegram
- **PostgreSQL**: Base de datos
- **Redis**: Cache y rate limiting
- **Docker**: Contenedores
- **Heroku**: Plataforma en la nube

## 📋 Instalación

### Requisitos

- Node.js 18+
- npm 8+
- PostgreSQL
- Redis
- Docker (opcional)

### Instalación Local

```bash
# Clonar repositorio
git clone https://github.com/panacea-icono/vaser-gpt-api.git
cd vaser-gpt-api

# Instalar dependencias
npm install

# Configurar variables de entorno
cp env.example .env
# Editar .env con tus credenciales

# Iniciar base de datos
# PostgreSQL y Redis deben estar ejecutándose

# Iniciar aplicación
npm start
```

### Instalación con Docker

```bash
# Construir imagen
docker build -t vaser-gpt-api .

# Ejecutar contenedor
docker run -p 8080:8080 --env-file .env vaser-gpt-api
```

## 🔧 Configuración

### Variables de Entorno

```env
# OpenAI
OPENAI_API_KEY=sk-proj-your-key-here

# Telegram
TELEGRAM_BOT_TOKEN=your-bot-token-here

# Base de datos
DATABASE_URL=postgresql://user:pass@localhost:5432/vaser_gpt_db

# Redis
REDIS_URL=redis://localhost:6379

# Heroku
HEROKU_API_KEY=your-heroku-key-here

# GitHub
GITHUB_DEPLOY_KEY=your-github-key-here

# Hugging Face
HUGGINGFACE_API_TOKEN=your-hf-token-here
```

## 🚀 Despliegue

### Heroku

```bash
# Crear app en Heroku
heroku create vaser-gpt-api

# Configurar variables de entorno
heroku config:set OPENAI_API_KEY=your-key
heroku config:set TELEGRAM_BOT_TOKEN=your-token
heroku config:set DATABASE_URL=your-db-url

# Desplegar
git push heroku main
```

### Docker

```bash
# Construir imagen
docker build -t vaser-gpt-api .

# Subir a registro
docker tag vaser-gpt-api:latest your-registry/vaser-gpt-api:latest
docker push your-registry/vaser-gpt-api:latest
```

## 📚 API Endpoints

### Consultas Médicas

```http
POST /api/consultation
Content-Type: application/json

{
  "question": "¿Cuáles son los riesgos de la rinoplastia?",
  "specialization": "plastic_surgery",
  "medical_history": "Paciente de 25 años, sin antecedentes médicos",
  "user_id": "123456789",
  "chat_id": "987654321"
}
```

### Simulaciones Quirúrgicas

```http
POST /api/simulation
Content-Type: application/json

{
  "simulation_type": "rhinoplasty",
  "user_id": "123456789",
  "chat_id": "987654321"
}
```

### Webhooks

```http
POST /webhook/telegram
# Webhook de Telegram para comandos del bot

POST /webhook/github
# Webhook de GitHub para despliegue automático
```

## 🤖 Comandos de Telegram

- `/start` - Iniciar bot
- `/help` - Ayuda
- `/consulta [pregunta]` - Consulta médica
- `/simulacion [tipo]` - Simulación quirúrgica

### Tipos de Simulación

- `rhinoplasty` - Rinoplastia
- `breast_augmentation` - Aumento de senos
- `liposuction` - Liposucción
- `facelift` - Lifting facial

## 🏥 Especializaciones Médicas

- **Cirugía Plástica**: Procedimientos estéticos y reconstructivos
- **Educación Médica**: Contenido educativo para estudiantes
- **Simulación Quirúrgica**: Entrenamiento virtual
- **Consultas Médicas**: Asesoramiento especializado
- **Economía de Tokens**: Servicios médicos tokenizados

## 💰 VASER Token

- **Símbolo**: VASER
- **Utilidad**: Servicios médicos tokenizados
- **Descuentos**: En consultas y cirugías
- **Plataforma**: https://token.drtapiavargas.com

## 🔒 Seguridad

- **Rate Limiting**: Límite de 10 requests por minuto
- **Validación**: Esquemas Joi para validación
- **Autenticación**: Tokens de API
- **Logging**: Winston para logs
- **Helmet**: Headers de seguridad

## 📊 Monitoreo

- **Health Check**: `/health`
- **Logs**: Winston con niveles configurables
- **Métricas**: Rate limiting y performance
- **Alertas**: Errores y excepciones

## 🤝 Contribución

1. Fork el repositorio
2. Crear rama feature (`git checkout -b feature/nueva-funcionalidad`)
3. Commit cambios (`git commit -am 'Agregar nueva funcionalidad'`)
4. Push a la rama (`git push origin feature/nueva-funcionalidad`)
5. Crear Pull Request

## 📄 Licencia

MIT License - Ver [LICENSE](LICENSE) para más detalles.

## 🏥 Clínica Vaser

- **Dirección**: Calle Colo 526, Sucre, Bolivia
- **Especialista**: Dr. Tapia Vargas
- **Especialidad**: Cirugía Plástica y Reconstructiva
- **Web**: https://drtapiavargas.com
- **Alojamiento**: https://bomgo.club

## 🌐 Enlaces

- **Plataforma**: https://token.drtapiavargas.com
- **API**: https://vaser-gpt-api.herokuapp.com
- **GitHub**: https://github.com/panacea-icono/vaser-gpt-api
- **Heroku**: https://vaser-gpt-api.herokuapp.com

## 📞 Contacto

- **Email**: repositorios.panacea@gmail.com
- **Teléfono**: +591 69674560
- **Telegram**: @PANAS_TOKEN

---

**Desarrollado por**: Panacea Icono S.A.
**Integración**: Clínica Vaser, Sucre, Bolivia
**Tecnología**: Node.js, Express, OpenAI, Telegram, Heroku, Docker
**Fecha**: 2024
