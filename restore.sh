#!/bin/bash

# Load environment variables
source .env

BACKUP_NAME="backup_$1"

echo "Downloading from S3..."
aws s3 cp $S3_BUCKET/$BACKUP_NAME.sql.gz $BACKUP_NAME.sql.gz

echo "Decompressing..."
gunzip $BACKUP_NAME.sql.gz

echo "Dropping and recreating database..."
mysql -u db_admin -p$DB_ADMIN_PASS -e "DROP DATABASE $DB_NAME; CREATE DATABASE $DB_NAME;"

echo "Restoring..."
mysql -u root -p$DB_ROOT_PASS $DB_NAME < $BACKUP_NAME.sql

echo "✅ Restore from $BACKUP_NAME complete"
