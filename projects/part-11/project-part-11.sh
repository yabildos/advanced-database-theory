#!/usr/bin/env bash
set -euo pipefail
export PSQL_PAGER=cat

# 1) --format=custom: archive supports selective/ordered pg_restore.
# 2) --no-owner: restore objects as the restoring user (portable ownership).
# 3) --no-privileges: omit GRANT/REVOKE commands (portable access control).

project_root="$(pwd)"
socket_dir="$project_root"
source_db="adt_project"
restored_db="adt_project_restored"
backup_file="$project_root/projects/part-11/adt-project.backup"

echo "STEP 1: create a custom-format backup"
pg_dump -h "$socket_dir" -U "$(id -un)" -d "$source_db" \
  --format=custom --no-owner --no-privileges --file="$backup_file"
pg_restore --list "$backup_file" | head -20

echo "STEP 2: restore into a clean database"
dropdb -h "$socket_dir" -U "$(id -un)" --if-exists "$restored_db"
createdb -h "$socket_dir" -U "$(id -un)" "$restored_db"
pg_restore -h "$socket_dir" -U "$(id -un)" -d "$restored_db" \
  --clean --if-exists --no-owner --no-privileges "$backup_file"

echo "STEP 3A: compare table lists"
for db_name in "$source_db" "$restored_db"; do
  echo "Database: $db_name"
  psql -h "$socket_dir" -U "$(id -un)" -d "$db_name" -c \
    "SELECT tablename FROM pg_tables WHERE schemaname='public' ORDER BY tablename;"
done

echo "STEP 3B: compare contents of services"
for db_name in "$source_db" "$restored_db"; do
  echo "Database: $db_name"
  psql -h "$socket_dir" -U "$(id -un)" -d "$db_name" -c \
    "SELECT * FROM services ORDER BY service_id;"
done

echo "STEP 3C: compare row counts in every table"
psql -h "$socket_dir" -U "$(id -un)" -d "$source_db" -At -c \
  "SELECT tablename FROM pg_tables WHERE schemaname='public' ORDER BY tablename" |
while IFS= read -r table_name; do
  original_count="$(psql -h "$socket_dir" -U "$(id -un)" -d "$source_db" -At -c "SELECT count(*) FROM public.\"$table_name\"")"
  restored_count="$(psql -h "$socket_dir" -U "$(id -un)" -d "$restored_db" -At -c "SELECT count(*) FROM public.\"$table_name\"")"
  printf '%-24s original=%-5s restored=%-5s %s\n' "$table_name" "$original_count" "$restored_count" \
    "$([[ "$original_count" == "$restored_count" ]] && echo MATCH || echo MISMATCH)"
done
