#!/usr/bin/env node
/*
  Kuchiuyas — Informe de IA del ecosistema
  Escanea servicios y configura un informe Markdown con:
  - Proveedor/modelo de IA por servicio (Discord/Telegram/Serverless)
  - Variables relevantes (redactadas para secretos)
  - Presencia de Ollama en docker-compose y modelos disponibles (si accesible)
  - Estado mínimo de dependencias y componentes clave
*/

import fs from 'fs';
import path from 'path';
import os from 'os';

const ROOT = process.cwd();
const WSP = path.join(ROOT, 'workspace');

const SERVICES = {
  discord: {
    name: 'Discord Bot (Express)',
    env: path.join(WSP, 'discord-example-app', '.env'),
    envExample: path.join(WSP, 'discord-example-app', '.env.example'),
    pkg: path.join(WSP, 'discord-example-app', 'package.json'),
  },
  telegram: {
    name: 'Telegram Bot (Telegraf)',
    env: path.join(WSP, 'services', 'telegram-bot', '.env'),
    envExample: path.join(WSP, 'services', 'telegram-bot', '.env.example'),
    pkg: path.join(WSP, 'services', 'telegram-bot', 'package.json'),
  },
  serverless: {
    name: 'Discord Serverless (Vercel)',
    env: null, // Vercel maneja envs en dashboard
    envExample: null,
    pkg: path.join(WSP, 'vercel-discord-api', 'package.json'),
  }
};

function fileExists(p) { try { return fs.existsSync(p); } catch { return false; } }

function readText(p) { try { return fs.readFileSync(p, 'utf8'); } catch { return ''; } }

function parseEnv(text) {
  const map = {};
  text.split(/\r?\n/).forEach((line) => {
    const m = line.match(/^\s*([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(.*)\s*$/);
    if (!m) return;
    const key = m[1];
    let val = m[2] || '';
    // Trim surrounding quotes if present
    if ((val.startsWith('"') && val.endsWith('"')) || (val.startsWith("'") && val.endsWith("'"))) {
      val = val.slice(1, -1);
    }
    map[key] = val;
  });
  return map;
}

function redact(key, value) {
  if (!value) return 'NO-SET';
  const k = key.toUpperCase();
  if (k.includes('TOKEN') || k.includes('KEY') || k.includes('SECRET')) {
    return 'SET(***redacted***)';
  }
  return value;
}

function loadServiceEnv(svc) {
  let envText = '';
  if (svc.env && fileExists(svc.env)) envText = readText(svc.env);
  else if (svc.envExample && fileExists(svc.envExample)) envText = readText(svc.envExample);
  return parseEnv(envText);
}

function listSupportedProviders() {
  const aiPath = path.join(WSP, 'shared', 'ai', 'index.js');
  const src = readText(aiPath);
  const providers = [];
  if (src.includes('openaiChat')) providers.push('openai');
  if (src.includes('hfTextGen')) providers.push('hf');
  if (src.includes('ollamaGenerate')) providers.push('ollama');
  return providers;
}

async function tryFetchOllamaModels(baseUrl) {
  try {
    const res = await fetch(`${baseUrl.replace(/\/$/, '')}/api/tags`, { method: 'GET' });
    if (!res.ok) return { ok: false, error: `HTTP ${res.status}` };
    const data = await res.json();
    const models = Array.isArray(data?.models) ? data.models.map(m => m.name) : [];
    return { ok: true, models };
  } catch (e) {
    return { ok: false, error: e.message };
  }
}

function nowStamp() {
  const d = new Date();
  const pad = (n) => String(n).padStart(2, '0');
  return `${d.getFullYear()}${pad(d.getMonth()+1)}${pad(d.getDate())}-${pad(d.getHours())}${pad(d.getMinutes())}${pad(d.getSeconds())}`;
}

async function main() {
  const md = [];
  md.push('# Informe de IA — Ecosistema Kuchiuyas');
  md.push('');
  md.push(`Fecha: ${new Date().toISOString()}`);
  md.push(`Host: ${os.hostname()} (${os.platform()}/${os.arch()})`);
  md.push('');
  md.push('## Proveedores soportados');
  md.push('- ' + listSupportedProviders().join(', '));
  md.push('');

  md.push('## Servicios y configuración de IA');
  for (const [key, svc] of Object.entries(SERVICES)) {
    const env = loadServiceEnv(svc);
    const provider = env.AI_PROVIDER || '(por defecto/openai)';
    const model = env.AI_MODEL || '(no especificado)';
    const openai = redact('OPENAI_API_KEY', env.OPENAI_API_KEY);
    const hf = redact('HF_API_TOKEN', env.HF_API_TOKEN);
    const ollama = env.OLLAMA_BASE_URL || 'http://localhost:11434';
    md.push(`### ${svc.name}`);
    md.push(`- AI_PROVIDER: ${provider}`);
    md.push(`- AI_MODEL: ${model}`);
    if (svc.env || svc.envExample) md.push(`- Env file: ${fileExists(svc.env) ? svc.env : (fileExists(svc.envExample) ? svc.envExample : 'no encontrado')}`);
    md.push(`- OPENAI_API_KEY: ${openai}`);
    md.push(`- HF_API_TOKEN: ${hf}`);
    if (provider.toLowerCase() === 'ollama') md.push(`- OLLAMA_BASE_URL: ${ollama}`);
    md.push('');
  }

  // docker-compose y Ollama
  const composePath = path.join(WSP, 'docker-compose.yml');
  if (fileExists(composePath)) {
    const composeText = readText(composePath);
    const hasOllama = /\bollama:\b/.test(composeText);
    md.push('## Docker Compose');
    md.push(`- Archivo: ${composePath}`);
    md.push(`- Servicio Ollama: ${hasOllama ? 'presente' : 'no definido'}`);
    if (hasOllama) {
      const guessBase = 'http://localhost:11434';
      md.push('- Intentando listar modelos de Ollama…');
      try {
        const res = await tryFetchOllamaModels(guessBase);
        if (res.ok) md.push(`  - Modelos: ${res.models.length ? res.models.join(', ') : '(vacío)'}`);
        else md.push(`  - No accesible (${res.error})`);
      } catch (e) {
        md.push(`  - Error: ${e.message}`);
      }
    }
    md.push('');
  }

  // Dependencias mínimas
  md.push('## Dependencias y componentes clave');
  const checks = [
    { label: 'Discord package.json', p: SERVICES.discord.pkg },
    { label: 'Telegram package.json', p: SERVICES.telegram.pkg },
    { label: 'Serverless package.json', p: SERVICES.serverless.pkg },
    { label: 'AI módulo', p: path.join(WSP, 'shared', 'ai', 'index.js') },
  ];
  for (const c of checks) md.push(`- ${c.label}: ${fileExists(c.p) ? 'ok' : 'faltante'} (${c.p})`);
  md.push('');

  // Salida
  const outDir = path.join(WSP, 'reports');
  try { fs.mkdirSync(outDir, { recursive: true }); } catch {}
  const outPath = path.join(outDir, `ai-informe-${nowStamp()}.md`);
  const content = md.join('\n');
  fs.writeFileSync(outPath, content, 'utf8');
  console.log(`Informe generado: ${outPath}`);
  console.log('\n---\n');
  console.log(content);
}

main().catch((e) => {
  console.error('Error generando informe:', e);
  process.exit(1);
});

