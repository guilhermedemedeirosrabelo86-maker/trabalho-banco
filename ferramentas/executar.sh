#!/usr/bin/env bash
# Executa arquivos .sql no banco manutencao_pc, parando no primeiro erro.
# Uso: ferramentas/executar.sh arquivo1.sql [arquivo2.sql ...]
# Variáveis opcionais: PSQL (caminho do psql), PGHOST, PGPORT, PGUSER, PGDATABASE
set -e
PSQL="${PSQL:-$(command -v psql || echo "$LOCALAPPDATA/pgsql/bin/psql.exe")}"
export PGCLIENTENCODING=UTF8
for f in "$@"; do
  "$PSQL" -X -q -v ON_ERROR_STOP=1 -h "${PGHOST:-localhost}" -p "${PGPORT:-5432}" \
    -U "${PGUSER:-postgres}" -d "${PGDATABASE:-manutencao_pc}" -f "$f"
done
