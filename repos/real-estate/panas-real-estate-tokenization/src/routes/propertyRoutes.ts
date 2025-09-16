import { Router } from 'express';
import { PropertyController } from '../controllers/PropertyController';
import { authenticateToken, requireRole, requireOwnershipOrAdmin } from '../middleware/auth';

const router = Router();
const propertyController = new PropertyController();

/**
 * Rutas públicas (sin autenticación)
 */
router.get('/', propertyController.getProperties);
router.get('/:id', propertyController.getPropertyById);

/**
 * Rutas protegidas (requieren autenticación)
 */
router.use(authenticateToken);

// Crear propiedad (solo property_owner o admin)
router.post('/', requireRole('property_owner', 'admin'), propertyController.createProperty);

// Actualizar propiedad (solo propietario o admin)
router.put('/:id', requireOwnershipOrAdmin(), propertyController.updateProperty);

// Eliminar propiedad (solo propietario o admin)
router.delete('/:id', requireOwnershipOrAdmin(), propertyController.deleteProperty);

// Tokenizar propiedad (solo propietario o admin)
router.post('/:id/tokenize', requireOwnershipOrAdmin(), propertyController.tokenizeProperty);

// Obtener información de tokenización
router.get('/:id/tokenization', propertyController.getTokenizationInfo);

// Obtener historial de transacciones
router.get('/:id/transactions', propertyController.getTransactionHistory);

export default router;
