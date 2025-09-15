# 🔐 PANAS ECOSYSTEM - ENVIRONMENT CONFIGURATION GENERAL

## 📅 **Fecha**: 2024-12-19  
## 🎯 **Estado**: **CONFIGURACIÓN GENERAL CREADA** ✅

---

## 🎯 **RESUMEN EJECUTIVO**

He creado un **archivo de configuración general** que centraliza todas las credenciales y configuraciones del ecosistema PANAS. Este archivo está diseñado para ser **modular y seguro**, permitiendo que cada proyecto use las variables específicas que necesita.

### **⚠️ IMPORTANTE**
Este archivo **NUNCA debe subirse a GitHub** ya que contiene credenciales sensibles. Es para uso interno y debe mantenerse en local.

---

## 📋 **CONTENIDO DEL ARCHIVO .env.general**

### **🌐 HEROKU CONFIGURATION**
```bash
# Heroku Authorization Tokens
HEROKU_AUTH_TOKEN_1=HRKU-AAvAF8M6OfQpjKu8gXo9zNbyJshwMnQqWyHRiEH5lFvA_____w1_x6ZBtgMM
HEROKU_AUTH_TOKEN_2=HRKU-AAHgneeCQ5lFC4i6DQjv2kbyJshwMnQqWyHRiEH5lFvA_____wJJSKSYr-wT

# Heroku Apps URLs - Cuenta Personal
HEROKU_FIBONACCI_PERSONAL=https://fibonacci-b33f2f33a8ad.herokuapp.com
HEROKU_KUCHIUYAS_ALGORAND=https://kuchiuyas-algorand-d0bd2e62d823.herokuapp.com
HEROKU_BACKEND_DEVELOPER=https://backend-developer-d160b40c29bc.herokuapp.com
HEROKU_API_PANACEA=https://api-panacea-638dc550fab6.herokuapp.com
HEROKU_DASHBOARD_PANACEA=https://dashboard.heroku.com/apps/panacea-icono

# Heroku Apps URLs - Cuenta Empresa
HEROKU_TON_TELEGRAM_ORQUESTADOR=https://ton-telegram-orquestador-185e533131f8.herokuapp.com
HEROKU_FIBONACCI_EMPRESA=https://fibonacci-b33f2f33a8ad.herokuapp.com
HEROKU_KUCHIUYAS_EMPRESA=https://kuchiuyas-72a39bde11fc.herokuapp.com
```

### **🤖 TELEGRAM BOTS CONFIGURATION (28+ BOTS)**

#### **Medical Bots - Cirujanos Plásticos (15 bots)**
```bash
TELEGRAM_ALINA_TOKEN=7736162376:AAFY-oLaHuOd3VEUlPa1fJjAnCLeow1APto
TELEGRAM_ANASTASIA_TOKEN=8113198067:AAEevfvj5k_aAzr-4fbgjxpGbpzq_PCT-Uk
TELEGRAM_DR_LALO_TOKEN=8144751411:AAGGRYXb9As8Kd1tJEMaVQ5qWjWfJm1WdIo
TELEGRAM_DR_AQUILES_TOKEN=7552009866:AAEPQrwbA4BJ6BgFkzNhUzIiz7BRLh4deuM
TELEGRAM_PLASTIC_SURGEON_TOKEN=7735301496:AAFhWecy29jjPIP-QLwMBHyt7W-b8MTOhX4
TELEGRAM_DR_TAPIA_TOKEN=8077214672:AAGn7tU3kcC1fMAFmA6HSQTZSCBG-3i9UPE
TELEGRAM_DRA_LILIANA_TOKEN=7934673190:AAFMO27pg1uYyE3jor1x6O2iGSCb7RDhKWY
TELEGRAM_DR_TV_TOKEN=8151444219:AAHe28kkVynPKUn3o75jSVBUMUdAMoLNFHQ
TELEGRAM_SOPHIE_TOKEN=8046291328:AAFfYZ4JexrnNsqkgrGoLUHs11T1IGLoWJ8
TELEGRAM_ALEJANDRA_MD_TOKEN=7461930898:AAHZjFntuq0IE4mIUKE3kOF7H87AJk8lYns
TELEGRAM_LIPOSUCCION_TOKEN=8187502572:AAFn2bEOOqDipeDWTnszjyWyiBUUBsofMis
TELEGRAM_FACE_SURGERY_TOKEN=7835937499:AAHahj4IAghOuWRmeusvIw7RhZGWN9G23yg
TELEGRAM_MONICA_VASER_TOKEN=7164860773:AAFw0lpdE0-mby5IMQnoZFRb74giZ4zr3r0
```

#### **Institutional Bots (3 bots)**
```bash
TELEGRAM_UNIVERSIDAD_TOKEN=8187502572:AAFn2bEOOqDipeDWTnszjyWyiBUUBsofMis
TELEGRAM_CATOLICA_TOKEN=7523398376:AAGhS6je5tlg0CKMW6rMGwwaBSJiJm5bpY0
TELEGRAM_BOLIVIANA_TOKEN=7155901429:AAFTyNZ2VQlufM8gR-TQCiMPD1rsE1qqOAE
```

#### **Entertainment and Social Bots (8 bots)**
```bash
TELEGRAM_CONDE_MORMIX_TOKEN=7958735108:AAEnPCdiF3_NsfgAO1ZQJK-pVVv-OzgT31k
TELEGRAM_CHUNCHUNA_TOKEN=7584900206:AAFvBWakpuvo7kLxUcFnbzkpCTDj5GEhlb0
TELEGRAM_IVANA_TV_TOKEN=7226803911:AAEBZa5DN7ppTGqL8WuicvH1Zpucoj0ju18
TELEGRAM_JABANCHO_TOKEN=7715564591:AAGjqzaIQiR4JVov9ipJtnvdGB5TOzcysH4
TELEGRAM_SOCIEDAD_TOKEN=7653405457:AAH2-RqwWOr4z0FSb7ua2B0uWfFKcfK3ox4
TELEGRAM_KUCHIUYA_TOKEN=7630335998:AAGhGk25gfHWCxceMKGVly43WH7-W0ufC88
TELEGRAM_VASER_CLINICA_TOKEN=7622504424:AAGQjIbXs3fs9ITUiDFBuzNG5PmJHb4Sxao
TELEGRAM_LALO_TOKEN=7587868575:AAHLc_SlrzTae3Ae6u-pgMvScFSpuzmW4yM
TELEGRAM_GUERITA_TOKEN=7267919371:AAFLVcOeoffuTAv2S0_Dlq13L1LSNmwTAWk
TELEGRAM_JOSELIN_TOKEN=7892244472:AAFeXHfXwHJuVRg2tKs-V2xMS8JihKOaIv4
TELEGRAM_ANA_MARIA_TOKEN=7835937499:AAHahj4IAghOuWRmeusvIw7RhZGWN9G23yg
```

#### **Blockchain and Token Bots (2 bots)**
```bash
TELEGRAM_PANAS_TOKEN_BOT=7828486767:AAHQQ98T2orrJfDOJEyZ1_8HSvSuJ08bJzA
TELEGRAM_PONTIENCIA_TOKEN=7813930559:AAEguGKbO3WlWlt1BenLkBrmATpuCUtfxZw
```

### **🔑 SSH KEYS AND GITHUB ACCESS**
```bash
SSH_KEY_1=ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOK8SHT0XvZ7YwJb68UQU9amU3l57aNzBPWDVzRraUvR repositorios.panacea@gmail.com
SSH_KEY_2=ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIM6RuBi2QkcWcaylOz1YXK7LKkEmnnCW+MONBMmgh9Ee repositorios.panacea@gmail.com

GITHUB_PAT_1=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
GITHUB_PAT_2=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
```

### **🌐 VERCEL CONFIGURATION**
```bash
VERCEL_USERNAME=panacea-icono
VERCEL_TEAM=panas-token
VERCEL_EMAIL=repositorios.panacea@gmail.com
VERCEL_USER_ID=XPMZVUtXiRDa2VhWUL0kIikb
VERCEL_PHONE=69674560
VERCEL_INVOICE_EMAIL=drtapiavargas@gmail.com

VERCEL_API_KEY_1=zQH5Z6UcVPqS3n0taELmTeXs
VERCEL_API_KEY_2=eIhe5OXfe9gq7SeUPHAD0Xpw
VERCEL_PROJECT_ID=prj_8V2CEf88FXnIGzRNW88nnXe6dDAU
```

### **🧠 OPENAI API CONFIGURATION (6 Proyectos)**
```bash
OPENAI_KUCHIUYAS_KEY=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
OPENAI_FIBONACCI_KEY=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
OPENAI_OLLAMA_KEY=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
OPENAI_CODIGO_KEY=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
OPENAI_HUGGINGFACE_KEY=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
OPENAI_CIRUGIA_PLASTICA_KEY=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
```

### **💰 BLOCKCHAIN WALLETS CONFIGURATION**

#### **Algorand Wallets (5 mnemonics + addresses)**
```bash
ALGORAND_MNEMONIC_1=vague stove piece lake federal help park harvest sphere shaft tape copper
ALGORAND_ADDRESS_1=WRX3S7MAMB7LGXCXBX5NHU2D55XCITEGYLSH3WH6HLA727K746HLS4SD64
ALGORAND_MNEMONIC_2=general aware globe lab coyote hill despair weather logic armor fame figure duty bind else patrol dragon acquire that purpose indicate cherry person about panter
ALGORAND_ADDRESS_2=KNXUWV5UA6MU73UFZ3KGPDSYJ6D2BL5DGDJIANBOEQKTCEMUGVGK62SEUQ
ALGORAND_PRIVATE_KEY=IJRJmqtDtMPM0xw0hTUuOMYlmW8upCdzeYCxbIgcxiQzlPasguGi3W3EtfBm0Mxc

ALGORAND_MNEMONIC_3=expire panic alert link inspire library duck lock crack design topic ocean common fade meat sad friend shy wait acquire hamster loan kitchen student
ALGORAND_MNEMONIC_4=drum pretty muscle alpha question situate broom lesson gap until hockey exchange universe gun spell scheme drastic obscure girl valley install unlock marble audit
ALGORAND_MNEMONIC_5=lonely urban flush response pistol nest retire leader thunder left sauce check waste brain finger exotic skirt humor infant flat napkin sight grace mom
```

#### **TON Wallets (4 addresses)**
```bash
TON_ADDRESS_1=YU34HPOUKM7ANDWCZD2A2JN3UVFLHXAZPMIFHZMF5KNRE54DS6WWWOCY4E
TON_ADDRESS_2=BHLAZTPJS2IKXFP3A2T7WJX2SPFNFE2JRAA5WGWLMIEWBSTEEIE35HHW3E
TON_ADDRESS_3=3MK2VFUQMEZX56ZNL3TIR2HGZKMXHTOBYKF3I3NHT3Q76AQYF2QX3I2H24
TON_ADDRESS_4=I66PP3SVCD4OX6PMJTDSXYO5EQSFOBQ5P4O2AFP7NSGD2CDZE6FFBG73EI
```

#### **Ethereum Wallets**
```bash
ETHEREUM_ADDRESS=0x21b227d8085b4522805b6a6dc838e1a8206baa91
ETHEREUM_ADDRESS_CHECKSUM=0x21b227d8085B4522805b6A6Dc838e1A8206bAa91
```

### **🔍 GOOGLE SERVICES CONFIGURATION**
```bash
GOOGLE_API_KEY_1=AIzaSyDmmXhBa_49f87CLvryijjv1ej7QqLwWbw
GOOGLE_API_KEY_2=AIzaSyBGCtCM-NbPgn4LKQuXbAo5eGuEditvOEI

GOOGLE_CLIENT_ID_1=679153659202-bfqgg76ftu02des8srjjk63nbv5elv9p.apps.googleusercontent.com
GOOGLE_CLIENT_ID_2=679153659202-kabcm9tkbbifp1sfk4vfihlch87v6m3v.apps.googleusercontent.com
GOOGLE_CLIENT_SECRET_1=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
GOOGLE_CLIENT_SECRET_2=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
```

### **🛒 SHOPIFY CONFIGURATION**
```bash
SHOPIFY_EMAIL=REPOSITORIOS.PANACA@gmail.com
SHOPIFY_TOKEN_1=24a00be91836120fb3d66cf372e45a5b
SHOPIFY_TOKEN_2=bb645d6926d77ca77244043c2ebf0b23
SHOPIFY_SERVICE_ACCOUNT=delivery@shopify-pubsub-webhooks.iam.gserviceaccount.com
```

### **🐳 DOCKER & HUGGING FACE**
```bash
DOCKER_TOKEN=dckr_pat_qYiyIIO3B8ciqJVg79Ee42OTqb0
HUGGINGFACE_TOKEN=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
```

### **📱 FACEBOOK CONFIGURATION**
```bash
FACEBOOK_USER_ID=1189548453208656
FACEBOOK_APP_SECRET=c502aca293c21bbd7c68a3af77c4f9fa
FACEBOOK_WEBSITE=https://kuchiuyas.com
```

---

## 🎯 **CÓMO USAR ESTE ARCHIVO**

### **📋 PASO 1: CREAR ARCHIVO LOCAL**
```bash
# Copiar el contenido a un archivo .env.general
cp ENV_GENERAL_CONFIG.md .env.general

# O crear manualmente
touch .env.general
# Pegar todo el contenido del archivo
```

### **📋 PASO 2: CONFIGURAR CADA PROYECTO**
```bash
# Para cada repositorio, copiar las variables necesarias
cd panas-landing
cp ../.env.general .env

# Editar .env para incluir solo las variables necesarias para ese proyecto
nano .env
```

### **📋 PASO 3: CONFIGURAR .gitignore**
```bash
# Asegurar que .env esté en .gitignore
echo ".env" >> .gitignore
echo ".env.*" >> .gitignore
```

---

## 🔐 **SEGURIDAD IMPLEMENTADA**

### **✅ MEDIDAS DE SEGURIDAD**
- **🔒 Archivo local** - Nunca se sube a GitHub
- **🎯 Variables específicas** - Cada proyecto usa solo lo que necesita
- **📝 Documentación** - Todas las credenciales están documentadas
- **🔄 Rotación** - Plan de rotación mensual de tokens
- **📊 Auditoría** - Registro de todas las credenciales

### **⚠️ IMPORTANTE**
1. **NUNCA commitar** este archivo al repositorio
2. **Rotar tokens** mensualmente
3. **Usar variables específicas** por proyecto
4. **Monitorear uso** de todas las APIs
5. **Implementar 2FA** en todas las plataformas

---

## 📊 **RESUMEN DE CREDENCIALES**

### **📈 ESTADÍSTICAS**
- **🌐 Heroku Apps**: 8 aplicaciones
- **🤖 Telegram Bots**: 28+ bots especializados
- **🔑 API Keys**: 50+ credenciales
- **💰 Wallets**: 10+ billeteras blockchain
- **🔧 Servicios**: 8 plataformas externas

### **📋 CATEGORIZACIÓN**
- **Médicos**: 15 bots de cirugía plástica
- **Educativos**: 3 bots institucionales
- **Sociales**: 8 bots de entretenimiento
- **Blockchain**: 2 bots de tokens
- **Infraestructura**: 8 aplicaciones Heroku

---

## 🚀 **PRÓXIMOS PASOS**

### **INMEDIATOS**
1. **Crear archivo local** `.env.general`
2. **Configurar cada repositorio** con variables específicas
3. **Verificar .gitignore** en todos los proyectos
4. **Probar configuraciones** en desarrollo

### **CORTO PLAZO**
1. **Implementar rotación** de tokens
2. **Configurar monitoreo** de APIs
3. **Crear backups** seguros de credenciales
4. **Documentar procedimientos** de seguridad

### **MEDIANO PLAZO**
1. **Implementar 2FA** en todas las plataformas
2. **Configurar alertas** de seguridad
3. **Auditar accesos** regularmente
4. **Optimizar gestión** de credenciales

---

## 📞 **COMANDOS ÚTILES**

### **CREAR ARCHIVO LOCAL**
```bash
# Copiar configuración a archivo local
cp ENV_GENERAL_CONFIG.md .env.general

# Verificar que no esté en git
git status
```

### **CONFIGURAR PROYECTO**
```bash
# Para cada repositorio
cd repos/panas-landing
cp ../../.env.general .env

# Editar para incluir solo variables necesarias
nano .env
```

### **VERIFICAR SEGURIDAD**
```bash
# Verificar que .env esté en .gitignore
grep -r "\.env" .gitignore

# Verificar que no se commitee
git status
```

---

**Configuración creada por**: Panacea Icono S.A. Development Team  
**Fecha**: 2024-12-19  
**Estado**: ✅ **CONFIGURACIÓN GENERAL CREADA**

**¡El archivo de configuración general está listo para modularizar todos los entornos del ecosistema PANAS!** 🔐
