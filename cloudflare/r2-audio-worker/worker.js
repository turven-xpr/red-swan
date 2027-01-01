/**
 * Cloudflare Worker that exposes the `german-audio` R2 bucket to Deutschy.
 *
 * Endpoints:
 *   GET /tracks       -> Lists all .mp3 files in R2 (excluding books/) paired with captions
 *   GET /books        -> Lists all books under books/ paired with .json, .mp3, and .srt
 *   GET /file/<key>   -> Streams an audio, book, or caption file from R2 (Range + CORS)
 *
 * Required R2 binding in Cloudflare Dashboard / wrangler.toml:
 *   Binding name: GERMAN_AUDIO
 *   Bucket name:  german-audio
 */

const CORS_HEADERS = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'GET, HEAD, OPTIONS',
  'Access-Control-Allow-Headers': 'Content-Type, Range',
  'Access-Control-Expose-Headers': 'Content-Length, Content-Range, Accept-Ranges',
};

export default {
  async fetch(request, env) {
    if (request.method === 'OPTIONS') {
      return new Response(null, { status: 204, headers: CORS_HEADERS });
    }

    if (request.method !== 'GET' && request.method !== 'HEAD') {
      return jsonResponse({ error: 'Method not allowed' }, 405);
    }

    if (!env.GERMAN_AUDIO) {
      return jsonResponse(
        { error: 'R2 binding GERMAN_AUDIO is not configured on this Worker.' },
        500,
      );
    }

    const url = new URL(request.url);
    const path = url.pathname.replace(/\/+$/, '') || '/';

    if (path === '/' || path === '/tracks') {
      return handleListTracks(request, url, env);
    }

    if (path === '/books') {
      return handleListBooks(request, url, env);
    }

    if (path.startsWith('/file/')) {
      const key = decodeURIComponent(path.slice('/file/'.length));
      if (!key) {
        return jsonResponse({ error: 'Missing file key' }, 400);
      }
      return handleGetFile(request, env, key);
    }

    return jsonResponse({ error: 'Not found' }, 404);
  },
};

async function handleListTracks(request, url, env) {
  const prefix = url.searchParams.get('prefix') || '';
  const objects = [];
  let cursor;

  do {
    const listed = await env.GERMAN_AUDIO.list({
      prefix: prefix || undefined,
      cursor,
    });
    objects.push(...listed.objects);
    cursor = listed.truncated ? listed.cursor : undefined;
  } while (cursor);

  const byKey = new Map(objects.map((o) => [o.key, o]));
  const baseOrigin = (env.PUBLIC_BASE_URL || url.origin).replace(/\/+$/, '');

  const tracks = [];
  for (const obj of objects) {
    const lowerKey = obj.key.toLowerCase();
    if (lowerKey.startsWith('books/') || lowerKey.startsWith('audio/')) continue;
    if (!/\.(mp3|m4a|ogg|wav)$/i.test(obj.key)) continue;

    const baseKey = obj.key.replace(/\.[^.]+$/, '');
    const captionKey = findCaptionKey(baseKey, byKey);

    const fileUrl = (key) =>
      env.PUBLIC_BASE_URL
        ? `${baseOrigin}/${encodePath(key)}`
        : `${baseOrigin}/file/${encodePath(key)}`;

    tracks.push({
      id: baseKey,
      title: formatTitle(baseKey),
      audioKey: obj.key,
      audioUrl: fileUrl(obj.key),
      captionsKey: captionKey,
      captionsUrl: captionKey ? fileUrl(captionKey) : null,
      size: obj.size,
      uploaded: obj.uploaded ? obj.uploaded.toISOString() : null,
    });
  }

  tracks.sort((a, b) => a.id.localeCompare(b.id));

  return jsonResponse({ tracks });
}

async function handleListBooks(request, url, env) {
  const prefix = url.searchParams.get('prefix') || 'books/';
  const objects = [];
  let cursor;

  do {
    const listed = await env.GERMAN_AUDIO.list({ prefix, cursor });
    objects.push(...listed.objects);
    cursor = listed.truncated ? listed.cursor : undefined;
  } while (cursor);

  const byKey = new Map(objects.map((o) => [o.key, o]));
  const baseOrigin = (env.PUBLIC_BASE_URL || url.origin).replace(/\/+$/, '');
  const fileUrl = (key) =>
    env.PUBLIC_BASE_URL
      ? `${baseOrigin}/${encodePath(key)}`
      : `${baseOrigin}/file/${encodePath(key)}`;

  // Group files under books/ by base key (filename without extension)
  const baseKeys = new Set();
  for (const obj of objects) {
    if (!/\.(json|mp3|m4a|ogg|wav|srt|vtt|jpg|jpeg|webp|png)$/i.test(obj.key)) continue;
    baseKeys.add(obj.key.replace(/\.[^.]+$/, ''));
  }

  const books = [];
  for (const baseKey of baseKeys) {
    const jsonKey = byKey.has(`${baseKey}.json`) ? `${baseKey}.json` : null;
    if (!jsonKey) continue; // Only include entries that have a book JSON

    const audioKey = findFirstMatch(baseKey, byKey, ['.mp3', '.m4a', '.ogg', '.wav']);
    const srtKey = findFirstMatch(baseKey, byKey, ['.srt', '.vtt']);
    const coverKey = findFirstMatch(baseKey, byKey, ['.webp', '.jpg', '.jpeg', '.png']);
    const jsonObj = byKey.get(jsonKey);
    const audioObj = audioKey ? byKey.get(audioKey) : null;

    books.push({
      id: baseKey,
      title: formatTitle(baseKey),
      level: extractLevel(baseKey),
      jsonKey,
      jsonUrl: fileUrl(jsonKey),
      audioKey,
      audioUrl: audioKey ? fileUrl(audioKey) : null,
      srtKey,
      srtUrl: srtKey ? fileUrl(srtKey) : null,
      coverKey,
      coverUrl: coverKey ? fileUrl(coverKey) : null,
      size: audioObj ? audioObj.size : jsonObj?.size ?? 0,
      uploaded: jsonObj?.uploaded ? jsonObj.uploaded.toISOString() : null,
    });
  }

  books.sort((a, b) => a.id.localeCompare(b.id));
  return jsonResponse({ books });
}

function findFirstMatch(baseKey, byKey, exts) {
  for (const ext of exts) {
    const candidate = `${baseKey}${ext}`;
    if (byKey.has(candidate)) return candidate;
  }
  return null;
}

function extractLevel(baseKey) {
  const match = baseKey.match(/\b(A0|A1|A2|B1|B2|C1|C2)\b/i);
  if (match) return match[1].toUpperCase();
  return 'A1';
}

function findCaptionKey(baseKey, byKey) {
  for (const ext of ['.json', '.vtt', '.srt']) {
    const candidate = `${baseKey}${ext}`;
    if (byKey.has(candidate)) return candidate;
  }
  return null;
}

async function handleGetFile(request, env, key) {
  const rangeHeader = request.headers.get('Range');
  const object = await env.GERMAN_AUDIO.get(
    key,
    rangeHeader ? { range: request.headers } : undefined,
  );

  if (!object) {
    return jsonResponse({ error: `Object not found: ${key}` }, 404);
  }

  const headers = new Headers(CORS_HEADERS);
  object.writeHttpMetadata(headers);
  headers.set('etag', object.httpEtag);
  headers.set('Accept-Ranges', 'bytes');

  if (!headers.get('Content-Type')) {
    headers.set('Content-Type', guessContentType(key));
  }
  if (!headers.get('Cache-Control')) {
    headers.set(
      'Cache-Control',
      key.endsWith('.json') ? 'public, max-age=300' : 'public, max-age=86400',
    );
  }

  if (rangeHeader && object.range) {
    const { offset, length } = object.range;
    const end = offset + length - 1;
    headers.set('Content-Range', `bytes ${offset}-${end}/${object.size}`);
    headers.set('Content-Length', String(length));
    return new Response(request.method === 'HEAD' ? null : object.body, {
      status: 206,
      headers,
    });
  }

  headers.set('Content-Length', String(object.size));
  return new Response(request.method === 'HEAD' ? null : object.body, {
    status: 200,
    headers,
  });
}

function formatTitle(baseKey) {
  const filename = baseKey.split('/').pop() || baseKey;
  return filename
    .replace(/[_-]+/g, ' ')
    .replace(/\b\w/g, (c) => c.toUpperCase())
    .trim();
}

function encodePath(key) {
  return key
    .split('/')
    .map((segment) => encodeURIComponent(segment))
    .join('/');
}

function guessContentType(key) {
  const lower = key.toLowerCase();
  if (lower.endsWith('.mp3')) return 'audio/mpeg';
  if (lower.endsWith('.m4a')) return 'audio/mp4';
  if (lower.endsWith('.ogg')) return 'audio/ogg';
  if (lower.endsWith('.wav')) return 'audio/wav';
  if (lower.endsWith('.json')) return 'application/json; charset=utf-8';
  if (lower.endsWith('.vtt')) return 'text/vtt; charset=utf-8';
  if (lower.endsWith('.srt')) return 'text/plain; charset=utf-8';
  if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) return 'image/jpeg';
  if (lower.endsWith('.webp')) return 'image/webp';
  if (lower.endsWith('.png')) return 'image/png';
  return 'application/octet-stream';
}

function jsonResponse(data, status = 200) {
  return new Response(JSON.stringify(data), {
    status,
    headers: {
      ...CORS_HEADERS,
      'Content-Type': 'application/json; charset=utf-8',
      'Cache-Control': 'no-store',
    },
  });
}
