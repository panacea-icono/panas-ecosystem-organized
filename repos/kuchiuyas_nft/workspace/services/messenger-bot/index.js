import 'dotenv/config';
import express from 'express';
import fetch from 'node-fetch';

const app = express();
app.use(express.json());

const PORT = process.env.PORT || 3002;
const PAGE_ACCESS_TOKEN = process.env.MESSENGER_PAGE_TOKEN;
const VERIFY_TOKEN = process.env.META_VERIFY_TOKEN;

const greetings = ['¡Hola!', '¡Buenas!', '¿Qué tal?'];
const pick = (arr) => arr[Math.floor(Math.random() * arr.length)];
const delay = (ms) => new Promise((r) => setTimeout(r, ms));

// Verify webhook
app.get('/webhook', (req, res) => {
  const mode = req.query['hub.mode'];
  const token = req.query['hub.verify_token'];
  const challenge = req.query['hub.challenge'];
  if (mode === 'subscribe' && token === VERIFY_TOKEN) {
    return res.status(200).send(challenge);
  }
  return res.sendStatus(403);
});

// Receive messages
app.post('/webhook', async (req, res) => {
  try {
    const entry = req.body?.entry?.[0];
    const messaging = entry?.messaging?.[0];
    const sender = messaging?.sender?.id;
    const text = messaging?.message?.text || '';
    if (sender && text) {
      const low = text.toLowerCase();
      await sendTyping(sender, true);
      await delay(400 + Math.random() * 400);
      await sendTyping(sender, false);

      if (/(hola|buenas|hey)/.test(low)) {
        await sendText(sender, `${pick(greetings)} ¿En qué te ayudo?`);
        await sendQuickReplies(sender, 'Elige una opción', [
          { title: 'Resumen', payload: 'resumen' },
          { title: 'Paso a paso', payload: 'pasos' },
        ]);
      } else if (/(cirug|rinoplast|lipo|token|cripto)/.test(low)) {
        await sendText(sender, 'Entendido. ¿Prefieres un resumen o paso a paso?');
        await sendQuickReplies(sender, 'Opciones', [
          { title: 'Resumen', payload: 'resumen' },
          { title: 'Paso a paso', payload: 'pasos' },
        ]);
      } else {
        await sendText(sender, 'Ok. Puedo darte un resumen breve o un paso a paso.');
        await sendQuickReplies(sender, '¿Cómo seguimos?', [
          { title: 'Resumen', payload: 'resumen' },
          { title: 'Paso a paso', payload: 'pasos' },
        ]);
      }
    }
  } catch (e) {
    console.error('Messenger webhook error:', e);
  }
  res.sendStatus(200);
});

async function callSendAPI(body) {
  const url = `https://graph.facebook.com/v19.0/me/messages?access_token=${PAGE_ACCESS_TOKEN}`;
  await fetch(url, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(body),
  });
}

async function sendText(psid, text) {
  return callSendAPI({ recipient: { id: psid }, message: { text: text.slice(0, 2000) } });
}

async function sendQuickReplies(psid, text, replies) {
  const quick_replies = replies.slice(0, 11).map((r) => ({
    content_type: 'text',
    title: r.title.slice(0, 20),
    payload: r.payload,
  }));
  return callSendAPI({ recipient: { id: psid }, message: { text, quick_replies } });
}

async function sendTyping(psid, on) {
  const sender_action = on ? 'typing_on' : 'typing_off';
  return callSendAPI({ recipient: { id: psid }, sender_action });
}

app.listen(PORT, () => console.log('Messenger bot listening on', PORT));


