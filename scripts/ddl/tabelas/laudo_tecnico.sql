/*==============================================================*/
/* Tabela: laudo_tecnico                                       */
/*==============================================================*/
DROP TABLE IF EXISTS laudo_tecnico CASCADE;

CREATE TABLE laudo_tecnico (
    cod_laudo        INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    cod_os           INT NOT NULL REFERENCES ordem_servico (cod_os) ON DELETE CASCADE,
    cod_funcionario  INT NOT NULL REFERENCES funcionario (cod_funcionario), -- técnico
    diagnostico      TEXT NOT NULL,
    solucao          TEXT,
    data_laudo       TIMESTAMP NOT NULL DEFAULT NOW()
);

COMMENT ON TABLE laudo_tecnico IS 'Laudos técnicos (diagnóstico e solução) de cada OS';
COMMENT ON COLUMN laudo_tecnico.cod_laudo       IS 'Código identificador do laudo';
COMMENT ON COLUMN laudo_tecnico.cod_os          IS 'Ordem de serviço do laudo';
COMMENT ON COLUMN laudo_tecnico.cod_funcionario IS 'Técnico responsável pelo laudo';
COMMENT ON COLUMN laudo_tecnico.diagnostico     IS 'Diagnóstico do técnico';
COMMENT ON COLUMN laudo_tecnico.solucao         IS 'Solução aplicada';
COMMENT ON COLUMN laudo_tecnico.data_laudo      IS 'Data e hora do laudo';
