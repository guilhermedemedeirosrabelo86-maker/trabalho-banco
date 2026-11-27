/*==============================================================*/
/* Pergunta 4: Quais peças estão abaixo do estoque mínimo,      */
/*             quantas unidades saíram nos últimos 90 dias e de */
/*             qual fornecedor comprar?                         */
/* Estruturas: subconsulta correlacionada, JOIN                 */
/* Índices: idx_os_peca_peca (saídas da peça) e                 */
/*          idx_os_data_abertura (OS dos últimos 90 dias)       */
/*==============================================================*/
-- CONSULTA INÍCIO
SELECT p.nome            AS peca,
       p.qtd_estoque,
       p.estoque_minimo,
       (SELECT COALESCE(SUM(op.quantidade), 0)
          FROM os_peca op
          JOIN ordem_servico o ON o.cod_os = op.cod_os
         WHERE op.cod_peca = p.cod_peca
           AND o.data_abertura >= CURRENT_DATE - 90) AS qt_saida_90_dias,
       f.nome            AS fornecedor,
       f.telefone
  FROM peca p
  JOIN fornecedor f ON f.cod_fornecedor = p.cod_fornecedor
 WHERE p.qtd_estoque < p.estoque_minimo
 ORDER BY qt_saida_90_dias DESC, p.nome;
-- CONSULTA FIM
