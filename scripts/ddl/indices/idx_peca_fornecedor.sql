/* Índice de FK: idx_peca_fornecedor (o PostgreSQL não cria índice em FK automaticamente) */
DROP INDEX IF EXISTS idx_peca_fornecedor;
CREATE INDEX idx_peca_fornecedor ON peca (cod_fornecedor);
