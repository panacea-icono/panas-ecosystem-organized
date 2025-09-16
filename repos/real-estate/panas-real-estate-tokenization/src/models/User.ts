import mongoose, { Schema, Document, CallbackError } from 'mongoose';
import bcrypt from 'bcryptjs';
import { User } from '../types';

export interface UserDocument extends User, Document {
  comparePassword(candidatePassword: string): Promise<boolean>;
}

const UserProfileSchema = new Schema({
  firstName: { type: String, required: true, trim: true },
  lastName: { type: String, required: true, trim: true },
  phone: { type: String, trim: true },
  dateOfBirth: { type: Date },
  nationality: { type: String, trim: true },
  kycStatus: { 
    type: String, 
    enum: ['pending', 'approved', 'rejected'],
    default: 'pending' 
  },
  kycDocuments: [{ type: String }]
}, { _id: false });

const UserWalletSchema = new Schema({
  algorand: {
    address: { type: String, required: true },
    mnemonic: { type: String } // será encriptado
  },
  ton: {
    address: { type: String, required: true },
    mnemonic: { type: String } // será encriptado
  }
}, { _id: false });

const UserSchema = new Schema({
  email: { 
    type: String, 
    required: true, 
    unique: true, 
    lowercase: true,
    trim: true 
  },
  password: { 
    type: String, 
    required: true, 
    minlength: 6 
  },
  profile: { type: UserProfileSchema, required: true },
  wallet: { type: UserWalletSchema, required: true },
  role: { 
    type: String, 
    enum: ['investor', 'property_owner', 'admin', 'validator'],
    default: 'investor' 
  },
  isVerified: { 
    type: Boolean, 
    default: false 
  }
}, {
  timestamps: true,
  toJSON: { 
    virtuals: true,
    transform: function(doc, ret) {
      delete ret.password;
      delete ret.wallet.algorand.mnemonic;
      delete ret.wallet.ton.mnemonic;
      return ret;
    }
  },
  toObject: { virtuals: true }
});

// Índices
UserSchema.index({ email: 1 });
UserSchema.index({ role: 1 });
UserSchema.index({ 'profile.kycStatus': 1 });
UserSchema.index({ isVerified: 1 });

// Virtual para nombre completo
UserSchema.virtual('fullName').get(function() {
  return `${this.profile.firstName} ${this.profile.lastName}`;
});

// Middleware para encriptar contraseña antes de guardar
UserSchema.pre('save', async function(this: UserDocument, next: (err?: CallbackError) => void) {
  if (!this.isModified('password')) return next();
  
  try {
    const salt = await bcrypt.genSalt(12);
    this.password = await bcrypt.hash(this.password, salt);
    next();
  } catch (error) {
    next(error as CallbackError);
  }
});

// Método para comparar contraseñas
UserSchema.methods.comparePassword = async function(candidatePassword: string): Promise<boolean> {
  return bcrypt.compare(candidatePassword, this.password);
};

// Método para verificar si el usuario puede crear propiedades
UserSchema.methods.canCreateProperty = function(): boolean {
  return this.role === 'property_owner' || this.role === 'admin';
};

// Método para verificar si el usuario puede invertir
UserSchema.methods.canInvest = function(): boolean {
  return this.role === 'investor' || this.role === 'admin';
};

// Método para verificar si el usuario es admin
UserSchema.methods.isAdmin = function(): boolean {
  return this.role === 'admin';
};

export default mongoose.model<UserDocument>('User', UserSchema);
