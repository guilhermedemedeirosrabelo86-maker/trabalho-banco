# Modelo Físico — Sistema de Manutenção de Computadores

SGBD: **PostgreSQL** · **15 tabelas** · **16 chaves estrangeiras** · **2 tabelas associativas (N × N)**

![Modelo físico](modelo_fisico.png)

## Arquivos

| Arquivo | O que é |
|---|---|
| `modelo_fisico.png` | Diagrama do modelo físico exportado do [dbdiagram.io](https://dbdiagram.io) (imagem principal) |
| `modelo_fisico.pdf` | O mesmo diagrama em PDF |
| `modelo.dbml` | Código-fonte do diagrama — colar no dbdiagram.io para abrir/editar |
| `modelo_fisico_detalhado.png` / `.svg` | Versão detalhada que mostra as constraints **CHECK**, **DEFAULT** e **UNIQUE** de cada coluna (o dbdiagram não as desenha). Gerada por `python ferramentas/gerar_diagrama.py` a partir dos scripts DDL |

## Tabelas

| Área | Tabelas |
|---|---|
| Clientes | `cliente`, `equipamento` |
| Cadastros | `tipo_equipamento`, `marca`, `status_os`, `cargo` |
| Pessoas | `funcionario` |
| Atendimento | `ordem_servico`, `laudo_tecnico` |
| Itens da OS (N × N) | `os_servico` (OS ↔ serviço), `os_peca` (OS ↔ peça) |
| Catálogo | `servico` |
| Financeiro | `pagamento` |
| Estoque | `peca`, `fornecedor` |

## Constraints utilizadas

- **PRIMARY KEY** — todas as tabelas; chave composta em `os_servico` e `os_peca`.
- **FOREIGN KEY** — 16 relacionamentos (ver `Ref:` em `modelo.dbml`).
- **CHECK** — valores não negativos (preços, estoque, salário), `quantidade > 0`, `parcelas > 0`, forma de pagamento em lista fixa, `data_fechamento >= data_abertura`.
- **DEFAULT** — datas de cadastro (`CURRENT_DATE`), datas/horas de registro (`NOW()`), `ativo = TRUE`, quantidades e parcelas = 1, valores = 0.

## Normalização

O modelo está na 3ª forma normal. Pontos que parecem redundância e a justificativa de cada um:

- `ordem_servico.valor_total` — é derivável de `os_servico` + `os_peca`, mas é gravado ao finalizar a OS para **congelar o valor cobrado** e acelerar relatórios de faturamento.
- `ordem_servico.cod_cliente` — também obtido via `equipamento`; mantido para registrar **quem trouxe o equipamento naquela OS** e indexar consultas por cliente sem junção extra.
- `os_servico.valor_unitario` / `os_peca.valor_unitario` — guardam o preço **na data da OS**, para que reajustes no catálogo não alterem OS antigas (dado histórico, não redundância).
