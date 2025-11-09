-- Log Server 專用資料庫設定
-- 創建使用者、資料庫和授權

-- 創建 Log Server 專用使用者
CREATE USER log_server_user WITH PASSWORD 'logserver_pass_2024';

-- 創建 Log Server 專用資料庫
CREATE DATABASE log_server_db
    WITH
    OWNER = log_server_user
    ENCODING = 'UTF8'
    LC_COLLATE = 'en_US.utf8'
    LC_CTYPE = 'en_US.utf8'
    TEMPLATE = template0;

-- 連接到 log_server_db
\c log_server_db

-- 設定時區為 UTC
SET timezone = 'UTC';

-- 創建擴展
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- 系統日誌表
CREATE TABLE IF NOT EXISTS system_logs (
    id BIGSERIAL PRIMARY KEY,
    timestamp TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    log_id VARCHAR(255),
    application VARCHAR(100) NOT NULL,
    environment VARCHAR(50) NOT NULL,
    level VARCHAR(20) NOT NULL,
    logger_name VARCHAR(255) NOT NULL,
    message TEXT NOT NULL,
    exception TEXT DEFAULT '',
    stack_trace TEXT DEFAULT '',
    host VARCHAR(255) DEFAULT '',
    process_id INTEGER DEFAULT 0,
    thread_id BIGINT DEFAULT 0,
    user_id VARCHAR(255) DEFAULT '',
    session_id VARCHAR(255) DEFAULT '',
    request_id VARCHAR(255) DEFAULT '',
    trace_id VARCHAR(255) DEFAULT '',
    span_id VARCHAR(255) DEFAULT '',
    extra_fields JSONB DEFAULT '{}'::jsonb,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 存取日誌表
CREATE TABLE IF NOT EXISTS access_logs (
    id BIGSERIAL PRIMARY KEY,
    timestamp TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    application VARCHAR(100) NOT NULL,
    method VARCHAR(20) NOT NULL,
    url TEXT NOT NULL,
    status_code SMALLINT NOT NULL,
    response_time_ms INTEGER NOT NULL,
    request_size BIGINT DEFAULT 0,
    response_size BIGINT DEFAULT 0,
    ip_address INET NOT NULL,
    user_agent TEXT DEFAULT '',
    referer TEXT DEFAULT '',
    user_id VARCHAR(255) DEFAULT '',
    session_id VARCHAR(255) DEFAULT '',
    request_id VARCHAR(255) DEFAULT '',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 錯誤日誌表
CREATE TABLE IF NOT EXISTS error_logs (
    id BIGSERIAL PRIMARY KEY,
    timestamp TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    application VARCHAR(100) NOT NULL,
    environment VARCHAR(50) NOT NULL,
    error_type VARCHAR(100) NOT NULL,
    error_code VARCHAR(100) DEFAULT '',
    error_message TEXT NOT NULL,
    stack_trace TEXT DEFAULT '',
    context JSONB DEFAULT '{}'::jsonb,
    severity VARCHAR(20) DEFAULT 'medium',
    user_id VARCHAR(255) DEFAULT '',
    request_id VARCHAR(255) DEFAULT '',
    affected_records INTEGER DEFAULT 0,
    resolution_status VARCHAR(50) DEFAULT 'open',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 效能指標表
CREATE TABLE IF NOT EXISTS performance_metrics (
    id BIGSERIAL PRIMARY KEY,
    timestamp TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    application VARCHAR(100) NOT NULL,
    metric_name VARCHAR(255) NOT NULL,
    metric_value DOUBLE PRECISION NOT NULL,
    metric_unit VARCHAR(50) NOT NULL,
    tags JSONB DEFAULT '{}'::jsonb,
    host VARCHAR(255) DEFAULT '',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 創建索引
-- system_logs 索引
CREATE INDEX IF NOT EXISTS idx_system_logs_timestamp ON system_logs(timestamp DESC);
CREATE INDEX IF NOT EXISTS idx_system_logs_application ON system_logs(application);
CREATE INDEX IF NOT EXISTS idx_system_logs_level ON system_logs(level);
CREATE INDEX IF NOT EXISTS idx_system_logs_log_id ON system_logs(log_id);
CREATE INDEX IF NOT EXISTS idx_system_logs_trace_id ON system_logs(trace_id);
CREATE INDEX IF NOT EXISTS idx_system_logs_app_level_time ON system_logs(application, level, timestamp DESC);

-- access_logs 索引
CREATE INDEX IF NOT EXISTS idx_access_logs_timestamp ON access_logs(timestamp DESC);
CREATE INDEX IF NOT EXISTS idx_access_logs_application ON access_logs(application);
CREATE INDEX IF NOT EXISTS idx_access_logs_status_code ON access_logs(status_code);
CREATE INDEX IF NOT EXISTS idx_access_logs_app_status_time ON access_logs(application, status_code, timestamp DESC);

-- error_logs 索引
CREATE INDEX IF NOT EXISTS idx_error_logs_timestamp ON error_logs(timestamp DESC);
CREATE INDEX IF NOT EXISTS idx_error_logs_application ON error_logs(application);
CREATE INDEX IF NOT EXISTS idx_error_logs_severity ON error_logs(severity);
CREATE INDEX IF NOT EXISTS idx_error_logs_app_severity_time ON error_logs(application, severity, timestamp DESC);

-- performance_metrics 索引
CREATE INDEX IF NOT EXISTS idx_perf_metrics_timestamp ON performance_metrics(timestamp DESC);
CREATE INDEX IF NOT EXISTS idx_perf_metrics_application ON performance_metrics(application);
CREATE INDEX IF NOT EXISTS idx_perf_metrics_metric_name ON performance_metrics(metric_name);
CREATE INDEX IF NOT EXISTS idx_perf_metrics_app_metric_time ON performance_metrics(application, metric_name, timestamp DESC);

-- 授權給 log_server_user
ALTER TABLE system_logs OWNER TO log_server_user;
ALTER TABLE access_logs OWNER TO log_server_user;
ALTER TABLE error_logs OWNER TO log_server_user;
ALTER TABLE performance_metrics OWNER TO log_server_user;

-- 授予所有權限
GRANT ALL PRIVILEGES ON DATABASE log_server_db TO log_server_user;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO log_server_user;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO log_server_user;

-- 設定預設權限（針對未來創建的物件）
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON TABLES TO log_server_user;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON SEQUENCES TO log_server_user;

-- 輸出初始化完成訊息
DO $$
BEGIN
    RAISE NOTICE '========================================';
    RAISE NOTICE 'Log Server PostgreSQL 設定完成';
    RAISE NOTICE '========================================';
    RAISE NOTICE '資料庫: log_server_db';
    RAISE NOTICE '使用者: log_server_user';
    RAISE NOTICE '密碼: logserver_pass_2024';
    RAISE NOTICE '========================================';
    RAISE NOTICE '已創建表:';
    RAISE NOTICE '  - system_logs (系統日誌)';
    RAISE NOTICE '  - access_logs (存取日誌)';
    RAISE NOTICE '  - error_logs (錯誤日誌)';
    RAISE NOTICE '  - performance_metrics (效能指標)';
    RAISE NOTICE '已創建所有必要的索引';
    RAISE NOTICE '========================================';
END $$;
