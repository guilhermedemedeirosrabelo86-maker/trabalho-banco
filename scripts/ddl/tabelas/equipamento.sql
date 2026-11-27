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
