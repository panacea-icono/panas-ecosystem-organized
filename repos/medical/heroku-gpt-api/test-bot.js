#!/usr/bin/env node

/**
 * VASER Token Medical Bot Test Script
 *
 * Script para probar la funcionalidad del bot médico
 * Clínica Vaser - Calle Colo 526, Sucre, Bolivia
 * Dr. Tapia Vargas - Especialista en Cirugía Plástica
 */

const axios = require('axios');
const readline = require('readline');

// Configuration
const API_BASE_URL = process.env.API_URL || 'http://localhost:8080';
const TEST_USER_ID = '123456789';
const TEST_CHAT_ID = '123456789';

// Colors for console output
const colors = {
    reset: '\x1b[0m',
    bright: '\x1b[1m',
    red: '\x1b[31m',
    green: '\x1b[32m',
    yellow: '\x1b[33m',
    blue: '\x1b[34m',
    magenta: '\x1b[35m',
    cyan: '\x1b[36m'
};

// Test cases
const testCases = [
    {
        name: 'Health Check',
        test: async () => {
            const response = await axios.get(`${API_BASE_URL}/health`);
            return response.status === 200;
        }
    },
    {
        name: 'Medical Consultation - Rinoplastia',
        test: async () => {
            const response = await axios.post(`${API_BASE_URL}/api/consultation`, {
                question: '¿Cuáles son los riesgos de la rinoplastia?',
                specialization: 'plastic_surgery',
                medical_history: 'Paciente de 25 años, sin antecedentes médicos',
                user_id: TEST_USER_ID,
                chat_id: TEST_CHAT_ID
            });
            return response.status === 200 && response.data.success;
        }
    },
    {
        name: 'Medical Consultation - Aumento de Senos',
        test: async () => {
            const response = await axios.post(`${API_BASE_URL}/api/consultation`, {
                question: '¿Qué tipos de implantes están disponibles?',
                specialization: 'plastic_surgery',
                medical_history: 'Paciente de 30 años, sin antecedentes médicos',
                user_id: TEST_USER_ID,
                chat_id: TEST_CHAT_ID
            });
            return response.status === 200 && response.data.success;
        }
    },
    {
        name: 'Surgical Simulation - Rinoplastia',
        test: async () => {
            const response = await axios.post(`${API_BASE_URL}/api/simulation`, {
                simulation_type: 'rhinoplasty',
                user_id: TEST_USER_ID,
                chat_id: TEST_CHAT_ID
            });
            return response.status === 200 && response.data.success;
        }
    },
    {
        name: 'Surgical Simulation - Liposucción',
        test: async () => {
            const response = await axios.post(`${API_BASE_URL}/api/simulation`, {
                simulation_type: 'liposuction',
                user_id: TEST_USER_ID,
                chat_id: TEST_CHAT_ID
            });
            return response.status === 200 && response.data.success;
        }
    },
    {
        name: 'Get Medical Specializations',
        test: async () => {
            const response = await axios.get(`${API_BASE_URL}/api/specializations`);
            return response.status === 200 && response.data.specializations;
        }
    }
];

// Interactive test cases
const interactiveTests = [
    {
        name: 'Consulta Personalizada',
        command: '/consulta',
        description: 'Realiza una consulta médica personalizada'
    },
    {
        name: 'Simulación Quirúrgica',
        command: '/simulacion',
        description: 'Accede a una simulación quirúrgica'
    },
    {
        name: 'Información de la Clínica',
        command: '/clinic_info',
        description: 'Obtiene información de Clínica Vaser'
    },
    {
        name: 'Estado del Bot',
        command: '/bot_status',
        description: 'Verifica el estado del bot'
    }
];

// Create readline interface
const rl = readline.createInterface({
    input: process.stdin,
    output: process.stdout
});

// Utility functions
function log(message, color = 'reset') {
    console.log(`${colors[color]}${message}${colors.reset}`);
}

function logSuccess(message) {
    log(`✅ ${message}`, 'green');
}

function logError(message) {
    log(`❌ ${message}`, 'red');
}

function logWarning(message) {
    log(`⚠️  ${message}`, 'yellow');
}

function logInfo(message) {
    log(`ℹ️  ${message}`, 'blue');
}

// Test functions
async function runAutomatedTests() {
    log('\n🧪 Ejecutando pruebas automatizadas...\n', 'cyan');

    let passed = 0;
    let failed = 0;

    for (const testCase of testCases) {
        try {
            log(`Ejecutando: ${testCase.name}...`, 'yellow');
            const result = await testCase.test();

            if (result) {
                logSuccess(`${testCase.name} - PASÓ`);
                passed++;
            } else {
                logError(`${testCase.name} - FALLÓ`);
                failed++;
            }
        } catch (error) {
            logError(`${testCase.name} - ERROR: ${error.message}`);
            failed++;
        }

        // Small delay between tests
        await new Promise(resolve => setTimeout(resolve, 1000));
    }

    log(`\n📊 Resultados de las pruebas:`, 'bright');
    log(`✅ Pasaron: ${passed}`, 'green');
    log(`❌ Fallaron: ${failed}`, 'red');
    log(`📈 Total: ${passed + failed}`, 'blue');
}

async function runInteractiveTest() {
    return new Promise((resolve) => {
        log('\n🎮 Pruebas interactivas disponibles:', 'cyan');
        interactiveTests.forEach((test, index) => {
            log(`${index + 1}. ${test.name} - ${test.description}`, 'blue');
        });
        log('0. Salir', 'red');

        rl.question('\nSelecciona una prueba (número): ', async (answer) => {
            const choice = parseInt(answer);

            if (choice === 0) {
                resolve();
                return;
            }

            if (choice >= 1 && choice <= interactiveTests.length) {
                const test = interactiveTests[choice - 1];
                await executeInteractiveTest(test);
            } else {
                logError('Opción inválida');
            }

            // Continue with interactive tests
            runInteractiveTest().then(resolve);
        });
    });
}

async function executeInteractiveTest(test) {
    log(`\n🎯 Ejecutando: ${test.name}`, 'magenta');

    if (test.command === '/consulta') {
        rl.question('Escribe tu pregunta médica: ', async (question) => {
            try {
                const response = await axios.post(`${API_BASE_URL}/api/consultation`, {
                    question: question,
                    specialization: 'general',
                    user_id: TEST_USER_ID,
                    chat_id: TEST_CHAT_ID
                });

                if (response.data.success) {
                    logSuccess('Consulta enviada exitosamente');
                    log(`Respuesta: ${response.data.response}`, 'green');
                } else {
                    logError('Error en la consulta');
                }
            } catch (error) {
                logError(`Error: ${error.message}`);
            }
        });
    } else if (test.command === '/simulacion') {
        log('Tipos de simulación disponibles:', 'blue');
        log('1. rhinoplasty - Rinoplastia', 'blue');
        log('2. breast_augmentation - Aumento de senos', 'blue');
        log('3. liposuction - Liposucción', 'blue');
        log('4. facelift - Lifting facial', 'blue');

        rl.question('Selecciona el tipo de simulación: ', async (simulationType) => {
            try {
                const response = await axios.post(`${API_BASE_URL}/api/simulation`, {
                    simulation_type: simulationType,
                    user_id: TEST_USER_ID,
                    chat_id: TEST_CHAT_ID
                });

                if (response.data.success) {
                    logSuccess('Simulación enviada exitosamente');
                    log(`Datos de simulación: ${JSON.stringify(response.data.simulation_data, null, 2)}`, 'green');
                } else {
                    logError('Error en la simulación');
                }
            } catch (error) {
                logError(`Error: ${error.message}`);
            }
        });
    } else if (test.command === '/clinic_info') {
        try {
            const response = await axios.get(`${API_BASE_URL}/api/specializations`);
            logSuccess('Información de la clínica obtenida');
            log(`Clínica: ${response.data.clinic}`, 'green');
            log(`Doctor: ${response.data.doctor}`, 'green');
        } catch (error) {
            logError(`Error: ${error.message}`);
        }
    } else if (test.command === '/bot_status') {
        try {
            const response = await axios.get(`${API_BASE_URL}/health`);
            logSuccess('Estado del bot verificado');
            log(`Estado: ${response.data.status}`, 'green');
            log(`Servicio: ${response.data.service}`, 'green');
            log(`Versión: ${response.data.version}`, 'green');
        } catch (error) {
            logError(`Error: ${error.message}`);
        }
    }
}

async function testTelegramWebhook() {
    log('\n📱 Probando webhook de Telegram...', 'cyan');

    const webhookData = {
        message: {
            message_id: 123,
            from: {
                id: parseInt(TEST_USER_ID),
                is_bot: false,
                first_name: 'Test',
                last_name: 'User',
                username: 'testuser',
                language_code: 'es'
            },
            chat: {
                id: parseInt(TEST_CHAT_ID),
                first_name: 'Test',
                last_name: 'User',
                username: 'testuser',
                type: 'private'
            },
            date: Math.floor(Date.now() / 1000),
            text: '/consulta ¿Cuáles son los riesgos de la rinoplastia?'
        }
    };

    try {
        const response = await axios.post(`${API_BASE_URL}/webhook/telegram`, webhookData);
        logSuccess('Webhook de Telegram probado exitosamente');
        log(`Respuesta: ${JSON.stringify(response.data)}`, 'green');
    } catch (error) {
        logError(`Error en webhook de Telegram: ${error.message}`);
    }
}

async function testGitHubWebhook() {
    log('\n🐙 Probando webhook de GitHub...', 'cyan');

    const webhookData = {
        ref: 'refs/heads/main',
        repository: {
            name: 'vaser-gpt-api'
        }
    };

    try {
        const response = await axios.post(`${API_BASE_URL}/webhook/github`, webhookData);
        logSuccess('Webhook de GitHub probado exitosamente');
        log(`Respuesta: ${JSON.stringify(response.data)}`, 'green');
    } catch (error) {
        logError(`Error en webhook de GitHub: ${error.message}`);
    }
}

async function showMenu() {
    log('\n🤖 VASER Token Medical Bot - Test Suite', 'bright');
    log('Clínica Vaser - Calle Colo 526, Sucre, Bolivia', 'blue');
    log('Dr. Tapia Vargas - Especialista en Cirugía Plástica\n', 'blue');

    log('Opciones disponibles:', 'cyan');
    log('1. Ejecutar todas las pruebas automatizadas', 'blue');
    log('2. Pruebas interactivas', 'blue');
    log('3. Probar webhook de Telegram', 'blue');
    log('4. Probar webhook de GitHub', 'blue');
    log('5. Verificar estado del sistema', 'blue');
    log('0. Salir', 'red');

    rl.question('\nSelecciona una opción: ', async (answer) => {
        const choice = parseInt(answer);

        switch (choice) {
            case 1:
                await runAutomatedTests();
                showMenu();
                break;
            case 2:
                await runInteractiveTest();
                showMenu();
                break;
            case 3:
                await testTelegramWebhook();
                showMenu();
                break;
            case 4:
                await testGitHubWebhook();
                showMenu();
                break;
            case 5:
                await checkSystemStatus();
                showMenu();
                break;
            case 0:
                log('\n👋 ¡Hasta luego!', 'green');
                rl.close();
                break;
            default:
                logError('Opción inválida');
                showMenu();
                break;
        }
    });
}

async function checkSystemStatus() {
    log('\n🔍 Verificando estado del sistema...', 'cyan');

    try {
        const response = await axios.get(`${API_BASE_URL}/health`);
        logSuccess('Sistema operativo');
        log(`Estado: ${response.data.status}`, 'green');
        log(`Servicio: ${response.data.service}`, 'green');
        log(`Versión: ${response.data.version}`, 'green');
        log(`Timestamp: ${response.data.timestamp}`, 'green');
    } catch (error) {
        logError(`Sistema no disponible: ${error.message}`);
    }
}

// Main execution
async function main() {
    log('🚀 Iniciando VASER Token Medical Bot Test Suite...', 'bright');

    // Check if API is available
    try {
        await axios.get(`${API_BASE_URL}/health`);
        logSuccess('API disponible');
    } catch (error) {
        logError(`API no disponible: ${error.message}`);
        logWarning('Asegúrate de que el servidor esté ejecutándose');
        logInfo(`URL de la API: ${API_BASE_URL}`);
    }

    showMenu();
}

// Handle process termination
process.on('SIGINT', () => {
    log('\n\n👋 Cerrando test suite...', 'yellow');
    rl.close();
    process.exit(0);
});

// Run the test suite
main().catch(console.error);
