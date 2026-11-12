#!/usr/bin/env bash
# Liga/desliga o PostgreSQL portátil. Uso: ferramentas/servidor.sh start|stop|status
PG="$LOCALAPPDATA/pgsql/bin"
"$PG/pg_ctl.exe" -D "$LOCALAPPDATA/pgsql-data" -l "$LOCALAPPDATA/pgsql-data/postgres.log" "${1:-status}" -w
