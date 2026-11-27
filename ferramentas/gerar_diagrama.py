"""Gera o diagrama do modelo físico (SVG, estilo dbdiagram.io) a partir dos scripts DDL.

Uso:  python ferramentas/gerar_diagrama.py
Saída: modelo_fisico/modelo_fisico_detalhado.svg
"""
import re
from pathlib import Path
from html import escape

RAIZ = Path(__file__).resolve().parent.parent
DIR_TABELAS = RAIZ / "scripts" / "ddl" / "tabelas"
SAIDA = RAIZ / "modelo_fisico" / "modelo_fisico_detalhado.svg"


# ---------------------------------------------------------------- leitura do DDL
def ler_tabela(arq):
    sql = arq.read_text(encoding="utf-8")
    nome, corpo = re.search(r"CREATE TABLE (\w+) \((.*?)\n\);", sql, re.S).groups()
    corpo = re.sub(r"\n\s+CHECK \((?!data_)", " CHECK (", corpo)  # CHECK de continuação da coluna
    colunas, pk_composta, checks_tabela = [], [], []
    for linha in corpo.split("\n"):
        linha = linha.split("--")[0].strip().rstrip(",")
        if not linha:
            continue
        if linha.startswith("PRIMARY KEY"):
            pk_composta = [c.strip() for c in re.search(r"\((.*)\)", linha).group(1).split(",")]
            continue
        if linha.startswith("CHECK"):
            checks_tabela.append(re.search(r"CHECK \((.*)\)", linha).group(1))
            continue
        col, resto = re.match(r"(\w+)\s+(.+)", linha).groups()
        tipo = re.match(r"(\w+(?:\(\d+(?:,\d+)?\))?)", resto).group(1)
        fk = re.search(r"REFERENCES (\w+) \((\w+)\)", resto)
        colunas.append({
            "nome": col,
            "tipo": tipo.lower(),
            "pk": "PRIMARY KEY" in resto,
            "fk": fk.groups() if fk else None,
            "nn": "NOT NULL" in resto or "PRIMARY KEY" in resto,
            "uk": "UNIQUE" in resto,
            "ck": "CHECK" in resto,
            "df": "DEFAULT" in resto,
        })
    for c in colunas:
        if c["nome"] in pk_composta:
            c["pk"] = True
    return nome, {"colunas": colunas, "checks": checks_tabela}


TABELAS = dict(ler_tabela(a) for a in sorted(DIR_TABELAS.glob("*.sql")))

# ---------------------------------------------------------------- layout
LARG, CAB, LIN = 300, 36, 28
COLX = [60 + i * 380 for i in range(5)]
TOPO = 130
POS = {
    "cliente": (0, 0), "tipo_equipamento": (0, 360), "marca": (0, 500),
    "equipamento": (1, 0), "status_os": (1, 360), "servico": (1, 540),
    "ordem_servico": (2, 0), "os_servico": (2, 400), "os_peca": (2, 620),
    "funcionario": (3, 0), "laudo_tecnico": (3, 345), "peca": (3, 620),
    "cargo": (4, 0), "pagamento": (4, 200), "fornecedor": (4, 620),
}
assert set(POS) == set(TABELAS), set(TABELAS) ^ set(POS)

# Cor do cabeçalho por área do negócio (como o "headercolor" do dbdiagram)
AREA = {
    "cliente": "Clientes", "equipamento": "Clientes",
    "tipo_equipamento": "Cadastros", "marca": "Cadastros", "status_os": "Cadastros", "cargo": "Cadastros",
    "funcionario": "Pessoas",
    "ordem_servico": "Atendimento", "laudo_tecnico": "Atendimento",
    "os_servico": "Itens da OS (N × N)", "os_peca": "Itens da OS (N × N)",
    "servico": "Catálogo", "pagamento": "Financeiro",
    "peca": "Estoque", "fornecedor": "Estoque",
}
COR = {
    "Clientes": "#316896", "Cadastros": "#5d6d7e", "Pessoas": "#7d3c98",
    "Atendimento": "#b03a2e", "Itens da OS (N × N)": "#ca6f1e", "Catálogo": "#1f8a9e",
    "Financeiro": "#1e8449", "Estoque": "#117a65",
}
NULO = '<tspan class="nul">?</tspan>'


def caixa(t):
    i, y = POS[t]
    n = len(TABELAS[t]["colunas"]) + len(TABELAS[t]["checks"])
    return COLX[i], TOPO + y, LARG, CAB + LIN * n


def y_coluna(t, col):
    _, y, _, _ = caixa(t)
    idx = [c["nome"] for c in TABELAS[t]["colunas"]].index(col)
    return y + CAB + LIN * idx + LIN / 2


def gap(i):  # x do corredor à direita da coluna i
    return COLX[i] + LARG + 40


ROTAS = {
    ("ordem_servico", "cod_cliente"): dict(lado="E", l1=gap(1) + 16, via=TOPO - 34, l2=gap(0) + 16),
    ("pagamento", "cod_os"): dict(lado="E", l1=gap(3) + 18, via=TOPO + 312, l2=gap(2) + 18),
    ("laudo_tecnico", "cod_funcionario"): dict(lado="D", l1=gap(3) - 6, alvo="D"),
    ("os_servico", "cod_os"): dict(lado="E", l1=gap(1) + 26, alvo="E"),
    ("os_peca", "cod_os"): dict(lado="E", l1=gap(1) + 40, alvo="E"),
    ("ordem_servico", "cod_status"): dict(lado="E", l1=gap(1) + 2),
    ("os_servico", "cod_servico"): dict(lado="E", l1=gap(1) - 12),
    ("equipamento", "cod_tipo"): dict(lado="E", l1=gap(0) - 4),
    ("equipamento", "cod_marca"): dict(lado="E", l1=gap(0) - 16),
    ("os_peca", "cod_peca"): dict(lado="D", l1=gap(2) - 6),
    ("laudo_tecnico", "cod_os"): dict(lado="E", l1=gap(2) + 4),
}


def rota(tf, cf, tp, cp):
    xf, _, w, _ = caixa(tf)
    xp, _, wp, _ = caixa(tp)
    yf, yp = y_coluna(tf, cf), y_coluna(tp, cp)
    r = ROTAS.get((tf, cf))
    if r is None:
        lado = "E" if xp < xf else "D"
        r = dict(lado=lado, l1=(xf - 40) if lado == "E" else (xf + w + 40))
    sx = xf if r["lado"] == "E" else xf + w
    alvo = r.get("alvo", "D" if xp < xf else ("E" if xp > xf else r["lado"]))
    tx = xp + wp if alvo == "D" else xp
    pts = [(sx, yf), (r["l1"], yf)]
    if "via" in r:
        pts += [(r["l1"], r["via"]), (r["l2"], r["via"]), (r["l2"], yp)]
    else:
        pts += [(r["l1"], yp)]
    pts.append((tx, yp))
    limpo = [pts[0]]  # remove segmentos de comprimento zero
    for p in pts[1:]:
        if p != limpo[-1]:
            limpo.append(p)
    return limpo, r["lado"], alvo


def caminho_arredondado(pts, raio=10):
    """Polilinha ortogonal com cantos arredondados, como as ligações do dbdiagram."""
    sgn = lambda v: (v > 0) - (v < 0)
    d = f"M{pts[0][0]:.1f},{pts[0][1]:.1f}"
    for i in range(1, len(pts) - 1):
        (x0, y0), (x1, y1), (x2, y2) = pts[i - 1], pts[i], pts[i + 1]
        r = min(raio, (abs(x1 - x0) + abs(y1 - y0)) / 2, (abs(x2 - x1) + abs(y2 - y1)) / 2)
        ax, ay = x1 - sgn(x1 - x0) * r, y1 - sgn(y1 - y0) * r
        bx, by = x1 + sgn(x2 - x1) * r, y1 + sgn(y2 - y1) * r
        d += f" L{ax:.1f},{ay:.1f} Q{x1:.1f},{y1:.1f} {bx:.1f},{by:.1f}"
    return d + f" L{pts[-1][0]:.1f},{pts[-1][1]:.1f}"


# ---------------------------------------------------------------- desenho
CHAVE = ('<path transform="translate({x},{y}) scale(0.62)" fill="{cor}" d="M7 0a7 7 0 0 0-6.6 9.3L0 9.7V14h4v-2h2v-2h2l1.3-1.3A7 7 0 1 0 7 0zm2.5 3a1.5 1.5 0 1 1 0 3 1.5 1.5 0 0 1 0-3z"/>')


def tag(x_dir, y, txt):
    w = 6.6 * len(txt) + 8
    return (f'<rect x="{x_dir - w:.1f}" y="{y - 8}" width="{w:.1f}" height="16" rx="3" class="tg"/>'
            f'<text x="{x_dir - w / 2:.1f}" y="{y + 3.5}" class="tgt" text-anchor="middle">{txt}</text>'), w


def desenhar_tabela(t):
    x, y, w, h = caixa(t)
    out = ['<g filter="url(#sombra)">',
           f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="6" class="corpo"/>',
           f'<path d="M{x},{y + CAB} v-{CAB - 6} a6,6 0 0 1 6,-6 h{w - 12} a6,6 0 0 1 6,6 v{CAB - 6} z" fill="{COR[AREA[t]]}"/>',
           '</g>',
           f'<text x="{x + w / 2}" y="{y + 23}" class="tn" text-anchor="middle">{t}</text>']
    linhas = TABELAS[t]["colunas"] + [{"check": ck} for ck in TABELAS[t]["checks"]]
    for i, c in enumerate(linhas):
        ry = y + CAB + LIN * i
        cy = ry + LIN / 2
        if i:
            out.append(f'<line x1="{x}" y1="{ry}" x2="{x + w}" y2="{ry}" class="sep"/>')
        if "check" in c:
            out.append(f'<text x="{x + 12}" y="{cy + 4.5}" class="ckt">check ({escape(c["check"].replace("data_fechamento IS NULL OR ", ""))})</text>')
            continue
        tx = x + 12
        if c["pk"]:
            out.append(CHAVE.format(x=tx, y=cy - 4.5, cor="#d4a017"))
            tx += 15
        cls = "cn pk" if c["pk"] else ("cn fk" if c["fk"] else "cn")
        out.append(f'<text x="{tx}" y="{cy + 4.5}" class="{cls}">{escape(c["nome"])}</text>')
        out.append(f'<text x="{x + w - 12}" y="{cy + 4.5}" class="ct" text-anchor="end">'
                   f'{c["tipo"]}{"" if c["nn"] else NULO}</text>')
        bx = x + w - 12 - 7.0 * (len(c["tipo"]) + (0 if c["nn"] else 1)) - 8
        for flag, txt in (("uk", "unique"), ("df", "default"), ("ck", "check")):
            if c[flag]:
                svg, bw = tag(bx, cy, txt)
                out.append(svg)
                bx -= bw + 4
    return "\n".join(out)


def desenhar_ligacao(tf, cf, tp, cp):
    pts, lado, alvo = rota(tf, cf, tp, cp)
    out = [f'<path d="{caminho_arredondado(pts)}" class="lig"/>']
    (sx, sy), (tx, ty) = pts[0], pts[-1]
    s = -1 if lado == "E" else 1
    out.append(f'<circle cx="{sx}" cy="{sy}" r="3" class="ponta"/>'
               f'<text x="{sx + s * 10}" y="{sy - 5}" class="card" text-anchor="middle">*</text>')
    s = 1 if alvo == "D" else -1
    out.append(f'<circle cx="{tx}" cy="{ty}" r="3" class="ponta"/>'
               f'<text x="{tx + s * 10}" y="{ty - 5}" class="card" text-anchor="middle">1</text>')
    return "\n".join(out)


def legenda(y):
    out = [f'<rect x="60" y="{y}" width="{COLX[-1] + LARG - 60}" height="56" rx="6" class="leg"/>']
    x, yy = 80, y + 32
    for area, cor in COR.items():
        out.append(f'<rect x="{x}" y="{yy - 11}" width="14" height="14" rx="3" fill="{cor}"/>'
                   f'<text x="{x + 20}" y="{yy}" class="lx">{area}</text>')
        x += 32 + 7.2 * len(area)
    x += 10
    out.append(CHAVE.format(x=x, y=yy - 9, cor="#d4a017") + f'<text x="{x + 15}" y="{yy}" class="lx">PK</text>')
    x += 48
    out.append(f'<text x="{x}" y="{yy}" class="cn fk">azul</text><text x="{x + 34}" y="{yy}" class="lx">= FK</text>')
    x += 82
    out.append(f'<text x="{x}" y="{yy}" class="ct">tipo{NULO}</text><text x="{x + 46}" y="{yy}" class="lx">aceita NULL</text>')
    x += 140
    out.append(f'<text x="{x}" y="{yy}" class="card">* — 1</text><text x="{x + 46}" y="{yy}" class="lx">muitos para um</text>')
    return "\n".join(out)


def main():
    altura = max(caixa(t)[1] + caixa(t)[3] for t in TABELAS) + 40
    largura = COLX[-1] + LARG + 60
    ligs = [(t, c["nome"], *c["fk"]) for t, d in TABELAS.items() for c in d["colunas"] if c["fk"]]
    n_cols = sum(len(d["colunas"]) for d in TABELAS.values())
    svg = f'''<svg xmlns="http://www.w3.org/2000/svg" width="{largura}" height="{altura + 90}" viewBox="0 0 {largura} {altura + 90}" font-family="Inter, 'Segoe UI', Arial, sans-serif">
<defs>
  <pattern id="pontos" width="20" height="20" patternUnits="userSpaceOnUse"><circle cx="1.5" cy="1.5" r="1.2" fill="#d5dae1"/></pattern>
  <filter id="sombra" x="-10%" y="-10%" width="120%" height="125%"><feDropShadow dx="0" dy="2" stdDeviation="3" flood-color="#1e293b" flood-opacity="0.12"/></filter>
</defs>
<style>
  .titulo {{ font-size:24px; font-weight:700; fill:#1f2d3d }}
  .sub {{ font-size:14px; fill:#5f6b7a }}
  .corpo {{ fill:#fff; stroke:#d9dee5; stroke-width:1 }}
  .sep {{ stroke:#eef1f4; stroke-width:1 }}
  .tn {{ font-size:15px; font-weight:600; fill:#fff }}
  .cn {{ font-size:13.5px; fill:#2d3a4a }}
  .pk {{ font-weight:700 }}
  .fk {{ fill:#2e6fb7 }}
  .ct {{ font-size:12.5px; fill:#8a96a6; font-family:Consolas, 'Courier New', monospace }}
  .nul {{ fill:#c0392b; font-weight:700 }}
  .tg {{ fill:#f1f4f8; stroke:#dfe4ea; stroke-width:1 }}
  .tgt {{ font-size:10px; fill:#6b7787; font-family:Consolas, monospace }}
  .ckt {{ font-size:11px; fill:#a04000; font-family:Consolas, monospace }}
  .lig {{ fill:none; stroke:#8796ab; stroke-width:1.6 }}
  .ponta {{ fill:#8796ab }}
  .card {{ font-size:14px; font-weight:700; fill:#4f6077 }}
  .leg {{ fill:#fff; stroke:#d9dee5 }}
  .lx {{ font-size:12.5px; fill:#4a5565 }}
</style>
<rect width="100%" height="100%" fill="#f7f8fa"/>
<rect width="100%" height="100%" fill="url(#pontos)"/>
<text x="60" y="50" class="titulo">Sistema de Manutenção de Computadores — Modelo Físico</text>
<text x="60" y="76" class="sub">PostgreSQL · {len(TABELAS)} tabelas · {n_cols} colunas · {len(ligs)} relacionamentos · constraints: primary key, foreign key, check, default, unique</text>
{"".join(desenhar_ligacao(*l) for l in ligs)}
{"".join(desenhar_tabela(t) for t in TABELAS)}
{legenda(altura + 10)}
</svg>'''
    SAIDA.write_text(svg, encoding="utf-8")
    print(f"OK: {SAIDA}  ({len(TABELAS)} tabelas, {len(ligs)} FKs)")


if __name__ == "__main__":
    main()
