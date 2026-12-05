# ps-yt

Lightweight, zero-TUI YouTube search, streaming, and playlist manager for PowerShell powered by `yt-dlp` and `mpv`.

## Requirements

- **PowerShell 7+** (or Windows PowerShell 5.1)
- **[yt-dlp](https://github.com/yt-dlp/yt-dlp)** in `PATH`
- **[mpv](https://mpv.io/)** in `PATH`
- **[fzf](https://github.com/junegunn/fzf)** *(optional, for interactive fuzzy filtering)*

```powershell
winget install -e --id yt-dlp.yt-dlp
winget install -e --id mpv.net
winget install -e --id junegunn.fzf
```

## Installation

1. Clone this repository:
   ```powershell
   git clone https://github.com/yogawilanda/ps-yt.git
   ```
2. Source `yt.ps1` in your PowerShell `$PROFILE`:
   ```powershell
   Add-Content -Path $PROFILE -Value '. "D:\Projects\ps-yt\yt.ps1"'
   . $PROFILE
   ```

## Usage

```powershell
# Interactive search -> action menu -> quality selection
yt "nf happy"

# Skip quality prompt using -q / -Quality
yt "lofi hip hop" -q low      # Audio <= 64 kbps
yt "coding music" -q med      # Audio <= 128 kbps
yt "tech talk" -q 480p        # Video capped at 480p

# Play saved local .m3u playlists (stored in ~/Music/yt-playlists/)
yt -Playlists
yt -Playlists -q low

# Stream your YouTube Watch Later playlist via browser cookies
yt -WatchLater
yt -WatchLater -Browser edge
```

## Quality Tiers

Press `Enter` (or `0`) at any quality prompt to stream at original/best quality.

| Mode | Options |
| :--- | :--- |
| **Video** | `[0]` Original/Best, `[1]` 1080p, `[2]` 720p, `[3]` 480p, `[4]` 360p, `[5]` 144p |
| **Audio** | `[0]` Original/Best, `[1]` Medium (`<=128 kbps`), `[2]` Low (`<=64 kbps`) |

## Player Controls (`mpv`)

- `Space` — Pause / Resume
- `Left` / `Right` — Seek -5s / +5s
- `<` / `>` — Previous / Next track in playlist
- `9` / `0` — Volume down / up
- `q` — Stop playback and return to prompt
