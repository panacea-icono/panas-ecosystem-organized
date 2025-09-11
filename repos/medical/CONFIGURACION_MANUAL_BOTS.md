# 🤖 Configuración Manual de Bots de Telegram - Panacea

## ⚠️ **IMPORTANTE: Configuración Manual Requerida**

Los bots de Telegram necesitan configuración manual porque:
- Los tokens están activos pero no configurados
- Los webhooks necesitan apuntar a tu servidor
- Los canales necesitan permisos específicos

## 🔧 **PASO 1: CONFIGURAR BOT PRINCIPAL**

### **Bot: Vaser Token Bot**
- **Token**: `7622504424:AAGQjIbXs3fs9ITUiDFBuzNG5PmJHb4Sxao`
- **Username**: @CLINICA_VASER_BOT
- **Estado**: ✅ ACTIVO

### **Configuración del Webhook:**
```bash
curl -X POST "https://api.telegram.org/bot7622504424:AAGQjIbXs3fs9ITUiDFBuzNG5PmJHb4Sxao/setWebhook" \
  -d "url=https://token.drtapiavargas.com/wp-json/vaser-telegram-bot/v1/webhook"
```

### **Verificar Webhook:**
```bash
curl -s "https://api.telegram.org/bot7622504424:AAGQjIbXs3fs9ITUiDFBuzNG5PmJHb4Sxao/getWebhookInfo"
```

## 🔧 **PASO 2: CONFIGURAR OTROS BOTS**

### **Bot 2: Plastic Surgeon Bot**
- **Token**: `7735301496:AAFhWecy29jjPIP-QLwMBHyt7W-bMTOhX4`
- **Estado**: ❌ NO CONFIGURADO

### **Bot 3: Liposuccion Bot**
- **Token**: `8187502572:AAFn2bEOOqDipeDWTnszjyWyiBUUBsofMis`
- **Estado**: ❌ NO CONFIGURADO

### **Bot 4: Kuchiuyas Bot**
- **Token**: `7735301496:AAFhWecy29jjPIP-QLwMBHyt7W-bMTOhX4`
- **Estado**: ❌ NO CONFIGURADO

## 📱 **PASO 3: CONFIGURAR CANALES**

### **Canal Principal VASER**
- **ID**: `-1002155388339`
- **URL**: https://t.me/VASER_CHANNEL
- **Estado**: ❌ NECESITA CONFIGURACIÓN

### **Pasos para configurar el canal:**
1. **Crear el canal** en Telegram
2. **Agregar el bot** como administrador
3. **Dar permisos** para enviar mensajes
4. **Configurar comandos** automáticos

## 🛠️ **INSTRUCCIONES DETALLADAS**

### **1. Configurar Bot Principal:**

#### **A. Crear el canal:**
1. Abre Telegram
2. Crea un nuevo canal
3. Nombre: "VASER Token - Clínica Vaser"
4. Username: @VASER_CHANNEL
5. Guarda el ID del canal

#### **B. Agregar el bot al canal:**
1. Ve a configuración del canal
2. Administradores > Agregar administrador
3. Busca: @CLINICA_VASER_BOT
4. Dar permisos: Enviar mensajes, Editar mensajes

#### **C. Configurar webhook:**
```bash
# Reemplaza TU_SERVIDOR con tu dominio real
curl -X POST "https://api.telegram.org/bot7622504424:AAGQjIbXs3fs9ITUiDFBuzNG5PmJHb4Sxao/setWebhook" \
  -d "url=https://TU_SERVIDOR.com/wp-json/vaser-telegram-bot/v1/webhook"
```

### **2. Configurar otros bots:**

#### **A. Verificar tokens:**
```bash
# Bot 2
curl -s "https://api.telegram.org/bot7735301496:AAFhWecy29jjPIP-QLwMBHyt7W-bMTOhX4/getMe"

# Bot 3
curl -s "https://api.telegram.org/bot8187502572:AAFn2bEOOqDipeDWTnszjyWyiBUUBsofMis/getMe"
```

#### **B. Configurar webhooks:**
```bash
# Bot 2
curl -X POST "https://api.telegram.org/bot7735301496:AAFhWecy29jjPIP-QLwMBHyt7W-bMTOhX4/setWebhook" \
  -d "url=https://TU_SERVIDOR.com/wp-json/vaser-telegram-bot/v1/webhook"

# Bot 3
curl -X POST "https://api.telegram.org/bot8187502572:AAFn2bEOOqDipeDWTnszjyWyiBUUBsofMis/setWebhook" \
  -d "url=https://TU_SERVIDOR.com/wp-json/vaser-telegram-bot/v1/webhook"
```

## 🧪 **PASO 4: PROBAR CONFIGURACIÓN**

### **1. Probar bot principal:**
1. Abre: https://t.me/CLINICA_VASER_BOT
2. Envía: `/start`
3. Debe responder con mensaje de bienvenida

### **2. Probar comandos:**
- `/comprar_kuchi` - Debe mostrar Kuchi Coin a 150 Bs
- `/precios_kuchi` - Debe mostrar packs con descuentos
- `/sorteo_mundial` - Debe mostrar información del sorteo
- `/dr_ignacio` - Debe mostrar información del doctor

### **3. Probar canal:**
1. Abre el canal configurado
2. El bot debe poder enviar mensajes
3. Los comandos deben funcionar

## 📋 **CHECKLIST DE CONFIGURACIÓN**

### **Bot Principal:**
- [ ] Bot creado y activo
- [ ] Canal creado
- [ ] Bot agregado como administrador
- [ ] Webhook configurado
- [ ] Comandos funcionando

### **Otros Bots:**
- [ ] Tokens verificados
- [ ] Webhooks configurados
- [ ] Canales asignados
- [ ] Permisos otorgados

### **Sistema:**
- [ ] WordPress funcionando
- [ ] Plugin activo
- [ ] Base de datos configurada
- [ ] URLs funcionando

## 🚨 **PROBLEMAS COMUNES**

### **Error: "Unauthorized"**
- **Causa**: Token incorrecto o bot no configurado
- **Solución**: Verificar token en @BotFather

### **Error: "chat not found"**
- **Causa**: Canal no existe o bot no tiene acceso
- **Solución**: Crear canal y agregar bot como administrador

### **Error: "webhook not set"**
- **Causa**: Webhook no configurado
- **Solución**: Configurar webhook con tu servidor

### **Error: "bot can't send messages"**
- **Causa**: Bot no tiene permisos en el canal
- **Solución**: Dar permisos de administrador al bot

## 📞 **SOPORTE**

Si tienes problemas:
- **WhatsApp**: +591 69674560
- **Teléfono**: +591 77122210
- **Email**: repositorios.panacea@gmail.com

## 🎯 **PRÓXIMOS PASOS**

1. **Configurar bot principal** con canal
2. **Probar comandos** básicos
3. **Configurar otros bots** si es necesario
4. **Verificar webhooks** funcionando
5. **Probar sistema completo**

---

**¡La configuración manual es necesaria para que los bots funcionen correctamente!** 🤖
