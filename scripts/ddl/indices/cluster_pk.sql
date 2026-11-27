/* Índices clusterizados
   O PostgreSQL não mantém a tabela ordenada automaticamente como o SQL Server: os dados ficam num "heap".
   O comando CLUSTER reorganiza fisicamente a tabela na ordem do índice e marca esse índice como o
   clusterizado da tabela (pg_index.indisclustered). Usamos a PK de cada tabela (<tabela>_pkey), como no
   SQL Server. Depois de cargas grandes, "CLUSTER;" reordena todas as tabelas marcadas
   (feito no final de popula_volume.sql). */
CLUSTER cliente          USING cliente_pkey;
CLUSTER cargo            USING cargo_pkey;
CLUSTER funcionario      USING funcionario_pkey;
CLUSTER tipo_equipamento USING tipo_equipamento_pkey;
CLUSTER marca            USING marca_pkey;
CLUSTER equipamento      USING equipamento_pkey;
CLUSTER status_os        USING status_os_pkey;
CLUSTER ordem_servico    USING ordem_servico_pkey;
CLUSTER laudo_tecnico    USING laudo_tecnico_pkey;
CLUSTER servico          USING servico_pkey;
CLUSTER os_servico       USING os_servico_pkey;
CLUSTER fornecedor       USING fornecedor_pkey;
CLUSTER peca             USING peca_pkey;
CLUSTER os_peca          USING os_peca_pkey;
CLUSTER pagamento        USING pagamento_pkey;
