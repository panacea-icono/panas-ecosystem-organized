# ===========================================
# PANACEA ICONO S.A. - Automation Bots
# ===========================================
# Bots de automatización empresarial para Panacea Icono S.A.
# Promoción de cirugía plástica y gestión de holders

import os
import json
import asyncio
from typing import Dict, Any, List, Optional
from dataclasses import dataclass
from datetime import datetime, timedelta
import requests
import telebot
import discord
from discord.ext import commands

from ..medical.promotion_system import MedicalPromotionSystem, TokenType, SurgeryType, BoliviaRaffle

@dataclass
class BotConfig:
    """Configuración de bot"""
    name: str
    token: str
    description: str
    commands: List[str]
    channels: List[str]
    is_active: bool

class PanaceaPromotionBot:
    """Bot de promociones de cirugía plástica"""
    
    def __init__(self, config: BotConfig, medical_system: MedicalPromotionSystem):
        self.config = config
        self.medical_system = medical_system
        self.bot = telebot.TeleBot(config.token)
        self.setup_handlers()
    
    def setup_handlers(self):
        """Configurar manejadores de comandos"""
        
        @self.bot.message_handler(commands=['start'])
        def start_command(message):
            self.handle_start(message)
        
        @self.bot.message_handler(commands=['promociones'])
        def promotions_command(message):
            self.handle_promotions(message)
        
        @self.bot.message_handler(commands=['cirugias'])
        def surgeries_command(message):
            self.handle_surgeries(message)
        
        @self.bot.message_handler(commands=['descuentos'])
        def discounts_command(message):
            self.handle_discounts(message)
        
        @self.bot.message_handler(commands=['sorteo'])
        def raffle_command(message):
            self.handle_raffle(message)
        
        @self.bot.message_handler(commands=['bolivia'])
        def bolivia_command(message):
            self.handle_bolivia_raffle(message)
        
        @self.bot.message_handler(commands=['cita'])
        def appointment_command(message):
            self.handle_appointment(message)
        
        @self.bot.message_handler(commands=['consulta'])
        def consultation_command(message):
            self.handle_consultation(message)
        
        @self.bot.message_handler(commands=['pagar'])
        def payment_command(message):
            self.handle_payment(message)
        
        @self.bot.message_handler(commands=['beneficios'])
        def benefits_command(message):
            self.handle_benefits(message)
    
    def handle_start(self, message):
        """Manejar comando /start"""
        welcome_text = """
🏥 **BIENVENIDO A PANACEA ICONO S.A.** 🏥

Somos especialistas en cirugía plástica de alta calidad con más de 10 años de experiencia.

**🎯 NUESTROS SERVICIOS:**
• Mamoplastia (Aumento/Reducción de senos)
• Liposucción
• Rinoplastia
• Blefaroplastia
• Abdominoplastia
• Lifting Facial
• Gluteoplastia
• Otoplastia

**💰 BENEFICIOS PARA HOLDERS:**
• Descuentos exclusivos con tokens
• Sorteos especiales
• Citas prioritarias
• Contenido exclusivo

**🪙 TOKENS ACEPTADOS:**
• PanasToken
• PvaserToken
• GS Token
• KuchiCoin
• NFTs Kuchiuyas

**🎫 SORTEO BOLIVIA 2025:**
¡Gana un pasaje + boleto al partido de Bolivia si clasifica!

**Comandos disponibles:**
/promociones - Ver promociones activas
/cirugias - Información sobre cirugías
/descuentos - Calcular descuentos
/sorteo - Participar en sorteos
/bolivia - Sorteo especial Bolivia
/cita - Agendar consulta
/consulta - Consulta médica
/pagar - Pagar con tokens
/beneficios - Ver mis beneficios

¡Contáctanos para más información! 📞
        """
        
        self.bot.reply_to(message, welcome_text, parse_mode='Markdown')
    
    def handle_promotions(self, message):
        """Manejar comando /promociones"""
        user_id = str(message.from_user.id)
        
        # Obtener promociones disponibles
        promotions = []
        for promotion in self.medical_system.surgery_promotions.values():
            if promotion.is_active and datetime.now() <= promotion.valid_until:
                promotions.append(promotion)
        
        if not promotions:
            self.bot.reply_to(message, "No hay promociones activas en este momento.")
            return
        
        text = "🔥 **PROMOCIONES ACTIVAS** 🔥\n\n"
        
        for promotion in promotions:
            text += f"**{promotion.title}**\n"
            text += f"💰 Precio original: ${promotion.original_price:,.2f}\n"
            text += f"💸 Precio con descuento: ${promotion.discounted_price:,.2f}\n"
            text += f"📉 Descuento: {promotion.discount_percentage}%\n"
            text += f"⏰ Válido hasta: {promotion.valid_until.strftime('%d/%m/%Y')}\n"
            text += f"🎯 Tipo: {promotion.surgery_type.value.replace('_', ' ').title()}\n\n"
        
        text += "💡 Usa /descuentos para calcular tu descuento personalizado"
        
        self.bot.reply_to(message, text, parse_mode='Markdown')
    
    def handle_surgeries(self, message):
        """Manejar comando /cirugias"""
        text = """
🏥 **INFORMACIÓN SOBRE CIRUGÍAS** 🏥

**MAMOPLASTIA (Senos)**
• Aumento de senos
• Reducción de senos
• Elevación de senos
• Precio: $3,000 - $5,000

**LIPOSUCCIÓN**
• Eliminación de grasa localizada
• Múltiples áreas del cuerpo
• Precio: $2,000 - $4,000

**RINOPLASTIA (Nariz)**
• Corrección de forma y tamaño
• Mejora de la respiración
• Precio: $2,500 - $4,500

**BLEFAROPLASTIA (Párpados)**
• Eliminación de bolsas
• Corrección de párpados caídos
• Precio: $1,500 - $3,000

**ABDOMINOPLASTIA (Abdomen)**
• Abdomen plano
• Eliminación de flacidez
• Precio: $4,000 - $7,000

**LIFTING FACIAL**
• Reducción de arrugas
• Piel más firme
• Precio: $5,000 - $8,000

**GLUTEOPLASTIA (Glúteos)**
• Aumento de glúteos
• Mejora de la silueta
• Precio: $3,500 - $6,000

**OTOPLASTIA (Orejas)**
• Corrección de orejas
• Mejora de la autoestima
• Precio: $1,000 - $2,500

💡 **Todos los precios incluyen:**
• Consulta médica
• Cirugía
• Anestesia
• Hospitalización
• Seguimiento post-operatorio

📞 **Para más información:**
/cita - Agendar consulta
/consulta - Consulta médica
        """
        
        self.bot.reply_to(message, text, parse_mode='Markdown')
    
    def handle_discounts(self, message):
        """Manejar comando /descuentos"""
        user_id = str(message.from_user.id)
        
        # Verificar si es holder registrado
        if user_id not in self.medical_system.token_holders:
            self.bot.reply_to(message, 
                "Para calcular descuentos, primero debes registrarte como holder.\n\n"
                "Contacta a nuestro equipo para registrarte con tus tokens.")
            return
        
        holder = self.medical_system.token_holders[user_id]
        benefits = self.medical_system.get_holder_benefits(user_id)
        
        text = f"💰 **TUS DESCUENTOS PERSONALIZADOS** 💰\n\n"
        text += f"👤 Usuario: @{holder.username}\n\n"
        
        # Mostrar descuentos por tokens
        discounts = benefits.get('discounts', {})
        if discounts:
            text += "🪙 **DESCUENTOS POR TOKENS:**\n"
            for token_type, discount in discounts.items():
                if discount > 0:
                    text += f"• {token_type.replace('_', ' ').title()}: {discount:.1%}\n"
            text += "\n"
        
        # Mostrar promociones disponibles
        promotions = benefits.get('promotions', [])
        if promotions:
            text += "🔥 **PROMOCIONES DISPONIBLES:**\n"
            for promo in promotions:
                text += f"• {promo['title']}: {promo['discount_percentage']}% descuento\n"
            text += "\n"
        
        # Mostrar sorteos
        raffles = benefits.get('raffles', [])
        if raffles:
            text += "🎫 **SORTEOS DISPONIBLES:**\n"
            for raffle in raffles:
                text += f"• {raffle['title']}\n"
                text += f"  Premio: {raffle['prize']}\n"
                text += f"  Fecha: {raffle['draw_date']}\n\n"
        
        # Mostrar beneficios adicionales
        if benefits.get('priority_appointments'):
            text += "⭐ **CITAS PRIORITARIAS** - Disponible\n"
        
        exclusive_content = benefits.get('exclusive_content', [])
        if exclusive_content:
            text += "🎁 **CONTENIDO EXCLUSIVO:**\n"
            for content in exclusive_content:
                text += f"• {content}\n"
        
        self.bot.reply_to(message, text, parse_mode='Markdown')
    
    def handle_raffle(self, message):
        """Manejar comando /sorteo"""
        text = """
🎫 **SORTEOS DISPONIBLES** 🎫

**🎯 SORTEO BOLIVIA 2025**
🏆 Premio: Pasaje + Boleto al partido de Bolivia
📅 Fecha del sorteo: Marzo 2025
👥 Participantes: 0/1000

**📋 REQUISITOS:**
• Ser holder de PanasToken, PvaserToken, GS, KuchiCoin o NFTs Kuchiuyas
• Balance mínimo: 100 tokens
• Registro antes del sorteo
• Verificación de identidad

**🪙 TOKENS ELEGIBLES:**
• PanasToken
• PvaserToken
• GS Token
• KuchiCoin
• NFTs Kuchiuyas

**Para participar:**
/bolivia - Participar en sorteo Bolivia
/beneficios - Ver mis beneficios

¡No pierdas la oportunidad de ganar! 🚀
        """
        
        self.bot.reply_to(message, text, parse_mode='Markdown')
    
    def handle_bolivia_raffle(self, message):
        """Manejar comando /bolivia"""
        user_id = str(message.from_user.id)
        
        # Buscar sorteo activo de Bolivia
        bolivia_raffle = None
        for raffle in self.medical_system.bolivia_raffles.values():
            if "bolivia" in raffle.raffle_id.lower() and raffle.status.value == "active":
                bolivia_raffle = raffle
                break
        
        if not bolivia_raffle:
            self.bot.reply_to(message, "No hay sorteo de Bolivia activo en este momento.")
            return
        
        # Verificar si ya está registrado
        if user_id not in self.medical_system.token_holders:
            self.bot.reply_to(message, 
                "Para participar en el sorteo, primero debes registrarte como holder.\n\n"
                "Contacta a nuestro equipo para registrarte con tus tokens.")
            return
        
        # Intentar registrar en el sorteo
        success = self.medical_system.register_for_raffle(user_id, bolivia_raffle.raffle_id)
        
        if success:
            text = f"""
🎉 **¡REGISTRADO EXITOSAMENTE!** 🎉

**Sorteo:** {bolivia_raffle.title}
**Premio:** {bolivia_raffle.prize}
**Fecha del sorteo:** {bolivia_raffle.draw_date.strftime('%d/%m/%Y')}
**Participantes:** {bolivia_raffle.current_participants}/{bolivia_raffle.max_participants}

**¡Buena suerte!** 🍀

Te notificaremos si resultas ganador.
            """
        else:
            text = """
❌ **NO SE PUDO REGISTRAR**

Posibles razones:
• Ya estás registrado en este sorteo
• No cumples con los requisitos
• El sorteo está lleno
• No tienes suficientes tokens

Usa /beneficios para verificar tu elegibilidad.
            """
        
        self.bot.reply_to(message, text, parse_mode='Markdown')
    
    def handle_appointment(self, message):
        """Manejar comando /cita"""
        text = """
📅 **AGENDAR CITA** 📅

**Para agendar tu consulta médica:**

**📞 Contacto Directo:**
• WhatsApp: +57 300 123 4567
• Teléfono: +57 1 234 5678
• Email: citas@panaceaicono.com

**🕒 Horarios de Atención:**
• Lunes a Viernes: 8:00 AM - 6:00 PM
• Sábados: 8:00 AM - 2:00 PM
• Domingos: Cerrado

**📍 Ubicación:**
Calle 123 #45-67, Bogotá, Colombia

**💡 Beneficios para Holders:**
• Citas prioritarias
• Descuentos especiales
• Consultas gratuitas (según tokens)

**Para más información:**
/consulta - Consulta médica
/beneficios - Ver mis beneficios
        """
        
        self.bot.reply_to(message, text, parse_mode='Markdown')
    
    def handle_consultation(self, message):
        """Manejar comando /consulta"""
        text = """
🩺 **CONSULTA MÉDICA** 🩺

**Nuestros especialistas están listos para ayudarte:**

**👨‍⚕️ Dr. Carlos Mendoza**
• Especialista en Cirugía Plástica
• 15 años de experiencia
• Certificado por la Sociedad Colombiana de Cirugía Plástica

**👩‍⚕️ Dra. Ana García**
• Especialista en Cirugía Estética
• 12 años de experiencia
• Certificada en técnicas avanzadas

**📋 Consulta Incluye:**
• Evaluación médica completa
• Examen físico
• Recomendaciones personalizadas
• Plan de tratamiento
• Presupuesto detallado

**💰 Costo de Consulta:**
• General: $150,000 COP
• Holders con tokens: Descuentos especiales

**Para agendar:**
/cita - Agendar consulta
/beneficios - Ver mis beneficios

**📞 Contacto de Emergencia:**
+57 300 123 4567 (24/7)
        """
        
        self.bot.reply_to(message, text, parse_mode='Markdown')
    
    def handle_payment(self, message):
        """Manejar comando /pagar"""
        text = """
💳 **FORMAS DE PAGO** 💳

**🪙 PAGO CON TOKENS (Recomendado):**
• PanasToken - Descuento del 5%
• PvaserToken - Descuento del 7%
• GS Token - Descuento del 10%
• KuchiCoin - Descuento del 12%
• NFTs Kuchiuyas - Descuento del 15%

**💵 PAGO TRADICIONAL:**
• Efectivo
• Tarjeta de crédito/débito
• Transferencia bancaria
• Financiación disponible

**💰 CALCULAR PAGO:**
Usa /descuentos para calcular tu descuento personalizado

**📞 Para procesar pago:**
Contacta a nuestro equipo de facturación:
• WhatsApp: +57 300 123 4567
• Email: pagos@panaceaicono.com

**🔒 Seguridad:**
Todos los pagos son seguros y encriptados.
        """
        
        self.bot.reply_to(message, text, parse_mode='Markdown')
    
    def handle_benefits(self, message):
        """Manejar comando /beneficios"""
        user_id = str(message.from_user.id)
        
        if user_id not in self.medical_system.token_holders:
            self.bot.reply_to(message, 
                "Para ver tus beneficios, primero debes registrarte como holder.\n\n"
                "Contacta a nuestro equipo para registrarte con tus tokens.")
            return
        
        holder = self.medical_system.token_holders[user_id]
        benefits = self.medical_system.get_holder_benefits(user_id)
        
        text = f"🎁 **TUS BENEFICIOS EXCLUSIVOS** 🎁\n\n"
        text += f"👤 Usuario: @{holder.username}\n"
        text += f"📅 Registrado: {holder.registration_date.strftime('%d/%m/%Y')}\n\n"
        
        # Mostrar tokens del holder
        text += "🪙 **TUS TOKENS:**\n"
        for token_type, balance in holder.tokens.items():
            if balance > 0:
                text += f"• {token_type.value.replace('_', ' ').title()}: {balance:,.2f}\n"
        
        if holder.nfts:
            text += f"• NFTs Kuchiuyas: {len(holder.nfts)}\n"
        
        text += "\n"
        
        # Mostrar descuentos
        discounts = benefits.get('discounts', {})
        if discounts:
            text += "💰 **DESCUENTOS DISPONIBLES:**\n"
            for token_type, discount in discounts.items():
                if discount > 0:
                    text += f"• {token_type.replace('_', ' ').title()}: {discount:.1%}\n"
            text += "\n"
        
        # Mostrar beneficios adicionales
        if benefits.get('priority_appointments'):
            text += "⭐ **CITAS PRIORITARIAS** - Disponible\n"
        
        exclusive_content = benefits.get('exclusive_content', [])
        if exclusive_content:
            text += "🎁 **CONTENIDO EXCLUSIVO:**\n"
            for content in exclusive_content:
                text += f"• {content}\n"
        
        text += "\n💡 Usa /descuentos para calcular descuentos específicos"
        
        self.bot.reply_to(message, text, parse_mode='Markdown')
    
    def start_bot(self):
        """Iniciar bot"""
        print(f"Starting {self.config.name}...")
        self.bot.polling(none_stop=True)

class PanaceaDiscordBot(commands.Bot):
    """Bot de Discord para Panacea Icono S.A."""
    
    def __init__(self, config: BotConfig, medical_system: MedicalPromotionSystem):
        intents = discord.Intents.default()
        intents.message_content = True
        super().__init__(command_prefix='!', intents=intents)
        
        self.config = config
        self.medical_system = medical_system
        self.setup_commands()
    
    def setup_commands(self):
        """Configurar comandos de Discord"""
        
        @self.command(name='start')
        async def start_command(ctx):
            await self.handle_start(ctx)
        
        @self.command(name='promociones')
        async def promotions_command(ctx):
            await self.handle_promotions(ctx)
        
        @self.command(name='sorteo')
        async def raffle_command(ctx):
            await self.handle_raffle(ctx)
        
        @self.command(name='bolivia')
        async def bolivia_command(ctx):
            await self.handle_bolivia_raffle(ctx)
    
    async def handle_start(self, ctx):
        """Manejar comando !start"""
        embed = discord.Embed(
            title="🏥 PANACEA ICONO S.A. 🏥",
            description="Especialistas en cirugía plástica de alta calidad",
            color=0x00ff00
        )
        
        embed.add_field(
            name="🎯 Servicios",
            value="Mamoplastia, Liposucción, Rinoplastia, Blefaroplastia, Abdominoplastia, Lifting Facial, Gluteoplastia, Otoplastia",
            inline=False
        )
        
        embed.add_field(
            name="💰 Beneficios para Holders",
            value="Descuentos exclusivos, Sorteos especiales, Citas prioritarias, Contenido exclusivo",
            inline=False
        )
        
        embed.add_field(
            name="🪙 Tokens Aceptados",
            value="PanasToken, PvaserToken, GS Token, KuchiCoin, NFTs Kuchiuyas",
            inline=False
        )
        
        embed.add_field(
            name="🎫 Sorteo Bolivia 2025",
            value="¡Gana un pasaje + boleto al partido de Bolivia si clasifica!",
            inline=False
        )
        
        embed.add_field(
            name="Comandos disponibles",
            value="!promociones, !sorteo, !bolivia, !cita, !consulta, !pagar, !beneficios",
            inline=False
        )
        
        await ctx.send(embed=embed)
    
    async def handle_promotions(self, ctx):
        """Manejar comando !promociones"""
        # Implementar lógica similar a Telegram
        await ctx.send("Funcionalidad de promociones en desarrollo...")
    
    async def handle_raffle(self, ctx):
        """Manejar comando !sorteo"""
        # Implementar lógica similar a Telegram
        await ctx.send("Funcionalidad de sorteos en desarrollo...")
    
    async def handle_bolivia_raffle(self, ctx):
        """Manejar comando !bolivia"""
        # Implementar lógica similar a Telegram
        await ctx.send("Funcionalidad de sorteo Bolivia en desarrollo...")
    
    async def on_ready(self):
        print(f'{self.user} has connected to Discord!')

def create_panacea_bots(medical_system: MedicalPromotionSystem) -> Dict[str, Any]:
    """Crear bots de Panacea Icono S.A."""
    
    # Configuración de bots
    bot_configs = {
        "telegram_promotion": BotConfig(
            name="Panacea Promotion Bot",
            token=os.getenv("TELEGRAM_BOT_TOKEN_PROMOTION", ""),
            description="Bot de promociones de cirugía plástica",
            commands=["/start", "/promociones", "/cirugias", "/descuentos", "/sorteo", "/bolivia", "/cita", "/consulta", "/pagar", "/beneficios"],
            channels=["telegram"],
            is_active=True
        ),
        "discord_promotion": BotConfig(
            name="Panacea Discord Bot",
            token=os.getenv("DISCORD_BOT_TOKEN_PROMOTION", ""),
            description="Bot de Discord para promociones",
            commands=["!start", "!promociones", "!sorteo", "!bolivia", "!cita", "!consulta", "!pagar", "!beneficios"],
            channels=["discord"],
            is_active=True
        )
    }
    
    # Crear bots
    bots = {}
    
    if bot_configs["telegram_promotion"].token:
        bots["telegram"] = PanaceaPromotionBot(bot_configs["telegram_promotion"], medical_system)
    
    if bot_configs["discord_promotion"].token:
        bots["discord"] = PanaceaDiscordBot(bot_configs["discord_promotion"], medical_system)
    
    return bots

def start_all_bots(medical_system: MedicalPromotionSystem):
    """Iniciar todos los bots"""
    bots = create_panacea_bots(medical_system)
    
    # Iniciar bots en hilos separados
    import threading
    
    for bot_name, bot in bots.items():
        if bot_name == "telegram":
            thread = threading.Thread(target=bot.start_bot)
            thread.daemon = True
            thread.start()
        elif bot_name == "discord":
            thread = threading.Thread(target=bot.run, args=(bot.config.token,))
            thread.daemon = True
            thread.start()
    
    print("Todos los bots de Panacea Icono S.A. han sido iniciados!")
