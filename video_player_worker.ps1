
$videoFolder = Join-Path $PSScriptRoot "AMD Replay"
$vlcPath = "C:\Program Files\VideoLAN\VLC\vlc.exe"

$extensions = @(".mp4", ".mkv", ".avi", ".mov", ".wmv", ".webm")

# Find all the videos, including videos within subdirectories
$videos = @(Get-ChildItem -Path $videoFolder -File -Recurse |
    Where-Object { $extensions -contains $_.Extension.ToLower() })

Write-Host "Video folder: $videoFolder"
Write-Host "Videos found: $($videos.Count)"

$videos | ForEach-Object {
    Write-Host $_.FullName
}

if ($videos.Count -eq 0) {
    Write-Host "No videos found!"
    exit
}

# Create temporary playlist
$playlist = Join-Path $env:TEMP "random_playlist.m3u"
# Remove the full path from displaying and only show the filename
$m3u = foreach ($video in $videos) {
    "#EXTINF:-1,$($video.Name)"
    $video.FullName
}
$m3u | Set-Content -Path $playlist -Encoding UTF8

# Launch VLC
Start-Process -FilePath $vlcPath -ArgumentList @(
    "--fullscreen",
    "--random",
    "--loop",
    "--playlist-autostart",
    "`"$playlist`""
)
