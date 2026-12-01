# Sistema de Assistência Técnica de Informática

## Sobre o Projeto
Sistema de banco de dados relacional desenvolvido em SQL Server para gerenciar o fluxo de uma assistência técnica de informática. O projeto controla o cadastro de clientes, funcionários, fornecedores, equipamentos, estoque de peças, catálogo de serviços, abertura e encerramento de Ordens de Serviço (OS), histórico de alterações de status e pagamentos.

## Integrantes
- Hueslei Soratto Marcon
- Alexandre Silveira
- Ramon
- Guilherme

## Tabelas do Banco (13 Tabelas)
1. cliente
2. funcionario
3. tipo_equipamento
4. marca
5. equipamento
6. ordem_servico
7. historico_status_os
8. servico
9. os_servico
10. fornecedor
11. peca
12. os_peca
13. pagamento

## Normalização
O banco foi modelado respeitando as 3 Formas Normais (3FN), mas possui duas quebras intencionais por necessidade de regra de negócio, histórico e performance:

1. Coluna valor_unitario nas tabelas os_servico e os_peca
- Por que existe: Embora o preço atual já exista nas tabelas servico (valor_padrao) e peca (preco_venda), os preços sofrem reajustes ao longo do tempo. Armazenar o valor_unitario no momento em que o item é lançado na OS garante a integridade histórica e financeira, impedindo que um aumento futuro no catálogo altere o valor de ordens de serviço antigas já fechadas.

2. Coluna valor_total na tabela ordem_servico
- Por que existe: O valor total da OS é um dado derivado da soma de todos os serviços e peças vinculados a ela. Manter esse valor armazenado diretamente na ordem_servico evita que o banco precise recalcular joins e somatórios pesados em os_servico e os_peca toda vez que uma listagem, tela de consulta ou relatório financeiro for exibido.
