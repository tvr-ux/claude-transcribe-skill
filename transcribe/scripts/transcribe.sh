#!/bin/bash
# Transcribe video from YouTube, TikTok, Instagram, or any yt-dlp supported URL
# Usage: transcribe.sh <url> [language]
# Language defaults to "en". Use "auto" for auto-detect, or ISO codes like "nl", "fr", "de"

set -euo pipefail

URL="${1:?Usage: transcribe.sh <url> [language]}"
LANG="${2:-en}"
WHISPER_SERVER="${WHISPER_SERVER:-http://127.0.0.1:8080}"
WHISPER_MODEL="${WHISPER_MODEL:-$HOME/.claude/models/ggml-large-v3-turbo.bin}"
WORK_DIR=$(mktemp -d)
OUTPUT_FILE="${WORK_DIR}/audio.wav"
TRANSCRIPT_FILE="${WORK_DIR}/transcript.txt"

cleanup() { rm -rf "$WORK_DIR"; }
trap cleanup EXIT

echo "--- Downloading audio from: $URL" >&2

# Download audio only, convert to 16kHz mono WAV (whisper.cpp requirement)
yt-dlp \
  --no-playlist \
  --extract-audio \
  --audio-format wav \
  --postprocessor-args "ffmpeg:-ar 16000 -ac 1" \
  --output "${WORK_DIR}/audio.%(ext)s" \
  --quiet --no-warnings \
  "$URL" 2>&2

# yt-dlp may output as .wav directly or via conversion
AUDIO_FILE=$(find "$WORK_DIR" -name "audio.*" -type f | head -1)
if [ -z "$AUDIO_FILE" ]; then
  echo "ERROR: Failed to download audio" >&2
  exit 1
fi

# Ensure it's proper WAV format for whisper
if [ "$AUDIO_FILE" != "$OUTPUT_FILE" ]; then
  ffmpeg -i "$AUDIO_FILE" -ar 16000 -ac 1 -y "$OUTPUT_FILE" -loglevel error 2>&2
fi

DURATION=$(ffprobe -v error -show_entries format=duration -of default=noprint_wrappers=1:nokey=1 "$OUTPUT_FILE" 2>/dev/null | cut -d. -f1)
echo "--- Audio duration: ${DURATION}s" >&2

# Try whisper server first (persistent, fast)
if curl -s --connect-timeout 2 "$WHISPER_SERVER/" >/dev/null 2>&1; then
  echo "--- Transcribing via whisper-server..." >&2
  RESULT=$(curl -s -X POST "$WHISPER_SERVER/inference" \
    -F "file=@$OUTPUT_FILE" \
    -F "response_format=json" 2>/dev/null)

  if [ -n "$RESULT" ]; then
    echo "$RESULT" | python3 -c "import sys,json; print(json.load(sys.stdin)['text'])" 2>/dev/null
    exit 0
  fi
  echo "--- Whisper server failed, falling back to whisper-cli..." >&2
fi

# Fallback: whisper-cli
echo "--- Transcribing with whisper-cli (lang: $LANG)..." >&2

WHISPER_ARGS=(-m "$WHISPER_MODEL" -f "$OUTPUT_FILE" --no-timestamps -otxt -of "${WORK_DIR}/transcript")

if [ "$LANG" = "auto" ]; then
  WHISPER_ARGS+=(--detect-language)
else
  WHISPER_ARGS+=(-l "$LANG")
fi

whisper-cli "${WHISPER_ARGS[@]}" 2>/dev/null

if [ -f "$TRANSCRIPT_FILE" ]; then
  cat "$TRANSCRIPT_FILE"
else
  echo "ERROR: Transcription failed — no output file created" >&2
  exit 1
fi
