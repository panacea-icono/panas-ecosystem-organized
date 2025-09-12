# ===========================================
# KUCHIUYAS NFT ECOSYSTEM - Google OAuth
# ===========================================
# Integración de Google OAuth para autenticación
# Panacea Icono S.A. - Ecosistema de 3 capas

import os
import json
import requests
from typing import Dict, Any, Optional, List
from dataclasses import dataclass
from datetime import datetime, timedelta
import base64
import hashlib
import secrets

from .config import GoogleConfig, OAuthScope, DEFAULT_GOOGLE_CONFIG

@dataclass
class OAuthToken:
    """Token de OAuth de Google"""
    access_token: str
    refresh_token: str
    token_type: str = "Bearer"
    expires_in: int = 3600
    scope: str = ""
    created_at: datetime = None
    expires_at: datetime = None
    
    def __post_init__(self):
        if self.created_at is None:
            self.created_at = datetime.now()
        if self.expires_at is None:
            self.expires_at = self.created_at + timedelta(seconds=self.expires_in)
    
    def is_expired(self) -> bool:
        """Verificar si el token ha expirado"""
        return datetime.now() >= self.expires_at
    
    def needs_refresh(self) -> bool:
        """Verificar si el token necesita renovación"""
        return datetime.now() >= (self.expires_at - timedelta(minutes=5))

@dataclass
class GoogleUser:
    """Usuario de Google"""
    id: str
    email: str
    name: str
    given_name: str
    family_name: str
    picture: str
    locale: str
    verified_email: bool
    hd: str = ""  # Hosted domain
    
class GoogleOAuth:
    """Cliente de Google OAuth"""
    
    def __init__(self, config: GoogleConfig = None):
        self.config = config or DEFAULT_GOOGLE_CONFIG
        self.base_url = "https://accounts.google.com"
        self.api_url = "https://www.googleapis.com"
        self.session = requests.Session()
        self.session.headers.update({
            'User-Agent': 'Kuchiuyas-NFT-Ecosystem/1.0.0'
        })
    
    def get_authorization_url(self, state: str = None, redirect_uri: str = None) -> str:
        """Obtener URL de autorización"""
        if state is None:
            state = secrets.token_urlsafe(32)
        
        if redirect_uri is None:
            redirect_uri = self.config.redirect_uri
        
        # Construir scopes
        scopes = [scope.value for scope in self.config.scopes]
        scope_string = " ".join(scopes)
        
        params = {
            'client_id': self.config.client_id_1,
            'redirect_uri': redirect_uri,
            'scope': scope_string,
            'response_type': 'code',
            'access_type': 'offline',
            'prompt': 'consent',
            'state': state
        }
        
        query_string = "&".join([f"{k}={v}" for k, v in params.items()])
        return f"{self.base_url}/o/oauth2/v2/auth?{query_string}"
    
    def exchange_code_for_token(self, code: str, redirect_uri: str = None) -> OAuthToken:
        """Intercambiar código de autorización por token"""
        if redirect_uri is None:
            redirect_uri = self.config.redirect_uri
        
        data = {
            'client_id': self.config.client_id_1,
            'client_secret': self.config.client_secret_1,
            'code': code,
            'grant_type': 'authorization_code',
            'redirect_uri': redirect_uri
        }
        
        response = self.session.post(
            f"{self.base_url}/o/oauth2/token",
            data=data,
            headers={'Content-Type': 'application/x-www-form-urlencoded'}
        )
        
        if response.status_code != 200:
            raise Exception(f"Error exchanging code for token: {response.text}")
        
        token_data = response.json()
        
        return OAuthToken(
            access_token=token_data['access_token'],
            refresh_token=token_data.get('refresh_token', ''),
            token_type=token_data.get('token_type', 'Bearer'),
            expires_in=token_data.get('expires_in', 3600),
            scope=token_data.get('scope', '')
        )
    
    def refresh_token(self, refresh_token: str) -> OAuthToken:
        """Renovar token de acceso"""
        data = {
            'client_id': self.config.client_id_1,
            'client_secret': self.config.client_secret_1,
            'refresh_token': refresh_token,
            'grant_type': 'refresh_token'
        }
        
        response = self.session.post(
            f"{self.base_url}/o/oauth2/token",
            data=data,
            headers={'Content-Type': 'application/x-www-form-urlencoded'}
        )
        
        if response.status_code != 200:
            raise Exception(f"Error refreshing token: {response.text}")
        
        token_data = response.json()
        
        return OAuthToken(
            access_token=token_data['access_token'],
            refresh_token=refresh_token,  # Mantener el refresh token original
            token_type=token_data.get('token_type', 'Bearer'),
            expires_in=token_data.get('expires_in', 3600),
            scope=token_data.get('scope', '')
        )
    
    def get_user_info(self, access_token: str) -> GoogleUser:
        """Obtener información del usuario"""
        headers = {'Authorization': f'Bearer {access_token}'}
        
        response = self.session.get(
            f"{self.api_url}/oauth2/v2/userinfo",
            headers=headers
        )
        
        if response.status_code != 200:
            raise Exception(f"Error getting user info: {response.text}")
        
        user_data = response.json()
        
        return GoogleUser(
            id=user_data['id'],
            email=user_data['email'],
            name=user_data['name'],
            given_name=user_data['given_name'],
            family_name=user_data['family_name'],
            picture=user_data['picture'],
            locale=user_data.get('locale', 'en'),
            verified_email=user_data['verified_email'],
            hd=user_data.get('hd', '')
        )
    
    def revoke_token(self, token: str) -> bool:
        """Revocar token"""
        response = self.session.post(
            f"{self.base_url}/o/oauth2/revoke",
            params={'token': token}
        )
        
        return response.status_code == 200
    
    def validate_token(self, access_token: str) -> bool:
        """Validar token"""
        headers = {'Authorization': f'Bearer {access_token}'}
        
        response = self.session.get(
            f"{self.api_url}/oauth2/v1/tokeninfo",
            headers=headers
        )
        
        return response.status_code == 200

class GoogleAPIClient:
    """Cliente para APIs de Google"""
    
    def __init__(self, config: GoogleConfig = None):
        self.config = config or DEFAULT_GOOGLE_CONFIG
        self.session = requests.Session()
        self.session.headers.update({
            'User-Agent': 'Kuchiuyas-NFT-Ecosystem/1.0.0'
        })
    
    def set_access_token(self, access_token: str):
        """Establecer token de acceso"""
        self.session.headers.update({
            'Authorization': f'Bearer {access_token}'
        })
    
    def set_api_key(self, api_key: str):
        """Establecer API key"""
        self.session.params.update({'key': api_key})
    
    def translate_text(self, text: str, target_language: str, source_language: str = None) -> Dict[str, Any]:
        """Traducir texto"""
        data = {
            'q': text,
            'target': target_language
        }
        
        if source_language:
            data['source'] = source_language
        
        response = self.session.post(
            f"https://translation.googleapis.com/language/translate/v2",
            data=data
        )
        
        if response.status_code != 200:
            raise Exception(f"Error translating text: {response.text}")
        
        return response.json()
    
    def analyze_image(self, image_url: str) -> Dict[str, Any]:
        """Analizar imagen con Google Vision"""
        data = {
            'requests': [{
                'image': {'source': {'imageUri': image_url}},
                'features': [
                    {'type': 'LABEL_DETECTION', 'maxResults': 10},
                    {'type': 'TEXT_DETECTION', 'maxResults': 10},
                    {'type': 'FACE_DETECTION', 'maxResults': 10},
                    {'type': 'SAFE_SEARCH_DETECTION', 'maxResults': 1}
                ]
            }]
        }
        
        response = self.session.post(
            f"https://vision.googleapis.com/v1/images:annotate",
            json=data
        )
        
        if response.status_code != 200:
            raise Exception(f"Error analyzing image: {response.text}")
        
        return response.json()
    
    def search_youtube(self, query: str, max_results: int = 10) -> Dict[str, Any]:
        """Buscar videos en YouTube"""
        params = {
            'part': 'snippet',
            'q': query,
            'maxResults': max_results,
            'type': 'video'
        }
        
        response = self.session.get(
            f"https://www.googleapis.com/youtube/v3/search",
            params=params
        )
        
        if response.status_code != 200:
            raise Exception(f"Error searching YouTube: {response.text}")
        
        return response.json()
    
    def get_analytics_data(self, view_id: str, start_date: str, end_date: str) -> Dict[str, Any]:
        """Obtener datos de Google Analytics"""
        data = {
            'reportRequests': [{
                'viewId': view_id,
                'dateRanges': [{
                    'startDate': start_date,
                    'endDate': end_date
                }],
                'metrics': [
                    {'expression': 'ga:sessions'},
                    {'expression': 'ga:users'},
                    {'expression': 'ga:pageviews'}
                ],
                'dimensions': [
                    {'name': 'ga:date'}
                ]
            }]
        }
        
        response = self.session.post(
            f"https://analyticsreporting.googleapis.com/v4/reports:batchGet",
            json=data
        )
        
        if response.status_code != 200:
            raise Exception(f"Error getting analytics data: {response.text}")
        
        return response.json()

class TelegramWalletIntegration:
    """Integración con Telegram Wallet usando Google APIs"""
    
    def __init__(self, config: GoogleConfig = None):
        self.config = config or DEFAULT_GOOGLE_CONFIG
        self.user_id = self.config.telegram_wallet_user_id
        self.service_account = self.config.telegram_wallet_service_account
        self.project_id = self.config.telegram_wallet_project_id
    
    def get_wallet_info(self, telegram_token: str) -> Dict[str, Any]:
        """Obtener información de la wallet de Telegram"""
        headers = {
            'Authorization': f'Bearer {telegram_token}',
            'Content-Type': 'application/json'
        }
        
        data = {
            'user_id': self.user_id,
            'service_account': self.service_account,
            'project_id': self.project_id
        }
        
        response = requests.post(
            f"https://api.telegram.org/bot{telegram_token}/getWallet",
            headers=headers,
            json=data
        )
        
        if response.status_code != 200:
            raise Exception(f"Error getting wallet info: {response.text}")
        
        return response.json()
    
    def send_payment(self, telegram_token: str, user_id: str, amount: float, currency: str = "ALGO") -> Dict[str, Any]:
        """Enviar pago a través de Telegram Wallet"""
        headers = {
            'Authorization': f'Bearer {telegram_token}',
            'Content-Type': 'application/json'
        }
        
        data = {
            'chat_id': user_id,
            'title': f'Kuchiuyas NFT Payment - {amount} {currency}',
            'description': f'Payment for NFT purchase',
            'payload': f'nft_payment_{amount}_{currency}',
            'provider_token': self.service_account,
            'currency': currency,
            'prices': [{'label': 'NFT', 'amount': int(amount * 1000000)}]  # Convert to micro units
        }
        
        response = requests.post(
            f"https://api.telegram.org/bot{telegram_token}/sendInvoice",
            headers=headers,
            json=data
        )
        
        if response.status_code != 200:
            raise Exception(f"Error sending payment: {response.text}")
        
        return response.json()
    
    def get_wallet_balance(self, telegram_token: str) -> Dict[str, Any]:
        """Obtener balance de la wallet"""
        headers = {
            'Authorization': f'Bearer {telegram_token}',
            'Content-Type': 'application/json'
        }
        
        response = requests.get(
            f"https://api.telegram.org/bot{telegram_token}/getWalletBalance",
            headers=headers
        )
        
        if response.status_code != 200:
            raise Exception(f"Error getting wallet balance: {response.text}")
        
        return response.json()
