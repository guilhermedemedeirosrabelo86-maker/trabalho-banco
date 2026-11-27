/*==============================================================*/
/* Procedimento: pr_finalizar_os                                */
/* Entrega uma OS ao cliente: confere se existe, se ainda não   */
/* foi entregue/cancelada e se os pagamentos cobrem o total;    */
/* então grava valor_total, data_fechamento e status Entregue.  */
/* Por que procedure: é uma operação de negócio com várias      */
/* validações e alterações, executada de forma atômica.         */
/*==============================================================*/
DROP PROCEDURE IF EXISTS pr_finalizar_os(int);

CREATE PROCEDURE pr_finalizar_os(p_cod_os int)
LANGUAGE plpgsql
AS $$
DECLARE
   v_status    varchar(40);
   v_entregue  int;
   v_total     numeric(10,2);
   v_pago      numeric(12,2);
BEGIN
   SELECT s.nome INTO v_status
     FROM ordem_servico o
     JOIN status_os s ON s.cod_status = o.cod_status
    WHERE o.cod_os = p_cod_os
      FOR UPDATE OF o;

   IF NOT FOUND THEN
      RAISE EXCEPTION 'Ordem de serviço % não existe', p_cod_os USING ERRCODE = 'P5003';
   END IF;

   IF v_status IN ('Entregue', 'Cancelada') THEN
      RAISE EXCEPTION 'Ordem de serviço % já está %', p_cod_os, lower(v_status) USING ERRCODE = 'P5004';
   END IF;

   v_total := fn_valor_total_os(p_cod_os);
   SELECT COALESCE(SUM(valor), 0) INTO v_pago FROM pagamento WHERE cod_os = p_cod_os;

   IF v_pago < v_total THEN
      RAISE EXCEPTION 'Pagamento insuficiente na OS %: total R$ %, pago R$ %', p_cod_os, v_total, v_pago
         USING ERRCODE = 'P5005';
   END IF;

   SELECT cod_status INTO v_entregue FROM status_os WHERE nome = 'Entregue';

   UPDATE ordem_servico
      SET valor_total     = v_total,
          data_fechamento = LOCALTIMESTAMP(0),
          cod_status      = v_entregue
    WHERE cod_os = p_cod_os;
END;
$$;
