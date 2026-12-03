-- TRIGGER: Grava no historico sempre que uma OS muda de status

CREATE OR ALTER TRIGGER [dbo].[trg_historico_status_os]
ON [ordem_servico]
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO [historico_status_os] ([cod_os], [cod_funcionario], [status_anterior], [status_novo])
    SELECT
        i.[cod_os],
        COALESCE(i.[cod_tecnico], i.[cod_atendente]),
        d.[status],
        i.[status]
    FROM inserted i
    INNER JOIN deleted d ON i.[cod_os] = d.[cod_os]
    WHERE i.[status] <> d.[status];
END;
GO

-- 1 UPDATE: atualiza a os apenas para validar a trigger
UPDATE [ordem_servico] 
SET [status] = 'concluida' 
WHERE [cod_os] = 13;

-- 2 Confere se a Trigger gravou a mudança de status da OS 13 no histórico
SELECT * FROM [historico_status_os] WHERE [cod_os] = 13;
