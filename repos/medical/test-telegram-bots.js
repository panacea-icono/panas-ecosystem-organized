// 🧪 Script de Prueba - Bots de Telegram Panacea
// Ecosistema Panacea Icono S.A.

const https = require('https');

// Configuración de bots
const bots = {
    vaser: {
        token: '7622504424:AAGQjIbXs3fs9ITUiDFBuzNG5PmJHb4Sxao',
        name: 'Vaser Token Bot',
        channel: '-1002155388339'
    },
    plastic: {
        token: '7735301496:AAFhWecy29jjPIP-QLwMBHyt7W-bMTOhX4',
        name: 'Plastic Surgeon Bot',
        channel: '-1002155388339'
    },
    lipo: {
        token: '8187502572:AAFn2bEOOqDipeDWTnszjyWyiBUUBsofMis',
        name: 'Liposuccion Bot',
        channel: '-1002155388339'
    }
};

// Función para verificar estado del bot
function verifyBot(botToken, botName) {
    return new Promise((resolve, reject) => {
        const options = {
            hostname: 'api.telegram.org',
            port: 443,
            path: `/bot${botToken}/getMe`,
            method: 'GET'
        };

        const req = https.request(options, (res) => {
            let data = '';
            res.on('data', (chunk) => {
                data += chunk;
            });
            res.on('end', () => {
                try {
                    const response = JSON.parse(data);
                    if (response.ok) {
                        console.log(`✅ ${botName}: ACTIVO`);
                        console.log(`   Username: @${response.result.username}`);
                        console.log(`   First Name: ${response.result.first_name}`);
                        console.log(`   ID: ${response.result.id}`);
                        resolve(response.result);
                    } else {
                        console.log(`❌ ${botName}: ERROR`);
                        console.log(`   Response: ${data}`);
                        reject(new Error(data));
                    }
                } catch (e) {
                    console.log(`❌ ${botName}: ERROR DE PARSING`);
                    console.log(`   Error: ${e.message}`);
                    reject(e);
                }
            });
        });

        req.on('error', (e) => {
            console.log(`❌ ${botName}: ERROR DE CONEXIÓN`);
            console.log(`   Error: ${e.message}`);
            reject(e);
        });

        req.end();
    });
}

// Función para enviar mensaje de prueba
function sendTestMessage(botToken, channelId, message) {
    return new Promise((resolve, reject) => {
        const data = JSON.stringify({
            chat_id: channelId,
            text: message,
            parse_mode: 'HTML'
        });

        const options = {
            hostname: 'api.telegram.org',
            port: 443,
            path: `/bot${botToken}/sendMessage`,
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
                'Content-Length': data.length
            }
        };

        const req = https.request(options, (res) => {
            let responseData = '';
            res.on('data', (chunk) => {
                responseData += chunk;
            });
            res.on('end', () => {
                try {
                    const response = JSON.parse(responseData);
                    if (response.ok) {
                        console.log(`✅ Mensaje enviado: ${message.substring(0, 50)}...`);
                        resolve(response);
                    } else {
                        console.log(`❌ Error al enviar mensaje: ${responseData}`);
                        reject(new Error(responseData));
                    }
                } catch (e) {
                    console.log(`❌ Error de parsing en respuesta: ${e.message}`);
                    reject(e);
                }
            });
        });

        req.on('error', (e) => {
            console.log(`❌ Error de conexión: ${e.message}`);
            reject(e);
        });

        req.write(data);
        req.end();
    });
}

// Mensajes de prueba
const testMessages = [
    "🏥 <b>Ecosistema Panacea - Prueba del Sistema</b>\n\n✅ Bot configurado correctamente\n🌐 Plataforma: https://token.drtapiavargas.com\n👨‍⚕️ Dr. Ignacio Tapia Vargas - Clínica Vaser\n📍 Calle Colo 526, Sucre, Bolivia",
    
    "💰 <b>Kuchi Coin - Token Premium</b>\n\n🪙 Precio: $21.43 USD (150 Bs)\n📦 Packs disponibles con descuentos\n🛒 PancakeSwap: https://pancakeswap.finance/swap?outputCurrency=0x21b227d8085B4522805b6A6Dc838e1A8206bAa91\n\n🎯 Comandos:\n/comprar_kuchi - Comprar Kuchi Coin\n/precios_kuchi - Ver precios",
    
    "🎯 <b>Comandos Disponibles</b>\n\n/comprar_kuchi - Comprar Kuchi Coin (150 Bs)\n/precios_kuchi - Ver precios con descuentos\n/sorteo_mundial - Sorteo Mundial 2026\n/dr_ignacio - Info del Doctor\n/clinic_info - Info de la Clínica\n\n📞 Contacto: +591 69674560"
];

// Función principal de pruebas
async function runTests() {
    console.log('🧪 Iniciando pruebas de bots de Telegram Panacea...\n');
    console.log('=' .repeat(60));

    try {
        // Verificar estado de todos los bots
        console.log('🔍 Verificando estado de los bots...\n');
        
        for (const [key, bot] of Object.entries(bots)) {
            await verifyBot(bot.token, bot.name);
            console.log('');
        }

        console.log('📤 Enviando mensajes de prueba...\n');
        
        // Enviar mensajes de prueba
        for (let i = 0; i < testMessages.length; i++) {
            const bot = Object.values(bots)[i % Object.keys(bots).length];
            console.log(`📤 Enviando mensaje ${i + 1} con ${bot.name}...`);
            await sendTestMessage(bot.token, bot.channel, testMessages[i]);
            console.log('');
            
            // Pausa entre mensajes
            await new Promise(resolve => setTimeout(resolve, 2000));
        }

        console.log('✅ Pruebas completadas exitosamente!');
        console.log('\n📱 Revisa los canales de Telegram:');
        console.log('   • Canal Principal: https://t.me/VASER_CHANNEL');
        console.log('   • Bot Principal: https://t.me/VaserTokenBot');
        console.log('\n🎯 Comandos para probar:');
        console.log('   /comprar_kuchi - Ver Kuchi Coin a 150 Bs');
        console.log('   /precios_kuchi - Ver packs con descuentos');
        console.log('   /sorteo_mundial - Sorteo Mundial 2026');
        console.log('   /dr_ignacio - Dr. Ignacio Tapia Vargas');

    } catch (error) {
        console.log('❌ Error durante las pruebas:', error.message);
    }
}

// Ejecutar pruebas
runTests();
