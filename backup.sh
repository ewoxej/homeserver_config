#!/bin/bash

source ./backup_config.sh
source ./backup_helpers.sh

on_error() {
    start_containers "$COMPOSE_FOLDER"
    color_echo r "Script exited with error"
    rm -rf $BACKUP_DIR
    rm -rf $VOLUME_BACKUP_DIR
}

set -e
set -u

trap 'on_error' ERR

mkdir -p "$BACKUP_DIR"
mkdir -p "$VOLUME_BACKUP_DIR"

echo "Starting backup at $DATE..."

stop_containers "$COMPOSE_FOLDER"

for vol in "${VOLUMES[@]}"; do
    backup_volume "$vol" "$VOLUME_BACKUP_DIR" "$DATE"
done

echo "[*] Backup home..."
echo ${LOCAL_PASSWORD} | sudo -S tar -czf "$BACKUP_DIR/$ARCHIVE_NAME" $EXCLUDE_LIST $HOME/
echo ${LOCAL_PASSWORD} | sudo -S tar -czf "$BACKUP_DIR/$COMPACT_ARCHIVE_NAME" $COMPACT_EXCLUDE_LIST $HOME/

color_echo g "Backup done: $BACKUP_DIR/$ARCHIVE_NAME"

rm -rf $VOLUME_BACKUP_DIR

start_containers "$COMPOSE_FOLDER"

echo "Uploading files to mega..."

LATEST_ARCHIVE=$BACKUP_DIR/$ARCHIVE_NAME
LATEST_COMPACT_ARCHIVE=$BACKUP_DIR/$COMPACT_ARCHIVE_NAME

ENCRYPTED_ARCHIVE="${LATEST_ARCHIVE}.gpg"
ENCRYPTED_COMPACT_ARCHIVE="${LATEST_COMPACT_ARCHIVE}.gpg"

encrypt_archive "$GPG_PASSWORD" "$LATEST_ARCHIVE"
encrypt_archive "$GPG_PASSWORD" "$LATEST_COMPACT_ARCHIVE"

if ! mega-whoami >/dev/null 2>&1; then
    mega_login "$MEGA_EMAIL" "$MEGA_PASS" "$MEGA_REMOTE_DIR"
fi

BACKUP_SIZE=$(stat -c%s "$LATEST_ARCHIVE")

cleanup_old_backups "$BACKUP_SIZE"
upload_backup "$ENCRYPTED_ARCHIVE" "$MEGA_REMOTE_DIR"
upload_backup "$ENCRYPTED_COMPACT_ARCHIVE" "$MEGA_REMOTE_DIR"

mega-logout

rm -rf $BACKUP_DIR
color_echo g "Done"