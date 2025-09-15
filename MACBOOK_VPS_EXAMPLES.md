# 🖥️ MACBOOK VPS EXAMPLES - ECOSISTEMA PANAS

## 📅 **Fecha**: 2024-12-19  
## 🎯 **Estado**: **EJEMPLOS DE SCRIPTS CREADOS** ✅

---

## 🎯 **RESUMEN EJECUTIVO**

He creado varios scripts de ejemplo para automatizar tareas específicas en tu VPS desde tu MacBook. Estos scripts te permiten conectarte, transferir archivos y ejecutar configuraciones de manera profesional.

### **🖥️ INFORMACIÓN DEL VPS**
- **IP**: 31.97.166.138
- **Usuario**: root
- **Hostname**: srv867213.hstgr.cloud

---

## 🚀 **PASOS PARA USAR DESDE TU MACBOOK**

### **📋 PASO 1: ABRIR TERMINAL**
```bash
# Abrir Terminal en tu MacBook
# Navegar al directorio del proyecto
cd /Users/kuchimac/Desktop/PANAS-ECOSYSTEM-ORGANIZED
```

### **📋 PASO 2: CONECTARSE AL VPS**
```bash
# Conectarse al VPS por SSH
ssh root@31.97.166.138
```

### **📋 PASO 3: TRANSFERIR SCRIPT**
```bash
# Desde tu MacBook (en otra terminal)
scp scripts/.codesight/vps/example-scripts/system-info.sh root@31.97.166.138:/root/
```

### **📋 PASO 4: EJECUTAR SCRIPT**
```bash
# En el VPS (ya conectado por SSH)
bash /root/system-info.sh
```

---

## 📊 **SCRIPTS DE EJEMPLO CREADOS**

### **🔧 1. SYSTEM INFO SCRIPT**
**Archivo**: `scripts/.codesight/vps/example-scripts/system-info.sh`

#### **✅ FUNCIONALIDADES**
- **📊 Información del sistema** - Hostname, IP, OS, kernel
- **💻 Hardware** - CPU, memoria, disco
- **🌐 Red** - Interfaces de red, IP pública
- **🔧 Servicios** - Estado de servicios críticos
- **🐳 Docker** - Información de contenedores
- **🛡️ Seguridad** - Firewall, SSH, Fail2Ban
- **🎯 PANAS** - Estado del ecosistema PANAS

#### **🚀 COMANDO DE USO**
```bash
# Transferir desde MacBook
scp scripts/.codesight/vps/example-scripts/system-info.sh root@31.97.166.138:/root/

# Ejecutar en VPS
ssh root@31.97.166.138
bash /root/system-info.sh
```

---

### **⚡ 2. QUICK SETUP SCRIPT**
**Archivo**: `scripts/.codesight/vps/example-scripts/quick-setup.sh`

#### **✅ FUNCIONALIDADES**
- **🔧 Configuración rápida** - Actualización del sistema
- **🐳 Docker** - Instalación automática de Docker
- **🔒 Seguridad básica** - UFW, SSH, Fail2Ban
- **📁 Estructura PANAS** - Creación de directorios
- **🌐 Nginx básico** - Configuración web básica
- **🗄️ PostgreSQL** - Base de datos configurada
- **🔴 Redis** - Cache configurado
- **📊 Monitoreo** - Herramientas básicas

#### **🚀 COMANDO DE USO**
```bash
# Transferir desde MacBook
scp scripts/.codesight/vps/example-scripts/quick-setup.sh root@31.97.166.138:/root/

# Ejecutar en VPS
ssh root@31.97.166.138
bash /root/quick-setup.sh
```

---

### **🚀 3. DEPLOY APP SCRIPT**
**Archivo**: `scripts/.codesight/vps/example-scripts/deploy-app.sh`

#### **✅ FUNCIONALIDADES**
- **📁 Preparación de aplicación** - Clonado de repositorios
- **🐳 Docker** - Creación de Dockerfile y docker-compose.yml
- **🌐 Nginx** - Configuración automática de proxy
- **🚀 Despliegue** - Construcción y ejecución de contenedores
- **🔍 Verificación** - Health checks y validaciones
- **📊 Estado** - Monitoreo de aplicaciones desplegadas

#### **🚀 COMANDO DE USO**
```bash
# Transferir desde MacBook
scp scripts/.codesight/vps/example-scripts/deploy-app.sh root@31.97.166.138:/root/

# Ejecutar en VPS
ssh root@31.97.166.138
bash /root/deploy-app.sh panas-landing 3000 https://github.com/panacea-icono/panas-landing.git
```

---

## 🔧 **EJEMPLOS DE AUTOMATIZACIÓN**

### **📊 EJEMPLO 1: VERIFICAR ESTADO DEL VPS**
```bash
# Desde tu MacBook
scp scripts/.codesight/vps/example-scripts/system-info.sh root@31.97.166.138:/root/
ssh root@31.97.166.138 "bash /root/system-info.sh"
```

### **⚡ EJEMPLO 2: CONFIGURACIÓN RÁPIDA**
```bash
# Desde tu MacBook
scp scripts/.codesight/vps/example-scripts/quick-setup.sh root@31.97.166.138:/root/
ssh root@31.97.166.138 "bash /root/quick-setup.sh"
```

### **🚀 EJEMPLO 3: DESPLEGAR APLICACIÓN**
```bash
# Desde tu MacBook
scp scripts/.codesight/vps/example-scripts/deploy-app.sh root@31.97.166.138:/root/
ssh root@31.97.166.138 "bash /root/deploy-app.sh medical-app 3002"
```

---

## 🔑 **CONFIGURACIÓN SSH AVANZADA**

### **📋 CREAR ALIAS SSH**
```bash
# En tu MacBook, editar ~/.ssh/config
nano ~/.ssh/config

# Agregar configuración
Host panas-vps
    HostName 31.97.166.138
    User root
    Port 22
    IdentityFile ~/.ssh/id_rsa
    ServerAliveInterval 60
    ServerAliveCountMax 3
```

### **🔑 USAR ALIAS**
```bash
# Conexión simplificada
ssh panas-vps

# Transferir archivos
scp archivo.txt panas-vps:/root/

# Ejecutar comandos remotos
ssh panas-vps "bash /root/script.sh"
```

---

## 📦 **TRANSFERENCIA DE MÚLTIPLES ARCHIVOS**

### **📁 TRANSFERIR TODOS LOS SCRIPTS**
```bash
# Desde tu MacBook
scp -r scripts/.codesight/vps/example-scripts/ root@31.97.166.138:/root/panas-scripts/
```

### **🔄 SINCRONIZACIÓN CON RSYNC**
```bash
# Sincronizar directorio completo
rsync -avz scripts/.codesight/vps/ root@31.97.166.138:/opt/panas/scripts/.codesight/vps/
```

---

## 🎯 **AUTOMATIZACIÓN AVANZADA**

### **📝 CREAR SCRIPT MAESTRO**
```bash
# Crear script en tu MacBook
cat > deploy-all.sh << 'EOF'
#!/bin/bash

VPS_IP="31.97.166.138"
VPS_USER="root"

echo "🚀 Desplegando todos los scripts al VPS..."

# Transferir scripts
scp -r scripts/.codesight/vps/example-scripts/ $VPS_USER@$VPS_IP:/root/panas-scripts/

# Ejecutar configuración rápida
ssh $VPS_USER@$VPS_IP "bash /root/panas-scripts/quick-setup.sh"

# Verificar estado
ssh $VPS_USER@$VPS_IP "bash /root/panas-scripts/system-info.sh"

echo "✅ Despliegue completado!"
EOF

chmod +x deploy-all.sh
./deploy-all.sh
```

### **🔄 AUTOMATIZACIÓN CON CRON**
```bash
# Crear script de monitoreo automático
cat > monitor-vps.sh << 'EOF'
#!/bin/bash

VPS_IP="31.97.166.138"
LOG_FILE="~/Desktop/PANAS-VPS-Monitor.log"

echo "$(date): Verificando estado del VPS..." >> $LOG_FILE
ssh root@$VPS_IP "bash /root/system-info.sh" >> $LOG_FILE
echo "---" >> $LOG_FILE
EOF

chmod +x monitor-vps.sh

# Agregar a cron (opcional)
# crontab -e
# */30 * * * * /Users/kuchimac/Desktop/PANAS-ECOSYSTEM-ORGANIZED/monitor-vps.sh
```

---

## 📊 **MONITOREO Y VERIFICACIÓN**

### **🔍 VERIFICAR CONEXIÓN**
```bash
# Verificar conectividad
ping 31.97.166.138

# Verificar SSH
ssh -o ConnectTimeout=10 root@31.97.166.138 exit
```

### **📊 VERIFICAR SERVICIOS**
```bash
# Verificar estado de servicios
ssh root@31.97.166.138 "systemctl status nginx postgresql redis-server docker"

# Verificar Docker
ssh root@31.97.166.138 "docker ps"

# Verificar espacio en disco
ssh root@31.97.166.138 "df -h"
```

### **📋 VERIFICAR LOGS**
```bash
# Ver logs del sistema
ssh root@31.97.166.138 "tail -f /var/log/syslog"

# Ver logs de Nginx
ssh root@31.97.166.138 "tail -f /var/log/nginx/access.log"

# Ver logs de Docker
ssh root@31.97.166.138 "docker logs panas-landing"
```

---

## 🚨 **SOLUCIÓN DE PROBLEMAS**

### **❌ ERRORES COMUNES**

#### **Problema: Connection refused**
```bash
# Verificar que el VPS esté ejecutándose
ping 31.97.166.138

# Verificar puerto SSH
nmap -p 22 31.97.166.138
```

#### **Problema: Permission denied**
```bash
# Verificar clave SSH
ssh-keygen -l -f ~/.ssh/id_rsa.pub

# Copiar clave pública al VPS
ssh-copy-id root@31.97.166.138
```

#### **Problema: Script no ejecutable**
```bash
# Hacer script ejecutable en el VPS
ssh root@31.97.166.138 "chmod +x /root/script.sh"
```

### **🔍 DEBUGGING**
```bash
# Ejecutar script con debug
ssh root@31.97.166.138 "bash -x /root/script.sh"

# Ver logs detallados
ssh root@31.97.166.138 "journalctl -f"
```

---

## 📋 **CHECKLIST DE AUTOMATIZACIÓN**

### **✅ ANTES DE EJECUTAR**
- [x] Conexión SSH establecida
- [x] Scripts transferidos al VPS
- [x] Permisos de ejecución configurados
- [x] VPS accesible y funcionando

### **✅ DESPUÉS DE EJECUTAR**
- [ ] Scripts ejecutados correctamente
- [ ] Servicios configurados y ejecutándose
- [ ] Aplicaciones desplegadas (si aplica)
- [ ] Logs verificados
- [ ] Estado del sistema verificado

---

## 🎯 **PRÓXIMOS PASOS**

### **INMEDIATOS**
1. **Probar scripts** de ejemplo
2. **Personalizar** según tus necesidades
3. **Crear scripts adicionales** para tareas específicas
4. **Automatizar** procesos repetitivos

### **CORTO PLAZO**
1. **Configurar alias SSH** para acceso fácil
2. **Implementar monitoreo** automático
3. **Crear backups** automáticos
4. **Documentar** procedimientos

### **MEDIANO PLAZO**
1. **Implementar CI/CD** desde MacBook
2. **Configurar alertas** automáticas
3. **Optimizar** scripts de automatización
4. **Escalar** a múltiples VPS

---

**Ejemplos creados por**: Panacea Icono S.A. Development Team  
**Fecha**: 2024-12-19  
**Estado**: ✅ **EJEMPLOS COMPLETOS CREADOS**

**¡Tu MacBook está listo para automatizar tareas en el VPS del ecosistema PANAS!** 🚀
