# ==============================================================================
# Script : xenia_canary.ps1 (100% Portable, Compatible PS 5.1 & PS 7+)
# Theme  : Esthetique 3D Relief | Vert & Jaune Canari | Gestion Configs TOML
# ==============================================================================

$ErrorActionPreference = "Stop"

try {
    # --- CONFIGURATION 100% PORTABLE ($PSScriptRoot) ---
    $BaseDir = if ($PSScriptRoot) { $PSScriptRoot } else { (Get-Location).Path }
    $ParentOfBase = Split-Path -Parent $BaseDir

    $ExeCandidates = @("xenia_canary.exe", "xenia.exe")
    $SearchRoots = @($BaseDir)
    if ($ParentOfBase -and (Test-Path -LiteralPath $ParentOfBase)) {
        $SearchRoots += $ParentOfBase
    }

    $EmuFile = $null
    foreach ($Root in $SearchRoots) {
        $FoundList = @()
        $FoundList += Get-ChildItem -LiteralPath $Root -File -ErrorAction SilentlyContinue |
            Where-Object { $ExeCandidates -contains $_.Name.ToLower() }
        if ($FoundList.Count -eq 0) {
            $SubDirs = Get-ChildItem -LiteralPath $Root -Directory -ErrorAction SilentlyContinue
            foreach ($Sub in $SubDirs) {
                $FoundList += Get-ChildItem -LiteralPath $Sub.FullName -File -ErrorAction SilentlyContinue |
                    Where-Object { $ExeCandidates -contains $_.Name.ToLower() }
            }
        }
        if ($FoundList.Count -gt 0) {
            $EmuFile = $FoundList |
                Sort-Object { $ExeCandidates.IndexOf($_.Name.ToLower()) } |
                Select-Object -First 1
            break
        }
    }

    # --- INITIALISATION DE LA CONSOLE POWERSHELL ---
    try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch {}
    try { $Host.UI.RawUI.WindowTitle = "Xenia Canary 3D - Portable Launcher" } catch {}
    try {
        $Host.UI.RawUI.BackgroundColor = "DarkGreen"
        $Host.UI.RawUI.ForegroundColor = "Yellow"
    } catch {}
    try { Clear-Host } catch {}

    # --- ACTIVATION DU SUPPORT ANSI SUR WINDOWS POWERSHELL 5.1 ---
    $esc = [char]27
    $UseAnsi = $true
    if ($PSVersionTable.PSVersion.Major -lt 6) {
        try {
            if (-not ("WinConsole" -as [type])) {
                $Code = @"
using System;
using System.Runtime.InteropServices;
public class WinConsole {
    [DllImport("kernel32.dll", SetLastError = true)]
    public static extern IntPtr GetStdHandle(int nStdHandle);
    [DllImport("kernel32.dll", SetLastError = true)]
    public static extern bool GetConsoleMode(IntPtr hConsoleHandle, out uint lpMode);
    [DllImport("kernel32.dll", SetLastError = true)]
    public static extern bool SetConsoleMode(IntPtr hConsoleHandle, uint dwMode);
    public static void EnableVT() {
        IntPtr handle = GetStdHandle(-11);
        uint mode;
        if (GetConsoleMode(handle, out mode)) {
            SetConsoleMode(handle, mode | 0x0004);
        }
    }
}
"@
                Add-Type -TypeDefinition $Code -ErrorAction Stop
            }
            [WinConsole]::EnableVT()
        } catch {
            $UseAnsi = $false
        }
    }

    # --- PALETTE 3D ANSI 24-BIT ---
    if ($UseAnsi) {
        $BG     = "$esc[48;2;15;110;45m"
        $BG_BLK = "$esc[48;2;8;25;12m"
        $G_NEO  = "$esc[38;2;80;255;100m"
        $C_INFO = "$esc[38;2;120;240;255m"
        $Y_TOP  = "$esc[38;2;255;255;140m"
        $Y_MAIN = "$esc[38;2;255;225;0m"
        $Y_SHAD = "$esc[38;2;195;155;0m"
        $Y_DEEP = "$esc[38;2;115;90;0m"
        $BOLD   = "$esc[1m"
        $R      = "$esc[0m$BG$Y_MAIN$BOLD"
    } else {
        $BG = ""; $BG_BLK = ""; $G_NEO = ""; $C_INFO = ""
        $Y_TOP = ""; $Y_MAIN = ""; $Y_SHAD = ""; $Y_DEEP = ""; $BOLD = ""; $R = ""
    }

    # --- CARACTERES GRAPHIQUES UNICODE SECURISES ---
    $cTL  = [char]0x2554
    $cTR  = [char]0x2557
    $cBL  = [char]0x255A
    $cBR  = [char]0x255D
    $cH   = [char]0x2550
    $cV   = [char]0x2551
    $cML  = [char]0x2560
    $cMR  = [char]0x2563
    $cMT  = [char]0x2566
    $cMB  = [char]0x2569
    $cSh1 = [char]0x2591
    $cSh2 = [char]0x2592
    $cSh3 = [char]0x2593
    $cBlk = [char]0x2588
    $cTop = [char]0x2580
    $cTri = [char]0x25BA

    $Line78 = ([string]$cH) * 78
    $Shad80 = ([string]$cSh3) * 80
    $GameTitles = @{}

    # --- VERIFICATION DE L'EMULATEUR ---
    if (-not $EmuFile) {
        Write-Host ($R + "[ERREUR] Executable Xenia (xenia_canary.exe ou xenia.exe) introuvable.")
        Write-Host ($R + "         Dossiers analyses : $BaseDir et $ParentOfBase")
        Read-Host "Appuyez sur Entree pour quitter"
        exit 1
    }

    $EmuPath   = $EmuFile.FullName
    $EmuDir    = $EmuFile.Directory.FullName
    $ConfigDir = Join-Path $EmuDir "config"

    # --- FORCE LE MODE PORTABLE DE XENIA ---
    $PortableMarker = Join-Path $EmuDir "portable.txt"
    if (-not (Test-Path -LiteralPath $PortableMarker)) {
        New-Item -Path $PortableMarker -ItemType File -Force | Out-Null
    }

    # --- EXTRACTION AUTOMATIQUE DU TITLE ID ---
    function Get-GameTitleId {
        param([System.IO.FileInfo]$File)

        $DirCursor = $File.Directory
        for ($depth = 0; $depth -lt 3 -and $null -ne $DirCursor; $depth++) {
            if ($DirCursor.Name -match '^[0-9A-Fa-f]{8}$') {
                return $DirCursor.Name.ToUpper()
            }
            $DirCursor = $DirCursor.Parent
        }

        if ($File.BaseName -match '[\[\(_-]([0-9A-Fa-f]{8})[\]\)\._-]?') {
            return $Matches[1].ToUpper()
        }

        $Stream = $null
        try {
            $Stream = [System.IO.File]::OpenRead($File.FullName)
            $Buffer = New-Object byte[] 1024
            $BytesRead = $Stream.Read($Buffer, 0, $Buffer.Length)

            if ($BytesRead -ge 512) {
                $Magic = [System.Text.Encoding]::ASCII.GetString($Buffer, 0, 4)
                if (($Magic -eq "LIVE" -or $Magic -eq "PIRS" -or $Magic -eq "CON ") -and $BytesRead -ge 868) {
                    $Tid = "{0:X2}{1:X2}{2:X2}{3:X2}" -f $Buffer[864], $Buffer[865], $Buffer[866], $Buffer[867]
                    if ($Tid -ne "00000000") { return $Tid }
                }
                if ($Magic -eq "XEX2") {
                    $OptCount = ([int]$Buffer[20] -shl 24) -bor ([int]$Buffer[21] -shl 16) -bor ([int]$Buffer[22] -shl 8) -bor ([int]$Buffer[23])
                    for ($k = 0; $k -lt [Math]::Min($OptCount, 40); $k++) {
                        $Off = 24 + ($k * 8)
                        if (($Off + 8) -le $BytesRead) {
                            $HeaderId = ([uint32]$Buffer[$Off] -shl 24) -bor ([uint32]$Buffer[$Off+1] -shl 16) -bor ([uint32]$Buffer[$Off+2] -shl 8) -bor ([uint32]$Buffer[$Off+3])
                            if ($HeaderId -eq 0x00040006) {
                                $DataOff = ([int]$Buffer[$Off+4] -shl 24) -bor ([int]$Buffer[$Off+5] -shl 16) -bor ([int]$Buffer[$Off+6] -shl 8) -bor ([int]$Buffer[$Off+7])
                                if (($DataOff + 16) -le $BytesRead) {
                                    $Tid = "{0:X2}{1:X2}{2:X2}{3:X2}" -f $Buffer[$DataOff+12], $Buffer[$DataOff+13], $Buffer[$DataOff+14], $Buffer[$DataOff+15]
                                    if ($Tid -ne "00000000") { return $Tid }
                                }
                            }
                        }
                    }
                }
            }
        } catch {}
        finally {
            if ($null -ne $Stream) { $Stream.Dispose() }
        }

        return $null
    }

    # --- CREATION D'UN PROFIL OPTIMISE INTEL UHD / VULKAN ---
    function New-IntelVulkanProfile {
        param(
            [string]$TitleId,
            [string]$GameTitle
        )

        if (-not (Test-Path -LiteralPath $ConfigDir -PathType Container)) {
            New-Item -Path $ConfigDir -ItemType Directory -Force | Out-Null
        }

        $ProfilePath = Join-Path $ConfigDir "$TitleId.config.toml"
        $TomlTemplate = @"
# ==============================================================================
# Profil specifique : $GameTitle
# Title ID : $TitleId
# Optimise pour : Intel(R) UHD Graphics (Vulkan)
# ==============================================================================

[Content]
license_mask = 1

[Display]
fullscreen = true
postprocess_antialiasing = "none"
postprocess_scaling_and_sharpening = "bilinear"
present_letterbox = true

[GPU]
gpu = "vulkan"
render_target_path_vulkan = "fbo"
draw_resolution_scale_x = 1
draw_resolution_scale_y = 1
vsync = false
framerate_limit = 60
async_shader_compilation = true
occlusion_query = "fast"
readback_resolve = "none"
texture_point_snap = true

[General]
apply_patches = true
discord = false
priority_class = 1

[Vulkan]
vulkan_allow_present_mode_fifo_relaxed = true
vulkan_allow_present_mode_immediate = true
vulkan_allow_present_mode_mailbox = true
vulkan_validation = false
"@
        Set-Content -LiteralPath $ProfilePath -Value $TomlTemplate -Encoding UTF8
        return $ProfilePath
    }

    # --- DETECTION AUTOMATIQUE DU DOSSIER DE JEUX ---
    $GameFolderNames = @("XBLA", "Games", "ROMs", "ISOs", "Jeux")
    $GamesPath = $null
    foreach ($Root in $SearchRoots) {
        foreach ($FolderName in $GameFolderNames) {
            $Candidate = Join-Path $Root $FolderName
            if (Test-Path -LiteralPath $Candidate -PathType Container) {
                $GamesPath = $Candidate
                break
            }
        }
        if ($GamesPath) { break }
    }

    if (-not $GamesPath) {
        $GamesPath = $BaseDir
    }

    # --- RECHERCHE RECURSIVE MULTI-FORMATS ---
    $AllowedExt = @(".iso", ".xex", ".zar")
    $IgnoredFiles = @("desktop.ini", "thumbs.db", "readme", "license", "portable.txt", "gamecontrollerdb.txt")
    $IgnoredSubDirs = @("cache", "cache_host", "cache0", "cache1", "config", "patches", "shaders", "scratch", "screenshots")

    $RawFiles = @(Get-ChildItem -LiteralPath $GamesPath -File -Recurse -ErrorAction SilentlyContinue | Where-Object {
        $FullDirLower = $_.Directory.FullName.ToLower()

        $SkipTech = $false
        foreach ($Tech in $IgnoredSubDirs) {
            $TechPath = (Join-Path $EmuDir $Tech).ToLower()
            if ($FullDirLower -eq $TechPath -or $FullDirLower.StartsWith($TechPath + "\")) {
                $SkipTech = $true
                break
            }
        }
        if ($SkipTech) { return $false }

        if ($FullDirLower -eq $EmuDir.ToLower()) { return $false }

        $ext = $_.Extension.ToLower()
        $name = $_.Name.ToLower()

        if ($IgnoredFiles -contains $name) { return $false }
        if ($AllowedExt -contains $ext) { return $true }
        if ([string]::IsNullOrEmpty($ext) -and $_.Length -gt 1MB) { return $true }

        return $false
    })

    if ($RawFiles.Count -eq 0) {
        Write-Host ($R + "[ATTENTION] Aucun jeu compatible trouve dans : $GamesPath")
        Write-Host ($R + "            Verifiez que vos jeux (.iso, .xex, .zar ou XBLA) sont dans un sous-dossier (ex: Games ou XBLA).")
        Read-Host "Appuyez sur Entree pour quitter"
        exit 1
    }

    $GamesRootClean = $GamesPath.TrimEnd('\', '/')

    function Build-GameList {
        $Items = foreach ($File in $RawFiles) {
            $ParentDir = $File.Directory.FullName.TrimEnd('\', '/')
            $Ext = $File.Extension.ToLower()

            if ($ParentDir -ne $GamesRootClean -and $File.Directory.Name -notmatch '^[0-9A-Fa-f]{8}$') {
                $RawTitle = $File.Directory.Name
            } else {
                $RawTitle = $File.BaseName
            }

            $FormatTag = switch ($Ext) {
                ".iso"  { "[ISO]" }
                ".xex"  { "[XEX]" }
                ".zar"  { "[ZAR]" }
                default { "[XBLA]" }
            }

            $TitleId = Get-GameTitleId -File $File
            $HasProfile = $false
            $ProfilePath = $null
            if ($TitleId) {
                $CandidateCfg = Join-Path $ConfigDir "$TitleId.config.toml"
                if (Test-Path -LiteralPath $CandidateCfg -PathType Leaf) {
                    $HasProfile = $true
                    $ProfilePath = $CandidateCfg
                }
            }

            $Key = $RawTitle.ToLower()
            $CleanTitle = if ($GameTitles.ContainsKey($Key)) { $GameTitles[$Key] } else { $RawTitle }
            $CfgBadge = if ($HasProfile) { " [CFG]" } else { "" }
            $DisplayTitle = "$CleanTitle $FormatTag$CfgBadge"

            [PSCustomObject]@{
                Title       = $DisplayTitle
                CleanTitle  = $CleanTitle
                FileName    = $File.Name
                FullPath    = $File.FullName
                BaseName    = $RawTitle
                TitleId     = $TitleId
                HasProfile  = $HasProfile
                ProfilePath = $ProfilePath
            }
        }
        return @($Items | Sort-Object CleanTitle)
    }

    # --- ANIMATION 1 : BALAYAGE HAUT -> BAS ---
    try { Clear-Host } catch {}
    for ($y = 1; $y -le 24; $y++) {
        Write-Host ($BG_BLK + (" " * 84))
    }
    Start-Sleep -Milliseconds 80
    try { Clear-Host } catch {}
    for ($y = 1; $y -le 24; $y++) {
        Write-Host ($BG + $Y_TOP + (([string]$cTop) * 84) + $R)
        Start-Sleep -Milliseconds 15
    }

    # --- BANNIERE 3D XENIA CANARY ---
    function Show-Banner3D {
        $b8  = ([string]$cBlk) * 8
        $h66 = ([string]$cH) * 66
        $s68 = ([string]$cSh3) * 68
        $h4  = ([string]$cH) * 4
        $h2  = ([string]$cH) * 2

        Write-Host ($R + " " * 84)
        Write-Host ($R + "     " + $Y_TOP + "/\" + $Y_SHAD + $cSh3 + $R + "       " + $Y_TOP + "X E N I A   C A N A R Y   3 D   E D I T I O N" + $R)
        Write-Host ($R + "    " + $Y_TOP + "/" + $Y_MAIN + $cSh1 + $cSh1 + $Y_SHAD + "\" + $cSh3 + $R)
        Write-Host ($R + "   " + $Y_TOP + "|" + $Y_MAIN + $cSh2 + $cSh1 + $cSh1 + $cSh2 + $Y_SHAD + "|" + $cSh3 + $R)
        Write-Host ($R + "   " + $Y_TOP + "|" + $Y_MAIN + $cSh2 + $cSh1 + $cSh1 + $cSh2 + $Y_SHAD + "|" + $cSh3 + $R)
        Write-Host ($R + " " + $Y_TOP + $cTL + $cH + $cMB + $h4 + $cMB + $cH + $cTR + $Y_SHAD + $cSh3 + $R + "    " + $Y_TOP + $cTL + $h66 + $cTR + $R + "  ")
        Write-Host ($R + " " + $Y_TOP + $cV + $Y_MAIN + $b8 + $Y_SHAD + $cV + $cSh3 + $R + "    " + $Y_TOP + $cV + $Y_MAIN + "   XBOX 360 & XBLA PORTABLE LAUNCHER  //  CANARY EDITION 3D       " + $Y_SHAD + $cV + $cSh3 + $R + " ")
        Write-Host ($R + " " + $Y_SHAD + $cBL + $h2 + $cMT + $h2 + $cMT + $h2 + $cBR + $cSh3 + $R + "    " + $Y_SHAD + $cBL + $h66 + $cBR + $cSh3 + $R + " ")
        Write-Host ($R + "    " + $Y_MAIN + $cV + $Y_SHAD + $cSh2 + $cSh2 + $cV + $cSh3 + $R + "       " + $Y_DEEP + " " + $s68 + $R + " ")
        Write-Host ($R + "    " + $Y_SHAD + $cBL + $h2 + $cBR + $cSh3 + $R + "                                                                           ")
    }

    # --- GESTIONNAIRE DE PROFILS PAR JEU ---
    function Show-ProfileManager {
        param([array]$CurrentGames)

        while ($true) {
            $CurrentGames = Build-GameList
            try { Clear-Host } catch {}
            Show-Banner3D

            $ExistingProfiles = @()
            if (Test-Path -LiteralPath $ConfigDir -PathType Container) {
                $ExistingProfiles = @(Get-ChildItem -LiteralPath $ConfigDir -Filter "*.config.toml" -File -ErrorAction SilentlyContinue)
            }

            Write-Host ($R + "  " + $Y_TOP + $cTL + $Line78 + $cTR + $R + "  ")
            Write-Host ($R + "  " + $Y_TOP + $cV + $C_INFO + ("  GESTIONNAIRE DE PROFILS TOML PAR JEU  (" + $ExistingProfiles.Count + " profil(s) dans \config)").PadRight(78).Substring(0,78) + $Y_SHAD + $cV + $cSh3 + $R + " ")
            Write-Host ($R + "  " + $Y_TOP + $cML + $Line78 + $cMR + $cSh3 + $R + " ")

            for ($i = 0; $i -lt $CurrentGames.Count; $i++) {
                $G = $CurrentGames[$i]
                $TidDisplay = if ($G.TitleId) { $G.TitleId } else { "INCONNU " }
                $StatusTag  = if ($G.HasProfile) { "[PROFIL ACTIF]" } else { "[DEFAUT]      " }
                $ColorLine  = if ($G.HasProfile) { $G_NEO } else { $Y_MAIN }

                $RawLine = ("  [{0,2}] {1} | ID: {2} | {3}" -f ($i + 1), $G.CleanTitle.PadRight(36).Substring(0,36), $TidDisplay, $StatusTag)
                $PaddedLine = $RawLine.PadRight(78).Substring(0,78)
                Write-Host ($R + "  " + $Y_TOP + $cV + $ColorLine + $PaddedLine + $Y_SHAD + $cV + $cSh3 + $R + " ")
            }

            Write-Host ($R + "  " + $Y_TOP + $cML + $Line78 + $cMR + $cSh3 + $R + " ")
            Write-Host ($R + "  " + $Y_TOP + $cV + $Y_TOP + ("  [No] Creer/Ouvrir profil Intel/Vulkan  |  [D No] Supprimer  |  [0] Retour   ").PadRight(78).Substring(0,78) + $Y_SHAD + $cV + $cSh3 + $R + " ")
            Write-Host ($R + "  " + $Y_SHAD + $cBL + $Line78 + $cBR + $cSh3 + $R + " ")
            Write-Host ($R + "   " + $Y_DEEP + $Shad80 + $R + " ")
            Write-Host ($R + " " * 84)
            Write-Host ($R + "  " + $Y_TOP + $cTri + " " + $Y_MAIN + "Action profil (ex: 1, D 1, ou 0) : ") -NoNewline

            $SubChoice = (Read-Host).Trim()
            if ($SubChoice -eq "0" -or [string]::IsNullOrWhiteSpace($SubChoice)) { return }

            if ($SubChoice -match '^[Dd]\s*(\d+)$') {
                $Idx = [int]$Matches[1] - 1
                if ($Idx -ge 0 -and $Idx -lt $CurrentGames.Count) {
                    $Target = $CurrentGames[$Idx]
                    if ($Target.HasProfile -and $Target.ProfilePath) {
                        Remove-Item -LiteralPath $Target.ProfilePath -Force
                        Write-Host ($R + "`n  " + $Y_TOP + "[OK] Profil supprime : $($Target.TitleId).config.toml")
                    } else {
                        Write-Host ($R + "`n  " + $Y_TOP + "[!] Ce jeu n'a pas de profil specifique.")
                    }
                    Start-Sleep -Milliseconds 900
                }
                continue
            }

            if ($SubChoice -match '^\d+$') {
                $Idx = [int]$SubChoice - 1
                if ($Idx -ge 0 -and $Idx -lt $CurrentGames.Count) {
                    $Target = $CurrentGames[$Idx]
                    $Tid = $Target.TitleId

                    if (-not $Tid) {
                        Write-Host ($R + "`n  " + $Y_TOP + "[?] Title ID non detecte automatiquement pour $($Target.CleanTitle).")
                        Write-Host ($R + "  " + $Y_MAIN + "    Entrez le Title ID a 8 caracteres hex (ex: 584108D1) ou vide pour annuler : ") -NoNewline
                        $ManualTid = (Read-Host).Trim().ToUpper()
                        if ($ManualTid -match '^[0-9A-F]{8}$') {
                            $Tid = $ManualTid
                        } else {
                            Write-Host ($R + "  " + $Y_TOP + "[!] Title ID invalide, operation annulee.")
                            Start-Sleep -Milliseconds 900
                            continue
                        }
                    }

                    $CfgFile = Join-Path $ConfigDir "$Tid.config.toml"
                    if (-not (Test-Path -LiteralPath $CfgFile -PathType Leaf)) {
                        $CfgFile = New-IntelVulkanProfile -TitleId $Tid -GameTitle $Target.CleanTitle
                        Write-Host ($R + "`n  " + $G_NEO + "[OK] Profil Intel UHD / Vulkan cree : $Tid.config.toml")
                    } else {
                        Write-Host ($R + "`n  " + $C_INFO + "[INFO] Ouverture du profil existant : $Tid.config.toml")
                    }

                    Start-Process -FilePath "notepad.exe" -ArgumentList "`"$CfgFile`""
                    Start-Sleep -Milliseconds 700
                }
            }
        }
    }

    # --- MENU DE SELECTION 3D ---
    while ($true) {
        $GameList = Build-GameList
        $ProfileCount = @($GameList | Where-Object { $_.HasProfile }).Count

        try { Clear-Host } catch {}
        Show-Banner3D

        Write-Host ($R + "  " + $Y_TOP + $cTL + $Line78 + $cTR + $R + "  ")
        Write-Host ($R + "  " + $Y_TOP + $cV + $Y_MAIN + ("  EMU  : " + $EmuPath).PadRight(78).Substring(0,78) + $Y_SHAD + $cV + $cSh3 + $R + " ")
        Write-Host ($R + "  " + $Y_TOP + $cV + $Y_MAIN + ("  JEUX : " + $GamesPath + "  |  Profils actifs : $ProfileCount").PadRight(78).Substring(0,78) + $Y_SHAD + $cV + $cSh3 + $R + " ")
        Write-Host ($R + "  " + $Y_TOP + $cML + $Line78 + $cMR + $cSh3 + $R + " ")

        $Half = [Math]::Ceiling($GameList.Count / 2)
        for ($i = 0; $i -lt $Half; $i++) {
            $LeftGame = $GameList[$i]
            $LeftColor = if ($LeftGame.HasProfile) { $G_NEO } else { $Y_MAIN }
            $LeftText = ("  [{0,3}] {1}" -f ($i + 1), $LeftGame.Title).PadRight(39)
            if ($LeftText.Length -gt 39) { $LeftText = $LeftText.Substring(0, 38) + " " }

            $RightIndex = $i + $Half
            if ($RightIndex -lt $GameList.Count) {
                $RightGame = $GameList[$RightIndex]
                $RightColor = if ($RightGame.HasProfile) { $G_NEO } else { $Y_MAIN }
                $RightText = ("[{0,3}] {1}" -f ($RightIndex + 1), $RightGame.Title).PadRight(39)
                if ($RightText.Length -gt 39) { $RightText = $RightText.Substring(0, 38) + " " }
            } else {
                $RightColor = $Y_MAIN
                $RightText = " " * 39
            }

            Write-Host ($R + "  " + $Y_TOP + $cV + $LeftColor + $LeftText + $RightColor + $RightText + $Y_SHAD + $cV + $cSh3 + $R + " ")
        }

        $FooterInfo = ("  [0] Quitter   [P] Profils par jeu ($ProfileCount actifs)   [CFG = Profil dedie]  ").PadRight(78).Substring(0,78)
        Write-Host ($R + "  " + $Y_TOP + $cML + $Line78 + $cMR + $cSh3 + $R + " ")
        Write-Host ($R + "  " + $Y_TOP + $cV + $Y_TOP + $FooterInfo + $Y_SHAD + $cV + $cSh3 + $R + " ")
        Write-Host ($R + "  " + $Y_SHAD + $cBL + $Line78 + $cBR + $cSh3 + $R + " ")
        Write-Host ($R + "   " + $Y_DEEP + $Shad80 + $R + " ")
        Write-Host ($R + " " * 84)

        Write-Host ($R + "  " + $Y_TOP + $cTri + " " + $Y_MAIN + "Entrez le numero du jeu a lancer (ou [P] pour les profils) : ") -NoNewline
        $Choice = (Read-Host).Trim()

        if ($Choice -eq "0") {
            if ($UseAnsi) { Write-Host "$esc[0m" }
            exit 0
        }

        if ($Choice -match '^[Pp]$') {
            Show-ProfileManager -CurrentGames $GameList
            continue
        }

        if ($Choice -match '^\d+$' -and [int]$Choice -ge 1 -and [int]$Choice -le $GameList.Count) {
            $SelectedGame = $GameList[[int]$Choice - 1]
            $ProfileStatus = if ($SelectedGame.HasProfile) {
                "PROFIL DEDIE ACTIF ($($SelectedGame.TitleId).config.toml)"
            } else {
                "CONFIGURATION GLOBALE (xenia-canary.config.toml)"
            }

            try { Clear-Host } catch {}
            Write-Host ($BG_BLK + $Y_MAIN)
            Write-Host "  [XENIA CANARY PORTABLE] CHARGEMENT LABYRINTHE : $($SelectedGame.Title)"
            Write-Host ("  " + $G_NEO + "[CONFIG] " + $ProfileStatus + $Y_MAIN)
            Write-Host ""
            Write-Host ("  " + $cTL + $Line78 + $cTR)
            Write-Host ("  " + $cV + "  " + (([string]$cBlk) * 74) + "  " + $cV)
            Start-Sleep -Milliseconds 60
            Write-Host ("  " + $cV + "  " + (([string]$cBlk) * 70) + " " + $Y_TOP + ">>>" + $Y_MAIN + "  " + $cV)
            Write-Host ("  " + $cBL + $Line78 + $cBR)
            Write-Host ""
            Write-Host ("  " + $Y_TOP + "[OK] DEMARRAGE DE XENIA CANARY EN PLEIN ECRAN..." + $(if ($UseAnsi) { "$esc[0m" } else { "" }))
            Start-Sleep -Milliseconds 250

            Push-Location -LiteralPath $EmuDir
            try {
                Start-Process -FilePath $EmuPath -ArgumentList "--fullscreen", "`"$($SelectedGame.FullPath)`"" -WorkingDirectory $EmuDir -Wait
            } finally {
                Pop-Location
            }
        } else {
            Write-Host ($R + "`n  " + $Y_TOP + "[!] Choix invalide. Appuyez sur Entree pour recommencer...")
            Read-Host | Out-Null
        }
    }
}
catch {
    Write-Host ""
    Write-Host "==================================================================" -ForegroundColor Red
    Write-Host "[CRASH DETECTE] Une erreur a interrompu le script :" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Yellow
    Write-Host "Ligne : $($_.InvocationInfo.ScriptLineNumber)" -ForegroundColor Cyan
    Write-Host "==================================================================" -ForegroundColor Red
    Read-Host "Appuyez sur Entree pour fermer"
}
