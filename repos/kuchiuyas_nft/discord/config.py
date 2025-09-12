# ===========================================
# KUCHIUYAS NFT ECOSYSTEM - Discord Config
# ===========================================
# Configuración de Discord con bots de IA
# Panacea Icono S.A. - Ecosistema de 3 capas

import os
from typing import Dict, Any, List, Optional
from dataclasses import dataclass
from enum import Enum

class DiscordBotType(Enum):
    """Tipos de bots de Discord"""
    GPT_CHAT = "gpt_chat"
    NFT_GENERATOR = "nft_generator"
    CONTENT_CREATOR = "content_creator"
    PHILOSOPHY_BOT = "philosophy_bot"
    EDUCATION_BOT = "education_bot"
    ART_BOT = "art_bot"
    REBELLION_BOT = "rebellion_bot"
    ENTERTAINMENT_BOT = "entertainment_bot"
    CONTROVERSIAL_BOT = "controversial_bot"
    MODERATION_BOT = "moderation_bot"
    MUSIC_BOT = "music_bot"
    GAME_BOT = "game_bot"

class DiscordChannelType(Enum):
    """Tipos de canales de Discord"""
    GENERAL = "general"
    NFT_DISCUSSION = "nft_discussion"
    PHILOSOPHY = "philosophy"
    EDUCATION = "education"
    ART = "art"
    REBELLION = "rebellion"
    ENTERTAINMENT = "entertainment"
    CONTROVERSIAL = "controversial"
    NSFW = "nsfw"
    VOICE = "voice"
    STAGE = "stage"

@dataclass
class DiscordConfig:
    """Configuración de Discord"""
    
    # Discord Bot
    discord_bot_token: str = ""
    discord_client_id: str = ""
    discord_client_secret: str = ""
    discord_guild_id: str = ""
    
    # Bot Types
    bot_types: List[DiscordBotType] = None
    
    # Channel Configuration
    channels: List[DiscordChannelType] = None
    
    # GPT Integration
    openai_api_key: str = ""
    gpt_model: str = "gpt-4"
    gpt_temperature: float = 0.7
    gpt_max_tokens: int = 4000
    
    # Content Categories
    content_categories: List[str] = None
    
    # Permissions
    admin_roles: List[str] = None
    moderator_roles: List[str] = None
    nsfw_roles: List[str] = None
    
    def __post_init__(self):
        if self.bot_types is None:
            self.bot_types = [
                DiscordBotType.GPT_CHAT,
                DiscordBotType.NFT_GENERATOR,
                DiscordBotType.CONTENT_CREATOR,
                DiscordBotType.PHILOSOPHY_BOT,
                DiscordBotType.EDUCATION_BOT,
                DiscordBotType.ART_BOT,
                DiscordBotType.REBELLION_BOT,
                DiscordBotType.ENTERTAINMENT_BOT,
                DiscordBotType.CONTROVERSIAL_BOT,
                DiscordBotType.MODERATION_BOT,
                DiscordBotType.MUSIC_BOT,
                DiscordBotType.GAME_BOT
            ]
        
        if self.channels is None:
            self.channels = [
                DiscordChannelType.GENERAL,
                DiscordChannelType.NFT_DISCUSSION,
                DiscordChannelType.PHILOSOPHY,
                DiscordChannelType.EDUCATION,
                DiscordChannelType.ART,
                DiscordChannelType.REBELLION,
                DiscordChannelType.ENTERTAINMENT,
                DiscordChannelType.CONTROVERSIAL,
                DiscordChannelType.NSFW,
                DiscordChannelType.VOICE,
                DiscordChannelType.STAGE
            ]
        
        if self.content_categories is None:
            self.content_categories = [
                "porno", "historia", "filosofia", "educacion", "arte",
                "rebeldia", "entretenimiento", "controversial"
            ]
        
        if self.admin_roles is None:
            self.admin_roles = ["Admin", "Owner", "Creator"]
        
        if self.moderator_roles is None:
            self.moderator_roles = ["Moderator", "Helper", "Staff"]
        
        if self.nsfw_roles is None:
            self.nsfw_roles = ["NSFW", "Adult", "18+"]

# Configuración por defecto
DEFAULT_DISCORD_CONFIG = DiscordConfig()

# Configuración de bots por tipo
DISCORD_BOT_CONFIGS = {
    DiscordBotType.GPT_CHAT: {
        "name": "Kuchiuyas GPT Chat",
        "description": "Bot de chat con GPT para conversaciones inteligentes",
        "prefix": "!",
        "commands": ["chat", "gpt", "ask", "help"],
        "permissions": ["send_messages", "read_message_history", "add_reactions"],
        "content_types": ["text"],
        "gpt_model": "gpt-4",
        "temperature": 0.7,
        "max_tokens": 4000
    },
    DiscordBotType.NFT_GENERATOR: {
        "name": "Kuchiuyas NFT Generator",
        "description": "Generador de NFTs con IA",
        "prefix": "!",
        "commands": ["generate", "mint", "create", "nft"],
        "permissions": ["send_messages", "read_message_history", "attach_files", "embed_links"],
        "content_types": ["text", "image"],
        "gpt_model": "gpt-4",
        "temperature": 0.8,
        "max_tokens": 2000
    },
    DiscordBotType.CONTENT_CREATOR: {
        "name": "Kuchiuyas Content Creator",
        "description": "Creador de contenido multimedia",
        "prefix": "!",
        "commands": ["create", "generate", "content", "media"],
        "permissions": ["send_messages", "read_message_history", "attach_files", "embed_links", "use_external_emojis"],
        "content_types": ["text", "image", "audio", "video"],
        "gpt_model": "gpt-4",
        "temperature": 0.9,
        "max_tokens": 3000
    },
    DiscordBotType.PHILOSOPHY_BOT: {
        "name": "Kuchiuyas Philosophy Bot",
        "description": "Bot de filosofía y pensamiento libertario",
        "prefix": "!",
        "commands": ["philosophy", "think", "debate", "libertarian"],
        "permissions": ["send_messages", "read_message_history", "add_reactions"],
        "content_types": ["text"],
        "gpt_model": "gpt-4",
        "temperature": 0.6,
        "max_tokens": 5000
    },
    DiscordBotType.EDUCATION_BOT: {
        "name": "Kuchiuyas Education Bot",
        "description": "Bot educativo y didáctico",
        "prefix": "!",
        "commands": ["learn", "teach", "education", "study"],
        "permissions": ["send_messages", "read_message_history", "attach_files", "embed_links"],
        "content_types": ["text", "image", "video"],
        "gpt_model": "gpt-4",
        "temperature": 0.5,
        "max_tokens": 4000
    },
    DiscordBotType.ART_BOT: {
        "name": "Kuchiuyas Art Bot",
        "description": "Bot de arte y creatividad",
        "prefix": "!",
        "commands": ["art", "create", "draw", "design"],
        "permissions": ["send_messages", "read_message_history", "attach_files", "embed_links"],
        "content_types": ["text", "image"],
        "gpt_model": "gpt-4",
        "temperature": 0.9,
        "max_tokens": 3000
    },
    DiscordBotType.REBELLION_BOT: {
        "name": "Kuchiuyas Rebellion Bot",
        "description": "Bot rebelde y contracultural",
        "prefix": "!",
        "commands": ["rebel", "revolution", "freedom", "anarchy"],
        "permissions": ["send_messages", "read_message_history", "add_reactions"],
        "content_types": ["text", "image", "video"],
        "gpt_model": "gpt-4",
        "temperature": 0.8,
        "max_tokens": 4000
    },
    DiscordBotType.ENTERTAINMENT_BOT: {
        "name": "Kuchiuyas Entertainment Bot",
        "description": "Bot de entretenimiento y humor",
        "prefix": "!",
        "commands": ["fun", "joke", "entertain", "comedy"],
        "permissions": ["send_messages", "read_message_history", "add_reactions", "use_external_emojis"],
        "content_types": ["text", "image", "gif"],
        "gpt_model": "gpt-4",
        "temperature": 0.9,
        "max_tokens": 2000
    },
    DiscordBotType.CONTROVERSIAL_BOT: {
        "name": "Kuchiuyas Controversial Bot",
        "description": "Bot polémico y no políticamente correcto",
        "prefix": "!",
        "commands": ["controversial", "taboo", "provocative", "unfiltered"],
        "permissions": ["send_messages", "read_message_history", "add_reactions"],
        "content_types": ["text", "image", "video"],
        "gpt_model": "gpt-4",
        "temperature": 0.9,
        "max_tokens": 4000,
        "age_restriction": 18
    },
    DiscordBotType.MODERATION_BOT: {
        "name": "Kuchiuyas Moderation Bot",
        "description": "Bot de moderación y administración",
        "prefix": "!",
        "commands": ["mod", "ban", "kick", "warn", "mute"],
        "permissions": ["manage_messages", "manage_channels", "manage_roles", "ban_members", "kick_members"],
        "content_types": ["text"],
        "gpt_model": "gpt-4",
        "temperature": 0.3,
        "max_tokens": 1000
    },
    DiscordBotType.MUSIC_BOT: {
        "name": "Kuchiuyas Music Bot",
        "description": "Bot de música y audio",
        "prefix": "!",
        "commands": ["play", "pause", "stop", "skip", "queue"],
        "permissions": ["connect", "speak", "use_voice_activation"],
        "content_types": ["audio"],
        "gpt_model": "gpt-4",
        "temperature": 0.7,
        "max_tokens": 2000
    },
    DiscordBotType.GAME_BOT: {
        "name": "Kuchiuyas Game Bot",
        "description": "Bot de juegos y entretenimiento",
        "prefix": "!",
        "commands": ["game", "play", "start", "join", "leave"],
        "permissions": ["send_messages", "read_message_history", "add_reactions"],
        "content_types": ["text", "image"],
        "gpt_model": "gpt-4",
        "temperature": 0.8,
        "max_tokens": 3000
    }
}

# Configuración de canales por tipo
DISCORD_CHANNEL_CONFIGS = {
    DiscordChannelType.GENERAL: {
        "name": "general",
        "description": "Canal general de discusión",
        "type": "text",
        "nsfw": False,
        "permissions": ["send_messages", "read_message_history"],
        "bot_types": [DiscordBotType.GPT_CHAT, DiscordBotType.ENTERTAINMENT_BOT]
    },
    DiscordChannelType.NFT_DISCUSSION: {
        "name": "nft-discussion",
        "description": "Discusión sobre NFTs y blockchain",
        "type": "text",
        "nsfw": False,
        "permissions": ["send_messages", "read_message_history", "attach_files", "embed_links"],
        "bot_types": [DiscordBotType.NFT_GENERATOR, DiscordBotType.CONTENT_CREATOR]
    },
    DiscordChannelType.PHILOSOPHY: {
        "name": "philosophy",
        "description": "Discusión filosófica y libertaria",
        "type": "text",
        "nsfw": False,
        "permissions": ["send_messages", "read_message_history"],
        "bot_types": [DiscordBotType.PHILOSOPHY_BOT, DiscordBotType.EDUCATION_BOT]
    },
    DiscordChannelType.EDUCATION: {
        "name": "education",
        "description": "Contenido educativo y didáctico",
        "type": "text",
        "nsfw": False,
        "permissions": ["send_messages", "read_message_history", "attach_files", "embed_links"],
        "bot_types": [DiscordBotType.EDUCATION_BOT, DiscordBotType.CONTENT_CREATOR]
    },
    DiscordChannelType.ART: {
        "name": "art",
        "description": "Arte y creatividad",
        "type": "text",
        "nsfw": False,
        "permissions": ["send_messages", "read_message_history", "attach_files", "embed_links"],
        "bot_types": [DiscordBotType.ART_BOT, DiscordBotType.CONTENT_CREATOR]
    },
    DiscordChannelType.REBELLION: {
        "name": "rebellion",
        "description": "Contenido rebelde y contracultural",
        "type": "text",
        "nsfw": False,
        "permissions": ["send_messages", "read_message_history"],
        "bot_types": [DiscordBotType.REBELLION_BOT, DiscordBotType.PHILOSOPHY_BOT]
    },
    DiscordChannelType.ENTERTAINMENT: {
        "name": "entertainment",
        "description": "Entretenimiento y humor",
        "type": "text",
        "nsfw": False,
        "permissions": ["send_messages", "read_message_history", "add_reactions"],
        "bot_types": [DiscordBotType.ENTERTAINMENT_BOT, DiscordBotType.GAME_BOT]
    },
    DiscordChannelType.CONTROVERSIAL: {
        "name": "controversial",
        "description": "Contenido polémico y no políticamente correcto",
        "type": "text",
        "nsfw": True,
        "permissions": ["send_messages", "read_message_history"],
        "bot_types": [DiscordBotType.CONTROVERSIAL_BOT, DiscordBotType.REBELLION_BOT],
        "age_restriction": 18
    },
    DiscordChannelType.NSFW: {
        "name": "nsfw",
        "description": "Contenido adulto y explícito",
        "type": "text",
        "nsfw": True,
        "permissions": ["send_messages", "read_message_history", "attach_files", "embed_links"],
        "bot_types": [DiscordBotType.CONTENT_CREATOR, DiscordBotType.NFT_GENERATOR],
        "age_restriction": 18
    },
    DiscordChannelType.VOICE: {
        "name": "voice-chat",
        "description": "Chat de voz",
        "type": "voice",
        "nsfw": False,
        "permissions": ["connect", "speak"],
        "bot_types": [DiscordBotType.MUSIC_BOT]
    },
    DiscordChannelType.STAGE: {
        "name": "stage",
        "description": "Stage para presentaciones",
        "type": "stage",
        "nsfw": False,
        "permissions": ["connect", "speak", "request_to_speak"],
        "bot_types": [DiscordBotType.MUSIC_BOT, DiscordBotType.EDUCATION_BOT]
    }
}

# Configuración de roles
DISCORD_ROLE_CONFIGS = {
    "Admin": {
        "permissions": ["administrator"],
        "color": 0xff0000,
        "mentionable": True,
        "hoist": True
    },
    "Moderator": {
        "permissions": ["manage_messages", "manage_channels", "kick_members", "ban_members"],
        "color": 0x00ff00,
        "mentionable": True,
        "hoist": True
    },
    "NSFW": {
        "permissions": ["send_messages", "read_message_history"],
        "color": 0xff69b4,
        "mentionable": False,
        "hoist": False
    },
    "VIP": {
        "permissions": ["send_messages", "read_message_history", "attach_files", "embed_links"],
        "color": 0xffd700,
        "mentionable": True,
        "hoist": True
    },
    "Member": {
        "permissions": ["send_messages", "read_message_history"],
        "color": 0x00bfff,
        "mentionable": False,
        "hoist": False
    }
}

# Configuración de contenido por categoría
DISCORD_CONTENT_CATEGORY_CONFIGS = {
    "porno": {
        "description": "Contenido adulto y explícito",
        "age_restriction": 18,
        "content_warnings": ["sexual_content", "explicit_language", "adult_themes"],
        "bot_types": [DiscordBotType.CONTENT_CREATOR, DiscordBotType.NFT_GENERATOR],
        "channels": [DiscordChannelType.NSFW],
        "roles": ["NSFW"],
        "moderation": "strict"
    },
    "historia": {
        "description": "Contenido histórico y documental",
        "age_restriction": 0,
        "content_warnings": [],
        "bot_types": [DiscordBotType.EDUCATION_BOT, DiscordBotType.CONTENT_CREATOR],
        "channels": [DiscordChannelType.EDUCATION],
        "roles": ["Member"],
        "moderation": "moderate"
    },
    "filosofia": {
        "description": "Contenido filosófico y reflexivo",
        "age_restriction": 0,
        "content_warnings": ["complex_themes", "philosophical_content"],
        "bot_types": [DiscordBotType.PHILOSOPHY_BOT, DiscordBotType.EDUCATION_BOT],
        "channels": [DiscordChannelType.PHILOSOPHY],
        "roles": ["Member"],
        "moderation": "light"
    },
    "educacion": {
        "description": "Contenido educativo y didáctico",
        "age_restriction": 0,
        "content_warnings": [],
        "bot_types": [DiscordBotType.EDUCATION_BOT, DiscordBotType.CONTENT_CREATOR],
        "channels": [DiscordChannelType.EDUCATION],
        "roles": ["Member"],
        "moderation": "moderate"
    },
    "arte": {
        "description": "Contenido artístico y creativo",
        "age_restriction": 0,
        "content_warnings": [],
        "bot_types": [DiscordBotType.ART_BOT, DiscordBotType.CONTENT_CREATOR],
        "channels": [DiscordChannelType.ART],
        "roles": ["Member"],
        "moderation": "light"
    },
    "rebeldia": {
        "description": "Contenido rebelde y contracultural",
        "age_restriction": 16,
        "content_warnings": ["rebellious_content", "anti-establishment"],
        "bot_types": [DiscordBotType.REBELLION_BOT, DiscordBotType.PHILOSOPHY_BOT],
        "channels": [DiscordChannelType.REBELLION],
        "roles": ["Member"],
        "moderation": "moderate"
    },
    "entretenimiento": {
        "description": "Contenido de entretenimiento",
        "age_restriction": 0,
        "content_warnings": [],
        "bot_types": [DiscordBotType.ENTERTAINMENT_BOT, DiscordBotType.GAME_BOT],
        "channels": [DiscordChannelType.ENTERTAINMENT],
        "roles": ["Member"],
        "moderation": "light"
    },
    "controversial": {
        "description": "Contenido polémico y no políticamente correcto",
        "age_restriction": 18,
        "content_warnings": ["controversial_content", "provocative_themes", "adult_language"],
        "bot_types": [DiscordBotType.CONTROVERSIAL_BOT, DiscordBotType.REBELLION_BOT],
        "channels": [DiscordChannelType.CONTROVERSIAL],
        "roles": ["NSFW"],
        "moderation": "strict"
    }
}
