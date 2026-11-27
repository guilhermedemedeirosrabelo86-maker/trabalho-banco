/* Índice: idx_pagamento_data
   Pergunta 6 (procedure pr_faturamento_periodo): pagamentos do período com forma e valor no INCLUDE (index only scan). */
DROP INDEX IF EXISTS idx_pagamento_data;
CREATE INDEX idx_pagamento_data ON pagamento (data_pagamento) INCLUDE (forma_pagamento, valor);
