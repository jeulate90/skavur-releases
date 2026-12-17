# Skavur installer for Windows - transactional: verify before replace
$ErrorActionPreference = "Stop"
$repo = "jeulate90/skavur-releases"
# Private distribution: set $env:SKAVUR_BASE_URL to an invite-bundle or
# Nordvaekst-hosted directory containing the binaries + SHA256SUMS.
# Checksum verification below is never skipped, whatever the source.
$base = if ($env:SKAVUR_BASE_URL) { $env:SKAVUR_BASE_URL } else { "https://github.com/$repo/releases/latest/download" }
$dest = "$env:USERPROFILE\bin"
New-Item -ItemType Directory -Force $dest | Out-Null
$tmp = Join-Path $env:TEMP ("skavur-" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Force $tmp | Out-Null
try {
  Invoke-WebRequest "$base/skavur-windows-amd64.exe" -OutFile "$tmp\skavur.exe"
  Invoke-WebRequest "$base/SHA256SUMS" -OutFile "$tmp\SHA256SUMS"
  $expected = (Select-String -Path "$tmp\SHA256SUMS" -Pattern "skavur-windows-amd64.exe").Line.Split(" ")[0]
  $actual = (Get-FileHash "$tmp\skavur.exe" -Algorithm SHA256).Hash.ToLower()
  if ($actual -ne $expected) { throw "SHA256 mismatch: $actual vs $expected - existing install untouched" }
  Write-Host "SHA256 verified"
  $candidateVersion = & "$tmp\skavur.exe" version
  if ($LASTEXITCODE -ne 0) { throw "candidate version check failed (exit $LASTEXITCODE) - existing install untouched" }
  Write-Host $candidateVersion
  if (Test-Path "$dest\skavur.exe") { Copy-Item "$dest\skavur.exe" "$dest\skavur.exe.bak" -Force }
  Move-Item "$tmp\skavur.exe" "$dest\skavur.exe.new" -Force
  Move-Item "$dest\skavur.exe.new" "$dest\skavur.exe" -Force
} finally {
  Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
}
$userPath = [Environment]::GetEnvironmentVariable("Path", "User")
if ($userPath -notlike "*$dest*") {
  [Environment]::SetEnvironmentVariable("Path", "$userPath;$dest", "User")
}
& "$dest\skavur.exe" version
Write-Host "Installed. Open a new PowerShell, then: skavur doctor"
