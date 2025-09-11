const https = require('https');

const botToken = '7622504424:AAGQjIbXs3fs9ITUiDFBuzNG5PmJHb4Sxao';

function testBot() {
    console.log('🧪 Probando Bot Principal...');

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
                    console.log('✅ Bot Principal ACTIVO');
                    console.log(`   Username: @${response.result.username}`);
                    console.log(`   ID: ${response.result.id}`);
                    console.log(`   Nombre: ${response.result.first_name}`);
                    console.log('');
                    console.log('🔗 Enlaces para probar:');
                    console.log(`   • Bot: https://t.me/${response.result.username}`);
                    console.log('   • Comandos: /start, /comprar_kuchi, /precios_kuchi');
                } else {
                    console.log('❌ Bot no disponible:', data);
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

testBot();
