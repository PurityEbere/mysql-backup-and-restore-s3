#!/bin/bash

# Load environment variables
source .env

BACKUP_NAME="backup_$1"

echo "Taking backup..."
mysqldump -u db_backup -p$DB_BACKUP_PASS --set-gtid-purged=OFF --single-transaction $DB_NAME > $BACKUP_NAME.sql

echo "Compressing..."
gzip -k $BACKUP_NAME.sql

echo "Uploading to S3..."
aws s3 cp $BACKUP_NAME.sql.gz $S3_BUCKET/$BACKUP_NAME.sql.gz

echo "✅ Done! $BACKUP_NAME.sql.gz uploaded to $S3_BUCKET"
