/* Índice de FK: idx_os_peca_peca (o PostgreSQL não cria índice em FK automaticamente) */
DROP INDEX IF EXISTS idx_os_peca_peca;
CREATE INDEX idx_os_peca_peca ON os_peca (cod_peca);
