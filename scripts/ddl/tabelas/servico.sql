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
