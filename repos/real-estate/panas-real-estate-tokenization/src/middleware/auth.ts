import { Request, Response, NextFunction } from 'express';
import jwt from 'jsonwebtoken';
import { JWT_SECRET } from '../config/environment';
import UserModel from '../models/User';

// Extender el tipo Request para incluir user
declare global {
  namespace Express {
    interface Request {
      user?: {
        id: string;
        email: string;
        role: string;
      };
    }
  }
}

/**
 * Middleware de autenticación JWT
 */
export const authenticateToken = async (
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    const authHeader = req.headers.authorization;
    const token = authHeader && authHeader.split(' ')[1]; // Bearer TOKEN

    if (!token) {
      res.status(401).json({
        success: false,
        error: 'Token de acceso requerido'
      });
      return;
    }

    // Verificar token
    const decoded = jwt.verify(token, JWT_SECRET) as any;
    
    // Verificar que el usuario aún existe
    const user = await UserModel.findById(decoded.userId);
    if (!user) {
      res.status(401).json({
        success: false,
        error: 'Usuario no encontrado'
      });
      return;
    }

    // Agregar información del usuario a la request
    req.user = {
      id: user._id.toString(),
      email: user.email,
      role: user.role
    };

    next();
  } catch (error) {
    res.status(403).json({
      success: false,
      error: 'Token inválido'
    });
  }
};

/**
 * Middleware para verificar roles específicos
 */
export const requireRole = (...roles: string[]) => {
  return (req: Request, res: Response, next: NextFunction): void => {
    if (!req.user) {
      res.status(401).json({
        success: false,
        error: 'Autenticación requerida'
      });
      return;
    }

    if (!roles.includes(req.user.role)) {
      res.status(403).json({
        success: false,
        error: 'Permisos insuficientes'
      });
      return;
    }

    next();
  };
};

/**
 * Middleware para verificar que el usuario es propietario o admin
 */
export const requireOwnershipOrAdmin = (resourceOwnerField: string = 'owner') => {
  return async (req: Request, res: Response, next: NextFunction): Promise<void> => {
    try {
      if (!req.user) {
        res.status(401).json({
          success: false,
          error: 'Autenticación requerida'
        });
        return;
      }

      // Si es admin, permitir acceso
      if (req.user.role === 'admin') {
        next();
        return;
      }

      // Obtener el ID del recurso desde los parámetros
      const resourceId = req.params.id;
      if (!resourceId) {
        res.status(400).json({
          success: false,
          error: 'ID del recurso requerido'
        });
        return;
      }

      // Buscar el recurso y verificar propiedad
      const Property = require('../models/Property').default;
      const resource = await Property.findById(resourceId);
      
      if (!resource) {
        res.status(404).json({
          success: false,
          error: 'Recurso no encontrado'
        });
        return;
      }

      if (resource[resourceOwnerField].toString() !== req.user.id) {
        res.status(403).json({
          success: false,
          error: 'No autorizado para acceder a este recurso'
        });
        return;
      }

      next();
    } catch (error) {
      res.status(500).json({
        success: false,
        error: 'Error verificando permisos'
      });
    }
  };
};

/**
 * Middleware para verificar que el usuario está verificado
 */
export const requireVerification = async (
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    if (!req.user) {
      res.status(401).json({
        success: false,
        error: 'Autenticación requerida'
      });
      return;
    }

    const user = await UserModel.findById(req.user.id);
    if (!user) {
      res.status(404).json({
        success: false,
        error: 'Usuario no encontrado'
      });
      return;
    }

    if (!user.isVerified) {
      res.status(403).json({
        success: false,
        error: 'Usuario no verificado. Contacta al administrador.'
      });
      return;
    }

    next();
  } catch (error) {
    res.status(500).json({
      success: false,
      error: 'Error verificando estado del usuario'
    });
  }
};

/**
 * Middleware opcional de autenticación (no falla si no hay token)
 */
export const optionalAuth = async (
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    const authHeader = req.headers.authorization;
    const token = authHeader && authHeader.split(' ')[1];

    if (token) {
      const decoded = jwt.verify(token, JWT_SECRET) as any;
      const user = await UserModel.findById(decoded.userId);
      
      if (user) {
        req.user = {
          id: user._id.toString(),
          email: user.email,
          role: user.role
        };
      }
    }

    next();
  } catch (error) {
    // En caso de error, continuar sin autenticación
    next();
  }
};
