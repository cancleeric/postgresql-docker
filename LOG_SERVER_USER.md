# Log Server PostgreSQL 使用者配置

## 📋 帳號資訊

### Log Server 專用帳號

**使用者名稱**: `log_server_user`
**密碼**: `logserver_pass_2024`
**資料庫**: `log_server_db`
**權限**: 完整資料庫擁有者權限

### 連接資訊

```bash
# 命令列連接
psql -h localhost -p 5432 -U log_server_user -d log_server_db

# 連接字串
postgresql://log_server_user:logserver_pass_2024@localhost:5432/log_server_db

# Docker 內連接
docker exec postgresql-server psql -U log_server_user -d log_server_db
```

## 🗄️ 資料庫結構

### 已創建的表

1. **system_logs** - 系統日誌
   - 18 個欄位
   - 6 個索引
   - 支援 JSONB 額外欄位

2. **access_logs** - 存取日誌
   - 14 個欄位
   - 4 個索引
   - 支援 IP 位址和 User Agent

3. **error_logs** - 錯誤日誌
   - 14 個欄位
   - 4 個索引
   - 支援嚴重程度和解決狀態追蹤

4. **performance_metrics** - 效能指標
   - 8 個欄位
   - 4 個索引
   - 支援自訂指標和標籤

### 查看表結構

```bash
# 列出所有表
docker exec postgresql-server psql -U log_server_user -d log_server_db -c "\dt"

# 查看特定表結構
docker exec postgresql-server psql -U log_server_user -d log_server_db -c "\d system_logs"

# 查看索引
docker exec postgresql-server psql -U log_server_user -d log_server_db -c "\di"
```

## 🔐 權限說明

### 已授予的權限

- ✅ 資料庫擁有者
- ✅ 所有表的完整權限 (SELECT, INSERT, UPDATE, DELETE)
- ✅ 所有序列的完整權限
- ✅ 創建新表的權限
- ✅ 創建索引的權限

### 驗證權限

```bash
# 查看資料庫擁有者
docker exec postgresql-server psql -U postgres -c "\l log_server_db"

# 查看表擁有者
docker exec postgresql-server psql -U log_server_user -d log_server_db -c "\dt+"

# 測試插入權限
docker exec postgresql-server psql -U log_server_user -d log_server_db -c \
  "INSERT INTO system_logs (application, environment, level, logger_name, message)
   VALUES ('test', 'dev', 'INFO', 'test.logger', 'Test message') RETURNING id;"
```

## 📊 Log Server 配置

### Docker Compose 配置

已自動更新 `/Users/yinghaowang/Work/mycode/squid/log_server/docker-compose.yml`:

```yaml
environment:
  - POSTGRES_HOST=host.docker.internal
  - POSTGRES_PORT=5432
  - POSTGRES_USER=log_server_user
  - POSTGRES_PASSWORD=logserver_pass_2024
  - POSTGRES_DATABASE=log_server_db
```

### Settings.py 預設值

已自動更新 `/Users/yinghaowang/Work/mycode/squid/log_server/app/config/settings.py`:

```python
postgres_username: str = Field(default="log_server_user", env="POSTGRES_USER")
postgres_password: str = Field(default="logserver_pass_2024", env="POSTGRES_PASSWORD")
postgres_database: str = Field(default="log_server_db", env="POSTGRES_DATABASE")
```

### 本地開發環境變數

```bash
export POSTGRES_HOST=localhost
export POSTGRES_PORT=5432
export POSTGRES_USER=log_server_user
export POSTGRES_PASSWORD=logserver_pass_2024
export POSTGRES_DATABASE=log_server_db
```

## 🧪 測試連接

### 1. 測試基本連接

```bash
docker exec postgresql-server psql -U log_server_user -d log_server_db -c "SELECT version();"
```

### 2. 測試表訪問

```bash
docker exec postgresql-server psql -U log_server_user -d log_server_db -c \
  "SELECT COUNT(*) FROM system_logs;"
```

### 3. 測試寫入權限

```bash
docker exec postgresql-server psql -U log_server_user -d log_server_db -c \
  "INSERT INTO system_logs (application, environment, level, logger_name, message, timestamp)
   VALUES ('test-app', 'development', 'INFO', 'test.logger', 'Connection test', NOW())
   RETURNING id, timestamp;"
```

### 4. 使用 Log Server 整合測試

```bash
cd /Users/yinghaowang/Work/mycode/squid/log_server

# 設定環境變數
export DATABASE_TYPE=postgresql
export POSTGRES_HOST=localhost
export POSTGRES_USER=log_server_user
export POSTGRES_PASSWORD=logserver_pass_2024
export POSTGRES_DATABASE=log_server_db

# 執行測試
python test_postgresql_integration.py
```

## 🔧 管理操作

### 查看日誌數量

```bash
docker exec postgresql-server psql -U log_server_user -d log_server_db -c \
  "SELECT
    'system_logs' as table_name, COUNT(*) as count FROM system_logs
   UNION ALL
   SELECT 'access_logs', COUNT(*) FROM access_logs
   UNION ALL
   SELECT 'error_logs', COUNT(*) FROM error_logs
   UNION ALL
   SELECT 'performance_metrics', COUNT(*) FROM performance_metrics;"
```

### 查看資料庫大小

```bash
docker exec postgresql-server psql -U log_server_user -d log_server_db -c \
  "SELECT pg_size_pretty(pg_database_size('log_server_db')) as database_size;"
```

### 查看表大小

```bash
docker exec postgresql-server psql -U log_server_user -d log_server_db -c \
  "SELECT
    tablename,
    pg_size_pretty(pg_total_relation_size(schemaname||'.'||tablename)) AS size
   FROM pg_tables
   WHERE schemaname = 'public'
   ORDER BY pg_total_relation_size(schemaname||'.'||tablename) DESC;"
```

### 清理測試資料

```bash
docker exec postgresql-server psql -U log_server_user -d log_server_db -c \
  "DELETE FROM system_logs WHERE application = 'test-app';"
```

## 🔄 重置資料庫

如果需要重置 Log Server 資料庫：

```bash
# 方法 1: 刪除並重新創建資料庫
docker exec postgresql-server psql -U postgres -c "DROP DATABASE IF EXISTS log_server_db;"
docker exec postgresql-server psql -U postgres -f /docker-entrypoint-initdb.d/02-log-server-setup.sql

# 方法 2: 清空所有表
docker exec postgresql-server psql -U log_server_user -d log_server_db -c \
  "TRUNCATE system_logs, access_logs, error_logs, performance_metrics RESTART IDENTITY;"
```

## 🔐 安全性建議

### 生產環境

如果部署到生產環境，請務必：

1. **修改密碼**:
```sql
ALTER USER log_server_user WITH PASSWORD 'your_strong_password_here';
```

2. **限制連接來源** (修改 pg_hba.conf):
```
# 僅允許特定 IP 連接
host    log_server_db    log_server_user    10.0.0.0/24    md5
```

3. **啟用 SSL 連接**:
```sql
ALTER SYSTEM SET ssl = on;
```

4. **定期備份**:
```bash
docker exec postgresql-server pg_dump -U log_server_user log_server_db > \
  backup_log_server_$(date +%Y%m%d_%H%M%S).sql
```

## 📝 pgAdmin 連接設定

在 pgAdmin (http://localhost:5050) 中添加連接：

**General 標籤**:
- Name: `Log Server Database`

**Connection 標籤**:
- Host name/address: `postgres`
- Port: `5432`
- Maintenance database: `log_server_db`
- Username: `log_server_user`
- Password: `logserver_pass_2024`
- Save password: ✅

## 📚 相關文檔

- **PostgreSQL 部署**: `/Users/yinghaowang/Work/postgresql-docker/README.md`
- **Log Server 整合**: `/Users/yinghaowang/Work/mycode/squid/log_server/POSTGRESQL_INTEGRATION.md`
- **初始化腳本**: `/Users/yinghaowang/Work/postgresql-docker/init-scripts/02-log-server-setup.sql`

---

**創建時間**: 2025-11-09
**資料庫**: PostgreSQL 16.10
**擁有者**: log_server_user
