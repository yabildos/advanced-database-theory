set shell := ["bash", "-eu", "-o", "pipefail", "-c"]

project_dir := justfile_directory()
data_dir := project_dir / ".postgres-data"
log_file := project_dir / "logs/postgresql.log"

# Start the project-local PostgreSQL server (and initialize it on first run).
db:
    #!/usr/bin/env bash
    if [[ ! -f "{{data_dir}}/PG_VERSION" ]]; then
        echo "Initializing PostgreSQL in {{data_dir}}"
        initdb -D "{{data_dir}}"
    fi

    mkdir -p "{{project_dir}}/logs"
    if pg_ctl -D "{{data_dir}}" status >/dev/null 2>&1; then
        echo "PostgreSQL is already running"
    else
        pg_ctl -D "{{data_dir}}" -l "{{log_file}}" \
            -o "-k {{project_dir}} -h ''" -w start
    fi
    echo "Connect with: just psql"

# Open psql; starts the server first if necessary.
psql: db
    psql -h "{{project_dir}}" -U "${PGUSER:-$(id -un)}" -d "${PGDATABASE:-postgres}"

# Show the local PostgreSQL server status.
db-status:
    @pg_ctl -D "{{data_dir}}" status

# Stop the local PostgreSQL server.
db-stop:
    #!/usr/bin/env bash
    if pg_ctl -D "{{data_dir}}" status >/dev/null 2>&1; then
        pg_ctl -D "{{data_dir}}" -w stop
    else
        echo "PostgreSQL is not running"
    fi

run:
    just psql

check: nix-check
    ruff check .
    pyright

format:
    ruff format .
    just nix-format
import 'dev-tools.just'
