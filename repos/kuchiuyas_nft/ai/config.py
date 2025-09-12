# ===========================================
# KUCHIUYAS NFT ECOSYSTEM - AI Config
# ===========================================
# Configuración de IA y ML para el ecosistema Panacea Icono S.A.

import os
from typing import Dict, Any, Optional, List
from dataclasses import dataclass
from enum import Enum

class AIModel(Enum):
    """Modelos de IA disponibles"""
    GPT4 = "gpt-4"
    GPT35 = "gpt-3.5-turbo"
    CLAUDE = "claude-3"
    LLAMA = "llama-2"
    MISTRAL = "mistral-7b"

class ImageModel(Enum):
    """Modelos de generación de imágenes"""
    STABLE_DIFFUSION = "stable-diffusion-xl-1024-v1-0"
    MIDJOURNEY = "midjourney"
    DALLE = "dall-e-3"
    FIREFLY = "firefly"

class VoiceModel(Enum):
    """Modelos de síntesis de voz"""
    ELEVENLABS = "elevenlabs"
    AZURE = "azure"
    GOOGLE = "google"
    AMAZON = "amazon"

@dataclass
class AIConfig:
    """Configuración de IA"""
    
    # OpenAI
    openai_api_key: str = ""
    openai_organization: str = ""
    openai_model: str = "gpt-4"
    openai_max_tokens: int = 4000
    openai_temperature: float = 0.7
    
    # Hugging Face
    huggingface_api_token: str = ""
    huggingface_model_name: str = "runwayml/stable-diffusion-v1-5"
    huggingface_cache_dir: str = "./models/huggingface"
    
    # ElevenLabs
    elevenlabs_api_key: str = ""
    elevenlabs_voice_id: str = ""
    
    # Stability AI
    stability_api_key: str = ""
    stability_model: str = "stable-diffusion-xl-1024-v1-0"
    
    # Replicate
    replicate_api_token: str = ""
    
    # Configuración general
    max_retries: int = 3
    timeout: int = 30
    batch_size: int = 1
    
    @classmethod
    def from_env(cls) -> 'AIConfig':
        """Crear configuración desde variables de entorno"""
        return cls(
            openai_api_key=os.getenv('OPENAI_API_KEY', ''),
            openai_organization=os.getenv('OPENAI_ORGANIZATION', ''),
            openai_model=os.getenv('OPENAI_MODEL', 'gpt-4'),
            openai_max_tokens=int(os.getenv('OPENAI_MAX_TOKENS', '4000')),
            openai_temperature=float(os.getenv('OPENAI_TEMPERATURE', '0.7')),
            huggingface_api_token=os.getenv('HUGGINGFACE_API_TOKEN', ''),
            huggingface_model_name=os.getenv('HUGGINGFACE_MODEL_NAME', 'runwayml/stable-diffusion-v1-5'),
            huggingface_cache_dir=os.getenv('HUGGINGFACE_CACHE_DIR', './models/huggingface'),
            elevenlabs_api_key=os.getenv('ELEVENLABS_API_KEY', ''),
            elevenlabs_voice_id=os.getenv('ELEVENLABS_VOICE_ID', ''),
            stability_api_key=os.getenv('STABILITY_API_KEY', ''),
            stability_model=os.getenv('STABILITY_MODEL', 'stable-diffusion-xl-1024-v1-0'),
            replicate_api_token=os.getenv('REPLICATE_API_TOKEN', ''),
        )

# Configuración por defecto
DEFAULT_CONFIG = AIConfig.from_env()

# Modelos de texto
TEXT_MODELS = {
    'gpt-4': {
        'provider': 'openai',
        'max_tokens': 8192,
        'cost_per_token': 0.00003
    },
    'gpt-3.5-turbo': {
        'provider': 'openai',
        'max_tokens': 4096,
        'cost_per_token': 0.000002
    },
    'claude-3': {
        'provider': 'anthropic',
        'max_tokens': 100000,
        'cost_per_token': 0.000015
    },
    'llama-2-70b': {
        'provider': 'huggingface',
        'max_tokens': 4096,
        'cost_per_token': 0.000001
    }
}

# Modelos de imágenes
IMAGE_MODELS = {
    'stable-diffusion-xl-1024-v1-0': {
        'provider': 'stability',
        'resolution': '1024x1024',
        'cost_per_image': 0.04
    },
    'dall-e-3': {
        'provider': 'openai',
        'resolution': '1024x1024',
        'cost_per_image': 0.04
    },
    'midjourney': {
        'provider': 'midjourney',
        'resolution': '1024x1024',
        'cost_per_image': 0.1
    }
}

# Modelos de voz
VOICE_MODELS = {
    'elevenlabs': {
        'provider': 'elevenlabs',
        'languages': ['en', 'es', 'fr', 'de', 'it', 'pt', 'ru', 'ja', 'ko', 'zh'],
        'cost_per_character': 0.0003
    },
    'azure': {
        'provider': 'microsoft',
        'languages': ['en', 'es', 'fr', 'de', 'it', 'pt', 'ru', 'ja', 'ko', 'zh'],
        'cost_per_character': 0.0004
    },
    'google': {
        'provider': 'google',
        'languages': ['en', 'es', 'fr', 'de', 'it', 'pt', 'ru', 'ja', 'ko', 'zh'],
        'cost_per_character': 0.0002
    }
}

# Configuración de generación de contenido
CONTENT_GENERATION_CONFIG = {
    'text': {
        'max_length': 1000,
        'temperature': 0.7,
        'top_p': 0.9,
        'frequency_penalty': 0.0,
        'presence_penalty': 0.0
    },
    'image': {
        'width': 1024,
        'height': 1024,
        'num_inference_steps': 50,
        'guidance_scale': 7.5,
        'seed': None
    },
    'voice': {
        'voice_id': 'default',
        'stability': 0.5,
        'similarity_boost': 0.5,
        'style': 0.0,
        'use_speaker_boost': True
    }
}

# Configuración de prompts
PROMPT_TEMPLATES = {
    'nft_description': """
    Genera una descripción única para un NFT de Kuchiuyas con las siguientes características:
    - Estilo: {style}
    - Tema: {theme}
    - Elementos: {elements}
    - Colores: {colors}
    - Humor: {humor}
    
    La descripción debe ser creativa, única y reflejar la personalidad libertaria y pícara de Kuchiuyas.
    """,
    
    'nft_metadata': """
    Genera metadatos completos para un NFT de Kuchiuyas:
    - Nombre: {name}
    - Descripción: {description}
    - Atributos: {attributes}
    - Rareza: {rarity}
    - Historia: {story}
    
    Los metadatos deben ser únicos y atractivos para coleccionistas.
    """,
    
    'nft_story': """
    Escribe una historia corta y divertida para un NFT de Kuchiuyas:
    - Personaje: {character}
    - Situación: {situation}
    - Tono: {tone}
    - Longitud: {length}
    
    La historia debe ser entretenida y reflejar la filosofía libertaria de Kuchiuyas.
    """
}

# Configuración de estilos
NFT_STYLES = {
    'libertario_picaro': {
        'description': 'Estilo libertario con toques pícaros y humor',
        'colors': ['azul', 'rojo', 'dorado'],
        'elements': ['sombrero', 'bandera', 'moneda', 'cerdo']
    },
    'cyberpunk': {
        'description': 'Estilo cyberpunk futurista',
        'colors': ['neón', 'negro', 'púrpura'],
        'elements': ['circuitos', 'hologramas', 'tecnología']
    },
    'vintage': {
        'description': 'Estilo vintage retro',
        'colors': ['sepia', 'ocre', 'marrón'],
        'elements': ['papel', 'tinta', 'sellos']
    },
    'minimalista': {
        'description': 'Estilo minimalista y elegante',
        'colors': ['blanco', 'negro', 'gris'],
        'elements': ['líneas', 'formas', 'espacios']
    }
}

# Configuración de rareza
RARITY_LEVELS = {
    'común': {
        'probability': 0.6,
        'multiplier': 1.0,
        'description': 'NFT común, fácil de obtener'
    },
    'raro': {
        'probability': 0.25,
        'multiplier': 2.0,
        'description': 'NFT raro, moderadamente difícil de obtener'
    },
    'épico': {
        'probability': 0.1,
        'multiplier': 5.0,
        'description': 'NFT épico, difícil de obtener'
    },
    'legendario': {
        'probability': 0.04,
        'multiplier': 10.0,
        'description': 'NFT legendario, muy difícil de obtener'
    },
    'mítico': {
        'probability': 0.01,
        'multiplier': 25.0,
        'description': 'NFT mítico, extremadamente raro'
    }
}
