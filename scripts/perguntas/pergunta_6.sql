-- PERGUNTA 6: 
-- Quais e a quantas OS estão paradas (em análise ou aguardando peça) há mais de X dias?

CREATE OR ALTER PROCEDURE dbo.sp_os_paradas
    @dias   INT,                      
    @status VARCHAR(20) = NULL        
AS
BEGIN
    SET NOCOUNT ON;                   

    IF @dias < 0                      
        THROW 50001, 'O parametro @dias nao pode ser negativo.', 1;

    IF @status IS NOT NULL AND @status NOT IN ('em analise', 'aguardando peca')  
        THROW 50002, 'Status invalido. Use em analise ou aguardando peca.', 1;

    SELECT
        COUNT(*) OVER()                                 AS total_os_paradas,
        os.cod_os,
        c.nome                                          AS cliente,
        c.telefone,
        e.modelo                                        AS equipamento,
        os.status,
        f.nome                                          AS tecnico,     
        p.data_referencia                               AS parada_desde,
        DATEDIFF(DAY, p.data_referencia, GETDATE())     AS dias_parada,
        os.diagnostico
    FROM ordem_servico os
    INNER JOIN equipamento e ON e.cod_equipamento = os.cod_equipamento
    INNER JOIN cliente c     ON c.cod_cliente     = e.cod_cliente
    LEFT JOIN  funcionario f ON f.cod_funcionario = os.cod_tecnico        
    OUTER APPLY (                                                         
        SELECT COALESCE(MAX(h.data_mudanca), os.data_abertura) AS data_referencia  
        FROM historico_status_os h
        WHERE h.cod_os = os.cod_os
          AND h.status_novo = os.status
    ) p
    WHERE os.status IN ('em analise', 'aguardando peca')                 
      AND (@status IS NULL OR os.status = @status)                        
      AND DATEDIFF(DAY, p.data_referencia, GETDATE()) > @dias             
    ORDER BY dias_parada DESC, os.cod_os;                                 
END;
GO

EXEC dbo.sp_os_paradas @dias = 30;                                  -- as duas situações
EXEC dbo.sp_os_paradas @dias = 30, @status = 'aguardando peca';    -- só aguardando peça
