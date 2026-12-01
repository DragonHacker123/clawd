# Keep-alive: start Clawd if he isn't running. Run every minute by the
# "ClawdKeepAlive" scheduled task (tools/install-keepalive.ps1). Does nothing if
# he's running, or if you chose Quit from his tray menu (the .quit-by-user marker).
# -AtLogon ignores that marker, so a reboot always brings him back.
param([switch]$AtLogon)
$root = Split-Path -Parent $PSScriptRoot
$exe = Join-Path $root 'node_modules\electron\dist\electron.exe'
$marker = Join-Path $root '.quit-by-user'
if ($AtLogon) { Remove-Item $marker -ErrorAction SilentlyContinue }
if (Test-Path $marker) { exit 0 }
$main = Get-CimInstance Win32_Process -Filter "Name='electron.exe'" | Where-Object { $_.ExecutablePath -eq $exe -and $_.CommandLine -notmatch '--type=' }
if ($main) { exit 0 }
if ($AtLogon) { Start-Sleep -Seconds 20 } # let the desktop settle first
Start-Process -FilePath $exe -ArgumentList "`"$root`"" -WorkingDirectory $root
$stamp = (Get-Date).ToString('s')
Add-Content -Path (Join-Path $root 'keepalive.log') -Value "$stamp started Clawd (he wasn't running)"
