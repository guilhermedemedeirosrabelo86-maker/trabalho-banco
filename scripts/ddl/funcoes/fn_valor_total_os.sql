/*==============================================================*/
/* Função: fn_valor_total_os                                    */
/* Retorna o valor total de uma OS = serviços + peças           */
/* (quantidade x valor unitário de cada item).                  */
/* Por que função: o cálculo é reaproveitado nas consultas, na  */
/* procedure pr_finalizar_os (que grava ordem_servico.          */
/* valor_total) e no CRUD.                                      */
/*==============================================================*/
DROP FUNCTION IF EXISTS fn_valor_total_os(int);

CREATE FUNCTION fn_valor_total_os(p_cod_os int)
RETURNS numeric(10,2)
LANGUAGE sql
STABLE
AS $$
   SELECT (COALESCE((SELECT SUM(s.quantidade * s.valor_unitario)
                       FROM os_servico s
                      WHERE s.cod_os = p_cod_os), 0)
         + COALESCE((SELECT SUM(p.quantidade * p.valor_unitario)
                       FROM os_peca p
                      WHERE p.cod_os = p_cod_os), 0))::numeric(10,2);
$$;
