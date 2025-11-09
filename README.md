# PostgreSQL Docker 部署指南

這是一個完整的 PostgreSQL Docker 部署配置，包含 PostgreSQL 資料庫和 pgAdmin 網頁管理界面。

> **Squid 系統整合**: 本 PostgreSQL 服務是 Squid 系統的獨立基礎設施，遵循 [Squid Docker 統一規範](https://github.com/your-org/squid/config/docker_standards.py)。

## 📋 目錄結構

```
postgresql-docker/
├── docker-compose.yml          # Docker Compose 配置文件
├── .env                        # 環境變數配置
├── init-scripts/              # 資料庫初始化腳本
│   └── 01-init.sql           # 初始化 SQL 腳本
└── README.md                  # 說明文件
```

## 🚀 快速開始

### 1. 啟動服務

```bash
# 進入專案目錄
cd /Users/yinghaowang/Work/postgresql-docker

# 啟動 PostgreSQL 和 pgAdmin
docker-compose up -d

# 查看容器狀態
docker-compose ps

# 查看日誌
docker-compose logs -f postgres
```

### 2. 停止服務

```bash
# 停止服務
docker-compose stop

# 停止並刪除容器
docker-compose down

# 停止並刪除容器及資料卷（⚠️ 會刪除所有資料）
docker-compose down -v
```

## 📊 服務資訊

### PostgreSQL 資料庫

- **容器名稱**: `postgresql-server` (遵循 Squid Docker 標準)
- **版本**: PostgreSQL 16 (Alpine)
- **映像**: `postgres:16-alpine`
- **端口**: `5432`
- **資料庫名稱**: `myapp` (預設)
- **使用者名稱**: `postgres`
- **密碼**: `postgres123`
- **資料位置**: `/Users/yinghaowang/Work/postgresql-docker/data/postgres/` (完整路徑)
- **網路**: `postgresql_network` (172.26.0.0/16)

### Squid 系統專用資料庫

本 PostgreSQL 實例還包含以下 Squid 服務專用資料庫：

| 服務 | 資料庫 | 使用者 | 用途 |
|------|--------|--------|------|
| **Log Server** | `log_server_db` | `log_server_user` | 日誌存儲和查詢 |

**Log Server 連接資訊**:
- Host (容器內): `host.docker.internal`
- Port: `5432`
- Database: `log_server_db`
- User: `log_server_user`
- Password: `logserver_pass_2024`
- 連接字串: `postgresql://log_server_user:logserver_pass_2024@host.docker.internal:5432/log_server_db`

### 初始化腳本

系統自動執行的初始化腳本（按順序）：
- `01-init.sql` - 創建 users 表和插入測試資料
- `02-log-server-setup.sql` - Log Server 專用資料庫和表結構

### 連接資訊

**命令列連接**:
```bash
# 使用 psql 連接
psql -h localhost -p 5432 -U postgres -d myapp

# 或者直接進入容器
docker exec -it postgresql-server psql -U postgres -d myapp
```

**連接字串**:
```
postgresql://postgres:postgres123@localhost:5432/myapp
```

**JDBC 連接字串**:
```
jdbc:postgresql://localhost:5432/myapp
```

### pgAdmin 網頁管理界面

- **容器名稱**: `pgadmin`
- **網址**: http://localhost:5050
- **登入帳號**: `admin@example.com`
- **登入密碼**: `admin123`

#### 在 pgAdmin 中添加伺服器連接

1. 開啟 http://localhost:5050
2. 使用上述帳號密碼登入
3. 右鍵點擊 "Servers" → "Register" → "Server"
4. 填寫以下資訊：
   - **General 標籤**:
     - Name: `PostgreSQL Local`
   - **Connection 標籤**:
     - Host name/address: `postgres` (使用容器名稱)
     - Port: `5432`
     - Maintenance database: `myapp`
     - Username: `postgres`
     - Password: `postgres123`
5. 點擊 "Save"

## 🔧 配置說明

### 環境變數 (.env)

您可以在 `.env` 文件中修改以下配置：

```env
# PostgreSQL 配置
POSTGRES_USER=postgres          # 資料庫使用者名稱
POSTGRES_PASSWORD=postgres123   # 資料庫密碼
POSTGRES_DB=myapp              # 預設資料庫名稱

# pgAdmin 配置
PGADMIN_EMAIL=admin@example.com     # pgAdmin 登入郵箱
PGADMIN_PASSWORD=admin123           # pgAdmin 登入密碼

# 端口配置
POSTGRES_PORT=5432             # PostgreSQL 對外端口
PGADMIN_PORT=5050             # pgAdmin 對外端口
```


## 📝 常用操作

### 進入 PostgreSQL 容器

```bash
# 進入容器 shell
docker exec -it postgresql-server /bin/sh

# 直接進入 psql
docker exec -it postgresql-server psql -U postgres -d myapp
```

### 執行 SQL 查詢

```bash
# 在容器中執行單一 SQL 指令
docker exec -it postgresql-server psql -U postgres -d myapp -c "SELECT * FROM users;"

# 執行 SQL 文件
docker exec -i postgresql-server psql -U postgres -d myapp < your-script.sql
```

### 備份與還原

**備份資料庫**:
```bash
# 備份整個資料庫
docker exec -t postgresql-server pg_dump -U postgres myapp > backup_$(date +%Y%m%d_%H%M%S).sql

# 備份為壓縮格式
docker exec -t postgresql-server pg_dump -U postgres -Fc myapp > backup_$(date +%Y%m%d_%H%M%S).dump
```

**還原資料庫**:
```bash
# 從 SQL 文件還原
docker exec -i postgresql-server psql -U postgres -d myapp < backup.sql

# 從壓縮格式還原
docker exec -i postgresql-server pg_restore -U postgres -d myapp backup.dump
```

### 查看日誌

```bash
# 查看 PostgreSQL 日誌
docker-compose logs -f postgres

# 查看 pgAdmin 日誌
docker-compose logs -f pgadmin

# 查看所有服務日誌
docker-compose logs -f
```

### 檢查資料庫狀態

```bash
# 檢查 PostgreSQL 是否就緒
docker exec postgresql-server pg_isready -U postgres

# 查看連接資訊
docker exec -it postgresql-server psql -U postgres -c "SELECT version();"

# 查看所有資料庫
docker exec -it postgresql-server psql -U postgres -c "\l"

# 查看所有表
docker exec -it postgresql-server psql -U postgres -d myapp -c "\dt"
```

## 🔐 安全性建議

⚠️ **生產環境注意事項**:

1. **修改預設密碼**: 請務必在 `.env` 文件中修改 `POSTGRES_PASSWORD` 和 `PGADMIN_PASSWORD`
2. **限制網路訪問**: 考慮只在本地網路開放端口，或使用防火牆規則
3. **使用 SSL/TLS**: 生產環境應啟用 SSL 連接
4. **定期備份**: 設置定期備份任務
5. **更新映像檔**: 定期更新 Docker 映像檔以獲取安全更新

## 📊 資料持久化

### 資料映射方式

本 PostgreSQL 服務使用 **Bind Mount** 方式將資料持久化到本機：

| 容器內路徑 | 本機路徑 | 用途 |
|-----------|---------|------|
| `/var/lib/postgresql/data` | `/Users/yinghaowang/Work/postgresql-docker/data/postgres` | PostgreSQL 資料檔案 |
| `/docker-entrypoint-initdb.d` | `/Users/yinghaowang/Work/postgresql-docker/init-scripts` | 初始化 SQL 腳本 |

### Docker Volumes

資料會保存在以下 Docker volumes 中：

- `postgres_data`: PostgreSQL 資料 (綁定到 `./data/postgres/`)
- `pgadmin_data`: pgAdmin 配置

### 資料卷管理

查看資料卷：
```bash
docker volume ls | grep postgres
```

檢查資料目錄大小：
```bash
du -sh /Users/yinghaowang/Work/postgresql-docker/data/postgres
```

刪除資料卷（⚠️ 會刪除所有資料）：
```bash
docker volume rm postgresql-docker_postgres_data
docker volume rm postgresql-docker_pgadmin_data
```

### 與 Squid 系統整合

本 PostgreSQL 服務被以下 Squid 容器使用：

| 容器名稱 | 連接方式 | 資料庫 |
|---------|---------|--------|
| `squid-log-server-api-dev` | `host.docker.internal:5432` | `log_server_db` |

**重要**: Squid 服務通過 `host.docker.internal` 連接到本 PostgreSQL，確保 Docker Desktop 已啟用此功能。

## 🧪 測試連接

### 使用 psql

```bash
# 本機安裝 psql 後
psql -h localhost -p 5432 -U postgres -d myapp
```

### 使用 Python

```python
import psycopg2

conn = psycopg2.connect(
    host="localhost",
    port=5432,
    database="myapp",
    user="postgres",
    password="postgres123"
)

cursor = conn.cursor()
cursor.execute("SELECT version();")
print(cursor.fetchone())
conn.close()
```

### 使用 Node.js

```javascript
const { Client } = require('pg');

const client = new Client({
    host: 'localhost',
    port: 5432,
    database: 'myapp',
    user: 'postgres',
    password: 'postgres123'
});

client.connect()
    .then(() => client.query('SELECT version()'))
    .then(result => console.log(result.rows[0]))
    .finally(() => client.end());
```

## 🔍 故障排除

### 容器無法啟動

```bash
# 查看詳細錯誤訊息
docker-compose logs postgres

# 檢查端口是否被佔用
lsof -i :5432

# 重新創建容器
docker-compose down
docker-compose up -d
```

### 無法連接資料庫

1. 確認容器正在運行: `docker-compose ps`
2. 檢查防火牆設定
3. 確認連接資訊正確
4. 查看日誌: `docker-compose logs postgres`

### 忘記密碼

如果忘記密碼，可以修改 `.env` 文件後重啟服務：

```bash
# 修改 .env 文件中的密碼
# 然後重啟服務
docker-compose down
docker-compose up -d
```

## 📚 相關資源

### 官方文檔
- [PostgreSQL 官方文檔](https://www.postgresql.org/docs/)
- [Docker Hub - PostgreSQL](https://hub.docker.com/_/postgres)
- [pgAdmin 文檔](https://www.pgadmin.org/docs/)
- [Docker Compose 文檔](https://docs.docker.com/compose/)

### Squid 系統文檔
- [Squid Docker 統一規範](https://github.com/your-org/squid/config/DOCKER_STANDARDS.md)
- [Squid 端口配置](https://github.com/your-org/squid/config/ports.py)
- [Log Server 文檔](https://github.com/your-org/squid/log_server/README.md)

## 📝 更新日誌

- **2025-11-09**: 添加 Squid 系統整合說明
  - 新增 Log Server 專用資料庫配置
  - 更新資料映射完整路徑
  - 添加 Docker 標準規範參考
- **2025-11-08**: 初始版本，包含 PostgreSQL 16 和 pgAdmin 4

---

**作者**: Squid 開發團隊
**最後更新**: 2025-11-09
