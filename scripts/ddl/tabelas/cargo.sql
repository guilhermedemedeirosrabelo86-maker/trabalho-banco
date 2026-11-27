/*==============================================================*/
/* Tabela: cargo                                               */
/*==============================================================*/
DROP TABLE IF EXISTS cargo CASCADE;

CREATE TABLE cargo (
    cod_cargo      INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome           VARCHAR(60) NOT NULL UNIQUE,
    salario_base   NUMERIC(10,2) NOT NULL DEFAULT 0 CHECK (salario_base >= 0)
);

COMMENT ON TABLE cargo IS 'Cargos dos funcionários';
COMMENT ON COLUMN cargo.cod_cargo    IS 'Código identificador do cargo';
COMMENT ON COLUMN cargo.nome         IS 'Nome do cargo';
COMMENT ON COLUMN cargo.salario_base IS 'Salário base do cargo em reais';
