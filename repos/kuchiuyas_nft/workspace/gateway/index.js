import 'dotenv/config';
import express from 'express';
import fetch from 'node-fetch';

const app = express();
app.use(express.json());

const PORT = process.env.PORT || 3000;

// Discord Bot
app.post('/interactions', async (req, res) => {
  try {
    const response = await fetch('http://localhost:3001/interactions', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(req.body)
    });
    const data = await response.text();
    res.send(data);
  } catch (error) {
    console.error('Discord error:', error);
    res.status(500).send('Discord bot error');
  }
});

// WhatsApp Bot
app.post('/whatsapp/webhook', async (req, res) => {
  try {
    const response = await fetch('http://localhost:3002/webhook', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(req.body)
    });
    const data = await response.text();
    res.send(data);
  } catch (error) {
    console.error('WhatsApp error:', error);
    res.status(500).send('WhatsApp bot error');
  }
});

// Messenger Bot
app.post('/messenger/webhook', async (req, res) => {
  try {
    const response = await fetch('http://localhost:3003/webhook', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(req.body)
    });
    const data = await response.text();
    res.send(data);
  } catch (error) {
    console.error('Messenger error:', error);
    res.status(500).send('Messenger bot error');
  }
});

// Health check
app.get('/health', (req, res) => {
  res.json({ status: 'ok', bots: ['discord', 'whatsapp', 'messenger', 'telegram'] });
});

app.listen(PORT, () => {
  console.log(`🚀 Gateway iniciado en puerto ${PORT}`);
  console.log('📱 Webhooks:');
  console.log('- Discord: /interactions');
  console.log('- WhatsApp: /whatsapp/webhook');
  console.log('- Messenger: /messenger/webhook');
});
