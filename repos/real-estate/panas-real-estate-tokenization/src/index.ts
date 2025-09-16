import express from 'express';
import cors from 'cors';
import helmet from 'helmet';
import morgan from 'morgan';
import rateLimit from 'express-rate-limit';
import { PORT, CORS_ORIGIN, RATE_LIMIT_WINDOW_MS, RATE_LIMIT_MAX_REQUESTS, validateEnvironment } from './config/environment';
import { connectDatabase } from './config/database';
import routes from './routes';

/**
 * Aplicación principal del sistema de tokenización inmobiliaria
 * Soporte para TON y Algorand blockchains
 */
class App {
  public app: express.Application;

  constructor() {
    this.app = express();
    this.initializeMiddlewares();
    this.initializeRoutes();
    this.initializeErrorHandling();
  }

  /**
   * Inicializar middlewares
   */
  private initializeMiddlewares(): void {
    // Validar variables de entorno
    validateEnvironment();

    // Seguridad
    this.app.use(helmet({
      contentSecurityPolicy: {
        directives: {
          defaultSrc: ["'self'"],
          styleSrc: ["'self'", "'unsafe-inline'"],
          scriptSrc: ["'self'"],
          imgSrc: ["'self'", "data:", "https:"],
        },
      },
    }));

    // CORS
    this.app.use(cors({
      origin: CORS_ORIGIN,
      credentials: true,
      methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
      allowedHeaders: ['Content-Type', 'Authorization']
    }));

    // Rate limiting
    const limiter = rateLimit({
      windowMs: RATE_LIMIT_WINDOW_MS,
      max: RATE_LIMIT_MAX_REQUESTS,
      message: {
        success: false,
        error: 'Demasiadas solicitudes, intenta de nuevo más tarde'
      },
      standardHeaders: true,
      legacyHeaders: false,
    });
    this.app.use(limiter);

    // Logging
    this.app.use(morgan('combined'));

    // Servir archivos estáticos
    this.app.use(express.static('public'));

    // Parseo de JSON
    this.app.use(express.json({ limit: '10mb' }));
    this.app.use(express.urlencoded({ extended: true, limit: '10mb' }));

    // Headers de seguridad adicionales
    this.app.use((req, res, next) => {
      res.setHeader('X-Content-Type-Options', 'nosniff');
      res.setHeader('X-Frame-Options', 'DENY');
      res.setHeader('X-XSS-Protection', '1; mode=block');
      next();
    });
  }

  /**
   * Inicializar rutas
   */
  private initializeRoutes(): void {
    // Ruta raíz
    this.app.get('/', (req, res) => {
      res.json({
        success: true,
        message: 'PANAS Real Estate Tokenization API',
        version: '1.0.0',
        documentation: '/api/info',
        health: '/api/health'
      });
    });

    // Rutas de la API
    this.app.use('/api', routes);
  }

  /**
   * Inicializar manejo de errores
   */
  private initializeErrorHandling(): void {
    // Manejo de errores 404
    this.app.use('*', (req, res) => {
      res.status(404).json({
        success: false,
        error: 'Endpoint no encontrado',
        message: `La ruta ${req.originalUrl} no existe`
      });
    });

    // Manejo global de errores
    this.app.use((error: any, req: express.Request, res: express.Response, next: express.NextFunction) => {
      console.error('Error:', error);

      // Error de validación de Mongoose
      if (error.name === 'ValidationError') {
        const errors = Object.values(error.errors).map((err: any) => err.message);
        return res.status(400).json({
          success: false,
          error: 'Error de validación',
          details: errors
        });
      }

      // Error de duplicado de Mongoose
      if (error.code === 11000) {
        const field = Object.keys(error.keyValue)[0];
        return res.status(400).json({
          success: false,
          error: `${field} ya existe`
        });
      }

      // Error de JWT
      if (error.name === 'JsonWebTokenError') {
        return res.status(401).json({
          success: false,
          error: 'Token inválido'
        });
      }

      if (error.name === 'TokenExpiredError') {
        return res.status(401).json({
          success: false,
          error: 'Token expirado'
        });
      }

      // Error genérico
      res.status(500).json({
        success: false,
        error: 'Error interno del servidor',
        message: process.env.NODE_ENV === 'development' ? error.message : 'Algo salió mal'
      });
    });
  }

  /**
   * Inicializar la aplicación
   */
  public async initialize(): Promise<void> {
    try {
      // Conectar a la base de datos
      await connectDatabase();

      // Iniciar servidor
      this.app.listen(PORT, () => {
        console.log(`🚀 Servidor iniciado en puerto ${PORT}`);
        console.log(`📊 Entorno: ${process.env.NODE_ENV}`);
        console.log(`🌐 CORS habilitado para: ${CORS_ORIGIN}`);
        console.log(`⏱️  Rate limiting: ${RATE_LIMIT_MAX_REQUESTS} requests por ${RATE_LIMIT_WINDOW_MS / 1000}s`);
        console.log(`🔗 API disponible en: http://localhost:${PORT}/api`);
        console.log(`❤️  Health check: http://localhost:${PORT}/api/health`);
      });
    } catch (error) {
      console.error('❌ Error inicializando la aplicación:', error);
      process.exit(1);
    }
  }
}

// Crear e inicializar la aplicación
const app = new App();
app.initialize();

// Manejo de señales de terminación
process.on('SIGTERM', () => {
  console.log('🛑 SIGTERM recibido, cerrando servidor...');
  process.exit(0);
});

process.on('SIGINT', () => {
  console.log('🛑 SIGINT recibido, cerrando servidor...');
  process.exit(0);
});

// Manejo de errores no capturados
process.on('uncaughtException', (error) => {
  console.error('❌ Excepción no capturada:', error);
  process.exit(1);
});

process.on('unhandledRejection', (reason, promise) => {
  console.error('❌ Promesa rechazada no manejada:', reason);
  process.exit(1);
});

export default app;
