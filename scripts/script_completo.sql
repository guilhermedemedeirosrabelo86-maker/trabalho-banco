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

-- >>>>>>>>>> scripts/dml/popula_tabelas.sql
/*==============================================================*/
/* DML: popula as tabelas com dados de exemplo                  */
/* Gerado por ferramentas/gerar_dml.py (dados fictícios).       */
/* Executar depois do DDL, função, procedures e trigger.        */
/*==============================================================*/

/* DADOS INICIAIS DE APOIO (modelo do grupo) */
INSERT INTO status_os (nome) VALUES
  ('Aberta'), ('Em análise'), ('Aguardando peça'),
  ('Em manutenção'), ('Concluída'), ('Entregue'), ('Cancelada');

INSERT INTO tipo_equipamento (nome) VALUES
  ('Desktop'), ('Notebook'), ('Impressora'), ('Servidor'), ('Monitor');

INSERT INTO cargo (nome, salario_base) VALUES
  ('Atendente', 2000.00), ('Técnico', 3200.00), ('Gerente', 5500.00);

/* STATUS_OS (COMPLEMENTO) */
INSERT INTO status_os (nome) VALUES
  ('Aguardando aprovação do orçamento'),
  ('Orçamento aprovado'),
  ('Orçamento recusado'),
  ('Em testes'),
  ('Aguardando retirada'),
  ('Em garantia'),
  ('Retorno em garantia'),
  ('Enviado à assistência autorizada'),
  ('Aguardando cliente'),
  ('Em backup de dados'),
  ('Em limpeza'),
  ('Reaberta'),
  ('Descartado a pedido do cliente');

/* TIPO_EQUIPAMENTO (COMPLEMENTO) */
INSERT INTO tipo_equipamento (nome) VALUES
  ('All-in-one'),
  ('Multifuncional'),
  ('Workstation'),
  ('Mini PC'),
  ('Tablet'),
  ('Chromebook'),
  ('Nobreak'),
  ('Roteador'),
  ('Switch'),
  ('HD externo'),
  ('Console de videogame'),
  ('Projetor'),
  ('MacBook'),
  ('iMac'),
  ('Placa de vídeo avulsa');

/* CARGO (COMPLEMENTO) */
INSERT INTO cargo (nome, salario_base) VALUES
  ('Técnico júnior', 2600.00),
  ('Técnico sênior', 4200.00),
  ('Técnico em microsoldagem', 4500.00),
  ('Técnico de redes', 3600.00),
  ('Técnico em impressoras', 3000.00),
  ('Recepcionista', 1900.00),
  ('Estagiário', 1200.00),
  ('Auxiliar administrativo', 2100.00),
  ('Coordenador técnico', 5000.00),
  ('Analista de suporte', 3800.00),
  ('Vendedor', 2200.00),
  ('Comprador', 2800.00),
  ('Almoxarife', 2300.00),
  ('Entregador', 1950.00),
  ('Financeiro', 3100.00),
  ('Supervisor de atendimento', 3900.00),
  ('Auxiliar de limpeza', 1700.00);

/* CLIENTE */
INSERT INTO cliente (nome, cpf_cnpj, telefone, email, endereco, cidade, uf, data_cadastro) VALUES
  ('Rio Maina Serviços Contábeis Ltda', '55.761.698/0001-50', '(48) 3463-2907', 'contato@rio.com.br', 'Rua Seis de Janeiro, 2893 - Rio Maina', 'Balneário Rincão', 'SC', '2024-01-26'),
  ('Pequeno Saber Educação Infantil Ltda', '84.697.880/0001-97', '(48) 3473-4678', 'contato@pequeno.com.br', 'Av. Getúlio Vargas, 3297 - Ana Maria', 'Içara', 'SC', '2025-02-11'),
  ('Sorriso Sul Odontologia Ltda', '96.727.317/0001-01', '(48) 3486-8690', 'contato@sorriso.com.br', 'Rua Marechal Deodoro, 3361 - Centro', 'Orleans', 'SC', '2024-04-15'),
  ('Cerâmica Vale do Sol S.A.', '87.663.440/0001-07', '(48) 3404-3455', 'contato@ceramica.com.br', 'Av. Getúlio Vargas, 1038 - Universitário', 'Siderópolis', 'SC', '2025-07-15'),
  ('Mazzuco & Associados Advogados', '34.778.768/0001-02', '(48) 3484-1550', 'contato@mazzuco.com.br', 'Rua João Cechinel, 1886 - Ana Maria', 'Morro da Fumaça', 'SC', '2025-01-03'),
  ('Bom Preço Comércio de Alimentos Ltda', '84.726.714/0001-71', '(48) 3463-7064', 'contato@bom.com.br', 'Av. Universitária, 1307 - São Luiz', 'Araranguá', 'SC', '2025-03-24'),
  ('Ana Paula Martins', '798.193.319-60', '(48) 98299-8362', NULL, 'Rua Coronel Pedro Benedet, 3071 - Pio Corrêa', 'Criciúma', 'SC', '2024-01-15'),
  ('Farmácia Içarense Ltda', '05.997.283/0001-01', '(48) 3460-3149', 'contato@farmacia.com.br', 'Av. Getúlio Vargas, 1109 - Boa Vista', 'Criciúma', 'SC', '2024-06-07'),
  ('Bruno Costa Ferreira', '486.628.360-20', '(48) 98172-7844', 'bruno.ferreira@outlook.com', 'Rua Santo Antônio, 2077 - Comerciário', 'Cocal do Sul', 'SC', '2024-06-12'),
  ('Carla Souza Lima', '087.547.517-56', '(48) 99707-6685', 'carla.lima@gmail.com', 'Rua Imigrante Meller, 310 - Centro', 'Criciúma', 'SC', '2025-10-23'),
  ('Diego Rocha Alves', '957.931.860-34', '(48) 98349-3521', 'diego.alves@hotmail.com', 'Rua João Cechinel, 2543 - Ana Maria', 'Içara', 'SC', '2025-08-28'),
  ('Eduarda Pereira Santos', '370.283.822-81', '(48) 99327-9925', 'eduarda.santos@outlook.com', 'Rua Seis de Janeiro, 720 - Centro', 'Criciúma', 'SC', '2024-02-19'),
  ('Fábio Machado Nunes', '425.247.764-68', '(48) 98871-9732', 'fabio.nunes@hotmail.com', 'Rua Marechal Deodoro, 1607 - Comerciário', 'Nova Veneza', 'SC', '2025-02-28'),
  ('Gabriela Fernandes', '413.301.756-03', '(48) 98987-8284', 'gabriela.fernandes@outlook.com', 'Rua Marechal Deodoro, 1344 - Universitário', 'Içara', 'SC', '2024-05-02'),
  ('Casa Nova Negócios Imobiliários Ltda', '89.831.948/0001-00', '(48) 3496-4513', 'contato@casa.com.br', 'Rua Seis de Janeiro, 757 - Centro', 'Forquilhinha', 'SC', '2024-12-26'),
  ('Henrique Bortolotto', '621.052.185-12', '(48) 99372-3172', 'henrique.bortolotto@gmail.com', 'Av. Universitária, 2315 - Comerciário', 'Forquilhinha', 'SC', '2024-04-13'),
  ('Isabela Zanette', '064.600.130-20', '(48) 98596-6154', 'isabela.zanette@gmail.com', 'Rua João Cechinel, 3439 - Pinheirinho', 'Criciúma', 'SC', '2024-06-14'),
  ('João Pedro Damiani', '906.593.976-84', '(48) 99149-6739', 'joao.damiani@outlook.com', 'Av. Centenário, 394 - Boa Vista', 'Criciúma', 'SC', '2024-11-18'),
  ('Zanatta Comércio de Autopeças Ltda', '64.506.045/0001-15', '(48) 3437-3004', 'contato@zanatta.com.br', 'Av. Centenário, 2821 - Michel', 'Nova Veneza', 'SC', '2024-09-14'),
  ('Karina Cechinel', '801.291.102-72', '(48) 99849-1332', 'karina.cechinel@gmail.com', 'Rua Imigrante Meller, 1316 - Vila Rica', 'Criciúma', 'SC', '2025-07-09'),
  ('Lucas Minotto', '566.636.322-05', '(48) 99993-5951', 'lucas.minotto@gmail.com', 'Rua Cel. Marcos Rovaris, 2455 - Boa Vista', 'Forquilhinha', 'SC', '2024-01-30'),
  ('Game Over Entretenimento Digital ME', '64.230.048/0001-79', '(48) 3461-7846', 'contato@game.com.br', 'Rua Henrique Lage, 2719 - Rio Maina', 'Forquilhinha', 'SC', '2025-07-22'),
  ('Pão Quente Panificadora Ltda ME', '80.845.850/0001-20', '(48) 3484-1186', 'contato@pao.com.br', 'Rua Cel. Marcos Rovaris, 577 - Boa Vista', 'Criciúma', 'SC', '2024-07-02'),
  ('Sul Cargas Transportes Ltda', '26.538.453/0001-60', '(48) 3447-6883', 'contato@sul.com.br', 'Rua Coronel Pedro Benedet, 1937 - Centro', 'Morro da Fumaça', 'SC', '2025-06-04'),
  ('Visão Clara Produtos Ópticos Ltda', '43.262.705/0001-90', '(48) 3466-7690', 'contato@visao.com.br', 'Rua Seis de Janeiro, 1884 - Universitário', 'Içara', 'SC', '2025-08-17'),
  ('Mariana De Luca', '210.839.490-71', '(48) 98172-5899', 'mariana.luca@hotmail.com', 'Rua Henrique Lage, 2627 - Próspera', 'Lauro Müller', 'SC', '2025-01-16'),
  ('Nicolas Milioli', '265.844.093-68', '(48) 99663-3589', NULL, 'Rua Imigrante Meller, 2217 - Universitário', 'Içara', 'SC', '2025-06-04'),
  ('Olívia Bratti', '097.658.280-55', '(48) 98584-6852', 'olivia.bratti@gmail.com', 'Av. Universitária, 1219 - Universitário', 'Criciúma', 'SC', '2024-05-17'),
  ('Pedro Henrique Búrigo', '051.543.829-43', '(48) 98335-1465', 'pedro.burigo@outlook.com', 'Rua Cel. Marcos Rovaris, 2218 - Próspera', 'Criciúma', 'SC', '2024-04-29'),
  ('Rafaela Colombo', '164.941.577-00', '(48) 98668-8939', 'rafaela.colombo@outlook.com', 'Rua Coronel Pedro Benedet, 528 - Pinheirinho', 'Cocal do Sul', 'SC', '2024-04-19'),
  ('Corpo em Forma Academia Ltda', '95.111.744/0001-90', '(48) 3496-4703', 'contato@corpo.com.br', 'Av. Getúlio Vargas, 2135 - Santa Bárbara', 'Criciúma', 'SC', '2025-04-11'),
  ('Impressa Serviços Gráficos Ltda', '76.523.735/0001-61', '(48) 3497-6736', 'contato@impressa.com.br', 'Rua Cel. Marcos Rovaris, 1781 - Universitário', 'Criciúma', 'SC', '2024-11-26'),
  ('Amigo Fiel Pet Shop Ltda', '26.451.547/0001-05', '(48) 3433-3381', 'contato@amigo.com.br', 'Rua João Cechinel, 1573 - Santa Bárbara', 'Içara', 'SC', '2025-08-03'),
  ('Alicerce Construções Ltda', '14.497.660/0001-34', '(48) 3470-6393', 'contato@alicerce.com.br', 'Rua Seis de Janeiro, 1108 - Santa Bárbara', 'Forquilhinha', 'SC', '2025-07-28'),
  ('Samuel Bitencourt', '883.655.062-20', '(48) 99390-9104', 'samuel.bitencourt@outlook.com', 'Rua Imigrante Meller, 1389 - Pinheirinho', 'Nova Veneza', 'SC', '2025-10-10'),
  ('Tatiane Mondardo', '677.500.314-56', '(48) 98516-3139', 'tatiane.mondardo@outlook.com', 'Av. Universitária, 2299 - Rio Maina', 'Criciúma', 'SC', '2024-12-08'),
  ('Sabor da Serra Alimentação Ltda', '49.518.380/0001-40', '(48) 3412-3553', 'contato@sabor.com.br', 'Rua Henrique Lage, 3203 - Santa Bárbara', 'Criciúma', 'SC', '2025-06-11'),
  ('Moda Jovem Confecções Ltda ME', '19.689.821/0001-05', '(48) 3403-5438', 'contato@moda.com.br', 'Rua Coronel Pedro Benedet, 1908 - Santa Bárbara', 'Criciúma', 'SC', '2024-11-12'),
  ('Vida Análises Clínicas Ltda', '75.555.974/0001-30', '(48) 3462-6358', 'contato@vida.com.br', 'Rua Henrique Lage, 768 - Universitário', 'Içara', 'SC', '2024-08-24'),
  ('Vinícius Pavei', '473.548.643-74', '(48) 99003-3182', 'vinicius.pavei@hotmail.com', 'Av. Universitária, 160 - Boa Vista', 'Araranguá', 'SC', '2024-01-23');

/* FUNCIONARIO */
INSERT INTO funcionario (cod_cargo, nome, cpf, telefone, email, data_admissao, ativo) VALUES
  (5, 'Marcos Antunes', '906.188.479-95', '(48) 98185-9349', 'marcos.antunes@assistenciapc.com.br', '2023-11-10', TRUE),
  (1, 'Patrícia Generoso', '957.555.218-08', '(48) 99768-3856', 'patricia.generoso@assistenciapc.com.br', '2020-11-20', TRUE),
  (2, 'Rodrigo Tomasi', '886.193.073-55', '(48) 98429-8028', 'rodrigo.tomasi@assistenciapc.com.br', '2023-09-12', TRUE),
  (9, 'Juliana Dagostin', '828.347.285-26', '(48) 98744-7422', 'juliana.dagostin@assistenciapc.com.br', '2023-12-22', TRUE),
  (6, 'André Feltrin', '983.298.222-73', '(48) 99632-2000', 'andre.feltrin@assistenciapc.com.br', '2018-05-22', TRUE),
  (3, 'Camila Frasson', '442.248.527-05', '(48) 98344-4056', 'camila.frasson@assistenciapc.com.br', '2018-08-08', TRUE),
  (4, 'Felipe Spillere', '226.978.043-40', '(48) 99053-6966', 'felipe.spillere@assistenciapc.com.br', '2024-02-02', TRUE),
  (1, 'Larissa Valvassori', '176.252.807-05', '(48) 98015-1953', 'larissa.valvassori@assistenciapc.com.br', '2019-01-23', TRUE),
  (7, 'Gustavo Mattei', '594.502.831-25', '(48) 98865-8096', 'gustavo.mattei@assistenciapc.com.br', '2020-03-27', TRUE),
  (18, 'Bianca Sartor', '233.735.286-23', '(48) 99476-7933', 'bianca.sartor@assistenciapc.com.br', '2023-02-25', TRUE),
  (2, 'Thiago Guglielmi', '534.789.713-90', '(48) 99513-4202', 'thiago.guglielmi@assistenciapc.com.br', '2019-04-20', TRUE),
  (15, 'Renata Pizzetti', '159.212.363-57', '(48) 99842-8010', 'renata.pizzetti@assistenciapc.com.br', '2018-05-05', TRUE),
  (8, 'Leonardo Cancellier', '824.456.078-92', '(48) 98942-5474', 'leonardo.cancellier@assistenciapc.com.br', '2021-12-21', TRUE),
  (19, 'Aline Fabris', '721.283.576-59', '(48) 99246-1790', 'aline.fabris@assistenciapc.com.br', '2024-04-13', TRUE),
  (10, 'Matheus Ronchi', '541.775.888-49', '(48) 99938-2610', 'matheus.ronchi@assistenciapc.com.br', '2021-02-04', FALSE),
  (2, 'Débora Savi', '401.901.879-05', '(48) 98222-7328', 'debora.savi@assistenciapc.com.br', '2024-06-13', TRUE),
  (12, 'Eduardo Benincá', '797.802.520-96', '(48) 98215-7419', 'eduardo.beninca@assistenciapc.com.br', '2019-01-12', TRUE),
  (1, 'Priscila Possamai', '284.001.981-74', '(48) 99500-6487', 'priscila.possamai@assistenciapc.com.br', '2019-09-20', TRUE),
  (4, 'Ricardo Tonetto', '473.573.638-72', '(48) 99763-6121', 'ricardo.tonetto@assistenciapc.com.br', '2022-09-12', FALSE),
  (16, 'Sabrina Casagrande', '073.927.319-12', '(48) 98975-7252', 'sabrina.casagrande@assistenciapc.com.br', '2023-06-01', TRUE);

/* MARCA */
INSERT INTO marca (nome) VALUES
  ('Dell'),
  ('Lenovo'),
  ('HP'),
  ('Acer'),
  ('Asus'),
  ('Samsung'),
  ('Positivo'),
  ('Apple'),
  ('LG'),
  ('Multilaser'),
  ('Kingston'),
  ('Seagate'),
  ('Western Digital'),
  ('Corsair'),
  ('Gigabyte'),
  ('MSI'),
  ('Epson'),
  ('Brother'),
  ('Intel'),
  ('AMD'),
  ('TP-Link'),
  ('SMS');

/* EQUIPAMENTO */
INSERT INTO equipamento (cod_cliente, cod_tipo, cod_marca, modelo, numero_serie, descricao, data_cadastro) VALUES
  (1, 1, 2, 'ThinkCentre M70s', 'LE329182', 'Gabinete amassado', '2024-02-18'),
  (1, 1, 7, 'Master D3400', 'PO922715', 'Arranhões na tampa', '2024-02-04'),
  (2, 8, 3, 'Z2 G9', 'HP552680', NULL, '2025-02-22'),
  (3, 2, 7, 'Motion C4500', 'PO228101', 'Tela com pixel morto', '2024-05-10'),
  (3, 6, 1, 'Inspiron 24 5410', 'DE681603', 'Arranhões na tampa', '2024-04-29'),
  (4, 2, 5, 'VivoBook 15 X515', 'AS944310', 'Gabinete amassado', '2025-07-27'),
  (4, 1, 1, 'OptiPlex 3080', 'DE153595', 'Tecla Enter faltando', '2025-08-08'),
  (5, 3, 18, 'HL-L2360DW', 'BR188659', 'Tecla Enter faltando', '2025-01-08'),
  (6, 6, 1, 'Inspiron 24 5410', 'DE761529', 'Etiqueta de patrimônio', '2025-03-27'),
  (7, 1, 7, 'Master D3400', 'PO827569', 'Acompanha fonte e cabo de força', '2024-02-10'),
  (7, 1, 7, 'Master D3400', 'PO299232', 'Acompanha fonte e cabo de força', '2024-01-16'),
  (8, 2, 2, 'IdeaPad 3 15ITL6', 'LE168690', 'Tecla Enter faltando', '2024-06-13'),
  (8, 1, 1, 'OptiPlex 3080', 'DE777748', NULL, '2024-06-22'),
  (9, 2, 7, 'Motion C4500', 'PO641792', 'Etiqueta de patrimônio', '2024-06-19'),
  (10, 1, 3, 'ProDesk 400 G7', 'HP339385', 'Etiqueta de patrimônio', '2025-11-04'),
  (11, 5, 6, 'T35F 24 pol.', NULL, 'Gabinete amassado', '2025-09-09'),
  (12, 18, 8, 'MacBook Air M1', 'AP287139', 'Arranhões na tampa', '2024-02-26'),
  (13, 6, 2, 'IdeaCentre AIO 3', 'LE453466', 'Gabinete amassado', '2025-03-08'),
  (14, 2, 7, 'Motion C4500', 'PO119862', 'Tela com pixel morto', '2024-05-04'),
  (14, 2, 6, 'Galaxy Book2', 'SA694428', 'Etiqueta de patrimônio', '2024-05-26'),
  (15, 1, 15, 'Gamer Custom', 'GI256221', 'Tela com pixel morto', '2024-12-31'),
  (16, 2, 5, 'VivoBook 15 X515', 'AS953966', 'Gabinete amassado', '2024-04-15'),
  (17, 15, 12, 'Expansion 2TB', 'SE455058', 'Etiqueta de patrimônio', '2024-07-14'),
  (17, 10, 6, 'Galaxy Tab A8', NULL, NULL, '2024-07-04'),
  (18, 2, 5, 'VivoBook 15 X515', 'AS356647', 'Tecla Enter faltando', '2024-12-07'),
  (19, 2, 10, 'Legacy Book PC310', 'MU657056', NULL, '2024-09-14'),
  (19, 9, 5, 'PN41', 'AS284046', 'Acompanha fonte e cabo de força', '2024-10-02'),
  (20, 1, 15, 'Gamer Custom', 'GI266868', 'Etiqueta de patrimônio', '2025-08-07'),
  (21, 2, 5, 'VivoBook 15 X515', NULL, NULL, '2024-02-18'),
  (22, 4, 1, 'PowerEdge T150', 'DE364296', NULL, '2025-08-05'),
  (22, 7, 3, 'Smart Tank 581', 'HP499652', NULL, '2025-08-05'),
  (23, 2, 5, 'VivoBook 15 X515', NULL, 'Tela com pixel morto', '2024-07-16'),
  (23, 2, 1, 'Inspiron 15 3520', 'DE387007', 'Acompanha fonte e cabo de força', '2024-07-26'),
  (24, 4, 1, 'PowerEdge T150', 'DE875558', 'Gabinete amassado', '2025-06-19'),
  (24, 7, 3, 'Smart Tank 581', 'HP957811', 'Arranhões na tampa', '2025-06-07'),
  (25, 1, 2, 'ThinkCentre M70s', 'LE833011', 'Tecla Enter faltando', '2025-09-08'),
  (25, 13, 21, 'Archer C6', 'TP825966', 'Tela com pixel morto', '2025-08-22'),
  (26, 12, 22, 'Net 4+ 1200VA', 'SM451523', 'Etiqueta de patrimônio', '2025-01-28'),
  (27, 4, 1, 'PowerEdge T150', 'DE664368', 'Gabinete amassado', '2025-06-26'),
  (28, 18, 8, 'MacBook Air M1', 'AP633379', 'Tecla Enter faltando', '2024-05-18'),
  (29, 6, 2, 'IdeaCentre AIO 3', 'LE988904', 'Gabinete amassado', '2024-05-20'),
  (30, 18, 8, 'MacBook Air M1', 'AP767277', 'Acompanha fonte e cabo de força', '2024-05-10'),
  (31, 4, 1, 'PowerEdge T150', 'DE938467', 'Etiqueta de patrimônio', '2025-04-21'),
  (32, 4, 1, 'PowerEdge T150', 'DE336799', 'Etiqueta de patrimônio', '2024-12-24'),
  (32, 7, 3, 'Smart Tank 581', 'HP971433', 'Etiqueta de patrimônio', '2024-12-07'),
  (33, 12, 22, 'Net 4+ 1200VA', 'SM114155', 'Gabinete amassado', '2025-08-19'),
  (33, 17, 17, 'PowerLite E20', 'EP481897', 'Sem carregador', '2025-08-20'),
  (34, 12, 22, 'Net 4+ 1200VA', 'SM879188', NULL, '2025-07-31'),
  (34, 5, 6, 'T35F 24 pol.', 'SA614357', 'Gabinete amassado', '2025-08-12'),
  (35, 17, 17, 'PowerLite E20', 'EP492161', NULL, '2025-10-27'),
  (36, 2, 4, 'Aspire 5 A515', 'AC516855', NULL, '2024-12-22'),
  (37, 10, 6, 'Galaxy Tab A8', 'SA756672', NULL, '2025-06-24'),
  (37, 5, 6, 'T35F 24 pol.', 'SA103606', NULL, '2025-07-09'),
  (38, 9, 5, 'PN41', 'AS583319', 'Gabinete amassado', '2024-11-15'),
  (39, 2, 4, 'Aspire 5 A515', 'AC299940', 'Etiqueta de patrimônio', '2024-09-20'),
  (39, 1, 16, 'Gamer Custom RTX', 'MS289916', NULL, '2024-08-26'),
  (40, 2, 3, '250 G8', 'HP996341', NULL, '2024-02-21');

/* SERVICO */
INSERT INTO servico (nome, descricao, valor_padrao, tempo_estimado_min) VALUES
  ('Diagnóstico técnico', 'Análise do equipamento e orçamento', 60.00, 30),
  ('Formatação com backup', 'Backup dos dados, formatação e reinstalação', 150.00, 180),
  ('Formatação sem backup', 'Formatação e reinstalação do sistema', 110.00, 120),
  ('Instalação de sistema operacional', 'Instalação e ativação do sistema', 90.00, 90),
  ('Limpeza interna e troca de pasta térmica', 'Limpeza de poeira e troca da pasta térmica', 120.00, 60),
  ('Troca de tela de notebook', 'Substituição do display', 180.00, 90),
  ('Troca de teclado de notebook', 'Substituição do teclado', 120.00, 60),
  ('Troca de bateria', 'Substituição da bateria', 80.00, 30),
  ('Upgrade de memória RAM', 'Instalação de módulo de memória', 50.00, 20),
  ('Troca de HD por SSD com clonagem', 'Clonagem do disco para SSD', 130.00, 120),
  ('Recuperação de dados', 'Recuperação de arquivos de disco com falha', 350.00, 480),
  ('Remoção de vírus e malware', 'Limpeza de vírus, adware e trojans', 100.00, 120),
  ('Reparo em placa-mãe (microsoldagem)', 'Troca de componentes da placa', 280.00, 240),
  ('Troca de fonte de alimentação', 'Substituição da fonte', 70.00, 30),
  ('Troca de conector de carga (DC jack)', 'Substituição do conector de energia', 140.00, 90),
  ('Montagem de computador', 'Montagem e testes de computador novo', 150.00, 180),
  ('Configuração de rede e Wi-Fi', 'Configuração de roteador e rede', 100.00, 60),
  ('Manutenção de impressora', 'Limpeza de cabeça e ajustes', 110.00, 90),
  ('Instalação de programas', 'Instalação de programas solicitados', 60.00, 45),
  ('Visita técnica', 'Atendimento no local do cliente', 90.00, 60),
  ('Troca de cooler/ventoinha', 'Substituição do cooler', 60.00, 30),
  ('Atualização de BIOS', 'Atualização de firmware da placa-mãe', 70.00, 40);

/* FORNECEDOR */
INSERT INTO fornecedor (nome, cnpj, telefone, email, cidade, uf) VALUES
  ('Distribuidora Info Sul', '86.210.761/0001-93', '(48) 3552-9157', 'vendas@distribuidora.com.br', 'Criciúma', 'SC'),
  ('Tech Peças Atacado', '07.751.062/0001-84', '(48) 3538-2125', 'vendas@tech.com.br', 'Florianópolis', 'SC'),
  ('Kabum Distribuição', '48.836.152/0001-55', '(11) 3111-3320', 'vendas@kabum.com.br', 'Limeira', 'SP'),
  ('Pichau Informática', '99.446.135/0001-42', '(48) 3870-2242', 'vendas@pichau.com.br', 'Joinville', 'SC'),
  ('Mega Byte Componentes', '61.994.569/0001-04', '(51) 3987-6091', 'vendas@mega.com.br', 'Porto Alegre', 'RS'),
  ('Alfa Telas e Displays', '39.828.640/0001-20', '(11) 3668-5124', 'vendas@alfa.com.br', 'São Paulo', 'SP'),
  ('Baterias Brasil', '87.464.397/0001-50', '(41) 3266-6862', 'vendas@baterias.com.br', 'Curitiba', 'PR'),
  ('Teclados & Cia', '84.441.930/0001-70', '(11) 3302-6531', 'vendas@teclados.com.br', 'São Paulo', 'SP'),
  ('Ingram Micro Brasil', '51.566.979/0001-09', '(11) 3485-2744', 'vendas@ingram.com.br', 'Barueri', 'SP'),
  ('Aldo Componentes', '56.795.965/0001-72', '(41) 3114-6836', 'vendas@aldo.com.br', 'Maringá', 'PR'),
  ('Oderço Distribuidora', '65.470.567/0001-77', '(41) 3145-1379', 'vendas@oderco.com.br', 'Maringá', 'PR'),
  ('Allied Tecnologia', '48.801.564/0001-50', '(11) 3493-5915', 'vendas@allied.com.br', 'São Paulo', 'SP'),
  ('SND Distribuição', '40.330.132/0001-04', '(11) 3150-7014', 'vendas@snd.com.br', 'São Paulo', 'SP'),
  ('Golden Distribuidora', '98.719.889/0001-66', '(41) 3155-5736', 'vendas@golden.com.br', 'Curitiba', 'PR'),
  ('Agis Distribuidora', '21.631.111/0001-76', '(11) 3703-7359', 'vendas@agis.com.br', 'Barueri', 'SP'),
  ('Print Suprimentos', '02.780.465/0001-38', '(48) 3670-8228', 'vendas@print.com.br', 'Criciúma', 'SC'),
  ('Energia Total Nobreaks', '30.642.482/0001-44', '(51) 3721-7507', 'vendas@energia.com.br', 'Caxias do Sul', 'RS'),
  ('Rede Conecta Atacado', '01.796.772/0001-44', '(48) 3903-1013', 'vendas@rede.com.br', 'Tubarão', 'SC'),
  ('Chip Center Eletrônicos', '41.263.478/0001-91', '(11) 3736-3469', 'vendas@chip.com.br', 'São Paulo', 'SP'),
  ('Sul Informática Atacado', '35.240.137/0001-06', '(48) 3495-2262', 'vendas@sul.com.br', 'Içara', 'SC');

/* PECA */
INSERT INTO peca (cod_fornecedor, nome, descricao, preco_custo, preco_venda, qtd_estoque, estoque_minimo) VALUES
  (1, 'SSD 240GB SATA', NULL, 95.94, 159.90, 10, 5),
  (1, 'SSD 480GB SATA', NULL, 143.94, 239.90, 13, 5),
  (3, 'SSD NVMe 1TB', NULL, 257.94, 429.90, 15, 3),
  (4, 'Memória DDR4 8GB 3200MHz', NULL, 101.94, 169.90, 5, 6),
  (4, 'Memória DDR4 16GB 3200MHz', NULL, 179.94, 299.90, 7, 4),
  (10, 'Memória DDR3 4GB 1600MHz', NULL, 47.94, 79.90, 13, 3),
  (5, 'HD 1TB SATA 7200rpm', NULL, 173.94, 289.90, 6, 3),
  (5, 'Fonte ATX 500W 80 Plus', NULL, 209.94, 349.90, 12, 3),
  (2, 'Fonte para notebook 65W universal', NULL, 71.94, 119.90, 9, 5),
  (7, 'Bateria notebook Dell 3 células', NULL, 173.94, 289.90, 9, 2),
  (7, 'Bateria notebook Lenovo 2 células', NULL, 155.94, 259.90, 1, 2),
  (6, 'Tela 15.6 pol. LED HD slim 30 pinos', NULL, 269.94, 449.90, 9, 3),
  (6, 'Tela 14 pol. LED HD slim 30 pinos', NULL, 239.94, 399.90, 4, 2),
  (8, 'Teclado notebook Dell Inspiron 15', NULL, 89.94, 149.90, 8, 2),
  (8, 'Teclado notebook Lenovo IdeaPad', NULL, 83.94, 139.90, 4, 2),
  (1, 'Pasta térmica Arctic MX-4 4g', NULL, 23.94, 39.90, 13, 10),
  (13, 'Cooler processador Intel box', NULL, 35.94, 59.90, 7, 3),
  (13, 'Cooler processador AMD Wraith', NULL, 41.94, 69.90, 13, 3),
  (19, 'Conector DC jack notebook', NULL, 17.94, 29.90, 22, 8),
  (19, 'Bateria CMOS CR2032', NULL, 4.14, 6.90, 31, 20),
  (20, 'Cabo SATA de dados', NULL, 7.74, 12.90, 23, 15),
  (18, 'Adaptador Wi-Fi USB', NULL, 53.94, 89.90, 15, 4),
  (16, 'Cartucho de tinta Epson T544 preto', NULL, 29.94, 49.90, 14, 6),
  (16, 'Toner Brother TN-2370', NULL, 131.94, 219.90, 19, 3),
  (17, 'Bateria nobreak 12V 7Ah', NULL, 77.94, 129.90, 3, 4);

/* ORDEM_SERVICO */
INSERT INTO ordem_servico (cod_cliente, cod_equipamento, cod_funcionario, cod_status, data_abertura, data_fechamento, defeito_relatado, valor_total) VALUES
  (39, 55, 14, 6, '2025-12-03 14:00:00', '2025-12-12 19:00:00', 'Muito lento', 359.80),
  (7, 10, 8, 6, '2025-12-07 10:15:00', '2025-12-11 12:15:00', 'Muito lento', 382.90),
  (25, 36, 18, 6, '2025-12-12 16:00:00', '2025-12-15 19:00:00', 'Desliga sozinho', 50.00),
  (3, 5, 2, 6, '2025-12-15 12:45:00', '2025-12-17 14:45:00', 'Windows não inicia', 449.00),
  (23, 32, 18, 6, '2025-12-22 09:30:00', '2026-01-01 15:30:00', 'Quer trocar o HD por SSD', 183.90),
  (24, 35, 2, 6, '2025-12-27 13:15:00', '2026-01-05 14:15:00', 'Sem internet no Wi-Fi', 54.00),
  (22, 31, 4, 6, '2025-12-30 17:00:00', '2026-01-04 18:00:00', 'Teclado com teclas falhando', 100.00),
  (2, 3, 8, 6, '2026-01-07 08:00:00', '2026-01-10 11:00:00', 'Sem internet no Wi-Fi', 389.90),
  (39, 55, 4, 6, '2026-01-09 14:45:00', '2026-01-14 17:45:00', 'Windows não inicia', 347.90),
  (4, 6, 18, 6, '2026-01-15 12:15:00', '2026-01-16 15:15:00', 'Muito lento', 414.90),
  (34, 49, 4, 6, '2026-01-22 13:00:00', '2026-01-24 19:00:00', 'Bateria não segura carga', 318.90),
  (28, 40, 14, 6, '2026-01-26 11:30:00', '2026-02-03 14:30:00', 'Muito lento', 165.00),
  (8, 12, 2, 6, '2026-01-31 14:00:00', '2026-02-01 20:00:00', 'Liga mas não dá vídeo', 99.00),
  (1, 2, 2, 7, '2026-02-03 13:15:00', '2026-02-05 17:15:00', 'Teclado com teclas falhando', 0.00),
  (17, 24, 8, 6, '2026-02-09 11:00:00', '2026-02-11 15:00:00', 'Muito lento', 255.90),
  (4, 6, 8, 6, '2026-02-16 11:30:00', '2026-02-17 12:30:00', 'Teclado com teclas falhando', 389.90),
  (16, 22, 14, 6, '2026-02-21 15:00:00', '2026-02-24 19:00:00', 'Muito lento', 180.00),
  (39, 56, 4, 6, '2026-02-26 15:00:00', '2026-03-02 17:00:00', 'Quer trocar o HD por SSD', 255.90),
  (25, 36, 6, 6, '2026-03-02 09:30:00', '2026-03-10 10:30:00', 'Windows não inicia', 597.90),
  (19, 26, 4, 6, '2026-03-06 08:45:00', '2026-03-09 11:45:00', 'Não carrega', 178.90),
  (32, 44, 14, 6, '2026-03-11 09:45:00', '2026-03-21 10:45:00', 'Esquentando muito e fazendo barulho', 311.90),
  (29, 41, 2, 6, '2026-03-15 12:15:00', '2026-03-16 16:15:00', 'Barulho no HD', 574.90),
  (5, 8, 18, 6, '2026-03-21 09:30:00', '2026-03-28 15:30:00', 'Quer trocar o HD por SSD', 299.90),
  (4, 7, 2, 6, '2026-03-27 08:15:00', '2026-04-03 09:15:00', 'Esquentando muito e fazendo barulho', 240.00),
  (27, 39, 2, 6, '2026-04-01 17:45:00', '2026-04-07 18:45:00', 'Sem internet no Wi-Fi', 701.90),
  (3, 5, 14, 6, '2026-04-06 09:45:00', '2026-04-07 14:45:00', 'Não liga', 554.90),
  (18, 25, 4, 6, '2026-04-10 11:00:00', '2026-04-13 12:00:00', 'Não liga', 369.90),
  (24, 35, 14, 6, '2026-04-13 09:30:00', '2026-04-18 10:30:00', 'Tela quebrada', 66.00),
  (17, 24, 14, 6, '2026-04-21 09:15:00', '2026-04-28 11:15:00', 'Quer aumentar a memória', 249.90),
  (17, 24, 18, 6, '2026-04-23 12:00:00', '2026-04-30 15:00:00', 'Esquentando muito e fazendo barulho', 429.80),
  (19, 26, 2, 7, '2026-04-30 15:45:00', '2026-05-07 21:45:00', 'Perdeu arquivos importantes', 0.00),
  (17, 24, 18, 6, '2026-05-05 17:45:00', '2026-05-09 22:45:00', 'Derramou café no teclado', 363.90),
  (1, 1, 2, 6, '2026-05-11 15:00:00', '2026-05-12 17:00:00', 'Windows não inicia', 123.90),
  (18, 25, 6, 6, '2026-05-14 10:45:00', '2026-05-20 11:45:00', 'Barulho no HD', 165.00),
  (25, 37, 14, 6, '2026-05-19 08:15:00', '2026-05-21 09:15:00', 'Tela azul frequente', 337.90),
  (34, 49, 8, 6, '2026-05-23 08:15:00', '2026-05-26 13:15:00', 'Tela azul frequente', 729.90),
  (39, 55, 4, 6, '2026-05-30 10:30:00', '2026-06-06 14:30:00', 'Teclado com teclas falhando', 90.00),
  (27, 39, 14, 6, '2026-06-04 15:45:00', '2026-06-12 17:45:00', 'Caiu no chão', 539.90),
  (3, 5, 4, 6, '2026-06-07 11:15:00', '2026-06-15 12:15:00', 'Desliga sozinho', 183.90),
  (17, 24, 8, 6, '2026-06-13 15:00:00', '2026-06-14 19:00:00', 'Windows não inicia', 629.90),
  (23, 32, 6, 6, '2026-06-17 15:00:00', '2026-06-19 16:00:00', 'Sem internet no Wi-Fi', 691.90),
  (16, 22, 2, 6, '2026-06-24 13:30:00', '2026-06-29 18:30:00', 'Teclado com teclas falhando', 460.00),
  (12, 17, 14, 6, '2026-06-28 14:00:00', '2026-07-08 17:00:00', 'Sem internet no Wi-Fi', 294.90),
  (25, 37, 2, 6, '2026-07-01 08:00:00', '2026-07-06 12:00:00', 'Perdeu arquivos importantes', 100.00),
  (34, 49, 14, 7, '2026-07-07 17:15:00', '2026-07-08 23:15:00', 'Esquentando muito e fazendo barulho', 0.00),
  (11, 16, 14, 6, '2026-07-11 12:30:00', '2026-07-21 15:30:00', 'Windows não inicia', 668.90),
  (12, 17, 6, 6, '2026-07-18 15:30:00', '2026-07-25 21:30:00', 'Esquentando muito e fazendo barulho', 476.80),
  (33, 46, 6, 6, '2026-07-24 09:45:00', '2026-07-25 13:45:00', 'Esquentando muito e fazendo barulho', 389.90),
  (30, 42, 14, 6, '2026-07-29 17:00:00', '2026-08-06 21:00:00', 'Tela azul frequente', 559.80),
  (14, 20, 4, 6, '2026-07-31 16:00:00', '2026-08-07 18:00:00', 'Caiu no chão', 869.80),
  (33, 47, 4, 6, '2026-08-08 09:00:00', '2026-08-15 12:00:00', 'Não liga', 258.90),
  (6, 9, 14, 6, '2026-08-12 16:30:00', '2026-08-20 21:30:00', 'Muito lento', 160.00),
  (25, 37, 8, 6, '2026-08-18 16:30:00', '2026-08-24 20:30:00', 'Não liga', 248.90),
  (39, 55, 8, 6, '2026-08-21 16:15:00', '2026-08-30 19:15:00', 'Esquentando muito e fazendo barulho', 129.00),
  (3, 5, 14, 6, '2026-08-26 16:45:00', '2026-08-30 18:45:00', 'Muito lento', 276.90),
  (9, 14, 2, 6, '2026-08-30 17:00:00', '2026-09-04 20:00:00', 'Impressora manchando a folha', 574.90),
  (6, 9, 2, 6, '2026-09-04 16:15:00', '2026-09-09 18:15:00', 'Desliga sozinho', 100.00),
  (8, 13, 2, 6, '2026-09-09 15:45:00', '2026-09-17 17:45:00', 'Esquentando muito e fazendo barulho', 189.90),
  (22, 31, 14, 6, '2026-09-14 16:45:00', '2026-09-24 20:45:00', 'Esquentando muito e fazendo barulho', 269.90),
  (38, 54, 6, 6, '2026-09-19 09:30:00', '2026-09-23 14:30:00', 'Derramou café no teclado', 110.00),
  (3, 5, 6, 6, '2026-09-26 12:30:00', '2026-10-04 13:30:00', 'Tela quebrada', 100.00),
  (17, 24, 6, 6, '2026-09-30 10:45:00', '2026-10-03 14:45:00', 'Barulho no HD', 81.00),
  (37, 52, 2, 6, '2026-10-03 10:45:00', '2026-10-12 12:45:00', 'Quer aumentar a memória', 454.90),
  (16, 22, 18, 6, '2026-10-11 13:30:00', '2026-10-12 15:30:00', 'Windows não inicia', 341.90),
  (10, 15, 4, 6, '2026-10-13 16:15:00', '2026-10-16 18:15:00', 'Windows não inicia', 582.90),
  (23, 32, 18, 6, '2026-10-19 12:30:00', '2026-10-28 13:30:00', 'Teclado com teclas falhando', 352.90),
  (9, 14, 4, 1, '2026-10-24 16:45:00', NULL, 'Sem internet no Wi-Fi', 0.00),
  (24, 34, 8, 11, '2026-10-28 13:45:00', NULL, 'Desliga sozinho', 0.00),
  (37, 52, 8, 12, '2026-11-03 17:15:00', NULL, 'Esquentando muito e fazendo barulho', 0.00),
  (13, 18, 2, 5, '2026-11-08 10:45:00', NULL, 'Não carrega', 0.00);

/* LAUDO_TECNICO */
INSERT INTO laudo_tecnico (cod_os, cod_funcionario, diagnostico, solucao, data_laudo) VALUES
  (1, 7, 'Curto em componente da placa-mãe.', 'Executado: diagnóstico técnico, reparo em placa-mãe (microsoldagem).', '2025-12-04 06:00:00'),
  (2, 5, 'HD com setores defeituosos.', 'Executado: troca de hd por ssd com clonagem.', '2025-12-08 07:15:00'),
  (3, 7, 'Memória insuficiente para o uso.', 'Executado: upgrade de memória ram.', '2025-12-13 03:00:00'),
  (4, 7, 'Disco com falha mecânica.', 'Executado: recuperação de dados, formatação sem backup.', '2025-12-15 14:45:00'),
  (5, 13, 'Conector de carga solto da placa.', 'Executado: troca de conector de carga (dc jack).', '2025-12-22 12:30:00'),
  (6, 16, 'Instalação de programas solicitada.', 'Executado: instalação de programas.', '2025-12-28 12:15:00'),
  (7, 9, 'Configuração de rede incorreta.', 'Executado: configuração de rede e wi-fi.', '2025-12-31 01:00:00'),
  (8, 13, 'Cabeça de impressão entupida.', 'Executado: diagnóstico técnico, manutenção de impressora.', '2026-01-07 16:00:00'),
  (9, 3, 'Bateria com desgaste acima de 70%.', 'Executado: troca de bateria.', '2026-01-10 19:45:00'),
  (10, 1, 'Memória insuficiente para o uso.', 'Executado: diagnóstico técnico, upgrade de memória ram.', '2026-01-15 22:15:00'),
  (11, 11, 'Cabeça de impressão entupida.', 'Executado: manutenção de impressora.', '2026-01-23 16:00:00'),
  (12, 5, 'Sistema corrompido; necessária formatação com backup.', 'Executado: formatação com backup.', '2026-01-26 21:30:00'),
  (13, 1, 'Disco novo sem sistema operacional.', 'Executado: instalação de sistema operacional.', '2026-02-01 14:00:00'),
  (14, 5, 'Sem defeito de hardware aparente.', NULL, '2026-02-04 06:15:00'),
  (15, 3, 'Bateria com desgaste acima de 70%.', 'Executado: troca de bateria, instalação de programas.', '2026-02-09 22:00:00'),
  (16, 16, 'Teclado com trilhas oxidadas.', 'Executado: diagnóstico técnico, troca de teclado de notebook, instalação de programas.', '2026-02-16 15:30:00'),
  (17, 5, 'Teclado com trilhas oxidadas.', 'Executado: diagnóstico técnico, troca de teclado de notebook.', '2026-02-22 17:00:00'),
  (18, 3, 'Configuração de rede incorreta.', 'Executado: diagnóstico técnico, configuração de rede e wi-fi.', '2026-02-27 09:00:00'),
  (19, 9, 'Display trincado, sem imagem.', 'Executado: troca de tela de notebook.', '2026-03-03 04:30:00'),
  (20, 3, 'Memória insuficiente para o uso.', 'Executado: diagnóstico técnico, upgrade de memória ram.', '2026-03-06 14:45:00'),
  (21, 1, 'Teclado com trilhas oxidadas.', 'Executado: diagnóstico técnico, troca de teclado de notebook.', '2026-03-12 03:45:00'),
  (22, 16, 'Disco com falha mecânica.', 'Executado: recuperação de dados, troca de teclado de notebook.', '2026-03-15 14:15:00'),
  (23, 5, 'Instalação de programas solicitada.', 'Executado: diagnóstico técnico, instalação de programas, limpeza interna e troca de pasta térmica.', '2026-03-22 01:30:00'),
  (24, 5, 'Atendimento no local.', 'Executado: diagnóstico técnico, visita técnica.', '2026-03-27 16:15:00'),
  (25, 7, 'Bateria com desgaste acima de 70%.', 'Executado: troca de bateria, troca de tela de notebook.', '2026-04-02 23:45:00'),
  (26, 3, 'Acúmulo de poeira e pasta térmica ressecada.', 'Executado: diagnóstico técnico, limpeza interna e troca de pasta térmica, recuperação de dados.', '2026-04-06 21:45:00'),
  (27, 11, 'Bateria com desgaste acima de 70%.', 'Executado: troca de bateria.', '2026-04-11 11:00:00'),
  (28, 7, 'Ventoinha travada.', 'Executado: troca de cooler/ventoinha.', '2026-04-14 03:30:00'),
  (29, 16, 'Acúmulo de poeira e pasta térmica ressecada.', 'Executado: diagnóstico técnico, limpeza interna e troca de pasta térmica.', '2026-04-21 23:15:00'),
  (30, 16, 'Teclado com trilhas oxidadas.', 'Executado: troca de teclado de notebook, troca de conector de carga (dc jack).', '2026-04-23 23:00:00'),
  (31, 11, 'Sem defeito de hardware aparente.', NULL, '2026-04-30 17:45:00'),
  (32, 5, 'Sistema corrompido; necessária formatação com backup.', 'Executado: diagnóstico técnico, formatação com backup.', '2026-05-06 07:45:00'),
  (33, 13, 'Ventoinha travada.', 'Executado: troca de cooler/ventoinha.', '2026-05-12 10:00:00'),
  (34, 1, 'Sistema corrompido; necessária formatação com backup.', 'Executado: formatação com backup.', '2026-05-15 03:45:00'),
  (35, 16, 'Teclado com trilhas oxidadas.', 'Executado: troca de teclado de notebook, visita técnica.', '2026-05-19 23:15:00'),
  (36, 5, 'Display trincado, sem imagem.', 'Executado: troca de tela de notebook, formatação com backup.', '2026-05-23 11:15:00'),
  (37, 3, 'Disco novo sem sistema operacional.', 'Executado: instalação de sistema operacional.', '2026-05-31 01:30:00'),
  (38, 1, 'Disco com falha mecânica.', 'Executado: recuperação de dados, troca de fonte de alimentação.', '2026-06-05 18:45:00'),
  (39, 5, 'Conector de carga solto da placa.', 'Executado: troca de conector de carga (dc jack).', '2026-06-08 17:15:00'),
  (40, 16, 'Display trincado, sem imagem.', 'Executado: troca de tela de notebook.', '2026-06-14 11:00:00'),
  (41, 1, 'Bateria com desgaste acima de 70%.', 'Executado: troca de bateria, troca de tela de notebook.', '2026-06-18 19:00:00'),
  (42, 7, 'Sistema corrompido; cliente dispensou backup.', 'Executado: formatação sem backup, recuperação de dados.', '2026-06-24 17:30:00'),
  (43, 3, 'Sistema corrompido; necessária formatação com backup.', 'Executado: formatação com backup.', '2026-06-28 16:00:00'),
  (44, 16, 'Infecção por adware e trojans.', 'Executado: remoção de vírus e malware.', '2026-07-01 21:00:00'),
  (45, 3, 'Sem defeito de hardware aparente.', NULL, '2026-07-08 12:15:00'),
  (46, 9, 'Disco com falha mecânica.', 'Executado: recuperação de dados, manutenção de impressora.', '2026-07-11 18:30:00'),
  (47, 9, 'Cabeça de impressão entupida.', 'Executado: manutenção de impressora, troca de cooler/ventoinha.', '2026-07-19 03:30:00'),
  (48, 13, 'Sistema corrompido; necessária formatação com backup.', 'Executado: formatação com backup.', '2026-07-25 07:45:00'),
  (49, 13, 'Bateria com desgaste acima de 70%.', 'Executado: troca de bateria, configuração de rede e wi-fi.', '2026-07-30 15:00:00'),
  (50, 11, 'HD com setores defeituosos.', 'Executado: troca de hd por ssd com clonagem, montagem de computador.', '2026-08-01 02:00:00'),
  (51, 5, 'Curto em componente da placa-mãe.', 'Executado: reparo em placa-mãe (microsoldagem).', '2026-08-09 03:00:00'),
  (52, 16, 'Infecção por adware e trojans.', 'Executado: diagnóstico técnico, remoção de vírus e malware.', '2026-08-13 06:30:00'),
  (53, 11, 'Fonte queimada.', 'Executado: diagnóstico técnico, troca de fonte de alimentação.', '2026-08-19 05:30:00'),
  (54, 9, 'BIOS desatualizada causando instabilidade.', 'Executado: diagnóstico técnico, atualização de bios.', '2026-08-22 18:15:00'),
  (55, 16, 'HD com setores defeituosos.', 'Executado: troca de hd por ssd com clonagem.', '2026-08-26 23:45:00'),
  (56, 5, 'Montagem de nova máquina solicitada.', 'Executado: montagem de computador, remoção de vírus e malware.', '2026-08-31 14:00:00'),
  (57, 11, 'Configuração de rede incorreta.', 'Executado: configuração de rede e wi-fi.', '2026-09-05 12:15:00'),
  (58, 9, 'Configuração de rede incorreta.', 'Executado: configuração de rede e wi-fi.', '2026-09-10 04:45:00'),
  (59, 9, 'Teclado com trilhas oxidadas.', 'Executado: troca de teclado de notebook.', '2026-09-15 22:45:00'),
  (60, 11, 'Infecção por adware e trojans.', 'Executado: remoção de vírus e malware.', '2026-09-20 12:30:00'),
  (61, 1, 'Infecção por adware e trojans.', 'Executado: remoção de vírus e malware.', '2026-09-27 15:30:00'),
  (62, 7, 'Disco novo sem sistema operacional.', 'Executado: instalação de sistema operacional.', '2026-09-30 23:45:00'),
  (63, 3, 'Curto em componente da placa-mãe.', 'Executado: reparo em placa-mãe (microsoldagem), troca de conector de carga (dc jack).', '2026-10-03 21:45:00'),
  (64, 9, 'Teclado com trilhas oxidadas.', 'Executado: diagnóstico técnico, troca de teclado de notebook.', '2026-10-12 10:30:00'),
  (65, 9, 'HD com setores defeituosos.', 'Executado: troca de hd por ssd com clonagem, reparo em placa-mãe (microsoldagem).', '2026-10-14 11:15:00'),
  (66, 13, 'Curto em componente da placa-mãe.', 'Executado: reparo em placa-mãe (microsoldagem), troca de cooler/ventoinha.', '2026-10-19 16:30:00'),
  (68, 5, 'Sistema corrompido; cliente dispensou backup.', 'Executado: formatação sem backup, troca de tela de notebook.', '2026-10-29 01:45:00'),
  (69, 16, 'Configuração de rede incorreta.', 'Executado: configuração de rede e wi-fi, upgrade de memória ram.', '2026-11-04 09:15:00'),
  (70, 7, 'Infecção por adware e trojans.', 'Executado: remoção de vírus e malware, recuperação de dados.', '2026-11-08 15:45:00');

/* OS_SERVICO */
INSERT INTO os_servico (cod_os, cod_servico, quantidade, valor_unitario) VALUES
  (1, 1, 1, 66.00),
  (1, 13, 1, 280.00),
  (2, 10, 1, 143.00),
  (3, 9, 1, 50.00),
  (4, 11, 1, 350.00),
  (4, 3, 1, 99.00),
  (5, 15, 1, 154.00),
  (6, 19, 1, 54.00),
  (7, 17, 1, 100.00),
  (8, 1, 1, 60.00),
  (8, 18, 1, 110.00),
  (9, 8, 1, 88.00),
  (10, 1, 1, 60.00),
  (10, 9, 1, 55.00),
  (11, 18, 1, 99.00),
  (12, 2, 1, 165.00),
  (13, 4, 1, 99.00),
  (14, 1, 1, 66.00),
  (15, 8, 1, 72.00),
  (15, 19, 1, 54.00),
  (16, 1, 1, 60.00),
  (16, 7, 1, 120.00),
  (16, 19, 1, 60.00),
  (17, 1, 1, 60.00),
  (17, 7, 1, 120.00),
  (18, 1, 1, 66.00),
  (18, 17, 1, 100.00),
  (19, 6, 1, 198.00),
  (20, 1, 1, 54.00),
  (20, 9, 1, 45.00),
  (21, 1, 1, 54.00),
  (21, 7, 1, 108.00),
  (22, 11, 1, 315.00),
  (22, 7, 1, 120.00),
  (23, 1, 1, 60.00),
  (23, 19, 1, 60.00),
  (23, 5, 1, 120.00),
  (24, 1, 1, 60.00),
  (24, 20, 2, 90.00),
  (25, 8, 1, 72.00),
  (25, 6, 1, 180.00),
  (26, 1, 1, 60.00),
  (26, 5, 1, 120.00),
  (26, 11, 1, 315.00),
  (27, 8, 1, 80.00),
  (28, 21, 1, 66.00),
  (29, 1, 1, 60.00),
  (29, 5, 1, 120.00),
  (30, 7, 1, 120.00),
  (30, 15, 1, 140.00),
  (31, 1, 1, 60.00),
  (32, 1, 1, 54.00),
  (32, 2, 1, 150.00),
  (33, 21, 1, 54.00),
  (34, 2, 1, 165.00),
  (35, 7, 1, 108.00),
  (35, 20, 1, 90.00),
  (36, 6, 1, 180.00),
  (36, 2, 1, 150.00),
  (37, 4, 1, 90.00),
  (38, 11, 1, 350.00),
  (38, 14, 1, 70.00),
  (39, 15, 1, 154.00),
  (40, 6, 1, 180.00),
  (41, 8, 1, 80.00),
  (41, 6, 1, 162.00),
  (42, 3, 1, 110.00),
  (42, 11, 1, 350.00),
  (43, 2, 1, 135.00),
  (44, 12, 1, 100.00),
  (45, 1, 1, 66.00),
  (46, 11, 1, 350.00),
  (46, 18, 1, 99.00),
  (47, 18, 1, 121.00),
  (47, 21, 1, 66.00),
  (48, 2, 1, 150.00),
  (49, 8, 1, 80.00),
  (49, 17, 1, 100.00),
  (50, 10, 1, 130.00),
  (50, 16, 1, 150.00),
  (51, 13, 1, 252.00),
  (52, 1, 1, 60.00),
  (52, 12, 1, 100.00),
  (53, 1, 1, 66.00),
  (53, 14, 1, 63.00),
  (54, 1, 1, 66.00),
  (54, 22, 1, 63.00),
  (55, 10, 1, 117.00),
  (56, 16, 1, 135.00),
  (56, 12, 1, 90.00),
  (57, 17, 1, 100.00),
  (58, 17, 1, 100.00),
  (59, 7, 1, 120.00),
  (60, 12, 1, 110.00),
  (61, 12, 1, 100.00),
  (62, 4, 1, 81.00),
  (63, 13, 1, 308.00),
  (63, 15, 1, 140.00),
  (64, 1, 1, 60.00),
  (64, 7, 1, 132.00),
  (65, 10, 1, 143.00),
  (65, 13, 1, 280.00),
  (66, 13, 1, 280.00),
  (66, 21, 1, 66.00),
  (68, 3, 1, 121.00),
  (68, 6, 1, 180.00),
  (69, 17, 1, 90.00),
  (69, 9, 1, 50.00),
  (70, 12, 1, 90.00),
  (70, 11, 1, 385.00);

/* OS_PECA — o gatilho tr_os_peca_baixa_estoque dá baixa no estoque de cada peça */

/* OS_PECA */
INSERT INTO os_peca (cod_os, cod_peca, quantidade, valor_unitario) VALUES
  (1, 20, 2, 6.90),
  (2, 2, 1, 239.90),
  (5, 19, 1, 29.90),
  (8, 24, 1, 219.90),
  (9, 11, 1, 259.90),
  (10, 5, 1, 299.90),
  (11, 24, 1, 219.90),
  (15, 25, 1, 129.90),
  (16, 14, 1, 149.90),
  (18, 22, 1, 89.90),
  (19, 13, 1, 399.90),
  (20, 6, 1, 79.90),
  (21, 14, 1, 149.90),
  (22, 15, 1, 139.90),
  (23, 17, 1, 59.90),
  (25, 12, 1, 449.90),
  (26, 17, 1, 59.90),
  (27, 10, 1, 289.90),
  (29, 18, 1, 69.90),
  (30, 15, 1, 139.90),
  (30, 19, 1, 29.90),
  (32, 1, 1, 159.90),
  (33, 18, 1, 69.90),
  (35, 15, 1, 139.90),
  (36, 13, 1, 399.90),
  (38, 9, 1, 119.90),
  (39, 19, 1, 29.90),
  (40, 12, 1, 449.90),
  (41, 12, 1, 449.90),
  (43, 1, 1, 159.90),
  (46, 24, 1, 219.90),
  (47, 24, 1, 219.90),
  (47, 18, 1, 69.90),
  (48, 2, 1, 239.90),
  (49, 10, 1, 289.90),
  (49, 22, 1, 89.90),
  (50, 2, 1, 239.90),
  (50, 8, 1, 349.90),
  (51, 20, 1, 6.90),
  (53, 9, 1, 119.90),
  (55, 1, 1, 159.90),
  (56, 8, 1, 349.90),
  (58, 22, 1, 89.90),
  (59, 14, 1, 149.90),
  (63, 20, 1, 6.90),
  (64, 14, 1, 149.90),
  (65, 1, 1, 159.90),
  (66, 20, 1, 6.90),
  (68, 13, 1, 399.90),
  (69, 22, 1, 89.90),
  (69, 6, 1, 79.90);

/* PAGAMENTO */
INSERT INTO pagamento (cod_os, forma_pagamento, valor, parcelas, data_pagamento) VALUES
  (1, 'dinheiro', 359.80, 1, '2025-12-12 19:00:00'),
  (2, 'credito', 382.90, 2, '2025-12-11 12:15:00'),
  (3, 'pix', 50.00, 1, '2025-12-15 19:00:00'),
  (4, 'credito', 449.00, 1, '2025-12-17 14:45:00'),
  (5, 'pix', 183.90, 1, '2026-01-01 15:30:00'),
  (6, 'debito', 54.00, 1, '2026-01-05 14:15:00'),
  (7, 'pix', 100.00, 1, '2026-01-04 18:00:00'),
  (8, 'credito', 389.90, 2, '2026-01-10 11:00:00'),
  (9, 'boleto', 347.90, 1, '2026-01-14 17:45:00'),
  (10, 'credito', 414.90, 2, '2026-01-16 15:15:00'),
  (11, 'dinheiro', 318.90, 1, '2026-01-24 19:00:00'),
  (12, 'pix', 165.00, 1, '2026-02-03 14:30:00'),
  (13, 'debito', 99.00, 1, '2026-02-01 20:00:00'),
  (15, 'boleto', 255.90, 1, '2026-02-11 15:00:00'),
  (16, 'pix', 389.90, 1, '2026-02-17 12:30:00'),
  (17, 'pix', 180.00, 1, '2026-02-24 19:00:00'),
  (18, 'pix', 255.90, 1, '2026-03-02 17:00:00'),
  (19, 'pix', 597.90, 1, '2026-03-10 10:30:00'),
  (20, 'debito', 178.90, 1, '2026-03-09 11:45:00'),
  (21, 'boleto', 311.90, 1, '2026-03-21 10:45:00'),
  (22, 'pix', 287.45, 1, '2026-03-16 16:15:00'),
  (22, 'credito', 287.45, 4, '2026-03-16 16:15:00'),
  (23, 'boleto', 299.90, 1, '2026-03-28 15:30:00'),
  (24, 'pix', 240.00, 1, '2026-04-03 09:15:00'),
  (25, 'pix', 350.95, 1, '2026-04-07 18:45:00'),
  (25, 'credito', 350.95, 4, '2026-04-07 18:45:00'),
  (26, 'debito', 554.90, 1, '2026-04-07 14:45:00'),
  (27, 'pix', 369.90, 1, '2026-04-13 12:00:00'),
  (28, 'debito', 66.00, 1, '2026-04-18 10:30:00'),
  (29, 'pix', 249.90, 1, '2026-04-28 11:15:00'),
  (30, 'dinheiro', 429.80, 1, '2026-04-30 15:00:00'),
  (32, 'pix', 363.90, 1, '2026-05-09 22:45:00'),
  (33, 'pix', 123.90, 1, '2026-05-12 17:00:00'),
  (34, 'pix', 165.00, 1, '2026-05-20 11:45:00'),
  (35, 'dinheiro', 337.90, 1, '2026-05-21 09:15:00'),
  (36, 'pix', 729.90, 1, '2026-05-26 13:15:00'),
  (37, 'pix', 90.00, 1, '2026-06-06 14:30:00'),
  (38, 'credito', 539.90, 1, '2026-06-12 17:45:00'),
  (39, 'pix', 183.90, 1, '2026-06-15 12:15:00'),
  (40, 'pix', 314.95, 1, '2026-06-14 19:00:00'),
  (40, 'credito', 314.95, 3, '2026-06-14 19:00:00'),
  (41, 'pix', 345.95, 1, '2026-06-19 16:00:00'),
  (41, 'credito', 345.95, 4, '2026-06-19 16:00:00'),
  (42, 'pix', 230.00, 1, '2026-06-29 18:30:00'),
  (42, 'credito', 230.00, 2, '2026-06-29 18:30:00'),
  (43, 'credito', 294.90, 3, '2026-07-08 17:00:00'),
  (44, 'dinheiro', 100.00, 1, '2026-07-06 12:00:00'),
  (46, 'dinheiro', 668.90, 1, '2026-07-21 15:30:00'),
  (47, 'dinheiro', 476.80, 1, '2026-07-25 21:30:00'),
  (48, 'debito', 389.90, 1, '2026-07-25 13:45:00'),
  (49, 'pix', 279.90, 1, '2026-08-06 21:00:00'),
  (49, 'credito', 279.90, 4, '2026-08-06 21:00:00'),
  (50, 'pix', 434.90, 1, '2026-08-07 18:00:00'),
  (50, 'credito', 434.90, 3, '2026-08-07 18:00:00'),
  (51, 'dinheiro', 258.90, 1, '2026-08-15 12:00:00'),
  (52, 'credito', 160.00, 2, '2026-08-20 21:30:00'),
  (53, 'pix', 248.90, 1, '2026-08-24 20:30:00'),
  (54, 'pix', 129.00, 1, '2026-08-30 19:15:00'),
  (55, 'dinheiro', 276.90, 1, '2026-08-30 18:45:00'),
  (56, 'dinheiro', 574.90, 1, '2026-09-04 20:00:00'),
  (57, 'pix', 100.00, 1, '2026-09-09 18:15:00'),
  (58, 'dinheiro', 189.90, 1, '2026-09-17 17:45:00'),
  (59, 'pix', 269.90, 1, '2026-09-24 20:45:00'),
  (60, 'dinheiro', 110.00, 1, '2026-09-23 14:30:00'),
  (61, 'boleto', 100.00, 1, '2026-10-04 13:30:00'),
  (62, 'credito', 81.00, 3, '2026-10-03 14:45:00'),
  (63, 'pix', 227.45, 1, '2026-10-12 12:45:00'),
  (63, 'credito', 227.45, 4, '2026-10-12 12:45:00'),
  (64, 'dinheiro', 341.90, 1, '2026-10-12 15:30:00'),
  (65, 'pix', 582.90, 1, '2026-10-16 18:15:00'),
  (66, 'pix', 352.90, 1, '2026-10-28 13:30:00');

-- >>>>>>>>>> scripts/dml/popula_volume.sql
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
