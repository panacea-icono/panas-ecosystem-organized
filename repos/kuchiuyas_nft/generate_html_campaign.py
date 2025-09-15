#!/usr/bin/env python3
"""
Generador de Páginas HTML para Campaña Mundial Vaser
==================================================
Genera automáticamente todas las versiones HTML de la campaña
"""

import os
from datetime import datetime

def generate_html_campaign():
    """Genera todas las versiones HTML de la campaña"""
    
    # Información de la campaña
    campaign_info = {
        "title": "🇧🇴 Vamos al Mundial con Vaser 🇧🇴",
        "subtitle": "🏥 Dr. Tapia y Tapia Operate",
        "description": "Sorteo especial cuando Bolivia clasifique al Mundial 2026",
        "price": "500 BS por boleto",
        "hashtags": [
            "#VamosAlMundialConVaser",
            "#DrTapia", 
            "#TapiaOperate",
            "#ClínicaVaser",
            "#BoliviaMundial2026",
            "#PanaceaIcono",
            "#CirugíaPlástica",
            "#SorteoEspecial",
            "#500BS",
            "#Holders"
        ],
        "contact": {
            "whatsapp": "+591 69674560",
            "telegram": "@Dr_Lalo_bot",
            "email": "repositorios.panacea@gmail.com",
            "website": "kuchiuyas.com"
        }
    }
    
    # Generar página principal completa
    generate_main_page(campaign_info)
    
    # Generar página móvil simple
    generate_mobile_page(campaign_info)
    
    # Generar página para redes sociales
    generate_social_page(campaign_info)
    
    # Generar página de precios
    generate_pricing_page(campaign_info)
    
    # Generar página de holders
    generate_holders_page(campaign_info)
    
    print("✅ Todas las páginas HTML generadas exitosamente")
    print("📁 Archivos creados:")
    print("   • landing_mundial_vaser.html (completa)")
    print("   • landing_mundial_simple.html (móvil)")
    print("   • redes_sociales_mundial.html (social)")
    print("   • precios_mundial.html (precios)")
    print("   • holders_mundial.html (holders)")

def generate_main_page(info):
    """Genera la página principal completa"""
    html = f"""<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>{info['title']} - Clínica Panacea</title>
    <meta name="description" content="{info['description']}. Dr. Tapia y Tapia Operate te invitan a participar en premios médicos de lujo.">
    
    <!-- Open Graph / Facebook -->
    <meta property="og:type" content="website">
    <meta property="og:url" content="https://kuchiuyas.com/mundial-vaser">
    <meta property="og:title" content="{info['title']} - Clínica Panacea">
    <meta property="og:description" content="{info['description']}. Dr. Tapia y Tapia Operate te invitan a participar en premios médicos de lujo.">
    <meta property="og:image" content="https://kuchiuyas.com/images/mundial-vaser-banner.jpg">

    <style>
        * {{ margin: 0; padding: 0; box-sizing: border-box; }}
        body {{ 
            font-family: 'Arial', sans-serif; 
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: #333;
            min-height: 100vh;
        }}
        .container {{ max-width: 1200px; margin: 0 auto; padding: 20px; }}
        .header {{ 
            text-align: center; 
            background: rgba(255, 255, 255, 0.95); 
            border-radius: 20px; 
            padding: 40px 20px; 
            margin-bottom: 30px; 
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.2);
        }}
        .header h1 {{ font-size: 3.5rem; color: #2c3e50; margin-bottom: 20px; }}
        .header .subtitle {{ font-size: 1.5rem; color: #e74c3c; margin-bottom: 30px; font-weight: bold; }}
        .main-content {{ display: grid; grid-template-columns: repeat(auto-fit, minmax(300px, 1fr)); gap: 30px; margin-bottom: 30px; }}
        .card {{ 
            background: rgba(255, 255, 255, 0.95); 
            border-radius: 15px; 
            padding: 30px; 
            box-shadow: 0 8px 25px rgba(0, 0, 0, 0.15);
            transition: transform 0.3s ease;
        }}
        .card:hover {{ transform: translateY(-5px); }}
        .card h2 {{ color: #2c3e50; margin-bottom: 20px; font-size: 1.8rem; }}
        .price {{ font-size: 2rem; font-weight: bold; color: #e74c3c; text-align: center; margin: 20px 0; }}
        .btn {{ 
            display: inline-block; 
            background: #e74c3c; 
            color: white; 
            padding: 15px 30px; 
            text-decoration: none; 
            border-radius: 50px; 
            margin: 10px; 
            font-weight: bold;
            transition: all 0.3s ease;
        }}
        .btn:hover {{ background: #c0392b; transform: translateY(-2px); }}
        .hashtags {{ text-align: center; background: rgba(255, 255, 255, 0.95); padding: 30px; border-radius: 15px; margin: 30px 0; }}
        .hashtag {{ 
            display: inline-block; 
            background: #e74c3c; 
            color: white; 
            padding: 8px 15px; 
            margin: 5px; 
            border-radius: 25px; 
            font-weight: bold;
        }}
        @media (max-width: 768px) {{
            .header h1 {{ font-size: 2.5rem; }}
            .main-content {{ grid-template-columns: 1fr; }}
        }}
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>{info['title']}</h1>
            <div class="subtitle">{info['subtitle']}</div>
            <p>{info['description']}. Dr. Tapia y el equipo de Tapia Operate te invitan a ser parte de esta celebración histórica.</p>
        </div>

        <div class="main-content">
            <div class="card">
                <h2>🎫 Sistema de Boletos</h2>
                <div class="price">{info['price']}</div>
                <ul>
                    <li>🤖 Consulta IA médica: <strong>1 boleto</strong></li>
                    <li>💬 Consulta GPT: <strong>1 boleto</strong></li>
                    <li>🎨 Consulta NFT: <strong>1 boleto</strong></li>
                    <li>🏥 Cirugía plástica: <strong>100 boletos</strong></li>
                </ul>
            </div>

            <div class="card">
                <h2>🏆 Premios Garantizados</h2>
                <ul>
                    <li>🤖 Consulta de IA médica (500 BS)</li>
                    <li>💬 Consulta GPT especializada (500 BS)</li>
                    <li>🎨 Consulta NFT médicos (500 BS)</li>
                    <li>💰 Descuento 50% en cirugía plástica</li>
                    <li>🏥 Sesión completa de cirugía plástica (50,000 BS)</li>
                    <li>🎁 Paquete completo de servicios médicos</li>
                </ul>
            </div>

            <div class="card">
                <h2>💎 Ventajas de Ser Holder</h2>
                <ul>
                    <li>💰 Descuentos exclusivos</li>
                    <li>⚡ Acceso prioritario</li>
                    <li>🎯 Doble participación</li>
                    <li>🌟 Beneficios únicos</li>
                </ul>
            </div>

            <div class="card">
                <h2>📅 Cronograma</h2>
                <ul>
                    <li>📅 <strong>Diciembre 2024:</strong> Boletos disponibles</li>
                    <li>🇧🇴 <strong>Clasificación Bolivia:</strong> Activación del sorteo</li>
                    <li>⏰ <strong>Sorteo:</strong> 48 horas después de clasificación</li>
                    <li>🎁 <strong>Entrega premios:</strong> Inmediata</li>
                </ul>
            </div>
        </div>

        <div style="text-align: center; margin: 30px 0;">
            <a href="https://wa.me/59169674560" class="btn">📱 WhatsApp</a>
            <a href="https://t.me/Dr_Lalo_bot" class="btn">💬 Telegram</a>
        </div>

        <div class="hashtags">
            <h3>🏷️ Hashtags de la Campaña</h3>
            <div>
                {' '.join([f'<span class="hashtag">{tag}</span>' for tag in info['hashtags']])}
            </div>
        </div>

        <div style="text-align: center; background: rgba(255, 255, 255, 0.95); padding: 30px; border-radius: 15px;">
            <h3>🇧🇴 ¡Vamos Bolivia! ¡Vamos Vaser! 🇧🇴</h3>
            <p>Clínica Panacea - Dr. Tapia y Tapia Operate</p>
            <p>© 2024 Panacea Icono S.A. - Todos los derechos reservados</p>
        </div>
    </div>
</body>
</html>"""
    
    with open('landing_mundial_vaser.html', 'w', encoding='utf-8') as f:
        f.write(html)

def generate_mobile_page(info):
    """Genera la página móvil simple"""
    html = f"""<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>{info['title']}</title>
    <style>
        * {{ margin: 0; padding: 0; box-sizing: border-box; }}
        body {{ 
            font-family: Arial, sans-serif; 
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            min-height: 100vh;
        }}
        .container {{ max-width: 600px; margin: 0 auto; padding: 20px; }}
        .header {{ text-align: center; margin-bottom: 30px; }}
        .header h1 {{ font-size: 2.5rem; margin-bottom: 10px; }}
        .card {{ 
            background: rgba(255,255,255,0.95); 
            color: #333; 
            padding: 25px; 
            border-radius: 15px; 
            margin-bottom: 20px;
            box-shadow: 0 5px 15px rgba(0,0,0,0.2);
        }}
        .card h2 {{ color: #e74c3c; margin-bottom: 15px; font-size: 1.5rem; }}
        .price {{ font-size: 2rem; font-weight: bold; color: #e74c3c; text-align: center; margin: 15px 0; }}
        .btn {{ 
            display: block; 
            background: #e74c3c; 
            color: white; 
            padding: 15px; 
            text-decoration: none; 
            border-radius: 10px; 
            text-align: center; 
            margin: 10px 0; 
            font-weight: bold;
        }}
        .hashtags {{ text-align: center; margin: 20px 0; }}
        .hashtag {{ 
            display: inline-block; 
            background: #e74c3c; 
            color: white; 
            padding: 5px 10px; 
            margin: 3px; 
            border-radius: 15px; 
            font-size: 0.9rem;
        }}
        ul {{ list-style: none; }}
        li {{ padding: 8px 0; border-bottom: 1px solid #eee; }}
        li:last-child {{ border-bottom: none; }}
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>{info['title']}</h1>
            <p>{info['subtitle']}</p>
            <p>{info['description']}</p>
        </div>

        <div class="card">
            <h2>🎫 Sistema de Boletos</h2>
            <div class="price">{info['price']}</div>
            <ul>
                <li>🤖 Consulta IA: 1 boleto</li>
                <li>💬 Consulta GPT: 1 boleto</li>
                <li>🎨 Consulta NFT: 1 boleto</li>
                <li>🏥 Cirugía: 100 boletos</li>
            </ul>
        </div>

        <div class="card">
            <h2>🏆 Premios Garantizados</h2>
            <ul>
                <li>🤖 Consulta IA médica (500 BS)</li>
                <li>💬 Consulta GPT especializada (500 BS)</li>
                <li>🎨 Consulta NFT médicos (500 BS)</li>
                <li>💰 Descuento 50% en cirugía</li>
                <li>🏥 Sesión completa cirugía (50,000 BS)</li>
                <li>🎁 Paquete completo servicios</li>
            </ul>
        </div>

        <a href="https://wa.me/59169674560" class="btn">📱 WhatsApp {info['contact']['whatsapp']}</a>
        <a href="https://t.me/Dr_Lalo_bot" class="btn">💬 Telegram {info['contact']['telegram']}</a>

        <div class="hashtags">
            {' '.join([f'<span class="hashtag">{tag}</span>' for tag in info['hashtags'][:5]])}
        </div>

        <div style="text-align: center; margin-top: 30px; opacity: 0.8;">
            <p>🇧🇴 ¡Vamos Bolivia! ¡Vamos Vaser! 🇧🇴</p>
            <p>© 2024 Panacea Icono S.A.</p>
        </div>
    </div>
</body>
</html>"""
    
    with open('landing_mundial_simple.html', 'w', encoding='utf-8') as f:
        f.write(html)

def generate_social_page(info):
    """Genera la página para redes sociales"""
    html = f"""<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>{info['title']}</title>
    <style>
        * {{ margin: 0; padding: 0; box-sizing: border-box; }}
        body {{ 
            font-family: Arial, sans-serif; 
            background: linear-gradient(45deg, #ff6b6b, #4ecdc4, #45b7d1, #96ceb4);
            background-size: 400% 400%;
            animation: gradient 15s ease infinite;
            color: white;
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
        }}
        @keyframes gradient {{
            0% {{ background-position: 0% 50%; }}
            50% {{ background-position: 100% 50%; }}
            100% {{ background-position: 0% 50%; }}
        }}
        .card {{ 
            background: rgba(255,255,255,0.95); 
            color: #333; 
            padding: 40px; 
            border-radius: 20px; 
            text-align: center;
            max-width: 500px;
            box-shadow: 0 20px 40px rgba(0,0,0,0.3);
            animation: float 6s ease-in-out infinite;
        }}
        @keyframes float {{
            0%, 100% {{ transform: translateY(0px); }}
            50% {{ transform: translateY(-20px); }}
        }}
        .title {{ 
            font-size: 3rem; 
            margin-bottom: 20px; 
            color: #e74c3c;
            text-shadow: 2px 2px 4px rgba(0,0,0,0.3);
        }}
        .subtitle {{ 
            font-size: 1.5rem; 
            margin-bottom: 30px; 
            color: #2c3e50;
        }}
        .price {{ 
            font-size: 2.5rem; 
            font-weight: bold; 
            color: #e74c3c; 
            margin: 20px 0;
            text-shadow: 2px 2px 4px rgba(0,0,0,0.2);
        }}
        .info {{ 
            font-size: 1.2rem; 
            margin: 15px 0; 
            color: #7f8c8d;
        }}
        .btn {{ 
            display: inline-block; 
            background: #e74c3c; 
            color: white; 
            padding: 15px 30px; 
            text-decoration: none; 
            border-radius: 50px; 
            margin: 10px; 
            font-weight: bold;
            transition: all 0.3s ease;
        }}
        .btn:hover {{ 
            background: #c0392b; 
            transform: translateY(-3px);
        }}
        .hashtags {{ 
            margin-top: 30px; 
            font-size: 1.1rem;
        }}
        .hashtag {{ 
            display: inline-block; 
            background: #e74c3c; 
            color: white; 
            padding: 8px 15px; 
            margin: 5px; 
            border-radius: 25px; 
            font-weight: bold;
        }}
        .pulse {{ animation: pulse 2s infinite; }}
        @keyframes pulse {{
            0% {{ transform: scale(1); }}
            50% {{ transform: scale(1.05); }}
            100% {{ transform: scale(1); }}
        }}
    </style>
</head>
<body>
    <div class="card">
        <div class="title">{info['title']}</div>
        <div class="subtitle">{info['subtitle']}</div>
        
        <div class="price">{info['price']}</div>
        
        <div class="info">🎫 Consultas: 1 boleto | 🏥 Cirugías: 100 boletos</div>
        <div class="info">💎 Holders: Precios especiales</div>
        <div class="info">📅 Boletos disponibles: Diciembre 2024</div>
        <div class="info">🇧🇴 Sorteo: Cuando Bolivia clasifique</div>
        
        <a href="https://wa.me/59169674560" class="btn pulse">📱 WhatsApp</a>
        <a href="https://t.me/Dr_Lalo_bot" class="btn pulse">💬 Telegram</a>
        
        <div class="hashtags">
            <span class="hashtag">#VamosAlMundialConVaser</span>
            <span class="hashtag">#DrTapia</span>
            <span class="hashtag">#BoliviaMundial2026</span>
        </div>
        
        <div style="margin-top: 20px; font-size: 1.1rem; color: #e74c3c; font-weight: bold;">
            🇧🇴 ¡Vamos Bolivia! ¡Vamos Vaser! 🇧🇴
        </div>
    </div>
</body>
</html>"""
    
    with open('redes_sociales_mundial.html', 'w', encoding='utf-8') as f:
        f.write(html)

def generate_pricing_page(info):
    """Genera página específica de precios"""
    html = f"""<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Precios - {info['title']}</title>
    <style>
        * {{ margin: 0; padding: 0; box-sizing: border-box; }}
        body {{ 
            font-family: Arial, sans-serif; 
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: #333;
            min-height: 100vh;
        }}
        .container {{ max-width: 800px; margin: 0 auto; padding: 20px; }}
        .header {{ 
            text-align: center; 
            background: rgba(255, 255, 255, 0.95); 
            border-radius: 20px; 
            padding: 40px 20px; 
            margin-bottom: 30px;
        }}
        .pricing-grid {{ 
            display: grid; 
            grid-template-columns: repeat(auto-fit, minmax(300px, 1fr)); 
            gap: 20px; 
        }}
        .pricing-card {{ 
            background: rgba(255, 255, 255, 0.95); 
            border-radius: 15px; 
            padding: 30px; 
            text-align: center;
            box-shadow: 0 8px 25px rgba(0, 0, 0, 0.15);
        }}
        .pricing-card h3 {{ color: #e74c3c; font-size: 1.5rem; margin-bottom: 20px; }}
        .price {{ font-size: 2.5rem; font-weight: bold; color: #e74c3c; margin: 20px 0; }}
        .service-list {{ list-style: none; text-align: left; }}
        .service-list li {{ padding: 10px 0; border-bottom: 1px solid #eee; }}
        .btn {{ 
            display: inline-block; 
            background: #e74c3c; 
            color: white; 
            padding: 15px 30px; 
            text-decoration: none; 
            border-radius: 50px; 
            margin: 20px 10px; 
            font-weight: bold;
        }}
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>💰 Precios - {info['title']}</h1>
            <p>Dr. Tapia y Tapia Operate - Clínica Panacea</p>
        </div>

        <div class="pricing-grid">
            <div class="pricing-card">
                <h3>🤖 Consultas de IA</h3>
                <div class="price">500 BS</div>
                <ul class="service-list">
                    <li>✅ Consulta IA médica</li>
                    <li>✅ Consulta GPT especializada</li>
                    <li>✅ Consulta NFT médicos</li>
                    <li>✅ 1 boleto por consulta</li>
                </ul>
            </div>

            <div class="pricing-card">
                <h3>🏥 Cirugías Plásticas</h3>
                <div class="price">50,000 BS</div>
                <ul class="service-list">
                    <li>✅ Rinoplastia</li>
                    <li>✅ Mamoplastia</li>
                    <li>✅ Liposucción</li>
                    <li>✅ 100 boletos por cirugía</li>
                </ul>
            </div>

            <div class="pricing-card">
                <h3>💎 Holders</h3>
                <div class="price">Especial</div>
                <ul class="service-list">
                    <li>✅ Descuentos exclusivos</li>
                    <li>✅ Acceso prioritario</li>
                    <li>✅ Doble participación</li>
                    <li>✅ Beneficios únicos</li>
                </ul>
            </div>
        </div>

        <div style="text-align: center; margin: 40px 0;">
            <a href="https://wa.me/59169674560" class="btn">📱 Reservar Cita</a>
            <a href="https://t.me/Dr_Lalo_bot" class="btn">💬 Más Información</a>
        </div>
    </div>
</body>
</html>"""
    
    with open('precios_mundial.html', 'w', encoding='utf-8') as f:
        f.write(html)

def generate_holders_page(info):
    """Genera página específica para holders"""
    html = f"""<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Holders - {info['title']}</title>
    <style>
        * {{ margin: 0; padding: 0; box-sizing: border-box; }}
        body {{ 
            font-family: Arial, sans-serif; 
            background: linear-gradient(135deg, #4facfe 0%, #00f2fe 100%);
            color: white;
            min-height: 100vh;
        }}
        .container {{ max-width: 800px; margin: 0 auto; padding: 20px; }}
        .header {{ 
            text-align: center; 
            background: rgba(255, 255, 255, 0.95); 
            color: #333;
            border-radius: 20px; 
            padding: 40px 20px; 
            margin-bottom: 30px;
        }}
        .benefits-grid {{ 
            display: grid; 
            grid-template-columns: repeat(auto-fit, minmax(300px, 1fr)); 
            gap: 20px; 
            margin-bottom: 30px;
        }}
        .benefit-card {{ 
            background: rgba(255, 255, 255, 0.95); 
            color: #333;
            border-radius: 15px; 
            padding: 30px; 
            text-align: center;
            box-shadow: 0 8px 25px rgba(0, 0, 0, 0.15);
        }}
        .benefit-card h3 {{ color: #e74c3c; font-size: 1.5rem; margin-bottom: 20px; }}
        .btn {{ 
            display: inline-block; 
            background: #e74c3c; 
            color: white; 
            padding: 15px 30px; 
            text-decoration: none; 
            border-radius: 50px; 
            margin: 20px 10px; 
            font-weight: bold;
        }}
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>💎 Holders - {info['title']}</h1>
            <p>Beneficios exclusivos para holders de nuestros tokens</p>
        </div>

        <div class="benefits-grid">
            <div class="benefit-card">
                <h3>💰 Precios Especiales</h3>
                <p>Descuentos exclusivos en todos nuestros servicios médicos</p>
            </div>

            <div class="benefit-card">
                <h3>⚡ Acceso Prioritario</h3>
                <p>Reservas prioritarias y atención preferencial</p>
            </div>

            <div class="benefit-card">
                <h3>🎯 Doble Participación</h3>
                <p>Doble participación en todos nuestros sorteos</p>
            </div>

            <div class="benefit-card">
                <h3>🌟 Servicios Exclusivos</h3>
                <p>Acceso a servicios médicos exclusivos para holders</p>
            </div>
        </div>

        <div style="text-align: center; background: rgba(255, 255, 255, 0.95); color: #333; padding: 30px; border-radius: 15px;">
            <h3>🎯 ¿Cómo Ser Holder?</h3>
            <p>1. Compra nuestros tokens</p>
            <p>2. Mantén en tu wallet</p>
            <p>3. Accede a beneficios exclusivos</p>
            <p>4. Participa en sorteos especiales</p>
            
            <a href="https://t.me/Panas_token_bot" class="btn">🪙 Comprar Tokens</a>
            <a href="https://wa.me/59169674560" class="btn">📱 Más Información</a>
        </div>
    </div>
</body>
</html>"""
    
    with open('holders_mundial.html', 'w', encoding='utf-8') as f:
        f.write(html)

if __name__ == "__main__":
    generate_html_campaign()
