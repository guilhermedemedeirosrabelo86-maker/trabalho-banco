-- Executar conectado ao banco "postgres" (uma única vez).
DROP DATABASE IF EXISTS manutencao_pc;
CREATE DATABASE manutencao_pc ENCODING 'UTF8' TEMPLATE template0;
ALTER DATABASE manutencao_pc SET timezone TO 'America/Sao_Paulo';
-- Disco SSD: custo de leitura aleatória próximo ao sequencial (padrão 4 é para HD mecânico).
ALTER DATABASE manutencao_pc SET random_page_cost = 1.1;
