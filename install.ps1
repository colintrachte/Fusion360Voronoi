<#
.SYNOPSIS
    Installs the Voronoi Sketch Generator add-in for Autodesk Fusion on Windows.

.DESCRIPTION
    A machine-independent installer for Windows. Automatically discovers the
    Autodesk Fusion Add-Ins folder across different install configurations
    (standard per-user, lab/all-users, or custom locations), verifies runtime
    prerequisites, and installs the add-in under the required folder name "Voronoi".

    Supports two installation modes:
      1. File Copy (Default for downloaded ZIPs): Copies all runtime assets into
         the Add-Ins folder. Works on all file systems (NTFS, FAT32, exFAT, network).
      2. Directory Junction (Recommended for git checkouts): Creates an NTFS junction
         so edits and git pulls in the repo reflect immediately in Fusion.
         (Automatically falls back to File Copy if unsupported).

.PARAMETER Link
    Forces installation using an NTFS directory junction.

.PARAMETER Copy
    Forces installation using file copy.

.PARAMETER Force
    Overwrites an existing installation without prompting.

.PARAMETER Uninstall
    Removes the Voronoi add-in from the detected Fusion Add-Ins directory.

.PARAMETER CustomAddInsPath
    Explicitly specifies the target Autodesk Fusion Add-Ins directory path.

.EXAMPLE
    .\install.ps1
    Installs the add-in automatically.

.EXAMPLE
    .\install.ps1 -Copy -Force
    Performs a non-interactive file copy installation.

.EXAMPLE
    .\install.ps1 -Link
    Installs via directory junction (live link).

.EXAMPLE
    .\install.ps1 -Uninstall
    Uninstalls the Voronoi add-in.
#>

[CmdletBinding()]
param(
    [switch]$Link,
    [switch]$Copy,
    [switch]$Force,
    [switch]$Uninstall,
    [string]$CustomAddInsPath
)

$ErrorActionPreference = 'Stop'

function Write-Step {
    param([string]$Message)
    Write-Host "[-] $Message" -ForegroundColor Cyan
}

function Write-Success {
    param([string]$Message)
    Write-Host "[+] $Message" -ForegroundColor Green
}

function Write-WarnMsg {
    param([string]$Message)
    Write-Host "[!] $Message" -ForegroundColor Yellow
}

function Write-ErrMsg {
    param([string]$Message)
    Write-Host "[x] $Message" -ForegroundColor Red
}

# Determine if the drive hosting a given path uses NTFS
function Test-IsNtfsDrive {
    param([string]$Path)
    try {
        $root = [System.IO.Path]::GetPathRoot((Resolve-Path $Path).Path)
        $driveInfo = [System.IO.DriveInfo]::new($root)
        return ($driveInfo.DriveFormat -eq 'NTFS')
    } catch {
        return $false
    }
}

# Machine-independent discovery of Autodesk Fusion Add-Ins directory
function Find-FusionAddInsDirectory {
    param([string]$CustomPath)

    if ($CustomPath) {
        if (-not (Test-Path $CustomPath)) {
            New-Item -ItemType Directory -Path $CustomPath -Force | Out-Null
        }
        return (Resolve-Path $CustomPath).Path
    }

    # 1. Check known per-user paths (most common across Windows versions)
    $userCandidates = @(
        "$env:APPDATA\Autodesk\Autodesk Fusion 360\API\AddIns",
        "$env:APPDATA\Autodesk\Autodesk Fusion\API\AddIns",
        "$env:LOCALAPPDATA\Autodesk\Autodesk Fusion 360\API\AddIns"
    )

    foreach ($path in $userCandidates) {
        if (Test-Path $path) {
            return (Resolve-Path $path).Path
        }
    }

    # 2. Check known system-wide / machine / lab install paths
    $systemCandidates = @(
        "$env:ProgramData\Autodesk\Autodesk Fusion 360\API\AddIns",
        "$env:ProgramData\Autodesk\Autodesk Fusion\API\AddIns",
        "$env:ProgramData\Autodesk\Fusion 360\API\AddIns"
    )

    foreach ($path in $systemCandidates) {
        if (Test-Path $path) {
            return (Resolve-Path $path).Path
        }
    }

    # 3. Dynamic search across %APPDATA%\Autodesk and %ProgramData%\Autodesk
    $searchRoots = @("$env:APPDATA\Autodesk", "$env:ProgramData\Autodesk")
    foreach ($root in $searchRoots) {
        if (Test-Path $root) {
            $fusionFolders = Get-ChildItem -Path $root -Directory -Filter "*Fusion*" -ErrorAction SilentlyContinue
            foreach ($folder in $fusionFolders) {
                $candidate = Join-Path $folder.FullName "API\AddIns"
                if (Test-Path $candidate) {
                    return (Resolve-Path $candidate).Path
                }
            }

            # If a Fusion folder exists but API\AddIns subfolder hasn't been created yet by Fusion, create it
            if ($fusionFolders.Count -gt 0) {
                $target = Join-Path $fusionFolders[0].FullName "API\AddIns"
                New-Item -ItemType Directory -Path $target -Force | Out-Null
                return (Resolve-Path $target).Path
            }
        }
    }

    # 4. Standard fallback: Autodesk's official documented per-user path
    # Even on a clean machine where Fusion was just installed, creating this folder
    # ensures Fusion discovers the add-in upon its first launch.
    $defaultPath = "$env:APPDATA\Autodesk\Autodesk Fusion 360\API\AddIns"
    New-Item -ItemType Directory -Path $defaultPath -Force | Out-Null
    return (Resolve-Path $defaultPath).Path
}

# Locate source directory
$sourceDir = $PSScriptRoot
if (-not $sourceDir) {
    $sourceDir = (Get-Location).Path
}

# Verify required add-in files in source
$sourceManifest = Join-Path $sourceDir "Voronoi.manifest"
$sourceScript = Join-Path $sourceDir "Voronoi.py"

if (-not (Test-Path $sourceManifest) -or -not (Test-Path $sourceScript)) {
    # Check if user invoked from parent directory containing Voronoi subfolder
    $nested = Join-Path $sourceDir "Voronoi"
    if ((Test-Path (Join-Path $nested "Voronoi.manifest")) -and (Test-Path (Join-Path $nested "Voronoi.py"))) {
        $sourceDir = $nested
        $sourceManifest = Join-Path $sourceDir "Voronoi.manifest"
        $sourceScript = Join-Path $sourceDir "Voronoi.py"
    } else {
        Write-ErrMsg "Add-in files not found in '$sourceDir'."
        Write-ErrMsg "Please ensure 'Voronoi.py' and 'Voronoi.manifest' are present."
        exit 1
    }
}

Write-Host "==========================================================" -ForegroundColor White
Write-Host "  Voronoi Sketch Generator - Autodesk Fusion Installer   " -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor White
Write-Host ""
Write-Host "Source Directory: $sourceDir" -ForegroundColor Gray

# Check if Fusion 360 is currently running
$runningFusion = Get-Process -Name "Fusion360", "FusionLauncher" -ErrorAction SilentlyContinue
if ($runningFusion) {
    Write-WarnMsg "Autodesk Fusion is currently running."
    Write-WarnMsg "If you are updating an existing install, please restart Fusion or"
    Write-WarnMsg "stop the add-in via Shift+S before proceeding."
    Write-Host ""
}

# Discover target Add-Ins folder
Write-Step "Detecting Autodesk Fusion Add-Ins location..."
$addInsDir = Find-FusionAddInsDirectory -CustomPath $CustomAddInsPath
Write-Success "Found Add-Ins directory: $addInsDir"

# Target add-in folder MUST be named 'Voronoi' for Fusion discovery
$destDir = Join-Path $addInsDir "Voronoi"

# Handle Uninstallation
if ($Uninstall) {
    Write-Step "Uninstalling Voronoi add-in from '$destDir'..."
    if (-not (Test-Path $destDir)) {
        Write-WarnMsg "Voronoi add-in is not installed at '$destDir'."
        exit 0
    }

    $destItem = Get-Item $destDir -Force
    $isReparsePoint = ($destItem.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0

    if ($isReparsePoint) {
        $destItem.Delete()
    } else {
        Remove-Item -Path $destDir -Recurse -Force
    }

    Write-Success "Voronoi add-in has been successfully uninstalled."
    exit 0
}

# Determine installation mode: Junction vs File Copy
$isGitRepo = Test-Path (Join-Path $sourceDir ".git")
$sourceIsNtfs = Test-IsNtfsDrive -Path $sourceDir
$targetIsNtfs = Test-IsNtfsDrive -Path $addInsDir

$useJunction = $false
if ($Link) {
    if (-not ($sourceIsNtfs -and $targetIsNtfs)) {
        Write-WarnMsg "Directory junction requested, but source or target drive is not NTFS."
        Write-WarnMsg "Falling back to file copy mode."
        $useJunction = $false
    } else {
        $useJunction = $true
    }
} elseif ($Copy) {
    $useJunction = $false
} else {
    # Auto-mode: prefer Junction if git repository on NTFS, otherwise Copy
    if ($isGitRepo -and $sourceIsNtfs -and $targetIsNtfs) {
        $useJunction = $true
    } else {
        $useJunction = $false
    }
}

# Handle existing destination
if (Test-Path $destDir) {
    $destItem = Get-Item $destDir -Force
    $isReparsePoint = ($destItem.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0

    if ($isReparsePoint) {
        # Check if already pointing to the current source directory
        $currentTarget = (Resolve-Path $destDir).Path
        $resolvedSource = (Resolve-Path $sourceDir).Path
        if ($currentTarget -eq $resolvedSource -and $useJunction) {
            Write-Success "Voronoi add-in is already installed and linked to this location!"
            Write-Host ""
            Write-Host "Next Steps in Autodesk Fusion:" -ForegroundColor White
            Write-Host "  1. Open Autodesk Fusion (or press Shift+S if already running)."
            Write-Host "  2. In the 'Scripts and Add-Ins' dialog, open the 'Add-Ins' tab."
            Write-Host "  3. Select 'Voronoi' and click 'Run'."
            Write-Host "  4. Optionally check 'Run on Startup'."
            Write-Host ""
            exit 0
        }

        Write-Step "Removing previous directory link..."
        $destItem.Delete()
    } else {
        if (-not $Force) {
            if ([Environment]::UserInteractive) {
                Write-WarnMsg "An existing installation was found at: $destDir"
                $reply = Read-Host "Overwrite existing installation? [Y/N] (Default: Y)"
                if ($reply -and $reply -notmatch '^[Yy]') {
                    Write-Host "Installation cancelled."
                    exit 0
                }
            }
        }
        Write-Step "Cleaning previous installation files..."
        Remove-Item -Path $destDir -Recurse -Force
    }
}

# Perform installation
if ($useJunction) {
    Write-Step "Creating live directory junction: '$destDir' -> '$sourceDir'..."
    try {
        New-Item -ItemType Junction -Path $destDir -Target $sourceDir | Out-Null
        Write-Success "Directory junction created successfully."
    } catch {
        Write-WarnMsg "Directory junction could not be created ($($_.Exception.Message))."
        Write-WarnMsg "Falling back to file copy mode..."
        $useJunction = $false
    }
}

if (-not $useJunction) {
    Write-Step "Copying add-in runtime files to '$destDir'..."
    New-Item -ItemType Directory -Path $destDir -Force | Out-Null

    # Exclude development files, git metadata, and local editor cache
    $excludePatterns = @(
        '.git',
        '.github',
        '.vscode',
        '.editorconfig',
        '.gitignore',
        '.pre-commit-config.yaml',
        'CLAUDE.md',
        'DEVELOPMENT.md',
        'install.ps1',
        'install.bat',
        '__pycache__',
        '.pytest_cache',
        '.ruff_cache'
    )

    $items = Get-ChildItem -Path $sourceDir
    foreach ($item in $items) {
        if ($excludePatterns -contains $item.Name -or $item.Name -like "*.pyc") {
            continue
        }
        Copy-Item -Path $item.FullName -Destination $destDir -Recurse -Force
    }
    Write-Success "Copied add-in runtime files successfully."
}

# Verify installation integrity
$installedManifest = Join-Path $destDir "Voronoi.manifest"
$installedScript = Join-Path $destDir "Voronoi.py"
$installedHtml = Join-Path $destDir "Voronoi.html"

if ((Test-Path $installedManifest) -and (Test-Path $installedScript) -and (Test-Path $installedHtml)) {
    Write-Host ""
    Write-Success "Voronoi Sketch Generator successfully installed!"
    Write-Host ""
    Write-Host "Target Path: $destDir" -ForegroundColor Gray
    Write-Host "Method:      $(if ($useJunction) { 'Directory Junction (Live Dev Link)' } else { 'File Copy' })" -ForegroundColor Gray
    Write-Host ""
    Write-Host "==========================================================" -ForegroundColor White
    Write-Host "  Next Steps in Autodesk Fusion:                          " -ForegroundColor Cyan
    Write-Host "==========================================================" -ForegroundColor White
    Write-Host "  1. Start Autodesk Fusion (or restart if currently open)."
    Write-Host "  2. Press Shift+S to open the 'Scripts and Add-Ins' dialog."
    Write-Host "  3. Select the 'Add-Ins' tab."
    Write-Host "  4. Select 'Voronoi' from the list and click 'Run'."
    Write-Host "  5. (Optional) Check 'Run on Startup' to launch automatically."
    Write-Host "  6. Access the command under: SOLID -> Create -> Voronoi Sketch Generator."
    Write-Host ""
} else {
    Write-ErrMsg "Installation verification failed: destination is missing critical files."
    exit 1
}
