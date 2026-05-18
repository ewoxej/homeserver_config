#!/bin/bash

color_echo() {
    local color="$1"
    local text="$2"
    local color_code=""

    case "$color" in
        g) color_code="\e[32m" ;;
        y) color_code="\e[33m" ;;
        r) color_code="\e[31m" ;;
        *) color_code="\e[0m" ;;
    esac

    if [ -t 1 ]; then
        echo -e "${color_code}${text}\e[0m"
    else
        echo "$text"
    fi
}


backup_volume() {
  local volume_name=$1
  local backup_path=$2
  local date=$3
  echo "Backing up volume: $volume_name ..."
  docker run --rm -v "${volume_name}:/volume" -v "${backup_path}:/backup" alpine \
    tar czf "/backup/${volume_name}_${date}.tar.gz" -C /volume . || {
      color_echo r "Error while backing up $volume_name"
      exit 1
    }
}

stop_containers() {
  local compose_folder=$1
  echo "Stopping docker containers..."
  docker compose -f "${compose_folder}/docker-compose.yml" down
}

start_containers() {
  local compose_folder=$1
  echo "Starting docker containers..."
  docker compose -f "${compose_folder}/docker-compose.yml" up -d
}

encrypt_archive() {
  local gpg_password=$1
  local archive=$2
  echo "Encrypting..."
  echo "$gpg_password" | gpg --batch --yes --passphrase-fd 0 -c "$archive"
}

mega_login() {
  local email=$1
  local pass=$2
  local remote_dir=$3
  echo "Logging in"
  mega-login "$email" --password "$pass"
  mega-mkdir "$remote_dir" || true
}

get_used_space() {
  mega-df | awk '/USED STORAGE:/ {print $3}'
}

get_free_space() {
  local total=25000000000
  local used
  used=$(get_used_space)
  echo $(( total - used ))
}

get_backups() {
  mega-ls Backups | grep -E '^backup_' | sort
}

cleanup_old_backups() {
  local required_size=$1
  color_echo g "Required size: $required_size Free size: $(get_free_space)"
  while [ "$(get_free_space)" -lt "$required_size" ]; do
    local backups=($(get_backups))
    local count=${#backups[@]}
    if [ "$count" -le 1 ]; then
      color_echo r "Can't remove last archive"
      exit 1
    fi
    local oldest="Backups/${backups[0]}"
    echo "Deleting old backup: $oldest"
    mega-rm -f "$oldest"
  done
}

upload_backup() {
  local archive=$1
  local remote_dir=$2
  echo "Uploading..."
  mega-put "$archive" "$remote_dir/"
}
