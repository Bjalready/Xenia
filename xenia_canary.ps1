# ==============================================================================
# Script : Xenia-canary.ps1
# Thème  : Esthétique 3D Relief | Vert & Jaune Canari | .ISO strict
# ==============================================================================

# --- CONFIGURATION DES CHEMINS ---
$EmuPath = "E:\Emulators\Xenia\xenia_master\xenia.exe"
$IsoPath = "E:\Emulators\Xenia\XBLA"

# --- INITIALISATION DE LA CONSOLE POWERSHELL ---
$Host.UI.RawUI.WindowTitle = "Xenia Canary 3D - ISO Launcher"
$Host.UI.RawUI.BackgroundColor = "DarkGreen"
$Host.UI.RawUI.ForegroundColor = "Yellow"
Clear-Host

# --- PALETTE 3D ANSI 24-BIT (FOND VERT CANARI + DÉGRADÉS JAUNE 3D) ---
$esc    = [char]27
$BG     = "$esc[48;2;15;110;45m"      # Fond Vert Canari riche (#0F6E2D)
$BG_BLK = "$esc[48;2;8;25;12m"        # Fond Vert-Noir profond (animations)
$G_NEO  = "$esc[38;2;80;255;100m"     # Texte Vert lumineux

$Y_TOP  = "$esc[38;2;255;255;140m"    # Jaune pâle lumineux (arête 3D)
$Y_MAIN = "$esc[38;2;255;225;0m"      # Jaune Canari vif principal (#FFE100)
$Y_SHAD = "$esc[38;2;195;155;0m"      # Jaune doré sombre (extrusion 3D)
$Y_DEEP = "$esc[38;2;115;90;0m"       # Or profond (ombre portée dure)

$BOLD   = "$esc[1m"
$R      = "$esc[0m$BG$Y_MAIN$BOLD"

# --- DICTIONNAIRE DE TITRES (OPTIONNEL) ---
$GameTitles = @{}

# --- VÉRIFICATIONS INITIALES ---
if (-not (Test-Path -LiteralPath $EmuPath)) {
    Write-Host ($R + "[ERREUR] Exécutable Xenia Canary introuvable : $EmuPath")
    Read-Host "Appuyez sur Entrée pour quitter"
    exit 1
}

if (-not (Test-Path -LiteralPath $IsoPath)) {
    Write-Host ($R + "[ERREUR] Dossier ISO introuvable : $IsoPath")
    Read-Host "Appuyez sur Entrée pour quitter"
    exit 1
}

$EmuDir = Split-Path -Parent $EmuPath

# --- RECHERCHE DES JEUX (.ISO UNIQUEMENT) ---
$IsoFiles = Get-ChildItem -LiteralPath $IsoPath -File | Where-Object {
    $_.Extension.ToLower() -eq ".iso"
}

if ($IsoFiles.Count -eq 0) {
    Write-Host ($R + "[ATTENTION] Aucun fichier .iso trouvé dans : $IsoPath")
    Read-Host "Appuyez sur Entrée pour quitter"
    exit 1
}

$GameList = foreach ($File in $IsoFiles) {
    $Key = $File.BaseName.ToLower()
    $Title = if ($GameTitles.ContainsKey($Key)) { $GameTitles[$Key] } else { $File.BaseName }
    [PSCustomObject]@{
        Title    = $Title
        FileName = $File.Name
        FullPath = $File.FullName
        BaseName = $File.BaseName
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
    Write-Host ($BG + $Y_TOP + ("▀" * 84) + $R)
    Start-Sleep -Milliseconds 15
}

# --- BANNIÈRE 3D XENIA CANARY ---
function Show-Banner3D {
    Write-Host ($R + " " * 84)
    Write-Host ($R + "     " + $Y_TOP + "/\" + $Y_SHAD + "▓" + $R + "       " + $Y_TOP + "██╗  ██╗███████╗███╗   ██╗██╗ █████╗      ██████╗ █████╗ ███╗   ██╗" + $R + "  ")
    Write-Host ($R + "    " + $Y_TOP + "/" + $Y_MAIN + "░░" + $Y_SHAD + "\▓" + $R + "      " + $Y_TOP + "╚██╗██╔╝██╔════╝████╗  ██║██║██╔══██╗    ██╔════╝██╔══██╗████╗  ██║" + $R + "  ")
    Write-Host ($R + "   " + $Y_TOP + "|" + $Y_MAIN + "▒░░▒" + $Y_SHAD + "|▓" + $R + "      " + $Y_MAIN + " ╚███╔╝ █████╗  ██╔██╗ ██║██║███████║    ██║     ███████║██╔██╗ ██║" + $R + "  ")
    Write-Host ($R + "   " + $Y_TOP + "|" + $Y_MAIN + "▒░░▒" + $Y_SHAD + "|▓" + $R + "      " + $Y_MAIN + " ██╔██╗ ██╔══╝  ██║╚██╗██║██║██╔══██║    ██║     ██╔══██║██║╚██╗██║" + $R + "  ")
    Write-Host ($R + "   " + $Y_TOP + "|" + $Y_MAIN + "▒░░▒" + $Y_SHAD + "|▓" + $R + "      " + $Y_SHAD + "██╔╝ ██╗███████╗██║ ╚████║██║██║  ██║    ╚██████╗██║  ██║██║ ╚████║" + $R + "  ")
    Write-Host ($R + "   " + $Y_TOP + "|" + $Y_MAIN + "▒░░▒" + $Y_SHAD + "|▓" + $R + "      " + $Y_DEEP + "╚═╝  ╚═╝╚══════╝╚═╝  ╚═══╝╚═╝╚═╝  ╚═╝     ╚═════╝╚═╝  ╚═╝╚═╝  ╚═══╝" + $R + "  ")
    Write-Host ($R + " " + $Y_TOP + "╔═╩════╩═╗" + $Y_SHAD + "▓" + $R + "    " + $Y_TOP + "╔══════════════════════════════════════════════════════════════════╗" + $R + "  ")
    Write-Host ($R + " " + $Y_TOP + "║" + $Y_MAIN + "████████" + $Y_SHAD + "║▓" + $R + "    " + $Y_TOP + "║" + $Y_MAIN + "      XBOX 360 & XBLA ISO LAUNCHER  //  CANARY EDITION 3D         " + $Y_SHAD + "║▓" + $R + " ")
    Write-Host ($R + " " + $Y_SHAD + "╚══╦══╦══╝▓" + $R + "    " + $Y_SHAD + "╚══════════════════════════════════════════════════════════════════╝▓" + $R + " ")
    Write-Host ($R + "    " + $Y_MAIN + "║" + $Y_SHAD + "▒▒║▓" + $R + "       " + $Y_DEEP + " ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓" + $R + " ")
    Write-Host ($R + "    " + $Y_SHAD + "╚══╝▓" + $R + "                                                                           ")
}

# --- MENU DE SÉLECTION 3D ---
while ($true) {
    Clear-Host
    Show-Banner3D

    Write-Host ($R + "  " + $Y_TOP + "╔══════════════════════════════════════════════════════════════════════════════╗" + $R + "  ")
    Write-Host ($R + "  " + $Y_TOP + "║" + $Y_MAIN + ("  EMU : " + $EmuPath).PadRight(78).Substring(0,78) + $Y_SHAD + "║▓" + $R + " ")
    Write-Host ($R + "  " + $Y_TOP + "║" + $Y_MAIN + ("  ISO : " + $IsoPath).PadRight(78).Substring(0,78) + $Y_SHAD + "║▓" + $R + " ")
    Write-Host ($R + "  " + $Y_TOP + "╠══════════════════════════════════════════════════════════════════════════════╣▓" + $R + " ")

    $Half = [Math]::Ceiling($GameList.Count / 2)
    for ($i = 0; $i -lt $Half; $i++) {
        $LeftText = ("  [{0,3}] {1}" -f ($i + 1), $GameList[$i].Title).PadRight(39)
        if ($LeftText.Length -gt 39) { $LeftText = $LeftText.Substring(0, 38) + " " }

        $RightIndex = $i + $Half
        if ($RightIndex -lt $GameList.Count) {
            $RightText = ("[{0,3}] {1}" -f ($RightIndex + 1), $GameList[$RightIndex].Title).PadRight(39)
            if ($RightText.Length -gt 39) { $RightText = $RightText.Substring(0, 38) + " " }
        } else {
            $RightText = " " * 39
        }

        Write-Host ($R + "  " + $Y_TOP + "║" + $Y_MAIN + $LeftText + $RightText + $Y_SHAD + "║▓" + $R + " ")
    }

    $FooterInfo = ("  [0] Quitter                                       ($($GameList.Count) ISO disponibles)  ").PadRight(78).Substring(0,78)
    Write-Host ($R + "  " + $Y_TOP + "╠══════════════════════════════════════════════════════════════════════════════╣▓" + $R + " ")
    Write-Host ($R + "  " + $Y_TOP + "║" + $Y_TOP + $FooterInfo + $Y_SHAD + "║▓" + $R + " ")
    Write-Host ($R + "  " + $Y_SHAD + "╚══════════════════════════════════════════════════════════════════════════════╝▓" + $R + " ")
    Write-Host ($R + "   " + $Y_DEEP + "▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓" + $R + " ")
    Write-Host ($R + " " * 84)

    Write-Host ($R + "  " + $Y_TOP + "► " + $Y_MAIN + "Entrez le numéro du jeu à lancer : ") -NoNewline
    $Choice = Read-Host

    if ($Choice -eq "0") {
        Write-Host "$esc[0m"
        exit 0
    }

    if ($Choice -match '^\d+$' -and [int]$Choice -ge 1 -and [int]$Choice -le $GameList.Count) {
        $SelectedGame = $GameList[[int]$Choice - 1]
        
        # --- ANIMATION 2 : LABYRINTHE VERT & JAUNE CANARI ---
        Clear-Host
        Write-Host ($BG_BLK + $Y_MAIN)
        Write-Host "  [XENIA CANARY] CHARGEMENT LABYRINTHE : $($SelectedGame.Title)"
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
        Write-Host ("  ║  ███            ██       ███      ███       ███      ███       ███   " + $Y_TOP + ">>>" + $Y_MAIN + "  ║")
        Write-Host "  ╚══════════════════════════════════════════════════════════════════════════════╝"
        Write-Host ""
        Write-Host ("  " + $Y_TOP + "[OK] DEMARRAGE DE XENIA CANARY EN PLEIN ECRAN...$esc[0m")
        Start-Sleep -Milliseconds 250

        Push-Location -LiteralPath $EmuDir
        try {
            & $EmuPath --fullscreen $SelectedGame.FullPath | Out-Null
        } finally {
            Pop-Location
        }
    } else {
        Write-Host ($R + "`n  " + $Y_TOP + "[!] Choix invalide. Appuyez sur Entrée pour recommencer...")
        Read-Host | Out-Null
    }
}
