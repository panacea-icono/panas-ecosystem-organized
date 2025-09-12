# ===========================================
# KUCHIUYAS NFT ECOSYSTEM - Solana Config
# ===========================================
# Configuración de Solana para el ecosistema Panacea Icono S.A.

import os
from typing import Dict, Any, Optional
from dataclasses import dataclass
from enum import Enum

class SolanaNetwork(Enum):
    """Redes de Solana disponibles"""
    MAINNET = "mainnet"
    DEVNET = "devnet"
    TESTNET = "testnet"
    LOCALNET = "localnet"

@dataclass
class SolanaConfig:
    """Configuración de Solana"""
    
    # Red
    network: SolanaNetwork = SolanaNetwork.DEVNET
    
    # URLs de la red
    rpc_url: str = "https://api.devnet.solana.com"
    ws_url: str = "wss://api.devnet.solana.com"
    
    # Configuración de conexión
    commitment: str = "confirmed"
    timeout: int = 30
    retry_count: int = 3
    
    # Cuentas
    creator_keypair: str = ""
    treasury_keypair: str = ""
    mint_authority: str = ""
    
    # Configuración de NFTs
    nft_symbol: str = "KUCHI"
    nft_name: str = "Kuchiuyas NFT"
    nft_uri: str = "https://api.kuchiuyas.com/metadata/"
    nft_seller_fee_basis_points: int = 500
    
    # Configuración de Metaplex
    metaplex_program_id: str = "metaqbxxUerdq28cj1RbAWkYQm3ybzjb6a8bt518x1s"
    token_metadata_program_id: str = "metaqbxxUerdq28cj1RbAWkYQm3ybzjb6a8bt518x1s"
    token_program_id: str = "TokenkegQfeZyiNwAJbNbGKPFXCWuBvf9Ss623VQ5DA"
    
    # Configuración de transacciones
    max_retries: int = 3
    skip_preflight: bool = False
    preflight_commitment: str = "confirmed"
    
    @classmethod
    def from_env(cls) -> 'SolanaConfig':
        """Crear configuración desde variables de entorno"""
        return cls(
            network=SolanaNetwork(os.getenv('SOLANA_NETWORK', 'devnet')),
            rpc_url=os.getenv('SOLANA_RPC_URL', 'https://api.devnet.solana.com'),
            ws_url=os.getenv('SOLANA_WS_URL', 'wss://api.devnet.solana.com'),
            commitment=os.getenv('SOLANA_COMMITMENT', 'confirmed'),
            creator_keypair=os.getenv('SOLANA_CREATOR_KEYPAIR', ''),
            treasury_keypair=os.getenv('SOLANA_TREASURY_KEYPAIR', ''),
            mint_authority=os.getenv('SOLANA_MINT_AUTHORITY', ''),
            nft_symbol=os.getenv('SOLANA_NFT_SYMBOL', 'KUCHI'),
            nft_name=os.getenv('SOLANA_NFT_NAME', 'Kuchiuyas NFT'),
            nft_uri=os.getenv('SOLANA_NFT_URI', 'https://api.kuchiuyas.com/metadata/'),
            nft_seller_fee_basis_points=int(os.getenv('SOLANA_NFT_SELLER_FEE_BASIS_POINTS', '500')),
        )

# Configuración por defecto
DEFAULT_CONFIG = SolanaConfig.from_env()

# URLs por red
NETWORK_URLS = {
    SolanaNetwork.MAINNET: {
        'rpc': 'https://api.mainnet-beta.solana.com',
        'ws': 'wss://api.mainnet-beta.solana.com',
        'explorer': 'https://explorer.solana.com'
    },
    SolanaNetwork.DEVNET: {
        'rpc': 'https://api.devnet.solana.com',
        'ws': 'wss://api.devnet.solana.com',
        'explorer': 'https://explorer.solana.com/?cluster=devnet'
    },
    SolanaNetwork.TESTNET: {
        'rpc': 'https://api.testnet.solana.com',
        'ws': 'wss://api.testnet.solana.com',
        'explorer': 'https://explorer.solana.com/?cluster=testnet'
    },
    SolanaNetwork.LOCALNET: {
        'rpc': 'http://localhost:8899',
        'ws': 'ws://localhost:8900',
        'explorer': 'http://localhost:3000'
    }
}

# Configuración de programas
PROGRAM_IDS = {
    'metaplex': 'metaqbxxUerdq28cj1RbAWkYQm3ybzjb6a8bt518x1s',
    'token_metadata': 'metaqbxxUerdq28cj1RbAWkYQm3ybzjb6a8bt518x1s',
    'token_program': 'TokenkegQfeZyiNwAJbNbGKPFXCWuBvf9Ss623VQ5DA',
    'system_program': '11111111111111111111111111111111',
    'rent': 'SysvarRent111111111111111111111111111111111',
    'clock': 'SysvarC1ock11111111111111111111111111111111'
}

# Configuración de NFTs
NFT_CONFIG = {
    'symbol': 'KUCHI',
    'name': 'Kuchiuyas NFT',
    'uri': 'https://api.kuchiuyas.com/metadata/',
    'seller_fee_basis_points': 500,
    'creators': [],  # Se establecerá dinámicamente
    'collection': None,  # Se establecerá dinámicamente
    'uses': None,  # Se establecerá dinámicamente
    'is_mutable': True,
    'update_authority': '',  # Se establecerá dinámicamente
    'mint_authority': '',  # Se establecerá dinámicamente
    'freeze_authority': None  # Se establecerá dinámicamente
}

# Configuración de transacciones
TRANSACTION_CONFIG = {
    'max_retries': 3,
    'skip_preflight': False,
    'preflight_commitment': 'confirmed',
    'timeout': 30,
    'recent_blockhash_timeout': 60
}

# Configuración de IPFS
IPFS_CONFIG = {
    'gateway': 'https://ipfs.io/ipfs/',
    'pinata_api_key': os.getenv('IPFS_PINATA_API_KEY', ''),
    'pinata_secret_key': os.getenv('IPFS_PINATA_SECRET_KEY', ''),
    'pinata_gateway': 'https://gateway.pinata.cloud/ipfs/'
}

# Configuración de Arweave
ARWEAVE_CONFIG = {
    'gateway': 'https://arweave.net/',
    'api_key': os.getenv('ARWEAVE_API_KEY', ''),
    'wallet_path': os.getenv('ARWEAVE_WALLET_PATH', '')
}
