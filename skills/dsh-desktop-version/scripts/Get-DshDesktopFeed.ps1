<#
.SYNOPSIS
  查询 DeepSeek Harness（dsh）桌面端更新清单与安装包信息。

.DESCRIPTION
  读取 electron-builder 更新清单：
    https://download.deepseek.com/dsh-desk/feeds/<target>/<channel>[-mac].yml
  打印 version、安装包 URL、size、sha512(base64)、releaseDate、stagingPercentage。
  也可用 -Latest 打印官网固定 latest 安装包地址；用 -Download/-Verify 下载并校验 SHA-512。

.PARAMETER Target
  mac-arm64 | mac-x64 | win-x64

.PARAMETER Channel
  stable | develop | nightly，默认 stable。

.PARAMETER Latest
  不读 feed，改为打印官网固定 latest 安装包地址（macOS DMG / Windows EXE）。

.PARAMETER Download
  指定目录，下载清单指向的安装包到该目录。

.PARAMETER Verify
  与 -Download 搭配，用清单中的 sha512(base64) 校验下载文件；要求 FullLanguage（本脚本在普通 pwsh 会话可用）。
#>
[CmdletBinding(DefaultParameterSetName = 'Feed')]
param(
  [Parameter(ParameterSetName = 'Feed', Mandatory = $true)]
  [Parameter(ParameterSetName = 'Latest', Mandatory = $true)]
  [ValidateSet('mac-arm64', 'mac-x64', 'win-x64')]
  [string]$Target,

  [Parameter(ParameterSetName = 'Feed')]
  [ValidateSet('stable', 'develop', 'nightly')]
  [string]$Channel = 'stable',

  [Parameter(ParameterSetName = 'Latest', Mandatory = $true)]
  [switch]$Latest,

  [Parameter(ParameterSetName = 'Feed')]
  [string]$Download,

  [Parameter(ParameterSetName = 'Feed')]
  [switch]$Verify
)

$ErrorActionPreference = 'Stop'
$Origin = 'https://download.deepseek.com'

if ($Verify -and -not $Download) {
  throw '校验时请用 -Download 指定下载目录。'
}

function Get-FixedInstallerName([string]$t) {
  switch ($t) {
    'mac-arm64' { 'desktop/dsh-latest-macos-arm64.dmg' }
    'mac-x64'   { 'desktop/dsh-latest-macos-x64.dmg' }
    'win-x64'   { 'desktop/dsh-latest-windows-x64.exe' }
  }
}

if ($Latest) {
  $name = Get-FixedInstallerName $Target
  [pscustomobject]@{
    Kind = 'latest-installer'
    Target = $Target
    Url = "$Origin/$name"
  } | Format-List
  return
}

$suffix = if ($Target -like 'mac-*') { '-mac' } else { '' }
$url = "$Origin/dsh-desk/feeds/$Target/$Channel$suffix.yml"

$tmp = Join-Path ([System.IO.Path]::GetTempPath()) ("dsh-feed-" + [guid]::NewGuid().ToString('N') + ".yml")
try {
  try {
    Invoke-WebRequest -Uri $url -OutFile $tmp -UseBasicParsing -TimeoutSec 30
  } catch {
    [pscustomobject]@{
      Status = 'ERROR'
      Target = $Target
      Channel = $Channel
      Feed = $url
      Error = $_.Exception.Message
    } | Format-List
    return
  }

  $text = Get-Content -LiteralPath $tmp -Raw -Encoding utf8
  $version = [regex]::Match($text, '(?m)^version:\s*(\S+)').Groups[1].Value
  $release = [regex]::Match($text, "(?m)^releaseDate:\s*'?([^'\r\n]+)'?").Groups[1].Value
  $staging = [regex]::Match($text, '(?m)^stagingPercentage:\s*(\d+)').Groups[1].Value
  $size    = [regex]::Match($text, '(?m)^\s*size:\s*(\d+)').Groups[1].Value
  $sha     = [regex]::Match($text, '(?m)^\s*sha512:\s*(?:>-?\s+)?["'']?([A-Za-z0-9+/=]+)').Groups[1].Value
  $pkgUrl  = [regex]::Match($text, '(?m)^\s*(?:-\s+)?url:\s*(?:>-?\s+)?["'']?(https://[^\s"'']+)').Groups[1].Value
  $feedOrigin = [regex]::Match($text, '(?m)^#\s*dsh-feed-origin:\s*(\S+)').Groups[1].Value

  $result = [ordered]@{
    Target          = $Target
    Channel         = $Channel
    Feed            = $url
    FeedOrigin      = if ($feedOrigin) { $feedOrigin } else { '(none)' }
    Version         = if ($version) { $version } else { '待查' }
    Url             = if ($pkgUrl) { $pkgUrl } else { '待查' }
    Size            = if ($size) { $size } else { '待查' }
    Sha512          = if ($sha) { $sha } else { '待查' }
    ReleaseDate     = if ($release) { $release } else { '待查' }
    StagingPercent  = if ($staging) { $staging } else { '(default)' }
  }

  if ($Download) {
    if (-not $pkgUrl -or ([uri]$pkgUrl).Host -ne ([uri]$Origin).Host) {
      throw '未从清单读到有效的官方安装包地址。'
    }
    if ($Verify -and -not $sha) { throw '更新清单缺少 SHA-512 校验值。' }
    if (-not (Test-Path -LiteralPath $Download)) { New-Item -ItemType Directory -Force -Path $Download | Out-Null }
    $fileName = [System.IO.Path]::GetFileName(([uri]$pkgUrl).AbsolutePath)
    $out = Join-Path $Download $fileName
    if (Test-Path -LiteralPath $out) { throw "目标文件已存在，请选择其他下载目录：$out" }
    $partial = Join-Path $Download ([IO.Path]::GetRandomFileName())
    try {
      Invoke-WebRequest -Uri $pkgUrl -OutFile $partial -UseBasicParsing -TimeoutSec 600
      if ($Verify) {
        $hex = (Get-FileHash -Algorithm SHA512 -LiteralPath $partial).Hash
        $bytes = New-Object byte[] ($hex.Length / 2)
        for ($i = 0; $i -lt $bytes.Length; $i++) {
          $bytes[$i] = [Convert]::ToByte($hex.Substring($i * 2, 2), 16)
        }
        $actual = [Convert]::ToBase64String($bytes)
        if ($actual -cne $sha) { throw 'SHA-512 校验失败，下载已取消。' }
        $result['Sha512Actual'] = $actual
        $result['Sha512Match'] = $true
      }
      Move-Item -LiteralPath $partial -Destination $out
      $result['DownloadedTo'] = $out
    } finally {
      if (Test-Path -LiteralPath $partial) { Remove-Item -LiteralPath $partial }
    }
  }

  [pscustomobject]$result | Format-List
}
finally {
  Remove-Item -LiteralPath $tmp -ErrorAction SilentlyContinue
}
