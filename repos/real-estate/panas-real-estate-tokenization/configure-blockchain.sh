#!/bin/bash

# Script para configurar credenciales de blockchain
# PANAS Real Estate Tokenization

echo "🔗 Configurando credenciales de blockchain..."

# Función para leer entrada de forma segura
read_secure() {
    local prompt="$1"
    local var_name="$2"
    local is_password="$3"
    
    if [ "$is_password" = "true" ]; then
        read -s -p "$prompt: " value
        echo
    else
        read -p "$prompt: " value
    fi
    
    eval "$var_name='$value'"
}

echo "📝 Configuración de Algorand:"
echo "   - Red: testnet (recomendado para desarrollo)"
echo "   - Puedes obtener tokens de testnet en: https://testnet.algoexplorer.io/dispenser"
echo ""

# Configurar Algorand
read -p "¿Quieres configurar Algorand? (y/n): " configure_algorand

if [ "$configure_algorand" = "y" ]; then
    read -p "Red de Algorand (testnet/mainnet) [testnet]: " algorand_network
    algorand_network=${algorand_network:-testnet}
    
    if [ "$algorand_network" = "testnet" ]; then
        algorand_algod_server="https://testnet-api.algonode.cloud"
        algorand_indexer_server="https://testnet-idx.algonode.cloud"
    else
        algorand_algod_server="https://mainnet-api.algonode.cloud"
        algorand_indexer_server="https://mainnet-idx.algonode.cloud"
    fi
    
    read_secure "Token de Algod (opcional, presiona Enter para usar sin token)" algorand_token false
    read_secure "Mnemonic de la cuenta creadora (25 palabras)" algorand_mnemonic true
    
    echo "✅ Algorand configurado"
else
    echo "⏭️ Saltando configuración de Algorand"
fi

echo ""
echo "📝 Configuración de TON:"
echo "   - Red: testnet (recomendado para desarrollo)"
echo "   - Puedes obtener tokens de testnet en: https://testnet.toncenter.com/"
echo ""

# Configurar TON
read -p "¿Quieres configurar TON? (y/n): " configure_ton

if [ "$configure_ton" = "y" ]; then
    read -p "Red de TON (testnet/mainnet) [testnet]: " ton_network
    ton_network=${ton_network:-testnet}
    
    if [ "$ton_network" = "testnet" ]; then
        ton_rpc_endpoint="https://testnet.toncenter.com/api/v2/jsonrpc"
    else
        ton_rpc_endpoint="https://toncenter.com/api/v2/jsonrpc"
    fi
    
    read_secure "API Key de TON (opcional, presiona Enter para usar sin key)" ton_api_key false
    read_secure "Mnemonic de la wallet TON (24 palabras)" ton_mnemonic true
    
    echo "✅ TON configurado"
else
    echo "⏭️ Saltando configuración de TON"
fi

# Actualizar archivo .env
echo ""
echo "⚙️ Actualizando archivo .env..."

# Backup del archivo .env original
cp .env .env.backup

# Actualizar configuración de Algorand
if [ "$configure_algorand" = "y" ]; then
    sed -i "s/ALGORAND_NETWORK=.*/ALGORAND_NETWORK=$algorand_network/" .env
    sed -i "s|ALGORAND_ALGOD_SERVER=.*|ALGORAND_ALGOD_SERVER=$algorand_algod_server|" .env
    sed -i "s|ALGORAND_INDEXER_SERVER=.*|ALGORAND_INDEXER_SERVER=$algorand_indexer_server|" .env
    
    if [ -n "$algorand_token" ]; then
        sed -i "s/ALGORAND_ALGOD_TOKEN=.*/ALGORAND_ALGOD_TOKEN=$algorand_token/" .env
    fi
    
    if [ -n "$algorand_mnemonic" ]; then
        sed -i "s/ALGORAND_CREATOR_MNEMONIC=.*/ALGORAND_CREATOR_MNEMONIC=$algorand_mnemonic/" .env
    fi
fi

# Actualizar configuración de TON
if [ "$configure_ton" = "y" ]; then
    sed -i "s/TON_NETWORK=.*/TON_NETWORK=$ton_network/" .env
    sed -i "s|TON_RPC_ENDPOINT=.*|TON_RPC_ENDPOINT=$ton_rpc_endpoint|" .env
    
    if [ -n "$ton_api_key" ]; then
        sed -i "s/TON_API_KEY=.*/TON_API_KEY=$ton_api_key/" .env
    fi
    
    if [ -n "$ton_mnemonic" ]; then
        sed -i "s/TON_WALLET_MNEMONIC=.*/TON_WALLET_MNEMONIC=$ton_mnemonic/" .env
    fi
fi

echo "✅ Archivo .env actualizado"
echo "📁 Backup guardado en .env.backup"

# Reiniciar aplicación
echo ""
echo "🔄 Reiniciando aplicación..."
pm2 restart panas-real-estate

echo ""
echo "🎉 ¡Configuración completada!"
echo ""
echo "📊 Estado de la aplicación:"
pm2 status

echo ""
echo "🔗 Prueba la aplicación en:"
echo "   - http://31.97.166.138"
echo "   - http://31.97.166.138/api/health"
echo ""
echo "📝 Para ver los logs:"
echo "   - pm2 logs panas-real-estate"
echo ""
