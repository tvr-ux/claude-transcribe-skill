---
name: transcribe
description: Use when the user shares a YouTube, TikTok, Instagram, or other video URL and wants the content transcribed to text. Also use when the user says 'transcribe this', 'what does this video say', or sends a video link for analysis or discussion.
---

# Transcribe Video

Extracts speech from online videos (YouTube, TikTok, Instagram, Twitter/X, and 1000+ other platforms) and returns the full text transcript. Fully local -- no API keys, no cloud costs.

## Prerequisites

Install these via Homebrew (macOS) or your package manager:

```bash
brew install yt-dlp ffmpeg whisper-cpp
```

You also need a Whisper model. Download one:

```bash
# Recommended: large-v3-turbo (best speed/quality tradeoff)
mkdir -p ~/.claude/models
curl -L -o ~/.claude/models/ggml-large-v3-turbo.bin \
  https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-large-v3-turbo.bin

# Alternative: medium (smaller, faster, slightly less accurate)
curl -L -o ~/.claude/models/ggml-medium.bin \
  https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-medium.bin
```

## Installation

Copy the `transcribe` folder into your Claude Code skills directory:

```bash
cp -r transcribe ~/.claude/skills/
chmod +x ~/.claude/skills/transcribe/scripts/transcribe.sh
```

## Usage

Run the transcription script via Bash:

```bash
~/.claude/skills/transcribe/scripts/transcribe.sh "<url>" [language]
```

- **url** (required): Any video URL supported by yt-dlp
- **language** (optional): ISO code (`en`, `nl`, `fr`, `de`) or `auto` for detection. Defaults to `en`.

Transcript is printed to stdout. Temp files are cleaned up automatically.

## How It Works

1. Downloads audio via `yt-dlp` (no video, saves bandwidth)
2. Converts to 16kHz mono WAV (whisper.cpp requirement)
3. Tries `whisper-server` first (if running on localhost:8080 -- fastest path)
4. Falls back to `whisper-cli` with the configured model
5. Outputs clean text transcript to stdout

## Environment Variables

| Variable | Default | Description |
|---|---|---|
| `WHISPER_MODEL` | `~/.claude/models/ggml-large-v3-turbo.bin` | Path to whisper.cpp model file |
| `WHISPER_SERVER` | `http://127.0.0.1:8080` | Whisper server URL (optional, for faster transcription) |

## Examples

```bash
# English YouTube video
~/.claude/skills/transcribe/scripts/transcribe.sh "https://youtube.com/watch?v=abc123"

# Dutch TikTok
~/.claude/skills/transcribe/scripts/transcribe.sh "https://tiktok.com/@user/video/123" "nl"

# Auto-detect language
~/.claude/skills/transcribe/scripts/transcribe.sh "https://instagram.com/reel/abc" "auto"

# Use a different model
WHISPER_MODEL=~/.claude/models/ggml-medium.bin \
  ~/.claude/skills/transcribe/scripts/transcribe.sh "https://youtube.com/watch?v=xyz"
```

## Supported Platforms

YouTube, TikTok, Instagram (reels/posts), Twitter/X, Facebook, Vimeo, and 1000+ other sites via yt-dlp.

## Performance

On Apple Silicon (M4), a 3.5-minute video transcribes in ~8 seconds using `whisper-cli` with the medium model. The `whisper-server` path is even faster since the model stays loaded in memory.

## Troubleshooting

- **Age-restricted videos**: Add `--cookies-from-browser safari` (or `chrome`) to the yt-dlp call in the script.
- **Private/login-required**: Not supported without auth config in yt-dlp.
- **Very long videos (>1hr)**: Works fine but takes longer. Use `run_in_background` in Claude Code.
- **whisper-cli not found**: Make sure `whisper-cpp` is installed (`brew install whisper-cpp`).
- **Model not found**: Download a model to the path specified in `WHISPER_MODEL`.

## Optional: Persistent Whisper Server

For faster repeated transcriptions, run a persistent whisper server:

```bash
whisper-server -m ~/.claude/models/ggml-large-v3-turbo.bin --host 127.0.0.1 --port 8080
```

The script automatically detects and uses the server when available, falling back to `whisper-cli` otherwise.
