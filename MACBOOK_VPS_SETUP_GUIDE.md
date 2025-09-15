# 🖥️ MACBOOK VPS SETUP GUIDE - ECOSISTEMA PANAS

## 📅 **Fecha**: 2024-12-19  
## 🎯 **Estado**: **GUÍA DE CONFIGURACIÓN CREADA** ✅

---

## 🎯 **RESUMEN EJECUTIVO**

He creado una guía completa para configurar tu VPS desde tu MacBook. El script automatiza todo el proceso de conexión, transferencia de archivos y configuración del ecosistema PANAS.

### **🖥️ INFORMACIÓN DEL VPS**
- **IP**: 31.97.166.138
- **Usuario**: root
- **Hostname**: srv867213.hstgr.cloud
- **OS**: Ubuntu 24.04 LTS

---

## 🚀 **CONFIGURACIÓN RÁPIDA**

### **📋 PASO 1: EJECUTAR SCRIPT**
```bash
# Navegar al directorio del proyecto
cd /Users/kuchimac/Desktop/PANAS-ECOSYSTEM-ORGANIZED

# Ejecutar el script de configuración
./scripts/.codesight/vps/macbook-vps-setup.sh
```

### **📋 PASO 2: SEGUIR EL MENÚ INTERACTIVO**
El script te mostrará un menú con las siguientes opciones:

```
🖥️  PANAS VPS SETUP MENU
============================================

Selecciona una opción:

1. 🔧 Setup VPS Ubuntu 24.04 (Completo)
2. 🛡️  Firewall & Security
3. 🐳 Docker & Docker Compose
4. 💾 Backup Automation
5. 🤖 N8N Automation Setup
6. 🔄 Ejecutar todo automáticamente
7. 📊 Verificar estado del VPS
8. 🔍 Ver logs del VPS
9. 🚪 Salir
```

---

## 🔧 **FUNCIONALIDADES DEL SCRIPT**

### **✅ CONFIGURACIÓN AUTOMÁTICA**
- **🔑 SSH Setup** - Configuración automática de SSH con alias
- **📁 Transferencia de archivos** - Todos los scripts se transfieren automáticamente
- **🔧 Estructura de directorios** - Creación automática en el VPS
- **🔗 Enlaces simbólicos** - Comandos fáciles de acceso

### **✅ MENÚ INTERACTIVO**
- **🔧 Setup completo** - Configuración paso a paso
- **🛡️ Seguridad** - Firewall y configuración de seguridad
- **🐳 Docker** - Configuración de contenedores
- **💾 Backups** - Sistema de backups automáticos
- **🤖 N8N** - Automatización del ecosistema

### **✅ MONITOREO Y VERIFICACIÓN**
- **📊 Estado del VPS** - Verificación de servicios y recursos
- **🔍 Logs en tiempo real** - Monitoreo de logs del sistema
- **💾 Backup automático** - Respaldos del VPS
- **🔄 Sincronización** - Actualización de archivos

---

## 🔑 **CONFIGURACIÓN SSH AUTOMÁTICA**

### **📋 ALIAS SSH CREADO**
El script crea automáticamente un alias SSH llamado `panas-vps` que puedes usar:

```bash
# Conexión directa al VPS
ssh panas-vps

# Ejecutar comandos remotos
ssh panas-vps "ls -la /opt/panas"

# Transferir archivos
scp archivo.txt panas-vps:/opt/panas/
```

### **📋 CONFIGURACIÓN EN ~/.ssh/config**
```bash
Host panas-vps
    HostName 31.97.166.138
    User root
    Port 22
    IdentityFile ~/.ssh/id_rsa
    IdentitiesOnly yes
    ServerAliveInterval 60
    ServerAliveCountMax 3
    StrictHostKeyChecking no
    UserKnownHostsFile /dev/null
```

---

## 📦 **ARCHIVOS TRANSFERIDOS**

### **🔧 SCRIPTS PRINCIPALES**
- `setup-vps-ubuntu24.sh` - Configuración completa del VPS
- `firewall-security.sh` - Configuración de seguridad
- `docker-compose-setup.sh` - Configuración de Docker
- `backup-automation.sh` - Sistema de backups
- `n8n-automation-setup.sh` - Configuración de N8N

### **⚙️ ARCHIVOS DE CONFIGURACIÓN**
- `.env.general` - Variables de entorno del ecosistema
- Estructura completa de directorios PANAS

### **🔗 COMANDOS DE ACCESO RÁPIDO**
Después de la configuración, tendrás estos comandos disponibles en el VPS:

```bash
# Comandos de acceso rápido
panas-setup    # Setup completo del VPS
panas-security # Configuración de seguridad
panas-docker   # Configuración de Docker
panas-backup   # Sistema de backups
panas-n8n      # Configuración de N8N
```

---

## 🎯 **OPCIONES DE EJECUCIÓN**

### **🚀 CONFIGURACIÓN COMPLETA AUTOMÁTICA**
```bash
# Opción 6 del menú - Ejecuta todo automáticamente
./scripts/.codesight/vps/macbook-vps-setup.sh
# Seleccionar opción 6
```

### **🔧 CONFIGURACIÓN PASO A PASO**
```bash
# Ejecutar cada paso individualmente
./scripts/.codesight/vps/macbook-vps-setup.sh
# Seleccionar opciones 1-5 en orden
```

### **📊 SOLO MONITOREO**
```bash
# Solo monitorear el VPS
./scripts/.codesight/vps/macbook-vps-setup.sh --monitor
```

### **🔄 SOLO SINCRONIZACIÓN**
```bash
# Solo sincronizar archivos
./scripts/.codesight/vps/macbook-vps-setup.sh --sync
```

### **💾 SOLO BACKUP**
```bash
# Solo crear backup
./scripts/.codesight/vps/macbook-vps-setup.sh --backup
```

---

## 🔧 **OPCIONES AVANZADAS**

### **📋 MENÚ AVANZADO**
```bash
# Acceder a opciones avanzadas
./scripts/.codesight/vps/macbook-vps-setup.sh --advanced
```

**Opciones disponibles:**
- 🔄 Sincronizar archivos con VPS
- 💾 Crear backup del VPS
- 📊 Monitorear VPS en tiempo real
- 🔍 Ejecutar comando personalizado
- 🚪 Volver al menú principal

### **🔍 COMANDOS PERSONALIZADOS**
```bash
# Ejecutar comando personalizado en el VPS
ssh panas-vps "tu_comando_aqui"

# Ejemplo: Verificar estado de Docker
ssh panas-vps "docker ps"

# Ejemplo: Ver logs de un servicio
ssh panas-vps "journalctl -u nginx -f"
```

---

## 📊 **MONITOREO EN TIEMPO REAL**

### **🖥️ INFORMACIÓN MOSTRADA**
- **VPS Information** - Hostname, IP, uptime
- **System Resources** - CPU, memoria, disco
- **Services Status** - Estado de servicios críticos
- **Docker Status** - Contenedores ejecutándose
- **N8N Status** - Estado de automatización

### **🔄 ACTUALIZACIÓN AUTOMÁTICA**
El monitor se actualiza cada 30 segundos automáticamente.

---

## 💾 **SISTEMA DE BACKUPS**

### **📦 BACKUPS AUTOMÁTICOS**
- **Configuraciones** - Archivos de configuración
- **Scripts** - Todos los scripts de automatización
- **Logs** - Logs del sistema y PANAS
- **Base de datos** - Backup de PostgreSQL (si existe)

### **📁 UBICACIÓN DE BACKUPS**
```bash
# Backups se guardan en:
~/Desktop/PANAS-VPS-Backups/YYYYMMDD_HHMMSS/
```

---

## 🚨 **SOLUCIÓN DE PROBLEMAS**

### **❌ ERRORES COMUNES**

#### **Problema: No se puede conectar por SSH**
```bash
# Solución: Verificar conexión
ping 31.97.166.138

# Verificar SSH
ssh -v root@31.97.166.138
```

#### **Problema: Clave SSH no encontrada**
```bash
# El script genera automáticamente una clave SSH
# Si necesitas generar manualmente:
ssh-keygen -t rsa -b 4096 -f ~/.ssh/id_rsa -N ""
```

#### **Problema: Permisos denegados**
```bash
# Verificar permisos del script
chmod +x scripts/.codesight/vps/macbook-vps-setup.sh

# Verificar permisos SSH
chmod 700 ~/.ssh
chmod 600 ~/.ssh/id_rsa
```

### **🔍 VERIFICACIONES**
```bash
# Verificar estado del VPS
ssh panas-vps "systemctl status nginx postgresql redis-server docker"

# Verificar Docker
ssh panas-vps "docker ps"

# Verificar N8N
ssh panas-vps "pm2 status panas-n8n"
```

---

## 📋 **CHECKLIST DE CONFIGURACIÓN**

### **✅ ANTES DE EJECUTAR**
- [ ] Conexión a internet estable
- [ ] Acceso SSH al VPS (31.97.166.138)
- [ ] VPS ejecutándose y accesible
- [ ] Scripts en el directorio correcto

### **✅ DESPUÉS DE EJECUTAR**
- [ ] Conexión SSH establecida
- [ ] Archivos transferidos correctamente
- [ ] Scripts ejecutables en el VPS
- [ ] Servicios configurados y ejecutándose
- [ ] N8N accesible en https://31.97.166.138:5678
- [ ] Backups funcionando correctamente

---

## 🎯 **PRÓXIMOS PASOS**

### **INMEDIATOS**
1. **Ejecutar el script** de configuración
2. **Seguir el menú interactivo** paso a paso
3. **Verificar** que todos los servicios estén funcionando
4. **Probar** las automatizaciones de N8N

### **CORTO PLAZO**
1. **Configurar dominios** y DNS
2. **Desplegar aplicaciones** PANAS
3. **Configurar SSL** para todos los servicios
4. **Probar backups** y restauración

### **MEDIANO PLAZO**
1. **Optimizar performance** del VPS
2. **Configurar alertas** y notificaciones
3. **Implementar monitoreo** avanzado
4. **Documentar** procedimientos operativos

---

## 📞 **COMANDOS ÚTILES**

### **🔗 CONEXIÓN SSH**
```bash
# Conexión básica
ssh root@31.97.166.138

# Con alias (después de configuración)
ssh panas-vps

# Ejecutar comando remoto
ssh panas-vps "comando_a_ejecutar"
```

### **📁 TRANSFERENCIA DE ARCHIVOS**
```bash
# Subir archivo
scp archivo.txt panas-vps:/opt/panas/

# Descargar archivo
scp panas-vps:/opt/panas/archivo.txt ./

# Sincronizar directorio
rsync -avz directorio/ panas-vps:/opt/panas/directorio/
```

### **🔍 MONITOREO**
```bash
# Ver estado del sistema
ssh panas-vps "htop"

# Ver logs en tiempo real
ssh panas-vps "tail -f /var/log/syslog"

# Ver estado de servicios
ssh panas-vps "systemctl status nginx postgresql redis-server docker"
```

---

**Guía creada por**: Panacea Icono S.A. Development Team  
**Fecha**: 2024-12-19  
**Estado**: ✅ **GUÍA COMPLETA CREADA**

**¡Tu MacBook está listo para configurar el VPS del ecosistema PANAS!** 🚀
