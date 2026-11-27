/* Índice de FK: idx_laudo_os (o PostgreSQL não cria índice em FK automaticamente) */
DROP INDEX IF EXISTS idx_laudo_os;
CREATE INDEX idx_laudo_os ON laudo_tecnico (cod_os);
