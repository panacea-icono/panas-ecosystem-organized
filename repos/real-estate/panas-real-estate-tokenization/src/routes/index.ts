import { Router } from 'express';
import propertyRoutes from './propertyRoutes';
import userRoutes from './userRoutes';
import { ApiResponse } from '../types';

const router = Router();

/**
 * Ruta de salud del servicio
 */
router.get('/health', (req, res) => {
  const response: ApiResponse = {
    success: true,
    data: {
      service: 'panas-real-estate-tokenization',
      version: '1.0.0',
      status: 'healthy',
      timestamp: new Date().toISOString(),
      uptime: process.uptime()
    }
  };
  res.json(response);
});

/**
 * Ruta de información del servicio
 */
router.get('/info', (req, res) => {
  const response: ApiResponse = {
    success: true,
    data: {
      name: 'PANAS Real Estate Tokenization API',
      description: 'Sistema de tokenización inmobiliaria multi-blockchain (TON y Algorand)',
      version: '1.0.0',
      author: 'PANAS Ecosystem',
      blockchains: ['algorand', 'ton'],
      features: [
        'Tokenización de propiedades inmobiliarias',
        'Soporte para ASA (Algorand) y JETTON (TON)',
        'Gestión de usuarios y wallets',
        'API REST completa',
        'Autenticación JWT',
        'Transacciones blockchain'
      ]
    }
  };
  res.json(response);
});

/**
 * Rutas de la API
 */
router.use('/properties', propertyRoutes);
router.use('/users', userRoutes);

/**
 * Ruta 404 para endpoints no encontrados
 */
router.use('*', (req, res) => {
  const response: ApiResponse = {
    success: false,
    error: 'Endpoint no encontrado',
    message: `La ruta ${req.originalUrl} no existe`
  };
  res.status(404).json(response);
});

export default router;
