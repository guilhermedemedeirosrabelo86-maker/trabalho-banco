/*==============================================================*/
/* Remove todos os objetos do sistema (ordem reversa de FK)     */
/* para permitir recriar o banco do zero.                       */
/*==============================================================*/
DROP PROCEDURE IF EXISTS pr_finalizar_os(int);
DROP PROCEDURE IF EXISTS pr_faturamento_periodo(date, date, refcursor);
DROP FUNCTION  IF EXISTS fn_valor_total_os(int);

DROP TABLE IF EXISTS pagamento        CASCADE;
DROP TABLE IF EXISTS os_peca          CASCADE;
DROP TABLE IF EXISTS peca             CASCADE;
DROP TABLE IF EXISTS fornecedor       CASCADE;
DROP TABLE IF EXISTS os_servico       CASCADE;
DROP TABLE IF EXISTS servico          CASCADE;
DROP TABLE IF EXISTS laudo_tecnico    CASCADE;
DROP TABLE IF EXISTS ordem_servico    CASCADE;
DROP TABLE IF EXISTS status_os        CASCADE;
DROP TABLE IF EXISTS equipamento      CASCADE;
DROP TABLE IF EXISTS marca            CASCADE;
DROP TABLE IF EXISTS tipo_equipamento CASCADE;
DROP TABLE IF EXISTS funcionario      CASCADE;
DROP TABLE IF EXISTS cargo            CASCADE;
DROP TABLE IF EXISTS cliente          CASCADE;

-- a função do trigger é removida depois das tabelas (o trigger cai junto com os_peca)
DROP FUNCTION IF EXISTS fn_tr_os_peca_baixa_estoque();
