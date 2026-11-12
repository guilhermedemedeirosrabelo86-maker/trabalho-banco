#!/usr/bin/env bash
# Gera o plano de execução de cada pergunta de negócio e confere se ele usa ao menos um índice idx_.
# Saída: scripts/consultas/planos/pergunta_0N.txt (EXPLAIN ANALYZE) e pergunta_0N.json (abre no DBeaver/explain.dalibo.com)
# Uso: ferramentas/capturar_planos.sh            -> sai com código 1 se alguma pergunta não usar índice idx_
set -u
cd "$(dirname "$0")/.."
PSQL="${PSQL:-$(command -v psql || echo "$LOCALAPPDATA/pgsql/bin/psql.exe")}"
export PGCLIENTENCODING=UTF8
CON=(-X -q -v ON_ERROR_STOP=1 -h "${PGHOST:-localhost}" -p "${PGPORT:-5432}" -U "${PGUSER:-postgres}" -d "${PGDATABASE:-manutencao_pc}")
falhas=0
for arq in scripts/consultas/pergunta_0*.sql; do
  n=$(basename "$arq" .sql)
  consulta=$(sed -n '/-- CONSULTA INÍCIO/,/-- CONSULTA FIM/p' "$arq" | sed '1d;$d' | sed 's/;[[:space:]]*$//')
  tmp=$(mktemp)  # via arquivo: argumentos de linha de comando perdem os acentos no Windows
  printf 'EXPLAIN (ANALYZE, BUFFERS) %s;\n' "$consulta" > "$tmp"
  "$PSQL" "${CON[@]}" -At -f "$tmp" > "scripts/consultas/planos/$n.txt" || { echo "ERRO: $n"; falhas=1; rm -f "$tmp"; continue; }
  printf 'EXPLAIN (ANALYZE, BUFFERS, FORMAT JSON) %s;\n' "$consulta" > "$tmp"
  "$PSQL" "${CON[@]}" -At -f "$tmp" > "scripts/consultas/planos/$n.json"
  rm -f "$tmp"
  indices=$(grep -oE '(Index|Index Only|Bitmap Index) Scan( Backward)? using idx_[a-z0-9_]+|on idx_[a-z0-9_]+' "scripts/consultas/planos/$n.txt" | grep -oE 'idx_[a-z0-9_]+' | sort -u | tr '\n' ' ')
  if [ -z "$indices" ]; then
    echo "FALHOU: $n não usa nenhum índice idx_"; falhas=1
  else
    echo "OK: $n usa $indices"
  fi
done
exit $falhas
