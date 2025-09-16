import mongoose, { Schema, Document, CallbackError } from 'mongoose';
import { PropertyInvestment } from '../types';

export interface PropertyInvestmentDocument extends PropertyInvestment, Document {}

const PropertyInvestmentSchema = new Schema({
  propertyId: { 
    type: Schema.Types.ObjectId, 
    ref: 'Property', 
    required: true 
  },
  investorId: { 
    type: Schema.Types.ObjectId, 
    ref: 'User', 
    required: true 
  },
  tokensOwned: { 
    type: Number, 
    required: true, 
    min: 0 
  },
  percentageOwned: { 
    type: Number, 
    required: true, 
    min: 0, 
    max: 100 
  },
  totalInvested: { 
    type: Number, 
    required: true, 
    min: 0 
  },
  firstInvestment: { 
    type: Date, 
    required: true 
  },
  lastInvestment: { 
    type: Date, 
    required: true 
  }
}, {
  timestamps: true,
  toJSON: { virtuals: true },
  toObject: { virtuals: true }
});

// Índices
PropertyInvestmentSchema.index({ propertyId: 1 });
PropertyInvestmentSchema.index({ investorId: 1 });
PropertyInvestmentSchema.index({ propertyId: 1, investorId: 1 }, { unique: true });
PropertyInvestmentSchema.index({ totalInvested: -1 });
PropertyInvestmentSchema.index({ percentageOwned: -1 });

// Virtual para calcular el valor actual de la inversión
PropertyInvestmentSchema.virtual('currentValue').get(function() {
  // Este valor se calcularía basado en el precio actual del token
  // Por ahora retornamos el total invertido
  return this.totalInvested;
});

// Virtual para calcular la ganancia/pérdida
PropertyInvestmentSchema.virtual('profitLoss').get(function() {
  // Se calcularía la diferencia entre el valor actual y el total invertido
  return 0; // Placeholder
});

// Método para actualizar la inversión cuando se compran más tokens
PropertyInvestmentSchema.methods.addInvestment = function(amount: number, tokens: number) {
  this.tokensOwned += tokens;
  this.totalInvested += amount;
  this.lastInvestment = new Date();
  
  // Recalcular el porcentaje (esto debería venir del total de tokens de la propiedad)
  // this.percentageOwned = (this.tokensOwned / totalPropertyTokens) * 100;
};

// Método estático para obtener inversiones de un usuario
PropertyInvestmentSchema.statics.getByInvestor = function(investorId: string) {
  return this.find({ investorId })
    .populate('propertyId', 'title address price tokenization')
    .sort({ lastInvestment: -1 });
};

// Método estático para obtener inversores de una propiedad
PropertyInvestmentSchema.statics.getByProperty = function(propertyId: string) {
  return this.find({ propertyId })
    .populate('investorId', 'profile email')
    .sort({ totalInvested: -1 });
};

// Método estático para obtener estadísticas de inversión
PropertyInvestmentSchema.statics.getInvestmentStats = function(propertyId?: string) {
  const matchStage = propertyId ? { propertyId: new mongoose.Types.ObjectId(propertyId) } : {};
  
  return this.aggregate([
    { $match: matchStage },
    {
      $group: {
        _id: null,
        totalInvestors: { $sum: 1 },
        totalInvested: { $sum: '$totalInvested' },
        totalTokensOwned: { $sum: '$tokensOwned' },
        averageInvestment: { $avg: '$totalInvested' },
        maxInvestment: { $max: '$totalInvested' },
        minInvestment: { $min: '$totalInvested' }
      }
    }
  ]);
};

// Middleware para validar que el porcentaje no exceda el 100%
PropertyInvestmentSchema.pre('save', function(this: PropertyInvestmentDocument, next: (err?: CallbackError) => void) {
  if (this.percentageOwned > 100) {
    return next(new Error('El porcentaje de propiedad no puede exceder el 100%'));
  }
  next();
});

export default mongoose.model<PropertyInvestmentDocument>('PropertyInvestment', PropertyInvestmentSchema);
