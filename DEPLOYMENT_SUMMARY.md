# PostgreSQL Docker 部署成功總結

## ✅ 部署狀態：成功

**部署時間**: 2025-11-08 23:16
**位置**: `/Users/yinghaowang/Work/postgresql-docker`

---

## 📦 已部署的服務

### 1. PostgreSQL 資料庫伺服器
- **容器名稱**: `postgresql-server`
- **映像檔**: `postgres:16-alpine`
- **版本**: PostgreSQL 16.10
- **狀態**: ✅ 運行中 (健康)
- **端口**: `5432` (localhost:5432 → container:5432)

### 2. pgAdmin 網頁管理介面
- **容器名稱**: `pgadmin`
- **映像檔**: `dpage/pgadmin4:latest`
- **狀態**: ✅ 運行中
- **端口**: `5050` (localhost:5050 → container:80)

---

## 🔌 連接資訊

### PostgreSQL 資料庫

#### 基本資訊
- **主機**: `localhost`
- **端口**: `5432`
- **資料庫名稱**: `myapp`
- **使用者**: `postgres`
- **密碼**: `postgres123`

#### 連接字串

**標準 PostgreSQL 連接字串**:
```
postgresql://postgres:postgres123@localhost:5432/myapp
```

**JDBC 連接字串**:
```
jdbc:postgresql://localhost:5432/myapp
```

**psql 命令列連接**:
```bash
psql -h localhost -p 5432 -U postgres -d myapp
```

**Docker 內部連接**:
```bash
docker exec -it postgresql-server psql -U postgres -d myapp
```

### pgAdmin 網頁管理介面

- **網址**: http://localhost:5050
- **登入帳號**: `admin@example.com`
- **登入密碼**: `admin123`

#### 在 pgAdmin 中連接 PostgreSQL
1. 開啟 http://localhost:5050
2. 使用上述帳號密碼登入
3. 右鍵點擊 "Servers" → "Register" → "Server"
4. 填寫以下資訊：
   - **General 標籤**:
     - Name: `PostgreSQL Local`
   - **Connection 標籤**:
     - Host name/address: `postgres` ⚠️ 注意：使用容器名稱，不是 localhost
     - Port: `5432`
     - Maintenance database: `myapp`
     - Username: `postgres`
     - Password: `postgres123`
     - Save password: ✅ (可選)

---

## 📊 資料庫初始狀態

### 已創建的資料表

#### 1. users 表

**表結構**:
```sql
CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

**索引**:
- `idx_users_username` ON users(username)
- `idx_users_email` ON users(email)

**觸發器**:
- `update_users_updated_at`: 自動更新 `updated_at` 欄位

**測試資料** (3 筆):
| ID | Username | Email | Password Hash |
|----|----------|-------|---------------|
| 1 | demo | demo@example.com | $2a$10$... |
| 2 | test | test@example.com | $2a$10$... |
| 3 | admin | admin@example.com | $2a$10$... |

⚠️ 註：密碼為 bcrypt 雜湊值

---

## 🚀 管理命令

### 容器管理

```bash
# 進入專案目錄
cd /Users/yinghaowang/Work/postgresql-docker

# 查看容器狀態
docker-compose ps

# 查看日誌
docker-compose logs -f postgres
docker-compose logs -f pgadmin

# 停止服務
docker-compose stop

# 啟動服務
docker-compose start

# 重啟服務
docker-compose restart

# 停止並刪除容器
docker-compose down

# 停止並刪除容器及資料卷（⚠️ 會刪除所有資料）
docker-compose down -v
```

### 資料庫操作

```bash
# 進入 PostgreSQL 容器
docker exec -it postgresql-server /bin/sh

# 使用 psql 連接資料庫
docker exec -it postgresql-server psql -U postgres -d myapp

# 執行 SQL 查詢
docker exec postgresql-server psql -U postgres -d myapp -c "SELECT * FROM users;"

# 列出所有資料庫
docker exec postgresql-server psql -U postgres -c "\l"

# 列出所有表
docker exec postgresql-server psql -U postgres -d myapp -c "\dt"

# 檢查 PostgreSQL 是否就緒
docker exec postgresql-server pg_isready -U postgres
```

### 快速測試腳本

執行完整的連接測試：
```bash
cd /Users/yinghaowang/Work/postgresql-docker
./test-connection.sh
```

---

## 📁 檔案結構

```
/Users/yinghaowang/Work/postgresql-docker/
├── docker-compose.yml          # Docker Compose 配置
├── .env                        # 環境變數
├── init-scripts/              # 初始化腳本目錄
│   └── 01-init.sql           # 資料庫初始化 SQL
├── README.md                  # 詳細使用說明
├── DEPLOYMENT_SUMMARY.md      # 本文件
└── test-connection.sh         # 連接測試腳本
```

---

## 🔒 安全建議

⚠️ **重要**: 當前配置使用預設密碼，僅適合開發環境使用。

### 生產環境部署前請務必：

1. **修改密碼**:
   ```bash
   # 編輯 .env 文件
   nano .env

   # 修改以下欄位
   POSTGRES_PASSWORD=<強密碼>
   PGADMIN_PASSWORD=<強密碼>
   ```

2. **限制網路訪問**:
   - 考慮只在內部網路開放端口
   - 使用防火牆規則限制訪問

3. **啟用 SSL/TLS**:
   - 配置 PostgreSQL SSL 連接
   - 使用 HTTPS 存取 pgAdmin

4. **定期備份**:
   ```bash
   # 備份資料庫
   docker exec postgresql-server pg_dump -U postgres myapp > backup.sql
   ```

5. **更新映像檔**:
   ```bash
   # 定期拉取最新映像檔
   docker-compose pull
   docker-compose up -d
   ```

---

## 📊 資料持久化

資料儲存在 Docker volumes 中：

- `postgresql-docker_postgres_data`: PostgreSQL 資料
- `postgresql-docker_pgadmin_data`: pgAdmin 配置

**查看資料卷**:
```bash
docker volume ls | grep postgresql
```

**備份資料卷**:
```bash
# 備份 PostgreSQL 資料
docker run --rm -v postgresql-docker_postgres_data:/data -v $(pwd):/backup alpine tar czf /backup/postgres_data_backup.tar.gz /data
```

---

## ✅ 驗證檢查清單

- [x] PostgreSQL 容器正常運行
- [x] pgAdmin 容器正常運行
- [x] PostgreSQL 健康檢查通過
- [x] 可以從主機連接到 PostgreSQL (端口 5432)
- [x] 可以訪問 pgAdmin 網頁介面 (端口 5050)
- [x] 初始化腳本成功執行
- [x] users 表已創建
- [x] 測試資料已插入
- [x] 索引已創建
- [x] 觸發器已創建

---

## 🧪 測試結果

### 連接測試
```
✅ PostgreSQL 版本: 16.10
✅ 資料庫: myapp
✅ 表數量: 1 (users)
✅ 測試資料: 3 筆
✅ 健康狀態: accepting connections
```

### 性能測試
- **啟動時間**: ~10 秒
- **初始化時間**: ~2 秒
- **記憶體使用**: ~50MB (PostgreSQL) + ~200MB (pgAdmin)

---

## 🔍 故障排除

### 問題 1: 端口已被佔用
**錯誤訊息**: `Bind for 0.0.0.0:5432 failed: port is already allocated`

**解決方案**:
```bash
# 查看佔用端口的程序
lsof -i :5432

# 修改 docker-compose.yml 中的端口映射
# 或停止佔用端口的服務
```

### 問題 2: 無法連接資料庫
**檢查步驟**:
1. 確認容器正在運行: `docker-compose ps`
2. 查看日誌: `docker-compose logs postgres`
3. 檢查連接資訊是否正確
4. 確認防火牆未阻擋連接

### 問題 3: pgAdmin 無法連接 PostgreSQL
**常見錯誤**: 使用 `localhost` 而非容器名稱

**解決方案**: 在 pgAdmin 中連接時，Host name 應填寫 `postgres`（容器名稱），而不是 `localhost`

---

## 📚 相關資源

- **專案位置**: `/Users/yinghaowang/Work/postgresql-docker`
- **詳細文檔**: `README.md`
- **初始化腳本**: `init-scripts/01-init.sql`
- **測試腳本**: `test-connection.sh`

### 官方文檔
- [PostgreSQL 官方文檔](https://www.postgresql.org/docs/16/)
- [pgAdmin 文檔](https://www.pgadmin.org/docs/)
- [Docker PostgreSQL](https://hub.docker.com/_/postgres)
- [Docker pgAdmin](https://www.pgadmin.org/download/pgadmin-4-container/)

---

## 📝 下一步建議

1. **測試連接**: 使用 `./test-connection.sh` 驗證所有功能
2. **開啟 pgAdmin**: 訪問 http://localhost:5050 進行圖形化管理
3. **創建應用資料表**: 根據需求創建新的資料表
4. **配置備份**: 設置定期備份腳本
5. **應用整合**: 將連接字串整合到您的應用程式中

---

**部署完成時間**: 2025-11-08 23:16
**部署狀態**: ✅ 成功
**下次維護**: 建議每週檢查更新

---

*此文件由 Claude Code 自動生成*
