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
