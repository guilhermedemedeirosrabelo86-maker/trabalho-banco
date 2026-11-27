/* Índice de FK: idx_equip_tipo (o PostgreSQL não cria índice em FK automaticamente) */
DROP INDEX IF EXISTS idx_equip_tipo;
CREATE INDEX idx_equip_tipo ON equipamento (cod_tipo);
