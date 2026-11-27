/*==============================================================*/
/* Pergunta 2: Qual o ranking mensal dos técnicos por           */
/*             quantidade de OS entregues no ano atual?         */
/* Estruturas: CTE, JOIN, função de janela DENSE_RANK() OVER    */
/*             (PARTITION BY mês)                               */
/* Índices: idx_os_status_fechamento e idx_laudo_os (laudo da OS) */
/*==============================================================*/
-- CONSULTA INÍCIO
WITH os_mes AS (
   SELECT date_trunc('month', o.data_fechamento)::date AS mes,
          l.cod_funcionario,
          COUNT(DISTINCT o.cod_os) AS qt_os_entregues
     FROM ordem_servico o
     JOIN status_os st     ON st.cod_status = o.cod_status
     JOIN laudo_tecnico l  ON l.cod_os = o.cod_os
    WHERE st.nome = 'Entregue'
      AND o.data_fechamento >= date_trunc('year', CURRENT_DATE)
    GROUP BY 1, 2
)
SELECT to_char(m.mes, 'MM/YYYY') AS mes,
       DENSE_RANK() OVER (PARTITION BY m.mes ORDER BY m.qt_os_entregues DESC) AS posicao,
       f.nome AS tecnico,
       m.qt_os_entregues
  FROM os_mes m
  JOIN funcionario f ON f.cod_funcionario = m.cod_funcionario
 ORDER BY m.mes, posicao, f.nome;
-- CONSULTA FIM
