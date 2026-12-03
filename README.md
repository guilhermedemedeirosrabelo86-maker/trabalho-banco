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

### 1. Normalização
O banco foi modelado respeitando as 3 Formas Normais (3FN), mas possui duas quebras intencionais por necessidade de regra de negócio, histórico e performance:

1. Coluna valor_unitario nas tabelas os_servico e os_peca
- Por que existe: Embora o preço atual já exista nas tabelas servico (valor_padrao) e peca (preco_venda), os preços sofrem reajustes ao longo do tempo. Armazenar o valor_unitario no momento em que o item é lançado na OS garante a integridade histórica e financeira, impedindo que um aumento futuro no catálogo altere o valor de ordens de serviço antigas já fechadas.

2. Coluna valor_total na tabela ordem_servico
- Por que existe: O valor total da OS é um dado derivado da soma de todos os serviços e peças vinculados a ela. Manter esse valor armazenado diretamente na ordem_servico evita que o banco precise recalcular joins e somatórios pesados em os_servico e os_peca toda vez que uma listagem, tela de consulta ou relatório financeiro for exibido.

### 2. Generalização x Especialização
- **`funcionario`:** Generaliza os papéis de `atendente` e `tecnico` em uma única tabela, diferenciados pela coluna `funcao` (com `CHECK` constraint), evitando duplicação de estrutura para atributos idênticos (`nome`, `cpf`, `data_admissao`, `ativo`). Na tabela `ordem_servico`, a distinção dos papéis aparece nas FKs `cod_atendente` e `cod_tecnico`.
- **`cliente`:** Generaliza Pessoa Física e Pessoa Jurídica na mesma tabela por meio da coluna `cpf_cnpj` (`varchar(14)`), evitando tabelas separadas para entidades que compartilham os mesmos atributos no sistema.

### 3. Tratamento para Relações Muitos para Muitos (N x N)
- **`ordem_servico` × `servico`:** Resolvida pela tabela associativa `os_servico` com chave primária composta `(cod_os, cod_servico)`, armazenando `quantidade` e `valor_unitario`.
- **`ordem_servico` × `peca`:** Resolvida pela tabela associativa `os_peca` com chave primária composta `(cod_os, cod_peca)`, armazenando `quantidade` e `valor_unitario`.

### 4. Otimização de Data Types (Tipos de Dados)
- **Inteiros dimensionados:** Uso de `tinyint` (`quantidade` em `os_servico`), `smallint` (chaves de tabelas de menor volume como `funcionario`, `tipo_equipamento`, `marca`, `servico`, `fornecedor`, além de `qtd_estoque` e `quantidade` em `os_peca`) e `int` (tabelas de maior volume como `cliente`, `equipamento`, `ordem_servico`, `historico_status_os`, `peca` e `pagamento`), evitando o uso indiscriminado de `int`/`bigint`.
- **Datas e horas:** Uso de `date` em `funcionario.data_admissao` (onde apenas a data é necessária) e `datetime2(0)` nas colunas transacionais com horário (`data_cadastro`, `data_abertura`, `data_fechamento`, `data_mudanca`, `data_pagamento`), sem armazenar frações de segundo desnecessárias.
- **Outros tipos exatos:** `bit` para flag booleana (`ativo`), `char(11)`/`char(14)` para códigos de tamanho fixo (`cpf`, `cnpj`), `varchar` dimensionado conforme o conteúdo e `decimal(8, 2)` / `decimal(10, 2)` para valores monetários sem erro de arredondamento.


## Perguntas de Negócio

### Pergunta 1 — Quanto dinheiro cada serviço do nosso catálogo (formatação, limpeza, reparo de placa, etc.) já gerou de receita nas ordens de serviço concluídas?
- **Objetivo:** Identificar quais serviços do catálogo são mais rentáveis e têm maior demanda nas ordens concluídas. Isso ajuda a gestão a direcionar estratégias comerciais, revisar a precificação do catálogo e priorizar recursos e treinamentos para os serviços que mais contribuem para o faturamento.

### Pergunta 2 — Qual é o ranking dos técnicos por quantidade de equipamentos consertados, e qual o tempo médio em dias que cada um leva para entregar o aparelho?
- **Objetivo:** Avaliar a produtividade e a agilidade da equipe técnica combinando o volume de entregas (ordens concluídas) com o tempo médio de conclusão. Isso permite à gestão balancear a distribuição de chamados, identificar gargalos no atendimento, reconhecer desempenhos de destaque e definir prazos mais realistas para os clientes.

### Pergunta 3 - Quais clientes que mais utilizam a assistência, quanto gastaram e qual a média por OS?
- **Objetivo:** Identificar os clientes que mais utilizam a assistência técnica, relacionando a quantidade de ordens de serviço com o valor total gasto e o gasto médio por OS. Isso ajuda a gestão a identificar clientes de maior recorrência e valor, criar estratégias de fidelização e entender melhor o perfil de consumo dos clientes.

### Pergunta 4 — Quais peças estão com estoque baixo e de qual fornecedor preciso comprar?
- **Objetivo:** Antecipar a reposição do estoque, listando as peças que estão abaixo de um limite mínimo junto com o fornecedor e o telefone para contato. Isso evita que ordens de serviço fiquem paradas esperando peça e ajuda a gestão a planejar as compras.

### Pergunta 5 — Qual forma de pagamento os clientes mais usam e quanto cada uma arrecadou?
- **Objetivo:** Entender como os clientes preferem pagar e quanto entra por cada forma de pagamento. Isso ajuda a gestão a negociar taxas de cartão e maquininha, avaliar descontos para pagamentos à vista (pix e dinheiro) e planejar o fluxo de caixa.

### Pergunta 6 — Quais e a quantas OS estão paradas (em análise ou aguardando peça) há mais de X dias?
- **Objetivo:** Identificar as ordens de serviço que estão paradas há mais tempo nos status de análise ou aguardando peça. Isso ajuda a gestão a localizar atrasos no atendimento, priorizar OS pendentes e evitar que equipamentos permaneçam parados por longos períodos, melhorando o prazo de entrega aos clientes.

## Aplicação CRUD
- Tabela gerenciada: cliente
- Tecnologias utilizadas: Python (Flask), HTML/CSS (Bootstrap) e driver `pyodbc` para conexão com o SQL Server.
- Funcionalidades: Cadastro (Create), Listagem (Read), Edição (Update) e Exclusão (Delete) de clientes diretamente no banco de dados.


## Documentação
- **Dicionário de dados:** [`dicionario_dados/dicionario_dados.xlsx`](dicionario_dados/dicionario_dados.xlsx) — uma aba por tabela no modelo do `template1.xlsx`, com tipo, valores mín./máx., nulidade, PK, FK, descrição e todos os índices (clustered, nonclustered, unique e filtrados).
- **Relatório final:** [`relatorio-final/relatorio_final.pdf`](relatorio-final/relatorio_final.pdf) (fonte em [`relatorio_final.docx`](relatorio-final/relatorio_final.docx)), preenchido conforme o `template1.docx`.
- **Apresentação:** [`apresentacao/apresentacao_final.pptx`](apresentacao/apresentacao_final.pptx).

---

## Como Rodar em Outro PC

### 1. Pré-requisitos
1. **Python 3.10+** instalado.
2. Instalar as dependências do CRUD:
   ```bash
   pip install flask pyodbc
   ```
3. Instalar o **Microsoft ODBC Driver 18 for SQL Server** (ou Driver 17, ajustando o nome do driver em `crud/app.py`).

---

### 2. Configurar o Banco de Dados

Independente de usar Docker ou SQL Server local, crie um banco de dados (ex.: `teste_trab_final`) e execute os scripts da pasta `scripts/` **nesta ordem**:
1. `scripts/ddl.sql` (criação das tabelas e chaves estrangeiras)
2. `scripts/programabilidade.sql` (function, trigger e stored procedure)
3. `scripts/dml.sql` (carga inicial de dados)

#### Opção A: Usando SQL Server no Docker
1. Suba um container do SQL Server expondo a porta `1433`:
   ```bash
   docker run -e "ACCEPT_EULA=Y" -e "MSSQL_SA_PASSWORD=SuaSenhaForte123!" -p 1433:1433 --name sqlserver-local -d mcr.microsoft.com/mssql/server:2022-latest
   ```
2. Crie o banco e execute os scripts via SSMS, Azure Data Studio ou `sqlcmd` dentro do container.
3. Em `crud/app.py` (ou via variáveis de ambiente), configure a conexão SQL:
   - `DB_SERVER`: `localhost,1433`
   - `DB_DATABASE`: nome do banco criado (padrão no código: `teste_trab_final`)
   - `DB_USER`: `sa`
   - `DB_PASSWORD`: a senha definida no container
   - A `CONN_STR` já está configurada com `TrustServerCertificate=yes;` (obrigatório no ODBC Driver 18 com Docker).

#### Opção B: Usando SQL Server instalado no Windows (SQL Server / Express + SSMS)
1. Instale o SQL Server (Developer ou Express) e abra o **SSMS**.
2. Crie o banco de dados e execute os 3 scripts da pasta `scripts/` na ordem acima.
3. Ajuste a conexão em `crud/app.py`:
   - **Se usar Autenticação SQL (usuário e senha)**: mantenha o formato atual de `CONN_STR` e defina `DB_SERVER` (`localhost` ou `localhost\SQLEXPRESS`), `DB_DATABASE`, `DB_USER` e `DB_PASSWORD`.
   - **Se usar Autenticação do Windows**: substitua `UID`/`PWD` por `Trusted_Connection=yes;` na `CONN_STR` e ajuste `SERVER`:
     ```python
     SERVER = r"localhost\SQLEXPRESS"  # ou "localhost" se for instância padrão
     DATABASE = "teste_trab_final"     # nome do banco criado no SSMS

     CONN_STR = (
         f"DRIVER={{ODBC Driver 18 for SQL Server}};"
         f"SERVER={SERVER};"
         f"DATABASE={DATABASE};"
         f"Trusted_Connection=yes;"
         f"TrustServerCertificate=yes;"
     )
     ```
   *(Caso tenha o Driver 17 instalado em vez do 18, troque `ODBC Driver 18 for SQL Server` para `ODBC Driver 17 for SQL Server`.)*

---

### 3. Executar o CRUD
Na raiz do projeto, execute:
```bash
python crud/app.py
```
*(No Windows, se houver mais de uma versão do Python instalada, utilize `py -3.13 crud/app.py` ou a versão onde instalou o `flask` e o `pyodbc`.)*

Depois acesse no navegador: `http://127.0.0.1:5000`

---

## Referências
- Microsoft Learn — Documentação do SQL Server: tipos de dados, índices, `CREATE FUNCTION`, `CREATE PROCEDURE`, `CREATE TRIGGER`: https://learn.microsoft.com/pt-br/sql/
- dbdiagram.io — modelagem do diagrama físico: https://dbdiagram.io
- Flask — documentação oficial: https://flask.palletsprojects.com
- pyodbc — documentação: https://github.com/mkleehammer/pyodbc/wiki
- Modelo de repositório do professor: https://github.com/jlsilva01/projeto-bd2-satc
