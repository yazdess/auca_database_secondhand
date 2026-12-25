set -e

DB_NAME="marketplace"
BACKUP_DIR="$HOME/marketplace_backups"
DATE=$(date +%Y%m%d_%H%M%S)

mkdir -p "$BACKUP_DIR"

pg_dump -d "$DB_NAME" -Fc -f "$BACKUP_DIR/${DB_NAME}_${DATE}.dump"
pg_dump -d "$DB_NAME" -s -f "$BACKUP_DIR/${DB_NAME}_${DATE}_schema.sql"

# keep only the last 7 days
find "$BACKUP_DIR" -name "${DB_NAME}_*" -mtime +7 -delete

echo "Backup created in $BACKUP_DIR:"
ls -lh "$BACKUP_DIR" | grep "$DATE"
