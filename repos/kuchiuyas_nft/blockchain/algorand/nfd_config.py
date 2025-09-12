# ===========================================
# KUCHIUYAS NFT ECOSYSTEM - NFD Domains Config
# ===========================================
# Configuración de NFD Domains para verificación y nombres de NFTs
# Panacea Icono S.A. - Ecosistema de 3 capas

import os
from typing import Dict, Any, List, Optional
from dataclasses import dataclass
from enum import Enum

class NFDCategory(Enum):
    """Categorías de contenido para NFDs"""
    PORNO = "porno"
    HISTORIA = "historia"
    FILOSOFIA = "filosofia"
    EDUCACION = "educacion"
    ARTE = "arte"
    REBELDIA = "rebeldia"
    ENTRETENIMIENTO = "entretenimiento"
    CONTROVERSIAL = "controversial"

class NFDVerificationLevel(Enum):
    """Niveles de verificación NFD"""
    UNVERIFIED = "unverified"
    BASIC = "basic"
    VERIFIED = "verified"
    PREMIUM = "premium"
    LEGENDARY = "legendary"

@dataclass
class NFDConfig:
    """Configuración de NFD Domains"""
    
    # NFD Registry
    nfd_registry_app_id: int = 0
    nfd_registry_address: str = ""
    
    # Categorías de contenido
    content_categories: List[NFDCategory] = None
    
    # Verificación
    verification_required: bool = True
    verification_levels: List[NFDVerificationLevel] = None
    
    # Nombres y características
    name_patterns: Dict[str, str] = None
    characteristic_traits: Dict[str, List[str]] = None
    
    # Escalabilidad
    max_subdomains: int = 1000
    content_editable: bool = True
    version_control: bool = True
    
    def __post_init__(self):
        if self.content_categories is None:
            self.content_categories = [
                NFDCategory.PORNO,
                NFDCategory.HISTORIA,
                NFDCategory.FILOSOFIA,
                NFDCategory.EDUCACION,
                NFDCategory.ARTE,
                NFDCategory.REBELDIA,
                NFDCategory.ENTRETENIMIENTO,
                NFDCategory.CONTROVERSIAL
            ]
        
        if self.verification_levels is None:
            self.verification_levels = [
                NFDVerificationLevel.UNVERIFIED,
                NFDVerificationLevel.BASIC,
                NFDVerificationLevel.VERIFIED,
                NFDVerificationLevel.PREMIUM,
                NFDVerificationLevel.LEGENDARY
            ]
        
        if self.name_patterns is None:
            self.name_patterns = {
                "porno": "kuchiuyas-porno-{id}",
                "historia": "kuchiuyas-historia-{id}",
                "filosofia": "kuchiuyas-filosofia-{id}",
                "educacion": "kuchiuyas-educacion-{id}",
                "arte": "kuchiuyas-arte-{id}",
                "rebeldia": "kuchiuyas-rebeldia-{id}",
                "entretenimiento": "kuchiuyas-entretenimiento-{id}",
                "controversial": "kuchiuyas-controversial-{id}"
            }
        
        if self.characteristic_traits is None:
            self.characteristic_traits = {
                "porno": ["explicito", "adulto", "18+", "sexual", "erotico"],
                "historia": ["historico", "documental", "real", "verificado", "archivo"],
                "filosofia": ["profundo", "reflexivo", "existencial", "libertario", "rebelde"],
                "educacion": ["educativo", "informativo", "didactico", "academico", "cientifico"],
                "arte": ["artistico", "creativo", "estetico", "expresivo", "unico"],
                "rebeldia": ["rebelde", "anti-sistema", "libertario", "revolucionario", "contracultural"],
                "entretenimiento": ["divertido", "entretenido", "comico", "satirico", "irreverente"],
                "controversial": ["polémico", "provocativo", "tabu", "no-pc", "irreverente"]
            }

# Configuración por defecto
DEFAULT_NFD_CONFIG = NFDConfig()

# Patrones de nombres por categoría
NFD_NAME_PATTERNS = {
    NFDCategory.PORNO: {
        "pattern": "kuchiuyas-porno-{id}",
        "description": "Contenido adulto y explícito",
        "age_restriction": 18,
        "verification_required": True
    },
    NFDCategory.HISTORIA: {
        "pattern": "kuchiuyas-historia-{id}",
        "description": "Contenido histórico y documental",
        "age_restriction": 0,
        "verification_required": True
    },
    NFDCategory.FILOSOFIA: {
        "pattern": "kuchiuyas-filosofia-{id}",
        "description": "Contenido filosófico y reflexivo",
        "age_restriction": 0,
        "verification_required": False
    },
    NFDCategory.EDUCACION: {
        "pattern": "kuchiuyas-educacion-{id}",
        "description": "Contenido educativo y didáctico",
        "age_restriction": 0,
        "verification_required": True
    },
    NFDCategory.ARTE: {
        "pattern": "kuchiuyas-arte-{id}",
        "description": "Contenido artístico y creativo",
        "age_restriction": 0,
        "verification_required": False
    },
    NFDCategory.REBELDIA: {
        "pattern": "kuchiuyas-rebeldia-{id}",
        "description": "Contenido rebelde y contracultural",
        "age_restriction": 16,
        "verification_required": False
    },
    NFDCategory.ENTRETENIMIENTO: {
        "pattern": "kuchiuyas-entretenimiento-{id}",
        "description": "Contenido de entretenimiento",
        "age_restriction": 0,
        "verification_required": False
    },
    NFDCategory.CONTROVERSIAL: {
        "pattern": "kuchiuyas-controversial-{id}",
        "description": "Contenido polémico y no políticamente correcto",
        "age_restriction": 18,
        "verification_required": True
    }
}

# Características por categoría
NFD_CHARACTERISTICS = {
    NFDCategory.PORNO: {
        "traits": ["explicito", "adulto", "18+", "sexual", "erotico", "kinky", "fetish"],
        "tags": ["nsfw", "adult", "explicit", "sexual", "erotic"],
        "content_warnings": ["sexual_content", "explicit_language", "adult_themes"]
    },
    NFDCategory.HISTORIA: {
        "traits": ["historico", "documental", "real", "verificado", "archivo", "autentico"],
        "tags": ["history", "documentary", "real", "verified", "archive"],
        "content_warnings": []
    },
    NFDCategory.FILOSOFIA: {
        "traits": ["profundo", "reflexivo", "existencial", "libertario", "rebelde", "pensador"],
        "tags": ["philosophy", "deep", "reflective", "existential", "libertarian"],
        "content_warnings": ["complex_themes", "philosophical_content"]
    },
    NFDCategory.EDUCACION: {
        "traits": ["educativo", "informativo", "didactico", "academico", "cientifico", "instructivo"],
        "tags": ["education", "informative", "educational", "academic", "scientific"],
        "content_warnings": []
    },
    NFDCategory.ARTE: {
        "traits": ["artistico", "creativo", "estetico", "expresivo", "unico", "original"],
        "tags": ["art", "creative", "aesthetic", "expressive", "unique"],
        "content_warnings": []
    },
    NFDCategory.REBELDIA: {
        "traits": ["rebelde", "anti-sistema", "libertario", "revolucionario", "contracultural", "anarquista"],
        "tags": ["rebellion", "anti-system", "libertarian", "revolutionary", "counterculture"],
        "content_warnings": ["rebellious_content", "anti-establishment"]
    },
    NFDCategory.ENTRETENIMIENTO: {
        "traits": ["divertido", "entretenido", "comico", "satirico", "irreverente", "humoristico"],
        "tags": ["entertainment", "funny", "comedy", "satirical", "irreverent"],
        "content_warnings": []
    },
    NFDCategory.CONTROVERSIAL: {
        "traits": ["polémico", "provocativo", "tabu", "no-pc", "irreverente", "controvertido"],
        "tags": ["controversial", "provocative", "taboo", "non-pc", "irreverent"],
        "content_warnings": ["controversial_content", "provocative_themes", "adult_language"]
    }
}

# Sistema de verificación
VERIFICATION_SYSTEM = {
    NFDVerificationLevel.UNVERIFIED: {
        "description": "Sin verificación",
        "trust_score": 0,
        "features": ["basic_naming", "basic_metadata"],
        "restrictions": ["no_premium_content", "no_verification_badge"]
    },
    NFDVerificationLevel.BASIC: {
        "description": "Verificación básica",
        "trust_score": 25,
        "features": ["verified_name", "basic_metadata", "content_hash"],
        "restrictions": ["no_premium_content"]
    },
    NFDVerificationLevel.VERIFIED: {
        "description": "Verificado",
        "trust_score": 50,
        "features": ["verified_name", "full_metadata", "content_hash", "verification_badge"],
        "restrictions": []
    },
    NFDVerificationLevel.PREMIUM: {
        "description": "Premium",
        "trust_score": 75,
        "features": ["verified_name", "full_metadata", "content_hash", "verification_badge", "premium_content"],
        "restrictions": []
    },
    NFDVerificationLevel.LEGENDARY: {
        "description": "Legendario",
        "trust_score": 100,
        "features": ["verified_name", "full_metadata", "content_hash", "verification_badge", "premium_content", "legendary_badge"],
        "restrictions": []
    }
}

# Configuración de escalabilidad
SCALABILITY_CONFIG = {
    "max_subdomains_per_nfd": 1000,
    "content_editable": True,
    "version_control": True,
    "content_versions": 10,
    "metadata_versions": 5,
    "backup_frequency": "daily",
    "content_compression": True,
    "lazy_loading": True
}
