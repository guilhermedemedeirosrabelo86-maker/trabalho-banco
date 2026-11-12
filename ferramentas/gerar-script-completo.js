// Gera scripts/script_completo.sql concatenando todos os scripts na ordem de execução.
// Uso: node ferramentas/gerar-script-completo.js
const fs = require('fs');
const path = require('path');

const raiz = path.join(__dirname, '..');
const ddl = path.join(raiz, 'scripts', 'ddl');

const tabelas = ['uf', 'cidade', 'cliente', 'cliente_pf', 'cliente_pj', 'tecnico', 'marca',
  'tipo_equipamento', 'equipamento', 'ordem_servico', 'servico', 'os_servico', 'peca', 'os_peca',
  'forma_pagamento', 'pagamento'];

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
  ...['scripts/dml/popula_tabelas.sql', 'scripts/dml/popula_volume.sql'].filter((f) => fs.existsSync(path.join(raiz, f))),
];

const partes = arquivos.map((f) => {
  const conteudo = fs.readFileSync(path.join(raiz, f), 'utf8').replace(/^﻿/, '');
  return `-- >>>>>>>>>> ${f.replace(/\\/g, '/')}\n${conteudo.trim()}\n`;
});

const cabecalho = '-- ARQUIVO GERADO por ferramentas/gerar-script-completo.js — não editar à mão.\n' +
  '-- Executar conectado ao banco manutencao_pc (DBeaver: Alt+X; psql: -f).\n\n';
fs.writeFileSync(path.join(raiz, 'scripts', 'script_completo.sql'), cabecalho + partes.join('\n'));
console.log(`script_completo.sql gerado com ${arquivos.length} arquivos`);
