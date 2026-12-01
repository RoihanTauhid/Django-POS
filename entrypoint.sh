#!/bin/sh
set -e

if [ -n "$DATABASE_URL" ] || [ -n "$DB_NAME" ] || [ -n "$POSTGRES_DB" ]; then
  echo "==> Waiting for PostgreSQL to be ready..."
  python - <<'EOF'
import os
import time
import psycopg

dsn = os.environ.get("DATABASE_URL")
if not dsn:
    dbname = os.environ.get("DB_NAME") or os.environ.get("POSTGRES_DB", "coreretail_db")
    user = os.environ.get("DB_USER") or os.environ.get("POSTGRES_USER", "postgres")
    password = os.environ.get("DB_PASSWORD") or os.environ.get("POSTGRES_PASSWORD", "")
    host = os.environ.get("DB_HOST") or os.environ.get("POSTGRES_HOST", "db")
    port = os.environ.get("DB_PORT") or os.environ.get("POSTGRES_PORT", "5432")
    dsn = f"dbname={dbname} user={user} password={password} host={host} port={port}"

for attempt in range(30):
    try:
        with psycopg.connect(dsn, connect_timeout=2):
            print("PostgreSQL is ready!")
            break
    except Exception as exc:
        if attempt == 29:
            raise SystemExit(f"PostgreSQL unreachable after 30 attempts: {exc}")
        time.sleep(1)
EOF
fi

echo "==> Applying database migrations..."
python manage.py migrate --noinput

echo "==> Setting up default system roles (Kasir, Admin Gudang, Supervisor, Owner)..."
python manage.py setup_roles

echo "==> Collecting static files..."
python manage.py collectstatic --noinput

echo "==> Starting application..."
exec "$@"
