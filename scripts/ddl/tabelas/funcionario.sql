/*==============================================================*/
/* Tabela: funcionario                                         */
/*==============================================================*/
DROP TABLE IF EXISTS funcionario CASCADE;

CREATE TABLE funcionario (
    cod_funcionario INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    cod_cargo       INT NOT NULL REFERENCES cargo (cod_cargo),
    nome            VARCHAR(120) NOT NULL,
    cpf             VARCHAR(14)  NOT NULL UNIQUE,
    telefone        VARCHAR(20),
    email           VARCHAR(120),
    data_admissao   DATE NOT NULL DEFAULT CURRENT_DATE,
    ativo           BOOLEAN NOT NULL DEFAULT TRUE
);

COMMENT ON TABLE funcionario IS 'Funcionários (atendentes, técnicos, gerentes...)';
COMMENT ON COLUMN funcionario.cod_funcionario IS 'Código identificador do funcionário';
COMMENT ON COLUMN funcionario.cod_cargo       IS 'Cargo do funcionário';
COMMENT ON COLUMN funcionario.nome            IS 'Nome do funcionário';
COMMENT ON COLUMN funcionario.cpf             IS 'CPF do funcionário, com máscara';
COMMENT ON COLUMN funcionario.telefone        IS 'Telefone de contato';
COMMENT ON COLUMN funcionario.email           IS 'E-mail do funcionário';
COMMENT ON COLUMN funcionario.data_admissao   IS 'Data de admissão';
COMMENT ON COLUMN funcionario.ativo           IS 'Indica se o funcionário está ativo';
