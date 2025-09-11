const https = require('https');

const cprBotToken = '8352783403:AAHXbvjOJimFfN94KuEXPshOiTg-VbibuNg';

function testCPRBot() {
    console.log('🫀 Probando CPR Bot...');
    
    const options = {
        hostname: 'api.telegram.org',
        port: 443,
        path: `/bot${cprBotToken}/getMe`,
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
                    console.log('✅ CPR Bot ACTIVO');
                    console.log(`   Username: @${response.result.username}`);
                    console.log(`   ID: ${response.result.id}`);
                    console.log(`   Nombre: ${response.result.first_name}`);
                    console.log('');
                    console.log('🫀 Comandos de Emergencia:');
                    console.log('   /cpr_adulto - CPR para adultos');
                    console.log('   /cpr_nino - CPR para niños');
                    console.log('   /cpr_bebe - CPR para bebés');
                    console.log('   /emergencia - Protocolo de emergencia');
                    console.log('   /primeros_auxilios - Primeros auxilios');
                    console.log('');
                    console.log('🔗 Enlaces para probar:');
                    console.log(`   • Bot: https://t.me/${response.result.username}`);
                    console.log('   • Comandos: /start, /cpr_adulto, /emergencia');
                } else {
                    console.log('❌ CPR Bot no disponible:', data);
                }
            } catch (e) {
                console.log('❌ Error:', e.message);
            }
        });
    });

    req.on('error', (e) => {
        console.log('❌ Error de conexión:', e.message);
    });

    req.end();
}

testCPRBot();
