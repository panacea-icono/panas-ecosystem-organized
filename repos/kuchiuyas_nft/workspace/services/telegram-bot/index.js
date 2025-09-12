import 'dotenv/config';
import { Telegraf } from 'telegraf';
import { getAIResponse } from '../../shared/ai/index.js';

const delay = (ms) => new Promise((r) => setTimeout(r, ms));
const greetings = ['¡Hola!', '¡Buenas!', '¿Qué tal?'];
const pick = (arr) => arr[Math.floor(Math.random() * arr.length)];

function parseBotsFromEnv() {
  const json = process.env.TELEGRAM_BOTS_JSON;
  if (json) {
    try {
      const arr = JSON.parse(json);
      if (Array.isArray(arr) && arr.length) return arr.filter(b => b && b.token);
    } catch (e) {
      console.error('Invalid TELEGRAM_BOTS_JSON:', e.message);
    }
  }
  const list = (process.env.TELEGRAM_BOT_TOKENS || '')
    .split(',')
    .map(s => s.trim())
    .filter(Boolean)
    .map(token => ({ token }));
  if (list.length) return list;
  const single = process.env.TELEGRAM_BOT_TOKEN;
  if (single) return [{ token: single }];
  return [];
}

function attachHandlers(bot, label = '') {
  const prefix = label ? `[${label}] ` : '';
  bot.start(async (ctx) => {
    await ctx.replyWithChatAction('typing');
    await delay(300 + Math.random() * 400);
    return ctx.reply('Kuchiuyas bot listo ✅\nUsa /ai <mensaje> para consultar IA.');
  });
  bot.command('test', async (ctx) => {
    await ctx.replyWithChatAction('typing');
    await delay(250 + Math.random() * 300);
    return ctx.reply('hello world 🤖');
  });
  bot.command('ai', async (ctx) => {
    const text = ctx.message.text?.replace(/^\/ai\s*/, '') || '';
    if (!text) return ctx.reply('Escribe: /ai <tu pregunta>');
    try {
      await ctx.replyWithChatAction('typing');
      await delay(350 + Math.random() * 400);
      const reply = await getAIResponse({ prompt: text });
      return ctx.reply(reply.slice(0, 3500));
    } catch (err) {
      console.error(prefix + 'AI error:', err.message);
      return ctx.reply('Error al llamar a IA. Revisa configuración.');
    }
  });
  bot.on('text', async (ctx) => {
    const txt = ctx.message.text || '';
    if (txt.startsWith('/')) return;

    const low = txt.toLowerCase();
    await ctx.replyWithChatAction('typing');
    await delay(300 + Math.random() * 400);

    if (/(^|\s)(hola|buenas|hey)(\!|\?|\s|$)/.test(low)) {
      return ctx.reply(`${pick(greetings)} ¿En qué te ayudo?`, {
        reply_markup: {
          inline_keyboard: [[
            { text: 'Resumen', callback_data: 'resumen' },
            { text: 'Paso a paso', callback_data: 'pasos' }
          ]],
        },
      });
    }

    return ctx.reply('Entendido. ¿Prefieres un resumen o paso a paso?', {
      reply_markup: {
        inline_keyboard: [[
          { text: 'Resumen', callback_data: 'resumen' },
          { text: 'Paso a paso', callback_data: 'pasos' }
        ]],
      },
    });
  });

  bot.on('callback_query', async (ctx) => {
    try { await ctx.answerCbQuery(); } catch {}
    const choice = ctx.callbackQuery?.data;
    await ctx.replyWithChatAction('typing');
    await delay(250 + Math.random() * 300);
    if (choice === 'resumen') {
      return ctx.editMessageText('Resumen: 1) Esto 2) Aquello 3) Listo.');
    }
    if (choice === 'pasos') {
      return ctx.editMessageText('Paso a paso:\n1) Abre X\n2) Pulsa Y\n3) Confirma Z');
    }
  });
}

const bots = parseBotsFromEnv();
if (!bots.length) {
  console.error('No TELEGRAM_BOT_TOKEN/TELEGRAM_BOT_TOKENS/TELEGRAM_BOTS_JSON provided');
  process.exit(1);
}

const running = [];
(async () => {
  for (const cfg of bots) {
    const bot = new Telegraf(cfg.token);
    attachHandlers(bot, cfg.name || 'bot');
    try {
      await bot.launch();
      // Try to resolve bot username for logs (best‑effort)
      let tag = cfg.name || '';
      try { const me = await bot.telegram.getMe(); tag = tag || me.username || me.first_name || ''; } catch {}
      running.push({ bot, label: tag });
      console.log(`Telegram bot running ${tag ? '('+tag+')' : ''}`);
    } catch (e) {
      console.error('Failed to launch a bot:', e.message);
    }
  }
})();

// Graceful stop for all
process.once('SIGINT', () => { running.forEach(b => b.bot.stop('SIGINT')); });
process.once('SIGTERM', () => { running.forEach(b => b.bot.stop('SIGTERM')); });
