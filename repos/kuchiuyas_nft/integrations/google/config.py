# ===========================================
# KUCHIUYAS NFT ECOSYSTEM - Google APIs Config
# ===========================================
# Configuración de Google APIs para el ecosistema Panacea Icono S.A.
# Incluye: OAuth, Analytics, Cloud, Telegram Wallet

import os
from typing import Dict, Any, List, Optional
from dataclasses import dataclass
from enum import Enum

class GoogleService(Enum):
    """Servicios de Google disponibles"""
    OAUTH = "oauth"
    ANALYTICS = "analytics"
    TAG_MANAGER = "tag_manager"
    ADS = "ads"
    CLOUD = "cloud"
    TRANSLATE = "translate"
    VISION = "vision"
    SPEECH = "speech"
    YOUTUBE = "youtube"
    DRIVE = "drive"
    SHEETS = "sheets"
    DOCS = "docs"
    CALENDAR = "calendar"
    GMAIL = "gmail"

class OAuthScope(Enum):
    """Scopes de OAuth de Google"""
    PROFILE = "https://www.googleapis.com/auth/userinfo.profile"
    EMAIL = "https://www.googleapis.com/auth/userinfo.email"
    OPENID = "openid"
    ANALYTICS = "https://www.googleapis.com/auth/analytics.readonly"
    YOUTUBE = "https://www.googleapis.com/auth/youtube.readonly"
    DRIVE = "https://www.googleapis.com/auth/drive.readonly"
    SHEETS = "https://www.googleapis.com/auth/spreadsheets"
    DOCS = "https://www.googleapis.com/auth/documents"
    CALENDAR = "https://www.googleapis.com/auth/calendar"
    GMAIL = "https://www.googleapis.com/auth/gmail.readonly"

@dataclass
class GoogleConfig:
    """Configuración de Google APIs"""
    
    # API Keys
    api_key_1: str = "AIzaSyDmmXhBa_49f87CLvryijjv1ej7QqLwWbw"
    api_key_2: str = "AIzaSyBGCtCM-NbPgn4LKQuXbAo5eGuEditvOEI"
    
    # OAuth Authentication
    client_id_1: str = "679153659202-bfqgg76ftu02des8srjjk63nbv5elv9p.apps.googleusercontent.com"
    client_id_2: str = "679153659202-kabcm9tkbbifp1sfk4vfihlch87v6m3v.apps.googleusercontent.com"
    client_secret_1: str = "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"
    client_secret_2: str = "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"
    
    # Google Services
    analytics_id: str = ""
    tag_manager_id: str = ""
    ads_id: str = ""
    cloud_project_id: str = "kuchiuyas-nft-ecosystem"
    cloud_region: str = "us-central1"
    
    # Telegram Wallet Integration
    telegram_wallet_user_id: str = "104233824699580798071"
    telegram_wallet_service_account: str = "registrowallet@telegram-bot-431420.iam.gserviceaccount.com"
    telegram_wallet_project_id: str = "telegram-bot-431420"
    
    # OAuth Configuration
    redirect_uri: str = "http://localhost:8000/auth/google/callback"
    scopes: List[OAuthScope] = None
    
    # API Configuration
    timeout: int = 30
    retry_count: int = 3
    rate_limit: int = 1000  # requests per minute
    
    def __post_init__(self):
        if self.scopes is None:
            self.scopes = [
                OAuthScope.PROFILE,
                OAuthScope.EMAIL,
                OAuthScope.OPENID,
                OAuthScope.ANALYTICS,
                OAuthScope.YOUTUBE,
                OAuthScope.DRIVE,
                OAuthScope.SHEETS,
                OAuthScope.DOCS,
                OAuthScope.CALENDAR,
                OAuthScope.GMAIL
            ]
    
    @classmethod
    def from_env(cls) -> 'GoogleConfig':
        """Crear configuración desde variables de entorno"""
        return cls(
            api_key_1=os.getenv('GOOGLE_API_KEY_1', 'AIzaSyDmmXhBa_49f87CLvryijjv1ej7QqLwWbw'),
            api_key_2=os.getenv('GOOGLE_API_KEY_2', 'AIzaSyBGCtCM-NbPgn4LKQuXbAo5eGuEditvOEI'),
            client_id_1=os.getenv('GOOGLE_CLIENT_ID_1', '679153659202-bfqgg76ftu02des8srjjk63nbv5elv9p.apps.googleusercontent.com'),
            client_id_2=os.getenv('GOOGLE_CLIENT_ID_2', '679153659202-kabcm9tkbbifp1sfk4vfihlch87v6m3v.apps.googleusercontent.com'),
            client_secret_1=os.getenv('GOOGLE_CLIENT_SECRET_1', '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'),
            client_secret_2=os.getenv('GOOGLE_CLIENT_SECRET_2', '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'),
            analytics_id=os.getenv('GOOGLE_ANALYTICS_ID', ''),
            tag_manager_id=os.getenv('GOOGLE_TAG_MANAGER_ID', ''),
            ads_id=os.getenv('GOOGLE_ADS_ID', ''),
            cloud_project_id=os.getenv('GOOGLE_CLOUD_PROJECT_ID', 'kuchiuyas-nft-ecosystem'),
            cloud_region=os.getenv('GOOGLE_CLOUD_REGION', 'us-central1'),
            telegram_wallet_user_id=os.getenv('TELEGRAM_WALLET_USER_ID', '104233824699580798071'),
            telegram_wallet_service_account=os.getenv('TELEGRAM_WALLET_SERVICE_ACCOUNT', 'registrowallet@telegram-bot-431420.iam.gserviceaccount.com'),
            telegram_wallet_project_id=os.getenv('TELEGRAM_WALLET_PROJECT_ID', 'telegram-bot-431420'),
            redirect_uri=os.getenv('GOOGLE_REDIRECT_URI', 'http://localhost:8000/auth/google/callback')
        )

# Configuración por defecto
DEFAULT_GOOGLE_CONFIG = GoogleConfig.from_env()

# Configuración de servicios de Google
GOOGLE_SERVICES_CONFIG = {
    GoogleService.OAUTH: {
        "name": "Google OAuth",
        "description": "Autenticación con Google",
        "api_key": "client_id_1",
        "base_url": "https://accounts.google.com",
        "endpoints": {
            "authorize": "https://accounts.google.com/o/oauth2/v2/auth",
            "token": "https://oauth2.googleapis.com/token",
            "userinfo": "https://www.googleapis.com/oauth2/v2/userinfo"
        },
        "scopes": [OAuthScope.PROFILE, OAuthScope.EMAIL, OAuthScope.OPENID]
    },
    GoogleService.ANALYTICS: {
        "name": "Google Analytics",
        "description": "Análisis de tráfico web",
        "api_key": "api_key_1",
        "base_url": "https://analytics.googleapis.com",
        "endpoints": {
            "reports": "https://analyticsreporting.googleapis.com/v4/reports:batchGet",
            "data": "https://analyticsdata.googleapis.com/v1beta"
        },
        "scopes": [OAuthScope.ANALYTICS]
    },
    GoogleService.TAG_MANAGER: {
        "name": "Google Tag Manager",
        "description": "Gestión de etiquetas",
        "api_key": "api_key_1",
        "base_url": "https://www.googleapis.com/tagmanager/v2",
        "endpoints": {
            "accounts": "https://www.googleapis.com/tagmanager/v2/accounts",
            "containers": "https://www.googleapis.com/tagmanager/v2/accounts/{accountId}/containers"
        },
        "scopes": [OAuthScope.ANALYTICS]
    },
    GoogleService.ADS: {
        "name": "Google Ads",
        "description": "Publicidad en Google",
        "api_key": "api_key_1",
        "base_url": "https://googleads.googleapis.com",
        "endpoints": {
            "campaigns": "https://googleads.googleapis.com/v14/customers/{customerId}/campaigns"
        },
        "scopes": [OAuthScope.ANALYTICS]
    },
    GoogleService.CLOUD: {
        "name": "Google Cloud",
        "description": "Servicios en la nube",
        "api_key": "api_key_1",
        "base_url": "https://cloudresourcemanager.googleapis.com",
        "endpoints": {
            "projects": "https://cloudresourcemanager.googleapis.com/v1/projects"
        },
        "scopes": [OAuthScope.ANALYTICS]
    },
    GoogleService.TRANSLATE: {
        "name": "Google Translate",
        "description": "Traducción de texto",
        "api_key": "api_key_1",
        "base_url": "https://translation.googleapis.com",
        "endpoints": {
            "translate": "https://translation.googleapis.com/language/translate/v2"
        },
        "scopes": []
    },
    GoogleService.VISION: {
        "name": "Google Vision",
        "description": "Análisis de imágenes",
        "api_key": "api_key_1",
        "base_url": "https://vision.googleapis.com",
        "endpoints": {
            "annotate": "https://vision.googleapis.com/v1/images:annotate"
        },
        "scopes": []
    },
    GoogleService.SPEECH: {
        "name": "Google Speech",
        "description": "Reconocimiento de voz",
        "api_key": "api_key_1",
        "base_url": "https://speech.googleapis.com",
        "endpoints": {
            "recognize": "https://speech.googleapis.com/v1/speech:recognize"
        },
        "scopes": []
    },
    GoogleService.YOUTUBE: {
        "name": "YouTube Data API",
        "description": "Datos de YouTube",
        "api_key": "api_key_1",
        "base_url": "https://www.googleapis.com/youtube/v3",
        "endpoints": {
            "search": "https://www.googleapis.com/youtube/v3/search",
            "videos": "https://www.googleapis.com/youtube/v3/videos"
        },
        "scopes": [OAuthScope.YOUTUBE]
    },
    GoogleService.DRIVE: {
        "name": "Google Drive",
        "description": "Almacenamiento en la nube",
        "api_key": "api_key_1",
        "base_url": "https://www.googleapis.com/drive/v3",
        "endpoints": {
            "files": "https://www.googleapis.com/drive/v3/files"
        },
        "scopes": [OAuthScope.DRIVE]
    },
    GoogleService.SHEETS: {
        "name": "Google Sheets",
        "description": "Hojas de cálculo",
        "api_key": "api_key_1",
        "base_url": "https://sheets.googleapis.com/v4",
        "endpoints": {
            "spreadsheets": "https://sheets.googleapis.com/v4/spreadsheets"
        },
        "scopes": [OAuthScope.SHEETS]
    },
    GoogleService.DOCS: {
        "name": "Google Docs",
        "description": "Documentos",
        "api_key": "api_key_1",
        "base_url": "https://docs.googleapis.com/v1",
        "endpoints": {
            "documents": "https://docs.googleapis.com/v1/documents"
        },
        "scopes": [OAuthScope.DOCS]
    },
    GoogleService.CALENDAR: {
        "name": "Google Calendar",
        "description": "Calendario",
        "api_key": "api_key_1",
        "base_url": "https://www.googleapis.com/calendar/v3",
        "endpoints": {
            "events": "https://www.googleapis.com/calendar/v3/calendars/{calendarId}/events"
        },
        "scopes": [OAuthScope.CALENDAR]
    },
    GoogleService.GMAIL: {
        "name": "Gmail",
        "description": "Correo electrónico",
        "api_key": "api_key_1",
        "base_url": "https://gmail.googleapis.com",
        "endpoints": {
            "messages": "https://gmail.googleapis.com/gmail/v1/users/{userId}/messages"
        },
        "scopes": [OAuthScope.GMAIL]
    }
}

# Configuración de Telegram Wallet
TELEGRAM_WALLET_CONFIG = {
    "user_id": "104233824699580798071",
    "service_account": "registrowallet@telegram-bot-431420.iam.gserviceaccount.com",
    "project_id": "telegram-bot-431420",
    "credentials_path": "./config/google-service-account.json",
    "scopes": [
        "https://www.googleapis.com/auth/cloud-platform",
        "https://www.googleapis.com/auth/firebase",
        "https://www.googleapis.com/auth/telegram"
    ],
    "endpoints": {
        "wallet": "https://api.telegram.org/bot{token}/getWallet",
        "payments": "https://api.telegram.org/bot{token}/sendInvoice",
        "balance": "https://api.telegram.org/bot{token}/getWalletBalance"
    }
}

# Configuración de OAuth
OAUTH_CONFIG = {
    "client_id": "679153659202-bfqgg76ftu02des8srjjk63nbv5elv9p.apps.googleusercontent.com",
    "client_secret": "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",
    "redirect_uri": "http://localhost:8000/auth/google/callback",
    "scope": "openid email profile",
    "response_type": "code",
    "access_type": "offline",
    "prompt": "consent",
    "state": "kuchiuyas_nft_ecosystem"
}

# Configuración de APIs por categoría de contenido
CONTENT_CATEGORY_APIS = {
    "porno": {
        "services": [GoogleService.VISION, GoogleService.TRANSLATE],
        "moderation": "strict",
        "content_filter": True
    },
    "historia": {
        "services": [GoogleService.TRANSLATE, GoogleService.DOCS, GoogleService.DRIVE],
        "moderation": "moderate",
        "content_filter": False
    },
    "filosofia": {
        "services": [GoogleService.TRANSLATE, GoogleService.DOCS],
        "moderation": "light",
        "content_filter": False
    },
    "educacion": {
        "services": [GoogleService.TRANSLATE, GoogleService.DOCS, GoogleService.SHEETS, GoogleService.YOUTUBE],
        "moderation": "moderate",
        "content_filter": False
    },
    "arte": {
        "services": [GoogleService.VISION, GoogleService.DRIVE, GoogleService.YOUTUBE],
        "moderation": "light",
        "content_filter": False
    },
    "rebeldia": {
        "services": [GoogleService.TRANSLATE, GoogleService.YOUTUBE],
        "moderation": "moderate",
        "content_filter": False
    },
    "entretenimiento": {
        "services": [GoogleService.YOUTUBE, GoogleService.VISION, GoogleService.SPEECH],
        "moderation": "light",
        "content_filter": False
    },
    "controversial": {
        "services": [GoogleService.TRANSLATE, GoogleService.VISION],
        "moderation": "strict",
        "content_filter": True
    }
}
