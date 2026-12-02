-- PERGUNTA 5
-- Qual forma de pagamento os clientes mais usam e quanto cada uma arrecadou?

WITH total_por_forma AS (
    SELECT
        forma_pagamento,
        COUNT(*) AS qtd_pagamentos,
        SUM(valor) AS total_recebido
    FROM dbo.pagamento
    GROUP BY forma_pagamento
)
SELECT
    forma_pagamento,
    qtd_pagamentos,
    total_recebido
FROM total_por_forma
ORDER BY total_recebido DESC;
GO