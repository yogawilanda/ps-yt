# ps-yt

I prefer YouTube over Spotify. The problem? Opening a browser just to listen to music or a talk is ridiculous.

Chrome or any modern browser casually sits at **2 GB+ of RAM** doing nothing. This script runs straight in PowerShell and takes **1%–3% of 16 GB RAM (~160 MB – 480 MB)**—and zero GPU/tab bloat.



## Why bother with this?

- **Stupidly lightweight:** `yt-dlp`, `mpv`, and `fzf` combined are smaller than the default Windows Media Player or any Electron desktop app.
- **Skips ads, lol:** Streams the media feed directly—no pre-rolls, no mid-rolls, no sponsored overlays.
- **Audio-only by default:** No need to load a video window when you just want background audio. Just run `yt "your query"` and hit `Enter`.
- **Save bandwidth & RAM:** Pick lower video resolutions (down to `144p`) or low-bitrate audio (`<=64 kbps`) so it only pulls the raw media stream—none of YouTube's heavy web UI, comments, or trackers.
- **Search by keywords or URL:** Type keywords to pick from a terminal list (with fuzzy filtering via `fzf`), or pass a direct YouTube link.
- **Local playlists:** Save tracks into `.m3u` playlists (`~/Music/yt-playlists/`) and play them in order or shuffled on loop.
- **Zero distractions:** No algorithmic rabbit holes, no thumbnails begging for clicks—just a terminal prompt and your audio.
- **It's fucking free:** Open-source tools, no subscriptions, no accounts required. What more did you expect, dammit?!

## Resource Usage Comparison
Chrome without youtube already took 20% of your RAM (My RAM got consumed like 3GB of ram just to open my chrome, WITHOUT YT) and chrome always take RAM resource by percentage btw.
<img width="757" height="119" alt="image" src="https://github.com/user-attachments/assets/46bc3778-c3fa-4c59-9a9e-4a1cd81ddb02" />

My method, only took less than 100MB - 400MB, it's static regardless how many ram space you have so... yeah.
<img width="834" height="303" alt="image" src="https://github.com/user-attachments/assets/e6c8add4-5c21-43f5-a618-9d34e89aefbc" />

## Preview
Call the package, search, watch/listen mode, quality utility.
<img width="996" height="654" alt="{276B8E23-7A8A-4F3F-BCF1-BB416E3D74BA}" src="https://github.com/user-attachments/assets/9a186d9a-35d6-4956-afa3-089bb487bfdb" />

Playing Interface
<img width="1202" height="142" alt="Screenshot 2026-12-05 231900" src="https://github.com/user-attachments/assets/3ea94c8a-065a-458b-8279-602d7e95b6c9" />


## Requirements

- **PowerShell 7+** (or Windows PowerShell 5.1)
- **[yt-dlp](https://github.com/yt-dlp/yt-dlp)** in `PATH`
- **[mpv](https://mpv.io/)** in `PATH`
- **[fzf](https://github.com/junegunn/fzf)** *(optional, for arrow-key fuzzy search)*

```powershell
winget install -e --id yt-dlp.yt-dlp
winget install -e --id mpv.net
winget install -e --id junegunn.fzf
```

## Installation

1. Clone the repo:
   ```powershell
   git clone https://github.com/yogawilanda/ps-yt.git
   ```
2. Dot-source `yt.ps1` in your PowerShell `$PROFILE`:
   ```powershell
   Add-Content -Path $PROFILE -Value '. "D:\Projects\ps-yt\yt.ps1"'
   . $PROFILE
   ```

## Usage

```powershell
# Search by keywords -> pick track -> choose audio/video/playlist
yt "nf happy"

# Skip the quality prompt with -q / -Quality
yt "lofi hip hop" -q low      # Audio <= 64 kbps
yt "coding music" -q med      # Audio <= 128 kbps
yt "tech talk" -q 480p        # Video capped at 480p
yt "podcast" -q 144p          # Lowest video footprint

# Play saved local .m3u playlists
yt -Playlists
yt -Playlists -q low

# Stream your YouTube Watch Later list via browser cookies
yt -WatchLater
yt -WatchLater -Browser edge
```

## Quality Options

Press `Enter` (or `0`) at any prompt to play original/best quality without thinking about it.

| Mode | Tiers |
| :--- | :--- |
| **Video** | `[0]` Original/Best, `[1]` 1080p, `[2]` 720p, `[3]` 480p, `[4]` 360p, `[5]` 144p |
| **Audio** | `[0]` Original/Best, `[1]` Medium (`<=128 kbps`), `[2]` Low (`<=64 kbps`) |

## Terminal Player Hotkeys (`mpv`)

- `Space` — Pause / Resume
- `Left` / `Right` — Seek -5s / +5s
- `<` / `>` — Previous / Next track in playlist
- `9` / `0` — Volume down / up
- `q` — Quit back to PowerShell
