"""Scalable curriculum audio sync using Google Cloud TTS.

Automatically discovers `assets/deutschy_content.json` and every
`assets/curriculum/level_*.json` file (A2, B1, future B2, etc.), compares
all unique German `audio_text` and vocabulary items against
`assets/audio/manifest.json`, and synthesizes only missing clips.

Features:
- Loads `GOOGLE_TTS_API_KEY` from env or `tools/content_pipeline/.env`.
- Deterministic SHA-1 voice assignment from `audio_config.json` (`voice_pool`).
- Skips any text that already has at least one valid MP3 clip on disk.
- Checkpoints `manifest.json` incrementally so interrupted runs resume cleanly.
- Supports `--dry-run`, `--level <Intro|A1|A2|B1|B2>`, and `--limit <N>`.
"""

from __future__ import annotations

import argparse
import base64
import hashlib
import json
import os
import sys
import time
from pathlib import Path
from typing import Any

import requests

SCRIPT_DIR = Path(__file__).resolve().parent
ROOT = SCRIPT_DIR.parent.parent
CONTENT_PATH = ROOT / "assets" / "deutschy_content.json"
CURRICULUM_DIR = ROOT / "assets" / "curriculum"
AUDIO_DIR = ROOT / "assets" / "audio"
MANIFEST_PATH = AUDIO_DIR / "manifest.json"
CONFIG_PATH = SCRIPT_DIR / "audio_config.json"
ENV_PATH = SCRIPT_DIR / ".env"

CHECKPOINT_EVERY = 25


def _load_env_key(key_name: str) -> str | None:
    val = os.environ.get(key_name)
    if val and val.strip():
        return val.strip()
    if ENV_PATH.exists():
        for raw_line in ENV_PATH.read_text(encoding="utf-8").splitlines():
            line = raw_line.strip()
            if not line or line.startswith("#") or "=" not in line:
                continue
            k, v = line.split("=", 1)
            if k.strip() == key_name and v.strip():
                return v.strip().strip('"').strip("'")
    return None


def _discover_content_files(explicit: list[str] | None) -> list[Path]:
    if explicit:
        return [Path(p) if Path(p).is_absolute() else ROOT / p for p in explicit]
    files: list[Path] = []
    if CONTENT_PATH.exists():
        files.append(CONTENT_PATH)
    if CURRICULUM_DIR.exists():
        files.extend(sorted(CURRICULUM_DIR.glob("level_*.json")))
    return files


def _voice_for_text(text: str, pool: list[str]) -> str:
    digest = int(hashlib.sha1(text.encode("utf-8")).hexdigest(), 16)
    return pool[digest % len(pool)]


def _collect_texts(
    files: list[Path],
    *,
    level_filter: str | None = None,
    include_words: bool = True,
) -> list[str]:
    texts: set[str] = set()
    level_norm = level_filter.strip().lower() if level_filter else None

    for fp in files:
        if not fp.exists():
            print(f"[warn] Missing file: {fp}")
            continue
        data = json.loads(fp.read_text(encoding="utf-8"))
        unit_level = {
            u["id"]: str(u.get("level") or "").strip().lower()
            for u in data.get("units", [])
        }
        lesson_level = {
            l["id"]: unit_level.get(l.get("unit_id"), str(l.get("level") or "").strip().lower())
            for l in data.get("lessons", [])
        }

        for ex in data.get("exercises", []):
            if level_norm and lesson_level.get(ex.get("lesson_id")) != level_norm:
                continue
            t = str(ex.get("audio_text") or "").strip()
            if t:
                texts.add(t)

        for lc in data.get("learn_cards", []):
            if level_norm and lesson_level.get(lc.get("lesson_id")) != level_norm:
                continue
            cp = str(lc.get("custom_prompt_de") or "").strip()
            if cp:
                texts.add(cp)
            dj = lc.get("data_json")
            if isinstance(dj, str):
                try:
                    dj = json.loads(dj)
                except (ValueError, TypeError):
                    dj = None
            if isinstance(dj, dict):
                for k in (
                    "chunk_de",
                    "example_sentence_de",
                    "sentence_de",
                    "example_de",
                    "anchor_word_de",
                ):
                    v = str(dj.get(k) or "").strip()
                    if v:
                        texts.add(v)
                examples = dj.get("examples")
                if isinstance(examples, list):
                    for item in examples:
                        if isinstance(item, dict):
                            v = str(item.get("de") or "").strip()
                            if v:
                                texts.add(v)

        if include_words:
            for w in data.get("words", []):
                w_lvl = str(w.get("level") or w.get("cefr_level") or "").strip().lower()
                if level_norm and w_lvl != level_norm:
                    continue
                lemma = str(w.get("lemma") or "").strip()
                art = str(w.get("gender") or "").strip()
                if lemma:
                    texts.add(lemma)
                    if art and not lemma.lower().startswith(f"{art.lower()} "):
                        texts.add(f"{art} {lemma}")

    return sorted(texts)


def _indexed_existing_texts(clips: dict[str, Any]) -> set[str]:
    existing: set[str] = set()
    for meta in clips.values():
        if not isinstance(meta, dict):
            continue
        text = str(meta.get("text") or "").strip()
        rel = str(meta.get("file") or "").strip()
        if text and rel and (AUDIO_DIR / rel).exists():
            existing.add(text)
    return existing


def _synth_google(
    session: requests.Session,
    api_key: str,
    voice_name: str,
    speaking_rate: float,
    text: str,
    tries: int = 5,
) -> bytes:
    body = {
        "input": {"text": text},
        "voice": {"languageCode": "-".join(voice_name.split("-")[:2]), "name": voice_name},
        "audioConfig": {"audioEncoding": "MP3", "speakingRate": speaking_rate},
    }
    last_err: Exception | None = None
    for attempt in range(tries):
        try:
            r = session.post(
                "https://texttospeech.googleapis.com/v1/text:synthesize",
                params={"key": api_key},
                json=body,
                timeout=30,
            )
            if r.status_code == 200:
                return base64.b64decode(r.json()["audioContent"])
            if r.status_code in (429, 500, 502, 503):
                wait = 2.0 * (attempt + 1)
                time.sleep(wait)
                last_err = RuntimeError(f"Google TTS {r.status_code}: {r.text[:200]}")
                continue
            raise RuntimeError(f"Google TTS {r.status_code}: {r.text[:200]}")
        except requests.RequestException as exc:
            last_err = exc
            time.sleep(2.0 * (attempt + 1))
    raise RuntimeError(f"Failed after {tries} attempts: {last_err}")


def _save_manifest(manifest: dict[str, Any]) -> None:
    tmp_path = MANIFEST_PATH.with_suffix(".json.tmp")
    tmp_path.write_text(
        json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )
    tmp_path.replace(MANIFEST_PATH)


def main() -> None:
    parser = argparse.ArgumentParser(description="Sync missing curriculum TTS audio.")
    parser.add_argument("--dry-run", action="store_true", help="Report missing clips only.")
    parser.add_argument("--level", type=str, default=None, help="Filter by CEFR level (Intro, A1, A2, B1, B2).")
    parser.add_argument("--limit", type=int, default=0, help="Max number of clips to generate (0 = all).")
    parser.add_argument("--exercises-only", action="store_true", help="Skip standalone words table entries.")
    parser.add_argument("--files", nargs="*", default=None, help="Explicit curriculum JSON paths.")
    args = parser.parse_args()

    cfg = json.loads(CONFIG_PATH.read_text(encoding="utf-8"))
    voice_pool: list[str] = list(cfg.get("voice_pool", ["f1", "m1"]))
    google_cfg: dict[str, Any] = cfg.get("google", {})
    google_voices: dict[str, str] = google_cfg.get("voices", {"f1": "de-DE-Neural2-G", "m1": "de-DE-Neural2-H"})
    speaking_rate: float = float(google_cfg.get("speaking_rate", 0.9))
    rpm: float = float(google_cfg.get("rpm", 120))
    delay_s = max(0.05, 60.0 / max(rpm, 1.0) * 0.25)

    files = _discover_content_files(args.files)
    manifest = (
        json.loads(MANIFEST_PATH.read_text(encoding="utf-8"))
        if MANIFEST_PATH.exists()
        else {"clips": {}}
    )
    clips: dict[str, Any] = manifest.setdefault("clips", {})
    existing_texts = _indexed_existing_texts(clips)

    all_texts = _collect_texts(
        files,
        level_filter=args.level,
        include_words=not args.exercises_only,
    )
    missing = [t for t in all_texts if t not in existing_texts]
    if args.limit and args.limit > 0:
        missing = missing[: args.limit]

    total_chars = sum(len(t) for t in missing)
    print(f"Files scanned: {[f.name for f in files]}")
    print(f"Level filter: {args.level or 'ALL'} | include_words={not args.exercises_only}")
    print(f"Unique texts: {len(all_texts)} | already covered: {len(all_texts) - len(missing)} | to generate: {len(missing)}")
    print(f"Total characters: {total_chars:,}")

    if args.dry_run or not missing:
        if args.dry_run:
            print("DRY RUN OK — no API calls made.")
        else:
            print("All texts already have audio on disk!")
        return

    api_key = _load_env_key("GOOGLE_TTS_API_KEY")
    if not api_key:
        print("Error: GOOGLE_TTS_API_KEY not found in environment or .env")
        sys.exit(1)

    session = requests.Session()
    done = 0
    failed = 0
    started = time.time()

    try:
        for idx, text in enumerate(missing, start=1):
            v_key = _voice_for_text(text, voice_pool)
            voice_name = google_voices[v_key]
            out_dir = AUDIO_DIR / v_key
            out_dir.mkdir(parents=True, exist_ok=True)
            h = hashlib.sha256(f"{v_key}|{text}".encode("utf-8")).hexdigest()[:16]
            rel_path = f"{v_key}/{h}.mp3"
            full_path = AUDIO_DIR / rel_path

            try:
                if full_path.exists() and full_path.stat().st_size > 0:
                    audio_bytes = full_path.read_bytes()
                else:
                    audio_bytes = _synth_google(session, api_key, voice_name, speaking_rate, text)
                    full_path.write_bytes(audio_bytes)
                    time.sleep(delay_s)

                clips[f"{v_key}|{text}"] = {
                    "file": rel_path,
                    "text": text,
                    "voice": v_key,
                    "provider": "google",
                    "voice_id": voice_name,
                    "bytes": len(audio_bytes),
                }
                done += 1
                if done % 25 == 0 or idx == len(missing):
                    elapsed = time.time() - started
                    print(f"[{done}/{len(missing)}] ({elapsed:.1f}s) latest [{v_key}]: {text[:60]}")
                if done % CHECKPOINT_EVERY == 0:
                    _save_manifest(manifest)
            except Exception as exc:
                failed += 1
                print(f"[fail {failed}] [{v_key}] {text[:60]} -> {exc}")
    finally:
        _save_manifest(manifest)

    print(f"Sync complete. Generated: {done}, Failed: {failed}. Total clips in manifest: {len(clips)}")
    if failed:
        sys.exit(2)


if __name__ == "__main__":
    main()
