#!/bin/bash
set -e

mkdir -p /backup

DATE=$(date +%Y%m%d)
BACKUP_FILE="/backup/db_${DATE}.sql.gz"

echo "[$(date '+%Y-%m-%d %H:%M:%S')] 开始备份 PostgreSQL 数据库..."

# 备份
PGPASSWORD=$POSTGRES_PASSWORD pg_dump -h $POSTGRES_HOST -U $POSTGRES_USER -d $POSTGRES_DB | gzip > "$BACKUP_FILE"

echo "[$(date '+%Y-%m-%d %H:%M:%S')] 备份完成：$BACKUP_FILE"

# 上传到 OSS
ossutil cp $BACKUP_FILE oss://$OSS_BUCKET/$BACKUP_DIR/$(basename $BACKUP_FILE)

echo "[$(date '+%Y-%m-%d %H:%M:%S')] 上传完成"

rm -f "$BACKUP_FILE"
echo "[$(date '+%Y-%m-%d %H:%M:%S')] 已删除本地备份文件：$BACKUP_FILE"

# 自动删除7天前的备份数据
ossutil rm oss://$OSS_BUCKET/$BACKUP_DIR -r -f --min-age 7d
echo "[$(date '+%Y-%m-%d %H:%M:%S')] 自动删除7天前的数据完成"