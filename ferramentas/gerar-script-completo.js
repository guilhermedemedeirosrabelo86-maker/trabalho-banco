// Gera scripts/script_completo.sql concatenando todos os scripts na ordem de execução.
// Uso: node ferramentas/gerar-script-completo.js            -> scripts/script_completo.sql (DDL + DML)
//      node ferramentas/gerar-script-completo.js --sem-dml  -> scripts/ddl_completo.sql (só a estrutura)
const fs = require('fs');
const path = require('path');

const raiz = path.join(__dirname, '..');
const semDml = process.argv.includes('--sem-dml');
const ddl = path.join(raiz, 'scripts', 'ddl');

const tabelas = ['cliente', 'cargo', 'funcionario', 'tipo_equipamento', 'marca', 'equipamento', 'status_os', 'ordem_servico', 'laudo_tecnico', 'servico', 'os_servico', 'fornecedor', 'peca', 'os_peca', 'pagamento'];

function sqlDaPasta(pasta) {
  const dir = path.join(raiz, pasta);
  if (!fs.existsSync(dir)) return [];
  return fs.readdirSync(dir).filter((f) => f.endsWith('.sql')).sort().map((f) => path.join(pasta, f));
}

const arquivos = [
  'scripts/ddl/00_drop_tudo.sql',
  ...tabelas.map((t) => `scripts/ddl/tabelas/${t}.sql`),
  ...sqlDaPasta('scripts/ddl/funcoes'),
  ...sqlDaPasta('scripts/ddl/procedimentos-armazenados'),
  ...sqlDaPasta('scripts/ddl/gatilhos'),
  ...sqlDaPasta('scripts/ddl/indices'),
  ...(semDml ? [] : ['scripts/dml/popula_tabelas.sql', 'scripts/dml/popula_volume.sql'].filter((f) => fs.existsSync(path.join(raiz, f)))),
];

const partes = arquivos.map((f) => {
  const conteudo = fs.readFileSync(path.join(raiz, f), 'utf8').replace(/^﻿/, '');
  return `-- >>>>>>>>>> ${f.replace(/\\/g, '/')}\n${conteudo.trim()}\n`;
});

const cabecalho = '-- ARQUIVO GERADO por ferramentas/gerar-script-completo.js — não editar à mão.\n' +
  '-- Executar conectado ao banco manutencao_pc (DBeaver: Alt+X; psql: -f).\n\n';
const saida = semDml ? 'ddl_completo.sql' : 'script_completo.sql';
fs.writeFileSync(path.join(raiz, 'scripts', saida), cabecalho + partes.join('\n'));
console.log(`${saida} gerado com ${arquivos.length} arquivos`);
