const { InteractionType, InteractionResponseType, verifyKey } = require('discord-interactions');

module.exports = async (req, res) => {
  if (req.method !== 'POST') return res.status(405).send('Method not allowed');

  const signature = req.headers['x-signature-ed25519'];
  const timestamp = req.headers['x-signature-timestamp'];
  const body = await getRawBody(req);

  const isValid = verifyKey(body, signature, timestamp, process.env.PUBLIC_KEY);
  if (!isValid) return res.status(401).send('Bad request signature');

  const message = JSON.parse(body.toString());

  if (message.type === InteractionType.PING) {
    return res.send({ type: InteractionResponseType.PONG });
  }

  if (message.type === InteractionType.APPLICATION_COMMAND) {
    const { name } = message.data || {};
    if (name === 'test') {
      return res.send({
        type: InteractionResponseType.CHANNEL_MESSAGE_WITH_SOURCE,
        data: { content: 'hello world from Vercel 🤖' },
      });
    }
    return res.status(400).json({ error: 'unknown command' });
  }

  return res.status(400).json({ error: 'unknown interaction type' });
};

function getRawBody(req) {
  return new Promise((resolve, reject) => {
    try {
      let data = [];
      req.on('data', (chunk) => data.push(chunk));
      req.on('end', () => resolve(Buffer.concat(data)));
    } catch (err) {
      reject(err);
    }
  });
}

