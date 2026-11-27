/* Índice de FK: idx_laudo_funcionario (o PostgreSQL não cria índice em FK automaticamente) */
DROP INDEX IF EXISTS idx_laudo_funcionario;
CREATE INDEX idx_laudo_funcionario ON laudo_tecnico (cod_funcionario);
