# Despliegue en VPS Hostinger - PANAS Real Estate Tokenization

Guía completa para desplegar el sistema de tokenización inmobiliaria en tu VPS de Hostinger.

## 🖥️ Información del VPS

- **IP**: 31.97.166.138
- **Sistema**: Ubuntu 24.04.3 LTS
- **Usuario**: root
- **SSH**: Habilitado

## 🚀 Instalación Rápida

### 1. Conectar al VPS
```bash
ssh root@31.97.166.138
```

### 2. Descargar e instalar
```bash
# Descargar el proyecto
git clone https://github.com/panas-ecosystem/real-estate-tokenization.git
cd real-estate-tokenization

# Hacer ejecutables los scripts
chmod +x *.sh

# Ejecutar instalación
./install-vps.sh
```

### 3. Configurar la aplicación
```bash
# Cambiar al usuario panas
sudo su - panas
cd /opt/panas-real-estate

# Ejecutar configuración
./setup-vps.sh
```

### 4. Desplegar
```bash
# Volver a root para configurar Nginx
exit

# Ejecutar despliegue
./deploy-vps.sh
```

### 5. Configurar blockchain (opcional)
```bash
# Cambiar al usuario panas
sudo su - panas
cd /opt/panas-real-estate

# Configurar credenciales
./configure-blockchain.sh
```

## 🔧 Configuración Manual

### Variables de Entorno

Edita el archivo `.env` en `/opt/panas-real-estate/`:

```env
# Configuración del Servidor
PORT=5000
NODE_ENV=production

# Base de Datos MongoDB
MONGODB_URI=mongodb://panas_user:panas_secure_password_2024@localhost:27017/panas_real_estate

# JWT
JWT_SECRET=panas_real_estate_jwt_secret_2024_very_secure_key

# Algorand (configurar con tus credenciales)
ALGORAND_NETWORK=testnet
ALGORAND_ALGOD_TOKEN=tu_token_aqui
ALGORAND_ALGOD_SERVER=https://testnet-api.algonode.cloud
ALGORAND_INDEXER_SERVER=https://testnet-idx.algonode.cloud
ALGORAND_CREATOR_MNEMONIC=tu_mnemonic_aqui

# TON (configurar con tus credenciales)
TON_NETWORK=testnet
TON_API_KEY=tu_api_key_aqui
TON_RPC_ENDPOINT=https://testnet.toncenter.com/api/v2/jsonrpc
TON_WALLET_MNEMONIC=tu_mnemonic_aqui

# CORS
CORS_ORIGIN=*
```

### Configuración de Nginx

El archivo de configuración se encuentra en `/etc/nginx/sites-available/panas-real-estate`.

### Configuración de SSL (con dominio)

Si tienes un dominio configurado:

```bash
# Instalar certificado SSL
sudo certbot --nginx -d tu-dominio.com -d www.tu-dominio.com
```

## 📊 Monitoreo

### Ver estado del sistema
```bash
./monitor-vps.sh
```

### Comandos PM2
```bash
# Ver estado
pm2 status

# Ver logs
pm2 logs panas-real-estate

# Reiniciar
pm2 restart panas-real-estate

# Parar
pm2 stop panas-real-estate

# Iniciar
pm2 start panas-real-estate
```

### Comandos del sistema
```bash
# Ver estado de servicios
sudo systemctl status mongod
sudo systemctl status nginx

# Reiniciar servicios
sudo systemctl restart mongod
sudo systemctl restart nginx

# Ver logs
sudo journalctl -u mongod -f
sudo journalctl -u nginx -f
```

## 🔗 URLs de Acceso

- **Aplicación Principal**: http://31.97.166.138
- **API**: http://31.97.166.138/api
- **Health Check**: http://31.97.166.138/api/health
- **Documentación**: http://31.97.166.138/api/info

## 🛠️ Mantenimiento

### Backup Automático

El sistema está configurado para hacer backup automático diario a las 2:00 AM.

- **Ubicación**: `/opt/backups/`
- **Contenido**: Base de datos MongoDB + archivos de uploads
- **Retención**: 7 días

### Actualización de la Aplicación

```bash
# Cambiar al usuario panas
sudo su - panas
cd /opt/panas-real-estate

# Actualizar código
git pull origin main

# Instalar nuevas dependencias
npm install

# Recompilar
npm run build

# Reiniciar aplicación
pm2 restart panas-real-estate
```

### Logs

- **Aplicación**: `/var/log/panas-real-estate/`
- **Nginx**: `/var/log/nginx/`
- **MongoDB**: `/var/log/mongodb/`
- **Sistema**: `journalctl`

## 🔐 Seguridad

### Firewall
```bash
# Ver reglas activas
sudo ufw status

# Agregar regla
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw allow 22/tcp
```

### SSL/TLS
- Certificados Let's Encrypt automáticos
- Renovación automática configurada
- Headers de seguridad habilitados

### Base de Datos
- Usuario específico para la aplicación
- Permisos limitados (solo readWrite)
- Conexión local únicamente

## 🚨 Solución de Problemas

### La aplicación no responde
```bash
# Verificar estado
pm2 status

# Ver logs
pm2 logs panas-real-estate

# Reiniciar
pm2 restart panas-real-estate
```

### Error de base de datos
```bash
# Verificar MongoDB
sudo systemctl status mongod

# Ver logs
sudo journalctl -u mongod -f

# Reiniciar
sudo systemctl restart mongod
```

### Error de Nginx
```bash
# Verificar configuración
sudo nginx -t

# Ver logs
sudo tail -f /var/log/nginx/error.log

# Reiniciar
sudo systemctl restart nginx
```

### Problemas de SSL
```bash
# Verificar certificados
sudo certbot certificates

# Renovar certificados
sudo certbot renew

# Probar renovación
sudo certbot renew --dry-run
```

## 📞 Soporte

Si encuentras problemas:

1. **Verificar logs**: `./monitor-vps.sh`
2. **Revisar estado**: `pm2 status`
3. **Reiniciar servicios**: `pm2 restart panas-real-estate`
4. **Contactar soporte**: soporte@panas-ecosystem.com

## 🔄 Actualizaciones

Para mantener el sistema actualizado:

```bash
# Actualizar sistema
sudo apt update && sudo apt upgrade -y

# Actualizar aplicación
sudo su - panas
cd /opt/panas-real-estate
git pull origin main
npm install
npm run build
pm2 restart panas-real-estate
```

---

**¡Tu sistema de tokenización inmobiliaria está listo para usar!** 🎉
