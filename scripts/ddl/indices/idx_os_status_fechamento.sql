/* Índice: idx_os_status_fechamento
   Perguntas 1, 2, 3 e 5: OS de um status (ex.: Entregue) fechadas num período. Chave composta
   (cod_status, data_fechamento) resolve as duas condições numa única busca; o INCLUDE traz cliente,
   equipamento e data de abertura sem voltar à tabela (index only scan). */
DROP INDEX IF EXISTS idx_os_status_fechamento;
CREATE INDEX idx_os_status_fechamento ON ordem_servico (cod_status, data_fechamento) INCLUDE (cod_cliente, cod_equipamento, data_abertura);
