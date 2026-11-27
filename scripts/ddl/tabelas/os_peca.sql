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
