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
