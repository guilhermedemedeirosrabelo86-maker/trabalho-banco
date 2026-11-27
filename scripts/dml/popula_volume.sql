/*==============================================================*/
/* DML de volume: histórico de jan/2022 a nov/2025              */
/* Gera milhares de OS para que o otimizador use os índices nas */
/* perguntas de negócio (com poucas linhas ele sempre prefere   */
/* ler a tabela inteira). Executar depois de popula_tabelas.sql.*/
/* setseed deixa o resultado igual a cada execução.             */
/*==============================================================*/
SELECT setseed(0.2026);

/* EQUIPAMENTOS históricos dos mesmos 40 clientes */
INSERT INTO equipamento (cod_cliente, cod_tipo, cod_marca, modelo, numero_serie, data_cadastro)
SELECT 1 + floor(random() * 40)::int,
       1 + floor(random() * 5)::int,           -- desktop, notebook, impressora, servidor, monitor
       1 + floor(random() * 10)::int,          -- marcas de computador (Dell..Multilaser)
       'Modelo histórico ' || g,
       'HIS' || lpad(g::text, 6, '0'),
       DATE '2022-01-01'
  FROM generate_series(1, 3000) g;

/* ORDENS DE SERVIÇO históricas: 95% entregues, 5% canceladas */
INSERT INTO ordem_servico (cod_cliente, cod_equipamento, cod_funcionario, cod_status, data_abertura,
                           data_fechamento, defeito_relatado)
SELECT e.cod_cliente, e.cod_equipamento, x.cod_funcionario,
       (SELECT cod_status FROM status_os WHERE nome = CASE WHEN x.cancelada THEN 'Cancelada' ELSE 'Entregue' END),
       x.data_abertura,
       x.data_abertura + (1 + floor(random() * 10)::int) * interval '1 day' + interval '3 hours',
       'Atendimento histórico'
  FROM (SELECT (SELECT max(cod_equipamento) FROM equipamento) - floor(random() * 3000)::int AS cod_equipamento,
               (ARRAY[2, 4, 6, 8, 14, 18])[1 + floor(random() * 6)::int]                    AS cod_funcionario,
               (timestamp '2022-01-03 08:00' + floor(random() * 1420) * interval '1 day'
                                             + floor(random() * 10) * interval '1 hour')  AS data_abertura,
               random() < 0.05                                                             AS cancelada
          FROM generate_series(1, 20000)) x
  JOIN equipamento e ON e.cod_equipamento = x.cod_equipamento;

/* LAUDOS das OS históricas, feitos pelos técnicos */
INSERT INTO laudo_tecnico (cod_os, cod_funcionario, diagnostico, solucao, data_laudo)
SELECT o.cod_os,
       (SELECT f.cod_funcionario FROM funcionario f JOIN cargo c ON c.cod_cargo = f.cod_cargo
         WHERE c.nome LIKE 'Técnico%' AND f.ativo
         ORDER BY f.cod_funcionario OFFSET (o.cod_os % 8) LIMIT 1),
       'Diagnóstico histórico',
       CASE WHEN s.nome = 'Entregue' THEN 'Reparo realizado.' END,
       o.data_abertura + interval '2 hours'
  FROM ordem_servico o
  JOIN status_os s ON s.cod_status = o.cod_status
 WHERE o.defeito_relatado = 'Atendimento histórico';

/* SERVIÇOS das OS históricas: 1 serviço cada (diagnóstico nas canceladas) */
INSERT INTO os_servico (cod_os, cod_servico, quantidade, valor_unitario)
SELECT o.cod_os, v.cod_servico, 1, v.valor_padrao
  FROM (SELECT o.cod_os,
               CASE WHEN s.nome = 'Cancelada' THEN 1 ELSE 2 + floor(random() * 21)::int END AS cod_servico
          FROM ordem_servico o JOIN status_os s ON s.cod_status = o.cod_status
         WHERE o.defeito_relatado = 'Atendimento histórico') o
  JOIN servico v ON v.cod_servico = o.cod_servico;

/* PEÇAS das OS históricas: metade das entregues usou 1 peça.   */
/* O estoque é reposto antes (compras do período) para o        */
/* gatilho de baixa não bloquear.                               */
CREATE TEMP TABLE tmp_os_peca AS
SELECT o.cod_os, 1 + floor(random() * 25)::int AS cod_peca, 1 AS quantidade
  FROM ordem_servico o JOIN status_os s ON s.cod_status = o.cod_status
 WHERE o.defeito_relatado = 'Atendimento histórico' AND s.nome = 'Entregue' AND random() < 0.5;

UPDATE peca p
   SET qtd_estoque = p.qtd_estoque + t.qtd_total
  FROM (SELECT cod_peca, SUM(quantidade) AS qtd_total FROM tmp_os_peca GROUP BY cod_peca) t
 WHERE p.cod_peca = t.cod_peca;

INSERT INTO os_peca (cod_os, cod_peca, quantidade, valor_unitario)
SELECT t.cod_os, t.cod_peca, t.quantidade, p.preco_venda
  FROM tmp_os_peca t JOIN peca p ON p.cod_peca = t.cod_peca;

DROP TABLE tmp_os_peca;

/* VALOR TOTAL e PAGAMENTO das OS históricas entregues */
UPDATE ordem_servico o
   SET valor_total = fn_valor_total_os(o.cod_os)
  FROM status_os s
 WHERE s.cod_status = o.cod_status AND s.nome = 'Entregue' AND o.defeito_relatado = 'Atendimento histórico';

INSERT INTO pagamento (cod_os, forma_pagamento, valor, parcelas, data_pagamento)
SELECT o.cod_os,
       (ARRAY['dinheiro','pix','pix','debito','credito','boleto'])[1 + floor(random() * 6)::int],
       o.valor_total, 1, o.data_fechamento
  FROM ordem_servico o JOIN status_os s ON s.cod_status = o.cod_status
 WHERE o.defeito_relatado = 'Atendimento histórico' AND s.nome = 'Entregue';

/* reordena fisicamente as tabelas pela PK (índices marcados em cluster_pk.sql) e atualiza estatísticas */
CLUSTER;
ANALYZE;
