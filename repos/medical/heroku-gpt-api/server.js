const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const compression = require('compression');
const morgan = require('morgan');
require('dotenv').config();

const OpenAI = require('openai');
const TelegramBot = require('node-telegram-bot-api');
const Redis = require('redis');
const { Pool } = require('pg');
const winston = require('winston');
const Joi = require('joi');
const { RateLimiterRedis, RateLimiterMemory } = require('rate-limiter-flexible');

// Initialize Express app
const app = express();
const PORT = process.env.PORT || 8080;

// Initialize logger
const logger = winston.createLogger({
  level: 'info',
  format: winston.format.combine(
    winston.format.timestamp(),
    winston.format.errors({ stack: true }),
    winston.format.json()
  ),
  transports: [
    new winston.transports.Console(),
    new winston.transports.File({ filename: 'error.log', level: 'error' }),
    new winston.transports.File({ filename: 'combined.log' })
  ]
});

// Initialize OpenAI
const openai = new OpenAI({
  apiKey: process.env.OPENAI_API_KEY
});
if (!process.env.OPENAI_API_KEY) {
  console.warn('OPENAI_API_KEY is not set. OpenAI calls will fail.');
}

// Initialize Telegram Bot (safe fallback if token missing)
let telegramBot;
if (process.env.TELEGRAM_BOT_TOKEN) {
  telegramBot = new TelegramBot(process.env.TELEGRAM_BOT_TOKEN, { polling: false });
} else {
  console.warn('TELEGRAM_BOT_TOKEN is not set. Disabling Telegram features.');
  telegramBot = {
    sendMessage: async () => { /* no-op */ },
  };
}

// Initialize Redis (optional). Fallback to in-memory rate limiter if not configured
let redisClient = null;
if (process.env.REDIS_URL) {
  redisClient = Redis.createClient({
    url: process.env.REDIS_URL
  });
  redisClient.on('error', (err) => {
    logger.error('Redis Client Error:', err);
  });
  // best-effort connect, do not await to avoid blocking startup
  redisClient.connect().catch((err) => logger.error('Redis connect failed:', err));
} else {
  console.warn('REDIS_URL is not set. Using in-memory rate limiter.');
}

// Initialize PostgreSQL
const pool = new Pool({
  connectionString: process.env.DATABASE_URL,
  ssl: process.env.NODE_ENV === 'production' ? { rejectUnauthorized: false } : false
});

// Initialize rate limiter
const rateLimiter = redisClient
  ? new RateLimiterRedis({
      storeClient: redisClient,
      keyPrefix: 'vaser_gpt',
      points: 10,
      duration: 60,
    })
  : new RateLimiterMemory({
      points: 10,
      duration: 60,
    });

// Middleware
app.use(helmet());
app.use(cors());
app.use(compression());
app.use(morgan('combined'));
app.use(express.json({ limit: '10mb' }));
app.use(express.urlencoded({ extended: true }));

// Rate limiting middleware
const rateLimiterMiddleware = async (req, res, next) => {
  try {
    const key = req.ip || req.connection.remoteAddress;
    await rateLimiter.consume(key);
    next();
  } catch (rejRes) {
    res.status(429).json({
      error: 'Too Many Requests',
      retryAfter: Math.round(rejRes.msBeforeNext / 1000) || 1
    });
  }
};

app.use('/api/', rateLimiterMiddleware);

// Medical specializations
const MEDICAL_SPECIALIZATIONS = {
  plastic_surgery: 'Cirugía Plástica y Reconstructiva',
  medical_education: 'Educación Médica y Académica',
  surgical_simulation: 'Simulación Quirúrgica',
  patient_consultation: 'Consultas Médicas',
  token_economics: 'Economía de Tokens Médicos'
};

// Validation schemas
const consultationSchema = Joi.object({
  question: Joi.string().min(10).max(1000).required(),
  specialization: Joi.string().valid(...Object.keys(MEDICAL_SPECIALIZATIONS)).default('general'),
  medical_history: Joi.string().max(2000).optional(),
  user_id: Joi.string().required(),
  chat_id: Joi.string().required()
});

const simulationSchema = Joi.object({
  simulation_type: Joi.string().valid('rhinoplasty', 'breast_augmentation', 'liposuction', 'facelift').required(),
  user_id: Joi.string().required(),
  chat_id: Joi.string().required()
});

// Routes

// Health check
app.get('/health', (req, res) => {
  res.json({
    status: 'healthy',
    timestamp: new Date().toISOString(),
    service: 'vaser-gpt-api',
    version: '1.0.0'
  });
});

// Get medical specializations
app.get('/api/specializations', (req, res) => {
  res.json({
    specializations: MEDICAL_SPECIALIZATIONS,
    clinic: 'Clínica Vaser - Calle Colo 526, Sucre, Bolivia',
    doctor: 'Dr. Tapia Vargas - Especialista en Cirugía Plástica'
  });
});

// Medical consultation endpoint
app.post('/api/consultation', async (req, res) => {
  try {
    const { error, value } = consultationSchema.validate(req.body);
    if (error) {
      return res.status(400).json({
        error: 'Validation Error',
        details: error.details[0].message
      });
    }

    const { question, specialization, medical_history, user_id, chat_id } = value;

    // Generate consultation response
    const response = await generateConsultationResponse(question, specialization, medical_history);

    // Save consultation to database
    const consultationId = await saveConsultation({
      user_id,
      chat_id,
      question,
      specialization,
      medical_history,
      response,
      status: 'completed'
    });

    // Send response to Telegram
    await sendTelegramResponse(chat_id, response);

    res.json({
      success: true,
      consultation_id: consultationId,
      response: response,
      specialization: MEDICAL_SPECIALIZATIONS[specialization],
      clinic: 'Clínica Vaser - Calle Colo 526, Sucre, Bolivia'
    });

  } catch (error) {
    logger.error('Consultation error:', error);
    res.status(500).json({
      error: 'Internal Server Error',
      message: 'Unable to process consultation'
    });
  }
});

// Surgical simulation endpoint
app.post('/api/simulation', async (req, res) => {
  try {
    const { error, value } = simulationSchema.validate(req.body);
    if (error) {
      return res.status(400).json({
        error: 'Validation Error',
        details: error.details[0].message
      });
    }

    const { simulation_type, user_id, chat_id } = value;

    // Get simulation data
    const simulationData = await getSimulationData(simulation_type);

    // Send simulation to Telegram
    await sendSimulationToTelegram(chat_id, simulationData);

    res.json({
      success: true,
      simulation_type,
      simulation_data: simulationData,
      clinic: 'Clínica Vaser - Calle Colo 526, Sucre, Bolivia'
    });

  } catch (error) {
    logger.error('Simulation error:', error);
    res.status(500).json({
      error: 'Internal Server Error',
      message: 'Unable to process simulation'
    });
  }
});

// Telegram webhook endpoint
app.post('/webhook/telegram', async (req, res) => {
  try {
    const { message } = req.body;

    if (!message) {
      return res.status(400).json({ error: 'No message provided' });
    }

    const chatId = message.chat.id;
    const text = message.text || '';
    const userId = message.from.id;

    // Handle different commands
    if (text.startsWith('/consulta') || text.startsWith('/consultation')) {
      await handleConsultationCommand(chatId, text, userId);
    } else if (text.startsWith('/simulacion') || text.startsWith('/simulation')) {
      await handleSimulationCommand(chatId, text, userId);
    } else if (text.startsWith('/start')) {
      await handleStartCommand(chatId, userId);
    } else if (text.startsWith('/help')) {
      await handleHelpCommand(chatId);
    }

    res.json({ success: true });

  } catch (error) {
    logger.error('Telegram webhook error:', error);
    res.status(500).json({ error: 'Internal Server Error' });
  }
});

// GitHub webhook endpoint
app.post('/webhook/github', async (req, res) => {
  try {
    const { ref, repository } = req.body;

    if (ref === 'refs/heads/main' && repository.name === 'vaser-gpt-api') {
      logger.info('GitHub webhook received - triggering deployment');
      // Trigger Heroku deployment
      await triggerHerokuDeployment();
    }

    res.json({ success: true });

  } catch (error) {
    logger.error('GitHub webhook error:', error);
    res.status(500).json({ error: 'Internal Server Error' });
  }
});

// Helper functions

async function generateConsultationResponse(question, specialization, medicalHistory) {
  const prompt = buildMedicalPrompt(question, specialization, medicalHistory);

  try {
    const completion = await openai.chat.completions.create({
      model: 'gpt-4',
      messages: [
        {
          role: 'system',
          content: 'Eres un asistente médico especializado en cirugía plástica y educación médica. Eres parte del equipo de Clínica Vaser en Sucre, Bolivia, dirigida por el Dr. Tapia Vargas.'
        },
        {
          role: 'user',
          content: prompt
        }
      ],
      max_tokens: 2000,
      temperature: 0.7
    });

    return completion.choices[0].message.content;

  } catch (error) {
    logger.error('OpenAI API error:', error);
    return 'Lo siento, no puedo procesar tu consulta en este momento. Por favor, contacta directamente con la Clínica Vaser.';
  }
}

function buildMedicalPrompt(question, specialization, medicalHistory) {
  let prompt = `Eres un asistente médico especializado en ${MEDICAL_SPECIALIZATIONS[specialization]}. `;
  prompt += `Eres parte del equipo de Clínica Vaser en Sucre, Bolivia, dirigida por el Dr. Tapia Vargas. `;
  prompt += `Tu especialidad es la cirugía plástica y la educación médica.\n\n`;

  prompt += `Pregunta del paciente: ${question}\n\n`;

  if (medicalHistory) {
    prompt += `Historia médica: ${medicalHistory}\n\n`;
  }

  prompt += `Proporciona una respuesta médica profesional, educativa y útil. `;
  prompt += `Incluye información sobre VASER Token si es relevante para el tratamiento. `;
  prompt += `Recuerda que esta es solo para fines educativos y no sustituye la consulta médica profesional.\n\n`;

  prompt += `Responde en español y mantén un tono profesional pero accesible.`;

  return prompt;
}

async function getSimulationData(simulationType) {
  const simulations = {
    rhinoplasty: {
      name: 'Simulación de Rinoplastia',
      steps: [
        'Evaluación pre-operatoria del paciente',
        'Planificación quirúrgica 3D',
        'Anestesia local o general',
        'Incisión nasal interna o externa',
        'Remodelado del cartílago nasal',
        'Cierre de incisiones',
        'Aplicación de férula nasal',
        'Seguimiento post-operatorio'
      ],
      risks: [
        'Sangrado nasal',
        'Infección',
        'Asimetría',
        'Dificultad respiratoria',
        'Cicatrización anormal'
      ],
      results: [
        'Mejora en la apariencia nasal',
        'Mejor función respiratoria',
        'Simetría facial mejorada',
        'Confianza del paciente aumentada'
      ]
    },
    breast_augmentation: {
      name: 'Simulación de Aumento de Senos',
      steps: [
        'Consulta inicial y evaluación',
        'Selección de implantes',
        'Anestesia general',
        'Incisión en pliegue inframamario',
        'Creación de bolsillo para implante',
        'Colocación del implante',
        'Cierre de incisiones',
        'Sutura y vendaje'
      ],
      risks: [
        'Cápsula contractural',
        'Infección',
        'Asimetría',
        'Pérdida de sensibilidad',
        'Ruptura de implante'
      ],
      results: [
        'Aumento del volumen mamario',
        'Mejor proporción corporal',
        'Confianza del paciente',
        'Resultado natural'
      ]
    },
    liposuction: {
      name: 'Simulación de Liposucción',
      steps: [
        'Evaluación de áreas a tratar',
        'Marcado pre-operatorio',
        'Anestesia tumescente',
        'Incisión de entrada',
        'Aspiración de grasa con cánula',
        'Contorneado del área',
        'Cierre de incisiones',
        'Aplicación de faja compresiva'
      ],
      risks: [
        'Irregularidades en la superficie',
        'Sangrado',
        'Infección',
        'Pigmentación',
        'Adherencias'
      ],
      results: [
        'Reducción de grasa localizada',
        'Mejor contorno corporal',
        'Piel más firme',
        'Confianza del paciente'
      ]
    },
    facelift: {
      name: 'Simulación de Lifting Facial',
      steps: [
        'Evaluación facial completa',
        'Planificación de incisiones',
        'Anestesia general',
        'Incisión en línea del cabello',
        'Elevación de la piel',
        'Reposicionamiento de músculos',
        'Eliminación de exceso de piel',
        'Cierre de incisiones'
      ],
      risks: [
        'Hematoma',
        'Infección',
        'Pérdida de sensibilidad',
        'Asimetría',
        'Cicatrices visibles'
      ],
      results: [
        'Reducción de arrugas',
        'Mejor definición del cuello',
        'Aspecto más joven',
        'Confianza del paciente'
      ]
    }
  };

  return simulations[simulationType] || null;
}

async function saveConsultation(data) {
  const query = `
    INSERT INTO consultations (user_id, chat_id, question, specialization, medical_history, response, status, created_at)
    VALUES ($1, $2, $3, $4, $5, $6, $7, NOW())
    RETURNING id
  `;

  const values = [
    data.user_id,
    data.chat_id,
    data.question,
    data.specialization,
    data.medical_history,
    data.response,
    data.status
  ];

  const result = await pool.query(query, values);
  return result.rows[0].id;
}

async function sendTelegramResponse(chatId, response) {
  const message = `🩺 <b>Consulta Médica - Clínica Vaser</b>\n\n` +
    `👨‍⚕️ <b>Dr. Tapia Vargas - Especialista en Cirugía Plástica</b>\n\n` +
    `${response}\n\n` +
    `🏥 <b>Clínica Vaser</b> - Calle Colo 526, Sucre, Bolivia\n` +
    `🌐 <b>Web:</b> https://drtapiavargas.com\n` +
    `💰 <b>VASER Token:</b> Descuentos en servicios médicos\n\n` +
    `⚠️ <i>Esta respuesta es solo para fines educativos y no sustituye la consulta médica profesional.</i>`;

  try {
    await telegramBot.sendMessage(chatId, message, { parse_mode: 'HTML' });
  } catch (error) {
    logger.error('Telegram send error:', error);
  }
}

async function sendSimulationToTelegram(chatId, simulationData) {
  if (!simulationData) {
    await telegramBot.sendMessage(chatId, 'Simulación no encontrada.');
    return;
  }

  let message = `🎯 <b>Simulación: ${simulationData.name}</b>\n\n`;

  message += `📋 <b>Pasos del Procedimiento:</b>\n`;
  simulationData.steps.forEach((step, index) => {
    message += `${index + 1}. ${step}\n`;
  });

  message += `\n⚠️ <b>Riesgos Potenciales:</b>\n`;
  simulationData.risks.forEach((risk, index) => {
    message += `• ${risk}\n`;
  });

  message += `\n✅ <b>Resultados Esperados:</b>\n`;
  simulationData.results.forEach((result, index) => {
    message += `• ${result}\n`;
  });

  message += `\n🏥 <b>Clínica Vaser</b> - Calle Colo 526, Sucre, Bolivia\n`;
  message += `🌐 <b>Web:</b> https://drtapiavargas.com\n`;
  message += `💰 <b>VASER Token:</b> Simulaciones médicas tokenizadas`;

  try {
    await telegramBot.sendMessage(chatId, message, { parse_mode: 'HTML' });
  } catch (error) {
    logger.error('Telegram simulation send error:', error);
  }
}

async function handleConsultationCommand(chatId, text, userId) {
  const question = text.replace(/^\/consulta\s*|\/consultation\s*/i, '').trim();

  if (!question) {
    await telegramBot.sendMessage(chatId, 'Por favor, proporciona tu pregunta médica después del comando /consulta.');
    return;
  }

  try {
    const response = await generateConsultationResponse(question, 'general', '');
    await sendTelegramResponse(chatId, response);
  } catch (error) {
    logger.error('Consultation command error:', error);
    await telegramBot.sendMessage(chatId, 'Lo siento, no puedo procesar tu consulta en este momento.');
  }
}

async function handleSimulationCommand(chatId, text, userId) {
  const simulationType = text.replace(/^\/simulacion\s*|\/simulation\s*/i, '').trim();

  if (!simulationType) {
    const availableSimulations = 'Tipos disponibles:\n• rhinoplasty\n• breast_augmentation\n• liposuction\n• facelift';
    await telegramBot.sendMessage(chatId, `Por favor, especifica el tipo de simulación después del comando /simulacion.\n\n${availableSimulations}`);
    return;
  }

  try {
    const simulationData = await getSimulationData(simulationType);
    if (!simulationData) {
      await telegramBot.sendMessage(chatId, 'Simulación no encontrada. Tipos disponibles:\n• rhinoplasty\n• breast_augmentation\n• liposuction\n• facelift');
      return;
    }

    await sendSimulationToTelegram(chatId, simulationData);
  } catch (error) {
    logger.error('Simulation command error:', error);
    await telegramBot.sendMessage(chatId, 'Lo siento, no puedo procesar la simulación en este momento.');
  }
}

async function handleStartCommand(chatId, userId) {
  const message = `🤖 <b>Bienvenido a VASER Token Medical Bot</b>\n\n` +
    `👨‍⚕️ <b>Dr. Tapia Vargas - Especialista en Cirugía Plástica</b>\n` +
    `🏥 <b>Clínica Vaser</b> - Calle Colo 526, Sucre, Bolivia\n\n` +
    `📋 <b>Comandos disponibles:</b>\n` +
    `• /consulta [pregunta] - Consulta médica\n` +
    `• /simulacion [tipo] - Simulación quirúrgica\n` +
    `• /help - Ayuda\n\n` +
    `💰 <b>VASER Token:</b> Servicios médicos tokenizados\n` +
    `🌐 <b>Web:</b> https://token.drtapiavargas.com`;

  try {
    await telegramBot.sendMessage(chatId, message, { parse_mode: 'HTML' });
  } catch (error) {
    logger.error('Start command error:', error);
  }
}

async function handleHelpCommand(chatId) {
  const message = `❓ <b>Ayuda - VASER Token Medical Bot</b>\n\n` +
    `📋 <b>Comandos:</b>\n` +
    `• /consulta [pregunta] - Realiza una consulta médica\n` +
    `• /simulacion [tipo] - Accede a simulaciones quirúrgicas\n` +
    `• /start - Inicia el bot\n` +
    `• /help - Muestra esta ayuda\n\n` +
    `🎯 <b>Tipos de simulación:</b>\n` +
    `• rhinoplasty - Rinoplastia\n` +
    `• breast_augmentation - Aumento de senos\n` +
    `• liposuction - Liposucción\n` +
    `• facelift - Lifting facial\n\n` +
    `🏥 <b>Clínica Vaser</b> - Calle Colo 526, Sucre, Bolivia\n` +
    `🌐 <b>Web:</b> https://drtapiavargas.com\n` +
    `💰 <b>VASER Token:</b> Servicios médicos tokenizados`;

  try {
    await telegramBot.sendMessage(chatId, message, { parse_mode: 'HTML' });
  } catch (error) {
    logger.error('Help command error:', error);
  }
}

async function triggerHerokuDeployment() {
  // This would trigger a Heroku deployment
  // Implementation depends on your deployment strategy
  logger.info('Triggering Heroku deployment...');
}

// Error handling middleware
app.use((error, req, res, next) => {
  logger.error('Unhandled error:', error);
  res.status(500).json({
    error: 'Internal Server Error',
    message: 'An unexpected error occurred'
  });
});

// 404 handler
app.use((req, res) => {
  res.status(404).json({
    error: 'Not Found',
    message: 'The requested resource was not found'
  });
});

// Start server
app.listen(PORT, () => {
  logger.info(`VASER GPT API server running on port ${PORT}`);
  logger.info(`Environment: ${process.env.NODE_ENV || 'development'}`);
  logger.info(`Clinic: Clínica Vaser - Calle Colo 526, Sucre, Bolivia`);
});

// Graceful shutdown
process.on('SIGTERM', () => {
  logger.info('SIGTERM received, shutting down gracefully');
  process.exit(0);
});

process.on('SIGINT', () => {
  logger.info('SIGINT received, shutting down gracefully');
  process.exit(0);
});
// Root status
app.get('/', (req, res) => {
  res.json({
    service: 'vaser-gpt-api',
    status: 'ok',
    version: '1.0.0',
    env: process.env.NODE_ENV || 'development'
  });
});
