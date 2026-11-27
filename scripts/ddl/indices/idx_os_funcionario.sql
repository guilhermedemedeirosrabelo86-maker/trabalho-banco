/* Índice de FK: idx_os_funcionario (o PostgreSQL não cria índice em FK automaticamente) */
DROP INDEX IF EXISTS idx_os_funcionario;
CREATE INDEX idx_os_funcionario ON ordem_servico (cod_funcionario);
