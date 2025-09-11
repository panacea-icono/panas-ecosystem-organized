-- VASER GPT API Database Schema
-- Clínica Vaser - Calle Colo 526, Sucre, Bolivia
-- Dr. Tapia Vargas - Especialista en Cirugía Plástica

-- Create database if not exists
CREATE DATABASE IF NOT EXISTS vaser_gpt_db;

-- Use the database
\c vaser_gpt_db;

-- Create users table
CREATE TABLE IF NOT EXISTS users (
    id SERIAL PRIMARY KEY,
    telegram_user_id BIGINT UNIQUE NOT NULL,
    username VARCHAR(255),
    first_name VARCHAR(255),
    last_name VARCHAR(255),
    language_code VARCHAR(10) DEFAULT 'es',
    is_bot BOOLEAN DEFAULT FALSE,
    is_premium BOOLEAN DEFAULT FALSE,
    vaser_tokens INTEGER DEFAULT 0,
    total_consultations INTEGER DEFAULT 0,
    total_simulations INTEGER DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create consultations table
CREATE TABLE IF NOT EXISTS consultations (
    id SERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL,
    chat_id BIGINT NOT NULL,
    question TEXT NOT NULL,
    specialization VARCHAR(100) DEFAULT 'general',
    medical_history TEXT,
    response TEXT,
    status VARCHAR(50) DEFAULT 'pending',
    tokens_used INTEGER DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(telegram_user_id) ON DELETE CASCADE
);

-- Create simulations table
CREATE TABLE IF NOT EXISTS simulations (
    id SERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL,
    chat_id BIGINT NOT NULL,
    simulation_type VARCHAR(100) NOT NULL,
    simulation_data JSONB,
    tokens_used INTEGER DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(telegram_user_id) ON DELETE CASCADE
);

-- Create medical knowledge table
CREATE TABLE IF NOT EXISTS medical_knowledge (
    id SERIAL PRIMARY KEY,
    specialization VARCHAR(100) NOT NULL,
    topic VARCHAR(255) NOT NULL,
    content TEXT NOT NULL,
    source VARCHAR(255) DEFAULT 'gpt_integration',
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create token transactions table
CREATE TABLE IF NOT EXISTS token_transactions (
    id SERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL,
    transaction_type VARCHAR(50) NOT NULL,
    amount INTEGER NOT NULL,
    description TEXT,
    reference_id VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(telegram_user_id) ON DELETE CASCADE
);

-- Create bot settings table
CREATE TABLE IF NOT EXISTS bot_settings (
    id SERIAL PRIMARY KEY,
    setting_key VARCHAR(100) UNIQUE NOT NULL,
    setting_value TEXT NOT NULL,
    description TEXT,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Insert default bot settings
INSERT INTO bot_settings (setting_key, setting_value, description) VALUES
('clinic_name', 'Clínica Vaser', 'Nombre de la clínica'),
('clinic_address', 'Calle Colo 526, Sucre, Bolivia', 'Dirección de la clínica'),
('clinic_doctor', 'Dr. Tapia Vargas', 'Nombre del doctor especialista'),
('clinic_specialty', 'Cirugía Plástica', 'Especialidad de la clínica'),
('clinic_website', 'https://drtapiavargas.com', 'Sitio web de la clínica'),
('accommodation_website', 'https://bomgo.club', 'Sitio web de alojamiento'),
('token_symbol', 'VASER', 'Símbolo del token'),
('token_website', 'https://token.drtapiavargas.com', 'Sitio web del token'),
('openai_model', 'gpt-4', 'Modelo de OpenAI a usar'),
('max_tokens', '2000', 'Máximo de tokens por respuesta'),
('temperature', '0.7', 'Temperatura para generación de texto'),
('rate_limit_points', '10', 'Puntos de rate limiting'),
('rate_limit_duration', '60', 'Duración del rate limiting en segundos'),
('telegram_webhook_url', 'https://vaser-gpt-api.herokuapp.com/webhook/telegram', 'URL del webhook de Telegram'),
('github_webhook_url', 'https://vaser-gpt-api.herokuapp.com/webhook/github', 'URL del webhook de GitHub')
ON CONFLICT (setting_key) DO NOTHING;

-- Insert medical knowledge data
INSERT INTO medical_knowledge (specialization, topic, content) VALUES
('plastic_surgery', 'Rinoplastia', 'La rinoplastia es un procedimiento quirúrgico para mejorar la forma y función de la nariz. Incluye evaluación pre-operatoria, planificación 3D, anestesia, incisión, remodelado del cartílago, cierre y seguimiento post-operatorio.'),
('plastic_surgery', 'Aumento de Senos', 'El aumento de senos utiliza implantes para mejorar el volumen y forma del busto. Procedimiento incluye consulta inicial, selección de implantes, anestesia general, incisión, creación de bolsillo, colocación del implante y cierre.'),
('plastic_surgery', 'Liposucción', 'La liposucción elimina grasa localizada mediante aspiración. Técnica incluye evaluación de áreas, marcado pre-operatorio, anestesia tumescente, incisión, aspiración con cánula y contorneado.'),
('plastic_surgery', 'Lifting Facial', 'El lifting facial rejuvenece el rostro eliminando arrugas y flacidez. Procedimiento incluye evaluación facial, planificación de incisiones, anestesia, incisión, elevación de piel, reposicionamiento muscular y cierre.'),
('medical_education', 'Anatomía Facial', 'La anatomía facial incluye músculos, nervios, vasos sanguíneos y estructuras óseas. Conocimiento esencial para cirugías plásticas faciales seguras y efectivas.'),
('medical_education', 'Fisiología de la Piel', 'La piel tiene tres capas: epidermis, dermis e hipodermis. Cada capa tiene funciones específicas en protección, sensación, termorregulación y apariencia estética.'),
('surgical_simulation', 'Simulación VR', 'La simulación de realidad virtual permite practicar procedimientos quirúrgicos de forma segura. Incluye modelado 3D, interacción háptica y feedback en tiempo real.'),
('surgical_simulation', 'Modelado 3D', 'El modelado 3D permite visualizar resultados quirúrgicos antes del procedimiento. Utiliza escaneo facial, software especializado y impresión 3D de modelos.'),
('patient_consultation', 'Evaluación Pre-operatoria', 'La evaluación pre-operatoria incluye historia médica, examen físico, estudios de laboratorio, evaluación psicológica y planificación quirúrgica detallada.'),
('patient_consultation', 'Cuidados Post-operatorios', 'Los cuidados post-operatorios incluyen medicación, vendajes, seguimiento de heridas, restricciones de actividad y citas de control regulares.'),
('token_economics', 'VASER Token', 'VASER Token es un token médico NFT que permite acceso a servicios de Clínica Vaser, simulaciones quirúrgicas, consultas médicas y educación especializada.'),
('token_economics', 'Descuentos Médicos', 'Los holders de VASER Token reciben descuentos en consultas, cirugías, simulaciones y servicios de alojamiento en bomgo.club.');

-- Create indexes for better performance
CREATE INDEX IF NOT EXISTS idx_users_telegram_id ON users(telegram_user_id);
CREATE INDEX IF NOT EXISTS idx_consultations_user_id ON consultations(user_id);
CREATE INDEX IF NOT EXISTS idx_consultations_status ON consultations(status);
CREATE INDEX IF NOT EXISTS idx_consultations_created_at ON consultations(created_at);
CREATE INDEX IF NOT EXISTS idx_simulations_user_id ON simulations(user_id);
CREATE INDEX IF NOT EXISTS idx_simulations_type ON simulations(simulation_type);
CREATE INDEX IF NOT EXISTS idx_medical_knowledge_specialization ON medical_knowledge(specialization);
CREATE INDEX IF NOT EXISTS idx_token_transactions_user_id ON token_transactions(user_id);
CREATE INDEX IF NOT EXISTS idx_token_transactions_type ON token_transactions(transaction_type);

-- Create functions for updating timestamps
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Create triggers for automatic timestamp updates
CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_consultations_updated_at BEFORE UPDATE ON consultations
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_medical_knowledge_updated_at BEFORE UPDATE ON medical_knowledge
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_bot_settings_updated_at BEFORE UPDATE ON bot_settings
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Insert sample user for testing
INSERT INTO users (telegram_user_id, username, first_name, last_name, language_code, vaser_tokens) VALUES
(123456789, 'test_user', 'Usuario', 'Prueba', 'es', 1000)
ON CONFLICT (telegram_user_id) DO NOTHING;

-- Insert sample consultation for testing
INSERT INTO consultations (user_id, chat_id, question, specialization, response, status, tokens_used) VALUES
(123456789, 123456789, '¿Cuáles son los riesgos de la rinoplastia?', 'plastic_surgery', 'Los riesgos de la rinoplastia incluyen sangrado, infección, asimetría, dificultad respiratoria y cicatrización anormal. Es importante seguir las indicaciones post-operatorias del Dr. Tapia Vargas.', 'completed', 50)
ON CONFLICT DO NOTHING;

-- Insert sample simulation for testing
INSERT INTO simulations (user_id, chat_id, simulation_type, simulation_data, tokens_used) VALUES
(123456789, 123456789, 'rhinoplasty', '{"steps": ["Evaluación pre-operatoria", "Planificación 3D", "Anestesia", "Incisión", "Remodelado", "Cierre"], "risks": ["Sangrado", "Infección", "Asimetría"], "results": ["Mejora estética", "Mejor función respiratoria"]}', 25)
ON CONFLICT DO NOTHING;

-- Grant permissions
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO postgres;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO postgres;
GRANT ALL PRIVILEGES ON ALL FUNCTIONS IN SCHEMA public TO postgres;

-- Create view for user statistics
CREATE OR REPLACE VIEW user_statistics AS
SELECT
    u.telegram_user_id,
    u.username,
    u.first_name,
    u.last_name,
    u.vaser_tokens,
    u.total_consultations,
    u.total_simulations,
    COUNT(c.id) as actual_consultations,
    COUNT(s.id) as actual_simulations,
    COALESCE(SUM(c.tokens_used), 0) as total_tokens_used_consultations,
    COALESCE(SUM(s.tokens_used), 0) as total_tokens_used_simulations,
    u.created_at
FROM users u
LEFT JOIN consultations c ON u.telegram_user_id = c.user_id
LEFT JOIN simulations s ON u.telegram_user_id = s.user_id
GROUP BY u.telegram_user_id, u.username, u.first_name, u.last_name, u.vaser_tokens, u.total_consultations, u.total_simulations, u.created_at;

-- Create view for consultation statistics
CREATE OR REPLACE VIEW consultation_statistics AS
SELECT
    specialization,
    status,
    COUNT(*) as count,
    AVG(tokens_used) as avg_tokens_used,
    MIN(created_at) as first_consultation,
    MAX(created_at) as last_consultation
FROM consultations
GROUP BY specialization, status;

-- Create view for simulation statistics
CREATE OR REPLACE VIEW simulation_statistics AS
SELECT
    simulation_type,
    COUNT(*) as count,
    AVG(tokens_used) as avg_tokens_used,
    MIN(created_at) as first_simulation,
    MAX(created_at) as last_simulation
FROM simulations
GROUP BY simulation_type;

COMMIT;
