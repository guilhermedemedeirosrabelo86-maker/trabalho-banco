-- Teste do DML (popula_tabelas.sql): volume mínimo e coerência dos dados de exemplo.
DO $$
DECLARE
  v_tabela text;
  v_qt bigint;
BEGIN
  FOREACH v_tabela IN ARRAY ARRAY['uf','cidade','cliente','cliente_pf','cliente_pj','tecnico','marca',
    'tipo_equipamento','equipamento','ordem_servico','servico','os_servico','peca','os_peca',
    'forma_pagamento','pagamento'] LOOP
    EXECUTE format('SELECT count(*) FROM %I', v_tabela) INTO v_qt;
    IF v_qt < 20 THEN RAISE EXCEPTION 'FALHOU: tabela % tem só % linhas (mínimo 20)', v_tabela, v_qt; END IF;
  END LOOP;

  -- especialização coerente com tp_pessoa
  SELECT count(*) INTO v_qt FROM cliente c
   WHERE (c.tp_pessoa = 'F' AND (NOT EXISTS (SELECT 1 FROM cliente_pf f WHERE f.cd_cliente = c.cd_cliente)
                                  OR EXISTS (SELECT 1 FROM cliente_pj j WHERE j.cd_cliente = c.cd_cliente)))
      OR (c.tp_pessoa = 'J' AND (NOT EXISTS (SELECT 1 FROM cliente_pj j WHERE j.cd_cliente = c.cd_cliente)
                                  OR EXISTS (SELECT 1 FROM cliente_pf f WHERE f.cd_cliente = c.cd_cliente)));
  IF v_qt > 0 THEN RAISE EXCEPTION 'FALHOU: % cliente(s) com PF/PJ incoerente com tp_pessoa', v_qt; END IF;

  -- pagamentos apenas em OS concluídas, e OS concluídas pagas por completo
  SELECT count(*) INTO v_qt FROM pagamento p JOIN ordem_servico o ON o.cd_os = p.cd_os WHERE o.st_os <> 'C';
  IF v_qt > 0 THEN RAISE EXCEPTION 'FALHOU: % pagamento(s) em OS não concluída', v_qt; END IF;

  SELECT count(*) INTO v_qt FROM ordem_servico o
   WHERE o.st_os = 'C'
     AND COALESCE((SELECT SUM(vl_pagamento) FROM pagamento p WHERE p.cd_os = o.cd_os), 0) < fn_valor_total_os(o.cd_os);
  IF v_qt > 0 THEN RAISE EXCEPTION 'FALHOU: % OS concluída(s) sem pagamento total', v_qt; END IF;

  -- OS concluída tem entrega; OS não concluída não tem
  SELECT count(*) INTO v_qt FROM ordem_servico WHERE (st_os = 'C') <> (dt_entrega IS NOT NULL);
  IF v_qt > 0 THEN RAISE EXCEPTION 'FALHOU: % OS com dt_entrega incoerente com o status', v_qt; END IF;

  -- pergunta 4 precisa de peças abaixo do mínimo
  SELECT count(*) INTO v_qt FROM peca WHERE qt_estoque < qt_estoque_minimo;
  IF v_qt < 3 THEN RAISE EXCEPTION 'FALHOU: só % peça(s) abaixo do mínimo (esperado >= 3)', v_qt; END IF;

  -- OS distribuídas em pelo menos 10 meses (perguntas por período)
  SELECT count(DISTINCT date_trunc('month', dt_entrada)) INTO v_qt FROM ordem_servico;
  IF v_qt < 10 THEN RAISE EXCEPTION 'FALHOU: OS em só % mês(es)', v_qt; END IF;

  -- acentos gravados corretamente
  IF NOT EXISTS (SELECT 1 FROM cidade WHERE nm_cidade = 'Criciúma') THEN
    RAISE EXCEPTION 'FALHOU: cidade Criciúma (com acento) não encontrada';
  END IF;

  RAISE NOTICE 'teste_dml: OK';
END $$;
