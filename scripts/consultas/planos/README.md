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
| 1. Top 5 serviços do semestre | Seq Scan status_os → Nested Loop → **Index Scan** ordem_servico → Index Scan os_servico_pkey → Index Scan servico_pkey → GroupAggregate → Sort/Limit | `idx_os_status_fechamento` | `cod_status = st.cod_status AND data_fechamento >= CURRENT_DATE - 6 meses` |
| 2. Ranking mensal de técnicos | **Index Scan** ordem_servico → Nested Loop → **Index Scan** laudo_tecnico → GroupAggregate → Hash Join funcionario → **WindowAgg** (DENSE_RANK) | `idx_os_status_fechamento`, `idx_laudo_os` | `cod_status AND data_fechamento >= início do ano`; `cod_os = o.cod_os` |
| 3. Tempo médio de reparo por tipo | **Index Only Scan** ordem_servico → Nested Loop → Index Scan equipamento_pkey → Hash Join tipo_equipamento → GroupAggregate | `idx_os_status_fechamento` | `cod_status AND data_fechamento >= CURRENT_DATE - 12 meses` (data_abertura e cod_equipamento vêm do INCLUDE) |
| 4. Peças abaixo do mínimo | Seq Scan peca (25 linhas) + fornecedor → subconsulta: **Bitmap Index Scan** os_peca e ordem_servico → Hash Join → Aggregate | `idx_os_peca_peca`, `idx_os_data_abertura` | `cod_peca = p.cod_peca`; `data_abertura >= CURRENT_DATE - 90` |
| 5. Clientes acima da média (função) | CTE: **Index Scan** ordem_servico → GroupAggregate (chama `fn_valor_total_os`, que usa os_servico_pkey/os_peca_pkey); subconsulta AVG → Hash Join cliente | `idx_os_status_fechamento` | `cod_status AND data_fechamento` entre 01/01/2026 e 01/01/2027 |
| 6. Faturamento por forma (procedure) | **Bitmap Index Scan** pagamento → HashAggregate → Sort | `idx_pagamento_data` | `data_pagamento >= 01/01/2026 AND < 01/07/2026` (forma e valor do INCLUDE) |

Observações:
- **Index Only Scan**: o PostgreSQL responde só com o índice, sem ler a tabela, porque as colunas usadas
  estão na chave ou no `INCLUDE`.
- Nas tabelas pequenas (status_os, peca, fornecedor, funcionario, com 20 a 25 linhas) ler a tabela inteira
  (Seq Scan) é mais barato que usar um índice; os índices entram nas tabelas grandes.
- Na pergunta 6 o plano mostrado é o da consulta executada dentro de `pr_faturamento_periodo`
  (o `EXPLAIN` de um `CALL` não mostra o plano interno).
