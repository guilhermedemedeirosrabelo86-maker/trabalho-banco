/* Índice de FK: idx_equip_marca (o PostgreSQL não cria índice em FK automaticamente) */
DROP INDEX IF EXISTS idx_equip_marca;
CREATE INDEX idx_equip_marca ON equipamento (cod_marca);
