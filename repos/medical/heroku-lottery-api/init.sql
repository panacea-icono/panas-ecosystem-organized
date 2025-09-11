-- VASER Lottery API Database Schema
-- Compatible with SQL Server
-- Clínica Vaser - Calle Colo 526, Sucre, Bolivia
-- Dr. Tapia Vargas - Especialista en Cirugía Plástica

-- Create database
CREATE DATABASE vaser_lottery_db;
GO

-- Use the database
USE vaser_lottery_db;
GO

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
    win_date DATETIME2,
    created_at DATETIME2 DEFAULT GETDATE(),
    updated_at DATETIME2 DEFAULT GETDATE()
);
GO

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
    is_active BIT DEFAULT 1,
    created_at DATETIME2 DEFAULT GETDATE(),
    updated_at DATETIME2 DEFAULT GETDATE()
);
GO

-- Create storage platforms table
CREATE TABLE storage_platforms (
    id INT IDENTITY(1,1) PRIMARY KEY,
    platform_key VARCHAR(50) UNIQUE NOT NULL,
    name VARCHAR(255) NOT NULL,
    api_url VARCHAR(500),
    is_enabled BIT DEFAULT 1,
    created_at DATETIME2 DEFAULT GETDATE(),
    updated_at DATETIME2 DEFAULT GETDATE()
);
GO

-- Create lottery statistics table
CREATE TABLE lottery_statistics (
    id INT IDENTITY(1,1) PRIMARY KEY,
    stat_date DATE DEFAULT CAST(GETDATE() AS DATE),
    total_entries INTEGER DEFAULT 0,
    active_entries INTEGER DEFAULT 0,
    winners INTEGER DEFAULT 0,
    daily_entries INTEGER DEFAULT 0,
    weekly_entries INTEGER DEFAULT 0,
    monthly_entries INTEGER DEFAULT 0,
    worldcup_entries INTEGER DEFAULT 0,
    created_at DATETIME2 DEFAULT GETDATE()
);
GO

-- Create lottery winners table
CREATE TABLE lottery_winners (
    id INT IDENTITY(1,1) PRIMARY KEY,
    lottery_entry_id VARCHAR(50),
    lottery_type VARCHAR(50) NOT NULL,
    user_id VARCHAR(255) NOT NULL,
    user_name VARCHAR(255),
    lottery_number VARCHAR(20) NOT NULL,
    prize VARCHAR(255) NOT NULL,
    win_date DATETIME2 DEFAULT GETDATE(),
    claimed BIT DEFAULT 0,
    claim_date DATETIME2,
    created_at DATETIME2 DEFAULT GETDATE()
);
GO

-- Create lottery notifications table
CREATE TABLE lottery_notifications (
    id INT IDENTITY(1,1) PRIMARY KEY,
    lottery_entry_id VARCHAR(50),
    notification_type VARCHAR(50) NOT NULL,
    message TEXT,
    sent_to VARCHAR(255),
    sent_at DATETIME2 DEFAULT GETDATE(),
    status VARCHAR(20) DEFAULT 'sent',
    created_at DATETIME2 DEFAULT GETDATE()
);
GO

-- Insert lottery types
INSERT INTO lottery_types (type_key, name, description, requirement, prize, draw_date, announcement_date) VALUES
('worldcup_sweepstakes', 'Sorteo Mundial VASER', 'Sorteo para viaje al Mundial si Bolivia clasifica', '1000 VASER tokens', 'Viaje al Mundial + estadía', '2024-03-15', '2024-12-01'),
('monthly_surgery', 'Sorteo Mensual Cirugía', 'Descuento del 50% en cirugía plástica', '500 VASER tokens', '50% descuento en cirugía', 'monthly', 'monthly'),
('weekly_consultation', 'Sorteo Semanal Consulta', 'Consulta gratuita con Dr. Tapia Vargas', '100 VASER tokens', 'Consulta gratuita', 'weekly', 'weekly'),
('daily_token', 'Sorteo Diario Tokens', '100 VASER tokens gratis', '50 VASER tokens', '100 VASER tokens', 'daily', 'daily');
GO

-- Insert storage platforms
INSERT INTO storage_platforms (platform_key, name, api_url, is_enabled) VALUES
('heroku', 'Heroku', 'https://vaser-lottery-api.herokuapp.com', 1),
('github', 'GitHub', 'https://api.github.com/repos/panacea-icono/vaser-lottery', 1),
('huggingface', 'Hugging Face', 'https://huggingface.co/spaces/DRDELATV/vaser-lottery', 1);
GO

-- Create indexes for better performance
CREATE INDEX idx_lottery_entries_type ON lottery_entries(lottery_type);
CREATE INDEX idx_lottery_entries_status ON lottery_entries(status);
CREATE INDEX idx_lottery_entries_user_id ON lottery_entries(user_id);
CREATE INDEX idx_lottery_entries_number ON lottery_entries(lottery_number);
CREATE INDEX idx_lottery_entries_created_at ON lottery_entries(created_at);
CREATE INDEX idx_lottery_winners_type ON lottery_winners(lottery_type);
CREATE INDEX idx_lottery_winners_user_id ON lottery_winners(user_id);
CREATE INDEX idx_lottery_winners_win_date ON lottery_winners(win_date);
CREATE INDEX idx_lottery_statistics_date ON lottery_statistics(stat_date);
GO

-- Create stored procedure to generate lottery number
CREATE PROCEDURE generate_lottery_number
AS
BEGIN
    DECLARE @random_num VARCHAR(20);
    DECLARE @timestamp_part VARCHAR(4);

    -- Get last 4 digits of timestamp
    SET @timestamp_part = RIGHT(CAST(DATEDIFF(SECOND, '1970-01-01', GETDATE()) AS VARCHAR), 4);

    -- Generate 8-digit random number
    SET @random_num = @timestamp_part + RIGHT('00000000' + CAST(ABS(CHECKSUM(NEWID())) % 100000000 AS VARCHAR), 8);

    SELECT @random_num AS lottery_number;
END;
GO

-- Create stored procedure to get lottery statistics
CREATE PROCEDURE get_lottery_statistics
AS
BEGIN
    SELECT
        COUNT(*) as total_entries,
        SUM(CASE WHEN status = 'active' THEN 1 ELSE 0 END) as active_entries,
        SUM(CASE WHEN status = 'winner' THEN 1 ELSE 0 END) as winners,
        SUM(CASE WHEN CAST(created_at AS DATE) = CAST(GETDATE() AS DATE) THEN 1 ELSE 0 END) as daily_entries,
        SUM(CASE WHEN created_at >= DATEADD(DAY, -7, GETDATE()) THEN 1 ELSE 0 END) as weekly_entries,
        SUM(CASE WHEN created_at >= DATEADD(DAY, -30, GETDATE()) THEN 1 ELSE 0 END) as monthly_entries,
        SUM(CASE WHEN lottery_type = 'worldcup_sweepstakes' THEN 1 ELSE 0 END) as worldcup_entries
    FROM lottery_entries;
END;
GO

-- Create stored procedure to get lottery entries by type
CREATE PROCEDURE get_lottery_entries_by_type
    @p_lottery_type VARCHAR(50),
    @p_status VARCHAR(20) = NULL,
    @p_limit INTEGER = 100,
    @p_offset INTEGER = 0
AS
BEGIN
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
    WHERE le.lottery_type = @p_lottery_type
    AND (@p_status IS NULL OR le.status = @p_status)
    ORDER BY le.created_at DESC
    OFFSET @p_offset ROWS
    FETCH NEXT @p_limit ROWS ONLY;
END;
GO

-- Create stored procedure to draw lottery
CREATE PROCEDURE draw_lottery
    @p_lottery_type VARCHAR(50)
AS
BEGIN
    DECLARE @winner_id VARCHAR(50);
    DECLARE @lottery_number VARCHAR(20);
    DECLARE @user_id VARCHAR(255);
    DECLARE @user_name VARCHAR(255);
    DECLARE @prize_info VARCHAR(255);

    -- Get random active entry for the lottery type
    SELECT TOP 1
        @winner_id = id,
        @lottery_number = lottery_number,
        @user_id = user_id,
        @user_name = user_name
    FROM lottery_entries
    WHERE lottery_type = @p_lottery_type
    AND status = 'active'
    ORDER BY NEWID();

    IF @winner_id IS NOT NULL
    BEGIN
        -- Update winner status
        UPDATE lottery_entries
        SET status = 'winner', win_date = GETDATE(), updated_at = GETDATE()
        WHERE id = @winner_id;

        -- Get prize information
        SELECT @prize_info = prize
        FROM lottery_types
        WHERE type_key = @p_lottery_type;

        -- Insert into winners table
        INSERT INTO lottery_winners (lottery_entry_id, lottery_type, user_id, user_name, lottery_number, prize)
        VALUES (@winner_id, @p_lottery_type, @user_id, @user_name, @lottery_number, @prize_info);

        -- Return winner information
        SELECT
            @winner_id AS winner_id,
            @lottery_number AS lottery_number,
            @user_id AS user_id,
            @user_name AS user_name,
            @prize_info AS prize;
    END
END;
GO

-- Insert sample lottery entries for testing
INSERT INTO lottery_entries (lottery_type, user_id, user_name, user_phone, lottery_number, vaser_tokens, token_reward, entry_method, platform, status) VALUES
('daily_token', '123456789', 'Usuario Prueba', '+59169674560', 'VASER-12345678-0001', 1000, 50, 'vaser_token_holder', 'heroku', 'active'),
('weekly_consultation', '987654321', 'Paciente Test', '+59177122210', 'VASER-12345678-0002', 500, 100, 'vaser_token_partial', 'github', 'active'),
('monthly_surgery', '456789123', 'Cliente Demo', '+59176123237', 'VASER-12345678-0003', 1000, 500, 'vaser_token_holder', 'huggingface', 'active'),
('worldcup_sweepstakes', '789123456', 'Fan Mundial', '+59169674560', 'VASER-12345678-0004', 1000, 1000, 'vaser_token_holder', 'heroku', 'active');
GO

-- Create view for lottery dashboard
CREATE VIEW lottery_dashboard AS
SELECT
    lt.name as lottery_name,
    lt.description,
    lt.prize,
    COUNT(le.id) as total_entries,
    SUM(CASE WHEN le.status = 'active' THEN 1 ELSE 0 END) as active_entries,
    SUM(CASE WHEN le.status = 'winner' THEN 1 ELSE 0 END) as winners,
    SUM(CASE WHEN CAST(le.created_at AS DATE) = CAST(GETDATE() AS DATE) THEN 1 ELSE 0 END) as today_entries
FROM lottery_types lt
LEFT JOIN lottery_entries le ON lt.type_key = le.lottery_type
WHERE lt.is_active = 1
GROUP BY lt.type_key, lt.name, lt.description, lt.prize;
GO

-- Create view for recent winners
CREATE VIEW recent_winners AS
SELECT TOP 10
    lw.lottery_type,
    lw.user_name,
    lw.lottery_number,
    lw.prize,
    lw.win_date,
    lw.claimed
FROM lottery_winners lw
ORDER BY lw.win_date DESC;
GO
