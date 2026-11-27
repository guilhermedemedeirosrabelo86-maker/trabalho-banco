-- Teste do DDL: falha (RAISE EXCEPTION) se alguma expectativa não for atendida.
DO $$
DECLARE
  v_qt int;
  v_tabela text;
  v_cli int; v_tipo int; v_marca int; v_eqp int; v_cargo int; v_func int; v_status int;
  v_dt timestamp;
BEGIN
  -- 15 tabelas esperadas
  FOREACH v_tabela IN ARRAY ARRAY['cliente','cargo','funcionario','tipo_equipamento','marca','equipamento',
    'status_os','ordem_servico','laudo_tecnico','servico','os_servico','fornecedor','peca','os_peca','pagamento'] LOOP
    IF to_regclass('public.' || v_tabela) IS NULL THEN
      RAISE EXCEPTION 'FALHOU: tabela % não existe', v_tabela;
    END IF;
  END LOOP;

  SELECT count(*) INTO v_qt FROM information_schema.tables
   WHERE table_schema = 'public' AND table_type = 'BASE TABLE';
  IF v_qt <> 15 THEN RAISE EXCEPTION 'FALHOU: esperadas 15 tabelas, há %', v_qt; END IF;

  -- as 4 constraints: PK, FK, CHECK e DEFAULT
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE contype = 'p' AND connamespace = 'public'::regnamespace) THEN
    RAISE EXCEPTION 'FALHOU: sem PRIMARY KEY'; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE contype = 'f' AND connamespace = 'public'::regnamespace) THEN
    RAISE EXCEPTION 'FALHOU: sem FOREIGN KEY'; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE contype = 'c' AND connamespace = 'public'::regnamespace) THEN
    RAISE EXCEPTION 'FALHOU: sem CHECK'; END IF;
  IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema = 'public'
                  AND column_default IS NOT NULL AND is_identity = 'NO') THEN
    RAISE EXCEPTION 'FALHOU: sem DEFAULT'; END IF;

  -- todas as tabelas com PK
  SELECT count(*) INTO v_qt FROM information_schema.tables t
   WHERE t.table_schema = 'public' AND t.table_type = 'BASE TABLE'
     AND NOT EXISTS (SELECT 1 FROM information_schema.table_constraints c
                      WHERE c.table_name = t.table_name AND c.constraint_type = 'PRIMARY KEY');
  IF v_qt > 0 THEN RAISE EXCEPTION 'FALHOU: % tabela(s) sem PK', v_qt; END IF;

  -- CHECK de forma_pagamento barra valor fora da lista; DEFAULT de data_abertura no horário de Brasília
  BEGIN
    INSERT INTO cliente (nome, cpf_cnpj) VALUES ('Teste', '000.000.000-00') RETURNING cod_cliente INTO v_cli;
    INSERT INTO tipo_equipamento (nome) VALUES ('TipoTeste') RETURNING cod_tipo INTO v_tipo;
    INSERT INTO marca (nome) VALUES ('MarcaTeste') RETURNING cod_marca INTO v_marca;
    INSERT INTO equipamento (cod_cliente, cod_tipo, cod_marca) VALUES (v_cli, v_tipo, v_marca) RETURNING cod_equipamento INTO v_eqp;
    INSERT INTO cargo (nome) VALUES ('CargoTeste') RETURNING cod_cargo INTO v_cargo;
    INSERT INTO funcionario (cod_cargo, nome, cpf) VALUES (v_cargo, 'Func', '000.000.000-01') RETURNING cod_funcionario INTO v_func;
    INSERT INTO status_os (nome) VALUES ('StatusTeste') RETURNING cod_status INTO v_status;
    INSERT INTO ordem_servico (cod_cliente, cod_equipamento, cod_funcionario, cod_status, defeito_relatado)
    VALUES (v_cli, v_eqp, v_func, v_status, 'Não liga') RETURNING data_abertura INTO v_dt;
    IF abs(extract(epoch FROM v_dt - (now() AT TIME ZONE 'America/Sao_Paulo'))) > 300 THEN
      RAISE EXCEPTION 'FALHOU: data_abertura (%) não está no horário de Brasília', v_dt;
    END IF;
    BEGIN
      INSERT INTO pagamento (cod_os, forma_pagamento, valor) VALUES (currval(pg_get_serial_sequence('ordem_servico','cod_os')), 'cheque', 10);
      RAISE EXCEPTION 'FALHOU: CHECK de forma_pagamento não barrou ''cheque''';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    RAISE EXCEPTION USING ERRCODE = 'P0099', MESSAGE = 'desfazer';  -- desfaz os dados de teste
  EXCEPTION WHEN SQLSTATE 'P0099' THEN
    NULL;
  END;

  RAISE NOTICE 'teste_ddl: OK';
END $$;
