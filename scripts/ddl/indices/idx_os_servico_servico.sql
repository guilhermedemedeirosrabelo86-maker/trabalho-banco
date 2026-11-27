/* Índice de FK: idx_os_servico_servico (o PostgreSQL não cria índice em FK automaticamente) */
DROP INDEX IF EXISTS idx_os_servico_servico;
CREATE INDEX idx_os_servico_servico ON os_servico (cod_servico);
