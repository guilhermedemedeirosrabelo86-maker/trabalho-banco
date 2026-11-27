/* Índice de FK: idx_funcionario_cargo (o PostgreSQL não cria índice em FK automaticamente) */
DROP INDEX IF EXISTS idx_funcionario_cargo;
CREATE INDEX idx_funcionario_cargo ON funcionario (cod_cargo);
