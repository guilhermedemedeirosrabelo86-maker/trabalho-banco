/* Índice: idx_os_data_abertura
   Pergunta 4: OS abertas nos últimos 90 dias. */
DROP INDEX IF EXISTS idx_os_data_abertura;
CREATE INDEX idx_os_data_abertura ON ordem_servico (data_abertura);
