# Sets up Windows Terminal + WSL (Ubuntu) to match the Ghostty setup.
# Run in PowerShell (not as admin):
#   irm https://raw.githubusercontent.com/gnart-gnart/dotfiles/main/windows/install.ps1 | iex
$ErrorActionPreference = 'Stop'
$Repo   = 'gnart-gnart/dotfiles'
$Distro = if ($env:DOTFILES_DISTRO) { $env:DOTFILES_DISTRO } else { 'Ubuntu' }
$Guid   = '{5d1c6f0e-7a3b-4e5c-9a52-d07f11e5a001}'

# 1. Maple Mono NF (per-user install, no admin needed)
$fontDir = Join-Path $env:LOCALAPPDATA 'Microsoft\Windows\Fonts'
if (-not (Test-Path (Join-Path $fontDir 'MapleMono-NF-Regular.ttf'))) {
  Write-Host 'Installing Maple Mono NF...'
  $tmp = Join-Path $env:TEMP 'maple-nf'
  Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
  New-Item -ItemType Directory -Path $tmp | Out-Null
  Invoke-WebRequest 'https://github.com/subframe7536/maple-font/releases/latest/download/MapleMono-NF.zip' -OutFile "$tmp\maple.zip"
  Expand-Archive "$tmp\maple.zip" "$tmp\x" -Force
  New-Item -ItemType Directory -Path $fontDir -Force | Out-Null
  $reg = 'HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Fonts'
  Get-ChildItem "$tmp\x" -Recurse -Filter 'MapleMono-NF-*.ttf' |
    Where-Object { $_.Name -match '^MapleMono-NF-(Regular|Bold|Italic|BoldItalic)\.ttf$' } |
    ForEach-Object {
      $dest = Join-Path $fontDir $_.Name
      Copy-Item $_.FullName $dest -Force
      New-ItemProperty -Path $reg -Name "$($_.BaseName) (TrueType)" -Value $dest -PropertyType String -Force | Out-Null
    }
  Remove-Item $tmp -Recurse -Force
} else { Write-Host 'Maple Mono NF already installed.' }

# 2. Windows Terminal settings: Everforest Dark Hard, Maple Mono NF, acrylic background
$paths = @(
  "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json",
  "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminalPreview_8wekyb3d8bbwe\LocalState\settings.json",
  "$env:LOCALAPPDATA\Microsoft\Windows Terminal\settings.json"
)
$settings = $paths | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $settings) {
  Write-Warning 'Windows Terminal not found. Install it from the Microsoft Store (or: winget install Microsoft.WindowsTerminal), launch it once, then re-run.'
} else {
  Copy-Item $settings "$settings.bak-$(Get-Date -Format yyyyMMddHHmmss)"
  # settings.json may contain // comment lines, which ConvertFrom-Json rejects.
  $raw  = (Get-Content $settings -Raw) -replace '(?m)^\s*//.*$', ''
  $json = $raw | ConvertFrom-Json

  $scheme = [pscustomobject][ordered]@{
    name='Everforest Dark Hard'
    background='#1E2326'; foreground='#D3C6AA'
    cursorColor='#E69875'; selectionBackground='#4C3743'
    black='#7A8478'; red='#E67E80'; green='#A7C080'; yellow='#DBBC7F'
    blue='#7FBBB3'; purple='#D699B6'; cyan='#83C092'; white='#F2EFDF'
    brightBlack='#A6B0A0'; brightRed='#F85552'; brightGreen='#8DA101'; brightYellow='#DFA000'
    brightBlue='#3A94C5'; brightPurple='#DF69BA'; brightCyan='#35A77C'; brightWhite='#FFFBEF'
  }
  $schemes = @($json.schemes | Where-Object { $_ -and $_.name -ne $scheme.name }) + $scheme
  $json | Add-Member -NotePropertyName schemes -NotePropertyValue $schemes -Force

  $defaults = [pscustomobject][ordered]@{
    colorScheme='Everforest Dark Hard'
    font=[pscustomobject]@{ face='Maple Mono NF'; size=14 }
    useAcrylic=$true
    opacity=85
    cursorShape='filledBox'
  }
  if (-not $json.profiles.PSObject.Properties['defaults']) {
    $json.profiles | Add-Member -NotePropertyName defaults -NotePropertyValue ([pscustomobject]@{}) -Force
  }
  foreach ($p in $defaults.PSObject.Properties) {
    $json.profiles.defaults | Add-Member -NotePropertyName $p.Name -NotePropertyValue $p.Value -Force
  }

  $profile = [pscustomobject][ordered]@{
    guid=$Guid; name="$Distro (dotfiles)"
    commandline="wsl.exe -d $Distro --cd ~"
    startingDirectory=$null; hidden=$false
  }
  $profile.PSObject.Properties.Remove('startingDirectory')
  $list = @($json.profiles.list | Where-Object { $_ -and $_.guid -ne $Guid }) + $profile
  $json.profiles | Add-Member -NotePropertyName list -NotePropertyValue $list -Force
  $json | Add-Member -NotePropertyName defaultProfile -NotePropertyValue $Guid -Force

  $json | ConvertTo-Json -Depth 32 | Set-Content $settings -Encoding UTF8
  Write-Host "Updated $settings (backup saved alongside)."
}

# 3. WSL distro + Linux-side dotfiles
$distros = (& wsl.exe -l -q 2>$null) -join "`n" -replace "`0", ''
if ($distros -notmatch "(?m)^$Distro\s*$") {
  Write-Host "Installing WSL $Distro. Finish the first-run user setup, then re-run this command."
  & wsl.exe --install -d $Distro
  return
}
Write-Host "Running the Linux installer inside $Distro (sudo password may be requested)..."
& wsl.exe -d $Distro -- bash -c "curl -fsSL https://raw.githubusercontent.com/$Repo/main/install.sh -o /tmp/dotfiles-install.sh && bash /tmp/dotfiles-install.sh"
Write-Host 'Done. Close and reopen Windows Terminal.'
