# Transcribe Video - Claude Code Skill

A Claude Code skill that transcribes online videos to text using `yt-dlp` + `whisper.cpp`. Fully local, no API keys, no cloud costs.

**Supports:** YouTube, TikTok, Instagram, Twitter/X, Facebook, Vimeo, and [1000+ other sites](https://github.com/yt-dlp/yt-dlp/blob/master/supportedsites.md).

## Quick Start

### 1. Install dependencies

```bash
brew install yt-dlp ffmpeg whisper-cpp
```

### 2. Download a Whisper model

```bash
mkdir -p ~/.claude/models
curl -L -o ~/.claude/models/ggml-large-v3-turbo.bin \
  https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-large-v3-turbo.bin
```

### 3. Install the skill

```bash
git clone https://github.com/tvr-ux/claude-transcribe-skill.git
cp -r claude-transcribe-skill/transcribe ~/.claude/skills/
chmod +x ~/.claude/skills/transcribe/scripts/transcribe.sh
```

### 4. Use it

In any Claude Code session, just paste a video URL and say "transcribe this" -- or invoke directly:

```
/transcribe https://youtube.com/watch?v=abc123
```

## How It Works

1. **Downloads audio** via `yt-dlp` (audio only, saves bandwidth)
2. **Converts** to 16kHz mono WAV (whisper.cpp requirement)
3. **Transcribes** via `whisper-server` (if running) or `whisper-cli` (fallback)
4. **Returns** clean text to stdout

## Configuration

| Variable | Default | Description |
|---|---|---|
| `WHISPER_MODEL` | `~/.claude/models/ggml-large-v3-turbo.bin` | Path to whisper.cpp model |
| `WHISPER_SERVER` | `http://127.0.0.1:8080` | Optional persistent whisper server URL |

## Performance

On Apple Silicon (M4), a 3.5-minute video transcribes in ~8 seconds.

## Optional: Persistent Whisper Server

For faster repeated transcriptions:

```bash
whisper-server -m ~/.claude/models/ggml-large-v3-turbo.bin --host 127.0.0.1 --port 8080
```

The script auto-detects and uses the server when available.

## Language Support

```bash
# Default: English
transcribe.sh "https://youtube.com/watch?v=abc"

# Specify language
transcribe.sh "https://tiktok.com/@user/video/123" "nl"

# Auto-detect
transcribe.sh "https://instagram.com/reel/abc" "auto"
```

Supports 99 languages via whisper.cpp.

## License

MIT
