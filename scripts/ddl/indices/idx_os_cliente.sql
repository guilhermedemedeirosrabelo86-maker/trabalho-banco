/* Índice de FK: idx_os_cliente (o PostgreSQL não cria índice em FK automaticamente) */
DROP INDEX IF EXISTS idx_os_cliente;
CREATE INDEX idx_os_cliente ON ordem_servico (cod_cliente);
