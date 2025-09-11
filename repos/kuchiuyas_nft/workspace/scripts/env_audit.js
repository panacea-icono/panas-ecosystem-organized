#!/usr/bin/env node
/*
  Kuchiuyas — Auditoría de Entorno
  Genera un informe de módulos, paquetes, dependencias, variables,
  integraciones y estado general del proyecto.
*/

import fs from 'fs';
import path from 'path';
import os from 'os';

const ROOT = process.cwd();
const WSP = path.join(ROOT, 'workspace');

function exists(p) { try { return fs.existsSync(p); } catch { return false; } }
function read(p) { try { return fs.readFileSync(p, 'utf8'); } catch { return ''; } }
function json(p) { try { return JSON.parse(read(p) || '{}'); } catch { return {}; } }
function listDir(p) { try { return fs.readdirSync(p); } catch { return []; } }

const sections = [];
const add = (title, lines=[]) => {
  sections.push('## ' + title);
  sections.push(...(Array.isArray(lines) ? lines : [lines]));
  sections.push('');
};

// 1) Contexto
add('Contexto', [
  `Fecha: ${new Date().toISOString()}`,
  `Host: ${os.hostname()} (${os.platform()}/${os.arch()})`,
  `Node: ${process.version}`,
]);

// 2) Módulos/servicios
const services = [
  { key: 'discord', name: 'Discord Bot', dir: path.join(WSP, 'discord-example-app'), pkg: 'package.json', env: '.env.example' },
  { key: 'telegram', name: 'Telegram Bot', dir: path.join(WSP, 'services', 'telegram-bot'), pkg: 'package.json', env: '.env.example' },
  { key: 'backend', name: 'FastAPI Backend', dir: path.join(WSP, 'services', 'backend-fastapi'), req: 'requirements.txt' },
  { key: 'vercel', name: 'Vercel Serverless (Discord)', dir: path.join(WSP, 'vercel-discord-api'), pkg: 'package.json' },
  { key: 'ai', name: 'AI Shared Module', dir: path.join(WSP, 'shared', 'ai'), file: 'index.js' },
  { key: 'content', name: 'Content Registry', dir: path.join(WSP, 'content') },
];
const svcLines = services.map(s => {
  const parts = [`- ${s.name}: ${exists(s.dir) ? 'ok' : 'faltante'} (${s.dir})`];
  if (s.pkg && exists(path.join(s.dir, s.pkg))) parts.push(`  - pkg: ${path.join(s.dir, s.pkg)}`);
  if (s.req && exists(path.join(s.dir, s.req))) parts.push(`  - req: ${path.join(s.dir, s.req)}`);
  if (s.env && exists(path.join(s.dir, s.env))) parts.push(`  - env: ${path.join(s.dir, s.env)}`);
  if (s.file && exists(path.join(s.dir, s.file))) parts.push(`  - file: ${path.join(s.dir, s.file)}`);
  return parts.join('\n');
});
add('Módulos/Servicios', svcLines);

// 3) Dependencias
function pkgDeps(p) {
  const j = json(p);
  const toList = (obj) => obj ? Object.entries(obj).map(([k,v]) => `${k}@${v}`) : [];
  return {
    name: j.name,
    deps: toList(j.dependencies),
    dev: toList(j.devDependencies),
    scripts: j.scripts || {},
  };
}
const depLines = [];
const discordPkg = path.join(WSP, 'discord-example-app', 'package.json');
if (exists(discordPkg)) {
  const d = pkgDeps(discordPkg);
  depLines.push(`- Discord (${d.name || 'N/A'})`);
  depLines.push(`  - deps: ${d.deps.join(', ') || '(ninguna)'}`);
  depLines.push(`  - dev: ${d.dev.join(', ') || '(ninguna)'}`);
}
const tgPkg = path.join(WSP, 'services', 'telegram-bot', 'package.json');
if (exists(tgPkg)) {
  const d = pkgDeps(tgPkg);
  depLines.push(`- Telegram (${d.name || 'N/A'})`);
  depLines.push(`  - deps: ${d.deps.join(', ') || '(ninguna)'}`);
  depLines.push(`  - dev: ${d.dev.join(', ') || '(ninguna)'}`);
}
const vercelPkg = path.join(WSP, 'vercel-discord-api', 'package.json');
if (exists(vercelPkg)) {
  const d = pkgDeps(vercelPkg);
  depLines.push(`- Vercel (${d.name || 'N/A'})`);
  depLines.push(`  - deps: ${d.deps.join(', ') || '(ninguna)'}`);
}
const pyReq = path.join(WSP, 'services', 'backend-fastapi', 'requirements.txt');
if (exists(pyReq)) {
  const reqs = read(pyReq).split(/\r?\n/).filter(Boolean).join(', ');
  depLines.push(`- FastAPI requirements: ${reqs}`);
}
add('Dependencias', depLines);

// 4) Docker / Compose
const composePath = path.join(WSP, 'docker-compose.yml');
if (exists(composePath)) {
  const text = read(composePath);
  const servicesMatch = text.match(/services:\n([\s\S]*)/);
  add('Docker Compose', [
    `Archivo: ${composePath}`,
    `Servicios definidos: ${ (text.match(/^\s{2}[a-zA-Z0-9_-]+:/gm) || []).map(x=>x.trim().replace(':','')).join(', ') }`
  ]);
}

// 5) Workflows CI/CD
const wfDir = path.join(ROOT, '.github', 'workflows');
const wfs = exists(wfDir) ? listDir(wfDir).filter(f=>f.endsWith('.yml')||f.endsWith('.yaml')) : [];
add('CI/CD Workflows', [
  `Directorio: ${wfDir} ${exists(wfDir)?'':'(faltante)'}`,
  `Workflows: ${wfs.join(', ') || '(ninguno)'}
  `,
]);

// 6) Variables (plantillas)
const envs = [
  path.join(WSP, 'discord-example-app', '.env.example'),
  path.join(WSP, 'services', 'telegram-bot', '.env.example'),
];
const envLines = [];
for (const e of envs) {
  if (!exists(e)) { envLines.push(`- ${e}: faltante`); continue; }
  const keys = (read(e).match(/^([A-Za-z_][A-Za-z0-9_]*)\s*=/gm) || []).map(k=>k.replace('=',''));
  envLines.push(`- ${e}: ${keys.join(', ')}`);
}
add('Variables (.env.example)', envLines);

// 7) Integraciones IA
const aiPath = path.join(WSP, 'shared', 'ai', 'index.js');
const aiText = exists(aiPath) ? read(aiPath) : '';
add('IA Integrada', [
  `Módulo: ${aiPath} ${exists(aiPath)?'ok':'faltante'}`,
  `Proveedores: ${['openai','hf','ollama'].filter(p => aiText.includes(p)).join(', ')}`,
]);

// 8) Registro de contenido
add('Content Registry', [
  `Esquemas: ${path.join(WSP,'content','schemas')} (${exists(path.join(WSP,'content','schemas'))?'ok':'faltante'})`,
  `Seeds: characters.json, arcs.json, assets/index.json`,
  `CLI: ${path.join(WSP,'scripts','content_registry.js')}`,
]);

// 9) Estado, logros, pendientes
const ok = [
  'Bots Discord/Telegram con IA de texto',
  'Backend FastAPI base',
  'Vercel serverless /interactions',
  'Dockerfiles y docker-compose con Ollama opcional',
  'Workflows GitHub (Heroku deploys, Vercel deploy, GHCR build, registro de comandos)',
  'Content Registry con esquemas y CLI',
];
const issues = [
  'Faltan variables reales en .env (tokens, keys)',
  'No verificación automática de Interactions Endpoint en Discord (requiere URL pública)',
  'Sin pipelines multimedia (voz/audio/video) conectados aún',
  'Sin minter on-chain (Algorand/Solana/TON) implementado',
];
const next = [
  'Configurar variables en Heroku/Vercel y ejecutar deploys',
  'Conectar pipeline multimedia (TTS/STT, imagen/video) a Content Registry',
  'Implementar minter Devnet (seleccionar cadena inicial)',
  'Agregar moderación de contenido (texto/imagen) y gating NSFW',
  'Front-end público (Hostinger/Vercel) consumiendo el backend',
];
add('Estado', ['OK:', ...ok.map(x=>`- ${x}`), '', 'Issues:', ...issues.map(x=>`- ${x}`), '', 'Siguientes:', ...next.map(x=>`- ${x}`)]);

// 10) Guardar
const outDir = path.join(WSP, 'reports');
fs.mkdirSync(outDir, { recursive: true });
const outPath = path.join(outDir, `env-auditoria-${new Date().toISOString().replace(/[-:]/g,'').slice(0,15)}.txt`);
const content = sections.join('\n');
fs.writeFileSync(outPath, content, 'utf8');
console.log(`Auditoría generada: ${outPath}`);
console.log('\n---\n');
console.log(content);

