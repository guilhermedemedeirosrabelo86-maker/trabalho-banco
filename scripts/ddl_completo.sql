-- ARQUIVO GERADO por ferramentas/gerar-script-completo.js — não editar à mão.
-- Executar conectado ao banco manutencao_pc (DBeaver: Alt+X; psql: -f).

-- >>>>>>>>>> scripts/ddl/00_drop_tudo.sql
/*==============================================================*/
/* Remove todos os objetos do sistema (ordem reversa de FK)     */
/* para permitir recriar o banco do zero.                       */
/*==============================================================*/
DROP PROCEDURE IF EXISTS pr_finalizar_os(int);
DROP PROCEDURE IF EXISTS pr_faturamento_periodo(date, date, refcursor);
DROP FUNCTION  IF EXISTS fn_valor_total_os(int);

DROP TABLE IF EXISTS pagamento        CASCADE;
DROP TABLE IF EXISTS os_peca          CASCADE;
DROP TABLE IF EXISTS peca             CASCADE;
DROP TABLE IF EXISTS fornecedor       CASCADE;
DROP TABLE IF EXISTS os_servico       CASCADE;
DROP TABLE IF EXISTS servico          CASCADE;
DROP TABLE IF EXISTS laudo_tecnico    CASCADE;
DROP TABLE IF EXISTS ordem_servico    CASCADE;
DROP TABLE IF EXISTS status_os        CASCADE;
DROP TABLE IF EXISTS equipamento      CASCADE;
DROP TABLE IF EXISTS marca            CASCADE;
DROP TABLE IF EXISTS tipo_equipamento CASCADE;
DROP TABLE IF EXISTS funcionario      CASCADE;
DROP TABLE IF EXISTS cargo            CASCADE;
DROP TABLE IF EXISTS cliente          CASCADE;

-- a função do trigger é removida depois das tabelas (o trigger cai junto com os_peca)
DROP FUNCTION IF EXISTS fn_tr_os_peca_baixa_estoque();

-- >>>>>>>>>> scripts/ddl/tabelas/cliente.sql
/*==============================================================*/
/* Tabela: cliente                                             */
/*==============================================================*/
DROP TABLE IF EXISTS cliente CASCADE;

CREATE TABLE cliente (
    cod_cliente    INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome           VARCHAR(120) NOT NULL,
    cpf_cnpj       VARCHAR(18)  NOT NULL UNIQUE,
    telefone       VARCHAR(20),
    email          VARCHAR(120),
    endereco       VARCHAR(200),
    cidade         VARCHAR(80),
    uf             CHAR(2),
    data_cadastro  DATE NOT NULL DEFAULT CURRENT_DATE
);

COMMENT ON TABLE cliente IS 'Clientes da assistência técnica (pessoa física ou jurídica)';
COMMENT ON COLUMN cliente.cod_cliente   IS 'Código identificador do cliente';
COMMENT ON COLUMN cliente.nome          IS 'Nome do cliente ou razão social';
COMMENT ON COLUMN cliente.cpf_cnpj      IS 'CPF (pessoa física) ou CNPJ (pessoa jurídica), com máscara';
COMMENT ON COLUMN cliente.telefone      IS 'Telefone de contato';
COMMENT ON COLUMN cliente.email         IS 'E-mail de contato';
COMMENT ON COLUMN cliente.endereco      IS 'Endereço (rua, número, bairro)';
COMMENT ON COLUMN cliente.cidade        IS 'Cidade';
COMMENT ON COLUMN cliente.uf            IS 'Sigla da UF';
COMMENT ON COLUMN cliente.data_cadastro IS 'Data do cadastro do cliente';

-- >>>>>>>>>> scripts/ddl/tabelas/cargo.sql
/*==============================================================*/
/* Tabela: cargo                                               */
/*==============================================================*/
DROP TABLE IF EXISTS cargo CASCADE;

CREATE TABLE cargo (
    cod_cargo      INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome           VARCHAR(60) NOT NULL UNIQUE,
    salario_base   NUMERIC(10,2) NOT NULL DEFAULT 0 CHECK (salario_base >= 0)
);

COMMENT ON TABLE cargo IS 'Cargos dos funcionários';
COMMENT ON COLUMN cargo.cod_cargo    IS 'Código identificador do cargo';
COMMENT ON COLUMN cargo.nome         IS 'Nome do cargo';
COMMENT ON COLUMN cargo.salario_base IS 'Salário base do cargo em reais';

-- >>>>>>>>>> scripts/ddl/tabelas/funcionario.sql
/*==============================================================*/
/* Tabela: funcionario                                         */
/*==============================================================*/
DROP TABLE IF EXISTS funcionario CASCADE;

CREATE TABLE funcionario (
    cod_funcionario INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    cod_cargo       INT NOT NULL REFERENCES cargo (cod_cargo),
    nome            VARCHAR(120) NOT NULL,
    cpf             VARCHAR(14)  NOT NULL UNIQUE,
    telefone        VARCHAR(20),
    email           VARCHAR(120),
    data_admissao   DATE NOT NULL DEFAULT CURRENT_DATE,
    ativo           BOOLEAN NOT NULL DEFAULT TRUE
);

COMMENT ON TABLE funcionario IS 'Funcionários (atendentes, técnicos, gerentes...)';
COMMENT ON COLUMN funcionario.cod_funcionario IS 'Código identificador do funcionário';
COMMENT ON COLUMN funcionario.cod_cargo       IS 'Cargo do funcionário';
COMMENT ON COLUMN funcionario.nome            IS 'Nome do funcionário';
COMMENT ON COLUMN funcionario.cpf             IS 'CPF do funcionário, com máscara';
COMMENT ON COLUMN funcionario.telefone        IS 'Telefone de contato';
COMMENT ON COLUMN funcionario.email           IS 'E-mail do funcionário';
COMMENT ON COLUMN funcionario.data_admissao   IS 'Data de admissão';
COMMENT ON COLUMN funcionario.ativo           IS 'Indica se o funcionário está ativo';

-- >>>>>>>>>> scripts/ddl/tabelas/tipo_equipamento.sql
/*==============================================================*/
/* Tabela: tipo_equipamento                                    */
/*==============================================================*/
DROP TABLE IF EXISTS tipo_equipamento CASCADE;

CREATE TABLE tipo_equipamento (
    cod_tipo  INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome      VARCHAR(60) NOT NULL UNIQUE   -- desktop, notebook, impressora...
);

COMMENT ON TABLE tipo_equipamento IS 'Tipos de equipamento atendidos';
COMMENT ON COLUMN tipo_equipamento.cod_tipo IS 'Código identificador do tipo de equipamento';
COMMENT ON COLUMN tipo_equipamento.nome     IS 'Nome do tipo (desktop, notebook...)';

-- >>>>>>>>>> scripts/ddl/tabelas/marca.sql
/*==============================================================*/
/* Tabela: marca                                               */
/*==============================================================*/
DROP TABLE IF EXISTS marca CASCADE;

CREATE TABLE marca (
    cod_marca  INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome       VARCHAR(60) NOT NULL UNIQUE
);

COMMENT ON TABLE marca IS 'Marcas/fabricantes de equipamentos';
COMMENT ON COLUMN marca.cod_marca IS 'Código identificador da marca';
COMMENT ON COLUMN marca.nome      IS 'Nome da marca';

-- >>>>>>>>>> scripts/ddl/tabelas/equipamento.sql
/*==============================================================*/
/* Tabela: equipamento                                         */
/*==============================================================*/
DROP TABLE IF EXISTS equipamento CASCADE;

CREATE TABLE equipamento (
    cod_equipamento INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    cod_cliente     INT NOT NULL REFERENCES cliente (cod_cliente),
    cod_tipo        INT NOT NULL REFERENCES tipo_equipamento (cod_tipo),
    cod_marca       INT NOT NULL REFERENCES marca (cod_marca),
    modelo          VARCHAR(80),
    numero_serie    VARCHAR(80),
    descricao       TEXT,
    data_cadastro   DATE NOT NULL DEFAULT CURRENT_DATE
);

COMMENT ON TABLE equipamento IS 'Equipamentos dos clientes trazidos para manutenção';
COMMENT ON COLUMN equipamento.cod_equipamento IS 'Código identificador do equipamento';
COMMENT ON COLUMN equipamento.cod_cliente     IS 'Cliente dono do equipamento';
COMMENT ON COLUMN equipamento.cod_tipo        IS 'Tipo do equipamento';
COMMENT ON COLUMN equipamento.cod_marca       IS 'Marca do equipamento';
COMMENT ON COLUMN equipamento.modelo          IS 'Modelo do equipamento';
COMMENT ON COLUMN equipamento.numero_serie    IS 'Número de série';
COMMENT ON COLUMN equipamento.descricao       IS 'Descrição/estado físico do equipamento';
COMMENT ON COLUMN equipamento.data_cadastro   IS 'Data do cadastro do equipamento';

-- >>>>>>>>>> scripts/ddl/tabelas/status_os.sql
/*==============================================================*/
/* Tabela: status_os                                           */
/*==============================================================*/
DROP TABLE IF EXISTS status_os CASCADE;

CREATE TABLE status_os (
    cod_status  INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome        VARCHAR(40) NOT NULL UNIQUE
);

COMMENT ON TABLE status_os IS 'Situações possíveis de uma ordem de serviço';
COMMENT ON COLUMN status_os.cod_status IS 'Código identificador do status';
COMMENT ON COLUMN status_os.nome       IS 'Nome do status (Aberta, Concluída...)';

-- >>>>>>>>>> scripts/ddl/tabelas/ordem_servico.sql
/*==============================================================*/
/* Tabela: ordem_servico                                       */
/*==============================================================*/
DROP TABLE IF EXISTS ordem_servico CASCADE;

CREATE TABLE ordem_servico (
    cod_os           INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    cod_cliente      INT NOT NULL REFERENCES cliente (cod_cliente),
    cod_equipamento  INT NOT NULL REFERENCES equipamento (cod_equipamento),
    cod_funcionario  INT NOT NULL REFERENCES funcionario (cod_funcionario), -- atendente
    cod_status       INT NOT NULL REFERENCES status_os (cod_status),
    data_abertura    TIMESTAMP NOT NULL DEFAULT NOW(),
    data_fechamento  TIMESTAMP,
    defeito_relatado TEXT NOT NULL,
    valor_total      NUMERIC(10,2) NOT NULL DEFAULT 0 CHECK (valor_total >= 0),
    CHECK (data_fechamento IS NULL OR data_fechamento >= data_abertura)
);

COMMENT ON TABLE ordem_servico IS 'Ordens de serviço abertas para cada equipamento recebido';
COMMENT ON COLUMN ordem_servico.cod_os           IS 'Número da ordem de serviço';
COMMENT ON COLUMN ordem_servico.cod_cliente      IS 'Cliente da OS';
COMMENT ON COLUMN ordem_servico.cod_equipamento  IS 'Equipamento em manutenção';
COMMENT ON COLUMN ordem_servico.cod_funcionario  IS 'Atendente que abriu a OS';
COMMENT ON COLUMN ordem_servico.cod_status       IS 'Status atual da OS';
COMMENT ON COLUMN ordem_servico.data_abertura    IS 'Data e hora de abertura';
COMMENT ON COLUMN ordem_servico.data_fechamento  IS 'Data e hora de fechamento (entrega)';
COMMENT ON COLUMN ordem_servico.defeito_relatado IS 'Defeito relatado pelo cliente';
COMMENT ON COLUMN ordem_servico.valor_total      IS 'Valor total da OS (serviços + peças), gravado ao finalizar';

-- >>>>>>>>>> scripts/ddl/tabelas/laudo_tecnico.sql
/*==============================================================*/
/* Tabela: laudo_tecnico                                       */
/*==============================================================*/
DROP TABLE IF EXISTS laudo_tecnico CASCADE;

CREATE TABLE laudo_tecnico (
    cod_laudo        INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    cod_os           INT NOT NULL REFERENCES ordem_servico (cod_os) ON DELETE CASCADE,
    cod_funcionario  INT NOT NULL REFERENCES funcionario (cod_funcionario), -- técnico
    diagnostico      TEXT NOT NULL,
    solucao          TEXT,
    data_laudo       TIMESTAMP NOT NULL DEFAULT NOW()
);

COMMENT ON TABLE laudo_tecnico IS 'Laudos técnicos (diagnóstico e solução) de cada OS';
COMMENT ON COLUMN laudo_tecnico.cod_laudo       IS 'Código identificador do laudo';
COMMENT ON COLUMN laudo_tecnico.cod_os          IS 'Ordem de serviço do laudo';
COMMENT ON COLUMN laudo_tecnico.cod_funcionario IS 'Técnico responsável pelo laudo';
COMMENT ON COLUMN laudo_tecnico.diagnostico     IS 'Diagnóstico do técnico';
COMMENT ON COLUMN laudo_tecnico.solucao         IS 'Solução aplicada';
COMMENT ON COLUMN laudo_tecnico.data_laudo      IS 'Data e hora do laudo';

-- >>>>>>>>>> scripts/ddl/tabelas/servico.sql
/*==============================================================*/
/* Tabela: servico                                             */
/*==============================================================*/
DROP TABLE IF EXISTS servico CASCADE;

CREATE TABLE servico (
    cod_servico          INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome                 VARCHAR(100) NOT NULL UNIQUE,
    descricao            TEXT,
    valor_padrao         NUMERIC(10,2) NOT NULL CHECK (valor_padrao >= 0),
    tempo_estimado_min   INT CHECK (tempo_estimado_min > 0)
);

COMMENT ON TABLE servico IS 'Catálogo de serviços oferecidos';
COMMENT ON COLUMN servico.cod_servico        IS 'Código identificador do serviço';
COMMENT ON COLUMN servico.nome               IS 'Nome do serviço';
COMMENT ON COLUMN servico.descricao          IS 'Descrição do serviço';
COMMENT ON COLUMN servico.valor_padrao       IS 'Preço padrão em reais';
COMMENT ON COLUMN servico.tempo_estimado_min IS 'Tempo estimado de execução em minutos';

-- >>>>>>>>>> scripts/ddl/tabelas/os_servico.sql
/*==============================================================*/
/* Tabela: os_servico                                          */
/*==============================================================*/
DROP TABLE IF EXISTS os_servico CASCADE;

CREATE TABLE os_servico (
    cod_os          INT NOT NULL REFERENCES ordem_servico (cod_os) ON DELETE CASCADE,
    cod_servico     INT NOT NULL REFERENCES servico (cod_servico),
    quantidade      INT NOT NULL DEFAULT 1 CHECK (quantidade > 0),
    valor_unitario  NUMERIC(10,2) NOT NULL CHECK (valor_unitario >= 0),
    PRIMARY KEY (cod_os, cod_servico)
);

COMMENT ON TABLE os_servico IS 'Serviços executados em cada OS (relação N x N)';
COMMENT ON COLUMN os_servico.cod_os         IS 'Ordem de serviço';
COMMENT ON COLUMN os_servico.cod_servico    IS 'Serviço executado';
COMMENT ON COLUMN os_servico.quantidade     IS 'Quantidade executada';
COMMENT ON COLUMN os_servico.valor_unitario IS 'Valor unitário cobrado (preço na data da OS)';

-- >>>>>>>>>> scripts/ddl/tabelas/fornecedor.sql
/*==============================================================*/
/* Tabela: fornecedor                                          */
/*==============================================================*/
DROP TABLE IF EXISTS fornecedor CASCADE;

CREATE TABLE fornecedor (
    cod_fornecedor  INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome            VARCHAR(120) NOT NULL,
    cnpj            VARCHAR(18)  NOT NULL UNIQUE,
    telefone        VARCHAR(20),
    email           VARCHAR(120),
    cidade          VARCHAR(80),
    uf              CHAR(2)
);

COMMENT ON TABLE fornecedor IS 'Fornecedores de peças';
COMMENT ON COLUMN fornecedor.cod_fornecedor IS 'Código identificador do fornecedor';
COMMENT ON COLUMN fornecedor.nome           IS 'Nome do fornecedor';
COMMENT ON COLUMN fornecedor.cnpj           IS 'CNPJ do fornecedor, com máscara';
COMMENT ON COLUMN fornecedor.telefone       IS 'Telefone de contato';
COMMENT ON COLUMN fornecedor.email          IS 'E-mail de contato';
COMMENT ON COLUMN fornecedor.cidade         IS 'Cidade';
COMMENT ON COLUMN fornecedor.uf             IS 'Sigla da UF';

-- >>>>>>>>>> scripts/ddl/tabelas/peca.sql
/*==============================================================*/
/* Tabela: peca                                                */
/*==============================================================*/
DROP TABLE IF EXISTS peca CASCADE;

CREATE TABLE peca (
    cod_peca        INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    cod_fornecedor  INT NOT NULL REFERENCES fornecedor (cod_fornecedor),
    nome            VARCHAR(100) NOT NULL,
    descricao       TEXT,
    preco_custo     NUMERIC(10,2) NOT NULL CHECK (preco_custo >= 0),
    preco_venda     NUMERIC(10,2) NOT NULL CHECK (preco_venda >= 0),
    qtd_estoque     INT NOT NULL DEFAULT 0 CHECK (qtd_estoque >= 0),
    estoque_minimo  INT NOT NULL DEFAULT 0 CHECK (estoque_minimo >= 0)
);

COMMENT ON TABLE peca IS 'Peças em estoque usadas nos reparos';
COMMENT ON COLUMN peca.cod_peca       IS 'Código identificador da peça';
COMMENT ON COLUMN peca.cod_fornecedor IS 'Fornecedor da peça';
COMMENT ON COLUMN peca.nome           IS 'Nome da peça';
COMMENT ON COLUMN peca.descricao      IS 'Descrição da peça';
COMMENT ON COLUMN peca.preco_custo    IS 'Preço de custo em reais';
COMMENT ON COLUMN peca.preco_venda    IS 'Preço de venda em reais';
COMMENT ON COLUMN peca.qtd_estoque    IS 'Quantidade atual em estoque';
COMMENT ON COLUMN peca.estoque_minimo IS 'Quantidade mínima desejada em estoque';

-- >>>>>>>>>> scripts/ddl/tabelas/os_peca.sql
/*==============================================================*/
/* Tabela: os_peca                                             */
/*==============================================================*/
DROP TABLE IF EXISTS os_peca CASCADE;

CREATE TABLE os_peca (
    cod_os          INT NOT NULL REFERENCES ordem_servico (cod_os) ON DELETE CASCADE,
    cod_peca        INT NOT NULL REFERENCES peca (cod_peca),
    quantidade      INT NOT NULL DEFAULT 1 CHECK (quantidade > 0),
    valor_unitario  NUMERIC(10,2) NOT NULL CHECK (valor_unitario >= 0),
    PRIMARY KEY (cod_os, cod_peca)
);

COMMENT ON TABLE os_peca IS 'Peças utilizadas em cada OS (relação N x N)';
COMMENT ON COLUMN os_peca.cod_os         IS 'Ordem de serviço';
COMMENT ON COLUMN os_peca.cod_peca       IS 'Peça utilizada';
COMMENT ON COLUMN os_peca.quantidade     IS 'Quantidade utilizada';
COMMENT ON COLUMN os_peca.valor_unitario IS 'Valor unitário cobrado (preço na data da OS)';

-- >>>>>>>>>> scripts/ddl/tabelas/pagamento.sql
/*==============================================================*/
/* Tabela: pagamento                                           */
/*==============================================================*/
DROP TABLE IF EXISTS pagamento CASCADE;

CREATE TABLE pagamento (
    cod_pagamento    INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    cod_os           INT NOT NULL REFERENCES ordem_servico (cod_os),
    forma_pagamento  VARCHAR(20) NOT NULL
                     CHECK (forma_pagamento IN ('dinheiro','pix','debito','credito','boleto')),
    valor            NUMERIC(10,2) NOT NULL CHECK (valor > 0),
    parcelas         INT NOT NULL DEFAULT 1 CHECK (parcelas > 0),
    data_pagamento   TIMESTAMP NOT NULL DEFAULT NOW()
);

COMMENT ON TABLE pagamento IS 'Pagamentos recebidos por ordem de serviço';
COMMENT ON COLUMN pagamento.cod_pagamento   IS 'Código identificador do pagamento';
COMMENT ON COLUMN pagamento.cod_os          IS 'Ordem de serviço paga';
COMMENT ON COLUMN pagamento.forma_pagamento IS 'Forma de pagamento (dinheiro, pix, debito, credito, boleto)';
COMMENT ON COLUMN pagamento.valor           IS 'Valor pago em reais';
COMMENT ON COLUMN pagamento.parcelas        IS 'Número de parcelas';
COMMENT ON COLUMN pagamento.data_pagamento  IS 'Data e hora do pagamento';

-- >>>>>>>>>> scripts/ddl/funcoes/fn_valor_total_os.sql
/*==============================================================*/
/* Função: fn_valor_total_os                                    */
/* Retorna o valor total de uma OS = serviços + peças           */
/* (quantidade x valor unitário de cada item).                  */
/* Por que função: o cálculo é reaproveitado nas consultas, na  */
/* procedure pr_finalizar_os (que grava ordem_servico.          */
/* valor_total) e no CRUD.                                      */
/*==============================================================*/
DROP FUNCTION IF EXISTS fn_valor_total_os(int);

CREATE FUNCTION fn_valor_total_os(p_cod_os int)
RETURNS numeric(10,2)
LANGUAGE sql
STABLE
AS $$
   SELECT (COALESCE((SELECT SUM(s.quantidade * s.valor_unitario)
                       FROM os_servico s
                      WHERE s.cod_os = p_cod_os), 0)
         + COALESCE((SELECT SUM(p.quantidade * p.valor_unitario)
                       FROM os_peca p
                      WHERE p.cod_os = p_cod_os), 0))::numeric(10,2);
$$;

-- >>>>>>>>>> scripts/ddl/procedimentos-armazenados/pr_faturamento_periodo.sql
/*==============================================================*/
/* Procedimento: pr_faturamento_periodo                         */
/* Faturamento (pagamentos recebidos) de um período, agrupado   */
/* por forma de pagamento. Responde à pergunta de negócio 6.    */
/* Por que procedure: relatório parametrizado (data inicial e   */
/* final) com validação dos parâmetros, reutilizável pelo       */
/* sistema. No PostgreSQL o resultado volta por um cursor:      */
/*                                                              */
/*   BEGIN;                                                     */
/*   CALL pr_faturamento_periodo('2026-01-01','2026-06-30','c');*/
/*   FETCH ALL FROM c;                                          */
/*   COMMIT;                                                    */
/*==============================================================*/
DROP PROCEDURE IF EXISTS pr_faturamento_periodo(date, date, refcursor);

CREATE PROCEDURE pr_faturamento_periodo(p_dt_inicio date, p_dt_fim date, INOUT p_resultado refcursor)
LANGUAGE plpgsql
AS $$
BEGIN
   IF p_dt_inicio IS NULL OR p_dt_fim IS NULL OR p_dt_fim < p_dt_inicio THEN
      RAISE EXCEPTION 'Período inválido: % a %', p_dt_inicio, p_dt_fim USING ERRCODE = 'P5002';
   END IF;

   OPEN p_resultado FOR
      SELECT p.forma_pagamento,
             COUNT(*)::int                AS qt_pagamentos,
             SUM(p.valor)::numeric(12,2)  AS vl_total
        FROM pagamento p
       WHERE p.data_pagamento >= p_dt_inicio
         AND p.data_pagamento <  p_dt_fim + 1
       GROUP BY p.forma_pagamento
       ORDER BY vl_total DESC;
END;
$$;

-- >>>>>>>>>> scripts/ddl/procedimentos-armazenados/pr_finalizar_os.sql
/*==============================================================*/
/* Procedimento: pr_finalizar_os                                */
/* Entrega uma OS ao cliente: confere se existe, se ainda não   */
/* foi entregue/cancelada e se os pagamentos cobrem o total;    */
/* então grava valor_total, data_fechamento e status Entregue.  */
/* Por que procedure: é uma operação de negócio com várias      */
/* validações e alterações, executada de forma atômica.         */
/*==============================================================*/
DROP PROCEDURE IF EXISTS pr_finalizar_os(int);

CREATE PROCEDURE pr_finalizar_os(p_cod_os int)
LANGUAGE plpgsql
AS $$
DECLARE
   v_status    varchar(40);
   v_entregue  int;
   v_total     numeric(10,2);
   v_pago      numeric(12,2);
BEGIN
   SELECT s.nome INTO v_status
     FROM ordem_servico o
     JOIN status_os s ON s.cod_status = o.cod_status
    WHERE o.cod_os = p_cod_os
      FOR UPDATE OF o;

   IF NOT FOUND THEN
      RAISE EXCEPTION 'Ordem de serviço % não existe', p_cod_os USING ERRCODE = 'P5003';
   END IF;

   IF v_status IN ('Entregue', 'Cancelada') THEN
      RAISE EXCEPTION 'Ordem de serviço % já está %', p_cod_os, lower(v_status) USING ERRCODE = 'P5004';
   END IF;

   v_total := fn_valor_total_os(p_cod_os);
   SELECT COALESCE(SUM(valor), 0) INTO v_pago FROM pagamento WHERE cod_os = p_cod_os;

   IF v_pago < v_total THEN
      RAISE EXCEPTION 'Pagamento insuficiente na OS %: total R$ %, pago R$ %', p_cod_os, v_total, v_pago
         USING ERRCODE = 'P5005';
   END IF;

   SELECT cod_status INTO v_entregue FROM status_os WHERE nome = 'Entregue';

   UPDATE ordem_servico
      SET valor_total     = v_total,
          data_fechamento = LOCALTIMESTAMP(0),
          cod_status      = v_entregue
    WHERE cod_os = p_cod_os;
END;
$$;

-- >>>>>>>>>> scripts/ddl/gatilhos/tr_os_peca_baixa_estoque.sql
/*==============================================================*/
/* Gatilho: tr_os_peca_baixa_estoque                            */
/* Ao lançar peças numa OS, dá baixa em peca.qtd_estoque. Se    */
/* alguma peça ficar com saldo negativo, cancela a operação.    */
/* Por que trigger: é uma regra de integridade que precisa      */
/* valer para qualquer programa que grave em os_peca, não só    */
/* para o CRUD.                                                 */
/* Nível de comando (FOR EACH STATEMENT) com tabela de          */
/* transição: trata inserts de várias linhas de uma vez.        */
/*==============================================================*/
DROP TRIGGER IF EXISTS tr_os_peca_baixa_estoque ON os_peca;
DROP FUNCTION IF EXISTS fn_tr_os_peca_baixa_estoque();

CREATE FUNCTION fn_tr_os_peca_baixa_estoque()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
   v_nome varchar(100);
BEGIN
   -- verifica o saldo antes de alterar
   SELECT p.nome INTO v_nome
     FROM (SELECT cod_peca, SUM(quantidade) AS qtd_total FROM inserted GROUP BY cod_peca) i
     JOIN peca p ON p.cod_peca = i.cod_peca
    WHERE p.qtd_estoque < i.qtd_total
    LIMIT 1;

   IF v_nome IS NOT NULL THEN
      RAISE EXCEPTION 'Estoque insuficiente para a peça "%"', v_nome
         USING ERRCODE = 'P5001';
   END IF;

   UPDATE peca p
      SET qtd_estoque = p.qtd_estoque - i.qtd_total
     FROM (SELECT cod_peca, SUM(quantidade) AS qtd_total FROM inserted GROUP BY cod_peca) i
    WHERE p.cod_peca = i.cod_peca;

   RETURN NULL;
END;
$$;

CREATE TRIGGER tr_os_peca_baixa_estoque
AFTER INSERT ON os_peca
REFERENCING NEW TABLE AS inserted
FOR EACH STATEMENT
EXECUTE FUNCTION fn_tr_os_peca_baixa_estoque();

-- >>>>>>>>>> scripts/ddl/indices/cluster_pk.sql
/* Índices clusterizados
   O PostgreSQL não mantém a tabela ordenada automaticamente como o SQL Server: os dados ficam num "heap".
   O comando CLUSTER reorganiza fisicamente a tabela na ordem do índice e marca esse índice como o
   clusterizado da tabela (pg_index.indisclustered). Usamos a PK de cada tabela (<tabela>_pkey), como no
   SQL Server. Depois de cargas grandes, "CLUSTER;" reordena todas as tabelas marcadas
   (feito no final de popula_volume.sql). */
CLUSTER cliente          USING cliente_pkey;
CLUSTER cargo            USING cargo_pkey;
CLUSTER funcionario      USING funcionario_pkey;
CLUSTER tipo_equipamento USING tipo_equipamento_pkey;
CLUSTER marca            USING marca_pkey;
CLUSTER equipamento      USING equipamento_pkey;
CLUSTER status_os        USING status_os_pkey;
CLUSTER ordem_servico    USING ordem_servico_pkey;
CLUSTER laudo_tecnico    USING laudo_tecnico_pkey;
CLUSTER servico          USING servico_pkey;
CLUSTER os_servico       USING os_servico_pkey;
CLUSTER fornecedor       USING fornecedor_pkey;
CLUSTER peca             USING peca_pkey;
CLUSTER os_peca          USING os_peca_pkey;
CLUSTER pagamento        USING pagamento_pkey;

-- >>>>>>>>>> scripts/ddl/indices/idx_equip_cliente.sql
/* Índice de FK: idx_equip_cliente (o PostgreSQL não cria índice em FK automaticamente) */
DROP INDEX IF EXISTS idx_equip_cliente;
CREATE INDEX idx_equip_cliente ON equipamento (cod_cliente);

-- >>>>>>>>>> scripts/ddl/indices/idx_equip_marca.sql
/* Índice de FK: idx_equip_marca (o PostgreSQL não cria índice em FK automaticamente) */
DROP INDEX IF EXISTS idx_equip_marca;
CREATE INDEX idx_equip_marca ON equipamento (cod_marca);

-- >>>>>>>>>> scripts/ddl/indices/idx_equip_tipo.sql
/* Índice de FK: idx_equip_tipo (o PostgreSQL não cria índice em FK automaticamente) */
DROP INDEX IF EXISTS idx_equip_tipo;
CREATE INDEX idx_equip_tipo ON equipamento (cod_tipo);

-- >>>>>>>>>> scripts/ddl/indices/idx_funcionario_cargo.sql
/* Índice de FK: idx_funcionario_cargo (o PostgreSQL não cria índice em FK automaticamente) */
DROP INDEX IF EXISTS idx_funcionario_cargo;
CREATE INDEX idx_funcionario_cargo ON funcionario (cod_cargo);

-- >>>>>>>>>> scripts/ddl/indices/idx_laudo_funcionario.sql
/* Índice de FK: idx_laudo_funcionario (o PostgreSQL não cria índice em FK automaticamente) */
DROP INDEX IF EXISTS idx_laudo_funcionario;
CREATE INDEX idx_laudo_funcionario ON laudo_tecnico (cod_funcionario);

-- >>>>>>>>>> scripts/ddl/indices/idx_laudo_os.sql
/* Índice de FK: idx_laudo_os (o PostgreSQL não cria índice em FK automaticamente) */
DROP INDEX IF EXISTS idx_laudo_os;
CREATE INDEX idx_laudo_os ON laudo_tecnico (cod_os);

-- >>>>>>>>>> scripts/ddl/indices/idx_os_cliente.sql
/* Índice de FK: idx_os_cliente (o PostgreSQL não cria índice em FK automaticamente) */
DROP INDEX IF EXISTS idx_os_cliente;
CREATE INDEX idx_os_cliente ON ordem_servico (cod_cliente);

-- >>>>>>>>>> scripts/ddl/indices/idx_os_data_abertura.sql
/* Índice: idx_os_data_abertura
   Pergunta 4: OS abertas nos últimos 90 dias. */
DROP INDEX IF EXISTS idx_os_data_abertura;
CREATE INDEX idx_os_data_abertura ON ordem_servico (data_abertura);

-- >>>>>>>>>> scripts/ddl/indices/idx_os_equipamento.sql
/* Índice de FK: idx_os_equipamento (o PostgreSQL não cria índice em FK automaticamente) */
DROP INDEX IF EXISTS idx_os_equipamento;
CREATE INDEX idx_os_equipamento ON ordem_servico (cod_equipamento);

-- >>>>>>>>>> scripts/ddl/indices/idx_os_funcionario.sql
/* Índice de FK: idx_os_funcionario (o PostgreSQL não cria índice em FK automaticamente) */
DROP INDEX IF EXISTS idx_os_funcionario;
CREATE INDEX idx_os_funcionario ON ordem_servico (cod_funcionario);

-- >>>>>>>>>> scripts/ddl/indices/idx_os_peca_peca.sql
/* Índice de FK: idx_os_peca_peca (o PostgreSQL não cria índice em FK automaticamente) */
DROP INDEX IF EXISTS idx_os_peca_peca;
CREATE INDEX idx_os_peca_peca ON os_peca (cod_peca);

-- >>>>>>>>>> scripts/ddl/indices/idx_os_servico_servico.sql
/* Índice de FK: idx_os_servico_servico (o PostgreSQL não cria índice em FK automaticamente) */
DROP INDEX IF EXISTS idx_os_servico_servico;
CREATE INDEX idx_os_servico_servico ON os_servico (cod_servico);

-- >>>>>>>>>> scripts/ddl/indices/idx_os_status.sql
/* Índice de FK: idx_os_status (o PostgreSQL não cria índice em FK automaticamente) */
DROP INDEX IF EXISTS idx_os_status;
CREATE INDEX idx_os_status ON ordem_servico (cod_status);

-- >>>>>>>>>> scripts/ddl/indices/idx_os_status_fechamento.sql
/* Índice: idx_os_status_fechamento
   Perguntas 1, 2, 3 e 5: OS de um status (ex.: Entregue) fechadas num período. Chave composta
   (cod_status, data_fechamento) resolve as duas condições numa única busca; o INCLUDE traz cliente,
   equipamento e data de abertura sem voltar à tabela (index only scan). */
DROP INDEX IF EXISTS idx_os_status_fechamento;
CREATE INDEX idx_os_status_fechamento ON ordem_servico (cod_status, data_fechamento) INCLUDE (cod_cliente, cod_equipamento, data_abertura);

-- >>>>>>>>>> scripts/ddl/indices/idx_pagamento_data.sql
/* Índice: idx_pagamento_data
   Pergunta 6 (procedure pr_faturamento_periodo): pagamentos do período com forma e valor no INCLUDE (index only scan). */
DROP INDEX IF EXISTS idx_pagamento_data;
CREATE INDEX idx_pagamento_data ON pagamento (data_pagamento) INCLUDE (forma_pagamento, valor);

-- >>>>>>>>>> scripts/ddl/indices/idx_pagamento_os.sql
/* Índice de FK: idx_pagamento_os (o PostgreSQL não cria índice em FK automaticamente) */
DROP INDEX IF EXISTS idx_pagamento_os;
CREATE INDEX idx_pagamento_os ON pagamento (cod_os);

-- >>>>>>>>>> scripts/ddl/indices/idx_peca_fornecedor.sql
/* Índice de FK: idx_peca_fornecedor (o PostgreSQL não cria índice em FK automaticamente) */
DROP INDEX IF EXISTS idx_peca_fornecedor;
CREATE INDEX idx_peca_fornecedor ON peca (cod_fornecedor);
