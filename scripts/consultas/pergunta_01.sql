/*==============================================================*/
/* Pergunta 1: Quais os 5 serviços que mais faturaram no        */
/*             último semestre?                                 */
/* Estruturas: JOIN, GROUP BY, ORDER BY + LIMIT (top 5)         */
/* Índices: idx_os_status_fechamento (OS entregues no período) e */
/*          os_servico_pkey (itens da OS pela PK)               */
/*==============================================================*/
-- CONSULTA INÍCIO
SELECT s.nome                                AS servico,
       SUM(i.quantidade)                     AS qt_execucoes,
       SUM(i.quantidade * i.valor_unitario)  AS vl_faturado
  FROM ordem_servico o
  JOIN status_os st  ON st.cod_status = o.cod_status
  JOIN os_servico i  ON i.cod_os = o.cod_os
  JOIN servico s     ON s.cod_servico = i.cod_servico
 WHERE st.nome = 'Entregue'
   AND o.data_fechamento >= CURRENT_DATE - INTERVAL '6 months'
 GROUP BY s.nome
 ORDER BY vl_faturado DESC
 LIMIT 5;
-- CONSULTA FIM
