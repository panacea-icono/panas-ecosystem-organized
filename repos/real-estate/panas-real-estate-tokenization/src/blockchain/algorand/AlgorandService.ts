import algosdk from 'algosdk';
import { AlgorandConfig, TokenCreationResult, BlockchainTransaction } from '../../types';

/**
 * Servicio para interactuar con la blockchain de Algorand
 * Maneja la creación de ASA tokens para tokenización inmobiliaria
 */
export class AlgorandService {
  private algodClient: algosdk.Algodv2;
  private indexerClient: algosdk.Indexer;
  private creatorAccount: algosdk.Account;
  private config: AlgorandConfig;

  constructor(config: AlgorandConfig) {
    this.config = config;
    this.algodClient = new algosdk.Algodv2(
      config.algodToken,
      config.algodServer,
      config.algodPort
    );
    this.indexerClient = new algosdk.Indexer(
      config.algodToken,
      config.indexerServer,
      config.indexerPort
    );
    this.creatorAccount = algosdk.mnemonicToSecretKey(config.creatorMnemonic);
  }

  /**
   * Crea un nuevo ASA token para una propiedad inmobiliaria
   */
  async createPropertyToken(
    propertyId: string,
    propertyName: string,
    totalSupply: number,
    decimals: number = 6
  ): Promise<TokenCreationResult> {
    try {
      // Obtener parámetros de la red
      const params = await this.algodClient.getTransactionParams().do();

      // Crear transacción para crear el ASA
      const assetCreateTxn = algosdk.makeAssetCreateTxnWithSuggestedParamsFromObject({
        from: this.creatorAccount.addr,
        suggestedParams: params,
        total: totalSupply,
        decimals: decimals,
        defaultFrozen: false,
        manager: this.creatorAccount.addr,
        reserve: this.creatorAccount.addr,
        freeze: this.creatorAccount.addr,
        clawback: this.creatorAccount.addr,
        unitName: this.generateUnitName(propertyId),
        assetName: propertyName,
        assetURL: `https://panas-real-estate.com/property/${propertyId}`,
        assetMetadataHash: this.generateMetadataHash(propertyId)
      });

      // Firmar la transacción
      const signedTxn = assetCreateTxn.signTxn(this.creatorAccount.sk);
      
      // Enviar la transacción
      const { txId } = await this.algodClient.sendRawTransaction(signedTxn).do();
      
      // Esperar confirmación
      const confirmedTxn = await this.waitForConfirmation(txId);
      
      // Obtener el ID del asset creado
      const assetId = confirmedTxn['asset-index'];

      return {
        tokenId: assetId.toString(),
        contractAddress: this.creatorAccount.addr,
        transactionHash: txId,
        totalSupply,
        decimals
      };
    } catch (error) {
      throw new Error(`Error creando ASA token: ${error}`);
    }
  }

  /**
   * Transfiere tokens de una propiedad entre direcciones
   */
  async transferTokens(
    assetId: number,
    from: string,
    to: string,
    amount: number,
    senderPrivateKey: Uint8Array
  ): Promise<BlockchainTransaction> {
    try {
      const params = await this.algodClient.getTransactionParams().do();
      
      const transferTxn = algosdk.makeAssetTransferTxnWithSuggestedParamsFromObject({
        from: from,
        to: to,
        amount: amount,
        assetIndex: assetId,
        suggestedParams: params
      });

      const signedTxn = transferTxn.signTxn(senderPrivateKey);
      const { txId } = await this.algodClient.sendRawTransaction(signedTxn).do();
      
      const confirmedTxn = await this.waitForConfirmation(txId);
      
      return {
        hash: txId,
        blockNumber: confirmedTxn['confirmed-round'],
        from,
        to,
        amount,
        status: 'confirmed',
        gasUsed: confirmedTxn.fee,
        gasPrice: params.fee
      };
    } catch (error) {
      throw new Error(`Error transfiriendo tokens: ${error}`);
    }
  }

  /**
   * Obtiene el balance de tokens de una dirección
   */
  async getTokenBalance(address: string, assetId: number): Promise<number> {
    try {
      const accountInfo = await this.algodClient.accountInformation(address).do();
      const asset = accountInfo.assets.find((a: any) => a['asset-id'] === assetId);
      return asset ? asset.amount : 0;
    } catch (error) {
      throw new Error(`Error obteniendo balance: ${error}`);
    }
  }

  /**
   * Obtiene información de un asset
   */
  async getAssetInfo(assetId: number): Promise<any> {
    try {
      return await this.algodClient.getAssetByID(assetId).do();
    } catch (error) {
      throw new Error(`Error obteniendo información del asset: ${error}`);
    }
  }

  /**
   * Obtiene transacciones relacionadas con un asset
   */
  async getAssetTransactions(assetId: number, limit: number = 100): Promise<any[]> {
    try {
      const response = await this.indexerClient
        .lookupAssetTransactions(assetId)
        .limit(limit)
        .do();
      return response.transactions;
    } catch (error) {
      throw new Error(`Error obteniendo transacciones del asset: ${error}`);
    }
  }

  /**
   * Valida si una dirección es válida en Algorand
   */
  isValidAddress(address: string): boolean {
    try {
      return algosdk.isValidAddress(address);
    } catch {
      return false;
    }
  }

  /**
   * Genera una nueva dirección de Algorand
   */
  generateAddress(): { address: string; mnemonic: string } {
    const account = algosdk.generateAccount();
    return {
      address: account.addr,
      mnemonic: algosdk.secretKeyToMnemonic(account.sk)
    };
  }

  /**
   * Convierte mnemonic a clave privada
   */
  mnemonicToPrivateKey(mnemonic: string): Uint8Array {
    return algosdk.mnemonicToSecretKey(mnemonic).sk;
  }

  /**
   * Obtiene información de la cuenta
   */
  async getAccountInfo(address: string): Promise<any> {
    try {
      return await this.algodClient.accountInformation(address).do();
    } catch (error) {
      throw new Error(`Error obteniendo información de cuenta: ${error}`);
    }
  }

  /**
   * Espera la confirmación de una transacción
   */
  private async waitForConfirmation(txId: string, maxWaitRounds: number = 10): Promise<any> {
    let rounds = 0;
    while (rounds < maxWaitRounds) {
      try {
        const pendingInfo = await this.algodClient.pendingTransactionInformation(txId).do();
        if (pendingInfo['confirmed-round']) {
          return pendingInfo;
        }
        rounds++;
        await new Promise(resolve => setTimeout(resolve, 1000));
      } catch (error) {
        if (rounds >= maxWaitRounds) {
          throw new Error('Timeout esperando confirmación de transacción');
        }
        rounds++;
        await new Promise(resolve => setTimeout(resolve, 1000));
      }
    }
    throw new Error('Timeout esperando confirmación de transacción');
  }

  /**
   * Genera un nombre de unidad único para el token
   */
  private generateUnitName(propertyId: string): string {
    const prefix = 'PANAS';
    const suffix = propertyId.slice(-4).toUpperCase();
    return `${prefix}${suffix}`;
  }

  /**
   * Genera un hash de metadatos para el token
   */
  private generateMetadataHash(propertyId: string): Uint8Array {
    const metadata = JSON.stringify({
      propertyId,
      type: 'real_estate_token',
      platform: 'panas_real_estate',
      version: '1.0'
    });
    
    // Crear hash SHA-256 de los metadatos
    const encoder = new TextEncoder();
    const data = encoder.encode(metadata);
    return new Uint8Array(32); // Placeholder - implementar hash real
  }
}
