import 'dotenv/config';

const OPENAI_URL = 'https://api.openai.com/v1/chat/completions';

export async function getAIResponse({ prompt, provider, model }) {
  const choice = (provider || process.env.AI_PROVIDER || 'openai').toLowerCase();
  if (choice === 'openai') return openaiChat(prompt, model || process.env.AI_MODEL || 'gpt-4o-mini');
  if (choice === 'hf' || choice === 'huggingface') return hfTextGen(prompt, model || process.env.AI_MODEL || 'HuggingFaceH4/zephyr-7b-beta');
  if (choice === 'ollama' || choice === 'llama') return ollamaGenerate(prompt, model || process.env.AI_MODEL || 'llama3.1');
  throw new Error(`Unknown AI provider: ${choice}`);
}

async function openaiChat(prompt, model) {
  const apiKey = process.env.OPENAI_API_KEY;
  if (!apiKey) throw new Error('Missing OPENAI_API_KEY');
  const res = await fetch(OPENAI_URL, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${apiKey}`,
    },
    body: JSON.stringify({
      model,
      messages: [
        { role: 'system', content: 'You are a helpful assistant for Kuchiuyas.' },
        { role: 'user', content: prompt },
      ],
      temperature: 0.7,
      max_tokens: 512,
    }),
  });
  if (!res.ok) throw new Error(`OpenAI error ${res.status}`);
  const data = await res.json();
  return data.choices?.[0]?.message?.content?.trim() || '(no response)';
}

async function hfTextGen(prompt, model) {
  const token = process.env.HF_API_TOKEN;
  if (!token) throw new Error('Missing HF_API_TOKEN');
  const url = `https://api-inference.huggingface.co/models/${encodeURIComponent(model)}`;
  const res = await fetch(url, {
    method: 'POST',
    headers: { Authorization: `Bearer ${token}`, 'Content-Type': 'application/json' },
    body: JSON.stringify({ inputs: prompt, parameters: { max_new_tokens: 256, temperature: 0.7 } }),
  });
  if (!res.ok) throw new Error(`HF error ${res.status}`);
  const data = await res.json();
  if (Array.isArray(data) && data[0]?.generated_text) return data[0].generated_text.trim();
  if (data?.generated_text) return data.generated_text.trim();
  return typeof data === 'string' ? data : JSON.stringify(data);
}

async function ollamaGenerate(prompt, model) {
  const base = process.env.OLLAMA_BASE_URL || 'http://localhost:11434';
  const res = await fetch(`${base}/api/generate`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ model, prompt, stream: false }),
  });
  if (!res.ok) throw new Error(`Ollama error ${res.status}`);
  const data = await res.json();
  return (data.response || '').trim();
}

