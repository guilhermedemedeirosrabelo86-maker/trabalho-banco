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
