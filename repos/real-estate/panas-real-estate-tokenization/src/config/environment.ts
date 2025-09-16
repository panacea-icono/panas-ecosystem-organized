import dotenv from 'dotenv';
import { AlgorandConfig, TONConfig } from '../types';

// Cargar variables de entorno
dotenv.config();

/**
 * Configuración de variables de entorno
 */
export const PORT = process.env.PORT || 5000;
export const NODE_ENV = process.env.NODE_ENV || 'development';
export const MONGODB_URI = process.env.MONGODB_URI || 'mongodb://localhost:27017/panas-real-estate';
export const MONGODB_TEST_URI = process.env.MONGODB_TEST_URI || 'mongodb://localhost:27017/panas-real-estate-test';

// JWT
export const JWT_SECRET = process.env.JWT_SECRET || 'default_jwt_secret_change_in_production';
export const JWT_EXPIRES_IN = process.env.JWT_EXPIRES_IN || '24h';

// Algorand
export const ALGORAND_CONFIG: AlgorandConfig = {
  network: (process.env.ALGORAND_NETWORK as 'mainnet' | 'testnet') || 'testnet',
  algodToken: process.env.ALGORAND_ALGOD_TOKEN || '',
  algodServer: process.env.ALGORAND_ALGOD_SERVER || 'https://testnet-api.algonode.cloud',
  algodPort: parseInt(process.env.ALGORAND_ALGOD_PORT || '443'),
  indexerServer: process.env.ALGORAND_INDEXER_SERVER || 'https://testnet-idx.algonode.cloud',
  indexerPort: parseInt(process.env.ALGORAND_INDEXER_PORT || '443'),
  creatorMnemonic: process.env.ALGORAND_CREATOR_MNEMONIC || ''
};

// TON
export const TON_CONFIG: TONConfig = {
  network: (process.env.TON_NETWORK as 'mainnet' | 'testnet') || 'testnet',
  apiKey: process.env.TON_API_KEY || '',
  rpcEndpoint: process.env.TON_RPC_ENDPOINT || 'https://testnet.toncenter.com/api/v2/jsonrpc',
  walletMnemonic: process.env.TON_WALLET_MNEMONIC || ''
};

// Archivos y Uploads
export const UPLOAD_DIR = process.env.UPLOAD_DIR || './uploads';
export const MAX_FILE_SIZE = parseInt(process.env.MAX_FILE_SIZE || '10485760'); // 10MB
export const ALLOWED_FILE_TYPES = (process.env.ALLOWED_FILE_TYPES || 'image/jpeg,image/png,image/webp,application/pdf').split(',');

// CORS
export const CORS_ORIGIN = process.env.CORS_ORIGIN || 'http://localhost:3000';

// Rate Limiting
export const RATE_LIMIT_WINDOW_MS = parseInt(process.env.RATE_LIMIT_WINDOW_MS || '900000'); // 15 minutos
export const RATE_LIMIT_MAX_REQUESTS = parseInt(process.env.RATE_LIMIT_MAX_REQUESTS || '100');

// Validar variables críticas
export const validateEnvironment = (): void => {
  const requiredVars = [
    'JWT_SECRET',
    'MONGODB_URI'
  ];

  const missingVars = requiredVars.filter(varName => !process.env[varName]);
  
  if (missingVars.length > 0) {
    console.error('❌ Variables de entorno faltantes:', missingVars);
    process.exit(1);
  }

  if (NODE_ENV === 'production') {
    const productionRequiredVars = [
      'ALGORAND_ALGOD_TOKEN',
      'ALGORAND_CREATOR_MNEMONIC',
      'TON_API_KEY',
      'TON_WALLET_MNEMONIC'
    ];

    const missingProductionVars = productionRequiredVars.filter(varName => !process.env[varName]);
    
    if (missingProductionVars.length > 0) {
      console.error('❌ Variables de entorno de producción faltantes:', missingProductionVars);
      process.exit(1);
    }
  }
};
