/*==============================================================*/
/* Gatilho: tr_os_peca_baixa_estoque                            */
/* Ao lançar peças numa OS, dá baixa em peca.qtd_estoque. Se    */
/* alguma peça ficar com saldo negativo, cancela a operação.    */
/* Por que trigger: é uma regra de integridade que precisa      */
/* valer para qualquer programa que grave em os_peca, não só    */
/* para o CRUD.                                                 */
/* Nível de comando (FOR EACH STATEMENT) com tabela de          */
/* transição: trata inserts de várias linhas de uma vez.        */
/*==============================================================*/
DROP TRIGGER IF EXISTS tr_os_peca_baixa_estoque ON os_peca;
DROP FUNCTION IF EXISTS fn_tr_os_peca_baixa_estoque();

CREATE FUNCTION fn_tr_os_peca_baixa_estoque()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
   v_nome varchar(100);
BEGIN
   -- verifica o saldo antes de alterar
   SELECT p.nome INTO v_nome
     FROM (SELECT cod_peca, SUM(quantidade) AS qtd_total FROM inserted GROUP BY cod_peca) i
     JOIN peca p ON p.cod_peca = i.cod_peca
    WHERE p.qtd_estoque < i.qtd_total
    LIMIT 1;

   IF v_nome IS NOT NULL THEN
      RAISE EXCEPTION 'Estoque insuficiente para a peça "%"', v_nome
         USING ERRCODE = 'P5001';
   END IF;

   UPDATE peca p
      SET qtd_estoque = p.qtd_estoque - i.qtd_total
     FROM (SELECT cod_peca, SUM(quantidade) AS qtd_total FROM inserted GROUP BY cod_peca) i
    WHERE p.cod_peca = i.cod_peca;

   RETURN NULL;
END;
$$;

CREATE TRIGGER tr_os_peca_baixa_estoque
AFTER INSERT ON os_peca
REFERENCING NEW TABLE AS inserted
FOR EACH STATEMENT
EXECUTE FUNCTION fn_tr_os_peca_baixa_estoque();
