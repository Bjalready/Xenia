# ==============================================================================
# Script : Xenia-edge.ps1
# Thème  : Esthétique 3D Relief | Fond Vert Fluo + Écriture Orange | .ISO strict
# ==============================================================================

# --- CONFIGURATION DES CHEMINS (MODE PORTABLE) ---
$BaseDir = $PSScriptRoot
$EmuPath = Join-Path $BaseDir "xenia_edge.exe"
$IsoPath = Join-Path (Split-Path -Parent $BaseDir) "XBLA"

# --- INITIALISATION DE LA CONSOLE POWERSHELL ---
$Host.UI.RawUI.WindowTitle = "Xenia Edge 3D - ISO Launcher"
$Host.UI.RawUI.BackgroundColor = "Green"
$Host.UI.RawUI.ForegroundColor = "DarkYellow"
Clear-Host

# --- PALETTE 3D ANSI 24-BIT (FOND VERT FLUO + DÉGRADÉS ORANGE 3D) ---
$esc    = [char]27
$BG     = "$esc[48;2;57;255;20m"      # Fond Vert Fluo (#39FF14)
$BG_BLK = "$esc[48;2;10;15;10m"      # Fond Noir profond (animations)
$G_NEO  = "$esc[38;2;57;255;20m"      # Texte Vert Fluo

$O_TOP  = "$esc[38;2;255;155;0m"      # Orange clair (reflet / arête lumineuse 3D)
$O_MAIN = "$esc[38;2;255;75;0m"       # Orange principal vif
$O_SHAD = "$esc[38;2;165;35;0m"       # Orange sombre (ombre portée / extrusion 3D)
$O_DEEP = "$esc[38;2;95;20;0m"        # Brun-orange profond (ombre dure)

$BOLD   = "$esc[1m"
$R      = "$esc[0m$BG$O_MAIN$BOLD"

# --- DICTIONNAIRE DE TITRES (OPTIONNEL) ---
$GameTitles = @{}

# --- VÉRIFICATIONS INITIALES ---
if (-not (Test-Path -LiteralPath $EmuPath)) {
    Write-Host ($R + "[ERREUR] Exécutable Xenia introuvable : $EmuPath")
    Read-Host "Appuyez sur Entrée pour quitter"
    exit 1
}

if (-not (Test-Path -LiteralPath $IsoPath)) {
    Write-Host ($R + "[ERREUR] Dossier ISO introuvable : $IsoPath")
    Read-Host "Appuyez sur Entrée pour quitter"
    exit 1
}

$EmuDir = Split-Path -Parent $EmuPath

# --- RECHERCHE DES JEUX (.ISO + XBLA DÉMATÉRIALISÉS) ---
$AllowedExts = @(".iso", ".xex", ".zar", ".god")

$GameFiles = Get-ChildItem -LiteralPath $IsoPath -Recurse -File | Where-Object {
    $ext = $_.Extension.ToLower()
    # Accepte les formats classiques (.iso, .xex, .zar, .god)
    # OU les conteneurs XBLA sans extension (taille > 1 Mo pour ignorer les petits fichiers systeme)
    ($AllowedExts -contains $ext) -or ([string]::IsNullOrEmpty($ext) -and $_.Length -gt 1MB)
}

if ($GameFiles.Count -eq 0) {
    Write-Host ($R + "[ATTENTION] Aucun jeu compatible trouvé dans : $IsoPath")
    Read-Host "Appuyez sur Entrée pour quitter"
    exit 1
}

$GameList = foreach ($File in $GameFiles) {
    # Si le fichier XBLA n'a pas d'extension et porte un nom hexadecimal (ex: 5841099D),
    # on utilise le nom du dossier parent comme titre s'il n'est pas directement a la racine de XBLA
    $RawName = if ([string]::IsNullOrEmpty($File.Extension) -and $File.Directory.FullName -ne $IsoPath) {
        $File.Directory.Name
    } else {
        $File.BaseName
    }

    $Key = $RawName.ToLower()
    $Title = if ($GameTitles.ContainsKey($Key)) { $GameTitles[$Key] } else { $RawName }

    [PSCustomObject]@{
        Title    = $Title
        FileName = $File.Name
        FullPath = $File.FullName
        BaseName = $RawName
    }
}
$GameList = @($GameList | Sort-Object Title)

# --- ANIMATION 1 : BALAYAGE HAUT -> BAS ---
Clear-Host
for ($y = 1; $y -le 24; $y++) {
    Write-Host ($BG_BLK + (" " * 84))
}
Start-Sleep -Milliseconds 80
Clear-Host
for ($y = 1; $y -le 24; $y++) {
    Write-Host ($BG + $O_TOP + ("▀" * 84) + $R)
    Start-Sleep -Milliseconds 15
}

# --- BANNIÈRE 3D ---
function Show-Banner3D {
    Write-Host ($R + " " * 84)
    Write-Host ($R + "      " + $O_TOP + "/\" + $O_SHAD + "▓" + $R + "        " + $O_TOP + "██╗  ██╗███████╗███╗   ██╗██╗ █████╗     ███████╗██████╗  ██████╗ ███████╗" + $R + "  ")
    Write-Host ($R + "     " + $O_TOP + "/" + $O_MAIN + "░░" + $O_SHAD + "\▓" + $R + "       " + $O_TOP + "╚██╗██╔╝██╔════╝████╗  ██║██║██╔══██╗    ██╔════╝██╔══██╗██╔════╝ ██╔════╝" + $R + "  ")
    Write-Host ($R + "    " + $O_TOP + "|" + $O_MAIN + "▒░░▒" + $O_SHAD + "|▓" + $R + "       " + $O_MAIN + " ╚███╔╝ █████╗  ██╔██╗ ██║██║███████║    █████╗  ██║  ██║██║  ███╗█████╗  " + $R + "  ")
    Write-Host ($R + "    " + $O_TOP + "|" + $O_MAIN + "▒░░▒" + $O_SHAD + "|▓" + $R + "       " + $O_MAIN + " ██╔██╗ ██╔══╝  ██║╚██╗██║██║██╔══██║    ██╔══╝  ██║  ██║██║   ██║██╔══╝  " + $R + "  ")
    Write-Host ($R + "    " + $O_TOP + "|" + $O_MAIN + "▒░░▒" + $O_SHAD + "|▓" + $R + "       " + $O_SHAD + "██╔╝ ██╗███████╗██║ ╚████║██║██║  ██║    ███████╗██████╔╝╚██████╔╝███████╗" + $R + "  ")
    Write-Host ($R + "    " + $O_TOP + "|" + $O_MAIN + "▒░░▒" + $O_SHAD + "|▓" + $R + "       " + $O_DEEP + "╚═╝  ╚═╝╚══════╝╚═╝  ╚═══╝╚═╝╚═╝  ╚═╝    ╚══════╝╚═════╝  ╚═════╝ ╚══════╝" + $R + "  ")
    Write-Host ($R + "  " + $O_TOP + "╔═╩════╩═╗" + $O_SHAD + "▓" + $R + "     " + $O_TOP + "╔══════════════════════════════════════════════════════════════════════╗" + $R + "  ")
    Write-Host ($R + "  " + $O_TOP + "║" + $O_MAIN + "████████" + $O_SHAD + "║▓" + $R + "     " + $O_TOP + "║" + $O_MAIN + "        XBOX 360 & XBLA ISO LAUNCHER  //  3D POWERSHELL EDITION       " + $O_SHAD + "║▓" + $R + " ")
    Write-Host ($R + "  " + $O_SHAD + "╚══╦══╦══╝▓" + $R + "     " + $O_SHAD + "╚══════════════════════════════════════════════════════════════════════╝▓" + $R + " ")
    Write-Host ($R + "     " + $O_MAIN + "║" + $O_SHAD + "▒▒║▓" + $R + "        " + $O_DEEP + " ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓" + $R + " ")
    Write-Host ($R + "     " + $O_SHAD + "╚══╝▓" + $R + "                                                                           ")
}

# --- MENU DE SÉLECTION 3D ---
while ($true) {
    Clear-Host
    Show-Banner3D

    Write-Host ($R + "  " + $O_TOP + "╔══════════════════════════════════════════════════════════════════════════════╗" + $R + "  ")
    Write-Host ($R + "  " + $O_TOP + "║" + $O_MAIN + ("  EMU : " + $EmuPath).PadRight(78).Substring(0,78) + $O_SHAD + "║▓" + $R + " ")
    Write-Host ($R + "  " + $O_TOP + "║" + $O_MAIN + ("  ISO : " + $IsoPath).PadRight(78).Substring(0,78) + $O_SHAD + "║▓" + $R + " ")
    Write-Host ($R + "  " + $O_TOP + "╠══════════════════════════════════════════════════════════════════════════════╣▓" + $R + " ")

    $Half = [Math]::Ceiling($GameList.Count / 2)
    for ($i = 0; $i -lt $Half; $i++) {
        $LeftText = ("  [{0,2}] {1}" -f ($i + 1), $GameList[$i].Title).PadRight(39)
        if ($LeftText.Length -gt 39) { $LeftText = $LeftText.Substring(0, 38) + " " }

        $RightIndex = $i + $Half
        if ($RightIndex -lt $GameList.Count) {
            $RightText = ("[{0,2}] {1}" -f ($RightIndex + 1), $GameList[$RightIndex].Title).PadRight(39)
            if ($RightText.Length -gt 39) { $RightText = $RightText.Substring(0, 38) + " " }
        } else {
            $RightText = " " * 39
        }

        Write-Host ($R + "  " + $O_TOP + "║" + $O_MAIN + $LeftText + $RightText + $O_SHAD + "║▓" + $R + " ")
    }

    $FooterInfo = ("  [0] Quitter                                       ($($GameList.Count) ISO disponibles)  ").PadRight(78).Substring(0,78)
    Write-Host ($R + "  " + $O_TOP + "╠══════════════════════════════════════════════════════════════════════════════╣▓" + $R + " ")
    Write-Host ($R + "  " + $O_TOP + "║" + $O_TOP + $FooterInfo + $O_SHAD + "║▓" + $R + " ")
    Write-Host ($R + "  " + $O_SHAD + "╚══════════════════════════════════════════════════════════════════════════════╝▓" + $R + " ")
    Write-Host ($R + "   " + $O_DEEP + "▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓" + $R + " ")
    Write-Host ($R + " " * 84)

    Write-Host ($R + "  " + $O_TOP + "► " + $O_MAIN + "Entrez le numéro du jeu à lancer : ") -NoNewline
    $Choice = Read-Host

    if ($Choice -eq "0") {
        Write-Host "$esc[0m"
        exit 0
    }

    if ($Choice -match '^\d+$' -and [int]$Choice -ge 1 -and [int]$Choice -le $GameList.Count) {
        $SelectedGame = $GameList[[int]$Choice - 1]
        
        # --- ANIMATION 2 : LABYRINTHE NOIR & VERT ---
        Clear-Host
        Write-Host ($BG_BLK + $G_NEO)
        Write-Host "  [XENIA EDGE] CHARGEMENT LABYRINTHE : $($SelectedGame.Title)"
        Write-Host ""
        Write-Host "  ╔══════════════════════════════════════════════════════════════════════════════╗"
        Write-Host "  ║  ███  ████████████████  ████████████████  ████████████████  ████████████  ║"
        Start-Sleep -Milliseconds 40
        Write-Host "  ║  ███  ███          ███  ███          ███  ███          ███  ███      ███  ║"
        Start-Sleep -Milliseconds 40
        Write-Host "  ║  ███       ███  ███          ███  ███          ███  ███          ██       ║"
        Start-Sleep -Milliseconds 40
        Write-Host "  ║  █████████████  ████████████████  ████████████████  ████████████████████  ║"
        Start-Sleep -Milliseconds 40
        Write-Host ("  ║  ███            ██       ███      ███       ███      ███       ███   " + $O_TOP + ">>>" + $G_NEO + "  ║")
        Write-Host "  ╚══════════════════════════════════════════════════════════════════════════════╝"
        Write-Host ""
        Write-Host ("  " + $O_TOP + "[OK] DEMARRAGE DE XENIA EDGE EN PLEIN ECRAN...$esc[0m")
        Start-Sleep -Milliseconds 250

                       Push-Location -LiteralPath $EmuDir
        try {
            $proc = Start-Process -FilePath $EmuPath -ArgumentList "--fullscreen `"$($SelectedGame.FullPath)`"" -PassThru
            $code = '[DllImport("user32.dll")] public static extern short GetAsyncKeyState(int vKey);'
            $api = Add-Type -MemberDefinition $code -Name 'W32' -Namespace 'Native' -PassThru -ErrorAction SilentlyContinue
            while (-not $proc.HasExited) {
                if ($api -and (($api::GetAsyncKeyState(0x1B) -band 0x8000) -ne 0)) {
                    Stop-Process -Id $proc.Id -Force -ErrorAction SilentlyContinue
                    break
                }
                Start-Sleep -Milliseconds 100
            }
        } finally {
            Pop-Location
        }
    } else {
        Write-Host ($R + "`n  " + $O_DEEP + "[!] Choix invalide. Appuyez sur Entrée pour recommencer...")
        Read-Host | Out-Null
    }
}
