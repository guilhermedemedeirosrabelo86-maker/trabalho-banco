-- PERGUNTA 3
-- Quais clientes que mais utilizam a assistência, quanto gastaram e qual a média por OS?

CREATE OR ALTER FUNCTION dbo.fn_clientes_uso_assistencia (@cidade VARCHAR(60)) 
RETURNS TABLE                                                                   
AS
RETURN
(
    SELECT
        c.cod_cliente,
        c.nome,
        c.cidade,
        COUNT(os.cod_os)                          AS quantidade_os,       
        SUM(os.valor_total)                       AS total_gasto,         
        CAST(AVG(os.valor_total) AS DECIMAL(10,2)) AS gasto_medio_por_os,
        RANK() OVER (ORDER BY COUNT(os.cod_os) DESC, SUM(os.valor_total) DESC) AS posicao      
    FROM cliente c
    INNER JOIN equipamento e     ON e.cod_cliente = c.cod_cliente         
    INNER JOIN ordem_servico os  ON os.cod_equipamento = e.cod_equipamento
                                AND os.status = 'concluida'               
    WHERE @cidade IS NULL OR c.cidade = @cidade                           
    GROUP BY c.cod_cliente, c.nome, c.cidade
);
GO

SELECT * FROM dbo.fn_clientes_uso_assistencia(NULL)        ORDER BY posicao, nome;  -- todos
SELECT * FROM dbo.fn_clientes_uso_assistencia('Criciúma')  ORDER BY posicao, nome;  -- só uma cidade