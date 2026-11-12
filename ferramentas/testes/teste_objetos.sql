-- Teste da função, do trigger e das procedures. Todos os dados de teste são desfeitos no final.
-- Códigos de erro do sistema: P5001 estoque insuficiente | P5002 período inválido |
-- P5003 OS inexistente | P5004 OS já concluída/cancelada | P5005 pagamento insuficiente
DO $$
DECLARE
  v_uf smallint; v_cid smallint; v_cli int; v_mar smallint; v_tip smallint; v_eqp int; v_tec smallint;
  v_os int; v_os_vazia int; v_srv smallint; v_pa smallint; v_pb smallint; v_fp smallint;
  v_qt_a smallint; v_qt_b smallint; v_st char(1); v_dt timestamp; v_cur refcursor := 'cur_teste';
  v_erro text;
BEGIN
  INSERT INTO uf (sg_uf, nm_uf) VALUES ('ZZ', 'Teste') RETURNING cd_uf INTO v_uf;
  INSERT INTO cidade (nm_cidade, cd_uf) VALUES ('Teste', v_uf) RETURNING cd_cidade INTO v_cid;
  INSERT INTO cliente (nm_cliente, nr_telefone, ds_logradouro, nr_endereco, nm_bairro, nr_cep, cd_cidade, tp_pessoa)
  VALUES ('Teste', '48999999999', 'Rua A', '1', 'Centro', '88800000', v_cid, 'F') RETURNING cd_cliente INTO v_cli;
  INSERT INTO marca (nm_marca) VALUES ('MarcaTeste') RETURNING cd_marca INTO v_mar;
  INSERT INTO tipo_equipamento (ds_tipo_equipamento) VALUES ('TipoTeste') RETURNING cd_tipo_equipamento INTO v_tip;
  INSERT INTO equipamento (cd_cliente, cd_marca, cd_tipo_equipamento, ds_modelo)
  VALUES (v_cli, v_mar, v_tip, 'Modelo') RETURNING cd_equipamento INTO v_eqp;
  INSERT INTO tecnico (nm_tecnico, nr_cpf, ds_especialidade, dt_admissao, vl_salario)
  VALUES ('Tec', '00000000000', 'Geral', CURRENT_DATE, 1000) RETURNING cd_tecnico INTO v_tec;
  INSERT INTO ordem_servico (cd_equipamento, cd_tecnico, ds_defeito_relatado)
  VALUES (v_eqp, v_tec, 'Não liga') RETURNING cd_os INTO v_os;
  INSERT INTO ordem_servico (cd_equipamento, cd_tecnico, ds_defeito_relatado)
  VALUES (v_eqp, v_tec, 'Sem itens') RETURNING cd_os INTO v_os_vazia;
  INSERT INTO servico (nm_servico, vl_base, qt_tempo_estimado_min) VALUES ('ServicoTeste', 100, 60) RETURNING cd_servico INTO v_srv;
  INSERT INTO peca (nm_peca, vl_unitario, qt_estoque) VALUES ('PecaA', 25.50, 5) RETURNING cd_peca INTO v_pa;
  INSERT INTO peca (nm_peca, vl_unitario, qt_estoque) VALUES ('PecaB', 10.00, 3) RETURNING cd_peca INTO v_pb;
  INSERT INTO forma_pagamento (ds_forma_pagamento) VALUES ('FormaTeste') RETURNING cd_forma_pagamento INTO v_fp;

  -- 1) fn_valor_total_os: OS sem itens = 0.00
  IF fn_valor_total_os(v_os_vazia) IS DISTINCT FROM 0.00 THEN
    RAISE EXCEPTION 'FALHOU: OS sem itens deveria valer 0.00, valeu %', fn_valor_total_os(v_os_vazia);
  END IF;

  -- 2) trigger: insert de 2 linhas de uma vez baixa as duas peças
  INSERT INTO os_servico (cd_os, cd_servico, vl_cobrado) VALUES (v_os, v_srv, 100.00);
  INSERT INTO os_peca (cd_os, cd_peca, qt_peca, vl_unitario) VALUES (v_os, v_pa, 2, 25.50), (v_os, v_pb, 1, 0.00);
  SELECT qt_estoque INTO v_qt_a FROM peca WHERE cd_peca = v_pa;
  SELECT qt_estoque INTO v_qt_b FROM peca WHERE cd_peca = v_pb;
  IF v_qt_a <> 3 OR v_qt_b <> 2 THEN
    RAISE EXCEPTION 'FALHOU: estoque esperado A=3 B=2, obtido A=% B=%', v_qt_a, v_qt_b;
  END IF;

  -- 3) fn_valor_total_os: 1 serviço de 100.00 + 2 x 25.50 + 1 x 0.00 = 151.00
  IF fn_valor_total_os(v_os) IS DISTINCT FROM 151.00 THEN
    RAISE EXCEPTION 'FALHOU: total esperado 151.00, obtido %', fn_valor_total_os(v_os);
  END IF;

  -- 4) trigger: estoque insuficiente bloqueia e não altera nada
  BEGIN
    INSERT INTO os_peca (cd_os, cd_peca, qt_peca, vl_unitario) VALUES (v_os_vazia, v_pa, 10, 25.50);
    RAISE EXCEPTION 'FALHOU: trigger não bloqueou estoque insuficiente';
  EXCEPTION WHEN SQLSTATE 'P5001' THEN NULL;
  END;
  SELECT qt_estoque INTO v_qt_a FROM peca WHERE cd_peca = v_pa;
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

  -- 7) pr_finalizar_os: com pagamento suficiente conclui e grava entrega
  INSERT INTO pagamento (cd_os, cd_forma_pagamento, vl_pagamento) VALUES (v_os, v_fp, 151.00);
  CALL pr_finalizar_os(v_os);
  SELECT st_os, dt_entrega INTO v_st, v_dt FROM ordem_servico WHERE cd_os = v_os;
  IF v_st <> 'C' OR v_dt IS NULL THEN
    RAISE EXCEPTION 'FALHOU: OS deveria estar C com entrega, está % / %', v_st, v_dt;
  END IF;

  -- 8) pr_finalizar_os: finalizar de novo -> P5004
  BEGIN
    CALL pr_finalizar_os(v_os);
    RAISE EXCEPTION 'FALHOU: finalizou OS já concluída';
  EXCEPTION WHEN SQLSTATE 'P5004' THEN NULL;
  END;

  -- 9) pr_faturamento_periodo: período invertido -> P5002
  BEGIN
    CALL pr_faturamento_periodo('2026-12-01', '2026-01-01', v_cur);
    RAISE EXCEPTION 'FALHOU: aceitou período invertido';
  EXCEPTION WHEN SQLSTATE 'P5002' THEN NULL;
  END;

  -- 10) pr_faturamento_periodo: devolve a forma de teste com 1 pagamento de 151.00 hoje
  DECLARE
    r record; v_achou boolean := false;
  BEGIN
    CALL pr_faturamento_periodo(CURRENT_DATE, CURRENT_DATE, v_cur);
    LOOP
      FETCH v_cur INTO r;
      EXIT WHEN NOT FOUND;
      IF r.ds_forma_pagamento = 'FormaTeste' THEN
        v_achou := true;
        IF r.qt_pagamentos <> 1 OR r.vl_total <> 151.00 THEN
          RAISE EXCEPTION 'FALHOU: faturamento esperado 1 / 151.00, obtido % / %', r.qt_pagamentos, r.vl_total;
        END IF;
      END IF;
    END LOOP;
    CLOSE v_cur;
    IF NOT v_achou THEN RAISE EXCEPTION 'FALHOU: forma de teste não apareceu no faturamento'; END IF;
  END;

  RAISE EXCEPTION USING ERRCODE = 'P0099', MESSAGE = 'desfazer';
EXCEPTION WHEN SQLSTATE 'P0099' THEN
  RAISE NOTICE 'teste_objetos: OK';
END $$;
