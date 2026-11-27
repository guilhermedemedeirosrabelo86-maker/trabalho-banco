-- Teste do DML (popula_tabelas.sql): volume mínimo e coerência dos dados de exemplo.
DO $$
DECLARE
  v_tabela text;
  v_qt bigint;
BEGIN
  FOREACH v_tabela IN ARRAY ARRAY['cliente','cargo','funcionario','tipo_equipamento','marca','equipamento',
    'status_os','ordem_servico','laudo_tecnico','servico','os_servico','fornecedor','peca','os_peca','pagamento'] LOOP
    EXECUTE format('SELECT count(*) FROM %I', v_tabela) INTO v_qt;
    IF v_qt < 20 THEN RAISE EXCEPTION 'FALHOU: tabela % tem só % linhas (mínimo 20)', v_tabela, v_qt; END IF;
  END LOOP;

  -- dados de apoio do modelo do grupo presentes
  IF (SELECT count(*) FROM status_os WHERE nome IN ('Aberta','Em análise','Aguardando peça','Em manutenção',
        'Concluída','Entregue','Cancelada')) <> 7 THEN RAISE EXCEPTION 'FALHOU: status_os sem os 7 status iniciais'; END IF;

  -- o cliente da OS é o dono do equipamento
  SELECT count(*) INTO v_qt FROM ordem_servico o JOIN equipamento e ON e.cod_equipamento = o.cod_equipamento
   WHERE e.cod_cliente <> o.cod_cliente;
  IF v_qt > 0 THEN RAISE EXCEPTION 'FALHOU: % OS com cliente diferente do dono do equipamento', v_qt; END IF;

  -- pagamentos só em OS entregues; OS entregue tem fechamento, valor_total = função e pagamento completo
  SELECT count(*) INTO v_qt FROM pagamento p JOIN ordem_servico o ON o.cod_os = p.cod_os
    JOIN status_os s ON s.cod_status = o.cod_status WHERE s.nome <> 'Entregue';
  IF v_qt > 0 THEN RAISE EXCEPTION 'FALHOU: % pagamento(s) em OS não entregue', v_qt; END IF;

  SELECT count(*) INTO v_qt FROM ordem_servico o JOIN status_os s ON s.cod_status = o.cod_status
   WHERE s.nome = 'Entregue'
     AND (o.data_fechamento IS NULL OR o.valor_total <> fn_valor_total_os(o.cod_os)
          OR COALESCE((SELECT SUM(valor) FROM pagamento p WHERE p.cod_os = o.cod_os), 0) < o.valor_total);
  IF v_qt > 0 THEN RAISE EXCEPTION 'FALHOU: % OS entregue(s) incoerente(s)', v_qt; END IF;

  -- OS ainda em andamento não tem data de fechamento
  SELECT count(*) INTO v_qt FROM ordem_servico o JOIN status_os s ON s.cod_status = o.cod_status
   WHERE s.nome NOT IN ('Entregue', 'Cancelada') AND o.data_fechamento IS NOT NULL;
  IF v_qt > 0 THEN RAISE EXCEPTION 'FALHOU: % OS em andamento com data de fechamento', v_qt; END IF;

  -- laudos feitos por técnicos
  SELECT count(*) INTO v_qt FROM laudo_tecnico l JOIN funcionario f ON f.cod_funcionario = l.cod_funcionario
    JOIN cargo c ON c.cod_cargo = f.cod_cargo WHERE c.nome NOT ILIKE 'Técnico%';
  IF v_qt > 0 THEN RAISE EXCEPTION 'FALHOU: % laudo(s) feito(s) por quem não é técnico', v_qt; END IF;

  -- pergunta 4 precisa de peças abaixo do mínimo
  SELECT count(*) INTO v_qt FROM peca WHERE qtd_estoque < estoque_minimo;
  IF v_qt < 3 THEN RAISE EXCEPTION 'FALHOU: só % peça(s) abaixo do mínimo (esperado >= 3)', v_qt; END IF;

  -- OS distribuídas em pelo menos 10 meses
  SELECT count(DISTINCT date_trunc('month', data_abertura)) INTO v_qt FROM ordem_servico;
  IF v_qt < 10 THEN RAISE EXCEPTION 'FALHOU: OS em só % mês(es)', v_qt; END IF;

  -- acentos gravados corretamente
  IF NOT EXISTS (SELECT 1 FROM cliente WHERE cidade = 'Criciúma') THEN
    RAISE EXCEPTION 'FALHOU: cidade Criciúma (com acento) não encontrada';
  END IF;

  RAISE NOTICE 'teste_dml: OK';
END $$;
