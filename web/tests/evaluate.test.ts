import test from 'node:test';
import assert from 'node:assert';
import { POST } from '../src/app/api/interview/evaluate/route.ts';

async function evaluateWithGeminiReply(reply: object) {
  const realFetch = globalThis.fetch;
  globalThis.fetch = async () =>
    Response.json({ candidates: [{ content: { parts: [{ text: JSON.stringify(reply) }] } }] });
  try {
    const res = await POST(new Request('http://localhost/api/interview/evaluate', {
      method: 'POST',
      body: JSON.stringify({ questionTitle: 't', questionText: 'q', idealAnswer: 'i', userAnswer: 'wrong answer', customApiKey: 'test-key-0123' }),
    }));
    return await res.json();
  } finally {
    globalThis.fetch = realFetch;
  }
}

test('A zero from Gemini stays zero', async () => {
  const result = await evaluateWithGeminiReply({ score: 0 });
  assert.strictEqual(result.score, 0);
  assert.strictEqual(result.provider, 'gemini-flash');
});

test('A reply without a score is not presented as Gemini', async () => {
  const result = await evaluateWithGeminiReply({ strengths: [] });
  assert.strictEqual(result.provider, 'smart-local-ai');
});
