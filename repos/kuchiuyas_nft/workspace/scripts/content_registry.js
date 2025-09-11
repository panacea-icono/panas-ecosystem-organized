#!/usr/bin/env node
// Content Registry CLI (CommonJS)
const fs = require('fs');
const path = require('path');

const ROOT = process.cwd();
const WSP = path.join(ROOT, 'workspace');
const CONTENT = path.join(WSP, 'content');
const LORE = path.join(CONTENT, 'lore');
const ASSETS_DIR = path.join(CONTENT, 'assets');

const FILES = {
  characters: path.join(LORE, 'characters.json'),
  arcs: path.join(LORE, 'arcs.json'),
  assets: path.join(ASSETS_DIR, 'index.json'),
};

function ensureStructure() {
  fs.mkdirSync(LORE, { recursive: true });
  fs.mkdirSync(ASSETS_DIR, { recursive: true });
  for (const f of Object.values(FILES)) {
    if (!fs.existsSync(f)) fs.writeFileSync(f, '[]', 'utf8');
  }
}

function readJson(p) { return JSON.parse(fs.readFileSync(p, 'utf8') || '[]'); }
function writeJson(p, data) { fs.writeFileSync(p, JSON.stringify(data, null, 2) + '\n', 'utf8'); }

function getArg(flag, def = '') {
  const i = process.argv.indexOf(flag);
  if (i >= 0 && i + 1 < process.argv.length) return process.argv[i + 1];
  return def;
}

function uniqPush(arr, item, key = 'id') {
  if (arr.find((x) => x[key] === item[key])) throw new Error(`Duplicate ${key}: ${item[key]}`);
  arr.push(item);
}

function list(cmd) {
  if (cmd === 'characters') console.log(readJson(FILES.characters));
  else if (cmd === 'arcs') console.log(readJson(FILES.arcs));
  else if (cmd === 'assets') console.log(readJson(FILES.assets));
  else console.log('Usage: list [characters|arcs|assets]');
}

function addCharacter() {
  const c = {
    id: getArg('--id'),
    name: getArg('--name'),
    species: getArg('--species', 'kuchiuyas'),
    race: getArg('--race', ''),
    role: getArg('--role', ''),
    age: parseInt(getArg('--age', '18'), 10),
    speech_style: getArg('--speech', ''),
    description: getArg('--desc', ''),
  };
  if (!c.id || !c.name) throw new Error('Missing --id or --name');
  if (Number.isNaN(c.age) || c.age < 18) throw new Error('Age must be >= 18');
  const list = readJson(FILES.characters);
  uniqPush(list, c, 'id');
  writeJson(FILES.characters, list);
  console.log('Character added:', c.id);
}

function addArc() {
  const a = {
    id: getArg('--id'),
    title: getArg('--title'),
    synopsis: getArg('--synopsis', ''),
    order: parseInt(getArg('--order', '0'), 10),
    nft_collection_id: getArg('--collection', ''),
    assets: [],
  };
  if (!a.id || !a.title) throw new Error('Missing --id or --title');
  const arcs = readJson(FILES.arcs);
  uniqPush(arcs, a, 'id');
  writeJson(FILES.arcs, arcs);
  console.log('Arc added:', a.id);
}

function addAsset() {
  const asset = {
    id: getArg('--id'),
    type: getArg('--type'), // text|image|audio|video
    rating: getArg('--rating', 'SFW'),
    path: getArg('--path'),
    hash: getArg('--hash', ''),
  };
  if (!asset.id || !asset.type || !asset.path) throw new Error('Missing --id or --type or --path');
  if (!['text', 'image', 'audio', 'video'].includes(asset.type)) throw new Error('Invalid --type');
  if (!['SFW', 'NSFW'].includes(asset.rating)) throw new Error('Invalid --rating');
  const assets = readJson(FILES.assets);
  uniqPush(assets, asset, 'id');
  writeJson(FILES.assets, assets);
  console.log('Asset added:', asset.id);
}

function linkAsset() {
  const arcId = getArg('--arc');
  const assetId = getArg('--asset');
  if (!arcId || !assetId) throw new Error('Missing --arc or --asset');
  const arcs = readJson(FILES.arcs);
  const assets = readJson(FILES.assets);
  const arc = arcs.find((a) => a.id === arcId);
  if (!arc) throw new Error('Arc not found');
  if (!assets.find((x) => x.id === assetId)) throw new Error('Asset not found');
  arc.assets = arc.assets || [];
  if (!arc.assets.includes(assetId)) arc.assets.push(assetId);
  writeJson(FILES.arcs, arcs);
  console.log(`Linked asset ${assetId} to arc ${arcId}`);
}

function buildManifest() {
  const arcId = getArg('--arc');
  const name = getArg('--name', `Kuchiuyas Arc ${arcId}`);
  const chain = getArg('--chain', 'algorand');
  const royalties = parseInt(getArg('--royalties', '500'), 10); // 5%
  if (!arcId) throw new Error('Missing --arc');
  const arcs = readJson(FILES.arcs);
  const assets = readJson(FILES.assets);
  const arc = arcs.find((a) => a.id === arcId);
  if (!arc) throw new Error('Arc not found');

  const items = (arc.assets || []).map((aid) => {
    const a = assets.find((x) => x.id === aid);
    if (!a) return null;
    return {
      id: `${arcId}-${aid}`,
      name: `${name} — ${aid}`,
      description: arc.synopsis || '',
      attributes: [
        { trait_type: 'arc', value: arcId },
        { trait_type: 'type', value: a.type },
      ],
      rating: a.rating,
      media: { type: a.type, uri: a.path, hash: a.hash || undefined },
    };
  }).filter(Boolean);

  const manifest = {
    collection: { id: arc.nft_collection_id || arcId, name, chain, royalties_bps: royalties },
    items,
  };

  const outDir = path.join(CONTENT, 'nft', 'collections', arcId);
  fs.mkdirSync(outDir, { recursive: true });
  const outPath = path.join(outDir, 'manifest.json');
  fs.writeFileSync(outPath, JSON.stringify(manifest, null, 2) + '\n', 'utf8');
  console.log('Manifest written:', outPath);
}

function listBotSafe() {
  const assets = readJson(FILES.assets);
  const safe = assets.filter((a) => a.rating === 'SFW');
  console.log(safe);
}

function help() {
  console.log(`Content Registry CLI
Usage:
  init                                   Initialize folders/files
  list [characters|arcs|assets]          List items
  add-character --id ID --name NAME [--species SPEC --race RACE --role ROLE --age 18 --speech TXT --desc TXT]
  add-arc --id ID --title TITLE [--synopsis TXT --order 0 --collection CID]
  add-asset --id ID --type text|image|audio|video --rating SFW|NSFW --path REL_URI [--hash HASH]
  link-asset --arc ARC_ID --asset ASSET_ID
  build-manifest --arc ARC_ID [--name NAME --chain algorand|solana|ton|evm|other --royalties 500]
  bot-safe                               List assets with rating SFW
`);
}

async function main() {
  ensureStructure();
  const cmd = process.argv[2] || '';
  try {
    if (!cmd || cmd === 'help' || cmd === '--help') return help();
    if (cmd === 'init') return console.log('Initialized structure.');
    if (cmd === 'list') return list(process.argv[3] || '');
    if (cmd === 'add-character') return addCharacter();
    if (cmd === 'add-arc') return addArc();
    if (cmd === 'add-asset') return addAsset();
    if (cmd === 'link-asset') return linkAsset();
    if (cmd === 'build-manifest') return buildManifest();
    if (cmd === 'bot-safe') return listBotSafe();
    return help();
  } catch (e) {
    console.error('Error:', e.message);
    process.exit(1);
  }
}

main();

