-- Teste da função, do trigger e das procedures. Todos os dados de teste são desfeitos no final.
-- Códigos de erro do sistema: P5001 estoque insuficiente | P5002 período inválido |
-- P5003 OS inexistente | P5004 OS já entregue/cancelada | P5005 pagamento insuficiente
DO $$
DECLARE
  v_cli int; v_tipo int; v_marca int; v_eqp int; v_cargo int; v_func int; v_aberta int;
  v_os int; v_os_vazia int; v_srv int; v_forn int; v_pa int; v_pb int;
  v_qt_a int; v_qt_b int; v_status text; v_fech timestamp; v_total numeric; v_cur refcursor := 'cur_teste';
BEGIN
  -- status usados pelas procedures (o DML cria os mesmos nomes)
  INSERT INTO status_os (nome) SELECT s FROM unnest(ARRAY['Aberta','Entregue','Cancelada']) s
   WHERE NOT EXISTS (SELECT 1 FROM status_os WHERE nome = s);
  SELECT cod_status INTO v_aberta FROM status_os WHERE nome = 'Aberta';

  INSERT INTO cliente (nome, cpf_cnpj) VALUES ('Teste', '000.000.000-00') RETURNING cod_cliente INTO v_cli;
  INSERT INTO tipo_equipamento (nome) VALUES ('TipoTeste') RETURNING cod_tipo INTO v_tipo;
  INSERT INTO marca (nome) VALUES ('MarcaTeste') RETURNING cod_marca INTO v_marca;
  INSERT INTO equipamento (cod_cliente, cod_tipo, cod_marca) VALUES (v_cli, v_tipo, v_marca) RETURNING cod_equipamento INTO v_eqp;
  INSERT INTO cargo (nome) VALUES ('CargoTeste') RETURNING cod_cargo INTO v_cargo;
  INSERT INTO funcionario (cod_cargo, nome, cpf) VALUES (v_cargo, 'Func', '000.000.000-01') RETURNING cod_funcionario INTO v_func;
  INSERT INTO ordem_servico (cod_cliente, cod_equipamento, cod_funcionario, cod_status, defeito_relatado)
  VALUES (v_cli, v_eqp, v_func, v_aberta, 'Não liga') RETURNING cod_os INTO v_os;
  INSERT INTO ordem_servico (cod_cliente, cod_equipamento, cod_funcionario, cod_status, defeito_relatado)
  VALUES (v_cli, v_eqp, v_func, v_aberta, 'Sem itens') RETURNING cod_os INTO v_os_vazia;
  INSERT INTO servico (nome, valor_padrao) VALUES ('ServicoTeste', 100) RETURNING cod_servico INTO v_srv;
  INSERT INTO fornecedor (nome, cnpj) VALUES ('FornTeste', '00.000.000/0000-00') RETURNING cod_fornecedor INTO v_forn;
  INSERT INTO peca (cod_fornecedor, nome, preco_custo, preco_venda, qtd_estoque) VALUES (v_forn, 'PecaA', 10, 25.50, 5) RETURNING cod_peca INTO v_pa;
  INSERT INTO peca (cod_fornecedor, nome, preco_custo, preco_venda, qtd_estoque) VALUES (v_forn, 'PecaB', 5, 10.00, 3) RETURNING cod_peca INTO v_pb;

  -- 1) fn_valor_total_os: OS sem itens = 0.00
  IF fn_valor_total_os(v_os_vazia) IS DISTINCT FROM 0.00 THEN
    RAISE EXCEPTION 'FALHOU: OS sem itens deveria valer 0.00, valeu %', fn_valor_total_os(v_os_vazia);
  END IF;

  -- 2) trigger: insert de 2 linhas de uma vez baixa as duas peças pela quantidade
  INSERT INTO os_servico (cod_os, cod_servico, quantidade, valor_unitario) VALUES (v_os, v_srv, 1, 100.00);
  INSERT INTO os_peca (cod_os, cod_peca, quantidade, valor_unitario) VALUES (v_os, v_pa, 2, 25.50), (v_os, v_pb, 1, 0.00);
  SELECT qtd_estoque INTO v_qt_a FROM peca WHERE cod_peca = v_pa;
  SELECT qtd_estoque INTO v_qt_b FROM peca WHERE cod_peca = v_pb;
  IF v_qt_a <> 3 OR v_qt_b <> 2 THEN
    RAISE EXCEPTION 'FALHOU: estoque esperado A=3 B=2, obtido A=% B=%', v_qt_a, v_qt_b;
  END IF;

  -- 3) fn_valor_total_os: 1 x 100.00 + 2 x 25.50 + 1 x 0.00 = 151.00
  IF fn_valor_total_os(v_os) IS DISTINCT FROM 151.00 THEN
    RAISE EXCEPTION 'FALHOU: total esperado 151.00, obtido %', fn_valor_total_os(v_os);
  END IF;

  -- 4) trigger: estoque insuficiente bloqueia e não altera nada
  BEGIN
    INSERT INTO os_peca (cod_os, cod_peca, quantidade, valor_unitario) VALUES (v_os_vazia, v_pa, 10, 25.50);
    RAISE EXCEPTION 'FALHOU: trigger não bloqueou estoque insuficiente';
  EXCEPTION WHEN SQLSTATE 'P5001' THEN NULL;
  END;
  SELECT qtd_estoque INTO v_qt_a FROM peca WHERE cod_peca = v_pa;
  IF v_qt_a <> 3 THEN RAISE EXCEPTION 'FALHOU: estoque mudou após bloqueio (%)', v_qt_a; END IF;

  -- 5) pr_finalizar_os: sem pagamento suficiente -> P5005
  BEGIN
    CALL pr_finalizar_os(v_os);
    RAISE EXCEPTION 'FALHOU: finalizou OS sem pagamento';
  EXCEPTION WHEN SQLSTATE 'P5005' THEN NULL;
  END;

  -- 6) pr_finalizar_os: OS inexistente -> P5003
  BEGIN
    CALL pr_finalizar_os(-1);
    RAISE EXCEPTION 'FALHOU: aceitou OS inexistente';
  EXCEPTION WHEN SQLSTATE 'P5003' THEN NULL;
  END;

  -- 7) pr_finalizar_os: com pagamento suficiente -> status Entregue, fechamento e valor_total gravados
  INSERT INTO pagamento (cod_os, forma_pagamento, valor) VALUES (v_os, 'pix', 151.00);
  CALL pr_finalizar_os(v_os);
  SELECT s.nome, o.data_fechamento, o.valor_total INTO v_status, v_fech, v_total
    FROM ordem_servico o JOIN status_os s ON s.cod_status = o.cod_status WHERE o.cod_os = v_os;
  IF v_status <> 'Entregue' OR v_fech IS NULL OR v_total <> 151.00 THEN
    RAISE EXCEPTION 'FALHOU: OS deveria estar Entregue/fechada/151.00, está % / % / %', v_status, v_fech, v_total;
  END IF;

  -- 8) pr_finalizar_os: finalizar de novo -> P5004
  BEGIN
    CALL pr_finalizar_os(v_os);
    RAISE EXCEPTION 'FALHOU: finalizou OS já entregue';
  EXCEPTION WHEN SQLSTATE 'P5004' THEN NULL;
  END;

  -- 9) pr_faturamento_periodo: período invertido -> P5002
  BEGIN
    CALL pr_faturamento_periodo('2026-12-01', '2026-01-01', v_cur);
    RAISE EXCEPTION 'FALHOU: aceitou período invertido';
  EXCEPTION WHEN SQLSTATE 'P5002' THEN NULL;
  END;

  -- 10) pr_faturamento_periodo: pagamento de teste (pix, 151.00, hoje) aparece no faturamento de hoje
  DECLARE
    r record; v_achou boolean := false;
  BEGIN
    CALL pr_faturamento_periodo(CURRENT_DATE, CURRENT_DATE, v_cur);
    LOOP
      FETCH v_cur INTO r;
      EXIT WHEN NOT FOUND;
      IF r.forma_pagamento = 'pix' THEN
        v_achou := r.vl_total >= 151.00 AND r.qt_pagamentos >= 1;
      END IF;
    END LOOP;
    CLOSE v_cur;
    IF NOT v_achou THEN RAISE EXCEPTION 'FALHOU: pagamento pix de teste não apareceu no faturamento'; END IF;
  END;

  RAISE EXCEPTION USING ERRCODE = 'P0099', MESSAGE = 'desfazer';
EXCEPTION WHEN SQLSTATE 'P0099' THEN
  RAISE NOTICE 'teste_objetos: OK';
END $$;
