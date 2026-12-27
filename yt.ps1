function Get-YtFormat {
    param(
        [ValidateSet("audio", "video")]
        [string]$Mode,
        [string]$Preset
    )

    if ($Mode -eq "video") {
        $choice = $Preset
        if (-not $choice) {
            Write-Host "`nVideo Quality:" -ForegroundColor Cyan
            Write-Host "[0] Original / Best (Default - press Enter)"
            Write-Host "[1] 1080p"
            Write-Host "[2] 720p"
            Write-Host "[3] 480p"
            Write-Host "[4] 360p"
            Write-Host "[5] 144p (Lowest)"
            $choice = Read-Host "Quality (Default: 0)"
        }

        switch ($choice.ToLower()) {
            { $_ -in "1", "1080", "1080p" } { return "bv*[height<=1080]+ba/b[height<=1080]/b" }
            { $_ -in "2", "720",  "720p"  } { return "bv*[height<=720]+ba/b[height<=720]/b" }
            { $_ -in "3", "480",  "480p"  } { return "bv*[height<=480]+ba/b[height<=480]/b" }
            { $_ -in "4", "360",  "360p"  } { return "bv*[height<=360]+ba/b[height<=360]/b" }
            { $_ -in "5", "144",  "144p", "low" } { return "bv*[height<=144]+ba/b[height<=144]/b" }
            default { return "bv*+ba/b" }
        }
    } else {
        $choice = $Preset
        if (-not $choice) {
            Write-Host "`nAudio Quality:" -ForegroundColor Cyan
            Write-Host "[0] Original / Best (Default - press Enter)"
            Write-Host "[1] Medium (<=128 kbps)"
            Write-Host "[2] Low / Data-saver (<=64 kbps)"
            $choice = Read-Host "Quality (Default: 0)"
        }

        switch ($choice.ToLower()) {
            { $_ -in "1", "med", "medium", "128" } { return "ba[abr<=128]/ba" }
            { $_ -in "2", "low", "64", "144p"    } { return "ba[abr<=64]/wa/ba" }
            default { return "ba/b" }
        }
    }
}

function Resolve-MpvCommand {
    foreach ($name in @("mpv", "mpvnet")) {
        $cmd = Get-Command $name -ErrorAction SilentlyContinue
        if ($cmd -and $cmd.Source) {
            return $cmd.Source
        }
    }

    $candidates = @(
        "$env:LOCALAPPDATA\Microsoft\WinGet\Links\mpv.exe",
        "$env:LOCALAPPDATA\Microsoft\WinGet\Links\mpvnet.exe",
        "$env:ProgramFiles\mpv\mpv.exe",
        "$env:ProgramFiles(x86)\mpv\mpv.exe",
        "$env:LOCALAPPDATA\Programs\mpv.net\mpvnet.exe",
        "$env:ProgramFiles\mpv.net\mpvnet.exe"
    )

    foreach ($path in $candidates) {
        if ($path -and (Test-Path $path)) {
            return $path
        }
    }

    return $null
}

function Invoke-MpvPlayer {
    param(
        [Parameter(Mandatory = $true)]
        [string[]]$Arguments
    )

    $player = Resolve-MpvCommand
    if (-not $player) {
        Write-Host "Player (mpv / mpvnet) tidak ditemukan. Buka ulang PowerShell jika baru diinstal via winget, atau pastikan path instalasinya tersedia." -ForegroundColor Red
        return
    }

    & $player @Arguments
}

function yt {
    param(
        [Parameter(Position = 0, ValueFromRemainingArguments = $true)]
        [string[]]$QueryParts,
        [Alias("q")]
        [string]$Quality = "",
        [switch]$Playlists,
        [switch]$WatchLater,
        [ValidateSet("firefox", "edge", "chrome", "brave")]
        [string]$Browser = "firefox"
    )

    $plDir = "$env:USERPROFILE\Music\yt-playlists"
    if (-not (Test-Path $plDir)) { New-Item -ItemType Directory -Path $plDir -Force | Out-Null }

    $missing = @()
    if (-not (Get-Command "yt-dlp" -ErrorAction SilentlyContinue)) {
        $missing += "yt-dlp.yt-dlp"
    }
    if (-not (Resolve-MpvCommand)) {
        $missing += "mpv.net"
    }

    if ($missing.Count -gt 0) {
        Write-Host "Missing required tools: $($missing -join ', ')" -ForegroundColor Yellow
        if (Get-Command "winget" -ErrorAction SilentlyContinue) {
            $install = Read-Host "Install missing tools via winget now? [y/N]"
            if ($install -match '^(y|yes)$') {
                foreach ($pkg in $missing) {
                    winget install --id $pkg -e --accept-source-agreements --accept-package-agreements
                }
            }
        } else {
            Write-Host "winget not found. Please install yt-dlp and mpv manually." -ForegroundColor Red
        }
    }

    if ($Playlists) {
        $files = Get-ChildItem $plDir -Filter "*.m3u"
        if (-not $files) {
            Write-Host "No saved playlists yet. Search a track and choose [4] Save to playlist." -ForegroundColor Yellow
            return
        }
        for ($i = 0; $i -lt $files.Count; $i++) {
            $count = (Get-Content $files[$i].FullName | Where-Object { $_ -and -not $_.StartsWith("#") }).Count
            Write-Host ("[{0,2}] {1} ({2} tracks)" -f ($i + 1), $files[$i].BaseName, $count)
        }
        $pick = Read-Host "`nSelect playlist number (or q)"
        if ($pick -match '^\d+$' -and [int]$pick -ge 1 -and [int]$pick -le $files.Count) {
            $chosen  = $files[[int]$pick - 1].FullName
            $mode    = Read-Host "[1] Play order  [2] Shuffle loop (Default: 1)"
            $fmt     = Get-YtFormat -Mode "audio" -Preset $Quality
            $mpvArgs = @("--no-video", "--force-window=no", "--ytdl-format=$fmt")
            if ($mode -eq "2") { $mpvArgs += @("--shuffle", "--loop-playlist=inf") }
            $mpvArgs += $chosen
            Invoke-MpvPlayer -Arguments $mpvArgs
        }
        return
    }

    if ($WatchLater) {
        $fmt = Get-YtFormat -Mode "audio" -Preset $Quality
        Write-Host "Loading Watch Later via $Browser cookies..." -ForegroundColor DarkGray
        Invoke-MpvPlayer -Arguments @(
            "--no-video",
            "--force-window=no",
            "--ytdl-format=$fmt",
            "--ytdl-raw-options=cookies-from-browser=$Browser",
            "https://www.youtube.com/playlist?list=WL"
        )
        return
    }

    $Query = ($QueryParts -join ' ').Trim()
    if (-not $Query) { $Query = Read-Host "Search YouTube" }
    if (-not $Query) { return }

    Write-Host "Searching..." -ForegroundColor DarkGray
    $raw = yt-dlp --flat-playlist --no-warnings `
        --print "%(id)s`t%(duration_string)s`t%(channel)s`t%(title)s" `
        "ytsearch15:$Query"

    if (-not $raw) {
        Write-Host "No results found." -ForegroundColor Yellow
        return
    }

    $items = foreach ($line in $raw) {
        $parts = $line -split "`t", 4
        if ($parts.Count -eq 4) {
            [PSCustomObject]@{
                Id       = $parts[0]
                Duration = if ($parts[1]) { $parts[1] } else { "LIVE" }
                Channel  = $parts[2]
                Title    = $parts[3]
            }
        }
    }

    $selected = $null
    if (Get-Command fzf -ErrorAction SilentlyContinue) {
        $formatted = for ($i = 0; $i -lt $items.Count; $i++) {
            "$i`t[$($items[$i].Duration)] [$($items[$i].Id)] $($items[$i].Channel) - $($items[$i].Title)"
        }
        $choice = $formatted | fzf --delimiter="`t" --with-nth=2.. --reverse --height=55% --prompt="Select > "
        if ($choice) { $selected = $items[[int]($choice -split "`t", 2)[0]] }
    } else {
        for ($i = 0; $i -lt $items.Count; $i++) {
            $item = $items[$i]
            Write-Host ("[{0,2}] [{1}] [{2}] {3} - {4}" -f ($i + 1), $item.Duration, $item.Id, $item.Channel, $item.Title)
        }
        $pick = Read-Host "`nSelect number (1-$($items.Count)) or q"
        if ($pick -match '^\d+$' -and [int]$pick -ge 1 -and [int]$pick -le $items.Count) {
            $selected = $items[[int]$pick - 1]
        }
    }

    if (-not $selected) { return }
    $url = "https://www.youtube.com/watch?v=$($selected.Id)"

    Write-Host "`nSelected: $($selected.Title) [$($selected.Id)]" -ForegroundColor Cyan
    Write-Host "[1] Play audio"
    Write-Host "[2] Play audio (loop)"
    Write-Host "[3] Play video"
    Write-Host "[4] Save to local playlist"
    Write-Host "[5] Download audio"
    Write-Host "[6] Download video"
    Write-Host "[7] Copy URL to clipboard"

    $action = Read-Host "Action (Default: 1)"
    switch ($action) {
        "2" {
            $fmt = Get-YtFormat -Mode "audio" -Preset $Quality
            Invoke-MpvPlayer -Arguments @("--no-video", "--force-window=no", "--loop-file=inf", "--ytdl-format=$fmt", $url)
        }
        "3" {
            $fmt = Get-YtFormat -Mode "video" -Preset $Quality
            Invoke-MpvPlayer -Arguments @("--ytdl-format=$fmt", $url)
        }
        "4" {
            $plName = Read-Host "Playlist name (e.g. coding, chill)"
            if ($plName) {
                $plFile = Join-Path $plDir "$plName.m3u"
                if (-not (Test-Path $plFile)) { Set-Content $plFile "#EXTM3U" -Encoding UTF8 }
                Add-Content $plFile "#EXTINF:-1,$($selected.Title)`n$url" -Encoding UTF8
                Write-Host "Added to $plName.m3u" -ForegroundColor Green
            }
        }
        "5" {
            $fmt = Get-YtFormat -Mode "audio" -Preset $Quality
            yt-dlp -f $fmt -o "$env:USERPROFILE\Music\%(title)s [%(id)s].%(ext)s" $url
        }
        "6" {
            $fmt = Get-YtFormat -Mode "video" -Preset $Quality
            yt-dlp -f $fmt -o "$env:USERPROFILE\Videos\%(title)s [%(id)s].%(ext)s" $url
        }
        "7" {
            Set-Clipboard $url
            Write-Host "Copied: $url" -ForegroundColor Green
        }
        default {
            $fmt = Get-YtFormat -Mode "audio" -Preset $Quality
            Invoke-MpvPlayer -Arguments @("--no-video", "--force-window=no", "--ytdl-format=$fmt", $url)
        }
    }
}