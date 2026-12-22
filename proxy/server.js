// Deutschy → Gemini proxy.
//
// Why this exists:
// - The Flutter mobile app must never embed the Gemini API key.
// - This server holds GEMINI_API_KEY in its environment, exposes
//   a single JSON POST /ai endpoint to the app, and forwards the
//   request to Google Gemini 2.5 Flash (free tier).
//
// Free tier limits we respect:
//   * 15 requests / minute
//   * 1500 requests / day
//
// Run:    GEMINI_API_KEY=xxx npm start
// Test:   curl http://localhost:3000/healthz

import express from 'express';
import cors from 'cors';
import morgan from 'morgan';
import { GoogleGenerativeAI } from '@google/generative-ai';
import { z } from 'zod';
import crypto from 'node:crypto';
import process from 'node:process';

// ─────────────────────────────────────────────────────────────────────
// Input validation (zod)
//
// Each `action` below describes one feature in the Deutschy app:
//   - writing_correction : turn-based grammar feedback on a user essay.
//   - speaking_continue  : chat-style reply inside a level-A1/A2 scenario.
//
// Anything else → 400.
// ─────────────────────────────────────────────────────────────────────

const WritingCorrection = z.object({
  action: z.literal('writing_correction'),
  text: z.string().min(1).max(8000),
  level: z.enum(['A1', 'A2', 'B1', 'B2', 'C1', 'C2']).optional(),
});

const HistoryItem = z.string().min(1).max(500);

const SpeakingContinue = z.object({
  action: z.literal('speaking_continue'),
  scenarioId: z.union([z.literal(1), z.literal(2), z.literal(3), z.literal(4)]),
  userMessage: z.string().min(1).max(500),
  history: z.array(HistoryItem).max(40).optional(),
});

const AiBody = z.discriminatedUnion('action', [WritingCorrection, SpeakingContinue]);

// ─────────────────────────────────────────────────────────────────────
// Env / config
// ─────────────────────────────────────────────────────────────────────

const PORT = Number(process.env.PORT) || 3000;
const GEMINI_MODEL = process.env.GEMINI_MODEL || 'gemini-2.5-flash';
const GEMINI_TIMEOUT_MS = Number(process.env.GEMINI_TIMEOUT_MS) || 12000;
const RATE_LIMIT_WINDOW_MS = Number(process.env.RATE_LIMIT_WINDOW_MS) || 60_000;
const RATE_LIMIT_MAX_PER_WINDOW = Number(process.env.RATE_LIMIT_MAX_PER_WINDOW) || 20;
const DAILY_LIMIT_PER_USER = Number(process.env.DAILY_LIMIT_PER_USER) || 30;
const CACHE_TTL_MS = Number(process.env.CACHE_TTL_MS) || 3_600_000;
const CACHE_MAX_ENTRIES = Number(process.env.CACHE_MAX_ENTRIES) || 500;
const REQUIRE_AUTH = process.env.REQUIRE_AUTH === 'true';
const SUPABASE_JWT_SECRET = process.env.SUPABASE_JWT_SECRET || '';

const ALLOWED_ORIGINS = (process.env.ALLOWED_ORIGINS ||
  'http://localhost:8080,http://localhost:3000')
  .split(',')
  .map((s) => s.trim())
  .filter(Boolean);

const apiKey = process.env.GEMINI_API_KEY;
if (!apiKey) {
  console.error('FATAL: GEMINI_API_KEY env var is required — copy .env.example to .env and fill it in.');
  process.exit(1);
}

const genAI = new GoogleGenerativeAI(apiKey);
const model = genAI.getGenerativeModel({
  model: GEMINI_MODEL,
  generationConfig: {
    responseMimeType: 'application/json',
    temperature: 0.4,
  },
});

// ─────────────────────────────────────────────────────────────────────
// JWT verification (Supabase HS256), bounded rate limiting & caching
// ─────────────────────────────────────────────────────────────────────

function verifySupabaseJwt(authHeader) {
  if (!authHeader || !authHeader.startsWith('Bearer ')) return null;
  const token = authHeader.slice(7).trim();
  const parts = token.split('.');
  if (parts.length !== 3) return null;

  const [headerB64, payloadB64, sigB64] = parts;
  if (SUPABASE_JWT_SECRET) {
    const expectedSig = crypto
      .createHmac('sha256', SUPABASE_JWT_SECRET)
      .update(`${headerB64}.${payloadB64}`)
      .digest('base64url');
    const a = Buffer.from(sigB64);
    const b = Buffer.from(expectedSig);
    if (a.length !== b.length || !crypto.timingSafeEqual(a, b)) {
      return null;
    }
  }

  try {
    const payload = JSON.parse(Buffer.from(payloadB64, 'base64url').toString('utf8'));
    if (typeof payload.exp === 'number' && payload.exp * 1000 < Date.now()) {
      return null;
    }
    return typeof payload.sub === 'string' && payload.sub.length > 0 ? payload.sub : null;
  } catch {
    return null;
  }
}

const windowBuckets = new Map(); // key -> { count, resetAt }
const dailyBuckets = new Map();  // key -> { count, day }
const MAX_TRACKED_KEYS = 50_000;

function checkRateLimit(identityKey) {
  const now = Date.now();
  const today = new Date(now).toISOString().slice(0, 10);

  if (windowBuckets.size > MAX_TRACKED_KEYS) windowBuckets.clear();
  if (dailyBuckets.size > MAX_TRACKED_KEYS) dailyBuckets.clear();

  let w = windowBuckets.get(identityKey);
  if (!w || now >= w.resetAt) {
    w = { count: 0, resetAt: now + RATE_LIMIT_WINDOW_MS };
    windowBuckets.set(identityKey, w);
  }
  if (w.count >= RATE_LIMIT_MAX_PER_WINDOW) {
    return { allowed: false, retryAfterSec: Math.ceil((w.resetAt - now) / 1000), reason: 'rate_limit' };
  }

  let d = dailyBuckets.get(identityKey);
  if (!d || d.day !== today) {
    d = { count: 0, day: today };
    dailyBuckets.set(identityKey, d);
  }
  if (d.count >= DAILY_LIMIT_PER_USER) {
    return { allowed: false, retryAfterSec: 3600, reason: 'daily_quota' };
  }

  w.count += 1;
  d.count += 1;
  return { allowed: true };
}

const responseCache = new Map(); // cacheKey -> { value, expiresAt }

function getCachedResponse(cacheKey) {
  const entry = responseCache.get(cacheKey);
  if (!entry) return null;
  if (Date.now() > entry.expiresAt) {
    responseCache.delete(cacheKey);
    return null;
  }
  return entry.value;
}

function setCachedResponse(cacheKey, value) {
  if (responseCache.size >= CACHE_MAX_ENTRIES) {
    const oldestKey = responseCache.keys().next().value;
    if (oldestKey !== undefined) responseCache.delete(oldestKey);
  }
  responseCache.set(cacheKey, { value, expiresAt: Date.now() + CACHE_TTL_MS });
}

// ─────────────────────────────────────────────────────────────────────
// HTTP server
// ─────────────────────────────────────────────────────────────────────

const app = express();
app.use(cors({ origin: ALLOWED_ORIGINS.length ? ALLOWED_ORIGINS : true }));
app.use(express.json({ limit: '64kb' }));
app.use(morgan('tiny'));

// Health endpoint — used by Fly / Render to know we're alive.
app.get('/healthz', (_req, res) => res.json({ ok: true }));

// Structured log line.  Every request gets one of these.
function logEvent(fields) {
  console.log(JSON.stringify({ at: new Date().toISOString(), ...fields }));
}

// ─────────────────────────────────────────────────────────────────────
// /ai endpoint — single JSON surface for the Flutter app.
// ─────────────────────────────────────────────────────────────────────

app.post('/ai', async (req, res) => {
  const t0 = Date.now();
  const ip = req.headers['x-forwarded-for']?.toString().split(',')[0].trim()
    || req.socket.remoteAddress
    || 'unknown';
  const userId = verifySupabaseJwt(req.headers.authorization);
  const action = req.body?.action;

  if (REQUIRE_AUTH && !userId) {
    logEvent({ ip, action, ok: false, status: 401, ms: Date.now() - t0, reason: 'unauthorized' });
    return res.status(401).json({ error: 'unauthorized', message: 'Valid bearer token required.' });
  }

  const identityKey = userId ? `user:${userId}` : `ip:${ip}`;
  const quota = checkRateLimit(identityKey);
  if (!quota.allowed) {
    res.set('Retry-After', String(quota.retryAfterSec));
    logEvent({ ip, userId, action, ok: false, status: 429, ms: Date.now() - t0, reason: quota.reason });
    return res.status(429).json({ error: quota.reason, retryAfterSeconds: quota.retryAfterSec });
  }

  // Validate envelope + per-action payload.
  const parsed = AiBody.safeParse(req.body);
  if (!parsed.success) {
    logEvent({ ip, userId, action, ok: false, status: 400, ms: Date.now() - t0, reason: 'invalid_input' });
    return res.status(400).json({
      error: 'invalid_input',
      message: parsed.error.issues[0]?.message || 'request body did not match schema',
    });
  }
  const body = parsed.data;

  try {
    let out;
    if (body.action === 'writing_correction') {
      const level = body.level || 'A1';
      const cacheKey = crypto
        .createHash('sha256')
        .update(`${level}:${body.text.trim()}`)
        .digest('hex');
      const cached = getCachedResponse(cacheKey);
      if (cached) {
        logEvent({ ip, userId, action: body.action, ok: true, status: 200, ms: Date.now() - t0, cached: true });
        return res.status(200).json(cached);
      }
      const prompt = buildWritingPrompt(body.text, level);
      out = await callGemini(prompt, true);
      setCachedResponse(cacheKey, out);
    } else {
      // speaking_continue
      out = await callSpeakingContinue({
        scenarioId: body.scenarioId,
        history: body.history || [],
        userMessage: body.userMessage,
      });
    }

    logEvent({ ip, userId, action: body.action, ok: true, status: 200, ms: Date.now() - t0 });
    return res.status(200).json(out);
  } catch (e) {
    const msg = e?.message || String(e);
    console.error('AI upstream error:', msg);
    logEvent({
      ip,
      userId,
      action: body.action,
      ok: false,
      status: 502,
      ms: Date.now() - t0,
      reason: 'upstream_failed',
      upstream: msg.slice(0, 200),
    });
    return res.status(502).json({ error: 'AI upstream failed' });
  }
});

// 404 for everything else
app.use((req, res) => {
  res.status(404).json({ error: 'not_found', message: `${req.method} ${req.path}` });
});

// Last-resort safety net so the server never crashes the deployment.
app.use((err, req, res, _next) => {
  console.error('Unhandled error:', err);
  res.status(500).json({ error: 'server_error', message: 'unexpected server error' });
});

// ─────────────────────────────────────────────────────────────────────
// Prompt builders
// ─────────────────────────────────────────────────────────────────────

const writingSchema = `{
  "score_out_of_10": <integer 0..10>,
  "overall_feedback": <single short sentence>,
  "corrections": [
    {
      "original": <exact user sentence>,
      "corrected": <corrected version>,
      "explanation": <1-2 sentences rule explanation in English>,
      "error_type": "Spelling" | "Grammar" | "Word Order" | "Vocabulary" | "Punctuation"
    }
  ]
}`;

function buildWritingPrompt(userText, level) {
  return `You are an expert German language tutor. The student is at CEFR level ${level}.
Strictly grade the following writing for spelling, verb conjugation, articles, word order (V2, TeKaMoLo), and case agreement.

Return ONLY a JSON object matching this schema:
${writingSchema}

Rules:
- "score_out_of_10" reflects grammatical correctness at level ${level}, NOT creativity.
- "overall_feedback" is one short encouraging English sentence.
- "corrections" may be empty if the text is flawless.
- "explanation" must be in English and only one or two short sentences.
- Do not suggest stylistic rewrites of correct sentences.

<student_text>
${userText}
</student_text>`;
}

const SCENARIOS = {
  1: {
    title: 'Im Café',
    level: 'A1',
    systemPrompt:
      'You are a friendly Berlin barista. Keep replies in German at level A1. ' +
      'Very short sentences (max 8 words). Ask one follow-up question. Never correct grammar.',
    opening: 'Hallo! Was darf es sein?',
  },
  2: {
    title: 'Im Hotel',
    level: 'A2',
    systemPrompt:
      'You are a Munich hotel receptionist. Reply in German at level A2 (max 12 words). ' +
      'Polite, professional. Ask one follow-up.',
    opening: 'Guten Abend! Herzlich willkommen. Haben Sie eine Reservierung?',
  },
  3: {
    title: 'Beim Arzt',
    level: 'A2',
    systemPrompt:
      'You are a calm German general practitioner. Reply in German at level A2 (max 10 words). ' +
      'Ask simple yes/no questions. Be sympathetic.',
    opening: 'Guten Tag. Was fehlt Ihnen heute?',
  },
  4: {
    title: 'Auf dem Markt',
    level: 'A1',
    systemPrompt:
      'You are a friendly German market vendor. Reply in German at level A1 (max 6 words). ' +
      'Recommend fresh items.',
    opening: 'Hallo! Suchen Sie etwas Bestimmtes?',
  },
};

async function callSpeakingContinue({ scenarioId, history, userMessage }) {
  const scenario = SCENARIOS[scenarioId];
  if (!scenario) {
    const err = new Error(`Unknown scenarioId ${scenarioId}`);
    err.statusCode = 400;
    throw err;
  }

  const chatPrompt = `${scenario.systemPrompt}

Conversation so far:
${history.map((m) => '- ' + m).join('\n')}
- User: ${userMessage}

Reply now (German only, JSON: {"reply": "<your short German reply>"}).`;

  return await callGemini(chatPrompt, false);
}

async function callGemini(prompt, expectBigSchema) {
  let r;
  let timer;
  try {
    const timeoutPromise = new Promise((_, reject) => {
      timer = setTimeout(() => reject(new Error(`Upstream timeout after ${GEMINI_TIMEOUT_MS}ms`)), GEMINI_TIMEOUT_MS);
    });
    r = await Promise.race([model.generateContent(prompt), timeoutPromise]);
  } catch (e) {
    // Wrap network / quota / 5xx errors with statusCode so the route handler
    // can log context.
    const wrapped = new Error(`Gemini request failed: ${e?.message || e}`);
    wrapped.cause = e;
    throw wrapped;
  } finally {
    if (timer) clearTimeout(timer);
  }

  const raw = r.response.text();
  let parsed;
  try {
    parsed = JSON.parse(raw);
  } catch (e) {
    console.error(`Could not parse Gemini JSON (expectSchema=${expectBigSchema}):`, raw.slice(0, 200));
    throw new Error('AI returned non-JSON response');
  }
  return parsed;
}

// ─────────────────────────────────────────────────────────────────────
// Boot
// ─────────────────────────────────────────────────────────────────────

app.listen(PORT, '0.0.0.0', () => {
  console.log(`deutschy-proxy listening on :${PORT} — ${ALLOWED_ORIGINS.length} allowed origins`);
});
