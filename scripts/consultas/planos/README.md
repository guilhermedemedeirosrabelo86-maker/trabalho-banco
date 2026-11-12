# Planos de execução das perguntas de negócio

Gerados com `ferramentas/capturar_planos.sh`, que executa `EXPLAIN (ANALYZE, BUFFERS)` na consulta de cada
pergunta e confere se o plano usa um índice criado pelo grupo (`idx_...`).

- `pergunta_0N.txt`: plano em texto (operadores, chaves do índice em `Index Cond`, linhas e tempo reais).
- `pergunta_0N.json`: o mesmo plano em JSON. Para ver em forma gráfica, abra a consulta no DBeaver e use
  **Explain Execution Plan** (Ctrl+Shift+E), ou cole o JSON em https://explain.dalibo.com.

Base usada: dados de exemplo + volume histórico (~20 mil OS). O banco está configurado com
`random_page_cost = 1.1` (disco SSD).

| Pergunta | Operadores principais | Índice usado | Chave / condição do índice |
|---|---|---|---|
| 1. Top 5 serviços do semestre | Bitmap Index Scan → Nested Loop → **Index Only Scan** → Hash Join → HashAggregate → Sort | `idx_ordem_servico_concluidas_dt_entrega`, `idx_os_servico_cd_os` | `dt_entrega >= CURRENT_DATE - 6 meses` (parcial `st_os='C'`); `cd_os = o.cd_os` |
| 2. Ranking mensal de técnicos | **Index Only Scan** → HashAggregate → Hash Join → Sort → **WindowAgg** (DENSE_RANK) | `idx_ordem_servico_concluidas_dt_entrega` | `dt_entrega >= início do ano` (cd_tecnico vem do INCLUDE) |
| 3. Tempo médio de reparo por tipo | **Index Only Scan** → Hash Join (equipamento, tipo) → HashAggregate → Sort | `idx_ordem_servico_concluidas_dt_entrega` | `dt_entrega >= CURRENT_DATE - 12 meses` (dt_entrada e cd_equipamento do INCLUDE) |
| 4. Peças abaixo do mínimo | Seq Scan peca (25 linhas) → subconsulta: **Index Only Scan** os_peca + Bitmap Index Scan ordem_servico → Hash Join → Aggregate | `idx_os_peca_cd_peca`, `idx_ordem_servico_dt_entrada` | `cd_peca = p.cd_peca`; `dt_entrada >= CURRENT_DATE - 90` |
| 5. Clientes acima da média (função) | CTE: Bitmap Index Scan → Nested Loop → Index Scan `pk_equipamento` → HashAggregate; subconsulta AVG → Hash Join cliente | `idx_ordem_servico_concluidas_dt_entrega`, `pk_equipamento` | `dt_entrega` entre 01/01/2026 e 01/01/2027; `cd_equipamento = o.cd_equipamento` |
| 6. Faturamento por forma (procedure) | **Index Only Scan** → Hash Join forma_pagamento → HashAggregate → Sort | `idx_pagamento_dt_pagamento` | `dt_pagamento >= 01/01/2026 AND < 01/07/2026` (forma e valor do INCLUDE) |

Observações:
- **Index Only Scan**: o PostgreSQL responde só com o índice, sem ler a tabela, porque as colunas usadas
  estão na chave ou no `INCLUDE`.
- Na pergunta 4 a tabela `peca` tem só 25 linhas, então ler a tabela inteira (Seq Scan) é mais barato que
  qualquer índice; os índices entram na subconsulta, que é a parte cara.
- Na pergunta 6 o plano mostrado é o da consulta executada dentro de `pr_faturamento_periodo`
  (o `EXPLAIN` de um `CALL` não mostra o plano interno).
