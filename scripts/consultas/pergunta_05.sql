/*==============================================================*/
/* Pergunta 5: Quais clientes gastaram acima da média dos       */
/*             clientes em 2026?                                */
/* Estruturas: função fn_valor_total_os, CTE, subconsulta (média), */
/*             JOIN                                             */
/* Índices: idx_os_status_fechamento (OS entregues no ano) e, dentro */
/*          da função, os_servico_pkey / os_peca_pkey           */
/*==============================================================*/
-- CONSULTA INÍCIO
WITH gasto_cliente AS (
   SELECT o.cod_cliente,
          COUNT(*)                         AS qt_os,
          SUM(fn_valor_total_os(o.cod_os)) AS vl_gasto
     FROM ordem_servico o
     JOIN status_os st ON st.cod_status = o.cod_status
    WHERE st.nome = 'Entregue'
      AND o.data_fechamento >= DATE '2026-01-01'
      AND o.data_fechamento <  DATE '2027-01-01'
    GROUP BY o.cod_cliente
)
SELECT c.nome,
       c.cpf_cnpj,
       g.qt_os,
       g.vl_gasto
  FROM gasto_cliente g
  JOIN cliente c ON c.cod_cliente = g.cod_cliente
 WHERE g.vl_gasto > (SELECT AVG(vl_gasto) FROM gasto_cliente)
 ORDER BY g.vl_gasto DESC;
-- CONSULTA FIM
