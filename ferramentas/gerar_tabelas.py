"""Grava scripts/ddl/tabelas/<tabela>.sql e scripts/ddl/indices/<indice>.sql a partir do modelo do grupo
(15 tabelas), acrescentando DROP IF EXISTS no início e COMMENTs (descrições usadas no dicionário de dados).
Uso: python ferramentas/gerar_tabelas.py
"""
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
TAB = RAIZ / "scripts" / "ddl" / "tabelas"
IDX = RAIZ / "scripts" / "ddl" / "indices"

TABELAS = {
"cliente": ("""CREATE TABLE cliente (
    cod_cliente    INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome           VARCHAR(120) NOT NULL,
    cpf_cnpj       VARCHAR(18)  NOT NULL UNIQUE,
    telefone       VARCHAR(20),
    email          VARCHAR(120),
    endereco       VARCHAR(200),
    cidade         VARCHAR(80),
    uf             CHAR(2),
    data_cadastro  DATE NOT NULL DEFAULT CURRENT_DATE
);""", "Clientes da assistência técnica (pessoa física ou jurídica)", {
    "cod_cliente": "Código identificador do cliente", "nome": "Nome do cliente ou razão social",
    "cpf_cnpj": "CPF (pessoa física) ou CNPJ (pessoa jurídica), com máscara", "telefone": "Telefone de contato",
    "email": "E-mail de contato", "endereco": "Endereço (rua, número, bairro)", "cidade": "Cidade",
    "uf": "Sigla da UF", "data_cadastro": "Data do cadastro do cliente"}),

"cargo": ("""CREATE TABLE cargo (
    cod_cargo      INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome           VARCHAR(60) NOT NULL UNIQUE,
    salario_base   NUMERIC(10,2) NOT NULL DEFAULT 0 CHECK (salario_base >= 0)
);""", "Cargos dos funcionários", {
    "cod_cargo": "Código identificador do cargo", "nome": "Nome do cargo",
    "salario_base": "Salário base do cargo em reais"}),

"funcionario": ("""CREATE TABLE funcionario (
    cod_funcionario INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    cod_cargo       INT NOT NULL REFERENCES cargo (cod_cargo),
    nome            VARCHAR(120) NOT NULL,
    cpf             VARCHAR(14)  NOT NULL UNIQUE,
    telefone        VARCHAR(20),
    email           VARCHAR(120),
    data_admissao   DATE NOT NULL DEFAULT CURRENT_DATE,
    ativo           BOOLEAN NOT NULL DEFAULT TRUE
);""", "Funcionários (atendentes, técnicos, gerentes...)", {
    "cod_funcionario": "Código identificador do funcionário", "cod_cargo": "Cargo do funcionário",
    "nome": "Nome do funcionário", "cpf": "CPF do funcionário, com máscara", "telefone": "Telefone de contato",
    "email": "E-mail do funcionário", "data_admissao": "Data de admissão",
    "ativo": "Indica se o funcionário está ativo"}),

"tipo_equipamento": ("""CREATE TABLE tipo_equipamento (
    cod_tipo  INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome      VARCHAR(60) NOT NULL UNIQUE   -- desktop, notebook, impressora...
);""", "Tipos de equipamento atendidos", {
    "cod_tipo": "Código identificador do tipo de equipamento", "nome": "Nome do tipo (desktop, notebook...)"}),

"marca": ("""CREATE TABLE marca (
    cod_marca  INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome       VARCHAR(60) NOT NULL UNIQUE
);""", "Marcas/fabricantes de equipamentos", {
    "cod_marca": "Código identificador da marca", "nome": "Nome da marca"}),

"equipamento": ("""CREATE TABLE equipamento (
    cod_equipamento INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    cod_cliente     INT NOT NULL REFERENCES cliente (cod_cliente),
    cod_tipo        INT NOT NULL REFERENCES tipo_equipamento (cod_tipo),
    cod_marca       INT NOT NULL REFERENCES marca (cod_marca),
    modelo          VARCHAR(80),
    numero_serie    VARCHAR(80),
    descricao       TEXT,
    data_cadastro   DATE NOT NULL DEFAULT CURRENT_DATE
);""", "Equipamentos dos clientes trazidos para manutenção", {
    "cod_equipamento": "Código identificador do equipamento", "cod_cliente": "Cliente dono do equipamento",
    "cod_tipo": "Tipo do equipamento", "cod_marca": "Marca do equipamento", "modelo": "Modelo do equipamento",
    "numero_serie": "Número de série", "descricao": "Descrição/estado físico do equipamento",
    "data_cadastro": "Data do cadastro do equipamento"}),

"status_os": ("""CREATE TABLE status_os (
    cod_status  INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome        VARCHAR(40) NOT NULL UNIQUE
);""", "Situações possíveis de uma ordem de serviço", {
    "cod_status": "Código identificador do status", "nome": "Nome do status (Aberta, Concluída...)"}),

"ordem_servico": ("""CREATE TABLE ordem_servico (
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
);""", "Ordens de serviço abertas para cada equipamento recebido", {
    "cod_os": "Número da ordem de serviço", "cod_cliente": "Cliente da OS",
    "cod_equipamento": "Equipamento em manutenção", "cod_funcionario": "Atendente que abriu a OS",
    "cod_status": "Status atual da OS", "data_abertura": "Data e hora de abertura",
    "data_fechamento": "Data e hora de fechamento (entrega)", "defeito_relatado": "Defeito relatado pelo cliente",
    "valor_total": "Valor total da OS (serviços + peças), gravado ao finalizar"}),

"laudo_tecnico": ("""CREATE TABLE laudo_tecnico (
    cod_laudo        INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    cod_os           INT NOT NULL REFERENCES ordem_servico (cod_os) ON DELETE CASCADE,
    cod_funcionario  INT NOT NULL REFERENCES funcionario (cod_funcionario), -- técnico
    diagnostico      TEXT NOT NULL,
    solucao          TEXT,
    data_laudo       TIMESTAMP NOT NULL DEFAULT NOW()
);""", "Laudos técnicos (diagnóstico e solução) de cada OS", {
    "cod_laudo": "Código identificador do laudo", "cod_os": "Ordem de serviço do laudo",
    "cod_funcionario": "Técnico responsável pelo laudo", "diagnostico": "Diagnóstico do técnico",
    "solucao": "Solução aplicada", "data_laudo": "Data e hora do laudo"}),

"servico": ("""CREATE TABLE servico (
    cod_servico          INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome                 VARCHAR(100) NOT NULL UNIQUE,
    descricao            TEXT,
    valor_padrao         NUMERIC(10,2) NOT NULL CHECK (valor_padrao >= 0),
    tempo_estimado_min   INT CHECK (tempo_estimado_min > 0)
);""", "Catálogo de serviços oferecidos", {
    "cod_servico": "Código identificador do serviço", "nome": "Nome do serviço",
    "descricao": "Descrição do serviço", "valor_padrao": "Preço padrão em reais",
    "tempo_estimado_min": "Tempo estimado de execução em minutos"}),

"os_servico": ("""CREATE TABLE os_servico (
    cod_os          INT NOT NULL REFERENCES ordem_servico (cod_os) ON DELETE CASCADE,
    cod_servico     INT NOT NULL REFERENCES servico (cod_servico),
    quantidade      INT NOT NULL DEFAULT 1 CHECK (quantidade > 0),
    valor_unitario  NUMERIC(10,2) NOT NULL CHECK (valor_unitario >= 0),
    PRIMARY KEY (cod_os, cod_servico)
);""", "Serviços executados em cada OS (relação N x N)", {
    "cod_os": "Ordem de serviço", "cod_servico": "Serviço executado", "quantidade": "Quantidade executada",
    "valor_unitario": "Valor unitário cobrado (preço na data da OS)"}),

"fornecedor": ("""CREATE TABLE fornecedor (
    cod_fornecedor  INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome            VARCHAR(120) NOT NULL,
    cnpj            VARCHAR(18)  NOT NULL UNIQUE,
    telefone        VARCHAR(20),
    email           VARCHAR(120),
    cidade          VARCHAR(80),
    uf              CHAR(2)
);""", "Fornecedores de peças", {
    "cod_fornecedor": "Código identificador do fornecedor", "nome": "Nome do fornecedor",
    "cnpj": "CNPJ do fornecedor, com máscara", "telefone": "Telefone de contato", "email": "E-mail de contato",
    "cidade": "Cidade", "uf": "Sigla da UF"}),

"peca": ("""CREATE TABLE peca (
    cod_peca        INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    cod_fornecedor  INT NOT NULL REFERENCES fornecedor (cod_fornecedor),
    nome            VARCHAR(100) NOT NULL,
    descricao       TEXT,
    preco_custo     NUMERIC(10,2) NOT NULL CHECK (preco_custo >= 0),
    preco_venda     NUMERIC(10,2) NOT NULL CHECK (preco_venda >= 0),
    qtd_estoque     INT NOT NULL DEFAULT 0 CHECK (qtd_estoque >= 0),
    estoque_minimo  INT NOT NULL DEFAULT 0 CHECK (estoque_minimo >= 0)
);""", "Peças em estoque usadas nos reparos", {
    "cod_peca": "Código identificador da peça", "cod_fornecedor": "Fornecedor da peça", "nome": "Nome da peça",
    "descricao": "Descrição da peça", "preco_custo": "Preço de custo em reais", "preco_venda": "Preço de venda em reais",
    "qtd_estoque": "Quantidade atual em estoque", "estoque_minimo": "Quantidade mínima desejada em estoque"}),

"os_peca": ("""CREATE TABLE os_peca (
    cod_os          INT NOT NULL REFERENCES ordem_servico (cod_os) ON DELETE CASCADE,
    cod_peca        INT NOT NULL REFERENCES peca (cod_peca),
    quantidade      INT NOT NULL DEFAULT 1 CHECK (quantidade > 0),
    valor_unitario  NUMERIC(10,2) NOT NULL CHECK (valor_unitario >= 0),
    PRIMARY KEY (cod_os, cod_peca)
);""", "Peças utilizadas em cada OS (relação N x N)", {
    "cod_os": "Ordem de serviço", "cod_peca": "Peça utilizada", "quantidade": "Quantidade utilizada",
    "valor_unitario": "Valor unitário cobrado (preço na data da OS)"}),

"pagamento": ("""CREATE TABLE pagamento (
    cod_pagamento    INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    cod_os           INT NOT NULL REFERENCES ordem_servico (cod_os),
    forma_pagamento  VARCHAR(20) NOT NULL
                     CHECK (forma_pagamento IN ('dinheiro','pix','debito','credito','boleto')),
    valor            NUMERIC(10,2) NOT NULL CHECK (valor > 0),
    parcelas         INT NOT NULL DEFAULT 1 CHECK (parcelas > 0),
    data_pagamento   TIMESTAMP NOT NULL DEFAULT NOW()
);""", "Pagamentos recebidos por ordem de serviço", {
    "cod_pagamento": "Código identificador do pagamento", "cod_os": "Ordem de serviço paga",
    "forma_pagamento": "Forma de pagamento (dinheiro, pix, debito, credito, boleto)", "valor": "Valor pago em reais",
    "parcelas": "Número de parcelas", "data_pagamento": "Data e hora do pagamento"}),
}

INDICES = {  # índices nas FKs (o PostgreSQL não cria automaticamente)
    "idx_funcionario_cargo": "funcionario (cod_cargo)",
    "idx_equip_cliente": "equipamento (cod_cliente)",
    "idx_equip_tipo": "equipamento (cod_tipo)",
    "idx_equip_marca": "equipamento (cod_marca)",
    "idx_os_cliente": "ordem_servico (cod_cliente)",
    "idx_os_equipamento": "ordem_servico (cod_equipamento)",
    "idx_os_funcionario": "ordem_servico (cod_funcionario)",
    "idx_os_status": "ordem_servico (cod_status)",
    "idx_laudo_os": "laudo_tecnico (cod_os)",
    "idx_laudo_funcionario": "laudo_tecnico (cod_funcionario)",
    "idx_os_servico_servico": "os_servico (cod_servico)",
    "idx_peca_fornecedor": "peca (cod_fornecedor)",
    "idx_os_peca_peca": "os_peca (cod_peca)",
    "idx_pagamento_os": "pagamento (cod_os)",
}


def q(s):
    return "'" + s.replace("'", "''") + "'"


for nome, (ddl, desc, cols) in TABELAS.items():
    largura = max(len(c) for c in cols)
    comentarios = [f"COMMENT ON TABLE {nome} IS {q(desc)};"]
    comentarios += [f"COMMENT ON COLUMN {nome}.{c.ljust(largura)} IS {q(d)};" for c, d in cols.items()]
    titulo = f"/* Tabela: {nome}".ljust(63) + "*/"
    (TAB / f"{nome}.sql").write_text(
        f"/*{'=' * 62}*/\n{titulo}\n/*{'=' * 62}*/\n"
        f"DROP TABLE IF EXISTS {nome} CASCADE;\n\n{ddl}\n\n" + "\n".join(comentarios) + "\n",
        encoding="utf-8")

for nome, alvo in INDICES.items():
    (IDX / f"{nome}.sql").write_text(
        f"/* Índice de FK: {nome} (o PostgreSQL não cria índice em FK automaticamente) */\n"
        f"DROP INDEX IF EXISTS {nome};\nCREATE INDEX {nome} ON {alvo};\n", encoding="utf-8")

print(len(TABELAS), "tabelas,", len(INDICES), "índices")
