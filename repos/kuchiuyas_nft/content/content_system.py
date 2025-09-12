# ===========================================
# KUCHIUYAS NFT ECOSYSTEM - Content System
# ===========================================
# Sistema de contenido escalable y editable
# Panacea Icono S.A. - Ecosistema de 3 capas

import os
from typing import Dict, Any, List, Optional, Union
from dataclasses import dataclass, field
from enum import Enum
from datetime import datetime
import json
import hashlib

class ContentType(Enum):
    """Tipos de contenido"""
    TEXT = "text"
    IMAGE = "image"
    AUDIO = "audio"
    VIDEO = "video"
    DOCUMENT = "document"
    INTERACTIVE = "interactive"
    AR = "ar"
    VR = "vr"

class ContentCategory(Enum):
    """Categorías de contenido"""
    PORNO = "porno"
    HISTORIA = "historia"
    FILOSOFIA = "filosofia"
    EDUCACION = "educacion"
    ARTE = "arte"
    REBELDIA = "rebeldia"
    ENTRETENIMIENTO = "entretenimiento"
    CONTROVERSIAL = "controversial"

class ContentStatus(Enum):
    """Estados del contenido"""
    DRAFT = "draft"
    REVIEW = "review"
    APPROVED = "approved"
    PUBLISHED = "published"
    ARCHIVED = "archived"
    DELETED = "deleted"

class ContentVersion(Enum):
    """Versiones del contenido"""
    MAJOR = "major"
    MINOR = "minor"
    PATCH = "patch"

@dataclass
class ContentMetadata:
    """Metadatos del contenido"""
    title: str
    description: str
    category: ContentCategory
    content_type: ContentType
    tags: List[str] = field(default_factory=list)
    author: str = ""
    created_at: datetime = field(default_factory=datetime.now)
    updated_at: datetime = field(default_factory=datetime.now)
    version: str = "1.0.0"
    status: ContentStatus = ContentStatus.DRAFT
    nsfw: bool = False
    age_restriction: int = 0
    content_warnings: List[str] = field(default_factory=list)
    language: str = "es"
    region: str = "global"
    license: str = "CC BY-NC-SA 4.0"
    source_url: str = ""
    attribution: str = ""
    custom_fields: Dict[str, Any] = field(default_factory=dict)

@dataclass
class ContentVersion:
    """Versión del contenido"""
    version_id: str
    content_id: str
    version_number: str
    version_type: ContentVersion
    content_data: Dict[str, Any]
    metadata: ContentMetadata
    created_at: datetime = field(default_factory=datetime.now)
    created_by: str = ""
    change_log: str = ""
    is_active: bool = True
    file_hash: str = ""

@dataclass
class ContentItem:
    """Item de contenido"""
    content_id: str
    nfd_domain: str
    blockchain_address: str
    metadata: ContentMetadata
    versions: List[ContentVersion] = field(default_factory=list)
    current_version: str = "1.0.0"
    is_editable: bool = True
    is_scalable: bool = True
    max_versions: int = 100
    storage_provider: str = "ipfs"
    storage_url: str = ""
    access_control: Dict[str, Any] = field(default_factory=dict)
    monetization: Dict[str, Any] = field(default_factory=dict)
    analytics: Dict[str, Any] = field(default_factory=dict)

class ContentSystem:
    """Sistema de contenido escalable y editable"""
    
    def __init__(self, config: Dict[str, Any]):
        self.config = config
        self.content_items: Dict[str, ContentItem] = {}
        self.version_history: Dict[str, List[ContentVersion]] = {}
        self.category_configs = self._load_category_configs()
        self.storage_providers = self._load_storage_providers()
    
    def _load_category_configs(self) -> Dict[ContentCategory, Dict[str, Any]]:
        """Cargar configuraciones por categoría"""
        return {
            ContentCategory.PORNO: {
                "description": "Contenido adulto y explícito",
                "age_restriction": 18,
                "content_warnings": ["sexual_content", "explicit_language", "adult_themes"],
                "allowed_types": [ContentType.TEXT, ContentType.IMAGE, ContentType.VIDEO, ContentType.INTERACTIVE],
                "moderation": "strict",
                "verification_required": True,
                "editable": True,
                "scalable": True,
                "max_versions": 50,
                "storage_encryption": True
            },
            ContentCategory.HISTORIA: {
                "description": "Contenido histórico y documental",
                "age_restriction": 0,
                "content_warnings": [],
                "allowed_types": [ContentType.TEXT, ContentType.IMAGE, ContentType.VIDEO, ContentType.DOCUMENT],
                "moderation": "moderate",
                "verification_required": True,
                "editable": True,
                "scalable": True,
                "max_versions": 100,
                "storage_encryption": False
            },
            ContentCategory.FILOSOFIA: {
                "description": "Contenido filosófico y reflexivo",
                "age_restriction": 0,
                "content_warnings": ["complex_themes", "philosophical_content"],
                "allowed_types": [ContentType.TEXT, ContentType.AUDIO, ContentType.VIDEO, ContentType.DOCUMENT],
                "moderation": "light",
                "verification_required": False,
                "editable": True,
                "scalable": True,
                "max_versions": 200,
                "storage_encryption": False
            },
            ContentCategory.EDUCACION: {
                "description": "Contenido educativo y didáctico",
                "age_restriction": 0,
                "content_warnings": [],
                "allowed_types": [ContentType.TEXT, ContentType.IMAGE, ContentType.AUDIO, ContentType.VIDEO, ContentType.INTERACTIVE],
                "moderation": "moderate",
                "verification_required": True,
                "editable": True,
                "scalable": True,
                "max_versions": 150,
                "storage_encryption": False
            },
            ContentCategory.ARTE: {
                "description": "Contenido artístico y creativo",
                "age_restriction": 0,
                "content_warnings": [],
                "allowed_types": [ContentType.TEXT, ContentType.IMAGE, ContentType.AUDIO, ContentType.VIDEO, ContentType.AR, ContentType.VR],
                "moderation": "light",
                "verification_required": False,
                "editable": True,
                "scalable": True,
                "max_versions": 100,
                "storage_encryption": False
            },
            ContentCategory.REBELDIA: {
                "description": "Contenido rebelde y contracultural",
                "age_restriction": 16,
                "content_warnings": ["rebellious_content", "anti-establishment"],
                "allowed_types": [ContentType.TEXT, ContentType.IMAGE, ContentType.AUDIO, ContentType.VIDEO],
                "moderation": "moderate",
                "verification_required": False,
                "editable": True,
                "scalable": True,
                "max_versions": 100,
                "storage_encryption": False
            },
            ContentCategory.ENTRETENIMIENTO: {
                "description": "Contenido de entretenimiento",
                "age_restriction": 0,
                "content_warnings": [],
                "allowed_types": [ContentType.TEXT, ContentType.IMAGE, ContentType.AUDIO, ContentType.VIDEO, ContentType.INTERACTIVE],
                "moderation": "light",
                "verification_required": False,
                "editable": True,
                "scalable": True,
                "max_versions": 100,
                "storage_encryption": False
            },
            ContentCategory.CONTROVERSIAL: {
                "description": "Contenido polémico y no políticamente correcto",
                "age_restriction": 18,
                "content_warnings": ["controversial_content", "provocative_themes", "adult_language"],
                "allowed_types": [ContentType.TEXT, ContentType.IMAGE, ContentType.AUDIO, ContentType.VIDEO],
                "moderation": "strict",
                "verification_required": True,
                "editable": True,
                "scalable": True,
                "max_versions": 50,
                "storage_encryption": True
            }
        }
    
    def _load_storage_providers(self) -> Dict[str, Dict[str, Any]]:
        """Cargar proveedores de almacenamiento"""
        return {
            "ipfs": {
                "name": "IPFS",
                "description": "InterPlanetary File System",
                "url": "https://ipfs.io/ipfs/",
                "api_key": os.getenv("IPFS_PINATA_API_KEY", ""),
                "secret_key": os.getenv("IPFS_PINATA_SECRET_KEY", ""),
                "encryption": True,
                "replication": 3,
                "cost_per_gb": 0.01
            },
            "arweave": {
                "name": "Arweave",
                "description": "Permanent storage",
                "url": "https://arweave.net/",
                "api_key": os.getenv("ARWEAVE_API_KEY", ""),
                "encryption": True,
                "replication": 1,
                "cost_per_gb": 0.02
            },
            "s3": {
                "name": "Amazon S3",
                "description": "Cloud storage",
                "url": "https://s3.amazonaws.com/",
                "api_key": os.getenv("AWS_ACCESS_KEY_ID", ""),
                "secret_key": os.getenv("AWS_SECRET_ACCESS_KEY", ""),
                "encryption": True,
                "replication": 3,
                "cost_per_gb": 0.023
            }
        }
    
    def create_content(self, content_id: str, nfd_domain: str, 
                      blockchain_address: str, metadata: ContentMetadata,
                      content_data: Dict[str, Any]) -> ContentItem:
        """Crear nuevo contenido"""
        
        # Validar categoría
        category_config = self.category_configs.get(metadata.category)
        if not category_config:
            raise ValueError(f"Categoría no válida: {metadata.category}")
        
        # Validar tipo de contenido
        if metadata.content_type not in category_config["allowed_types"]:
            raise ValueError(f"Tipo de contenido no permitido para la categoría: {metadata.content_type}")
        
        # Crear versión inicial
        version = ContentVersion(
            version_id=f"{content_id}_v1.0.0",
            content_id=content_id,
            version_number="1.0.0",
            version_type=ContentVersion.MAJOR,
            content_data=content_data,
            metadata=metadata,
            created_by=metadata.author,
            change_log="Versión inicial",
            file_hash=self._calculate_hash(content_data)
        )
        
        # Crear item de contenido
        content_item = ContentItem(
            content_id=content_id,
            nfd_domain=nfd_domain,
            blockchain_address=blockchain_address,
            metadata=metadata,
            versions=[version],
            current_version="1.0.0",
            is_editable=category_config["editable"],
            is_scalable=category_config["scalable"],
            max_versions=category_config["max_versions"],
            storage_provider="ipfs",
            access_control=self._create_access_control(metadata),
            monetization=self._create_monetization_config(metadata)
        )
        
        # Almacenar contenido
        self.content_items[content_id] = content_item
        self.version_history[content_id] = [version]
        
        return content_item
    
    def update_content(self, content_id: str, content_data: Dict[str, Any],
                      change_log: str, version_type: ContentVersion = ContentVersion.MINOR,
                      created_by: str = "") -> ContentVersion:
        """Actualizar contenido existente"""
        
        if content_id not in self.content_items:
            raise ValueError(f"Contenido no encontrado: {content_id}")
        
        content_item = self.content_items[content_id]
        
        if not content_item.is_editable:
            raise ValueError("El contenido no es editable")
        
        # Verificar límite de versiones
        if len(content_item.versions) >= content_item.max_versions:
            raise ValueError("Se ha alcanzado el límite máximo de versiones")
        
        # Calcular nueva versión
        current_version = content_item.current_version
        new_version = self._calculate_new_version(current_version, version_type)
        
        # Crear nueva versión
        new_version_obj = ContentVersion(
            version_id=f"{content_id}_v{new_version}",
            content_id=content_id,
            version_number=new_version,
            version_type=version_type,
            content_data=content_data,
            metadata=content_item.metadata,
            created_by=created_by,
            change_log=change_log,
            file_hash=self._calculate_hash(content_data)
        )
        
        # Actualizar contenido
        content_item.versions.append(new_version_obj)
        content_item.current_version = new_version
        content_item.metadata.updated_at = datetime.now()
        
        # Actualizar historial
        self.version_history[content_id].append(new_version_obj)
        
        return new_version_obj
    
    def get_content(self, content_id: str, version: str = None) -> Optional[ContentItem]:
        """Obtener contenido"""
        if content_id not in self.content_items:
            return None
        
        content_item = self.content_items[content_id]
        
        if version:
            # Buscar versión específica
            for v in content_item.versions:
                if v.version_number == version:
                    content_item.current_version = version
                    break
        
        return content_item
    
    def get_content_versions(self, content_id: str) -> List[ContentVersion]:
        """Obtener todas las versiones de un contenido"""
        return self.version_history.get(content_id, [])
    
    def delete_content(self, content_id: str, soft_delete: bool = True) -> bool:
        """Eliminar contenido"""
        if content_id not in self.content_items:
            return False
        
        if soft_delete:
            self.content_items[content_id].metadata.status = ContentStatus.DELETED
        else:
            del self.content_items[content_id]
            del self.version_history[content_id]
        
        return True
    
    def search_content(self, query: str, category: ContentCategory = None,
                      content_type: ContentType = None, nsfw: bool = None) -> List[ContentItem]:
        """Buscar contenido"""
        results = []
        
        for content_item in self.content_items.values():
            # Filtros
            if category and content_item.metadata.category != category:
                continue
            
            if content_type and content_item.metadata.content_type != content_type:
                continue
            
            if nsfw is not None and content_item.metadata.nsfw != nsfw:
                continue
            
            # Búsqueda en metadatos
            if (query.lower() in content_item.metadata.title.lower() or
                query.lower() in content_item.metadata.description.lower() or
                any(query.lower() in tag.lower() for tag in content_item.metadata.tags)):
                results.append(content_item)
        
        return results
    
    def _calculate_hash(self, content_data: Dict[str, Any]) -> str:
        """Calcular hash del contenido"""
        content_str = json.dumps(content_data, sort_keys=True)
        return hashlib.sha256(content_str.encode()).hexdigest()
    
    def _calculate_new_version(self, current_version: str, version_type: ContentVersion) -> str:
        """Calcular nueva versión"""
        major, minor, patch = map(int, current_version.split('.'))
        
        if version_type == ContentVersion.MAJOR:
            return f"{major + 1}.0.0"
        elif version_type == ContentVersion.MINOR:
            return f"{major}.{minor + 1}.0"
        elif version_type == ContentVersion.PATCH:
            return f"{major}.{minor}.{patch + 1}"
    
    def _create_access_control(self, metadata: ContentMetadata) -> Dict[str, Any]:
        """Crear configuración de control de acceso"""
        return {
            "public": True,
            "age_restriction": metadata.age_restriction,
            "nsfw": metadata.nsfw,
            "content_warnings": metadata.content_warnings,
            "allowed_users": [],
            "blocked_users": [],
            "access_tokens": [],
            "expiration_date": None
        }
    
    def _create_monetization_config(self, metadata: ContentMetadata) -> Dict[str, Any]:
        """Crear configuración de monetización"""
        return {
            "free": True,
            "price": 0.0,
            "currency": "ALGO",
            "royalties": 0.05,
            "payment_methods": ["crypto", "fiat"],
            "subscription_required": False,
            "premium_features": []
        }
