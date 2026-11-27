-- Exporta os metadados do banco (tabelas, colunas, constraints, índices) em um único JSON.
-- Uso: psql -At -f ferramentas/metadados.sql > ferramentas/metadados.json
WITH col AS (
   SELECT c.relname AS tabela, a.attnum AS ordem, a.attname AS coluna,
          format_type(a.atttypid, a.atttypmod) AS tipo,
          a.attnotnull AS not_null,
          a.attidentity <> '' AS identidade,
          col_description(c.oid, a.attnum) AS descricao,
          EXISTS (SELECT 1 FROM pg_constraint k WHERE k.conrelid = c.oid AND k.contype = 'p' AND a.attnum = ANY (k.conkey)) AS pk,
          (SELECT string_agg(rc.relname || '.' || ra.attname, ', ')
             FROM pg_constraint k
             JOIN pg_class rc ON rc.oid = k.confrelid
             JOIN pg_attribute ra ON ra.attrelid = k.confrelid AND ra.attnum = k.confkey[array_position(k.conkey, a.attnum)]
            WHERE k.conrelid = c.oid AND k.contype = 'f' AND a.attnum = ANY (k.conkey)) AS fk,
          (SELECT string_agg(pg_get_constraintdef(k.oid), ' ; ')
             FROM pg_constraint k
            WHERE k.conrelid = c.oid AND k.contype = 'c' AND k.conkey = ARRAY[a.attnum]) AS checks,
          CASE WHEN format_type(a.atttypid, a.atttypmod) ~ '^(character|text)'
               THEN (xpath('/row/m/text()', query_to_xml(format('SELECT min(length(%I)) AS m FROM %I', a.attname, c.relname), false, true, '')))[1]::text
          END AS min_len
     FROM pg_class c
     JOIN pg_attribute a ON a.attrelid = c.oid AND a.attnum > 0 AND NOT a.attisdropped
    WHERE c.relnamespace = 'public'::regnamespace AND c.relkind = 'r'
),
idx AS (
   SELECT t.relname AS tabela, i.relname AS indice, x.indisunique AS unico, x.indisprimary AS primario,
          x.indisclustered AS clusterizado,
          (SELECT string_agg(a.attname, ', ' ORDER BY k.n)
             FROM unnest(x.indkey[0:x.indnkeyatts - 1]) WITH ORDINALITY k(attnum, n)
             JOIN pg_attribute a ON a.attrelid = t.oid AND a.attnum = k.attnum) AS chaves,
          (SELECT string_agg(a.attname, ', ' ORDER BY k.n)
             FROM unnest(x.indkey[x.indnkeyatts:x.indnatts - 1]) WITH ORDINALITY k(attnum, n)
             JOIN pg_attribute a ON a.attrelid = t.oid AND a.attnum = k.attnum) AS include,
          pg_get_expr(x.indpred, x.indrelid) AS filtro
     FROM pg_index x
     JOIN pg_class i ON i.oid = x.indexrelid
     JOIN pg_class t ON t.oid = x.indrelid
    WHERE t.relnamespace = 'public'::regnamespace AND t.relkind = 'r'
)
SELECT json_build_object(
   'tabelas', (SELECT json_agg(json_build_object(
                  'nome', c.relname,
                  'descricao', obj_description(c.oid, 'pg_class'),
                  'colunas', (SELECT json_agg(row_to_json(col) ORDER BY col.ordem) FROM col WHERE col.tabela = c.relname),
                  'indices', (SELECT json_agg(row_to_json(idx) ORDER BY NOT idx.primario, idx.indice) FROM idx WHERE idx.tabela = c.relname)
               ) ORDER BY c.oid)
                 FROM pg_class c
                WHERE c.relnamespace = 'public'::regnamespace AND c.relkind = 'r')
);
