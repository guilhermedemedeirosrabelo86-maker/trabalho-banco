-- PERGUNTA 2
-- Qual é o ranking dos técnicos por quantidade de equipamentos consertados, e qual
-- o tempo médio em dias que cada um leva para entregar o aparelho?

WITH resumo_tecnicos AS (
    SELECT
        f.cod_funcionario,
        f.nome AS tecnico,
        COUNT(os.cod_os) AS qtd_equipamentos_consertados,
        CAST(AVG(CAST(DATEDIFF(DAY, os.data_abertura, os.data_fechamento) AS decimal(10, 2))) AS decimal(10, 2)) AS tempo_medio_dias
    FROM dbo.funcionario f
    INNER JOIN dbo.ordem_servico os ON os.cod_tecnico = f.cod_funcionario
    WHERE f.funcao = 'tecnico'
      AND os.status = 'concluida'
      AND os.data_fechamento IS NOT NULL
    GROUP BY f.cod_funcionario, f.nome
)
SELECT
    DENSE_RANK() OVER (ORDER BY qtd_equipamentos_consertados DESC) AS ranking,
    cod_funcionario,
    tecnico,
    qtd_equipamentos_consertados,
    tempo_medio_dias
FROM resumo_tecnicos
ORDER BY qtd_equipamentos_consertados DESC, tempo_medio_dias ASC;
GO