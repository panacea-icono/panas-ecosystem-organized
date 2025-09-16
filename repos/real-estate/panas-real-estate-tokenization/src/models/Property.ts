import mongoose, { Schema, Document, CallbackError } from 'mongoose';
import { Property } from '../types';

export interface PropertyDocument extends Property, Document {}

const PropertyAddressSchema = new Schema({
  street: { type: String, required: true },
  city: { type: String, required: true },
  state: { type: String, required: true },
  country: { type: String, required: true },
  zipCode: { type: String, required: true },
  coordinates: {
    lat: { type: Number },
    lng: { type: Number }
  }
}, { _id: false });

const PropertySizeSchema = new Schema({
  totalArea: { type: Number, required: true, min: 0 },
  builtArea: { type: Number, required: true, min: 0 },
  bedrooms: { type: Number, required: true, min: 0 },
  bathrooms: { type: Number, required: true, min: 0 },
  parkingSpaces: { type: Number, default: 0, min: 0 },
  floors: { type: Number, default: 1, min: 1 }
}, { _id: false });

const PropertyPriceSchema = new Schema({
  totalValue: { type: Number, required: true, min: 0 },
  tokenPrice: { type: Number, required: true, min: 0 },
  totalTokens: { type: Number, required: true, min: 1 },
  currency: { 
    type: String, 
    enum: ['USD', 'EUR', 'ALGO', 'TON'], 
    default: 'USD' 
  }
}, { _id: false });

const PropertyDocumentSchema = new Schema({
  id: { type: String, required: true },
  name: { type: String, required: true },
  type: { 
    type: String, 
    enum: ['deed', 'survey', 'appraisal', 'insurance', 'other'],
    required: true 
  },
  url: { type: String, required: true },
  uploadedAt: { type: Date, default: Date.now }
}, { _id: false });

const TokenizationInfoSchema = new Schema({
  blockchain: { 
    type: String, 
    enum: ['algorand', 'ton'], 
    required: true 
  },
  tokenId: { type: String },
  contractAddress: { type: String },
  tokenStandard: { 
    type: String, 
    enum: ['ASA', 'JETTON'] 
  },
  totalSupply: { type: Number, min: 1 },
  decimals: { type: Number, default: 6 },
  tokenizedAt: { type: Date },
  transactionHash: { type: String }
}, { _id: false });

const PropertySchema = new Schema({
  title: { 
    type: String, 
    required: true, 
    trim: true, 
    maxlength: 200 
  },
  description: { 
    type: String, 
    required: true, 
    maxlength: 2000 
  },
  address: { type: PropertyAddressSchema, required: true },
  propertyType: { 
    type: String, 
    enum: ['residential', 'commercial', 'industrial', 'land', 'mixed_use'],
    required: true 
  },
  size: { type: PropertySizeSchema, required: true },
  price: { type: PropertyPriceSchema, required: true },
  images: [{ type: String }],
  documents: [PropertyDocumentSchema],
  status: { 
    type: String, 
    enum: ['draft', 'pending_approval', 'approved', 'tokenized', 'sold', 'cancelled'],
    default: 'draft' 
  },
  tokenization: { type: TokenizationInfoSchema },
  owner: { 
    type: Schema.Types.ObjectId, 
    ref: 'User', 
    required: true 
  }
}, {
  timestamps: true,
  toJSON: { virtuals: true },
  toObject: { virtuals: true }
});

// Índices para optimizar consultas
PropertySchema.index({ owner: 1 });
PropertySchema.index({ status: 1 });
PropertySchema.index({ 'address.city': 1 });
PropertySchema.index({ 'price.totalValue': 1 });
PropertySchema.index({ 'tokenization.blockchain': 1 });
PropertySchema.index({ createdAt: -1 });

// Virtual para calcular el porcentaje de tokens disponibles
PropertySchema.virtual('availableTokens').get(function() {
  if (!this.tokenization?.totalSupply) return 0;
  return this.tokenization.totalSupply;
});

// Virtual para calcular el valor total de la propiedad en tokens
PropertySchema.virtual('totalValueInTokens').get(function() {
  if (!this.price?.totalValue || !this.price?.tokenPrice) return 0;
  return Math.floor(this.price.totalValue / this.price.tokenPrice);
});

// Middleware para validar que el precio del token sea consistente
PropertySchema.pre('save', function(this: PropertyDocument, next: (err?: CallbackError) => void) {
  if (this.price && this.price.totalValue && this.price.tokenPrice) {
    const expectedTokens = Math.floor(this.price.totalValue / this.price.tokenPrice);
    if (this.price.totalTokens !== expectedTokens) {
      this.price.totalTokens = expectedTokens;
    }
  }
  next();
});

export default mongoose.model<PropertyDocument>('Property', PropertySchema);
