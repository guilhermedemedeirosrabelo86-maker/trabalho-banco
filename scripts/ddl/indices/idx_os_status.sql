/* Índice de FK: idx_os_status (o PostgreSQL não cria índice em FK automaticamente) */
DROP INDEX IF EXISTS idx_os_status;
CREATE INDEX idx_os_status ON ordem_servico (cod_status);
