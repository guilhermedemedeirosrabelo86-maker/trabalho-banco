/*==============================================================*/
/* Pergunta 1: Quais os 5 serviços que mais faturaram no        */
/*             último semestre?                                 */
/* Estruturas: JOIN, GROUP BY, ORDER BY + LIMIT (top 5)         */
/* Índices: idx_ordem_servico_concluidas_dt_entrega (OS         */
/*          concluídas no período) e idx_os_servico_cd_os       */
/*          (busca os serviços de cada OS sem ler a tabela)     */
/*==============================================================*/
-- CONSULTA INÍCIO
SELECT s.nm_servico,
       COUNT(*)            AS qt_execucoes,
       SUM(os.vl_cobrado)  AS vl_faturado
  FROM ordem_servico o
  JOIN os_servico os ON os.cd_os = o.cd_os
  JOIN servico s     ON s.cd_servico = os.cd_servico
 WHERE o.st_os = 'C'
   AND o.dt_entrega >= CURRENT_DATE - INTERVAL '6 months'
 GROUP BY s.nm_servico
 ORDER BY vl_faturado DESC
 LIMIT 5;
-- CONSULTA FIM
