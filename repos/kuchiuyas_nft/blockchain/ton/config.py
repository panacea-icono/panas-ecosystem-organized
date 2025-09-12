# ===========================================
# KUCHIUYAS NFT ECOSYSTEM - TON Config
# ===========================================
# Configuración de TON para bots de Telegram con GPTs
# Panacea Icono S.A. - Ecosistema de 3 capas

import os
from typing import Dict, Any, List, Optional
from dataclasses import dataclass
from enum import Enum

class TelegramBotType(Enum):
    """Tipos de bots de Telegram"""
    GPT_CHAT = "gpt_chat"
    NFT_GENERATOR = "nft_generator"
    CONTENT_CREATOR = "content_creator"
    PHILOSOPHY_BOT = "philosophy_bot"
    EDUCATION_BOT = "education_bot"
    ART_BOT = "art_bot"
    REBELLION_BOT = "rebellion_bot"
    ENTERTAINMENT_BOT = "entertainment_bot"
    CONTROVERSIAL_BOT = "controversial_bot"

class ContentType(Enum):
    """Tipos de contenido para bots"""
    TEXT = "text"
    IMAGE = "image"
    AUDIO = "audio"
    VIDEO = "video"
    DOCUMENT = "document"
    STICKER = "sticker"
    ANIMATION = "animation"
    VOICE = "voice"
    VIDEO_NOTE = "video_note"

@dataclass
class TONConfig:
    """Configuración de TON para Telegram"""
    
    # TON Network
    ton_network: str = "testnet"
    ton_rpc_url: str = "https://testnet.toncenter.com/api/v2"
    ton_api_key: str = ""
    
    # Telegram Bot
    telegram_bot_token: str = ""
    telegram_webhook_url: str = ""
    telegram_webhook_secret: str = ""
    
    # GPT Integration
    openai_api_key: str = ""
    gpt_model: str = "gpt-4"
    gpt_temperature: float = 0.7
    gpt_max_tokens: int = 4000
    
    # Content Generation
    content_types: List[ContentType] = None
    bot_types: List[TelegramBotType] = None
    
    # NFT Integration
    nft_contract_address: str = ""
    nft_collection_address: str = ""
    
    # Content Categories
    content_categories: List[str] = None
    
    def __post_init__(self):
        if self.content_types is None:
            self.content_types = [
                ContentType.TEXT,
                ContentType.IMAGE,
                ContentType.AUDIO,
                ContentType.VIDEO,
                ContentType.DOCUMENT,
                ContentType.STICKER,
                ContentType.ANIMATION,
                ContentType.VOICE,
                ContentType.VIDEO_NOTE
            ]
        
        if self.bot_types is None:
            self.bot_types = [
                TelegramBotType.GPT_CHAT,
                TelegramBotType.NFT_GENERATOR,
                TelegramBotType.CONTENT_CREATOR,
                TelegramBotType.PHILOSOPHY_BOT,
                TelegramBotType.EDUCATION_BOT,
                TelegramBotType.ART_BOT,
                TelegramBotType.REBELLION_BOT,
                TelegramBotType.ENTERTAINMENT_BOT,
                TelegramBotType.CONTROVERSIAL_BOT
            ]
        
        if self.content_categories is None:
            self.content_categories = [
                "porno", "historia", "filosofia", "educacion", "arte",
                "rebeldia", "entretenimiento", "controversial"
            ]

# Configuración por defecto
DEFAULT_TON_CONFIG = TONConfig()

# Configuración de bots por tipo
BOT_CONFIGS = {
    TelegramBotType.GPT_CHAT: {
        "name": "Kuchiuyas GPT Chat",
        "description": "Bot de chat con GPT para conversaciones inteligentes",
        "commands": ["/chat", "/gpt", "/ask", "/help"],
        "content_types": [ContentType.TEXT],
        "gpt_model": "gpt-4",
        "temperature": 0.7,
        "max_tokens": 4000
    },
    TelegramBotType.NFT_GENERATOR: {
        "name": "Kuchiuyas NFT Generator",
        "description": "Generador de NFTs con IA",
        "commands": ["/generate", "/mint", "/create", "/nft"],
        "content_types": [ContentType.TEXT, ContentType.IMAGE],
        "gpt_model": "gpt-4",
        "temperature": 0.8,
        "max_tokens": 2000
    },
    TelegramBotType.CONTENT_CREATOR: {
        "name": "Kuchiuyas Content Creator",
        "description": "Creador de contenido multimedia",
        "commands": ["/create", "/generate", "/content", "/media"],
        "content_types": [ContentType.TEXT, ContentType.IMAGE, ContentType.AUDIO, ContentType.VIDEO],
        "gpt_model": "gpt-4",
        "temperature": 0.9,
        "max_tokens": 3000
    },
    TelegramBotType.PHILOSOPHY_BOT: {
        "name": "Kuchiuyas Philosophy Bot",
        "description": "Bot de filosofía y pensamiento libertario",
        "commands": ["/philosophy", "/think", "/debate", "/libertarian"],
        "content_types": [ContentType.TEXT, ContentType.DOCUMENT],
        "gpt_model": "gpt-4",
        "temperature": 0.6,
        "max_tokens": 5000
    },
    TelegramBotType.EDUCATION_BOT: {
        "name": "Kuchiuyas Education Bot",
        "description": "Bot educativo y didáctico",
        "commands": ["/learn", "/teach", "/education", "/study"],
        "content_types": [ContentType.TEXT, ContentType.DOCUMENT, ContentType.VIDEO],
        "gpt_model": "gpt-4",
        "temperature": 0.5,
        "max_tokens": 4000
    },
    TelegramBotType.ART_BOT: {
        "name": "Kuchiuyas Art Bot",
        "description": "Bot de arte y creatividad",
        "commands": ["/art", "/create", "/draw", "/design"],
        "content_types": [ContentType.TEXT, ContentType.IMAGE, ContentType.ANIMATION],
        "gpt_model": "gpt-4",
        "temperature": 0.9,
        "max_tokens": 3000
    },
    TelegramBotType.REBELLION_BOT: {
        "name": "Kuchiuyas Rebellion Bot",
        "description": "Bot rebelde y contracultural",
        "commands": ["/rebel", "/revolution", "/freedom", "/anarchy"],
        "content_types": [ContentType.TEXT, ContentType.IMAGE, ContentType.VIDEO],
        "gpt_model": "gpt-4",
        "temperature": 0.8,
        "max_tokens": 4000
    },
    TelegramBotType.ENTERTAINMENT_BOT: {
        "name": "Kuchiuyas Entertainment Bot",
        "description": "Bot de entretenimiento y humor",
        "commands": ["/fun", "/joke", "/entertain", "/comedy"],
        "content_types": [ContentType.TEXT, ContentType.IMAGE, ContentType.STICKER, ContentType.ANIMATION],
        "gpt_model": "gpt-4",
        "temperature": 0.9,
        "max_tokens": 2000
    },
    TelegramBotType.CONTROVERSIAL_BOT: {
        "name": "Kuchiuyas Controversial Bot",
        "description": "Bot polémico y no políticamente correcto",
        "commands": ["/controversial", "/taboo", "/provocative", "/unfiltered"],
        "content_types": [ContentType.TEXT, ContentType.IMAGE, ContentType.VIDEO],
        "gpt_model": "gpt-4",
        "temperature": 0.9,
        "max_tokens": 4000,
        "age_restriction": 18
    }
}

# Configuración de contenido por categoría
CONTENT_CATEGORY_CONFIGS = {
    "porno": {
        "description": "Contenido adulto y explícito",
        "age_restriction": 18,
        "content_warnings": ["sexual_content", "explicit_language", "adult_themes"],
        "bot_types": [TelegramBotType.CONTENT_CREATOR, TelegramBotType.NFT_GENERATOR],
        "content_types": [ContentType.TEXT, ContentType.IMAGE, ContentType.VIDEO],
        "gpt_temperature": 0.9,
        "moderation": "strict"
    },
    "historia": {
        "description": "Contenido histórico y documental",
        "age_restriction": 0,
        "content_warnings": [],
        "bot_types": [TelegramBotType.EDUCATION_BOT, TelegramBotType.CONTENT_CREATOR],
        "content_types": [ContentType.TEXT, ContentType.DOCUMENT, ContentType.VIDEO],
        "gpt_temperature": 0.6,
        "moderation": "moderate"
    },
    "filosofia": {
        "description": "Contenido filosófico y reflexivo",
        "age_restriction": 0,
        "content_warnings": ["complex_themes", "philosophical_content"],
        "bot_types": [TelegramBotType.PHILOSOPHY_BOT, TelegramBotType.EDUCATION_BOT],
        "content_types": [ContentType.TEXT, ContentType.DOCUMENT],
        "gpt_temperature": 0.6,
        "moderation": "light"
    },
    "educacion": {
        "description": "Contenido educativo y didáctico",
        "age_restriction": 0,
        "content_warnings": [],
        "bot_types": [TelegramBotType.EDUCATION_BOT, TelegramBotType.CONTENT_CREATOR],
        "content_types": [ContentType.TEXT, ContentType.DOCUMENT, ContentType.VIDEO],
        "gpt_temperature": 0.5,
        "moderation": "moderate"
    },
    "arte": {
        "description": "Contenido artístico y creativo",
        "age_restriction": 0,
        "content_warnings": [],
        "bot_types": [TelegramBotType.ART_BOT, TelegramBotType.CONTENT_CREATOR],
        "content_types": [ContentType.TEXT, ContentType.IMAGE, ContentType.ANIMATION],
        "gpt_temperature": 0.9,
        "moderation": "light"
    },
    "rebeldia": {
        "description": "Contenido rebelde y contracultural",
        "age_restriction": 16,
        "content_warnings": ["rebellious_content", "anti-establishment"],
        "bot_types": [TelegramBotType.REBELLION_BOT, TelegramBotType.PHILOSOPHY_BOT],
        "content_types": [ContentType.TEXT, ContentType.IMAGE, ContentType.VIDEO],
        "gpt_temperature": 0.8,
        "moderation": "moderate"
    },
    "entretenimiento": {
        "description": "Contenido de entretenimiento",
        "age_restriction": 0,
        "content_warnings": [],
        "bot_types": [TelegramBotType.ENTERTAINMENT_BOT, TelegramBotType.CONTENT_CREATOR],
        "content_types": [ContentType.TEXT, ContentType.IMAGE, ContentType.STICKER, ContentType.ANIMATION],
        "gpt_temperature": 0.9,
        "moderation": "light"
    },
    "controversial": {
        "description": "Contenido polémico y no políticamente correcto",
        "age_restriction": 18,
        "content_warnings": ["controversial_content", "provocative_themes", "adult_language"],
        "bot_types": [TelegramBotType.CONTROVERSIAL_BOT, TelegramBotType.REBELLION_BOT],
        "content_types": [ContentType.TEXT, ContentType.IMAGE, ContentType.VIDEO],
        "gpt_temperature": 0.9,
        "moderation": "strict"
    }
}

# Configuración de TON Network
TON_NETWORK_CONFIGS = {
    "mainnet": {
        "rpc_url": "https://toncenter.com/api/v2",
        "explorer": "https://tonscan.org",
        "testnet": False
    },
    "testnet": {
        "rpc_url": "https://testnet.toncenter.com/api/v2",
        "explorer": "https://testnet.tonscan.org",
        "testnet": True
    }
}

# Configuración de webhooks
WEBHOOK_CONFIG = {
    "enabled": True,
    "url": "https://api.kuchiuyas.com/telegram/webhook",
    "secret": "kuchiuyas_webhook_secret",
    "max_connections": 100,
    "allowed_updates": ["message", "callback_query", "inline_query"]
}
