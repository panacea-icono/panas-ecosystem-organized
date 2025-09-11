const https = require('https');

// Configuración de bots
const bots = {
    vaser: {
        token: '7622504424:AAGQjIbXs3fs9ITUiDFBuzNG5PmJHb4Sxao',
        username: '@CLINICA_VASER_BOT',
        name: 'Vaser Token Bot'
    },
    cpr: {
        token: '8352783403:AAHXbvjOJimFfN94KuEXPshOiTg-VbibuNg',
        username: '@cpr_itv_bot',
        name: 'CPR Bot'
    },
    lipo: {
        token: '8187502572:AAFn2bEOOqDipeDWTnszjyWyiBUUBsofMis',
        username: '@Universidad_bot',
        name: 'Liposuccion Bot'
    }
};

// Función para verificar bot
function verifyBot(botKey, bot) {
    return new Promise((resolve) => {
        const options = {
            hostname: 'api.telegram.org',
            port: 443,
            path: `/bot${bot.token}/getMe`,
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
                        console.log(`✅ ${bot.name}: ACTIVO (@${response.result.username})`);
                        resolve(true);
                    } else {
                        console.log(`❌ ${bot.name}: ERROR`);
                        resolve(false);
                    }
                } catch (e) {
                    console.log(`❌ ${bot.name}: ERROR - ${e.message}`);
                    resolve(false);
                }
            });
        });

        req.on('error', (e) => {
            console.log(`❌ ${bot.name}: ERROR DE CONEXIÓN - ${e.message}`);
            resolve(false);
        });

        req.end();
    });
}

// Función para configurar comandos
function setupCommands(bot) {
    return new Promise((resolve) => {
        const commands = [
            {"command": "start", "description": "Iniciar bot"},
            {"command": "help", "description": "Ayuda general"},
            {"command": "clinic_info", "description": "Información de Clínica Vaser"},
            {"command": "dr_ignacio", "description": "Dr. Ignacio Tapia Vargas"}
        ];

        const options = {
            hostname: 'api.telegram.org',
            port: 443,
            path: `/bot${bot.token}/setMyCommands`,
            method: 'POST',
            headers: {
                'Content-Type': 'application/json'
            }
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
                        console.log(`✅ Comandos configurados para ${bot.name}`);
                        resolve(true);
                    } else {
                        console.log(`❌ Error al configurar comandos para ${bot.name}`);
                        resolve(false);
                    }
                } catch (e) {
                    console.log(`❌ Error al configurar comandos para ${bot.name}: ${e.message}`);
                    resolve(false);
                }
            });
        });

        req.on('error', (e) => {
            console.log(`❌ Error de conexión para ${bot.name}: ${e.message}`);
            resolve(false);
        });

        req.write(JSON.stringify({commands: commands}));
        req.end();
    });
}

// Función principal
async function main() {
    console.log('🚀 INTEGRANDO SISTEMA COMPLETO DE BOTS');
    console.log('=====================================');
    console.log('');

    console.log('🔍 Verificando bots...');
    console.log('----------------------');
    
    const results = [];
    for (const [key, bot] of Object.entries(bots)) {
        const isActive = await verifyBot(key, bot);
        results.push({key, bot, isActive});
    }

    console.log('');
    console.log('⚙️  Configurando comandos...');
    console.log('----------------------------');
    
    for (const {bot, isActive} of results) {
        if (isActive) {
            await setupCommands(bot);
        }
    }

    console.log('');
    console.log('🎉 INTEGRACIÓN COMPLETADA');
    console.log('=========================');
    console.log('');
    console.log('📱 Enlaces para probar:');
    for (const {bot, isActive} of results) {
        if (isActive) {
            console.log(`   • ${bot.name}: https://t.me/${bot.username.replace('@', '')}`);
        }
    }
    console.log('');
    console.log('🏥 Clínica Vaser: https://drtapiavargas.com');
    console.log('🌐 Plataforma: https://token.drtapiavargas.com');
    console.log('📞 Contacto: +591 69674560');
}

main();
