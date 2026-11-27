"""Gera dicionario_dados/dicionario_dados.xlsx no layout do template1.xlsx do professor.

Uso:
  psql -At -h localhost -U postgres -d manutencao_pc -f ferramentas/metadados.sql > ferramentas/metadados.json
  python ferramentas/gerar_dicionario.py
"""
import json
import re
from pathlib import Path

from openpyxl import Workbook
from openpyxl.styles import Alignment, Border, Font, PatternFill, Side

RAIZ = Path(__file__).resolve().parent.parent
META = json.loads((RAIZ / "ferramentas" / "metadados.json").read_text(encoding="utf-8"))
SAIDA = RAIZ / "dicionario_dados" / "dicionario_dados.xlsx"

CINZA = PatternFill("solid", fgColor="FFBFBFBF")
FINA = Side(style="thin")
BORDA = Border(left=FINA, right=FINA, top=FINA, bottom=FINA)
NEGRITO = Font(bold=True)

INT_MAX = {"smallint": 32767, "int": 2147483647, "bigint": 9223372036854775807}
INT_MIN = {"smallint": -32768, "int": -2147483648, "bigint": -9223372036854775808}


def num_br(n):
    return f"{n:,}".replace(",", ".")


def dec_br(v, casas):
    s = f"{v:,.{casas}f}"
    return s.replace(",", "X").replace(".", ",").replace("X", ".")


def tipo_curto(t):
    t = t.replace("character varying", "varchar").replace("character", "char")
    t = t.replace(" without time zone", "").replace("integer", "int")
    return t


def valores_permitidos(checks):
    """Valores de um CHECK (col IN (...)), que o PostgreSQL guarda como = ANY (ARRAY[...])."""
    if checks and "ARRAY[" in checks:
        return re.findall(r"'([^']*)'", checks)
    return None


def limite_inferior_check(checks):
    """Lê o limite inferior dos CHECKs simples da coluna: '>= 0', '> 0', 'BETWEEN 1 AND 12'."""
    if not checks:
        return None, None
    m = re.search(r">= (\d+(?:\.\d+)?)\)? AND .*<= (\d+)", checks)
    if m:
        return float(m.group(1)), int(m.group(2))
    m = re.search(r">= \(?(\d+(?:\.\d+)?)", checks)
    if m:
        return float(m.group(1)), None
    m = re.search(r"> \(?(\d+(?:\.\d+)?)", checks)
    if m:
        return float(m.group(1)) + 1e-9, None  # estritamente maior
    return None, None


def min_max(c):
    t = tipo_curto(c["tipo"])
    lo, hi = limite_inferior_check(c["checks"])
    if t in INT_MAX:
        mx = hi if hi is not None else INT_MAX[t]
        if c["identidade"] or c["fk"]:
            mn = 1
        elif lo is not None:
            mn = int(lo) + (1 if lo % 1 else 0)
        else:
            mn = INT_MIN[t]
        return f"{num_br(mn)} – {num_br(mx)}"
    m = re.match(r"numeric\((\d+),(\d+)\)", t)
    if m:
        p, s = int(m.group(1)), int(m.group(2))
        mx = 10 ** (p - s) - 10 ** -s
        if lo is None:
            mn = -mx
        else:
            mn = lo if lo % 1 == 0 else 10 ** -s
            if lo > 0 and lo < 1:  # "> 0"
                mn = 10 ** -s
        return f"{dec_br(mn, s)} – {dec_br(mx, s)}"
    vals = valores_permitidos(c["checks"])
    if vals:
        return "Valores: " + ", ".join(vals)
    m = re.match(r"(var)?char\((\d+)\)", t)
    if m:
        n = int(m.group(2))
        if not m.group(1):
            return f"{n} – {n}"
        mn = c["min_len"] or "0"
        return f"{mn} – {n}"
    if t == "date":
        return "01/01/4713 a.C. – 31/12/5874897"
    if t.startswith("timestamp"):
        return "01/01/4713 a.C. 00:00:00 – 31/12/294276 23:59:59"
    if t == "text":
        mn = c["min_len"] or "0"
        return f"{mn} – 1 GB (sem limite fixo)"
    if t == "boolean":
        return "false – true"
    return ""


def celula(ws, ref, valor=None, cab=False, centro=False):
    c = ws[ref]
    c.value = valor
    c.border = BORDA
    if cab:
        c.fill = CINZA
        c.font = NEGRITO
    if centro:
        c.alignment = Alignment(horizontal="center", vertical="center")
    else:
        c.alignment = Alignment(vertical="center", wrap_text=True)
    return c


def mesclar(ws, ini, fim, linha):
    ws.merge_cells(f"{ini}{linha}:{fim}{linha}")
    for col in "ABCDEFGH"[ "ABCDEFGH".index(ini): "ABCDEFGH".index(fim) + 1]:
        ws[f"{col}{linha}"].border = BORDA


wb = Workbook()
ws = wb.active
ws.title = "Dicionário de Dados"
for col, larg in {"A": 18, "B": 16, "C": 16, "D": 30, "E": 11, "F": 5, "G": 30, "H": 48}.items():
    ws.column_dimensions[col].width = larg

r = 1
for tab in META["tabelas"]:
    celula(ws, f"A{r}", "Tabela", cab=True); mesclar(ws, "B", "H", r); celula(ws, f"B{r}", tab["nome"])
    r += 1
    celula(ws, f"A{r}", "Descrição", cab=True); mesclar(ws, "B", "H", r); celula(ws, f"B{r}", tab["descricao"])
    r += 1
    mesclar(ws, "A", "H", r); celula(ws, f"A{r}", "Atributos", cab=True, centro=True)
    r += 1
    mesclar(ws, "A", "B", r)
    for col, txt in zip("ACDEFGH", ["Nome da Coluna", "Tipo do Dado", "Valor min e max", "Nulidade", "PK", "FK", "Descrição"]):
        celula(ws, f"{col}{r}", txt, cab=True, centro=col in "EF")
    r += 1
    for c in tab["colunas"]:
        mesclar(ws, "A", "B", r)
        celula(ws, f"A{r}", c["coluna"])
        celula(ws, f"C{r}", tipo_curto(c["tipo"]))
        celula(ws, f"D{r}", min_max(c))
        celula(ws, f"E{r}", "NOT NULL" if c["not_null"] else "NULL", centro=True)
        celula(ws, f"F{r}", "X" if c["pk"] else None, centro=True)
        celula(ws, f"G{r}", c["fk"])
        celula(ws, f"H{r}", c["descricao"])
        r += 1
    mesclar(ws, "A", "H", r); celula(ws, f"A{r}", "Índice", cab=True)
    r += 1
    mesclar(ws, "A", "B", r); mesclar(ws, "F", "H", r)
    for col, txt in zip("ACDEF", ["Nome do Índice", "Clustered", "NonClustered", "Unique", "Colunas"]):
        celula(ws, f"{col}{r}", txt, cab=True, centro=col in "CDE")
    r += 1
    for i in tab["indices"]:
        mesclar(ws, "A", "B", r); mesclar(ws, "F", "H", r)
        celula(ws, f"A{r}", i["indice"])
        celula(ws, f"C{r}", "X" if i["clusterizado"] else None, centro=True)
        celula(ws, f"D{r}", None if i["clusterizado"] else "X", centro=True)
        celula(ws, f"E{r}", "X" if i["unico"] else None, centro=True)
        cols = i["chaves"]
        if i["include"]:
            cols += f"  INCLUDE ({i['include']})"
        if i["filtro"]:
            cols += f"  WHERE {i['filtro'].replace('::bpchar', '')}"
        celula(ws, f"F{r}", cols)
        r += 1
    r += 2  # linhas em branco entre tabelas

# ---------------------------------------------------------------- notas sobre tipos e SGBD
notas = wb.create_sheet("Observações")
notas.column_dimensions["A"].width = 28
notas.column_dimensions["B"].width = 110
linhas = [
    ("SGBD", "PostgreSQL 17. Os nomes de tipo seguem o PostgreSQL (int, numeric, varchar, text, timestamp, boolean)."),
    ("Chaves primárias", "int GENERATED ALWAYS AS IDENTITY (1 a 2.147.483.647). As tabelas N x N (os_servico, os_peca) "
                         "usam PK composta (cod_os + cod_servico / cod_peca), o que impede o mesmo item duas vezes na OS."),
    ("tinyint", "O PostgreSQL não tem tinyint (0–255); o menor inteiro é smallint (-32.768 a 32.767)."),
    ("date × timestamp", "date onde só o dia importa (data_cadastro, data_admissao); timestamp na abertura/fechamento da "
                         "OS, no laudo e no pagamento, para medir o tempo de reparo em horas."),
    ("numeric", "Valores em dinheiro em numeric(10,2) (sem erro de arredondamento), até R$ 99.999.999,99."),
    ("varchar × text", "varchar(n) para campos com tamanho máximo conhecido; text para textos livres (defeito relatado, "
                       "diagnóstico, solução, descrições)."),
    ("Valor min e max", "Faixa do tipo, ajustada pelas constraints CHECK e pela identidade (PK começa em 1). Para varchar/text, "
                        "o mínimo é o menor tamanho encontrado nos dados de exemplo e o máximo o tamanho da coluna."),
    ("Clustered", "O PostgreSQL não mantém índice clusterizado como o SQL Server. A PK de cada tabela foi marcada com "
                  "CLUSTER <tabela> USING <tabela>_pkey (reordena fisicamente os dados pela PK); os demais índices são "
                  "não clusterizados (B-tree)."),
    ("Quebra de normalização", "ordem_servico.valor_total guarda o total da OS (derivado de os_servico + os_peca) para "
                               "consulta rápida; é gravado pela procedure pr_finalizar_os usando a função fn_valor_total_os. "
                               "ordem_servico.cod_cliente repete o dono do equipamento para registrar quem trouxe o equipamento "
                               "naquela OS. os_servico.valor_unitario e os_peca.valor_unitario guardam o preço cobrado na data "
                               "da OS, que não pode mudar quando o preço do catálogo mudar."),
]
notas["A1"].value, notas["B1"].value = "Tema", "Observação"
for c in ("A1", "B1"):
    notas[c].fill, notas[c].font, notas[c].border = CINZA, NEGRITO, BORDA
for i, (a, b) in enumerate(linhas, start=2):
    notas[f"A{i}"].value, notas[f"B{i}"].value = a, b
    for c in (f"A{i}", f"B{i}"):
        notas[c].border = BORDA
        notas[c].alignment = Alignment(vertical="top", wrap_text=True)
    notas[f"A{i}"].font = NEGRITO

wb.save(SAIDA)
n_idx = sum(len(t["indices"]) for t in META["tabelas"])
print(f"{SAIDA.name}: {len(META['tabelas'])} tabelas, {n_idx} índices, {r} linhas")
