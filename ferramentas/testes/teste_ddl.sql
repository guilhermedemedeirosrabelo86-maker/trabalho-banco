-- Teste do DDL: falha (RAISE EXCEPTION) se alguma expectativa não for atendida.
DO $$
DECLARE
  v_qt int;
  v_tabela text;
  v_dt timestamp;
BEGIN
  -- 16 tabelas esperadas
  FOREACH v_tabela IN ARRAY ARRAY['uf','cidade','cliente','cliente_pf','cliente_pj','tecnico','marca',
    'tipo_equipamento','equipamento','ordem_servico','servico','os_servico','peca','os_peca',
    'forma_pagamento','pagamento'] LOOP
    IF to_regclass('public.' || v_tabela) IS NULL THEN
      RAISE EXCEPTION 'FALHOU: tabela % não existe', v_tabela;
    END IF;
  END LOOP;

  SELECT count(*) INTO v_qt FROM information_schema.tables
   WHERE table_schema = 'public' AND table_type = 'BASE TABLE';
  IF v_qt <> 16 THEN RAISE EXCEPTION 'FALHOU: esperadas 16 tabelas, há %', v_qt; END IF;

  -- as 4 constraints: PK (p), FK (f), CHECK (c) e DEFAULT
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

  -- CHECK de tp_pessoa barra valor inválido
  BEGIN
    INSERT INTO uf (sg_uf, nm_uf) VALUES ('ZZ', 'Teste');
    INSERT INTO cidade (nm_cidade, cd_uf) VALUES ('Teste', currval(pg_get_serial_sequence('uf','cd_uf')));
    INSERT INTO cliente (nm_cliente, nr_telefone, ds_logradouro, nr_endereco, nm_bairro, nr_cep, cd_cidade, tp_pessoa)
    VALUES ('Teste', '48999999999', 'Rua A', '1', 'Centro', '88800000',
            currval(pg_get_serial_sequence('cidade','cd_cidade')), 'Z');
    RAISE EXCEPTION 'FALHOU: CHECK de tp_pessoa não barrou ''Z''';
  EXCEPTION WHEN check_violation THEN
    NULL; -- esperado (bloco desfeito automaticamente)
  END;

  -- DEFAULT de dt_entrada em horário de Brasília (não UTC)
  BEGIN
    INSERT INTO uf (sg_uf, nm_uf) VALUES ('ZZ', 'Teste');
    INSERT INTO cidade (nm_cidade, cd_uf) VALUES ('Teste', currval(pg_get_serial_sequence('uf','cd_uf')));
    INSERT INTO cliente (nm_cliente, nr_telefone, ds_logradouro, nr_endereco, nm_bairro, nr_cep, cd_cidade, tp_pessoa)
    VALUES ('Teste', '48999999999', 'Rua A', '1', 'Centro', '88800000',
            currval(pg_get_serial_sequence('cidade','cd_cidade')), 'F');
    INSERT INTO marca (nm_marca) VALUES ('MarcaTeste');
    INSERT INTO tipo_equipamento (ds_tipo_equipamento) VALUES ('TipoTeste');
    INSERT INTO equipamento (cd_cliente, cd_marca, cd_tipo_equipamento, ds_modelo)
    VALUES (currval(pg_get_serial_sequence('cliente','cd_cliente')), currval(pg_get_serial_sequence('marca','cd_marca')),
            currval(pg_get_serial_sequence('tipo_equipamento','cd_tipo_equipamento')), 'Modelo');
    INSERT INTO tecnico (nm_tecnico, nr_cpf, ds_especialidade, dt_admissao, vl_salario)
    VALUES ('Tec', '00000000000', 'Geral', CURRENT_DATE, 1000);
    INSERT INTO ordem_servico (cd_equipamento, cd_tecnico, ds_defeito_relatado)
    VALUES (currval(pg_get_serial_sequence('equipamento','cd_equipamento')),
            currval(pg_get_serial_sequence('tecnico','cd_tecnico')), 'Não liga')
    RETURNING dt_entrada INTO v_dt;
    IF abs(extract(epoch FROM v_dt - (now() AT TIME ZONE 'America/Sao_Paulo'))) > 300 THEN
      RAISE EXCEPTION 'FALHOU: dt_entrada (%) não está no horário de Brasília', v_dt;
    END IF;
    RAISE EXCEPTION USING ERRCODE = 'P0099', MESSAGE = 'desfazer';  -- desfaz os dados de teste
  EXCEPTION WHEN SQLSTATE 'P0099' THEN
    NULL;
  END;

  RAISE NOTICE 'teste_ddl: OK';
END $$;
