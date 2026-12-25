set -e

DB_NAME="marketplace"
TEST_DB="marketplace_restore_test"
BACKUP_DIR="$HOME/marketplace_backups"

LATEST=$(ls -t "$BACKUP_DIR"/${DB_NAME}_*.dump | head -1)
echo "Using backup: $LATEST"

#the file must be readable
pg_restore --list "$LATEST" > /dev/null
echo "OK: the backup file is readable"

#restore into a new test database
dropdb --if-exists "$TEST_DB"
createdb "$TEST_DB"
pg_restore -d "$TEST_DB" "$LATEST"
echo "OK: restored into $TEST_DB"

#compare row counts
echo
echo "table            original  restored"
for t in users listings orders order_items payments reviews; do
    a=$(psql -d "$DB_NAME" -t -A -c "SELECT COUNT(*) FROM $t;")
    b=$(psql -d "$TEST_DB" -t -A -c "SELECT COUNT(*) FROM $t;")
    printf "%-16s %-9s %s\n" "$t" "$a" "$b"
done

echo
echo "To delete the test database:  dropdb $TEST_DB"
