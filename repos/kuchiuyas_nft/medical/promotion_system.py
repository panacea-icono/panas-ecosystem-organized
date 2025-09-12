# ===========================================
# PANACEA ICONO S.A. - Medical Promotion System
# ===========================================
# Sistema de promoción de cirugía plástica y sorteos
# Automatización empresarial con bots

import os
import json
import random
from typing import Dict, Any, List, Optional
from dataclasses import dataclass
from datetime import datetime, timedelta
from enum import Enum

class TokenType(Enum):
    """Tipos de tokens para holders"""
    PANAS_TOKEN = "panas_token"
    PVASER_TOKEN = "pvaser_token"
    GS_TOKEN = "gs_token"
    KUCHICOIN = "kuchicoin"
    KUCHIUYAS_NFT = "kuchiuyas_nft"

class SurgeryType(Enum):
    """Tipos de cirugía plástica"""
    MAMOPLASTIA = "mamoplastia"
    LIPOSUCCION = "liposuccion"
    RINOPLASTIA = "rinoplastia"
    BLEFAROPLASTIA = "blefaroplastia"
    ABDOMINOPLASTIA = "abdominoplastia"
    LIFTING_FACIAL = "lifting_facial"
    GLUTEOPLASTIA = "gluteoplastia"
    OTOPLASTIA = "otoplastia"

class RaffleStatus(Enum):
    """Estados del sorteo"""
    ACTIVE = "active"
    PENDING = "pending"
    COMPLETED = "completed"
    CANCELLED = "cancelled"

@dataclass
class TokenHolder:
    """Holder de tokens"""
    user_id: str
    username: str
    email: str
    phone: str
    tokens: Dict[TokenType, float]
    nfts: List[str]
    registration_date: datetime
    last_activity: datetime
    is_verified: bool
    medical_history: List[str] = None
    preferences: Dict[str, Any] = None

@dataclass
class SurgeryPromotion:
    """Promoción de cirugía"""
    promotion_id: str
    title: str
    description: str
    surgery_type: SurgeryType
    original_price: float
    discounted_price: float
    discount_percentage: float
    valid_until: datetime
    requirements: List[str]
    benefits: List[str]
    target_audience: List[TokenType]
    is_active: bool

@dataclass
class BoliviaRaffle:
    """Sorteo para partido de Bolivia"""
    raffle_id: str
    title: str
    description: str
    prize: str  # "Pasaje + Boleto al partido de Bolivia"
    draw_date: datetime  # Marzo 2025
    requirements: List[str]
    eligible_tokens: List[TokenType]
    min_token_balance: float
    max_participants: int
    current_participants: int
    status: RaffleStatus
    winner: Optional[str] = None

class MedicalPromotionSystem:
    """Sistema de promoción médica y sorteos"""
    
    def __init__(self, config: Dict[str, Any]):
        self.config = config
        self.token_holders: Dict[str, TokenHolder] = {}
        self.surgery_promotions: Dict[str, SurgeryPromotion] = {}
        self.bolivia_raffles: Dict[str, BoliviaRaffle] = {}
        self.medical_bots = self._initialize_medical_bots()
    
    def _initialize_medical_bots(self) -> Dict[str, Any]:
        """Inicializar bots médicos"""
        return {
            "promotion_bot": {
                "name": "Panacea Promotion Bot",
                "description": "Bot de promociones de cirugía plástica",
                "commands": ["/promociones", "/cirugias", "/descuentos", "/precios"],
                "channels": ["telegram", "discord", "whatsapp"]
            },
            "raffle_bot": {
                "name": "Panacea Raffle Bot",
                "description": "Bot de sorteos y premios",
                "commands": ["/sorteo", "/bolivia", "/premios", "/participar"],
                "channels": ["telegram", "discord", "whatsapp"]
            },
            "appointment_bot": {
                "name": "Panacea Appointment Bot",
                "description": "Bot de citas médicas",
                "commands": ["/cita", "/agendar", "/disponibilidad", "/cancelar"],
                "channels": ["telegram", "discord", "whatsapp"]
            },
            "consultation_bot": {
                "name": "Panacea Consultation Bot",
                "description": "Bot de consultas médicas",
                "commands": ["/consulta", "/pregunta", "/informacion", "/ayuda"],
                "channels": ["telegram", "discord", "whatsapp"]
            },
            "payment_bot": {
                "name": "Panacea Payment Bot",
                "description": "Bot de pagos y facturación",
                "commands": ["/pagar", "/factura", "/crypto", "/tokens"],
                "channels": ["telegram", "discord", "whatsapp"]
            }
        }
    
    def register_token_holder(self, user_id: str, username: str, email: str, 
                            phone: str, tokens: Dict[TokenType, float], 
                            nfts: List[str]) -> TokenHolder:
        """Registrar holder de tokens"""
        holder = TokenHolder(
            user_id=user_id,
            username=username,
            email=email,
            phone=phone,
            tokens=tokens,
            nfts=nfts,
            registration_date=datetime.now(),
            last_activity=datetime.now(),
            is_verified=True
        )
        
        self.token_holders[user_id] = holder
        return holder
    
    def create_surgery_promotion(self, title: str, description: str, 
                               surgery_type: SurgeryType, original_price: float,
                               discount_percentage: float, valid_days: int,
                               target_audience: List[TokenType]) -> SurgeryPromotion:
        """Crear promoción de cirugía"""
        promotion_id = f"promo_{surgery_type.value}_{datetime.now().strftime('%Y%m%d')}"
        
        promotion = SurgeryPromotion(
            promotion_id=promotion_id,
            title=title,
            description=description,
            surgery_type=surgery_type,
            original_price=original_price,
            discounted_price=original_price * (1 - discount_percentage / 100),
            discount_percentage=discount_percentage,
            valid_until=datetime.now() + timedelta(days=valid_days),
            requirements=self._get_surgery_requirements(surgery_type),
            benefits=self._get_surgery_benefits(surgery_type),
            target_audience=target_audience,
            is_active=True
        )
        
        self.surgery_promotions[promotion_id] = promotion
        return promotion
    
    def create_bolivia_raffle(self, draw_date: datetime, min_token_balance: float,
                            max_participants: int = 1000) -> BoliviaRaffle:
        """Crear sorteo para partido de Bolivia"""
        raffle_id = f"bolivia_raffle_{draw_date.strftime('%Y%m')}"
        
        raffle = BoliviaRaffle(
            raffle_id=raffle_id,
            title="🎫 SORTEO BOLIVIA 2025 - PANACEA ICONO S.A.",
            description="Gana un pasaje + boleto al partido de Bolivia si clasifica",
            prize="Pasaje + Boleto al partido de Bolivia (Marzo 2025)",
            draw_date=draw_date,
            requirements=[
                "Ser holder de PanasToken, PvaserToken, GS, KuchiCoin o NFTs Kuchiuyas",
                f"Balance mínimo: {min_token_balance} tokens",
                "Registro antes del sorteo",
                "Verificación de identidad"
            ],
            eligible_tokens=[
                TokenType.PANAS_TOKEN,
                TokenType.PVASER_TOKEN,
                TokenType.GS_TOKEN,
                TokenType.KUCHICOIN,
                TokenType.KUCHIUYAS_NFT
            ],
            min_token_balance=min_token_balance,
            max_participants=max_participants,
            current_participants=0,
            status=RaffleStatus.ACTIVE
        )
        
        self.bolivia_raffles[raffle_id] = raffle
        return raffle
    
    def register_for_raffle(self, user_id: str, raffle_id: str) -> bool:
        """Registrar usuario en sorteo"""
        if raffle_id not in self.bolivia_raffles:
            return False
        
        raffle = self.bolivia_raffles[raffle_id]
        
        if user_id not in self.token_holders:
            return False
        
        holder = self.token_holders[user_id]
        
        # Verificar elegibilidad
        if not self._is_eligible_for_raffle(holder, raffle):
            return False
        
        # Verificar límite de participantes
        if raffle.current_participants >= raffle.max_participants:
            return False
        
        # Registrar en sorteo
        raffle.current_participants += 1
        return True
    
    def draw_raffle_winner(self, raffle_id: str) -> Optional[str]:
        """Realizar sorteo y seleccionar ganador"""
        if raffle_id not in self.bolivia_raffles:
            return None
        
        raffle = self.bolivia_raffles[raffle_id]
        
        if raffle.status != RaffleStatus.ACTIVE:
            return None
        
        # Obtener participantes elegibles
        eligible_holders = [
            user_id for user_id, holder in self.token_holders.items()
            if self._is_eligible_for_raffle(holder, raffle)
        ]
        
        if not eligible_holders:
            return None
        
        # Seleccionar ganador aleatorio
        winner = random.choice(eligible_holders)
        raffle.winner = winner
        raffle.status = RaffleStatus.COMPLETED
        
        return winner
    
    def get_holder_benefits(self, user_id: str) -> Dict[str, Any]:
        """Obtener beneficios del holder"""
        if user_id not in self.token_holders:
            return {}
        
        holder = self.token_holders[user_id]
        benefits = {
            "discounts": self._calculate_discounts(holder),
            "promotions": self._get_available_promotions(holder),
            "raffles": self._get_available_raffles(holder),
            "priority_appointments": self._has_priority_appointments(holder),
            "exclusive_content": self._get_exclusive_content(holder)
        }
        
        return benefits
    
    def _is_eligible_for_raffle(self, holder: TokenHolder, raffle: BoliviaRaffle) -> bool:
        """Verificar elegibilidad para sorteo"""
        # Verificar tokens mínimos
        total_balance = sum(
            holder.tokens.get(token_type, 0) 
            for token_type in raffle.eligible_tokens
        )
        
        return total_balance >= raffle.min_token_balance
    
    def _calculate_discounts(self, holder: TokenHolder) -> Dict[str, float]:
        """Calcular descuentos del holder"""
        discounts = {}
        
        # Descuentos por tipo de token
        for token_type, balance in holder.tokens.items():
            if balance > 0:
                if token_type == TokenType.PANAS_TOKEN:
                    discounts["panas_discount"] = min(balance * 0.01, 0.20)  # Max 20%
                elif token_type == TokenType.PVASER_TOKEN:
                    discounts["pvaser_discount"] = min(balance * 0.015, 0.25)  # Max 25%
                elif token_type == TokenType.GS_TOKEN:
                    discounts["gs_discount"] = min(balance * 0.02, 0.30)  # Max 30%
                elif token_type == TokenType.KUCHICOIN:
                    discounts["kuchicoin_discount"] = min(balance * 0.025, 0.35)  # Max 35%
        
        # Descuento por NFTs
        nft_discount = len(holder.nfts) * 0.05  # 5% por NFT
        discounts["nft_discount"] = min(nft_discount, 0.50)  # Max 50%
        
        return discounts
    
    def _get_available_promotions(self, holder: TokenHolder) -> List[Dict[str, Any]]:
        """Obtener promociones disponibles para el holder"""
        available = []
        
        for promotion in self.surgery_promotions.values():
            if not promotion.is_active:
                continue
            
            if datetime.now() > promotion.valid_until:
                continue
            
            # Verificar si el holder es elegible
            holder_tokens = set(holder.tokens.keys())
            target_tokens = set(promotion.target_audience)
            
            if holder_tokens.intersection(target_tokens):
                available.append({
                    "promotion_id": promotion.promotion_id,
                    "title": promotion.title,
                    "surgery_type": promotion.surgery_type.value,
                    "original_price": promotion.original_price,
                    "discounted_price": promotion.discounted_price,
                    "discount_percentage": promotion.discount_percentage,
                    "valid_until": promotion.valid_until.isoformat()
                })
        
        return available
    
    def _get_available_raffles(self, holder: TokenHolder) -> List[Dict[str, Any]]:
        """Obtener sorteos disponibles para el holder"""
        available = []
        
        for raffle in self.bolivia_raffles.values():
            if raffle.status != RaffleStatus.ACTIVE:
                continue
            
            if self._is_eligible_for_raffle(holder, raffle):
                available.append({
                    "raffle_id": raffle.raffle_id,
                    "title": raffle.title,
                    "prize": raffle.prize,
                    "draw_date": raffle.draw_date.isoformat(),
                    "participants": raffle.current_participants,
                    "max_participants": raffle.max_participants
                })
        
        return available
    
    def _has_priority_appointments(self, holder: TokenHolder) -> bool:
        """Verificar si tiene citas prioritarias"""
        total_balance = sum(holder.tokens.values())
        return total_balance > 1000 or len(holder.nfts) > 5
    
    def _get_exclusive_content(self, holder: TokenHolder) -> List[str]:
        """Obtener contenido exclusivo"""
        content = []
        
        if holder.tokens.get(TokenType.PANAS_TOKEN, 0) > 100:
            content.append("Acceso a videos exclusivos de cirugías")
        
        if holder.tokens.get(TokenType.PVASER_TOKEN, 0) > 50:
            content.append("Consultas gratuitas con especialistas")
        
        if holder.tokens.get(TokenType.GS_TOKEN, 0) > 200:
            content.append("Acceso a webinars médicos exclusivos")
        
        if holder.tokens.get(TokenType.KUCHICOIN, 0) > 500:
            content.append("Descuentos en productos médicos")
        
        if len(holder.nfts) > 0:
            content.append("Acceso a NFT exclusivos de Panacea")
        
        return content
    
    def _get_surgery_requirements(self, surgery_type: SurgeryType) -> List[str]:
        """Obtener requisitos para cirugía"""
        base_requirements = [
            "Consulta médica previa",
            "Exámenes de laboratorio",
            "Evaluación psicológica",
            "Consentimiento informado"
        ]
        
        specific_requirements = {
            SurgeryType.MAMOPLASTIA: ["Mamografía", "Ecografía mamaria"],
            SurgeryType.LIPOSUCCION: ["Perfil lipídico", "Evaluación cardiovascular"],
            SurgeryType.RINOPLASTIA: ["Rinoscopía", "Evaluación respiratoria"],
            SurgeryType.BLEFAROPLASTIA: ["Evaluación oftalmológica"],
            SurgeryType.ABDOMINOPLASTIA: ["Ecografía abdominal", "Evaluación muscular"],
            SurgeryType.LIFTING_FACIAL: ["Evaluación dermatológica"],
            SurgeryType.GLUTEOPLASTIA: ["Evaluación muscular", "Ecografía glútea"],
            SurgeryType.OTOPLASTIA: ["Evaluación auditiva"]
        }
        
        return base_requirements + specific_requirements.get(surgery_type, [])
    
    def _get_surgery_benefits(self, surgery_type: SurgeryType) -> List[str]:
        """Obtener beneficios de la cirugía"""
        benefits = {
            SurgeryType.MAMOPLASTIA: [
                "Mejora de la autoestima",
                "Proporción corporal equilibrada",
                "Reducción de dolores de espalda",
                "Mejora de la postura"
            ],
            SurgeryType.LIPOSUCCION: [
                "Eliminación de grasa localizada",
                "Mejora de la silueta",
                "Aumento de la confianza",
                "Resultados permanentes"
            ],
            SurgeryType.RINOPLASTIA: [
                "Mejora de la respiración",
                "Armonía facial",
                "Aumento de la autoestima",
                "Resultados naturales"
            ],
            SurgeryType.BLEFAROPLASTIA: [
                "Mirada más joven",
                "Eliminación de bolsas",
                "Mejora de la visión",
                "Resultados naturales"
            ],
            SurgeryType.ABDOMINOPLASTIA: [
                "Abdomen plano",
                "Eliminación de flacidez",
                "Mejora de la postura",
                "Aumento de la confianza"
            ],
            SurgeryType.LIFTING_FACIAL: [
                "Reducción de arrugas",
                "Piel más firme",
                "Aspecto más joven",
                "Resultados duraderos"
            ],
            SurgeryType.GLUTEOPLASTIA: [
                "Glúteos más firmes",
                "Mejora de la silueta",
                "Aumento de la confianza",
                "Resultados naturales"
            ],
            SurgeryType.OTOPLASTIA: [
                "Orejas más proporcionadas",
                "Mejora de la autoestima",
                "Resultados naturales",
                "Recuperación rápida"
            ]
        }
        
        return benefits.get(surgery_type, [])

