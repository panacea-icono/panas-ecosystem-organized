# ===========================================
# KUCHIUYAS NFT ECOSYSTEM - Ethereum Config
# ===========================================
# Configuración de Ethereum para el ecosistema Panacea Icono S.A.

import os
from typing import Dict, Any, Optional
from dataclasses import dataclass
from enum import Enum

class EthereumNetwork(Enum):
    """Redes de Ethereum disponibles"""
    MAINNET = "mainnet"
    GOERLI = "goerli"
    SEPOLIA = "sepolia"
    LOCALHOST = "localhost"

@dataclass
class EthereumConfig:
    """Configuración de Ethereum"""
    
    # Red
    network: EthereumNetwork = EthereumNetwork.GOERLI
    
    # URLs de la red
    rpc_url: str = "https://goerli.infura.io/v3/your_project_id"
    ws_url: str = "wss://goerli.infura.io/ws/v3/your_project_id"
    
    # Configuración de conexión
    chain_id: int = 5  # Goerli
    timeout: int = 30
    retry_count: int = 3
    
    # Cuentas
    private_key: str = ""
    public_key: str = ""
    address: str = ""
    
    # Contratos
    nft_contract_address: str = ""
    marketplace_contract_address: str = ""
    
    # Configuración de NFTs
    nft_name: str = "Kuchiuyas NFT"
    nft_symbol: str = "KUCHI"
    nft_base_uri: str = "https://api.kuchiuyas.com/metadata/"
    nft_max_supply: int = 10000
    
    # Configuración de gas
    gas_price: int = 20000000000  # 20 gwei
    gas_limit: int = 500000
    max_fee_per_gas: int = 20000000000
    max_priority_fee_per_gas: int = 2000000000
    
    @classmethod
    def from_env(cls) -> 'EthereumConfig':
        """Crear configuración desde variables de entorno"""
        return cls(
            network=EthereumNetwork(os.getenv('ETHEREUM_NETWORK', 'goerli')),
            rpc_url=os.getenv('ETHEREUM_RPC_URL', 'https://goerli.infura.io/v3/your_project_id'),
            ws_url=os.getenv('ETHEREUM_WS_URL', 'wss://goerli.infura.io/ws/v3/your_project_id'),
            chain_id=int(os.getenv('ETHEREUM_CHAIN_ID', '5')),
            private_key=os.getenv('ETHEREUM_PRIVATE_KEY', ''),
            public_key=os.getenv('ETHEREUM_PUBLIC_KEY', ''),
            address=os.getenv('ETHEREUM_ADDRESS', ''),
            nft_contract_address=os.getenv('ETHEREUM_NFT_CONTRACT_ADDRESS', ''),
            marketplace_contract_address=os.getenv('ETHEREUM_MARKETPLACE_CONTRACT_ADDRESS', ''),
            nft_name=os.getenv('ETHEREUM_NFT_NAME', 'Kuchiuyas NFT'),
            nft_symbol=os.getenv('ETHEREUM_NFT_SYMBOL', 'KUCHI'),
            nft_base_uri=os.getenv('ETHEREUM_NFT_BASE_URI', 'https://api.kuchiuyas.com/metadata/'),
            nft_max_supply=int(os.getenv('ETHEREUM_NFT_MAX_SUPPLY', '10000')),
        )

# Configuración por defecto
DEFAULT_CONFIG = EthereumConfig.from_env()

# URLs por red
NETWORK_URLS = {
    EthereumNetwork.MAINNET: {
        'rpc': 'https://mainnet.infura.io/v3/your_project_id',
        'ws': 'wss://mainnet.infura.io/ws/v3/your_project_id',
        'explorer': 'https://etherscan.io'
    },
    EthereumNetwork.GOERLI: {
        'rpc': 'https://goerli.infura.io/v3/your_project_id',
        'ws': 'wss://goerli.infura.io/ws/v3/your_project_id',
        'explorer': 'https://goerli.etherscan.io'
    },
    EthereumNetwork.SEPOLIA: {
        'rpc': 'https://sepolia.infura.io/v3/your_project_id',
        'ws': 'wss://sepolia.infura.io/ws/v3/your_project_id',
        'explorer': 'https://sepolia.etherscan.io'
    },
    EthereumNetwork.LOCALHOST: {
        'rpc': 'http://localhost:8545',
        'ws': 'ws://localhost:8546',
        'explorer': 'http://localhost:3000'
    }
}

# Chain IDs por red
CHAIN_IDS = {
    EthereumNetwork.MAINNET: 1,
    EthereumNetwork.GOERLI: 5,
    EthereumNetwork.SEPOLIA: 11155111,
    EthereumNetwork.LOCALHOST: 1337
}

# Configuración de contratos
CONTRACT_CONFIG = {
    'nft_name': 'Kuchiuyas NFT',
    'nft_symbol': 'KUCHI',
    'nft_base_uri': 'https://api.kuchiuyas.com/metadata/',
    'nft_max_supply': 10000,
    'nft_max_mint_per_transaction': 10,
    'nft_mint_price': 0.01,  # ETH
    'nft_reveal_uri': 'https://api.kuchiuyas.com/reveal/',
    'nft_contract_uri': 'https://api.kuchiuyas.com/contract-metadata.json'
}

# Configuración de gas
GAS_CONFIG = {
    'gas_price': 20000000000,  # 20 gwei
    'gas_limit': 500000,
    'max_fee_per_gas': 20000000000,
    'max_priority_fee_per_gas': 2000000000,
    'gas_multiplier': 1.2
}

# Configuración de IPFS
IPFS_CONFIG = {
    'gateway': 'https://ipfs.io/ipfs/',
    'pinata_api_key': os.getenv('IPFS_PINATA_API_KEY', ''),
    'pinata_secret_key': os.getenv('IPFS_PINATA_SECRET_KEY', ''),
    'pinata_gateway': 'https://gateway.pinata.cloud/ipfs/'
}

# Configuración de transacciones
TRANSACTION_CONFIG = {
    'timeout': 30,
    'retry_count': 3,
    'retry_delay': 1,
    'max_retry_delay': 60
}
