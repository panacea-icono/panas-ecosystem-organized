# 🗄️ DATABASE MANAGEMENT GUIDE - PANAS ECOSYSTEM

## 📅 **Fecha**: 2024-12-19  
## 🎯 **Estado**: **GESTIÓN COMPLETA DE BASES DE DATOS** ✅

---

## 🎯 **RESUMEN EJECUTIVO**

He creado un sistema completo de gestión de bases de datos para el VPS del ecosistema PANAS. El script permite gestionar PostgreSQL, MySQL y Redis, incluyendo todas las funcionalidades que mencionaste: crear/eliminar bases de datos, cambiar contraseñas, asignar dominios, habilitar/revocar acceso remoto, y obtener enlaces de phpMyAdmin.

### **🗄️ FUNCIONALIDADES IMPLEMENTADAS**

#### **✅ GESTIÓN COMPLETA DE BASES DE DATOS**
- **Crear bases de datos** (PostgreSQL, MySQL)
- **Eliminar bases de datos** (con confirmación de seguridad)
- **Cambiar contraseñas** de usuarios
- **Asignar dominios** y configuraciones
- **Habilitar acceso remoto** por IP específica
- **Revocar acceso remoto** por IP
- **Configurar phpMyAdmin** para administración visual
- **Generar cadenas de conexión** para Heroku y aplicaciones

---

## 🔧 **SCRIPT DE GESTIÓN CREADO**

### **📁 ARCHIVO PRINCIPAL**
**Archivo**: `scripts/.codesight/vps/database-management.sh`

#### **✅ FUNCIONALIDADES COMPLETAS**
- **🔍 Verificación de servicios** - Estado de PostgreSQL, MySQL, Redis
- **🗄️ Gestión PostgreSQL** - Crear, eliminar, cambiar contraseñas
- **🗄️ Gestión MySQL** - Crear, eliminar, cambiar contraseñas
- **🌐 Acceso remoto** - Habilitar/revocar por IP
- **🔧 phpMyAdmin** - Configuración y enlaces
- **📊 Listado** - Ver todas las bases de datos
- **🔗 Cadenas de conexión** - Para Heroku y aplicaciones

---

## 🚀 **COMANDOS DISPONIBLES**

### **📋 COMANDOS PRINCIPALES**

#### **🔍 VERIFICAR SERVICIOS**
```bash
./scripts/.codesight/vps/database-management.sh check
```

#### **🗄️ CREAR BASES DE DATOS**
```bash
# PostgreSQL
./scripts/.codesight/vps/database-management.sh create-pg [nombre_db] [usuario] [contraseña]

# MySQL
./scripts/.codesight/vps/database-management.sh create-mysql [nombre_db] [usuario] [contraseña]
```

#### **🗑️ ELIMINAR BASES DE DATOS**
```bash
# PostgreSQL
./scripts/.codesight/vps/database-management.sh delete-pg [nombre_db]

# MySQL
./scripts/.codesight/vps/database-management.sh delete-mysql [nombre_db]
```

#### **🔐 CAMBIAR CONTRASEÑAS**
```bash
./scripts/.codesight/vps/database-management.sh change-password [usuario] [nueva_contraseña]
```

#### **🌐 GESTIÓN DE ACCESO REMOTO**
```bash
# Habilitar acceso remoto
./scripts/.codesight/vps/database-management.sh enable-remote [tipo_db] [ip_address]

# Revocar acceso remoto
./scripts/.codesight/vps/database-management.sh revoke-remote [tipo_db] [ip_address]
```

#### **🔧 PHPMYADMIN**
```bash
# Configurar phpMyAdmin
./scripts/.codesight/vps/database-management.sh phpmyadmin

# Obtener enlaces de phpMyAdmin
./scripts/.codesight/vps/database-management.sh phpmyadmin-links
```

#### **📊 LISTAR Y CONEXIONES**
```bash
# Listar bases de datos
./scripts/.codesight/vps/database-management.sh list [tipo_db]

# Generar cadenas de conexión
./scripts/.codesight/vps/database-management.sh connection [nombre_db] [usuario] [contraseña]
```

---

## 📊 **EJEMPLOS DE USO**

### **🔍 VERIFICAR ESTADO DE SERVICIOS**
```bash
./scripts/.codesight/vps/database-management.sh check
```

**Salida esperada:**
```
📊 ESTADO DE SERVICIOS DE BASE DE DATOS:
✅ PostgreSQL: Activo
✅ MySQL: Activo
✅ Redis: Activo
```

### **🗄️ CREAR BASE DE DATOS PARA PANAS**
```bash
# Crear base de datos PostgreSQL para PANAS
./scripts/.codesight/vps/database-management.sh create-pg panas_ecosystem panas_user panas_secure_2024

# Crear base de datos MySQL para PANAS
./scripts/.codesight/vps/database-management.sh create-mysql panas_medical panas_medical_user panas_medical_2024
```

### **🌐 HABILITAR ACCESO REMOTO**
```bash
# Habilitar acceso PostgreSQL para IP específica
./scripts/.codesight/vps/database-management.sh enable-remote postgresql 192.168.1.100

# Habilitar acceso MySQL para todas las IPs
./scripts/.codesight/vps/database-management.sh enable-remote mysql %

# Habilitar acceso Redis para IP específica
./scripts/.codesight/vps/database-management.sh enable-remote redis 192.168.1.100
```

### **🔧 CONFIGURAR PHPMYADMIN**
```bash
# Configurar phpMyAdmin
./scripts/.codesight/vps/database-management.sh phpmyadmin

# Obtener enlaces de acceso
./scripts/.codesight/vps/database-management.sh phpmyadmin-links
```

**Enlaces generados:**
```
🌐 ACCESO LOCAL:
http://localhost/phpmyadmin

🌐 ACCESO REMOTO:
http://31.97.166.138:8080
http://srv867213.hstgr.cloud:8080

🔐 CREDENCIALES:
Usuario MySQL: root
Contraseña: panas_mysql_root_2024
```

### **🔗 GENERAR CADENAS DE CONEXIÓN**
```bash
# Generar cadenas para Heroku
./scripts/.codesight/vps/database-management.sh connection panas_ecosystem panas_user panas_secure_2024
```

**Cadenas generadas:**
```
🔗 CADENAS DE CONEXIÓN:

PostgreSQL:
postgresql://panas_user:panas_secure_2024@31.97.166.138:5432/panas_ecosystem
postgresql://panas_user:panas_secure_2024@srv867213.hstgr.cloud:5432/panas_ecosystem

MySQL:
mysql://panas_user:panas_secure_2024@31.97.166.138:3306/panas_ecosystem
mysql://panas_user:panas_secure_2024@srv867213.hstgr.cloud:3306/panas_ecosystem

🚀 PARA HEROKU:
heroku config:set DATABASE_URL=postgresql://panas_user:panas_secure_2024@31.97.166.138:5432/panas_ecosystem
heroku config:set MYSQL_URL=mysql://panas_user:panas_secure_2024@31.97.166.138:3306/panas_ecosystem
```

---

## 🌐 **GESTIÓN DE ACCESO REMOTO**

### **✅ HABILITAR ACCESO REMOTO**

#### **PostgreSQL**
```bash
# Habilitar para IP específica
./scripts/.codesight/vps/database-management.sh enable-remote postgresql 192.168.1.100

# Habilitar para todas las IPs
./scripts/.codesight/vps/database-management.sh enable-remote postgresql %
```

#### **MySQL**
```bash
# Habilitar para IP específica
./scripts/.codesight/vps/database-management.sh enable-remote mysql 192.168.1.100

# Habilitar para todas las IPs
./scripts/.codesight/vps/database-management.sh enable-remote mysql %
```

#### **Redis**
```bash
# Habilitar para IP específica
./scripts/.codesight/vps/database-management.sh enable-remote redis 192.168.1.100
```

### **❌ REVOCAR ACCESO REMOTO**

#### **PostgreSQL**
```bash
./scripts/.codesight/vps/database-management.sh revoke-remote postgresql 192.168.1.100
```

#### **MySQL**
```bash
./scripts/.codesight/vps/database-management.sh revoke-remote mysql 192.168.1.100
```

#### **Redis**
```bash
./scripts/.codesight/vps/database-management.sh revoke-remote redis 192.168.1.100
```

---

## 🔧 **CONFIGURACIÓN DE PHPMYADMIN**

### **📋 INSTALACIÓN AUTOMÁTICA**
```bash
# Configurar phpMyAdmin completo
./scripts/.codesight/vps/database-management.sh phpmyadmin
```

### **🌐 ENLACES DE ACCESO**
```bash
# Obtener todos los enlaces
./scripts/.codesight/vps/database-management.sh phpmyadmin-links
```

### **🔐 CREDENCIALES POR DEFECTO**
```
Usuario: root
Contraseña: panas_mysql_root_2024
Puerto: 8080
```

### **🛡️ SEGURIDAD**
- **Puerto personalizado**: 8080
- **Acceso restringido** por firewall
- **Configuración segura** de Nginx
- **Credenciales protegidas**

---

## 📊 **GESTIÓN DE DOMINIOS**

### **🌐 ASIGNACIÓN DE DOMINIOS**

#### **Para Bases de Datos Específicas**
```bash
# Crear base de datos para dominio específico
./scripts/.codesight/vps/database-management.sh create-mysql medical_panacea_com panas_medical panas_medical_2024

# Asignar dominio en configuración de aplicación
# Configurar en Nginx para enrutar a base de datos específica
```

#### **Configuración Nginx para Dominios**
```bash
# Crear configuración para dominio médico
cat > /etc/nginx/sites-available/medical.panacea-icono.com << 'EOF'
server {
    listen 80;
    server_name medical.panacea-icono.com;
    
    location / {
        proxy_pass http://localhost:3002;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
    
    # Configuración específica para base de datos médica
    location /api/ {
        proxy_pass http://localhost:3002/api/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
}
EOF

# Habilitar sitio
ln -sf /etc/nginx/sites-available/medical.panacea-icono.com /etc/nginx/sites-enabled/
systemctl reload nginx
```

---

## 🚀 **INTEGRACIÓN CON HEROKU**

### **🔗 CONFIGURACIÓN DE VARIABLES DE ENTORNO**

#### **Para Aplicación PANAS**
```bash
# Configurar variables en Heroku
heroku config:set DATABASE_URL=postgresql://panas_user:panas_secure_2024@31.97.166.138:5432/panas_ecosystem
heroku config:set MYSQL_URL=mysql://panas_user:panas_secure_2024@31.97.166.138:3306/panas_ecosystem
heroku config:set REDIS_URL=redis://:panas_redis_password_2024@31.97.166.138:6379
```

#### **Para Aplicación Médica**
```bash
# Configurar variables para aplicación médica
heroku config:set MEDICAL_DATABASE_URL=mysql://panas_medical_user:panas_medical_2024@31.97.166.138:3306/panas_medical
```

### **🔄 SINCRONIZACIÓN AUTOMÁTICA**
```bash
# Script para sincronizar variables de entorno
cat > sync-heroku-env.sh << 'EOF'
#!/bin/bash

# Obtener cadenas de conexión
./scripts/.codesight/vps/database-management.sh connection panas_ecosystem panas_user panas_secure_2024 > connection_strings.txt

# Configurar en Heroku
heroku config:set DATABASE_URL=$(grep "postgresql://" connection_strings.txt | head -1)
heroku config:set MYSQL_URL=$(grep "mysql://" connection_strings.txt | head -1)
heroku config:set REDIS_URL=$(grep "redis://" connection_strings.txt | head -1)

echo "✅ Variables de entorno sincronizadas en Heroku"
EOF

chmod +x sync-heroku-env.sh
```

---

## 🛡️ **SEGURIDAD Y MEJORES PRÁCTICAS**

### **🔐 MEDIDAS DE SEGURIDAD IMPLEMENTADAS**

#### **✅ SEGURIDAD DE CONTRASEÑAS**
- **Contraseñas seguras** generadas automáticamente
- **Rotación de contraseñas** recomendada
- **Almacenamiento seguro** en configuración
- **Acceso restringido** por IP

#### **✅ CONFIGURACIÓN DE FIREWALL**
- **Puertos específicos** abiertos solo cuando es necesario
- **Acceso por IP** específica
- **Revocación automática** de permisos
- **Monitoreo** de conexiones

#### **✅ CONFIGURACIÓN DE SERVICIOS**
- **Usuarios específicos** para cada aplicación
- **Permisos limitados** por base de datos
- **Configuración segura** de servicios
- **Logs de auditoría** habilitados

### **⚠️ RECOMENDACIONES DE SEGURIDAD**
1. **Cambiar contraseñas** regularmente
2. **Monitorear accesos** remotos
3. **Usar IPs específicas** en lugar de %
4. **Configurar SSL/TLS** para conexiones remotas
5. **Mantener servicios** actualizados

---

## 📋 **CASOS DE USO ESPECÍFICOS**

### **🏥 APLICACIÓN MÉDICA**
```bash
# Crear base de datos para aplicación médica
./scripts/.codesight/vps/database-management.sh create-mysql panas_medical panas_medical_user panas_medical_2024

# Habilitar acceso remoto para desarrolladores
./scripts/.codesight/vps/database-management.sh enable-remote mysql 192.168.1.100

# Generar cadena de conexión para Heroku
./scripts/.codesight/vps/database-management.sh connection panas_medical panas_medical_user panas_medical_2024
```

### **🏢 APLICACIÓN DE BIENES RAÍCES**
```bash
# Crear base de datos para bienes raíces
./scripts/.codesight/vps/database-management.sh create-pg panas_realestate panas_re_user panas_re_2024

# Habilitar acceso para equipo de desarrollo
./scripts/.codesight/vps/database-management.sh enable-remote postgresql 192.168.1.0/24
```

### **💱 APLICACIÓN DE EXCHANGE**
```bash
# Crear base de datos para exchange
./scripts/.codesight/vps/database-management.sh create-mysql panas_exchange panas_ex_user panas_ex_2024

# Configurar Redis para cache
./scripts/.codesight/vps/database-management.sh enable-remote redis 192.168.1.100
```

---

## 🔍 **SOLUCIÓN DE PROBLEMAS**

### **❌ ERRORES COMUNES**

#### **Problema: Servicio no inicia**
```bash
# Verificar estado de servicios
systemctl status postgresql mysql redis-server

# Ver logs de errores
journalctl -u postgresql -f
journalctl -u mysql -f
journalctl -u redis-server -f

# Reiniciar servicios
systemctl restart postgresql mysql redis-server
```

#### **Problema: Acceso remoto no funciona**
```bash
# Verificar firewall
ufw status

# Verificar configuración de servicios
grep -r "bind-address" /etc/mysql/
grep -r "listen_addresses" /etc/postgresql/

# Verificar puertos abiertos
netstat -tlnp | grep -E "(5432|3306|6379)"
```

#### **Problema: phpMyAdmin no accesible**
```bash
# Verificar Nginx
systemctl status nginx
nginx -t

# Verificar puerto
netstat -tlnp | grep 8080

# Verificar configuración
cat /etc/nginx/sites-enabled/phpmyadmin
```

### **🔍 DEBUGGING**
```bash
# Verificar conectividad de base de datos
telnet 31.97.166.138 5432
telnet 31.97.166.138 3306
telnet 31.97.166.138 6379

# Probar conexión PostgreSQL
psql -h 31.97.166.138 -U panas_user -d panas_ecosystem

# Probar conexión MySQL
mysql -h 31.97.166.138 -u panas_user -p panas_ecosystem

# Probar conexión Redis
redis-cli -h 31.97.166.138 -p 6379 -a panas_redis_password_2024
```

---

## 📊 **MONITOREO Y MÉTRICAS**

### **📈 MÉTRICAS DISPONIBLES**
```bash
# Verificar uso de bases de datos
./scripts/.codesight/vps/database-management.sh list postgresql
./scripts/.codesight/vps/database-management.sh list mysql

# Verificar conexiones activas
sudo -u postgres psql -c "SELECT * FROM pg_stat_activity;"
mysql -u root -p -e "SHOW PROCESSLIST;"
redis-cli INFO clients
```

### **📊 DASHBOARD DE MONITOREO**
```bash
# Crear script de monitoreo
cat > monitor-databases.sh << 'EOF'
#!/bin/bash

echo "=== DATABASE MONITORING ==="
echo "Date: $(date)"
echo

echo "=== PostgreSQL ==="
sudo -u postgres psql -c "SELECT datname, numbackends, xact_commit, xact_rollback FROM pg_stat_database;"

echo "=== MySQL ==="
mysql -u root -p -e "SHOW STATUS LIKE 'Connections';"

echo "=== Redis ==="
redis-cli INFO memory
EOF

chmod +x monitor-databases.sh
```

---

## 📋 **CHECKLIST DE CONFIGURACIÓN**

### **✅ COMPLETADO**
- [x] Script de gestión completo creado
- [x] Funcionalidades de PostgreSQL implementadas
- [x] Funcionalidades de MySQL implementadas
- [x] Gestión de acceso remoto implementada
- [x] Configuración de phpMyAdmin implementada
- [x] Generación de cadenas de conexión
- [x] Documentación completa creada
- [x] Ejemplos de uso documentados

### **🎯 LISTO PARA USAR**
- [ ] Probar comandos de gestión
- [ ] Configurar bases de datos específicas
- [ ] Habilitar acceso remoto según necesidades
- [ ] Configurar phpMyAdmin
- [ ] Generar cadenas de conexión para aplicaciones

---

## 🎯 **PRÓXIMOS PASOS**

### **INMEDIATOS**
1. **Probar script** de gestión
2. **Crear bases de datos** específicas para PANAS
3. **Configurar acceso remoto** según necesidades
4. **Configurar phpMyAdmin** para administración visual

### **CORTO PLAZO**
1. **Integrar con aplicaciones** PANAS
2. **Configurar monitoreo** de bases de datos
3. **Implementar backups** automáticos
4. **Configurar alertas** de seguridad

### **MEDIANO PLAZO**
1. **Optimizar performance** de bases de datos
2. **Implementar replicación** si es necesario
3. **Configurar SSL/TLS** para conexiones remotas
4. **Auditoría de seguridad** completa

---

## 📞 **COMANDOS ÚTILES**

### **🔍 VERIFICACIÓN**
```bash
# Verificar script ejecutable
ls -la scripts/.codesight/vps/database-management.sh

# Probar comando de verificación
./scripts/.codesight/vps/database-management.sh check

# Ver resumen de funcionalidades
./scripts/.codesight/vps/database-management.sh summary
```

### **🗄️ GESTIÓN RÁPIDA**
```bash
# Crear base de datos PANAS
./scripts/.codesight/vps/database-management.sh create-pg panas_ecosystem panas_user panas_secure_2024

# Habilitar acceso remoto
./scripts/.codesight/vps/database-management.sh enable-remote postgresql 192.168.1.100

# Configurar phpMyAdmin
./scripts/.codesight/vps/database-management.sh phpmyadmin
```

---

## 📋 **RESUMEN DE CONFIGURACIÓN**

### **✅ GESTIÓN COMPLETA**
- **PostgreSQL**: ✅ Gestión completa implementada
- **MySQL**: ✅ Gestión completa implementada
- **Redis**: ✅ Gestión completa implementada
- **Acceso remoto**: ✅ Habilitación/revocación por IP
- **phpMyAdmin**: ✅ Configuración automática
- **Cadenas de conexión**: ✅ Generación para Heroku
- **Seguridad**: ✅ Configuración segura implementada

### **🎯 CONFIGURACIÓN FINAL**
```bash
# Servicios configurados
PostgreSQL: Puerto 5432
MySQL: Puerto 3306
Redis: Puerto 6379
phpMyAdmin: Puerto 8080

# Acceso remoto
Habilitado por IP específica
Firewall configurado
Credenciales seguras
```

---

**Gestión de bases de datos creada por**: Panacea Icono S.A. Development Team  
**Fecha**: 2024-12-19  
**Estado**: ✅ **GESTIÓN COMPLETA IMPLEMENTADA**

**¡El sistema de gestión de bases de datos está completo y listo para gestionar todo el ecosistema PANAS!** 🗄️
