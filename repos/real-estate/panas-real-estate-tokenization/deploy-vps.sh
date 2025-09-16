#!/bin/bash

# Script de despliegue para VPS Hostinger
# PANAS Real Estate Tokenization

echo "🚀 Desplegando PANAS Real Estate Tokenization en VPS..."

# Configurar Nginx
echo "⚙️ Configurando Nginx..."
sudo cp nginx-config.conf /etc/nginx/sites-available/panas-real-estate
sudo ln -sf /etc/nginx/sites-available/panas-real-estate /etc/nginx/sites-enabled/
sudo rm -f /etc/nginx/sites-enabled/default

# Probar configuración de Nginx
sudo nginx -t

# Reiniciar Nginx
sudo systemctl restart nginx
sudo systemctl enable nginx

# Configurar SSL con Certbot (opcional - solo si tienes dominio)
echo "🔒 Configurando SSL..."
read -p "¿Tienes un dominio configurado? (y/n): " has_domain

if [ "$has_domain" = "y" ]; then
    read -p "Ingresa tu dominio: " domain
    sudo certbot --nginx -d $domain -d www.$domain
    echo "✅ SSL configurado para $domain"
else
    echo "⚠️ SSL no configurado. La aplicación funcionará solo con HTTP"
fi

# Configurar firewall
echo "🔥 Configurando firewall..."
sudo ufw allow 22/tcp
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw --force enable

# Configurar MongoDB
echo "📊 Configurando MongoDB..."
sudo systemctl start mongod
sudo systemctl enable mongod

# Crear usuario de base de datos
echo "👤 Creando usuario de MongoDB..."
mongo --eval "
use panas_real_estate;
db.createUser({
  user: 'panas_user',
  pwd: 'panas_secure_password_2024',
  roles: [
    { role: 'readWrite', db: 'panas_real_estate' }
  ]
});
"

# Actualizar .env con credenciales de MongoDB
echo "⚙️ Actualizando configuración de MongoDB..."
sed -i 's|MONGODB_URI=mongodb://localhost:27017/panas-real-estate|MONGODB_URI=mongodb://panas_user:panas_secure_password_2024@localhost:27017/panas_real_estate|g' .env

# Reiniciar aplicación
echo "🔄 Reiniciando aplicación..."
pm2 restart panas-real-estate
pm2 save

# Configurar backup automático
echo "💾 Configurando backup automático..."
cat > backup.sh << 'EOF'
#!/bin/bash
DATE=$(date +%Y%m%d_%H%M%S)
BACKUP_DIR="/opt/backups"
mkdir -p $BACKUP_DIR

# Backup de MongoDB
mongodump --db panas_real_estate --out $BACKUP_DIR/mongodb_$DATE

# Backup de archivos de la aplicación
tar -czf $BACKUP_DIR/app_$DATE.tar.gz /opt/panas-real-estate/uploads

# Limpiar backups antiguos (mantener últimos 7 días)
find $BACKUP_DIR -name "mongodb_*" -mtime +7 -delete
find $BACKUP_DIR -name "app_*" -mtime +7 -delete
EOF

chmod +x backup.sh

# Agregar cron job para backup diario
echo "0 2 * * * /opt/panas-real-estate/backup.sh" | sudo crontab -u panas -

# Configurar monitoreo
echo "📊 Configurando monitoreo..."
pm2 install pm2-logrotate
pm2 set pm2-logrotate:max_size 10M
pm2 set pm2-logrotate:retain 7

# Mostrar información final
echo ""
echo "🎉 ¡Despliegue completado!"
echo ""
echo "📊 Información del sistema:"
echo "   - IP del servidor: 31.97.166.138"
echo "   - Puerto de la aplicación: 5000"
echo "   - Puerto HTTP: 80"
echo "   - Puerto HTTPS: 443"
echo ""
echo "🔗 URLs de acceso:"
echo "   - Aplicación: http://31.97.166.138"
echo "   - API: http://31.97.166.138/api"
echo "   - Health Check: http://31.97.166.138/api/health"
echo ""
echo "🛠️ Comandos útiles:"
echo "   - Ver estado: pm2 status"
echo "   - Ver logs: pm2 logs panas-real-estate"
echo "   - Reiniciar: pm2 restart panas-real-estate"
echo "   - Parar: pm2 stop panas-real-estate"
echo ""
echo "📝 Próximos pasos:"
echo "   1. Configura las variables de entorno en .env"
echo "   2. Agrega tus credenciales de Algorand y TON"
echo "   3. Configura un dominio si lo deseas"
echo "   4. Prueba la aplicación en http://31.97.166.138"
echo ""
