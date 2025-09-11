const https = require('https');

// Configuración de bots
const bots = {
    vaser: {
        token: '7622504424:AAGQjIbXs3fs9ITUiDFBuzNG5PmJHb4Sxao',
        username: '@CLINICA_VASER_BOT',
        name: 'Vaser Token Bot',
        commands: ['/start', '/comprar_kuchi', '/precios_kuchi', '/sorteo_mundial']
    },
    cpr: {
        token: '8352783403:AAHXbvjOJimFfN94KuEXPshOiTg-VbibuNg',
        username: '@cpr_itv_bot',
        name: 'CPR Bot',
        commands: ['/start', '/cpr_adulto', '/cpr_nino', '/emergencia']
    },
    lipo: {
        token: '8187502572:AAFn2bEOOqDipeDWTnszjyWyiBUUBsofMis',
        username: '@Universidad_bot',
        name: 'Liposuccion Bot',
        commands: ['/start', '/clinic_info', '/dr_ignacio']
    }
};

// Función para probar bot
function testBot(botKey, bot) {
    return new Promise((resolve) => {
        console.log(`\n🧪 Probando ${bot.name}...`);
        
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
                        console.log(`✅ ${bot.name}: ACTIVO`);
                        console.log(`   Username: @${response.result.username}`);
                        console.log(`   ID: ${response.result.id}`);
                        console.log(`   Comandos: ${bot.commands.join(', ')}`);
                        console.log(`   Enlace: https://t.me/${response.result.username.replace('@', '')}`);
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

// Función principal
async function main() {
    console.log('🚀 PRUEBAS DE INTEGRACIÓN COMPLETA');
    console.log('==================================');
    
    const results = [];
    for (const [key, bot] of Object.entries(bots)) {
        const isActive = await testBot(key, bot);
        results.push({key, bot, isActive});
    }

    console.log('\n📊 RESUMEN DE PRUEBAS:');
    console.log('======================');
    
    const activeBots = results.filter(r => r.isActive);
    const inactiveBots = results.filter(r => !r.isActive);
    
    console.log(`✅ Bots activos: ${activeBots.length}/${results.length}`);
    console.log(`❌ Bots inactivos: ${inactiveBots.length}/${results.length}`);
    
    if (activeBots.length > 0) {
        console.log('\n🎯 BOTS LISTOS PARA INTEGRAR:');
        activeBots.forEach(({bot}) => {
            console.log(`   • ${bot.name}: https://t.me/${bot.username.replace('@', '')}`);
        });
    }
    
    if (inactiveBots.length > 0) {
        console.log('\n⚠️  BOTS QUE NECESITAN CONFIGURACIÓN:');
        inactiveBots.forEach(({bot}) => {
            console.log(`   • ${bot.name}: Verificar token`);
        });
    }
    
    console.log('\n🏥 INTEGRACIÓN MÉDICA:');
    console.log('   • Clínica Vaser: https://drtapiavargas.com');
    console.log('   • Plataforma: https://token.drtapiavargas.com');
    console.log('   • Contacto: +591 69674560');
    
    console.log('\n💰 KUCKI COIN INTEGRADO:');
    console.log('   • Precio: $21.43 USD (150 Bs)');
    console.log('   • PancakeSwap: https://pancakeswap.finance/swap?outputCurrency=0x21b227d8085B4522805b6A6Dc838e1A8206bAa91');
    
    console.log('\n🎉 ¡INTEGRACIÓN COMPLETA LISTA!');
}

main();
