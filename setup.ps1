#Requires -Version 5.1
<#
.SYNOPSIS
    Dev environment setup script for Windows.
.DESCRIPTION
    Full mode: checks and installs Node.js, Python 3.12, OfficeCLI, OpenCode, OpenWork,
    then installs department skills. Uses winget -> choco -> direct download fallback chain.
    Skill-only mode (-SkillOnly): skips tooling, only installs department skills via npx.
.NOTES
    First run (if script is blocked by policy or OneDrive Zone-Identifier):
      powershell -NoProfile -ExecutionPolicy Bypass -File .\setup.ps1 -CheckOnly
    The script unblocks itself and sets execution policy on first run -- subsequent calls work directly:
      .\setup.ps1 -Department phong-cntt
      .\setup.ps1 -SkillOnly -Department phong-cntt
      .\setup.ps1 -CheckOnly
#>

param(
    # Which department's skills to install. Omit for an interactive picker; tooling installs regardless.
    [string]$Department,
    # Dir where a previous cloud-sync left ALL skills. When set, removes other departments' phong-* there. Find it in the pilot: npx skills list --agent opencode --global
    [string]$CleanSkillsDir,
    # Preview cleanup deletions without removing anything.
    [switch]$DryRun,
    # Skip tooling installation (Node, Python, OfficeCLI, OpenCode, OpenWork). Only install department skills.
    [switch]$SkillOnly,
    # Detect OS, package managers, tools, network -- report and exit. No installs, no elevation.
    [switch]$CheckOnly
)

$ErrorActionPreference = "Continue"

# --- Auto-elevate to admin (skip in SkillOnly/CheckOnly mode -- no system installs needed) ---
if (-not $SkillOnly -and -not $CheckOnly -and -not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "[*] Requesting admin privileges..." -ForegroundColor Yellow
    $fwd = "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`""
    if ($Department)     { $fwd += " -Department `"$Department`"" }
    if ($CleanSkillsDir) { $fwd += " -CleanSkillsDir `"$CleanSkillsDir`"" }
    if ($DryRun)         { $fwd += " -DryRun" }
    if ($SkillOnly)      { $fwd += " -SkillOnly" }
    if ($CheckOnly)      { $fwd += " -CheckOnly" }
    Start-Process powershell -Verb RunAs -ArgumentList $fwd
    exit
}

# ==========================================
# Tooling installation -- skipped in SkillOnly mode
# ==========================================

# --- Helper: Check command exists ---
function Test-CommandExists {
    param([string]$Command)
    $null -ne (Get-Command $Command -ErrorAction SilentlyContinue)
}

# --- Helper: OpenWork present in any uninstall registry hive ---
function Test-OpenWorkInstalled {
    $null -ne (Get-ItemProperty @(
        "HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*",
        "HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*",
        "HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*"
    ) -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName -like "*OpenWork*" })
}

# --- Helper: MS Word desktop available as COM object (needed to read legacy .doc) ---
# COM startup is slow/flaky on first launch (Word "configuring" state, WPS shims,
# anti-virus scanning), so retry a few times before declaring it missing.
function Test-WordCom {
    for ($attempt = 1; $attempt -le 3; $attempt++) {
        try {
            $w = New-Object -ComObject Word.Application
            $w.Quit()
            [void][System.Runtime.InteropServices.Marshal]::ReleaseComObject($w)
            return $true
        } catch {
            Start-Sleep -Seconds 2
        }
    }
    return $false
}

# --- CheckOnly mode: report what this machine has, then exit ---
if ($CheckOnly) {
    Write-Host "`n[CHECK] Environment report:" -ForegroundColor Cyan
    Write-Host "  [i] OS: $([System.Environment]::OSVersion.VersionString) | $env:PROCESSOR_ARCHITECTURE"
    foreach ($tool in @("winget","choco","git","node","npm","python","pip","pandoc","tesseract","officecli","opencode")) {
        Write-Host ("  [{0}] {1}" -f $(if (Test-CommandExists $tool) { "OK " } else { "-- " }), $tool)
    }
    Write-Host "  [i] OpenWork: $(if (Test-OpenWorkInstalled) { 'installed' } else { 'not installed' })"
    Write-Host "  [i] MS Word COM: $(if (Test-WordCom) { 'available' } else { 'MISSING (needed to read .doc)' })"
    exit 0
}

if ($SkillOnly) {
    Write-Host "`n[*] SkillOnly mode -- skipping tooling installation (Node, Python, markitdown, pandoc, OfficeCLI, OpenCode, OpenWork)" -ForegroundColor Yellow
} else {

# --- Set Execution Policy for current user ---
Write-Host "`n[1/8] Setting Execution Policy (CurrentUser)..." -ForegroundColor Cyan
Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned -Force -ErrorAction SilentlyContinue
$policy = Get-ExecutionPolicy -Scope CurrentUser
if ($policy -eq "RemoteSigned" -or (Get-ExecutionPolicy) -ne "Restricted") {
    Write-Host "  [OK] Execution Policy: CurrentUser=$policy, Effective=$(Get-ExecutionPolicy)" -ForegroundColor Green
} else {
    Write-Host "  [!] Could not set Execution Policy (CurrentUser=$policy) -- run as admin: Set-ExecutionPolicy RemoteSigned" -ForegroundColor DarkYellow
}

# --- Helper: Try winget install ---
function Install-Winget {
    param([string]$Id, [string]$Name)
    if (-not (Test-CommandExists "winget")) { return $false }
    Write-Host "  [*] Trying winget install $Name..." -ForegroundColor Yellow
    $result = winget install --id $Id --silent --accept-package-agreements --accept-source-agreements 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "  [OK] $Name installed via winget" -ForegroundColor Green
        return $true
    }
    Write-Host "  [!] winget failed for $Name" -ForegroundColor DarkYellow
    return $false
}

# --- Helper: Try choco install (bootstrap if needed) ---
function Install-Choco {
    param([string]$Package, [string]$Name)
    if (-not (Test-CommandExists "choco")) {
        Write-Host "  [*] Chocolatey not found, installing..." -ForegroundColor Yellow
        Set-ExecutionPolicy Bypass -Scope Process -Force
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        Invoke-Expression ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1')) 2>&1
        if (-not (Test-CommandExists "choco")) {
            Write-Host "  [!] Failed to install Chocolatey" -ForegroundColor Red
            return $false
        }
        Write-Host "  [OK] Chocolatey installed" -ForegroundColor Green
    }
    Write-Host "  [*] Trying choco install $Name..." -ForegroundColor Yellow
    choco install $Package -y --no-progress 2>&1 | Out-Null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "  [OK] $Name installed via choco" -ForegroundColor Green
        return $true
    }
    Write-Host "  [!] choco failed for $Name" -ForegroundColor DarkYellow
    return $false
}

# --- Helper: Download file ---
function Get-File {
    param([string]$Url, [string]$Out)
    Write-Host "  [*] Downloading $Url ..." -ForegroundColor Yellow
    try {
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        (New-Object System.Net.WebClient).DownloadFile($Url, $Out)
        return $true
    } catch {
        Write-Host "  [!] Download failed: $_" -ForegroundColor Red
        return $false
    }
}

# ==========================================
# [2/8] Node.js (npm comes bundled)
# ==========================================
Write-Host "`n[2/8] Checking Node.js..." -ForegroundColor Cyan
if (Test-CommandExists "node") {
    $nodeVer = node --version
    Write-Host "  [SKIP] Node.js $nodeVer already installed" -ForegroundColor DarkGray
} else {
    $installed = (Install-Winget -Id "OpenJS.NodeJS.LTS" -Name "Node.js")
    if (-not $installed) { $installed = (Install-Choco -Package "nodejs-lts" -Name "Node.js") }
    if (-not $installed) {
        $msiUrl = "https://nodejs.org/dist/v24.18.0/node-v24.18.0-x64.msi"
        $msiPath = "$env:TEMP\node-install.msi"
        if (Get-File -Url $msiUrl -Out $msiPath) {
            Write-Host "  [*] Installing Node.js via MSI..." -ForegroundColor Yellow
            Start-Process msiexec.exe -ArgumentList "/i `"$msiPath`" /qn /norestart" -Wait -NoNewWindow
            Remove-Item $msiPath -ErrorAction SilentlyContinue
            Write-Host "  [OK] Node.js installed via MSI" -ForegroundColor Green
        }
    }
}

# Refresh PATH
$env:Path = [System.Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path", "User")

# ==========================================
# [3/8] Python 3.12
# ==========================================
Write-Host "`n[3/8] Checking Python 3.12..." -ForegroundColor Cyan
$pythonOk = $false
if (Test-CommandExists "python") {
    $pyVer = python --version 2>&1
    if ($pyVer -match "3\.12") {
        Write-Host "  [SKIP] Python $pyVer already installed" -ForegroundColor DarkGray
        $pythonOk = $true
    }
}
if (-not $pythonOk) {
    $installed = (Install-Winget -Id "Python.Python.3.12" -Name "Python 3.12")
    if (-not $installed) { $installed = (Install-Choco -Package "python312" -Name "Python 3.12") }
    if (-not $installed) {
        $pyUrl = "https://www.python.org/ftp/python/3.12.7/python-3.12.7-amd64.exe"
        $pyPath = "$env:TEMP\python-install.exe"
        if (Get-File -Url $pyUrl -Out $pyPath) {
            Write-Host "  [*] Installing Python 3.12..." -ForegroundColor Yellow
            Start-Process $pyPath -ArgumentList "/quiet InstallAllUsers=0 PrependPath=1 Include_pip=1" -Wait -NoNewWindow
            Remove-Item $pyPath -ErrorAction SilentlyContinue
            Write-Host "  [OK] Python 3.12 installed" -ForegroundColor Green
        }
    }
}

# ==========================================
# [3b/8] Python packages for reading Office files (markitdown, pdfplumber, pytesseract, PyMuPDF, pillow)
# ==========================================
Write-Host "`n[3b/8] Checking Python packages for Office file reading..." -ForegroundColor Cyan
$pythonPackages = @("markitdown", "pdfplumber", "pytesseract", "PyMuPDF", "pillow")
$missingPackages = @()

foreach ($pkg in $pythonPackages) {
    if (pip show $pkg 2>&1 | Select-String "Name: $pkg") {
        Write-Host "  [SKIP] $pkg already installed" -ForegroundColor DarkGray
    } else {
        $missingPackages += $pkg
    }
}

if ($missingPackages.Count -gt 0) {
    if (Test-CommandExists "pip") {
        Write-Host "  [*] Installing: $($missingPackages -join ', ')..." -ForegroundColor Yellow
        foreach ($pkg in $missingPackages) {
            pip install $pkg 2>&1 | Out-Null
        }
        Write-Host "  [OK] Python packages installed" -ForegroundColor Green
    } else {
        Write-Host "  [!] pip not found. Install manually: pip install $($missingPackages -join ' ')" -ForegroundColor Red
    }
}

# ==========================================
# [3c/8] pandoc (for reading .docx files)
# ==========================================
Write-Host "`n[3c/8] Checking pandoc..." -ForegroundColor Cyan
if (Test-CommandExists "pandoc") {
    Write-Host "  [SKIP] pandoc already installed" -ForegroundColor DarkGray
} else {
    $installed = (Install-Winget -Id "JohnMacFarlane.Pandoc" -Name "pandoc")
    if (-not $installed) { $installed = (Install-Choco -Package "pandoc" -Name "pandoc") }
    if (-not $installed) {
        Write-Host "  [!] pandoc install failed. Install manually: winget install JohnMacFarlane.Pandoc" -ForegroundColor Red
    }
}

# ==========================================
# [3d/8] tesseract + Vietnamese tessdata (for OCR on scanned PDFs)
# ==========================================
Write-Host "`n[3d/8] Checking tesseract (OCR for scanned PDFs)..." -ForegroundColor Cyan
if (Test-CommandExists "tesseract") {
    Write-Host "  [SKIP] tesseract already installed" -ForegroundColor DarkGray
} else {
    $installed = (Install-Winget -Id "UB-Mannheim.TesseractOCR" -Name "tesseract")
    if (-not $installed) { $installed = (Install-Choco -Package "tesseract" -Name "tesseract") }
    if (-not $installed) {
        Write-Host "  [!] tesseract install failed. Install manually: winget install UB-Mannheim.TesseractOCR" -ForegroundColor Red
    }
}

# Check Vietnamese language pack
if (Test-CommandExists "tesseract") {
    Write-Host "`n  [3d/8] Checking Vietnamese tessdata..." -ForegroundColor Cyan
    $tessDataDir = $null
    $tesseractPath = (Get-Command tesseract -ErrorAction SilentlyContinue).Source
    if ($tesseractPath) {
        $tessDataDir = Join-Path (Split-Path $tesseractPath) "tessdata"
    }
    # Fallback: common install location
    if (-not $tessDataDir -or -not (Test-Path $tessDataDir)) {
        $tessDataDir = "C:\Program Files\Tesseract-OCR\tessdata"
    }

    $vieData = Join-Path $tessDataDir "vie.traineddata"
    if (Test-Path $vieData) {
        Write-Host "  [SKIP] Vietnamese tessdata already installed" -ForegroundColor DarkGray
    } else {
        Write-Host "  [*] Downloading Vietnamese tessdata (~3.3MB)..." -ForegroundColor Yellow
        try {
            [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
            $vieUrl = "https://github.com/tesseract-ocr/tessdata/raw/main/vie.traineddata"
            (New-Object System.Net.WebClient).DownloadFile($vieUrl, $vieData)
            if (Test-Path $vieData) {
                Write-Host "  [OK] Vietnamese tessdata installed to $tessDataDir" -ForegroundColor Green
            } else {
                Write-Host "  [!] Download failed. Manually download: $vieUrl" -ForegroundColor Red
            }
        } catch {
            Write-Host "  [!] Download failed: $_" -ForegroundColor Red
            Write-Host "  [i] Manual download: https://github.com/tesseract-ocr/tessdata/raw/main/vie.traineddata" -ForegroundColor DarkYellow
            Write-Host "  [i] Copy to: $tessDataDir" -ForegroundColor DarkYellow
        }
    }
}

# Refresh PATH
$env:Path = [System.Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path", "User")

# ==========================================
# [3e/8] MS Word desktop (Word COM -- reads legacy .doc files)
# ==========================================
Write-Host "`n[3e/8] Checking MS Word (Word COM for reading .doc)..." -ForegroundColor Cyan
if (Test-WordCom) {
    Write-Host "  [SKIP] MS Word already installed" -ForegroundColor DarkGray
} else {
    # Install Word-only via the Office Deployment Tool (official enterprise
    # installer, lightest possible -- excludes Excel/PPT/Outlook/...).
    # NOTE: O365ProPlusRetail still needs the user to sign in / activate
    # Word once after install.
    $odtDir = "$env:TEMP\odt"
    $odtExe = "$env:TEMP\officedeploymenttool.exe"
    $odtUrl = "https://download.microsoft.com/download/6c1eeb25-cf8b-41d9-8d0d-cc1dbc032140/officedeploymenttool_20131-20090.exe"
    $configXml = @'
<Configuration>
  <Add OfficeClientEdition="64" Channel="Current">
    <Product ID="O365ProPlusRetail">
      <ExcludeApp ID="Access" />
      <ExcludeApp ID="Excel" />
      <ExcludeApp ID="Groove" />
      <ExcludeApp ID="Lync" />
      <ExcludeApp ID="OneDrive" />
      <ExcludeApp ID="OneNote" />
      <ExcludeApp ID="Outlook" />
      <ExcludeApp ID="PowerPoint" />
      <ExcludeApp ID="Publisher" />
      <ExcludeApp ID="Teams" />
    </Product>
  </Add>
  <Display Level="None" AcceptEULA="TRUE" />
</Configuration>
'@
    if (Get-File -Url $odtUrl -Out $odtExe) {
        Write-Host "  [*] Extracting Office Deployment Tool..." -ForegroundColor Yellow
        New-Item -ItemType Directory -Force -Path $odtDir | Out-Null
        Start-Process $odtExe -ArgumentList "/quiet /extract:`"$odtDir`"" -Wait -NoNewWindow
        $configPath = Join-Path $odtDir "config-word-only.xml"
        Set-Content -Path $configPath -Value $configXml -Encoding ASCII
        $setupExe = Join-Path $odtDir "setup.exe"
        if (Test-Path $setupExe) {
            Write-Host "  [*] Installing Word (Word-only, ~2GB download)..." -ForegroundColor Yellow
            Start-Process $setupExe -ArgumentList "/configure `"$configPath`"" -Wait -NoNewWindow
            if (Test-WordCom) {
                Write-Host "  [OK] MS Word installed" -ForegroundColor Green
            } else {
                Write-Host "  [!] Word installed but not usable yet -- sign in to Microsoft 365 to activate." -ForegroundColor DarkYellow
            }
        }
    }
    if (-not (Test-WordCom)) {
        Write-Host "  [!] MS Word not available. Install any Office edition manually (https://www.microsoft.com/microsoft-365) or: winget install Microsoft.Office" -ForegroundColor Red
    }
}

# ==========================================
# [4/8] OfficeCLI
# ==========================================
Write-Host "`n[4/8] Checking OfficeCLI..." -ForegroundColor Cyan
if (Test-CommandExists "officecli") {
    Write-Host "  [SKIP] OfficeCLI already installed" -ForegroundColor DarkGray
} else {
    $installed = $false
    # Try npm first (if node is available)
    if (Test-CommandExists "npm") {
        Write-Host "  [*] Trying npm install @officecli/officecli..." -ForegroundColor Yellow
        npm install -g @officecli/officecli 2>&1 | Out-Null
        if (Test-CommandExists "officecli") {
            Write-Host "  [OK] OfficeCLI installed via npm" -ForegroundColor Green
            $installed = $true
        }
    }
    if (-not $installed) { $installed = (Install-Winget -Id "IOfficeAI.OfficeCLI" -Name "OfficeCLI") }
    if (-not $installed) { $installed = (Install-Choco -Package "officecli" -Name "OfficeCLI") }
    if (-not $installed) {
        $ocliScript = "$env:TEMP\install-officecli.ps1"
        if (Get-File -Url "https://raw.githubusercontent.com/iOfficeAI/OfficeCLI/main/install.ps1" -Out $ocliScript) {
            Write-Host "  [*] Running OfficeCLI installer..." -ForegroundColor Yellow
            powershell -NoProfile -ExecutionPolicy Bypass -File $ocliScript 2>&1 | Out-Null
            Remove-Item $ocliScript -ErrorAction SilentlyContinue
            if (Test-CommandExists "officecli") {
                Write-Host "  [OK] OfficeCLI installed" -ForegroundColor Green
            }
        }
    }
}

# ==========================================
# [5/8] OpenCode
# ==========================================
Write-Host "`n[5/8] Checking OpenCode..." -ForegroundColor Cyan
if (Test-CommandExists "opencode") {
    Write-Host "  [SKIP] OpenCode already installed" -ForegroundColor DarkGray
} else {
    $installed = $false
    if (Test-CommandExists "npm") {
        Write-Host "  [*] Trying npm install opencode..." -ForegroundColor Yellow
        npm install -g opencode 2>&1 | Out-Null
        if (Test-CommandExists "opencode") {
            Write-Host "  [OK] OpenCode installed via npm" -ForegroundColor Green
            $installed = $true
        }
    }
    if (-not $installed) { $installed = (Install-Winget -Id "Anomaly.OpenCode" -Name "OpenCode") }
    if (-not $installed) { $installed = (Install-Choco -Package "opencode" -Name "OpenCode") }
    if (-not $installed) {
        $ocScript = "$env:TEMP\install-opencode.sh"
        if (Get-File -Url "https://opencode.ai/install" -Out $ocScript) {
            Write-Host "  [*] Running OpenCode installer..." -ForegroundColor Yellow
            bash $ocScript 2>&1 | Out-Null
            Remove-Item $ocScript -ErrorAction SilentlyContinue
            if (Test-CommandExists "opencode") {
                Write-Host "  [OK] OpenCode installed" -ForegroundColor Green
            }
        }
    }
}

# ==========================================
# [6/8] OpenWork (Desktop App)
# ==========================================
Write-Host "`n[6/8] Checking OpenWork..." -ForegroundColor Cyan
$openworkInstalled = Test-OpenWorkInstalled
if ($openworkInstalled) {
    Write-Host "  [SKIP] OpenWork already installed" -ForegroundColor DarkGray
} else {
    # Primary: winget picks the latest version + arch + silent NSIS install + SHA256 check.
    $installed = Install-Winget -Id "DifferentAI.OpenWork" -Name "OpenWork"
    if (-not $installed) {
        # Fallback (no winget / ARM64): direct download from the latest GitHub release.
        try {
            Write-Host "  [*] Fetching latest OpenWork release info..." -ForegroundColor Yellow
            [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
            $release = Invoke-RestMethod -Uri "https://api.github.com/repos/different-ai/openwork/releases/latest" -Headers @{ "User-Agent" = "BVPT-Setup-Script" }
            $arch = if ($env:PROCESSOR_ARCHITECTURE -eq "ARM64") { "arm64" } else { "x64" }
            $asset = $release.assets | Where-Object { $_.name -like "openwork-win-$arch-*.exe" } | Select-Object -First 1
            if (-not $asset) {
                throw "No win-$arch .exe asset found in latest release ($($release.tag_name))"
            }
            $owPath = "$env:TEMP\$($asset.name)"
            Write-Host "  [*] Latest version: $($release.tag_name)" -ForegroundColor Yellow
            if (Get-File -Url $asset.browser_download_url -Out $owPath) {
                Unblock-File $owPath   # installer is unsigned (per release notes); drop MOTW so SmartScreen does not block
                Write-Host "  [*] Installing OpenWork $($release.tag_name)..." -ForegroundColor Yellow
                Start-Process $owPath -ArgumentList "/S" -Wait -NoNewWindow   # /S = silent (NSIS)
                Remove-Item $owPath -ErrorAction SilentlyContinue
                if (Test-OpenWorkInstalled) {
                    Write-Host "  [OK] OpenWork $($release.tag_name) installed" -ForegroundColor Green
                } else {
                    Write-Host "  [!] OpenWork install may have failed. Re-run or download from: https://github.com/different-ai/openwork/releases/latest" -ForegroundColor Red
                }
            }
        } catch {
            Write-Host "  [!] OpenWork install failed: $_. Download manually from: https://github.com/different-ai/openwork/releases/latest" -ForegroundColor Red
        }
    }
}

} # end tooling block

# ==========================================
# Department skills (local, per-machine)
# ==========================================
$skillStep = if ($SkillOnly) { "1" } else { "7" }
$toolStep  = if ($SkillOnly) { "1" } else { "8" }
Write-Host "`n[$skillStep/$toolStep] Installing department skills..." -ForegroundColor Cyan

# slug -> display name shown in the picker (ASCII so it renders on any Windows console / RDP)
$Departments = [ordered]@{
    "phong-hcqt"       = "Hanh chinh quan tri (HCQT)"
    "phong-dieu-duong" = "Dieu duong"
    "phong-qlcl"       = "Quan ly chat luong (QLCL)"
    "phong-cntt"       = "Cong nghe thong tin (CNTT)"
    "phong-ktda"       = "Ke toan du an (KTDA)"
    "phong-vattu"      = "Vat tu - TBYT"
    "phong-tccb"       = "To chuc can bo (TCCB)"
    "phong-dao-tao"    = "Dao tao"
    "phong-nckh-htqt"  = "NCKH & HTQT"
}

# Repo the skills CLI pulls from (public GitHub).
$SkillsRepo = "The-Resonance-Team/BenhVienPhuTho-Skills"

# Reject an invalid -Department, then fall through to the picker.
if ($Department -and -not $Departments.Contains($Department)) {
    Write-Host "  [!] Unknown department '$Department' -- pick from the menu below." -ForegroundColor DarkYellow
    $Department = $null
}

# No department yet: show an interactive numbered menu.
if (-not $Department) {
    if (-not [Environment]::UserInteractive) {
        Write-Host "  [SKIP] Non-interactive and no -Department. Re-run: .\setup.ps1 -Department phong-cntt" -ForegroundColor DarkYellow
    } else {
        $slugs = @($Departments.Keys)
        Write-Host ""
        Write-Host "  =====================================================" -ForegroundColor Cyan
        Write-Host "    Select the department for THIS machine" -ForegroundColor White
        Write-Host "  =====================================================" -ForegroundColor Cyan
        for ($i = 0; $i -lt $slugs.Count; $i++) {
            Write-Host ("   {0,2}. {1,-26} [{2}]" -f ($i + 1), $Departments[$slugs[$i]], $slugs[$i]) -ForegroundColor White
        }
        Write-Host "    0. Skip - install tooling only, no skills" -ForegroundColor DarkGray
        Write-Host "  -----------------------------------------------------" -ForegroundColor Cyan
        do {
            $choice = Read-Host "  Enter a number (0-$($slugs.Count))"
            $n = 0
            $valid = [int]::TryParse($choice, [ref]$n) -and $n -ge 0 -and $n -le $slugs.Count
            if (-not $valid) { Write-Host "  [!] Please enter a number between 0 and $($slugs.Count)." -ForegroundColor Red }
        } until ($valid)
        if ($n -ge 1) { $Department = $slugs[$n - 1] }
    }
}

# Install/update the chosen department's skills (+ common officecli/grilling/orchestrator/office-*) via the skills CLI.
# Pulls the latest from GitHub into OpenCode's global skills dir. Re-run any time to update.
if (-not $Department) {
    Write-Host "  [SKIP] No department skills installed." -ForegroundColor DarkYellow
} elseif (-not (Test-CommandExists "npx")) {
    Write-Host "  [!] npx not found (Node.js step failed?). Cannot install skills." -ForegroundColor Red
} else {
    $CommonSkills = @("officecli", "grilling", "orchestrator", "office-doc", "office-docx", "office-pdf", "office-pptx", "office-xlsx")
    $skillArgs = @("-y", "skills@latest", "add", $SkillsRepo, "--agent", "opencode", "--global", "--copy", "--yes")
    foreach ($skillName in $CommonSkills) { $skillArgs += @("--skill", $skillName) }
    $skillArgs += @("--skill", $Department)
    Write-Host "  [*] npx skills add $SkillsRepo --skill $($CommonSkills -join ' --skill ') --skill $Department" -ForegroundColor Yellow
    & npx @skillArgs
    if ($LASTEXITCODE -eq 0) {
        Write-Host "  [OK] Installed: $($CommonSkills -join ' + ') + $Department ($($Departments[$Department]))" -ForegroundColor Green
        Write-Host "  [i] This machine has ONLY this department + common skills ($($CommonSkills -join '/'))." -ForegroundColor Cyan
        Write-Host "  [i] Update later:  npx -y skills@latest update --agent opencode --global" -ForegroundColor DarkGray
    } else {
        Write-Host "  [!] skills install failed (exit $LASTEXITCODE). Check network / repo access." -ForegroundColor Red
    }
}

# Optional cleanup: a previous org-wide cloud-sync may have left ALL departments'
# skills on this machine. When -CleanSkillsDir is given, remove the other phong-*
# skills there, keeping only this machine's department. Opt-in and whitelisted:
# only phong-* dirs that contain a SKILL.md, never the chosen department, never
# common skills (officecli/setup/grilling/orchestrator/office-*). -DryRun previews without deleting.
if ($Department -and $CleanSkillsDir) {
    if (-not (Test-Path $CleanSkillsDir)) {
        Write-Host "  [!] -CleanSkillsDir not found: $CleanSkillsDir" -ForegroundColor Red
    } else {
        $removed = 0
        Get-ChildItem -Path $CleanSkillsDir -Directory -Filter "phong-*" -ErrorAction SilentlyContinue | ForEach-Object {
            if ($_.Name -ne $Department -and (Test-Path (Join-Path $_.FullName "SKILL.md"))) {
                if ($DryRun) {
                    Write-Host "  [DRY] would remove other-dept skill: $($_.Name)" -ForegroundColor DarkYellow
                } else {
                    Remove-Item $_.FullName -Recurse -Force
                    Write-Host "  [OK] removed other-dept skill: $($_.Name)" -ForegroundColor Green
                }
                $removed++
            }
        }
        $verb = if ($DryRun) { "would remove" } else { "removed" }
        Write-Host "  [i] Cleanup: $verb $removed other-department skill(s) from $CleanSkillsDir; kept $Department." -ForegroundColor Cyan
    }
}

# ==========================================
# Summary
# ==========================================
Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host " Setup Complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan

if (-not $SkillOnly) {
    Write-Host "`nInstalled tools:" -ForegroundColor White
    $snapshots = @(
        @{ Name = "Node.js"; Cmd = "node"; Arg = "--version" },
        @{ Name = "npm"; Cmd = "npm"; Arg = "--version" },
        @{ Name = "Python"; Cmd = "python"; Arg = "--version" },
        @{ Name = "markitdown"; Cmd = "markitdown"; Arg = "--version" },
        @{ Name = "pandoc"; Cmd = "pandoc"; Arg = "--version" },
        @{ Name = "OfficeCLI"; Cmd = "officecli"; Arg = "--version" },
        @{ Name = "OpenCode"; Cmd = "opencode"; Arg = "--version" }
    )

    foreach ($tool in $snapshots) {
        if (Test-CommandExists $tool.Cmd) {
            $ver = & $tool.Cmd $tool.Arg 2>&1 | Select-Object -First 1
            Write-Host "  [OK] $($tool.Name): $ver" -ForegroundColor Green
        } else {
            Write-Host "  [--] $($tool.Name): not found" -ForegroundColor DarkYellow
        }
    }

    Write-Host "`nOpenWork: Check Start Menu or Desktop shortcut" -ForegroundColor Green
} else {
    Write-Host "`nSkill-only mode: tooling not installed." -ForegroundColor Yellow
    Write-Host "  [i] Update later:  npx -y skills@latest update --agent opencode --global" -ForegroundColor DarkGray
}

Write-Host "`nDone. You may need to restart your terminal for PATH changes." -ForegroundColor Cyan
