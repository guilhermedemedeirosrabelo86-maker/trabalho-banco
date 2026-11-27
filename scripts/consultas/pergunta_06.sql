/*==============================================================*/
/* Pergunta 6: Qual foi o faturamento do 1º semestre de 2026,   */
/*             separado por forma de pagamento?                 */
/* Estruturas: stored procedure pr_faturamento_periodo (cursor) */
/* Índice: idx_pagamento_data (data_pagamento) INCLUDE          */
/*         (forma_pagamento, valor) — index only scan           */
/*==============================================================*/

-- Resposta (no DBeaver, executar o script inteiro com Alt+X):
BEGIN;
CALL pr_faturamento_periodo('2026-01-01', '2026-06-30', 'cur_faturamento');
FETCH ALL FROM cur_faturamento;
COMMIT;

-- Consulta executada dentro da procedure (usada para mostrar o plano de execução):
-- CONSULTA INÍCIO
SELECT p.forma_pagamento,
       COUNT(*)::int                AS qt_pagamentos,
       SUM(p.valor)::numeric(12,2)  AS vl_total
  FROM pagamento p
 WHERE p.data_pagamento >= DATE '2026-01-01'
   AND p.data_pagamento <  DATE '2026-06-30' + 1
 GROUP BY p.forma_pagamento
 ORDER BY vl_total DESC;
-- CONSULTA FIM
