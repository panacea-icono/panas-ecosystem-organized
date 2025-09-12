/**
 * Sistema de Ticketing Automático - Clínica Panacea
 * ================================================
 * Maneja precios, boletos y sorteos para servicios médicos
 */

class TicketingSystem {
    constructor() {
        this.precios = {
            holder: 500, // BS
            consulta_ia: 500, // BS (1 boleto)
            consulta_gpt: 500, // BS (1 boleto)
            consulta_nft: 500, // BS (1 boleto)
            cirugia_base: 50000, // BS (100 boletos)
            boleto_individual: 500 // BS
        };
        
        this.sorteo_mundial = {
            activo: false,
            fecha_mostrar_boletos: 'Diciembre 2024',
            fecha_sorteo: 'Por confirmar',
            premios: [
                'Consulta de IA médica (500 BS)',
                'Consulta GPT especializada (500 BS)',
                'Consulta NFT médicos (500 BS)',
                'Descuento 50% en cirugía plástica',
                'Sesión completa de cirugía plástica (50,000 BS)',
                'Paquete completo de servicios médicos'
            ]
        };
    }
    
    /**
     * Calcula boletos necesarios para un servicio
     */
    calcularBoletos(servicio, esHolder = false) {
        let boletos = 1;
        let precioTotal = this.precios.boleto_individual;
        
        switch(servicio) {
            case 'consulta_ia':
            case 'consulta_gpt':
            case 'consulta_nft':
                boletos = 1;
                precioTotal = this.precios.consulta_ia;
                break;
            case 'cirugia_plastica':
                boletos = 100; // 50,000 BS / 500 BS por boleto
                precioTotal = this.precios.cirugia_base;
                break;
            default:
                boletos = 1;
                precioTotal = this.precios.boleto_individual;
        }
        
        if (esHolder) {
            precioTotal = this.precios.holder;
        }
        
        return {
            servicio,
            boletos,
            precioPorBoleto: this.precios.boleto_individual,
            precioTotal,
            esHolder,
            descuentoHolder: esHolder ? this.precios.boleto_individual - this.precios.holder : 0
        };
    }
    
    /**
     * Genera texto para cliente con precios
     */
    generarTextoCliente(servicio, esHolder = false) {
        const calculo = this.calcularBoletos(servicio, esHolder);
        
        if (esHolder) {
            return `🏥 **CLÍNICA PANACEA - SERVICIO ESPECIAL HOLDER** 🏥

¡Felicidades! Como holder de nuestros tokens, tienes acceso a precios especiales:

📋 **SERVICIO**: ${this.obtenerNombreServicio(servicio)}
🎫 **BOLETOS**: ${calculo.boletos} boleto(s)
💰 **PRECIO POR BOLETO**: ${calculo.precioPorBoleto} BS
💎 **DESCUENTO HOLDER**: ${calculo.descuentoHolder} BS
✅ **PRECIO FINAL**: ${calculo.precioTotal} BS

🎯 **VENTAJAS DE SER HOLDER**:
• Precios preferenciales
• Acceso prioritario
• Servicios exclusivos
• Descuentos especiales

📞 **RESERVA TU CITA**:
• WhatsApp: +591 69674560
• Telegram: @Dr_Lalo_bot
• Email: repositorios.panacea@gmail.com

🔗 **VERIFICA TU HOLDER STATUS**:
• Wallet: [Tu dirección]
• Tokens: [Cantidad]
• Beneficios: Activos

¡Gracias por ser parte de la familia Panacea! 🌟`;
        } else {
            return `🏥 **CLÍNICA PANACEA - SERVICIO ESTÁNDAR** 🏥

📋 **SERVICIO**: ${this.obtenerNombreServicio(servicio)}
🎫 **BOLETOS**: ${calculo.boletos} boleto(s)
💰 **PRECIO POR BOLETO**: ${calculo.precioPorBoleto} BS
✅ **PRECIO TOTAL**: ${calculo.precioTotal} BS

💡 **¿QUIERES SER HOLDER?**
• Compra nuestros tokens
• Accede a precios especiales
• Descuentos exclusivos
• Servicios prioritarios

📞 **RESERVA TU CITA**:
• WhatsApp: +591 69674560
• Telegram: @Dr_Lalo_bot
• Email: repositorios.panacea@gmail.com

🌟 **BENEFICIOS ADICIONALES**:
• Consultas de IA médica
• Asesoría en NFT médicos
• Cirugía plástica especializada
• Seguimiento post-operatorio

¡Te esperamos en Panacea! 🏥✨`;
        }
    }
    
    /**
     * Genera anuncio del sorteo Mundial Bolivia
     */
    generarAnuncioSorteo() {
        return `🇧🇴 **SORTEO MUNDIAL BOLIVIA 2026** 🇧🇴
🏥 **CLÍNICA PANACEA** 🏥

🎉 **¡SORTEO ESPECIAL CUANDO BOLIVIA CLASIFIQUE!** 🎉

📅 **FECHAS IMPORTANTES**:
• Boletos disponibles: Diciembre 2024
• Sorteo: Después de que Bolivia clasifique
• Premios: Servicios médicos de lujo

🎫 **SISTEMA DE BOLETOS**:
• 1 boleto = 500 BS
• Consultas: 1 boleto
• Cirugías: 100 boletos
• Holders: Precios especiales

🏆 **PREMIOS DEL SORTEO**:
• Consulta de IA médica (500 BS)
• Consulta GPT especializada (500 BS)
• Consulta NFT médicos (500 BS)
• Descuento 50% en cirugía plástica
• Sesión completa de cirugía plástica (50,000 BS)
• Paquete completo de servicios médicos

💎 **VENTAJAS DE SER HOLDER**:
• Descuentos exclusivos
• Acceso prioritario al sorteo
• Doble participación
• Beneficios especiales

📱 **CÓMO PARTICIPAR**:
• Compra boletos en diciembre
• Mantén tus tokens como holder
• Sigue nuestras redes sociales
• ¡Espera la clasificación de Bolivia!

📞 **CONTACTO**:
• WhatsApp: +591 69674560
• Telegram: @Dr_Lalo_bot
• Email: repositorios.panacea@gmail.com

🇧🇴 **¡VAMOS BOLIVIA! ¡VAMOS PANACEA!** 🇧🇴`;
    }
    
    /**
     * Genera texto para mostrar boletos en diciembre
     */
    generarTextoDiciembre() {
        return `🎫 **BOLETOS DISPONIBLES - DICIEMBRE 2024** 🎫
🏥 **CLÍNICA PANACEA** 🏥

🇧🇴 **SORTEO MUNDIAL BOLIVIA 2026** 🇧🇴

📋 **BOLETOS DISPONIBLES**:
• Consulta IA médica: 1 boleto (500 BS)
• Consulta GPT: 1 boleto (500 BS)
• Consulta NFT: 1 boleto (500 BS)
• Cirugía plástica: 100 boletos (50,000 BS)

🎯 **CONDICIÓN ESPECIAL**:
• Los boletos se activan cuando Bolivia clasifique
• Sorteo se realizará después de la clasificación
• Premios médicos de lujo garantizados

💎 **HOLDERS - PRECIOS ESPECIALES**:
• Descuentos exclusivos
• Acceso prioritario
• Doble participación
• Beneficios únicos

📅 **CRONOGRAMA**:
• Diciembre 2024: Boletos disponibles
• Clasificación Bolivia: Activación del sorteo
• Sorteo: 48 horas después de clasificación
• Entrega premios: Inmediata

🎁 **PREMIOS GARANTIZADOS**:
• Consultas médicas especializadas
• Descuentos en cirugías
• Servicios de IA médica
• Paquetes completos de salud

📱 **COMPRA TUS BOLETOS**:
• WhatsApp: +591 69674560
• Telegram: @Dr_Lalo_bot
• Email: repositorios.panacea@gmail.com

🇧🇴 **¡APOYA A BOLIVIA Y GANA PREMIOS!** 🇧🇴`;
    }
    
    /**
     * Genera anuncio cuando Bolivia clasifique
     */
    generarAnuncioClasificacion() {
        return `🇧🇴 **¡BOLIVIA CLASIFICÓ AL MUNDIAL!** 🇧🇴
🏥 **CLÍNICA PANACEA** 🏥

🎉 **¡SORTEO ACTIVADO!** 🎉

🎫 **BOLETOS ACTIVOS**:
• Consulta IA médica: 1 boleto (500 BS)
• Consulta GPT: 1 boleto (500 BS)
• Consulta NFT: 1 boleto (500 BS)
• Cirugía plástica: 100 boletos (50,000 BS)

🏆 **PREMIOS GARANTIZADOS**:
• Consultas médicas especializadas
• Descuentos en cirugías
• Servicios de IA médica
• Paquetes completos de salud

⏰ **SORTEO EN 48 HORAS**:
• Compra tus boletos ahora
• Sorteo automático
• Premios inmediatos
• ¡No te quedes fuera!

💎 **HOLDERS - VENTAJAS**:
• Descuentos exclusivos
• Acceso prioritario
• Doble participación
• Beneficios únicos

📱 **COMPRA YA**:
• WhatsApp: +591 69674560
• Telegram: @Dr_Lalo_bot
• Email: repositorios.panacea@gmail.com

🇧🇴 **¡VAMOS BOLIVIA! ¡VAMOS PANACEA!** 🇧🇴`;
    }
    
    /**
     * Obtiene el nombre del servicio
     */
    obtenerNombreServicio(servicio) {
        const nombres = {
            'consulta_ia': 'Consulta de IA médica',
            'consulta_gpt': 'Consulta con GPT especializado',
            'consulta_nft': 'Consulta sobre NFT médicos',
            'cirugia_plastica': 'Cirugía plástica'
        };
        return nombres[servicio] || servicio;
    }
    
    /**
     * Verifica si un usuario es holder
     */
    async verificarHolder(userId) {
        // Aquí implementarías la lógica para verificar si el usuario es holder
        // Por ahora retorna false como ejemplo
        return false;
    }
    
    /**
     * Procesa comando de precios
     */
    async procesarComandoPrecios(ctx, servicio) {
        const esHolder = await this.verificarHolder(ctx.from.id);
        const texto = this.generarTextoCliente(servicio, esHolder);
        
        await ctx.reply(texto, {
            parse_mode: 'Markdown',
            reply_markup: {
                inline_keyboard: [
                    [
                        { text: "📞 Reservar Cita", callback_data: "reservar_cita" },
                        { text: "💎 Ser Holder", callback_data: "ser_holder" }
                    ],
                    [
                        { text: "🎫 Ver Boletos", callback_data: "ver_boletos" },
                        { text: "🇧🇴 Sorteo Mundial", callback_data: "sorteo_mundial" }
                    ]
                ]
            }
        });
    }
    
    /**
     * Procesa comando de sorteo
     */
    async procesarComandoSorteo(ctx) {
        const texto = this.generarAnuncioSorteo();
        
        await ctx.reply(texto, {
            parse_mode: 'Markdown',
            reply_markup: {
                inline_keyboard: [
                    [
                        { text: "🎫 Comprar Boletos", callback_data: "comprar_boletos" },
                        { text: "💎 Ser Holder", callback_data: "ser_holder" }
                    ],
                    [
                        { text: "📅 Ver Cronograma", callback_data: "ver_cronograma" },
                        { text: "🏆 Ver Premios", callback_data: "ver_premios" }
                    ]
                ]
            }
        });
    }
}

module.exports = TicketingSystem;
