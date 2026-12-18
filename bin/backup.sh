#!/usr/bin/env bash

MONGODUMP_CMD=$(which mongodump)
AWS_CLI_CMD=$(which aws)
ZIP_CMD=$(which zip)

if [ -z "$MONGODUMP_CMD" ]; then
  echo "mongodump is not installed! Please install it first to continue!"

  exit 1
fi

if [ -z "STORAGE_BUCKET" ] || [ -z "STORAGE_ENDPOINT_URL" ]; then
  if [ -z "$AWS_CLI_CMD" ]; then
    echo "aws cli is not installed! Please install it first to continue!"

    exit 1
  fi
fi

if [ -z "$ZIP_CMD" ]; then
  echo "zip is not installed! Please install it first to continue!"

  exit 1
fi

$MONGODUMP_CMD --host "$DB_HOST" --username "$DB_USER" --password "$DB_PASSWORD" --authenticationDatabase admin --db "$DB_NAME" || exit 1

BACKUP_FILE="backup-$(date +%Y-%m-%d_%H%M%S).zip"

$ZIP_CMD -r $BACKUP_FILE dump || exit 1

if [ -n "STORAGE_BUCKET" ] && [ -n "STORAGE_ENDPOINT_URL" ]; then
  $AWS_CLI_CMD s3 cp "$BACKUP_FILE" "s3://$STORAGE_BUCKET/$BACKUP_FILE" --endpoint-url="https://$STORAGE_ENDPOINT_URL" || exit 1

  rm -rf dump
  rm -f $BACKUP_FILE
fi