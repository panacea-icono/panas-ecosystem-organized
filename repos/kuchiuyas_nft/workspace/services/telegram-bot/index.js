import 'dotenv/config';
import { Telegraf } from 'telegraf';
import { getAIResponse } from '../../shared/ai/index.js';

const token = process.env.TELEGRAM_BOT_TOKEN;
if (!token) {
  console.error('Missing TELEGRAM_BOT_TOKEN in environment');
  process.exit(1);
}

const bot = new Telegraf(token);

// Simple /start and /test mirroring Discord example
bot.start((ctx) => ctx.reply('Kuchiuyas bot listo ✅\nUsa /ai <mensaje> para consultar IA.'));
bot.command('test', (ctx) => ctx.reply('hello world 🤖'));
bot.command('ai', async (ctx) => {
  const text = ctx.message.text?.replace(/^\/ai\s*/, '') || '';
  if (!text) return ctx.reply('Escribe: /ai <tu pregunta>');
  try {
    await ctx.replyWithChatAction('typing');
    const reply = await getAIResponse({ prompt: text });
    return ctx.reply(reply.slice(0, 3500));
  } catch (err) {
    console.error(err);
    return ctx.reply('Error al llamar a IA. Revisa configuración.');
  }
});

// Echo fallback
bot.on('text', async (ctx) => {
  const txt = ctx.message.text || '';
  if (txt.startsWith('/')) return; // ignore other commands
  return ctx.reply(`Recibido: ${txt}`);
});

bot.launch().then(() => {
  console.log('Telegram bot running');
});

// Enable graceful stop
process.once('SIGINT', () => bot.stop('SIGINT'));
process.once('SIGTERM', () => bot.stop('SIGTERM'));
