/*==============================================================*/
/* Tabela: marca                                               */
/*==============================================================*/
DROP TABLE IF EXISTS marca CASCADE;

CREATE TABLE marca (
    cod_marca  INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome       VARCHAR(60) NOT NULL UNIQUE
);

COMMENT ON TABLE marca IS 'Marcas/fabricantes de equipamentos';
COMMENT ON COLUMN marca.cod_marca IS 'Código identificador da marca';
COMMENT ON COLUMN marca.nome      IS 'Nome da marca';
