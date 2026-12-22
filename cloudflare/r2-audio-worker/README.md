# Deutschy R2 Audio Worker

This Cloudflare Worker automatically lists all MP3 files and matching captions in your `german-audio` R2 bucket so the Flutter app discovers new tracks without any app update.

## Option A: Deploy from the Cloudflare Dashboard (2 minutes)
1. Go to **Cloudflare Dashboard → Workers & Pages → Create → Create Worker**.
2. Name it (e.g. `deutschy-r2-audio`) and click **Deploy**.
3. Click **Edit code**, replace the contents with `worker.js`, and click **Deploy**.
4. Go to the Worker's **Settings → Bindings → Add → R2 bucket**:
   - **Variable name**: `GERMAN_AUDIO`
   - **R2 bucket**: `german-audio`
5. Copy your Worker URL (e.g. `https://deutschy-r2-audio.<your-subdomain>.workers.dev`).

## Option B: Deploy via CLI
```bash
npm install -g wrangler
wrangler login
wrangler deploy
```

## File naming in your `german-audio` R2 bucket
Upload each 1-minute MP3 and its matching caption file with the **same base name**, for example:
- `story_01.mp3`
- `story_01.json` (or `.vtt` / `.srt`)

### Example `story_01.json`
```json
{
  "title": "Ein Morgen in Berlin",
  "level": "A1",
  "durationSec": 60,
  "captions": [
    {
      "startMs": 0,
      "endMs": 4500,
      "speaker": "Anna",
      "de": "Guten Morgen! Hast du heute gut geschlafen?",
      "translations": {
        "en": "Good morning! Did you sleep well today?",
        "ar": "صباح الخير! هل نمت جيداً اليوم؟",
        "fr": "Bonjour ! As-tu bien dormi aujourd'hui ?"
      }
    }
  ]
}
```
*(You can also upload a plain JSON array `[ { "startMs": ..., "endMs": ..., "de": ..., "translations": ... } ]`.)*

## Link to the Flutter app
Pass the Worker URL at build/run time:
```bash
flutter run --dart-define=LISTENING_API_URL=https://deutschy-r2-audio.<your-subdomain>.workers.dev
```
Or set `defaultValue` for `kListeningApiUrl` in `lib/src/core/config/app_config.dart`.
