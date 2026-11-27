/*==============================================================*/
/* Procedimento: pr_faturamento_periodo                         */
/* Faturamento (pagamentos recebidos) de um período, agrupado   */
/* por forma de pagamento. Responde à pergunta de negócio 6.    */
/* Por que procedure: relatório parametrizado (data inicial e   */
/* final) com validação dos parâmetros, reutilizável pelo       */
/* sistema. No PostgreSQL o resultado volta por um cursor:      */
/*                                                              */
/*   BEGIN;                                                     */
/*   CALL pr_faturamento_periodo('2026-01-01','2026-06-30','c');*/
/*   FETCH ALL FROM c;                                          */
/*   COMMIT;                                                    */
/*==============================================================*/
DROP PROCEDURE IF EXISTS pr_faturamento_periodo(date, date, refcursor);

CREATE PROCEDURE pr_faturamento_periodo(p_dt_inicio date, p_dt_fim date, INOUT p_resultado refcursor)
LANGUAGE plpgsql
AS $$
BEGIN
   IF p_dt_inicio IS NULL OR p_dt_fim IS NULL OR p_dt_fim < p_dt_inicio THEN
      RAISE EXCEPTION 'Período inválido: % a %', p_dt_inicio, p_dt_fim USING ERRCODE = 'P5002';
   END IF;

   OPEN p_resultado FOR
      SELECT p.forma_pagamento,
             COUNT(*)::int                AS qt_pagamentos,
             SUM(p.valor)::numeric(12,2)  AS vl_total
        FROM pagamento p
       WHERE p.data_pagamento >= p_dt_inicio
         AND p.data_pagamento <  p_dt_fim + 1
       GROUP BY p.forma_pagamento
       ORDER BY vl_total DESC;
END;
$$;
