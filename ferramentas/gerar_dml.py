"""Gera scripts/dml/popula_tabelas.sql com dados de exemplo coerentes (modelo de 15 tabelas).

Uso: python ferramentas/gerar_dml.py
A semente é fixa: rodar de novo gera exatamente o mesmo arquivo.
"""
import random
from datetime import date, datetime, timedelta
from pathlib import Path

random.seed(2026)
HOJE = datetime(2026, 11, 12, 18, 0)
SAIDA = Path(__file__).resolve().parent.parent / "scripts" / "dml" / "popula_tabelas.sql"


def q(v):
    if v is None:
        return "NULL"
    if isinstance(v, bool):
        return "TRUE" if v else "FALSE"
    if isinstance(v, float):
        return f"{v:.2f}"
    if isinstance(v, int):
        return str(v)
    if isinstance(v, datetime):
        return f"'{v:%Y-%m-%d %H:%M:%S}'"
    if isinstance(v, date):
        return f"'{v:%Y-%m-%d}'"
    return "'" + str(v).replace("'", "''") + "'"


def inserts(tabela, colunas, linhas, titulo=None):
    cab = f"INSERT INTO {tabela} ({', '.join(colunas)}) VALUES\n"
    corpo = ",\n".join("  (" + ", ".join(q(v) for v in l) + ")" for l in linhas)
    return f"/* {(titulo or tabela).upper()} */\n{cab}{corpo};\n"


def cpf():
    n = [random.randint(0, 9) for _ in range(9)]
    for _ in range(2):
        s = sum(d * p for d, p in zip(n, range(len(n) + 1, 1, -1)))
        n.append(0 if s % 11 < 2 else 11 - s % 11)
    d = "".join(map(str, n))
    return f"{d[:3]}.{d[3:6]}.{d[6:9]}-{d[9:]}"


def cnpj():
    n = [random.randint(0, 9) for _ in range(8)] + [0, 0, 0, 1]
    for pesos in ([5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2], [6, 5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2]):
        s = sum(d * p for d, p in zip(n, pesos))
        n.append(0 if s % 11 < 2 else 11 - s % 11)
    d = "".join(map(str, n))
    return f"{d[:2]}.{d[2:5]}.{d[5:8]}/{d[8:12]}-{d[12:]}"


def sem_acento(s):
    return s.lower().translate(str.maketrans("áéíóúâêôãõçü", "aeiouaeoaocu"))


sql = [
    "/*==============================================================*/\n"
    "/* DML: popula as tabelas com dados de exemplo                  */\n"
    "/* Gerado por ferramentas/gerar_dml.py (dados fictícios).       */\n"
    "/* Executar depois do DDL, função, procedures e trigger.        */\n"
    "/*==============================================================*/\n",
    "/* DADOS INICIAIS DE APOIO (modelo do grupo) */\n"
    "INSERT INTO status_os (nome) VALUES\n"
    "  ('Aberta'), ('Em análise'), ('Aguardando peça'),\n"
    "  ('Em manutenção'), ('Concluída'), ('Entregue'), ('Cancelada');\n\n"
    "INSERT INTO tipo_equipamento (nome) VALUES\n"
    "  ('Desktop'), ('Notebook'), ('Impressora'), ('Servidor'), ('Monitor');\n\n"
    "INSERT INTO cargo (nome, salario_base) VALUES\n"
    "  ('Atendente', 2000.00), ('Técnico', 3200.00), ('Gerente', 5500.00);\n",
]

# ---------------------------------------------------------------- STATUS (completa até 20)
status = ["Aberta", "Em análise", "Aguardando peça", "Em manutenção", "Concluída", "Entregue", "Cancelada"]
status_extra = ["Aguardando aprovação do orçamento", "Orçamento aprovado", "Orçamento recusado", "Em testes",
                "Aguardando retirada", "Em garantia", "Retorno em garantia", "Enviado à assistência autorizada",
                "Aguardando cliente", "Em backup de dados", "Em limpeza", "Reaberta", "Descartado a pedido do cliente"]
sql.append(inserts("status_os", ["nome"], [(s,) for s in status_extra], "status_os (complemento)"))
status += status_extra
cod_status = {s: i + 1 for i, s in enumerate(status)}

# ---------------------------------------------------------------- TIPO EQUIPAMENTO (completa até 20)
tipos = ["Desktop", "Notebook", "Impressora", "Servidor", "Monitor"]
tipos_extra = ["All-in-one", "Multifuncional", "Workstation", "Mini PC", "Tablet", "Chromebook", "Nobreak",
               "Roteador", "Switch", "HD externo", "Console de videogame", "Projetor", "MacBook", "iMac",
               "Placa de vídeo avulsa"]
sql.append(inserts("tipo_equipamento", ["nome"], [(t,) for t in tipos_extra], "tipo_equipamento (complemento)"))
tipos += tipos_extra
cod_tipo = {t: i + 1 for i, t in enumerate(tipos)}

# ---------------------------------------------------------------- CARGO (completa até 20)
cargos = ["Atendente", "Técnico", "Gerente"]
cargos_extra = [("Técnico júnior", 2600.00), ("Técnico sênior", 4200.00), ("Técnico em microsoldagem", 4500.00),
                ("Técnico de redes", 3600.00), ("Técnico em impressoras", 3000.00), ("Recepcionista", 1900.00),
                ("Estagiário", 1200.00), ("Auxiliar administrativo", 2100.00), ("Coordenador técnico", 5000.00),
                ("Analista de suporte", 3800.00), ("Vendedor", 2200.00), ("Comprador", 2800.00),
                ("Almoxarife", 2300.00), ("Entregador", 1950.00), ("Financeiro", 3100.00),
                ("Supervisor de atendimento", 3900.00), ("Auxiliar de limpeza", 1700.00)]
sql.append(inserts("cargo", ["nome", "salario_base"], cargos_extra, "cargo (complemento)"))
cargos += [c for c, _ in cargos_extra]
cod_cargo = {c: i + 1 for i, c in enumerate(cargos)}

# ---------------------------------------------------------------- CLIENTE (20 PF + 20 PJ)
cidades = [("Criciúma", "SC")] * 12 + [("Içara", "SC")] * 4 + [("Forquilhinha", "SC")] * 3 + [
    ("Cocal do Sul", "SC"), ("Morro da Fumaça", "SC"), ("Nova Veneza", "SC"), ("Siderópolis", "SC"),
    ("Urussanga", "SC"), ("Orleans", "SC"), ("Lauro Müller", "SC"), ("Araranguá", "SC"), ("Tubarão", "SC"),
    ("Balneário Rincão", "SC"), ("Porto Alegre", "RS")]
ruas = ["Rua Henrique Lage", "Av. Centenário", "Rua Marechal Deodoro", "Rua Coronel Pedro Benedet",
        "Av. Universitária", "Rua Cel. Marcos Rovaris", "Rua Imigrante Meller", "Rua São José",
        "Av. Getúlio Vargas", "Rua João Cechinel", "Rua Seis de Janeiro", "Rua Santo Antônio"]
bairros = ["Centro", "Pinheirinho", "Próspera", "Santa Bárbara", "Comerciário", "Michel", "Pio Corrêa",
           "São Luiz", "Universitário", "Vila Rica", "Boa Vista", "Rio Maina", "Ana Maria"]
nomes_pf = ["Ana Paula Martins", "Bruno Costa Ferreira", "Carla Souza Lima", "Diego Rocha Alves",
            "Eduarda Pereira Santos", "Fábio Machado Nunes", "Gabriela Fernandes", "Henrique Bortolotto",
            "Isabela Zanette", "João Pedro Damiani", "Karina Cechinel", "Lucas Minotto", "Mariana De Luca",
            "Nicolas Milioli", "Olívia Bratti", "Pedro Henrique Búrigo", "Rafaela Colombo",
            "Samuel Bitencourt", "Tatiane Mondardo", "Vinícius Pavei"]
nomes_pj = ["Rio Maina Serviços Contábeis Ltda", "Pequeno Saber Educação Infantil Ltda", "Sorriso Sul Odontologia Ltda",
            "Cerâmica Vale do Sol S.A.", "Mazzuco & Associados Advogados", "Bom Preço Comércio de Alimentos Ltda",
            "Farmácia Içarense Ltda", "Casa Nova Negócios Imobiliários Ltda", "Zanatta Comércio de Autopeças Ltda",
            "Game Over Entretenimento Digital ME", "Pão Quente Panificadora Ltda ME", "Sul Cargas Transportes Ltda",
            "Visão Clara Produtos Ópticos Ltda", "Corpo em Forma Academia Ltda", "Impressa Serviços Gráficos Ltda",
            "Amigo Fiel Pet Shop Ltda", "Alicerce Construções Ltda", "Sabor da Serra Alimentação Ltda",
            "Moda Jovem Confecções Ltda ME", "Vida Análises Clínicas Ltda"]
ordem = ["F"] * 20 + ["J"] * 20
random.shuffle(ordem)
clientes, ipf, ipj = [], 0, 0
for tp in ordem:
    cid, uf = random.choice(cidades)
    end = f"{random.choice(ruas)}, {random.randint(10, 3500)} - {random.choice(bairros)}"
    tel = f"(48) 9{random.randint(8000, 9999)}-{random.randint(1000, 9999)}"
    cad = date(2024, 1, 1) + timedelta(days=random.randint(0, 680))
    if tp == "F":
        nome = nomes_pf[ipf]; ipf += 1
        p = nome.split()
        email = None if random.random() < 0.15 else f"{sem_acento(p[0])}.{sem_acento(p[-1])}{random.choice(['@gmail.com', '@hotmail.com', '@outlook.com'])}"
        doc = cpf()
    else:
        nome = nomes_pj[ipj]; ipj += 1
        email = "contato@" + "".join(ch for ch in sem_acento(nome.split()[0]) if ch.isalpha()) + ".com.br"
        doc = cnpj()
        tel = f"(48) 3{random.randint(400, 499)}-{random.randint(1000, 9999)}"
    clientes.append((nome, doc, tel, email, end, cid, uf, cad))
sql.append(inserts("cliente", ["nome", "cpf_cnpj", "telefone", "email", "endereco", "cidade", "uf", "data_cadastro"], clientes))

# ---------------------------------------------------------------- FUNCIONÁRIO (20)
func = [("Marcos Antunes", "Técnico sênior"), ("Patrícia Generoso", "Atendente"), ("Rodrigo Tomasi", "Técnico"),
        ("Juliana Dagostin", "Recepcionista"), ("André Feltrin", "Técnico em microsoldagem"), ("Camila Frasson", "Gerente"),
        ("Felipe Spillere", "Técnico júnior"), ("Larissa Valvassori", "Atendente"), ("Gustavo Mattei", "Técnico de redes"),
        ("Bianca Sartor", "Financeiro"), ("Thiago Guglielmi", "Técnico"), ("Renata Pizzetti", "Comprador"),
        ("Leonardo Cancellier", "Técnico em impressoras"), ("Aline Fabris", "Supervisor de atendimento"),
        ("Matheus Ronchi", "Estagiário"), ("Débora Savi", "Técnico"), ("Eduardo Benincá", "Coordenador técnico"),
        ("Priscila Possamai", "Atendente"), ("Ricardo Tonetto", "Técnico júnior"), ("Sabrina Casagrande", "Almoxarife")]
func_rows = []
for i, (n, c) in enumerate(func):
    p = n.split()
    func_rows.append((cod_cargo[c], n, cpf(), f"(48) 9{random.randint(8000, 9999)}-{random.randint(1000, 9999)}",
                      f"{sem_acento(p[0])}.{sem_acento(p[-1])}@assistenciapc.com.br",
                      date(2018, 1, 1) + timedelta(days=random.randint(0, 2400)), i not in (14, 18)))
sql.append(inserts("funcionario", ["cod_cargo", "nome", "cpf", "telefone", "email", "data_admissao", "ativo"], func_rows))
tecnicos = [i + 1 for i, (_, c) in enumerate(func) if c.startswith("Técnico") and i not in (14, 18)]
atendentes = [i + 1 for i, (_, c) in enumerate(func) if c in ("Atendente", "Recepcionista", "Gerente", "Supervisor de atendimento")]

# ---------------------------------------------------------------- MARCA (22)
marcas = ["Dell", "Lenovo", "HP", "Acer", "Asus", "Samsung", "Positivo", "Apple", "LG", "Multilaser",
          "Kingston", "Seagate", "Western Digital", "Corsair", "Gigabyte", "MSI", "Epson", "Brother",
          "Intel", "AMD", "TP-Link", "SMS"]
sql.append(inserts("marca", ["nome"], [(m,) for m in marcas]))
cod_marca = {m: i + 1 for i, m in enumerate(marcas)}

# ---------------------------------------------------------------- EQUIPAMENTO (55)
modelos = [("Desktop", "Dell", "OptiPlex 3080"), ("Desktop", "Lenovo", "ThinkCentre M70s"), ("Desktop", "Positivo", "Master D3400"),
           ("Desktop", "HP", "ProDesk 400 G7"), ("Notebook", "Dell", "Inspiron 15 3520"), ("Notebook", "Lenovo", "IdeaPad 3 15ITL6"),
           ("Notebook", "Acer", "Aspire 5 A515"), ("Notebook", "Asus", "VivoBook 15 X515"), ("Notebook", "Samsung", "Galaxy Book2"),
           ("Notebook", "HP", "250 G8"), ("Notebook", "Positivo", "Motion C4500"), ("Notebook", "Multilaser", "Legacy Book PC310"),
           ("All-in-one", "Lenovo", "IdeaCentre AIO 3"), ("All-in-one", "Dell", "Inspiron 24 5410"), ("Monitor", "LG", "24MK430H"),
           ("Monitor", "Samsung", "T35F 24 pol."), ("Impressora", "Epson", "EcoTank L3250"), ("Impressora", "Brother", "HL-L2360DW"),
           ("Multifuncional", "HP", "Smart Tank 581"), ("Servidor", "Dell", "PowerEdge T150"), ("Workstation", "HP", "Z2 G9"),
           ("Mini PC", "Asus", "PN41"), ("Tablet", "Samsung", "Galaxy Tab A8"), ("Chromebook", "Acer", "Chromebook 314"),
           ("Nobreak", "SMS", "Net 4+ 1200VA"), ("Roteador", "TP-Link", "Archer C6"), ("HD externo", "Seagate", "Expansion 2TB"),
           ("Projetor", "Epson", "PowerLite E20"), ("MacBook", "Apple", "MacBook Air M1"), ("iMac", "Apple", "iMac 24 M1"),
           ("Desktop", "Gigabyte", "Gamer Custom"), ("Desktop", "MSI", "Gamer Custom RTX")]
descricoes = [None, None, "Arranhões na tampa", "Sem carregador", "Tecla Enter faltando", "Tela com pixel morto",
              "Gabinete amassado", "Acompanha fonte e cabo de força", "Etiqueta de patrimônio"]
equip, dono = [], []
for cli in range(1, 41):
    qt = 1 if ordem[cli - 1] == "F" and random.random() < 0.8 else random.choice([1, 2, 2])
    for _ in range(qt):
        t, m, mod = random.choice(modelos)
        equip.append((cli, cod_tipo[t], cod_marca[m], mod,
                      None if random.random() < 0.1 else f"{m[:2].upper()}{random.randint(100000, 999999)}",
                      random.choice(descricoes), clientes[cli - 1][7] + timedelta(days=random.randint(0, 30))))
        dono.append(cli)
while len(equip) < 55:
    cli = random.randint(1, 40)
    t, m, mod = random.choice(modelos)
    equip.append((cli, cod_tipo[t], cod_marca[m], mod, f"{m[:2].upper()}{random.randint(100000, 999999)}", None,
                  clientes[cli - 1][7] + timedelta(days=random.randint(0, 30))))
    dono.append(cli)
sql.append(inserts("equipamento", ["cod_cliente", "cod_tipo", "cod_marca", "modelo", "numero_serie", "descricao",
                                   "data_cadastro"], equip))

# ---------------------------------------------------------------- SERVIÇO (22)
servicos = [("Diagnóstico técnico", "Análise do equipamento e orçamento", 60.00, 30),
            ("Formatação com backup", "Backup dos dados, formatação e reinstalação", 150.00, 180),
            ("Formatação sem backup", "Formatação e reinstalação do sistema", 110.00, 120),
            ("Instalação de sistema operacional", "Instalação e ativação do sistema", 90.00, 90),
            ("Limpeza interna e troca de pasta térmica", "Limpeza de poeira e troca da pasta térmica", 120.00, 60),
            ("Troca de tela de notebook", "Substituição do display", 180.00, 90),
            ("Troca de teclado de notebook", "Substituição do teclado", 120.00, 60),
            ("Troca de bateria", "Substituição da bateria", 80.00, 30),
            ("Upgrade de memória RAM", "Instalação de módulo de memória", 50.00, 20),
            ("Troca de HD por SSD com clonagem", "Clonagem do disco para SSD", 130.00, 120),
            ("Recuperação de dados", "Recuperação de arquivos de disco com falha", 350.00, 480),
            ("Remoção de vírus e malware", "Limpeza de vírus, adware e trojans", 100.00, 120),
            ("Reparo em placa-mãe (microsoldagem)", "Troca de componentes da placa", 280.00, 240),
            ("Troca de fonte de alimentação", "Substituição da fonte", 70.00, 30),
            ("Troca de conector de carga (DC jack)", "Substituição do conector de energia", 140.00, 90),
            ("Montagem de computador", "Montagem e testes de computador novo", 150.00, 180),
            ("Configuração de rede e Wi-Fi", "Configuração de roteador e rede", 100.00, 60),
            ("Manutenção de impressora", "Limpeza de cabeça e ajustes", 110.00, 90),
            ("Instalação de programas", "Instalação de programas solicitados", 60.00, 45),
            ("Visita técnica", "Atendimento no local do cliente", 90.00, 60),
            ("Troca de cooler/ventoinha", "Substituição do cooler", 60.00, 30),
            ("Atualização de BIOS", "Atualização de firmware da placa-mãe", 70.00, 40)]
sql.append(inserts("servico", ["nome", "descricao", "valor_padrao", "tempo_estimado_min"], servicos))

# ---------------------------------------------------------------- FORNECEDOR (20)
fornecedores = [("Distribuidora Info Sul", "Criciúma", "SC"), ("Tech Peças Atacado", "Florianópolis", "SC"),
                ("Kabum Distribuição", "Limeira", "SP"), ("Pichau Informática", "Joinville", "SC"),
                ("Mega Byte Componentes", "Porto Alegre", "RS"), ("Alfa Telas e Displays", "São Paulo", "SP"),
                ("Baterias Brasil", "Curitiba", "PR"), ("Teclados & Cia", "São Paulo", "SP"),
                ("Ingram Micro Brasil", "Barueri", "SP"), ("Aldo Componentes", "Maringá", "PR"),
                ("Oderço Distribuidora", "Maringá", "PR"), ("Allied Tecnologia", "São Paulo", "SP"),
                ("SND Distribuição", "São Paulo", "SP"), ("Golden Distribuidora", "Curitiba", "PR"),
                ("Agis Distribuidora", "Barueri", "SP"), ("Print Suprimentos", "Criciúma", "SC"),
                ("Energia Total Nobreaks", "Caxias do Sul", "RS"), ("Rede Conecta Atacado", "Tubarão", "SC"),
                ("Chip Center Eletrônicos", "São Paulo", "SP"), ("Sul Informática Atacado", "Içara", "SC")]
forn_rows = [(n, cnpj(), f"({ {'SC': 48, 'SP': 11, 'RS': 51, 'PR': 41}[uf] }) 3{random.randint(100, 999)}-{random.randint(1000, 9999)}".replace("( ", "(").replace(" )", ")"),
              "vendas@" + "".join(ch for ch in sem_acento(n.split()[0]) if ch.isalpha()) + ".com.br", c, uf)
             for n, c, uf in fornecedores]
sql.append(inserts("fornecedor", ["nome", "cnpj", "telefone", "email", "cidade", "uf"], forn_rows))

# ---------------------------------------------------------------- PEÇAS e ORDENS DE SERVIÇO
pecas = [("SSD 240GB SATA", 1, 159.90, 5), ("SSD 480GB SATA", 1, 239.90, 5), ("SSD NVMe 1TB", 3, 429.90, 3),
         ("Memória DDR4 8GB 3200MHz", 4, 169.90, 6), ("Memória DDR4 16GB 3200MHz", 4, 299.90, 4),
         ("Memória DDR3 4GB 1600MHz", 10, 79.90, 3), ("HD 1TB SATA 7200rpm", 5, 289.90, 3),
         ("Fonte ATX 500W 80 Plus", 5, 349.90, 3), ("Fonte para notebook 65W universal", 2, 119.90, 5),
         ("Bateria notebook Dell 3 células", 7, 289.90, 2), ("Bateria notebook Lenovo 2 células", 7, 259.90, 2),
         ("Tela 15.6 pol. LED HD slim 30 pinos", 6, 449.90, 3), ("Tela 14 pol. LED HD slim 30 pinos", 6, 399.90, 2),
         ("Teclado notebook Dell Inspiron 15", 8, 149.90, 2), ("Teclado notebook Lenovo IdeaPad", 8, 139.90, 2),
         ("Pasta térmica Arctic MX-4 4g", 1, 39.90, 10), ("Cooler processador Intel box", 13, 59.90, 3),
         ("Cooler processador AMD Wraith", 13, 69.90, 3), ("Conector DC jack notebook", 19, 29.90, 8),
         ("Bateria CMOS CR2032", 19, 6.90, 20), ("Cabo SATA de dados", 20, 12.90, 15),
         ("Adaptador Wi-Fi USB", 18, 89.90, 4), ("Cartucho de tinta Epson T544 preto", 16, 49.90, 6),
         ("Toner Brother TN-2370", 16, 219.90, 3), ("Bateria nobreak 12V 7Ah", 17, 129.90, 4)]
pecas_por_servico = {2: [1, 2, 3], 5: [16, 17, 18], 6: [12, 13], 7: [14, 15], 8: [10, 11, 25], 9: [4, 5, 6],
                     10: [1, 2, 3], 13: [20], 14: [8, 9], 15: [19], 16: [4, 7, 8, 21], 17: [22], 18: [23, 24], 21: [17, 18]}
defeitos = ["Não liga", "Liga mas não dá vídeo", "Muito lento", "Desliga sozinho", "Tela quebrada",
            "Esquentando muito e fazendo barulho", "Teclado com teclas falhando", "Bateria não segura carga",
            "Não carrega", "Pegou vírus, aparecem propagandas", "Windows não inicia", "Perdeu arquivos importantes",
            "Impressora manchando a folha", "Sem internet no Wi-Fi", "Quer aumentar a memória", "Quer trocar o HD por SSD",
            "Tela azul frequente", "Barulho no HD", "Caiu no chão", "Derramou café no teclado"]
diag = {1: "Sem defeito de hardware aparente.", 2: "Sistema corrompido; necessária formatação com backup.",
        3: "Sistema corrompido; cliente dispensou backup.", 4: "Disco novo sem sistema operacional.",
        5: "Acúmulo de poeira e pasta térmica ressecada.", 6: "Display trincado, sem imagem.",
        7: "Teclado com trilhas oxidadas.", 8: "Bateria com desgaste acima de 70%.", 9: "Memória insuficiente para o uso.",
        10: "HD com setores defeituosos.", 11: "Disco com falha mecânica.", 12: "Infecção por adware e trojans.",
        13: "Curto em componente da placa-mãe.", 14: "Fonte queimada.", 15: "Conector de carga solto da placa.",
        16: "Montagem de nova máquina solicitada.", 17: "Configuração de rede incorreta.", 18: "Cabeça de impressão entupida.",
        19: "Instalação de programas solicitada.", 20: "Atendimento no local.", 21: "Ventoinha travada.",
        22: "BIOS desatualizada causando instabilidade."}
em_andamento = ["Aberta", "Em análise", "Aguardando peça", "Em manutenção", "Concluída", "Aguardando retirada",
                "Em testes", "Aguardando aprovação do orçamento"]

os_rows, laudos, os_srv, os_pec, pags = [], [], [], [], []
consumo = [0] * len(pecas)
n_os = 70
for cod_os in range(1, n_os + 1):
    abertura = datetime(2025, 12, 1, 8, 0) + timedelta(days=int((cod_os - 1) * 346 / n_os) + random.randint(0, 3),
                                                      hours=random.randint(0, 9), minutes=random.choice([0, 15, 30, 45]))
    abertura = min(abertura, HOJE - timedelta(hours=3))
    eqp = random.randint(1, len(equip))
    if (HOJE - abertura).days > 20:
        st = "Cancelada" if random.random() < 0.07 else "Entregue"
    else:
        st = random.choice(em_andamento)
    principal = random.randint(2, 22)
    srvs = [principal] + ([random.choice([s for s in range(2, 23) if s != principal])] if random.random() < 0.35 else [])
    if st in ("Cancelada", "Aberta", "Em análise", "Aguardando aprovação do orçamento"):
        srvs = [] if st == "Aberta" else [1]
    elif random.random() < 0.25:
        srvs.insert(0, 1)
    itens_srv = [(cod_os, s, 2 if s == 20 and random.random() < 0.2 else 1,
                  round(servicos[s - 1][2] * random.choice([1, 1, 1, 0.9, 1.1]), 2)) for s in srvs]
    itens_pec = []
    if st not in ("Aberta", "Em análise", "Cancelada", "Aguardando aprovação do orçamento", "Aguardando peça"):
        for s in srvs:
            if s in pecas_por_servico and random.random() < 0.85:
                p = random.choice(pecas_por_servico[s])
                if all(p != x[1] for x in itens_pec):
                    qt = 2 if p in (4, 20, 21) and random.random() < 0.3 else 1
                    itens_pec.append((cod_os, p, qt, pecas[p - 1][2]))
                    consumo[p - 1] += qt
    total = round(sum(x[2] * x[3] for x in itens_srv) + sum(x[2] * x[3] for x in itens_pec), 2)
    fechamento, valor_total = None, 0.0
    if st in ("Entregue", "Cancelada"):
        fechamento = min(abertura + timedelta(days=random.randint(1, 10), hours=random.randint(1, 6)),
                         HOJE - timedelta(minutes=30))
    if st == "Entregue":
        valor_total = total
        if total > 400 and random.random() < 0.4:
            entrada = round(total * 0.5, 2)
            pags.append((cod_os, "pix", entrada, 1, fechamento))
            pags.append((cod_os, "credito", round(total - entrada, 2), random.choice([2, 3, 4]), fechamento))
        else:
            forma = random.choices(["dinheiro", "pix", "debito", "credito", "boleto"], weights=[3, 6, 3, 4, 1])[0]
            pags.append((cod_os, forma, total, random.choice([1, 2, 3]) if forma == "credito" else 1, fechamento))
    os_rows.append((dono[eqp - 1], eqp, random.choice(atendentes), cod_status[st], abertura, fechamento,
                    random.choice(defeitos), float(valor_total)))
    if st != "Aberta":
        laudos.append((cod_os, random.choice(tecnicos), diag[principal if st not in ("Cancelada", "Em análise") else 1],
                       None if st in ("Em análise", "Cancelada", "Aguardando aprovação do orçamento") else
                       f"Executado: {', '.join(servicos[s - 1][0].lower() for s in srvs)}.",
                       min(abertura + timedelta(hours=random.randint(2, 30)), HOJE - timedelta(hours=1))))
    os_srv.extend(itens_srv)
    os_pec.extend(itens_pec)

abaixo = {3, 10, 12, 14, 24}  # peças que terminam abaixo do mínimo (pergunta 4)
pecas_rows = []
for i, (nome, forn, preco, minimo) in enumerate(pecas):
    final = random.randint(0, max(minimo - 1, 0)) if i in abaixo else minimo + random.randint(1, 12)
    pecas_rows.append((forn, nome, None, round(preco * 0.6, 2), preco, consumo[i] + final, minimo))
sql.append(inserts("peca", ["cod_fornecedor", "nome", "descricao", "preco_custo", "preco_venda", "qtd_estoque",
                            "estoque_minimo"], pecas_rows))

sql.append(inserts("ordem_servico", ["cod_cliente", "cod_equipamento", "cod_funcionario", "cod_status", "data_abertura",
                                     "data_fechamento", "defeito_relatado", "valor_total"], os_rows))
sql.append(inserts("laudo_tecnico", ["cod_os", "cod_funcionario", "diagnostico", "solucao", "data_laudo"], laudos))
sql.append(inserts("os_servico", ["cod_os", "cod_servico", "quantidade", "valor_unitario"], os_srv))
sql.append("/* OS_PECA — o gatilho tr_os_peca_baixa_estoque dá baixa no estoque de cada peça */\n")
sql.append(inserts("os_peca", ["cod_os", "cod_peca", "quantidade", "valor_unitario"], os_pec))
sql.append(inserts("pagamento", ["cod_os", "forma_pagamento", "valor", "parcelas", "data_pagamento"], pags))

assert min(len(os_pec), len(pags), len(os_srv), len(laudos)) >= 20
SAIDA.write_text("\n".join(sql), encoding="utf-8")
print(f"{SAIDA.name}: {len(clientes)} clientes, {len(equip)} equipamentos, {len(os_rows)} OS, {len(laudos)} laudos, "
      f"{len(os_srv)} serviços, {len(os_pec)} peças em OS, {len(pags)} pagamentos")
