/**
 * Tipos principales del sistema de tokenización inmobiliaria
 * Soporte para TON y Algorand blockchains
 */

export interface Property {
  _id?: string;
  title: string;
  description: string;
  address: PropertyAddress;
  propertyType: PropertyType;
  size: PropertySize;
  price: PropertyPrice;
  images: string[];
  documents: PropertyDocument[];
  status: PropertyStatus;
  tokenization: TokenizationInfo;
  owner: string; // User ID
  createdAt: Date;
  updatedAt: Date;
}

export interface PropertyAddress {
  street: string;
  city: string;
  state: string;
  country: string;
  zipCode: string;
  coordinates?: {
    lat: number;
    lng: number;
  };
}

export interface PropertySize {
  totalArea: number; // en metros cuadrados
  builtArea: number; // en metros cuadrados
  bedrooms: number;
  bathrooms: number;
  parkingSpaces: number;
  floors: number;
}

export interface PropertyPrice {
  totalValue: number; // valor total en USD
  tokenPrice: number; // precio por token
  totalTokens: number; // cantidad total de tokens
  currency: 'USD' | 'EUR' | 'ALGO' | 'TON';
}

export interface PropertyDocument {
  id: string;
  name: string;
  type: 'deed' | 'survey' | 'appraisal' | 'insurance' | 'other';
  url: string;
  uploadedAt: Date;
}

export type PropertyType = 
  | 'residential'
  | 'commercial'
  | 'industrial'
  | 'land'
  | 'mixed_use';

export type PropertyStatus = 
  | 'draft'
  | 'pending_approval'
  | 'approved'
  | 'tokenized'
  | 'sold'
  | 'cancelled';

export interface TokenizationInfo {
  blockchain: 'algorand' | 'ton';
  tokenId?: string; // ID del token en la blockchain
  contractAddress?: string; // dirección del contrato
  tokenStandard: 'ASA' | 'JETTON'; // ASA para Algorand, JETTON para TON
  totalSupply: number;
  decimals: number;
  tokenizedAt?: Date;
  transactionHash?: string;
}

export interface User {
  _id?: string;
  email: string;
  password: string;
  profile: UserProfile;
  wallet: UserWallet;
  role: UserRole;
  isVerified: boolean;
  createdAt: Date;
  updatedAt: Date;
}

export interface UserProfile {
  firstName: string;
  lastName: string;
  phone?: string;
  dateOfBirth?: Date;
  nationality?: string;
  kycStatus: 'pending' | 'approved' | 'rejected';
  kycDocuments: string[];
}

export interface UserWallet {
  algorand: {
    address: string;
    mnemonic?: string; // encriptado
  };
  ton: {
    address: string;
    mnemonic?: string; // encriptado
  };
}

export type UserRole = 'investor' | 'property_owner' | 'admin' | 'validator';

export interface TokenTransaction {
  _id?: string;
  propertyId: string;
  from: string;
  to: string;
  amount: number;
  blockchain: 'algorand' | 'ton';
  transactionHash: string;
  blockNumber?: number;
  status: 'pending' | 'confirmed' | 'failed';
  createdAt: Date;
}

export interface PropertyInvestment {
  _id?: string;
  propertyId: string;
  investorId: string;
  tokensOwned: number;
  percentageOwned: number;
  totalInvested: number;
  firstInvestment: Date;
  lastInvestment: Date;
}

export interface ApiResponse<T = any> {
  success: boolean;
  data?: T;
  message?: string;
  error?: string;
  pagination?: {
    page: number;
    limit: number;
    total: number;
    pages: number;
  };
}

export interface PaginationQuery {
  page?: number;
  limit?: number;
  sort?: string;
  order?: 'asc' | 'desc';
}

export interface PropertyFilters extends PaginationQuery {
  status?: PropertyStatus;
  propertyType?: PropertyType;
  minPrice?: number;
  maxPrice?: number;
  city?: string;
  blockchain?: 'algorand' | 'ton';
}

// Tipos para configuración de blockchain
export interface AlgorandConfig {
  network: 'mainnet' | 'testnet';
  algodToken: string;
  algodServer: string;
  algodPort: number;
  indexerServer: string;
  indexerPort: number;
  creatorMnemonic: string;
}

export interface TONConfig {
  network: 'mainnet' | 'testnet';
  apiKey: string;
  rpcEndpoint: string;
  walletMnemonic: string;
}

// Tipos para respuestas de blockchain
export interface BlockchainTransaction {
  hash: string;
  blockNumber?: number;
  from: string;
  to: string;
  amount: number;
  status: 'pending' | 'confirmed' | 'failed';
  gasUsed?: number;
  gasPrice?: number;
}

export interface TokenCreationResult {
  tokenId: string;
  contractAddress: string;
  transactionHash: string;
  totalSupply: number;
  decimals: number;
}
