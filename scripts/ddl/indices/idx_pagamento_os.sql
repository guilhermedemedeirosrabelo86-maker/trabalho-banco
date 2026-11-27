/* Índice de FK: idx_pagamento_os (o PostgreSQL não cria índice em FK automaticamente) */
DROP INDEX IF EXISTS idx_pagamento_os;
CREATE INDEX idx_pagamento_os ON pagamento (cod_os);
