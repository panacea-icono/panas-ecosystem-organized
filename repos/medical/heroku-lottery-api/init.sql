-- VASER Lottery API Database Schema
-- Clínica Vaser - Calle Colo 526, Sucre, Bolivia
-- Dr. Tapia Vargas - Especialista en Cirugía Plástica

-- Create database if not exists
CREATE DATABASE vaser_lottery_db;

-- Use the database
USE vaser_lottery_db;

-- Create lottery entries table
CREATE TABLE lottery_entries (
    id VARCHAR(50) PRIMARY KEY DEFAULT NEWID(),
    lottery_type VARCHAR(50) NOT NULL,
    user_id VARCHAR(255) NOT NULL,
    user_name VARCHAR(255),
    user_phone VARCHAR(50),
    lottery_number VARCHAR(20) UNIQUE NOT NULL,
    vaser_tokens INTEGER DEFAULT 0,
    token_reward INTEGER DEFAULT 0,
    entry_method VARCHAR(50) NOT NULL,
    platform VARCHAR(50) NOT NULL,
    status VARCHAR(20) DEFAULT 'active',
    win_date TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create lottery types table
CREATE TABLE lottery_types (
    id INT IDENTITY(1,1) PRIMARY KEY,
    type_key VARCHAR(50) UNIQUE NOT NULL,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    requirement VARCHAR(255),
    prize VARCHAR(255),
    draw_date VARCHAR(50),
    announcement_date VARCHAR(50),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create storage platforms table
CREATE TABLE storage_platforms (
    id INT IDENTITY(1,1) PRIMARY KEY,
    platform_key VARCHAR(50) UNIQUE NOT NULL,
    name VARCHAR(255) NOT NULL,
    api_url VARCHAR(500),
    is_enabled BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create lottery statistics table
CREATE TABLE lottery_statistics (
    id INT IDENTITY(1,1) PRIMARY KEY,
    stat_date DATE DEFAULT CURRENT_DATE,
    total_entries INTEGER DEFAULT 0,
    active_entries INTEGER DEFAULT 0,
    winners INTEGER DEFAULT 0,
    daily_entries INTEGER DEFAULT 0,
    weekly_entries INTEGER DEFAULT 0,
    monthly_entries INTEGER DEFAULT 0,
    worldcup_entries INTEGER DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create lottery winners table
CREATE TABLE IF NOT EXISTS lottery_winners (
    id INT IDENTITY(1,1) PRIMARY KEY,
    lottery_entry_id UUID REFERENCES lottery_entries(id),
    lottery_type VARCHAR(50) NOT NULL,
    user_id VARCHAR(255) NOT NULL,
    user_name VARCHAR(255),
    lottery_number VARCHAR(20) NOT NULL,
    prize VARCHAR(255) NOT NULL,
    win_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    claimed BOOLEAN DEFAULT FALSE,
    claim_date TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create lottery notifications table
CREATE TABLE IF NOT EXISTS lottery_notifications (
    id INT IDENTITY(1,1) PRIMARY KEY,
    lottery_entry_id UUID REFERENCES lottery_entries(id),
    notification_type VARCHAR(50) NOT NULL,
    message TEXT NOT NULL,
    sent_to VARCHAR(255),
    sent_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(20) DEFAULT 'sent',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Insert lottery types
INSERT INTO lottery_types (type_key, name, description, requirement, prize, draw_date, announcement_date) VALUES
('worldcup_sweepstakes', 'Sorteo Mundial VASER', 'Sorteo para viaje al Mundial si Bolivia clasifica', '1000 VASER tokens', 'Viaje al Mundial + estadía', '2024-03-15', '2024-12-01'),
('monthly_surgery', 'Sorteo Mensual Cirugía', 'Descuento del 50% en cirugía plástica', '500 VASER tokens', '50% descuento en cirugía', 'monthly', 'monthly'),
('weekly_consultation', 'Sorteo Semanal Consulta', 'Consulta gratuita con Dr. Tapia Vargas', '100 VASER tokens', 'Consulta gratuita', 'weekly', 'weekly'),
('daily_token', 'Sorteo Diario Tokens', '100 VASER tokens gratis', '50 VASER tokens', '100 VASER tokens', 'daily', 'daily')
ON CONFLICT (type_key) DO NOTHING;

-- Insert storage platforms
INSERT INTO storage_platforms (platform_key, name, api_url, is_enabled) VALUES
('heroku', 'Heroku', 'https://vaser-lottery-api.herokuapp.com', TRUE),
('github', 'GitHub', 'https://api.github.com/repos/panacea-icono/vaser-lottery', TRUE),
('huggingface', 'Hugging Face', 'https://huggingface.co/spaces/DRDELATV/vaser-lottery', TRUE)
ON CONFLICT (platform_key) DO NOTHING;

-- Create indexes for better performance
CREATE INDEX IF NOT EXISTS idx_lottery_entries_type ON lottery_entries(lottery_type);
CREATE INDEX IF NOT EXISTS idx_lottery_entries_status ON lottery_entries(status);
CREATE INDEX IF NOT EXISTS idx_lottery_entries_user_id ON lottery_entries(user_id);
CREATE INDEX IF NOT EXISTS idx_lottery_entries_number ON lottery_entries(lottery_number);
CREATE INDEX IF NOT EXISTS idx_lottery_entries_created_at ON lottery_entries(created_at);
CREATE INDEX IF NOT EXISTS idx_lottery_winners_type ON lottery_winners(lottery_type);
CREATE INDEX IF NOT EXISTS idx_lottery_winners_user_id ON lottery_winners(user_id);
CREATE INDEX IF NOT EXISTS idx_lottery_winners_win_date ON lottery_winners(win_date);
CREATE INDEX IF NOT EXISTS idx_lottery_statistics_date ON lottery_statistics(stat_date);

-- Create functions for updating timestamps
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Create triggers for automatic timestamp updates
CREATE TRIGGER update_lottery_entries_updated_at BEFORE UPDATE ON lottery_entries
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_lottery_types_updated_at BEFORE UPDATE ON lottery_types
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_storage_platforms_updated_at BEFORE UPDATE ON storage_platforms
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Create function to generate random lottery number
CREATE OR REPLACE FUNCTION generate_lottery_number()
RETURNS VARCHAR(20) AS $$
DECLARE
    random_num VARCHAR(20);
    timestamp_part VARCHAR(4);
BEGIN
    -- Get last 4 digits of timestamp
    timestamp_part := RIGHT(EXTRACT(EPOCH FROM NOW())::TEXT, 4);

    -- Generate 8-digit random number
    random_num := timestamp_part || LPAD(FLOOR(RANDOM() * 100000000)::TEXT, 8, '0');

    RETURN random_num;
END;
$$ LANGUAGE plpgsql;

-- Create function to update lottery statistics
CREATE OR REPLACE FUNCTION update_lottery_statistics()
RETURNS TRIGGER AS $$
BEGIN
    -- Update daily statistics
    INSERT INTO lottery_statistics (stat_date, total_entries, active_entries, winners)
    SELECT
        CURRENT_DATE,
        COUNT(*),
        COUNT(*) FILTER (WHERE status = 'active'),
        COUNT(*) FILTER (WHERE status = 'winner')
    FROM lottery_entries
    WHERE DATE(created_at) = CURRENT_DATE
    ON CONFLICT (stat_date) DO UPDATE SET
        total_entries = EXCLUDED.total_entries,
        active_entries = EXCLUDED.active_entries,
        winners = EXCLUDED.winners;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create trigger to update statistics when new entry is added
CREATE TRIGGER update_lottery_statistics_trigger
    AFTER INSERT ON lottery_entries
    FOR EACH ROW
    EXECUTE FUNCTION update_lottery_statistics();

-- Create function to get lottery statistics
CREATE OR REPLACE FUNCTION get_lottery_statistics()
RETURNS TABLE (
    total_entries BIGINT,
    active_entries BIGINT,
    winners BIGINT,
    daily_entries BIGINT,
    weekly_entries BIGINT,
    monthly_entries BIGINT,
    worldcup_entries BIGINT
) AS $$
BEGIN
    RETURN QUERY
    SELECT
        COUNT(*) as total_entries,
        COUNT(*) FILTER (WHERE status = 'active') as active_entries,
        COUNT(*) FILTER (WHERE status = 'winner') as winners,
        COUNT(*) FILTER (WHERE DATE(created_at) = CURRENT_DATE) as daily_entries,
        COUNT(*) FILTER (WHERE created_at >= CURRENT_DATE - INTERVAL '7 days') as weekly_entries,
        COUNT(*) FILTER (WHERE created_at >= CURRENT_DATE - INTERVAL '30 days') as monthly_entries,
        COUNT(*) FILTER (WHERE lottery_type = 'worldcup_sweepstakes') as worldcup_entries
    FROM lottery_entries;
END;
$$ LANGUAGE plpgsql;

-- Create function to get lottery entries by type
CREATE OR REPLACE FUNCTION get_lottery_entries_by_type(
    p_lottery_type VARCHAR(50),
    p_status VARCHAR(20) DEFAULT NULL,
    p_limit INTEGER DEFAULT 100,
    p_offset INTEGER DEFAULT 0
)
RETURNS TABLE (
    id UUID,
    lottery_type VARCHAR(50),
    user_id VARCHAR(255),
    user_name VARCHAR(255),
    lottery_number VARCHAR(20),
    vaser_tokens INTEGER,
    token_reward INTEGER,
    entry_method VARCHAR(50),
    platform VARCHAR(50),
    status VARCHAR(20),
    win_date TIMESTAMP,
    created_at TIMESTAMP
) AS $$
BEGIN
    RETURN QUERY
    SELECT
        le.id,
        le.lottery_type,
        le.user_id,
        le.user_name,
        le.lottery_number,
        le.vaser_tokens,
        le.token_reward,
        le.entry_method,
        le.platform,
        le.status,
        le.win_date,
        le.created_at
    FROM lottery_entries le
    WHERE le.lottery_type = p_lottery_type
    AND (p_status IS NULL OR le.status = p_status)
    ORDER BY le.created_at DESC
    LIMIT p_limit OFFSET p_offset;
END;
$$ LANGUAGE plpgsql;

-- Create function to draw lottery
CREATE OR REPLACE FUNCTION draw_lottery(p_lottery_type VARCHAR(50))
RETURNS TABLE (
    winner_id UUID,
    lottery_number VARCHAR(20),
    user_id VARCHAR(255),
    user_name VARCHAR(255),
    prize VARCHAR(255)
) AS $$
DECLARE
    winner_entry lottery_entries%ROWTYPE;
    prize_info VARCHAR(255);
BEGIN
    -- Get random active entry for the lottery type
    SELECT * INTO winner_entry
    FROM lottery_entries
    WHERE lottery_type = p_lottery_type
    AND status = 'active'
    ORDER BY RANDOM()
    LIMIT 1;

    IF winner_entry.id IS NULL THEN
        RETURN;
    END IF;

    -- Update winner status
    UPDATE lottery_entries
    SET status = 'winner', win_date = CURRENT_TIMESTAMP, updated_at = CURRENT_TIMESTAMP
    WHERE id = winner_entry.id;

    -- Get prize information
    SELECT lt.prize INTO prize_info
    FROM lottery_types lt
    WHERE lt.type_key = p_lottery_type;

    -- Insert into winners table
    INSERT INTO lottery_winners (lottery_entry_id, lottery_type, user_id, user_name, lottery_number, prize)
    VALUES (winner_entry.id, p_lottery_type, winner_entry.user_id, winner_entry.user_name, winner_entry.lottery_number, prize_info);

    -- Return winner information
    RETURN QUERY
    SELECT
        winner_entry.id,
        winner_entry.lottery_number,
        winner_entry.user_id,
        winner_entry.user_name,
        prize_info;
END;
$$ LANGUAGE plpgsql;

-- Insert sample lottery entries for testing
INSERT INTO lottery_entries (lottery_type, user_id, user_name, user_phone, lottery_number, vaser_tokens, token_reward, entry_method, platform, status) VALUES
('daily_token', '123456789', 'Usuario Prueba', '+59169674560', generate_lottery_number(), 1000, 50, 'vaser_token_holder', 'heroku', 'active'),
('weekly_consultation', '987654321', 'Paciente Test', '+59177122210', generate_lottery_number(), 500, 100, 'vaser_token_partial', 'github', 'active'),
('monthly_surgery', '456789123', 'Cliente Demo', '+59176123237', generate_lottery_number(), 1000, 500, 'vaser_token_holder', 'huggingface', 'active'),
('worldcup_sweepstakes', '789123456', 'Fan Mundial', '+59169674560', generate_lottery_number(), 1000, 1000, 'vaser_token_holder', 'heroku', 'active');

-- Grant permissions
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO postgres;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO postgres;
GRANT ALL PRIVILEGES ON ALL FUNCTIONS IN SCHEMA public TO postgres;

-- Create view for lottery dashboard
CREATE OR REPLACE VIEW lottery_dashboard AS
SELECT
    lt.name as lottery_name,
    lt.description,
    lt.prize,
    COUNT(le.id) as total_entries,
    COUNT(le.id) FILTER (WHERE le.status = 'active') as active_entries,
    COUNT(le.id) FILTER (WHERE le.status = 'winner') as winners,
    COUNT(le.id) FILTER (WHERE DATE(le.created_at) = CURRENT_DATE) as today_entries
FROM lottery_types lt
LEFT JOIN lottery_entries le ON lt.type_key = le.lottery_type
WHERE lt.is_active = TRUE
GROUP BY lt.type_key, lt.name, lt.description, lt.prize
ORDER BY total_entries DESC;

-- Create view for recent winners
CREATE OR REPLACE VIEW recent_winners AS
SELECT
    lw.lottery_type,
    lw.user_name,
    lw.lottery_number,
    lw.prize,
    lw.win_date,
    lw.claimed
FROM lottery_winners lw
ORDER BY lw.win_date DESC
LIMIT 10;

COMMIT;
