import 'dotenv/config';
import express from 'express';
import fetch from 'node-fetch';

const app = express();
app.use(express.json());

const PORT = process.env.PORT || 3001;
const WA_TOKEN = process.env.WHATSAPP_TOKEN;
const PHONE_NUMBER_ID = process.env.WHATSAPP_PHONE_NUMBER_ID; // e.g. 1234567890
const VERIFY_TOKEN = process.env.META_VERIFY_TOKEN; // webhook verify

const greetings = ['¡Hola!', '¡Buenas!', '¿Qué tal?'];
const pick = (arr) => arr[Math.floor(Math.random() * arr.length)];
const delay = (ms) => new Promise((r) => setTimeout(r, ms));

// Verify webhook (GET)
app.get('/webhook', (req, res) => {
  const mode = req.query['hub.mode'];
  const token = req.query['hub.verify_token'];
  const challenge = req.query['hub.challenge'];
  if (mode === 'subscribe' && token === VERIFY_TOKEN) {
    return res.status(200).send(challenge);
  }
  return res.sendStatus(403);
});

// Receive messages (POST)
app.post('/webhook', async (req, res) => {
  try {
    const body = req.body;
    const entry = body?.entry?.[0];
    const change = entry?.changes?.[0];
    const message = change?.value?.messages?.[0];
    const from = message?.from; // phone number
    const text = message?.text?.body || '';

    // Only respond to text messages
    if (from && text) {
      // Simple intents
      const low = text.toLowerCase();

      // Short delay to feel natural
      await delay(400 + Math.random() * 400);

      if (/(hola|buenas|hey)/.test(low)) {
        await sendText(from, `${pick(greetings)} ¿En qué te ayudo?`);
        await sendButtons(from, 'Elige una opción', [
          { id: 'resumen', title: 'Resumen' },
          { id: 'pasos', title: 'Paso a paso' },
        ]);
      } else if (/(cirug|rinoplast|lipo|token|cripto)/.test(low)) {
        await sendText(from, 'Entiendo. ¿Prefieres un resumen o paso a paso?');
        await sendButtons(from, 'Opciones', [
          { id: 'resumen', title: 'Resumen' },
          { id: 'pasos', title: 'Paso a paso' },
        ]);
      } else {
        await sendText(from, 'Ok. Puedo darte un resumen breve o un paso a paso.');
        await sendButtons(from, '¿Cómo seguimos?', [
          { id: 'resumen', title: 'Resumen' },
          { id: 'pasos', title: 'Paso a paso' },
        ]);
      }
    }
  } catch (e) {
    console.error('Webhook error:', e);
  }
  res.sendStatus(200);
});

async function sendText(to, text) {
  const url = `https://graph.facebook.com/v19.0/${PHONE_NUMBER_ID}/messages`;
  const payload = {
    messaging_product: 'whatsapp',
    to,
    type: 'text',
    text: { body: text.slice(0, 4000) },
  };
  await fetch(url, {
    method: 'POST',
    headers: {
      'Authorization': `Bearer ${WA_TOKEN}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify(payload),
  });
}

async function sendButtons(to, bodyText, buttons) {
  const url = `https://graph.facebook.com/v19.0/${PHONE_NUMBER_ID}/messages`;
  const payload = {
    messaging_product: 'whatsapp',
    to,
    type: 'interactive',
    interactive: {
      type: 'button',
      body: { text: bodyText.slice(0, 1024) },
      action: {
        buttons: buttons.slice(0, 3).map((b) => ({
          type: 'reply',
          reply: { id: b.id, title: b.title.slice(0, 20) },
        })),
      },
    },
  };
  await fetch(url, {
    method: 'POST',
    headers: {
      'Authorization': `Bearer ${WA_TOKEN}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify(payload),
  });
}

app.listen(PORT, () => console.log('WhatsApp bot listening on', PORT));


