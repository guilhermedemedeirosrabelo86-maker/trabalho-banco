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
