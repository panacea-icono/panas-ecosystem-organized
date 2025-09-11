/**
 * VASER Token Lottery API Server
 *
 * Handles lottery system with random number generation and multi-platform storage
 * Clínica Vaser - Calle Colo 526, Sucre, Bolivia
 * Dr. Tapia Vargas - Especialista en Cirugía Plástica
 */

const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const compression = require('compression');
const morgan = require('morgan');
const crypto = require('crypto');
const axios = require('axios');
const { v4: uuidv4 } = require('uuid');
const moment = require('moment');
const winston = require('winston');
const Joi = require('joi');
const { RateLimiterMemory } = require('rate-limiter-flexible');

// Load environment variables
require('dotenv').config();

const app = express();
const PORT = process.env.PORT || 8080;

// Configure Winston logger
const logger = winston.createLogger({
    level: 'info',
    format: winston.format.combine(
        winston.format.timestamp(),
        winston.format.errors({ stack: true }),
        winston.format.json()
    ),
    defaultMeta: { service: 'vaser-lottery-api' },
    transports: [
        new winston.transports.File({ filename: 'error.log', level: 'error' }),
        new winston.transports.File({ filename: 'combined.log' }),
        new winston.transports.Console({
            format: winston.format.simple()
        })
    ]
});

// Rate limiting
const rateLimiter = new RateLimiterMemory({
    keyPrefix: 'vaser_lottery',
    points: 10, // Number of requests
    duration: 60, // Per 60 seconds
});

// Middleware
app.use(helmet());
app.use(cors());
app.use(compression());
app.use(morgan('combined'));
app.use(express.json({ limit: '10mb' }));
app.use(express.urlencoded({ extended: true }));

// Rate limiting middleware
app.use(async (req, res, next) => {
    try {
        await rateLimiter.consume(req.ip);
        next();
    } catch (rejRes) {
        res.status(429).json({
            success: false,
            error: 'Too many requests',
            retryAfter: Math.round(rejRes.msBeforeNext / 1000) || 1
        });
    }
});

// Lottery types configuration
const LOTTERY_TYPES = {
    worldcup_sweepstakes: {
        name: 'Sorteo Mundial VASER',
        description: 'Sorteo para viaje al Mundial si Bolivia clasifica',
        requirement: '1000 VASER tokens',
        prize: 'Viaje al Mundial + estadía',
        draw_date: '2024-03-15',
        announcement_date: '2024-12-01'
    },
    monthly_surgery: {
        name: 'Sorteo Mensual Cirugía',
        description: 'Descuento del 50% en cirugía plástica',
        requirement: '500 VASER tokens',
        prize: '50% descuento en cirugía',
        draw_date: 'monthly',
        announcement_date: 'monthly'
    },
    weekly_consultation: {
        name: 'Sorteo Semanal Consulta',
        description: 'Consulta gratuita con Dr. Tapia Vargas',
        requirement: '100 VASER tokens',
        prize: 'Consulta gratuita',
        draw_date: 'weekly',
        announcement_date: 'weekly'
    },
    daily_token: {
        name: 'Sorteo Diario Tokens',
        description: '100 VASER tokens gratis',
        requirement: '50 VASER tokens',
        prize: '100 VASER tokens',
        draw_date: 'daily',
        announcement_date: 'daily'
    }
};

// Storage platforms configuration
const STORAGE_PLATFORMS = {
    heroku: {
        name: 'Heroku',
        api_url: process.env.HEROKU_API_URL || 'https://vaser-lottery-api.herokuapp.com',
        enabled: true
    },
    github: {
        name: 'GitHub',
        api_url: process.env.GITHUB_API_URL || 'https://api.github.com/repos/panacea-icono/vaser-lottery',
        enabled: true
    },
    huggingface: {
        name: 'Hugging Face',
        api_url: process.env.HUGGINGFACE_API_URL || 'https://huggingface.co/spaces/DRDELATV/vaser-lottery',
        enabled: true
    }
};

// In-memory storage for demo purposes
let lotteryEntries = [];
let lotteryStatistics = {
    total_entries: 0,
    active_entries: 0,
    winners: 0,
    lottery_types: {},
    platforms: {},
    entry_methods: {}
};

// Validation schemas
const lotteryEntrySchema = Joi.object({
    lottery_type: Joi.string().valid(...Object.keys(LOTTERY_TYPES)).required(),
    user_id: Joi.string().required(),
    user_name: Joi.string().optional(),
    user_phone: Joi.string().optional(),
    entry_method: Joi.string().valid('vaser_token_holder', 'vaser_token_partial', 'consultation_surgery').required(),
    vaser_tokens: Joi.number().integer().min(0).required()
});

// Utility functions
function generateSecureRandomNumber() {
    // Generate 8-digit cryptographically secure random number
    const randomBytes = crypto.randomBytes(4);
    const randomNumber = randomBytes.readUInt32BE(0);
    return randomNumber.toString().padStart(8, '0');
}

function selectStoragePlatform() {
    const enabledPlatforms = Object.entries(STORAGE_PLATFORMS)
        .filter(([_, platform]) => platform.enabled)
        .map(([name, _]) => name);

    return enabledPlatforms[Math.floor(Math.random() * enabledPlatforms.length)];
}

function calculateTokenReward(lotteryType) {
    const rewards = {
        worldcup_sweepstakes: 1000,
        monthly_surgery: 500,
        weekly_consultation: 100,
        daily_token: 50
    };

    return rewards[lotteryType] || 0;
}

function getEntryMethod(vaserTokens) {
    if (vaserTokens >= 1000) {
        return 'vaser_token_holder';
    } else if (vaserTokens >= 500) {
        return 'vaser_token_partial';
    } else {
        return 'consultation_surgery';
    }
}

// Routes

// Health check
app.get('/health', (req, res) => {
    res.json({
        status: 'healthy',
        service: 'vaser-lottery-api',
        version: '1.0.0',
        timestamp: new Date().toISOString(),
        uptime: process.uptime(),
        memory: process.memoryUsage(),
        platform: process.platform,
        node_version: process.version
    });
});

// Generate lottery number
app.post('/api/lottery/generate', async (req, res) => {
    try {
        const { error, value } = lotteryEntrySchema.validate(req.body);

        if (error) {
            return res.status(400).json({
                success: false,
                error: 'Validation error',
                details: error.details[0].message
            });
        }

        const { lottery_type, user_id, user_name, user_phone, vaser_tokens } = value;

        // Generate random number
        const lotteryNumber = generateSecureRandomNumber();
        const platform = selectStoragePlatform();
        const tokenReward = calculateTokenReward(lottery_type);
        const entryMethod = getEntryMethod(vaser_tokens);

        // Create lottery entry
        const lotteryEntry = {
            id: uuidv4(),
            lottery_type,
            user_id,
            user_name: user_name || 'Usuario',
            user_phone: user_phone || '',
            lottery_number: lotteryNumber,
            vaser_tokens,
            token_reward: tokenReward,
            entry_method: entryMethod,
            platform,
            status: 'active',
            created_at: new Date().toISOString(),
            updated_at: new Date().toISOString()
        };

        // Store in memory
        lotteryEntries.push(lotteryEntry);

        // Update statistics
        updateStatistics();

        // Store in external platforms
        await storeInExternalPlatforms(lotteryEntry);

        // Send confirmation
        await sendLotteryConfirmation(lotteryEntry);

        logger.info('Lottery entry generated', {
            lottery_type,
            user_id,
            lottery_number: lotteryNumber,
            platform
        });

        res.json({
            success: true,
            data: {
                lottery_entry: lotteryEntry,
                message: 'Número de sorteo generado exitosamente'
            }
        });

    } catch (error) {
        logger.error('Error generating lottery number', error);
        res.status(500).json({
            success: false,
            error: 'Internal server error',
            message: 'Error generando número de sorteo'
        });
    }
});

// Get lottery entries
app.get('/api/lottery/entries', (req, res) => {
    try {
        const { lottery_type, status, platform, limit = 100, offset = 0 } = req.query;

        let filteredEntries = lotteryEntries;

        if (lottery_type) {
            filteredEntries = filteredEntries.filter(entry => entry.lottery_type === lottery_type);
        }

        if (status) {
            filteredEntries = filteredEntries.filter(entry => entry.status === status);
        }

        if (platform) {
            filteredEntries = filteredEntries.filter(entry => entry.platform === platform);
        }

        const paginatedEntries = filteredEntries
            .slice(parseInt(offset), parseInt(offset) + parseInt(limit))
            .sort((a, b) => new Date(b.created_at) - new Date(a.created_at));

        res.json({
            success: true,
            data: {
                entries: paginatedEntries,
                total: filteredEntries.length,
                limit: parseInt(limit),
                offset: parseInt(offset)
            }
        });

    } catch (error) {
        logger.error('Error fetching lottery entries', error);
        res.status(500).json({
            success: false,
            error: 'Internal server error'
        });
    }
});

// Get lottery statistics
app.get('/api/lottery/statistics', (req, res) => {
    try {
        res.json({
            success: true,
            data: lotteryStatistics
        });
    } catch (error) {
        logger.error('Error fetching lottery statistics', error);
        res.status(500).json({
            success: false,
            error: 'Internal server error'
        });
    }
});

// Draw lottery
app.post('/api/lottery/draw', async (req, res) => {
    try {
        const { lottery_type } = req.body;

        if (!lottery_type || !LOTTERY_TYPES[lottery_type]) {
            return res.status(400).json({
                success: false,
                error: 'Invalid lottery type'
            });
        }

        const activeEntries = lotteryEntries.filter(entry =>
            entry.lottery_type === lottery_type && entry.status === 'active'
        );

        if (activeEntries.length === 0) {
            return res.json({
                success: true,
                data: {
                    message: 'No active entries for this lottery type',
                    winner: null
                }
            });
        }

        // Select random winner
        const winner = activeEntries[Math.floor(Math.random() * activeEntries.length)];

        // Update winner status
        winner.status = 'winner';
        winner.win_date = new Date().toISOString();
        winner.updated_at = new Date().toISOString();

        // Update statistics
        updateStatistics();

        // Send winner notification
        await sendWinnerNotification(winner);

        logger.info('Lottery drawn', {
            lottery_type,
            winner_id: winner.user_id,
            lottery_number: winner.lottery_number
        });

        res.json({
            success: true,
            data: {
                winner,
                message: 'Sorteo realizado exitosamente'
            }
        });

    } catch (error) {
        logger.error('Error drawing lottery', error);
        res.status(500).json({
            success: false,
            error: 'Internal server error'
        });
    }
});

// Get lottery types
app.get('/api/lottery/types', (req, res) => {
    try {
        res.json({
            success: true,
            data: LOTTERY_TYPES
        });
    } catch (error) {
        logger.error('Error fetching lottery types', error);
        res.status(500).json({
            success: false,
            error: 'Internal server error'
        });
    }
});

// Get storage platforms
app.get('/api/lottery/platforms', (req, res) => {
    try {
        res.json({
            success: true,
            data: STORAGE_PLATFORMS
        });
    } catch (error) {
        logger.error('Error fetching storage platforms', error);
        res.status(500).json({
            success: false,
            error: 'Internal server error'
        });
    }
});

// Webhook for Telegram
app.post('/webhook/telegram', async (req, res) => {
    try {
        const { message } = req.body;

        if (!message) {
            return res.status(400).json({
                success: false,
                error: 'Invalid message format'
            });
        }

        const { from, text, chat } = message;
        const user_id = from.id.toString();
        const user_name = `${from.first_name || ''} ${from.last_name || ''}`.trim();

        // Check if message contains lottery keywords
        if (text && (text.includes('/sorteo') || text.includes('/lottery') || text.includes('sorteo'))) {
            // Generate lottery entry
            const lotteryEntry = {
                lottery_type: 'daily_token',
                user_id,
                user_name,
                user_phone: '',
                vaser_tokens: 1000, // Default for demo
                entry_method: 'vaser_token_holder'
            };

            const response = await axios.post(`${req.protocol}://${req.get('host')}/api/lottery/generate`, lotteryEntry);

            if (response.data.success) {
                const entry = response.data.data.lottery_entry;

                // Send response to Telegram
                const telegramResponse = `🎰 <b>¡Número de Sorteo Generado!</b>\n\n` +
                    `🏥 <b>Clínica Vaser - Calle Colo 526, Sucre, Bolivia</b>\n` +
                    `👨‍⚕️ <b>Dr. Tapia Vargas - Especialista en Cirugía Plástica</b>\n\n` +
                    `🎯 <b>Detalles del Sorteo:</b>\n` +
                    `• Número: ${entry.lottery_number}\n` +
                    `• Tipo: ${LOTTERY_TYPES[entry.lottery_type].name}\n` +
                    `• Plataforma: ${entry.platform}\n` +
                    `• Tokens: ${entry.token_reward} VASER\n` +
                    `• Fecha: ${moment(entry.created_at).format('DD/MM/YYYY HH:mm')}\n\n` +
                    `📞 <b>Contacto:</b> +591 69674560\n` +
                    `🌐 <b>Plataforma:</b> https://token.drtapiavargas.com`;

                // Send to Telegram (this would typically use a Telegram bot)
                logger.info('Telegram webhook processed', {
                    user_id,
                    lottery_number: entry.lottery_number
                });
            }
        }

        res.json({
            success: true,
            message: 'Webhook processed successfully'
        });

    } catch (error) {
        logger.error('Error processing Telegram webhook', error);
        res.status(500).json({
            success: false,
            error: 'Internal server error'
        });
    }
});

// Helper functions
function updateStatistics() {
    lotteryStatistics = {
        total_entries: lotteryEntries.length,
        active_entries: lotteryEntries.filter(entry => entry.status === 'active').length,
        winners: lotteryEntries.filter(entry => entry.status === 'winner').length,
        lottery_types: lotteryEntries.reduce((acc, entry) => {
            acc[entry.lottery_type] = (acc[entry.lottery_type] || 0) + 1;
            return acc;
        }, {}),
        platforms: lotteryEntries.reduce((acc, entry) => {
            acc[entry.platform] = (acc[entry.platform] || 0) + 1;
            return acc;
        }, {}),
        entry_methods: lotteryEntries.reduce((acc, entry) => {
            acc[entry.entry_method] = (acc[entry.entry_method] || 0) + 1;
            return acc;
        }, {})
    };
}

async function storeInExternalPlatforms(lotteryEntry) {
    try {
        // Store in GitHub
        if (STORAGE_PLATFORMS.github.enabled) {
            await storeInGitHub(lotteryEntry);
        }

        // Store in Hugging Face
        if (STORAGE_PLATFORMS.huggingface.enabled) {
            await storeInHuggingFace(lotteryEntry);
        }

    } catch (error) {
        logger.error('Error storing in external platforms', error);
    }
}

async function storeInGitHub(lotteryEntry) {
    try {
        const githubUrl = `${STORAGE_PLATFORMS.github.api_url}/contents/lottery-entries.json`;

        // Get current file content
        const response = await axios.get(githubUrl, {
            headers: {
                'Authorization': `token ${process.env.GITHUB_TOKEN}`,
                'Accept': 'application/vnd.github.v3+json'
            }
        });

        const currentContent = Buffer.from(response.data.content, 'base64').toString();
        const entries = JSON.parse(currentContent);
        entries.push(lotteryEntry);

        const newContent = Buffer.from(JSON.stringify(entries, null, 2)).toString('base64');

        await axios.put(githubUrl, {
            message: `Add lottery entry: ${lotteryEntry.lottery_number}`,
            content: newContent,
            sha: response.data.sha
        }, {
            headers: {
                'Authorization': `token ${process.env.GITHUB_TOKEN}`,
                'Accept': 'application/vnd.github.v3+json'
            }
        });

        logger.info('Lottery entry stored in GitHub', {
            lottery_number: lotteryEntry.lottery_number
        });

    } catch (error) {
        logger.error('Error storing in GitHub', error);
    }
}

async function storeInHuggingFace(lotteryEntry) {
    try {
        const huggingfaceUrl = `${STORAGE_PLATFORMS.huggingface.api_url}/api/lottery`;

        await axios.post(huggingfaceUrl, lotteryEntry, {
            headers: {
                'Authorization': `Bearer ${process.env.HUGGINGFACE_TOKEN}`,
                'Content-Type': 'application/json'
            }
        });

        logger.info('Lottery entry stored in Hugging Face', {
            lottery_number: lotteryEntry.lottery_number
        });

    } catch (error) {
        logger.error('Error storing in Hugging Face', error);
    }
}

async function sendLotteryConfirmation(lotteryEntry) {
    try {
        // This would typically send to Telegram
        logger.info('Lottery confirmation sent', {
            lottery_number: lotteryEntry.lottery_number,
            user_id: lotteryEntry.user_id
        });
    } catch (error) {
        logger.error('Error sending lottery confirmation', error);
    }
}

async function sendWinnerNotification(winner) {
    try {
        // This would typically send to Telegram
        logger.info('Winner notification sent', {
            lottery_number: winner.lottery_number,
            user_id: winner.user_id
        });
    } catch (error) {
        logger.error('Error sending winner notification', error);
    }
}

// Error handling middleware
app.use((err, req, res, next) => {
    logger.error('Unhandled error', err);
    res.status(500).json({
        success: false,
        error: 'Internal server error',
        message: 'Error interno del servidor'
    });
});

// 404 handler
app.use((req, res) => {
    res.status(404).json({
        success: false,
        error: 'Not found',
        message: 'Endpoint no encontrado'
    });
});

// Start server
app.listen(PORT, () => {
    logger.info(`VASER Lottery API server running on port ${PORT}`);
    console.log(`🎰 VASER Lottery API server running on port ${PORT}`);
    console.log(`🏥 Clínica Vaser - Calle Colo 526, Sucre, Bolivia`);
    console.log(`👨‍⚕️ Dr. Tapia Vargas - Especialista en Cirugía Plástica`);
});

module.exports = app;
