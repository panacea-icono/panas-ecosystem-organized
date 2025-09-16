import { Request, Response } from 'express';
import bcrypt from 'bcryptjs';
import jwt from 'jsonwebtoken';
import { User, ApiResponse } from '../types';
import UserModel from '../models/User';
import { JWT_SECRET, JWT_EXPIRES_IN } from '../config/environment';
import { TokenizationService } from '../services/TokenizationService';

/**
 * Controlador para gestión de usuarios
 */
export class UserController {
  private tokenizationService: TokenizationService;

  constructor() {
    this.tokenizationService = new TokenizationService();
  }

  /**
   * Registrar un nuevo usuario
   */
  register = async (req: Request, res: Response): Promise<void> => {
    try {
      const { email, password, profile, blockchain } = req.body;

      // Verificar si el usuario ya existe
      const existingUser = await UserModel.findOne({ email });
      if (existingUser) {
        const response: ApiResponse = {
          success: false,
          error: 'El usuario ya existe'
        };
        res.status(400).json(response);
        return;
      }

      // Generar direcciones de wallet para ambas blockchains
      const algorandWallet = this.tokenizationService.generateAddress('algorand');
      const tonWallet = this.tokenizationService.generateAddress('ton');

      // Crear nuevo usuario
      const userData = {
        email,
        password,
        profile,
        wallet: {
          algorand: {
            address: algorandWallet.address,
            mnemonic: algorandWallet.mnemonic
          },
          ton: {
            address: tonWallet.address,
            mnemonic: tonWallet.mnemonic
          }
        },
        role: 'investor'
      };

      const user = new UserModel(userData);
      await user.save();

      // Generar token JWT
      const token = jwt.sign(
        { userId: user._id, email: user.email, role: user.role },
        JWT_SECRET,
        { expiresIn: JWT_EXPIRES_IN }
      );

      const response: ApiResponse<{ user: User; token: string }> = {
        success: true,
        data: {
          user: user.toJSON(),
          token
        },
        message: 'Usuario registrado exitosamente'
      };

      res.status(201).json(response);
    } catch (error) {
      const response: ApiResponse = {
        success: false,
        error: `Error registrando usuario: ${error}`
      };
      res.status(400).json(response);
    }
  };

  /**
   * Iniciar sesión
   */
  login = async (req: Request, res: Response): Promise<void> => {
    try {
      const { email, password } = req.body;

      // Buscar usuario
      const user = await UserModel.findOne({ email });
      if (!user) {
        const response: ApiResponse = {
          success: false,
          error: 'Credenciales inválidas'
        };
        res.status(401).json(response);
        return;
      }

      // Verificar contraseña
      const isPasswordValid = await user.comparePassword(password);
      if (!isPasswordValid) {
        const response: ApiResponse = {
          success: false,
          error: 'Credenciales inválidas'
        };
        res.status(401).json(response);
        return;
      }

      // Generar token JWT
      const token = jwt.sign(
        { userId: user._id, email: user.email, role: user.role },
        JWT_SECRET,
        { expiresIn: JWT_EXPIRES_IN }
      );

      const response: ApiResponse<{ user: User; token: string }> = {
        success: true,
        data: {
          user: user.toJSON(),
          token
        },
        message: 'Inicio de sesión exitoso'
      };

      res.json(response);
    } catch (error) {
      const response: ApiResponse = {
        success: false,
        error: `Error iniciando sesión: ${error}`
      };
      res.status(500).json(response);
    }
  };

  /**
   * Obtener perfil del usuario autenticado
   */
  getProfile = async (req: Request, res: Response): Promise<void> => {
    try {
      const user = await UserModel.findById(req.user?.id);
      if (!user) {
        const response: ApiResponse = {
          success: false,
          error: 'Usuario no encontrado'
        };
        res.status(404).json(response);
        return;
      }

      const response: ApiResponse<User> = {
        success: true,
        data: user.toJSON()
      };

      res.json(response);
    } catch (error) {
      const response: ApiResponse = {
        success: false,
        error: `Error obteniendo perfil: ${error}`
      };
      res.status(500).json(response);
    }
  };

  /**
   * Actualizar perfil del usuario
   */
  updateProfile = async (req: Request, res: Response): Promise<void> => {
    try {
      const { profile } = req.body;
      const userId = req.user?.id;

      const user = await UserModel.findByIdAndUpdate(
        userId,
        { profile },
        { new: true, runValidators: true }
      );

      if (!user) {
        const response: ApiResponse = {
          success: false,
          error: 'Usuario no encontrado'
        };
        res.status(404).json(response);
        return;
      }

      const response: ApiResponse<User> = {
        success: true,
        data: user.toJSON(),
        message: 'Perfil actualizado exitosamente'
      };

      res.json(response);
    } catch (error) {
      const response: ApiResponse = {
        success: false,
        error: `Error actualizando perfil: ${error}`
      };
      res.status(400).json(response);
    }
  };

  /**
   * Cambiar contraseña
   */
  changePassword = async (req: Request, res: Response): Promise<void> => {
    try {
      const { currentPassword, newPassword } = req.body;
      const userId = req.user?.id;

      const user = await UserModel.findById(userId);
      if (!user) {
        const response: ApiResponse = {
          success: false,
          error: 'Usuario no encontrado'
        };
        res.status(404).json(response);
        return;
      }

      // Verificar contraseña actual
      const isCurrentPasswordValid = await user.comparePassword(currentPassword);
      if (!isCurrentPasswordValid) {
        const response: ApiResponse = {
          success: false,
          error: 'Contraseña actual incorrecta'
        };
        res.status(400).json(response);
        return;
      }

      // Actualizar contraseña
      user.password = newPassword;
      await user.save();

      const response: ApiResponse = {
        success: true,
        message: 'Contraseña actualizada exitosamente'
      };

      res.json(response);
    } catch (error) {
      const response: ApiResponse = {
        success: false,
        error: `Error cambiando contraseña: ${error}`
      };
      res.status(400).json(response);
    }
  };

  /**
   * Obtener wallets del usuario
   */
  getWallets = async (req: Request, res: Response): Promise<void> => {
    try {
      const user = await UserModel.findById(req.user?.id);
      if (!user) {
        const response: ApiResponse = {
          success: false,
          error: 'Usuario no encontrado'
        };
        res.status(404).json(response);
        return;
      }

      const response: ApiResponse = {
        success: true,
        data: {
          algorand: {
            address: user.wallet.algorand.address
          },
          ton: {
            address: user.wallet.ton.address
          }
        }
      };

      res.json(response);
    } catch (error) {
      const response: ApiResponse = {
        success: false,
        error: `Error obteniendo wallets: ${error}`
      };
      res.status(500).json(response);
    }
  };

  /**
   * Obtener estadísticas del usuario
   */
  getUserStats = async (req: Request, res: Response): Promise<void> => {
    try {
      const userId = req.user?.id;

      // Aquí podrías agregar lógica para obtener estadísticas del usuario
      // como propiedades creadas, inversiones realizadas, etc.

      const response: ApiResponse = {
        success: true,
        data: {
          propertiesCreated: 0,
          totalInvested: 0,
          activeInvestments: 0
        }
      };

      res.json(response);
    } catch (error) {
      const response: ApiResponse = {
        success: false,
        error: `Error obteniendo estadísticas: ${error}`
      };
      res.status(500).json(response);
    }
  };
}
