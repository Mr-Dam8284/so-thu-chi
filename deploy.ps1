# Dua ban moi cua So Thu Chi len GitHub (GitHub Pages tu dang lai).
# Dung GitHub CLI (gh) da dang nhap, KHONG can cai git.
# Chi gui cac file da thay doi, gom thanh 1 commit.
#
# Cach dung:
#   powershell -ExecutionPolicy Bypass -File .\deploy.ps1 -Message "Them tinh nang X"
#   powershell -ExecutionPolicy Bypass -File .\deploy.ps1 -DryRun   # chi xem file nao se gui
param(
  [string]$Message = "Cap nhat So Thu Chi",
  [string]$Repo = "Mr-Dam8284/so-thu-chi",
  [string]$Branch = "main",
  [switch]$DryRun
)
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$files = @('index.html', 'manifest.webmanifest', 'sw.js', 'HUONG-DAN.md', 'deploy.ps1') +
  (Get-ChildItem (Join-Path $root 'icons') -File | ForEach-Object { "icons/$($_.Name)" })
$tmp = Join-Path $env:TEMP 'sothuchi-deploy.json'
$utf8 = New-Object System.Text.UTF8Encoding $false

function Invoke-Gh([string]$Method, [string]$Path, $Body) {
  if ($null -ne $Body) {
    [IO.File]::WriteAllText($tmp, ($Body | ConvertTo-Json -Depth 10 -Compress), $utf8)
    $out = gh api -X $Method $Path --input $tmp
  } else {
    $out = gh api -X $Method $Path
  }
  if ($LASTEXITCODE -ne 0) { throw "gh api $Method $Path that bai" }
  return ($out -join "`n" | ConvertFrom-Json)
}
function Get-BlobSha([byte[]]$Bytes) {
  $hdr = [Text.Encoding]::ASCII.GetBytes("blob $($Bytes.Length)`0")
  $hash = [Security.Cryptography.SHA1]::Create().ComputeHash([byte[]]($hdr + $Bytes))
  return (($hash | ForEach-Object { $_.ToString('x2') }) -join '')
}

$headSha = (Invoke-Gh GET "repos/$Repo/git/ref/heads/$Branch" $null).object.sha
$baseTree = (Invoke-Gh GET "repos/$Repo/git/commits/$headSha" $null).tree.sha
$remote = @{}
(Invoke-Gh GET "repos/$Repo/git/trees/${baseTree}?recursive=1" $null).tree |
  Where-Object { $_.type -eq 'blob' } | ForEach-Object { $remote[$_.path] = $_.sha }

$changed = @()
foreach ($f in $files) {
  $bytes = [IO.File]::ReadAllBytes((Join-Path $root $f))
  if ($remote[$f] -ne (Get-BlobSha $bytes)) { $changed += $f }
}
if ($changed.Count -eq 0) { Write-Output "Khong co thay doi nao so voi GitHub."; return }
Write-Output "File se gui len ($($changed.Count)):"
$changed | ForEach-Object { Write-Output "  + $_" }
if ($DryRun) { Write-Output "(DryRun: chua gui gi)"; return }

$entries = @()
foreach ($f in $changed) {
  $bytes = [IO.File]::ReadAllBytes((Join-Path $root $f))
  $blob = Invoke-Gh POST "repos/$Repo/git/blobs" @{ content = [Convert]::ToBase64String($bytes); encoding = 'base64' }
  $entries += , @{ path = $f; mode = '100644'; type = 'blob'; sha = $blob.sha }
}
$tree = Invoke-Gh POST "repos/$Repo/git/trees" @{ base_tree = $baseTree; tree = $entries }
$commit = Invoke-Gh POST "repos/$Repo/git/commits" @{ message = $Message; tree = $tree.sha; parents = @($headSha) }
Invoke-Gh PATCH "repos/$Repo/git/refs/heads/$Branch" @{ sha = $commit.sha } | Out-Null
Remove-Item $tmp -ErrorAction SilentlyContinue
Write-Output "Da dua len GitHub: commit $($commit.sha.Substring(0,7))"
Write-Output "Trang web cap nhat sau 1-2 phut: https://mr-dam8284.github.io/so-thu-chi/"
