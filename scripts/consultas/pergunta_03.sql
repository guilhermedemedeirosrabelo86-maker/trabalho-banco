/*==============================================================*/
/* Pergunta 3: Qual o tempo médio de reparo, em dias, por tipo  */
/*             de equipamento nos últimos 12 meses?             */
/* Estruturas: CTE, JOIN, funções de agregação                  */
/* Índice: idx_os_status_fechamento (status + fechamento, com   */
/*         data_abertura e cod_equipamento no INCLUDE)          */
/*==============================================================*/
-- CONSULTA INÍCIO
WITH reparos AS (
   SELECT o.cod_equipamento,
          EXTRACT(EPOCH FROM (o.data_fechamento - o.data_abertura)) / 86400.0 AS qt_dias
     FROM ordem_servico o
     JOIN status_os st ON st.cod_status = o.cod_status
    WHERE st.nome = 'Entregue'
      AND o.data_fechamento >= CURRENT_DATE - INTERVAL '12 months'
)
SELECT t.nome                              AS tipo_equipamento,
       COUNT(*)                            AS qt_reparos,
       ROUND(AVG(r.qt_dias)::numeric, 1)   AS qt_media_dias
  FROM reparos r
  JOIN equipamento e       ON e.cod_equipamento = r.cod_equipamento
  JOIN tipo_equipamento t  ON t.cod_tipo = e.cod_tipo
 GROUP BY t.nome
 ORDER BY qt_media_dias DESC;
-- CONSULTA FIM
