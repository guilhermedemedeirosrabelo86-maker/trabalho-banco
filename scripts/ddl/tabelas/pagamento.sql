/*==============================================================*/
/* Tabela: pagamento                                           */
/*==============================================================*/
DROP TABLE IF EXISTS pagamento CASCADE;

CREATE TABLE pagamento (
    cod_pagamento    INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    cod_os           INT NOT NULL REFERENCES ordem_servico (cod_os),
    forma_pagamento  VARCHAR(20) NOT NULL
                     CHECK (forma_pagamento IN ('dinheiro','pix','debito','credito','boleto')),
    valor            NUMERIC(10,2) NOT NULL CHECK (valor > 0),
    parcelas         INT NOT NULL DEFAULT 1 CHECK (parcelas > 0),
    data_pagamento   TIMESTAMP NOT NULL DEFAULT NOW()
);

COMMENT ON TABLE pagamento IS 'Pagamentos recebidos por ordem de serviço';
COMMENT ON COLUMN pagamento.cod_pagamento   IS 'Código identificador do pagamento';
COMMENT ON COLUMN pagamento.cod_os          IS 'Ordem de serviço paga';
COMMENT ON COLUMN pagamento.forma_pagamento IS 'Forma de pagamento (dinheiro, pix, debito, credito, boleto)';
COMMENT ON COLUMN pagamento.valor           IS 'Valor pago em reais';
COMMENT ON COLUMN pagamento.parcelas        IS 'Número de parcelas';
COMMENT ON COLUMN pagamento.data_pagamento  IS 'Data e hora do pagamento';
