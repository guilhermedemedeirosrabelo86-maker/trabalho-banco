/* Índice de FK: idx_os_equipamento (o PostgreSQL não cria índice em FK automaticamente) */
DROP INDEX IF EXISTS idx_os_equipamento;
CREATE INDEX idx_os_equipamento ON ordem_servico (cod_equipamento);
