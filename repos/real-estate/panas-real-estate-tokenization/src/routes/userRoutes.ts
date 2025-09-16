import { Router } from 'express';
import { UserController } from '../controllers/UserController';
import { authenticateToken, requireRole } from '../middleware/auth';

const router = Router();
const userController = new UserController();

/**
 * Rutas públicas
 */
router.post('/register', userController.register);
router.post('/login', userController.login);

/**
 * Rutas protegidas (requieren autenticación)
 */
router.use(authenticateToken);

// Obtener perfil del usuario autenticado
router.get('/profile', userController.getProfile);

// Actualizar perfil del usuario autenticado
router.put('/profile', userController.updateProfile);

// Cambiar contraseña
router.put('/password', userController.changePassword);

// Obtener wallets del usuario
router.get('/wallets', userController.getWallets);

// Obtener estadísticas del usuario
router.get('/stats', userController.getUserStats);

export default router;
