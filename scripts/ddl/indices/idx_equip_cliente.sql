/* Índice de FK: idx_equip_cliente (o PostgreSQL não cria índice em FK automaticamente) */
DROP INDEX IF EXISTS idx_equip_cliente;
CREATE INDEX idx_equip_cliente ON equipamento (cod_cliente);
