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
