# Sistema de Assistência Técnica de Informática

Banco de dados em **SQL Server** para uma assistência técnica de computadores: clientes, equipamentos, ordens de serviço (OS), serviços, peças, fornecedores e pagamentos.

Trabalho final de Banco de Dados II — UNISATC, Engenharia de Software — Prof. Jorge Luiz da Silva.

## Integrantes
| Nome | GitHub |
|---|---|
| Hueslei Soratto Marcon | [@huesleii](https://github.com/huesleii) |
| Alexandre Silveira | [@alexandresilveira-hub](https://github.com/alexandresilveira-hub) |
| Ramon | [@Ranvernon](https://github.com/Ranvernon) |
| Guilherme de Medeiros Rabelo | [@guilhermedemedeirosrabelo86-maker](https://github.com/guilhermedemedeirosrabelo86-maker) |

## Estrutura do repositório
| Pasta | Conteúdo |
|---|---|
| `modelo_fisico/` | Diagrama do modelo físico (dbdiagram.io) |
| `dicionario_dados/` | Dicionário de dados (Excel, uma aba por tabela) |
| `scripts/` | `ddl.sql` (tabelas, constraints e índices), `dml.sql` (dados) e `perguntas/` (6 perguntas de negócio) |
| `crud/` | CRUD da tabela `cliente` em Python + Flask |
| `relatorio-final/` | Relatório final (DOCX e PDF) |
| `apresentacao/` | Slides da apresentação |

## Modelo
13 tabelas: `cliente`, `funcionario`, `tipo_equipamento`, `marca`, `equipamento`, `ordem_servico`, `historico_status_os`, `servico`, `os_servico`, `fornecedor`, `peca`, `os_peca`, `pagamento`.

- **Normalização:** segue a 3FN, com duas quebras de propósito:
  - `valor_unitario` em `os_servico` e `os_peca` guarda o preço do dia do lançamento, para reajustes futuros não mudarem OS antigas.
  - `valor_total` em `ordem_servico` evita recalcular a soma de serviços e peças em toda consulta.
- **Generalização:** `funcionario` reúne atendentes e técnicos (coluna `funcao`); `cliente` reúne pessoa física e jurídica (`cpf_cnpj`).
- **N × N:** `os_servico` e `os_peca` ligam as OS aos serviços e às peças.
- **Tipos de dados:** `tinyint`/`smallint`/`int` conforme o volume, `date` ou `datetime2(0)` conforme a necessidade de hora, `decimal` para valores em dinheiro.
- **Constraints:** PRIMARY KEY, FOREIGN KEY, CHECK e DEFAULT.

## Perguntas de negócio
| # | Pergunta | Recursos |
|---|---|---|
| 1 | Quanto cada serviço do catálogo já gerou de receita nas OS concluídas? | JOIN, GROUP BY |
| 2 | Qual o ranking dos técnicos por equipamentos consertados e o tempo médio de entrega? | CTE, DENSE_RANK |
| 3 | Quais clientes mais usam a assistência, quanto gastaram e qual a média por OS? | Função, RANK |
| 4 | Quais peças estão com estoque baixo e de qual fornecedor comprar? | Stored procedure |
| 5 | Qual forma de pagamento é mais usada e quanto cada uma arrecadou? | CTE |
| 6 | Quais OS estão paradas (em análise ou aguardando peça) há mais de X dias? | Stored procedure, OUTER APPLY |

Todas as consultas têm índices próprios, criados no final do `scripts/ddl.sql`.

## Como rodar
1. Crie um banco no SQL Server (local ou Docker) e execute, nesta ordem, `scripts/ddl.sql` e `scripts/dml.sql`.
2. Instale as dependências do CRUD: `pip install flask pyodbc` (e o *ODBC Driver 18 for SQL Server*).
3. Ajuste a conexão em `crud/app.py` (variáveis `DB_SERVER`, `DB_DATABASE`, `DB_USER`, `DB_PASSWORD`).
4. Rode `python crud/app.py` e acesse `http://127.0.0.1:5000`.

## Referências
- Documentação do SQL Server (Microsoft Learn): https://learn.microsoft.com/pt-br/sql/
- dbdiagram.io: https://dbdiagram.io
- Flask: https://flask.palletsprojects.com
- pyodbc: https://github.com/mkleehammer/pyodbc/wiki
- Modelo do professor: https://github.com/jlsilva01/projeto-bd2-satc
