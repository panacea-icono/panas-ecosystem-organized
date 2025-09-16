import mongoose, { Schema, Document, CallbackError } from 'mongoose';
import { TokenTransaction } from '../types';

export interface TokenTransactionDocument extends TokenTransaction, Document {}

const TokenTransactionSchema = new Schema({
  propertyId: { 
    type: Schema.Types.ObjectId, 
    ref: 'Property', 
    required: true 
  },
  from: { 
    type: String, 
    required: true,
    trim: true 
  },
  to: { 
    type: String, 
    required: true,
    trim: true 
  },
  amount: { 
    type: Number, 
    required: true, 
    min: 0 
  },
  blockchain: { 
    type: String, 
    enum: ['algorand', 'ton'], 
    required: true 
  },
  transactionHash: { 
    type: String, 
    required: true,
    unique: true,
    trim: true 
  },
  blockNumber: { 
    type: Number, 
    min: 0 
  },
  status: { 
    type: String, 
    enum: ['pending', 'confirmed', 'failed'],
    default: 'pending' 
  }
}, {
  timestamps: true,
  toJSON: { virtuals: true },
  toObject: { virtuals: true }
});

// Índices para optimizar consultas
TokenTransactionSchema.index({ propertyId: 1 });
TokenTransactionSchema.index({ from: 1 });
TokenTransactionSchema.index({ to: 1 });
TokenTransactionSchema.index({ blockchain: 1 });
TokenTransactionSchema.index({ transactionHash: 1 });
TokenTransactionSchema.index({ status: 1 });
TokenTransactionSchema.index({ createdAt: -1 });

// Índice compuesto para consultas frecuentes
TokenTransactionSchema.index({ 
  propertyId: 1, 
  blockchain: 1, 
  status: 1 
});

// Virtual para calcular el valor en USD (si está disponible)
TokenTransactionSchema.virtual('valueInUSD').get(function() {
  // Este valor se calcularía basado en el precio del token al momento de la transacción
  // Por ahora retornamos null, pero se podría implementar un sistema de precios históricos
  return null;
});

// Método estático para obtener transacciones de una propiedad
TokenTransactionSchema.statics.getByProperty = function(propertyId: string) {
  return this.find({ propertyId }).sort({ createdAt: -1 });
};

// Método estático para obtener transacciones de un usuario
TokenTransactionSchema.statics.getByUser = function(userAddress: string) {
  return this.find({ 
    $or: [{ from: userAddress }, { to: userAddress }] 
  }).sort({ createdAt: -1 });
};

// Método estático para obtener estadísticas de transacciones
TokenTransactionSchema.statics.getStats = function(propertyId?: string) {
  const matchStage = propertyId ? { propertyId: new mongoose.Types.ObjectId(propertyId) } : {};
  
  return this.aggregate([
    { $match: matchStage },
    {
      $group: {
        _id: '$status',
        count: { $sum: 1 },
        totalAmount: { $sum: '$amount' }
      }
    }
  ]);
};

export default mongoose.model<TokenTransactionDocument>('TokenTransaction', TokenTransactionSchema);
