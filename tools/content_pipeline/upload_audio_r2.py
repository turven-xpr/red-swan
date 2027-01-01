"""Parallel uploader for lesson TTS audio to Cloudflare R2.

Uploads local MP3 files from `assets/audio/{f1,m1,f2,m2}/` to R2 bucket
`german-audio` under `audio/<voice>/<hash>.mp3`, matching the path format
expected by `AudioPlaybackService` (`kAudioCdnBaseUrl + '/audio/...'`).

Reads credentials from environment or `tools/content_pipeline/.env`:
  ACCESS_KEY_ID
  SECRET_ACCESS_KEY
  S3_ENDPOINT_URL
  R2_BUCKET (optional, defaults to "german-audio")

Usage:
  python tools/content_pipeline/upload_audio_r2.py --dry-run
  python tools/content_pipeline/upload_audio_r2.py
"""

from __future__ import annotations

import argparse
import concurrent.futures
import os
import sys
import threading
from pathlib import Path

SCRIPT_DIR = Path(__file__).resolve().parent
ROOT = SCRIPT_DIR.parent.parent
AUDIO_DIR = ROOT / "assets" / "audio"
ENV_PATH = SCRIPT_DIR / ".env"

VOICE_DIRS = ("f1", "m1", "f2", "m2")
DEFAULT_BUCKET = "german-audio"
DEFAULT_WORKERS = 16


def _load_env(path: Path) -> None:
    if not path.exists():
        return
    for raw_line in path.read_text(encoding="utf-8").splitlines():
        line = raw_line.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue
        k, v = line.split("=", 1)
        k = k.strip()
        v = v.strip().strip('"').strip("'")
        if k and k not in os.environ:
            os.environ[k] = v


def _collect_local_mp3s() -> list[tuple[Path, str]]:
    items: list[tuple[Path, str]] = []
    for voice in VOICE_DIRS:
        vdir = AUDIO_DIR / voice
        if not vdir.exists():
            continue
        for mp3 in sorted(vdir.glob("*.mp3")):
            key = f"audio/{voice}/{mp3.name}"
            items.append((mp3, key))
    return items


def _list_existing_keys(s3_client, bucket: str, prefix: str = "audio/") -> set[str]:
    existing: set[str] = set()
    paginator = s3_client.get_paginator("list_objects_v2")
    for page in paginator.paginate(Bucket=bucket, Prefix=prefix):
        for obj in page.get("Contents", []):
            existing.add(obj["Key"])
    return existing


def main() -> None:
    parser = argparse.ArgumentParser(description="Upload lesson MP3s to Cloudflare R2.")
    parser.add_argument("--dry-run", action="store_true", help="List counts only without uploading.")
    parser.add_argument("--bucket", default=None, help=f"R2 bucket name (default: {DEFAULT_BUCKET}).")
    parser.add_argument("--workers", type=int, default=DEFAULT_WORKERS, help="Parallel upload threads.")
    parser.add_argument("--force", action="store_true", help="Re-upload even if key already exists.")
    args = parser.parse_args()

    _load_env(ENV_PATH)

    local_files = _collect_local_mp3s()
    total_mb = sum(p.stat().st_size for p, _ in local_files) / (1024 * 1024)
    bucket = args.bucket or os.environ.get("R2_BUCKET") or DEFAULT_BUCKET

    print(f"Local MP3 files: {len(local_files)} ({total_mb:.2f} MB)")
    print(f"Target bucket:   {bucket} (prefix: audio/)")

    if args.dry_run:
        print("DRY RUN OK — no network calls made.")
        return

    access_key = os.environ.get("ACCESS_KEY_ID") or os.environ.get("R2_ACCESS_KEY_ID")
    secret_key = os.environ.get("SECRET_ACCESS_KEY") or os.environ.get("R2_SECRET_ACCESS_KEY")
    endpoint = os.environ.get("S3_ENDPOINT_URL") or os.environ.get("R2_ENDPOINT_URL")

    if not (access_key and secret_key and endpoint):
        print("Error: Missing ACCESS_KEY_ID, SECRET_ACCESS_KEY, or S3_ENDPOINT_URL in .env")
        sys.exit(1)

    try:
        import boto3
        from botocore.config import Config
    except ImportError:
        print("Error: boto3 is not installed. Run: pip install boto3")
        sys.exit(1)

    s3 = boto3.client(
        "s3",
        endpoint_url=endpoint,
        aws_access_key_id=access_key,
        aws_secret_access_key=secret_key,
        region_name="auto",
        config=Config(max_pool_connections=max(args.workers * 2, 16)),
    )

    if args.force:
        todo = local_files
    else:
        print("Checking existing objects in R2...")
        existing = _list_existing_keys(s3, bucket, "audio/")
        todo = [(p, k) for p, k in local_files if k not in existing]
        print(f"Already in R2:   {len(existing)} | To upload: {len(todo)}")

    if not todo:
        print("Nothing to upload — R2 is already up to date!")
        return

    lock = threading.Lock()
    done = 0
    failed = 0

    def upload_one(item: tuple[Path, str]) -> tuple[bool, str, str | None]:
        path, key = item
        try:
            s3.upload_file(
                str(path),
                bucket,
                key,
                ExtraArgs={
                    "ContentType": "audio/mpeg",
                    "CacheControl": "public, max-age=31536000, immutable",
                },
            )
            return True, key, None
        except Exception as exc:
            return False, key, str(exc)

    with concurrent.futures.ThreadPoolExecutor(max_workers=args.workers) as pool:
        for ok, key, err in pool.map(upload_one, todo):
            with lock:
                if ok:
                    done += 1
                    if done % 100 == 0 or done == len(todo):
                        print(f"[{done}/{len(todo)}] uploaded {key}")
                else:
                    failed += 1
                    print(f"[fail {failed}] {key} -> {err}")

    print(f"Upload complete. Uploaded: {done}, Failed: {failed}")
    if failed:
        sys.exit(2)


if __name__ == "__main__":
    main()
