/*==============================================================*/
/* Tabela: status_os                                           */
/*==============================================================*/
DROP TABLE IF EXISTS status_os CASCADE;

CREATE TABLE status_os (
    cod_status  INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome        VARCHAR(40) NOT NULL UNIQUE
);

COMMENT ON TABLE status_os IS 'Situações possíveis de uma ordem de serviço';
COMMENT ON COLUMN status_os.cod_status IS 'Código identificador do status';
COMMENT ON COLUMN status_os.nome       IS 'Nome do status (Aberta, Concluída...)';
