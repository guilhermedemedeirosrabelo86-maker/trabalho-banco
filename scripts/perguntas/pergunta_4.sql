-- PERGUNTA 4
-- Quais peças estão com estoque baixo e de qual fornecedor preciso comprar?

CREATE OR ALTER PROCEDURE [dbo].[sp_pecas_estoque_baixo]
    @limite SMALLINT = 10
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        p.nome AS peca,
        p.qtd_estoque,
        f.nome AS fornecedor,
        f.telefone
    FROM dbo.peca p
    INNER JOIN dbo.fornecedor f ON f.cod_fornecedor = p.cod_fornecedor
    WHERE p.qtd_estoque <= @limite
    ORDER BY p.qtd_estoque;
END;
GO

EXEC [dbo].[sp_pecas_estoque_baixo] @limite = 10;
GO