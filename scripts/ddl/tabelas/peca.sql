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
