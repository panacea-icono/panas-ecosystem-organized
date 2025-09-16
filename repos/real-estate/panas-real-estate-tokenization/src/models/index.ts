/**
 * Exportación centralizada de todos los modelos
 */

export { default as Property } from './Property';
export { default as User } from './User';
export { default as TokenTransaction } from './TokenTransaction';
export { default as PropertyInvestment } from './PropertyInvestment';

// Re-exportar tipos para facilitar el uso
export type { PropertyDocument } from './Property';
export type { UserDocument } from './User';
export type { TokenTransactionDocument } from './TokenTransaction';
export type { PropertyInvestmentDocument } from './PropertyInvestment';
