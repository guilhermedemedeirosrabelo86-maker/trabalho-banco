-- Executar conectado ao banco "postgres" (uma única vez).
DROP DATABASE IF EXISTS manutencao_pc;
CREATE DATABASE manutencao_pc ENCODING 'UTF8' TEMPLATE template0;
ALTER DATABASE manutencao_pc SET timezone TO 'America/Sao_Paulo';
