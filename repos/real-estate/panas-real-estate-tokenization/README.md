# PANAS Real Estate Tokenization

Sistema completo de tokenización inmobiliaria multi-blockchain que soporta tanto **Algorand (ASA)** como **TON (JETTON)** para convertir propiedades inmobiliarias en tokens digitales negociables.

## 🏗️ Características Principales

- **Tokenización Multi-Blockchain**: Soporte para Algorand ASA y TON JETTON
- **API REST Completa**: Endpoints para gestión de propiedades, usuarios y transacciones
- **Autenticación JWT**: Sistema seguro de autenticación y autorización
- **Interfaz Web Moderna**: Dashboard responsive con Tailwind CSS
- **Gestión de Wallets**: Generación automática de direcciones para ambas blockchains
- **Transacciones Blockchain**: Transferencia de tokens entre direcciones
- **Base de Datos MongoDB**: Almacenamiento de propiedades, usuarios e historial
- **Docker Ready**: Configuración completa para contenedores
- **Despliegue Heroku**: Configuración lista para producción

## 🚀 Tecnologías Utilizadas

### Backend
- **Node.js** + **TypeScript**
- **Express.js** - Framework web
- **MongoDB** + **Mongoose** - Base de datos
- **JWT** - Autenticación
- **Algorand SDK** - Integración con Algorand
- **TON SDK** - Integración con TON

### Frontend
- **HTML5** + **CSS3** + **JavaScript ES6+**
- **Tailwind CSS** - Framework de estilos
- **Font Awesome** - Iconos
- **Responsive Design** - Mobile-first

### DevOps
- **Docker** + **Docker Compose**
- **Heroku** - Despliegue
- **MongoDB Atlas** - Base de datos en la nube

## 📋 Requisitos Previos

- Node.js 18+
- MongoDB 4.4+
- Docker (opcional)
- Cuenta de Algorand (testnet/mainnet)
- Cuenta de TON (testnet/mainnet)

## 🛠️ Instalación

### 1. Clonar el repositorio
```bash
git clone https://github.com/panas-ecosystem/real-estate-tokenization.git
cd real-estate-tokenization
```

### 2. Instalar dependencias
```bash
npm install
```

### 3. Configurar variables de entorno
```bash
cp env.example .env
```

Editar `.env` con tus configuraciones:
```env
# Base de datos
MONGODB_URI=mongodb://localhost:27017/panas-real-estate

# JWT
JWT_SECRET=tu_jwt_secret_muy_seguro

# Algorand
ALGORAND_NETWORK=testnet
ALGORAND_ALGOD_TOKEN=tu_algod_token
ALGORAND_CREATOR_MNEMONIC=tu_mnemonic_creator

# TON
TON_NETWORK=testnet
TON_API_KEY=tu_ton_api_key
TON_WALLET_MNEMONIC=tu_ton_wallet_mnemonic
```

### 4. Compilar TypeScript
```bash
npm run build
```

### 5. Iniciar la aplicación
```bash
npm start
```

## 🐳 Docker

### Construir imagen
```bash
docker build -t panas-real-estate .
```

### Ejecutar con Docker Compose
```bash
docker-compose up -d
```

## 🌐 Uso de la API

### Autenticación
```bash
# Registro
POST /api/users/register
{
  "email": "usuario@ejemplo.com",
  "password": "password123",
  "profile": {
    "firstName": "Juan",
    "lastName": "Pérez"
  }
}

# Login
POST /api/users/login
{
  "email": "usuario@ejemplo.com",
  "password": "password123"
}
```

### Propiedades
```bash
# Obtener todas las propiedades
GET /api/properties

# Crear propiedad
POST /api/properties
Authorization: Bearer <token>
{
  "title": "Casa en la playa",
  "description": "Hermosa casa frente al mar",
  "address": {
    "street": "Av. del Mar 123",
    "city": "Valparaíso",
    "state": "Valparaíso",
    "country": "Chile",
    "zipCode": "2340000"
  },
  "propertyType": "residential",
  "size": {
    "totalArea": 150,
    "builtArea": 120,
    "bedrooms": 3,
    "bathrooms": 2
  },
  "price": {
    "totalValue": 250000,
    "tokenPrice": 100,
    "totalTokens": 2500,
    "currency": "USD"
  }
}

# Tokenizar propiedad
POST /api/properties/:id/tokenize
Authorization: Bearer <token>
{
  "blockchain": "algorand"
}
```

## 🔗 Endpoints Principales

### Propiedades
- `GET /api/properties` - Listar propiedades
- `GET /api/properties/:id` - Obtener propiedad
- `POST /api/properties` - Crear propiedad
- `PUT /api/properties/:id` - Actualizar propiedad
- `DELETE /api/properties/:id` - Eliminar propiedad
- `POST /api/properties/:id/tokenize` - Tokenizar propiedad

### Usuarios
- `POST /api/users/register` - Registro
- `POST /api/users/login` - Login
- `GET /api/users/profile` - Perfil del usuario
- `PUT /api/users/profile` - Actualizar perfil
- `GET /api/users/wallets` - Obtener wallets

### Sistema
- `GET /api/health` - Estado del servicio
- `GET /api/info` - Información del servicio

## 🏗️ Arquitectura

```
src/
├── config/          # Configuración de BD y entorno
├── controllers/     # Controladores de la API
├── middleware/      # Middlewares de autenticación
├── models/          # Modelos de MongoDB
├── routes/          # Definición de rutas
├── services/        # Lógica de negocio
├── blockchain/      # Integración con blockchains
│   ├── algorand/    # Servicios de Algorand
│   └── ton/         # Servicios de TON
├── types/           # Tipos TypeScript
└── utils/           # Utilidades
```

## 🔐 Seguridad

- Autenticación JWT con expiración
- Validación de entrada con Joi
- Rate limiting para prevenir abuso
- Headers de seguridad con Helmet
- CORS configurado
- Validación de direcciones blockchain

## 🚀 Despliegue en Heroku

### 1. Crear aplicación en Heroku
```bash
heroku create panas-real-estate-tokenization
```

### 2. Configurar variables de entorno
```bash
heroku config:set JWT_SECRET=tu_jwt_secret
heroku config:set MONGODB_URI=tu_mongodb_uri
heroku config:set ALGORAND_CREATOR_MNEMONIC=tu_mnemonic
heroku config:set TON_WALLET_MNEMONIC=tu_ton_mnemonic
```

### 3. Desplegar
```bash
git push heroku main
```

## 📊 Monitoreo

- Health check en `/api/health`
- Logs estructurados con Morgan
- Métricas de transacciones blockchain
- Estado de conexión a base de datos

## 🤝 Contribución

1. Fork el proyecto
2. Crear rama para feature (`git checkout -b feature/nueva-funcionalidad`)
3. Commit cambios (`git commit -m 'Agregar nueva funcionalidad'`)
4. Push a la rama (`git push origin feature/nueva-funcionalidad`)
5. Abrir Pull Request

## 📄 Licencia

Este proyecto está bajo la Licencia MIT. Ver `LICENSE` para más detalles.

## 🆘 Soporte

- **Documentación**: [Wiki del proyecto](https://github.com/panas-ecosystem/real-estate-tokenization/wiki)
- **Issues**: [GitHub Issues](https://github.com/panas-ecosystem/real-estate-tokenization/issues)
- **Email**: soporte@panas-ecosystem.com

## 🔗 Enlaces Útiles

- [Algorand Developer Portal](https://developer.algorand.org/)
- [TON Documentation](https://docs.ton.org/)
- [MongoDB Atlas](https://www.mongodb.com/atlas)
- [Heroku Dev Center](https://devcenter.heroku.com/)

---

**Desarrollado con ❤️ por el equipo de PANAS Ecosystem**
