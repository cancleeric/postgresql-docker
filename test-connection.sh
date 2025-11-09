#!/bin/bash

echo "==================================="
echo "PostgreSQL 連接測試"
echo "==================================="
echo ""

# 測試 1: 檢查容器狀態
echo "1. 檢查容器狀態..."
docker-compose ps
echo ""

# 測試 2: 檢查 PostgreSQL 是否就緒
echo "2. 檢查 PostgreSQL 是否就緒..."
docker exec postgresql-server pg_isready -U postgres
echo ""

# 測試 3: 查詢版本
echo "3. 查詢 PostgreSQL 版本..."
docker exec postgresql-server psql -U postgres -d myapp -c "SELECT version();"
echo ""

# 測試 4: 列出所有資料庫
echo "4. 列出所有資料庫..."
docker exec postgresql-server psql -U postgres -c "\l"
echo ""

# 測試 5: 列出所有表
echo "5. 列出 myapp 資料庫中的所有表..."
docker exec postgresql-server psql -U postgres -d myapp -c "\dt"
echo ""

# 測試 6: 查詢 users 表
echo "6. 查詢 users 表資料..."
docker exec postgresql-server psql -U postgres -d myapp -c "SELECT id, username, email, created_at FROM users;"
echo ""

# 測試 7: 檢查連接資訊
echo "7. 連接資訊..."
echo "PostgreSQL:"
echo "  - 主機: localhost"
echo "  - 端口: 5432"
echo "  - 資料庫: myapp"
echo "  - 使用者: postgres"
echo "  - 密碼: postgres123"
echo "  - 連接字串: postgresql://postgres:postgres123@localhost:5432/myapp"
echo ""
echo "pgAdmin:"
echo "  - 網址: http://localhost:5050"
echo "  - 帳號: admin@example.com"
echo "  - 密碼: admin123"
echo ""

echo "==================================="
echo "測試完成！"
echo "==================================="
