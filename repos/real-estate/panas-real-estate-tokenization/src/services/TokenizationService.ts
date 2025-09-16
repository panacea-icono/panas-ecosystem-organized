import { Property, TokenizationInfo, TokenCreationResult } from '../types';
import { AlgorandService } from '../blockchain/algorand/AlgorandService';
import { TONService } from '../blockchain/ton/TONService';
import { ALGORAND_CONFIG, TON_CONFIG } from '../config/environment';
import PropertyModel from '../models/Property';
import TokenTransactionModel from '../models/TokenTransaction';

/**
 * Servicio principal para la tokenización de propiedades inmobiliarias
 * Maneja tanto Algorand (ASA) como TON (JETTON) blockchains
 */
export class TokenizationService {
  private algorandService: AlgorandService;
  private tonService: TONService;

  constructor() {
    this.algorandService = new AlgorandService(ALGORAND_CONFIG);
    this.tonService = new TONService(TON_CONFIG);
  }

  /**
   * Tokeniza una propiedad en la blockchain seleccionada
   */
  async tokenizeProperty(
    propertyId: string,
    blockchain: 'algorand' | 'ton'
  ): Promise<TokenCreationResult> {
    try {
      // Obtener la propiedad de la base de datos
      const property = await PropertyModel.findById(propertyId);
      if (!property) {
        throw new Error('Propiedad no encontrada');
      }

      if (property.status !== 'approved') {
        throw new Error('La propiedad debe estar aprobada para ser tokenizada');
      }

      if (property.tokenization) {
        throw new Error('La propiedad ya está tokenizada');
      }

      // Calcular el total de tokens basado en el precio
      const totalTokens = Math.floor(property.price.totalValue / property.price.tokenPrice);
      const decimals = 6; // Estándar para ambos blockchains

      let tokenResult: TokenCreationResult;

      // Crear token en la blockchain seleccionada
      if (blockchain === 'algorand') {
        tokenResult = await this.algorandService.createPropertyToken(
          propertyId,
          property.title,
          totalTokens,
          decimals
        );
      } else {
        tokenResult = await this.tonService.createPropertyToken(
          propertyId,
          property.title,
          totalTokens,
          decimals
        );
      }

      // Actualizar la propiedad con la información de tokenización
      const tokenizationInfo: TokenizationInfo = {
        blockchain,
        tokenId: tokenResult.tokenId,
        contractAddress: tokenResult.contractAddress,
        tokenStandard: blockchain === 'algorand' ? 'ASA' : 'JETTON',
        totalSupply: tokenResult.totalSupply,
        decimals: tokenResult.decimals,
        tokenizedAt: new Date(),
        transactionHash: tokenResult.transactionHash
      };

      await PropertyModel.findByIdAndUpdate(propertyId, {
        tokenization: tokenizationInfo,
        status: 'tokenized'
      });

      // Registrar la transacción de creación
      await TokenTransactionModel.create({
        propertyId,
        from: '0x0000000000000000000000000000000000000000', // Dirección cero para creación
        to: tokenResult.contractAddress,
        amount: tokenResult.totalSupply,
        blockchain,
        transactionHash: tokenResult.transactionHash,
        status: 'confirmed'
      });

      return tokenResult;
    } catch (error) {
      throw new Error(`Error tokenizando propiedad: ${error}`);
    }
  }

  /**
   * Transfiere tokens de una propiedad entre direcciones
   */
  async transferTokens(
    propertyId: string,
    from: string,
    to: string,
    amount: number,
    senderPrivateKey: string
  ): Promise<string> {
    try {
      const property = await PropertyModel.findById(propertyId);
      if (!property || !property.tokenization) {
        throw new Error('Propiedad no tokenizada');
      }

      const { blockchain, tokenId } = property.tokenization;
      let transactionHash: string;

      if (blockchain === 'algorand') {
        const privateKey = this.algorandService.mnemonicToPrivateKey(senderPrivateKey);
        const result = await this.algorandService.transferTokens(
          parseInt(tokenId!),
          from,
          to,
          amount,
          privateKey
        );
        transactionHash = result.hash;
      } else {
        const result = await this.tonService.transferTokens(
          tokenId!,
          from,
          to,
          amount,
          property.tokenization.contractAddress!
        );
        transactionHash = result.hash;
      }

      // Registrar la transacción
      await TokenTransactionModel.create({
        propertyId,
        from,
        to,
        amount,
        blockchain,
        transactionHash,
        status: 'pending'
      });

      return transactionHash;
    } catch (error) {
      throw new Error(`Error transfiriendo tokens: ${error}`);
    }
  }

  /**
   * Obtiene el balance de tokens de una dirección para una propiedad
   */
  async getTokenBalance(propertyId: string, address: string): Promise<number> {
    try {
      const property = await PropertyModel.findById(propertyId);
      if (!property || !property.tokenization) {
        throw new Error('Propiedad no tokenizada');
      }

      const { blockchain, tokenId } = property.tokenization;

      if (blockchain === 'algorand') {
        return await this.algorandService.getTokenBalance(address, parseInt(tokenId!));
      } else {
        return await this.tonService.getTokenBalance(address, tokenId!);
      }
    } catch (error) {
      throw new Error(`Error obteniendo balance: ${error}`);
    }
  }

  /**
   * Obtiene información de tokenización de una propiedad
   */
  async getTokenizationInfo(propertyId: string): Promise<TokenizationInfo | null> {
    try {
      const property = await PropertyModel.findById(propertyId);
      return property?.tokenization || null;
    } catch (error) {
      throw new Error(`Error obteniendo información de tokenización: ${error}`);
    }
  }

  /**
   * Obtiene el historial de transacciones de una propiedad
   */
  async getTransactionHistory(propertyId: string, limit: number = 50): Promise<any[]> {
    try {
      return await TokenTransactionModel.find({ propertyId })
        .sort({ createdAt: -1 })
        .limit(limit);
    } catch (error) {
      throw new Error(`Error obteniendo historial de transacciones: ${error}`);
    }
  }

  /**
   * Valida si una dirección es válida para la blockchain especificada
   */
  validateAddress(address: string, blockchain: 'algorand' | 'ton'): boolean {
    if (blockchain === 'algorand') {
      return this.algorandService.isValidAddress(address);
    } else {
      return this.tonService.isValidAddress(address);
    }
  }

  /**
   * Genera una nueva dirección para la blockchain especificada
   */
  generateAddress(blockchain: 'algorand' | 'ton'): { address: string; mnemonic: string } {
    if (blockchain === 'algorand') {
      return this.algorandService.generateAddress();
    } else {
      return this.tonService.generateAddress();
    }
  }

  /**
   * Obtiene estadísticas de tokenización
   */
  async getTokenizationStats(): Promise<any> {
    try {
      const totalProperties = await PropertyModel.countDocuments();
      const tokenizedProperties = await PropertyModel.countDocuments({ 
        'tokenization.blockchain': { $exists: true } 
      });
      const algorandProperties = await PropertyModel.countDocuments({ 
        'tokenization.blockchain': 'algorand' 
      });
      const tonProperties = await PropertyModel.countDocuments({ 
        'tokenization.blockchain': 'ton' 
      });

      const totalTransactions = await TokenTransactionModel.countDocuments();
      const confirmedTransactions = await TokenTransactionModel.countDocuments({ 
        status: 'confirmed' 
      });

      return {
        totalProperties,
        tokenizedProperties,
        algorandProperties,
        tonProperties,
        totalTransactions,
        confirmedTransactions,
        tokenizationRate: totalProperties > 0 ? (tokenizedProperties / totalProperties) * 100 : 0
      };
    } catch (error) {
      throw new Error(`Error obteniendo estadísticas: ${error}`);
    }
  }
}
