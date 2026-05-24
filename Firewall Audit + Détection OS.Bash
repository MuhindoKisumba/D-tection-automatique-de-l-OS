<#
==============================================
 Script : Firewall Audit + Détection OS
 Auteur : Muhindo Kisumba
 Description :
 - Détecte automatiquement l’OS cible
 - Effectue plusieurs tests firewall
 - Génère un rapport complet
==============================================
#>

param (
    [Parameter(Mandatory=$true)]
    [string]$Target
)

# ==============================
# Variables
# ==============================

$Date   = Get-Date -Format "yyyy-MM-dd_HH-mm"
$Report = "firewall_report_$Date.txt"

# ==============================
# Vérification Nmap
# ==============================

if (!(Get-Command nmap -ErrorAction SilentlyContinue)) {
    Write-Host " Nmap n'est pas installé."
    exit
}

# ==============================
# Début Rapport
# ==============================

"==================================" | Tee-Object $Report
"  FIREWALL AUDIT + OS DETECTION" | Tee-Object -Append $Report
" Cible : $Target" | Tee-Object -Append $Report
" Date  : $Date" | Tee-Object -Append $Report
"==================================" | Tee-Object -Append $Report

# ==============================
# Détection automatique de l’OS
# ==============================

"`n[1] Détection automatique de l'OS" | Tee-Object -Append $Report

$nmapOS = nmap -O -Pn $Target

$nmapOS | Tee-Object -Append $Report

# Extraction simple OS
if ($nmapOS -match "Linux") {
    $DetectedOS = "Linux"
}
elseif ($nmapOS -match "Windows") {
    $DetectedOS = "Windows"
}
elseif ($nmapOS -match "FreeBSD") {
    $DetectedOS = "FreeBSD"
}
elseif ($nmapOS -match "Cisco") {
    $DetectedOS = "Cisco Device"
}
else {
    $DetectedOS = "OS inconnu"
}

"`n OS détecté : $DetectedOS" | Tee-Object -Append $Report

# ==============================
# Scan TCP SYN
# ==============================

"`n[2] Scan TCP SYN" | Tee-Object -Append $Report

nmap -sS -Pn -p 1-1000 $Target |
Tee-Object -Append $Report

# ==============================
# Détection ports filtrés
# ==============================

"`n[3] Détection des ports filtrés" | Tee-Object -Append $Report

nmap -sA -Pn $Target |
Tee-Object -Append $Report

# ==============================
# Scan UDP
# ==============================

"`n[4] Scan UDP Firewall" | Tee-Object -Append $Report

nmap -sU --top-ports 50 $Target |
Tee-Object -Append $Report

# ==============================
# Détection Firewall / IDS
# ==============================

"`n[5] Détection Firewall & IDS" | Tee-Object -Append $Report

nmap -sV --script firewall-bypass,firewall-detect $Target |
Tee-Object -Append $Report

# ==============================
# Analyse Basique
# ==============================

"`n[6] Analyse de sécurité" | Tee-Object -Append $Report

$OpenPorts = (nmap -Pn $Target | Select-String "open").Count
$FilteredPorts = (nmap -Pn $Target | Select-String "filtered").Count

" Ports ouverts  : $OpenPorts" | Tee-Object -Append $Report
" Ports filtrés  : $FilteredPorts" | Tee-Object -Append $Report

if ($FilteredPorts -gt $OpenPorts) {
    "  Firewall semble efficace" | Tee-Object -Append $Report
}
else {
    "  Firewall potentiellement faible" | Tee-Object -Append $Report
}

# ==============================
# Fin
# ==============================

"`n==================================" | Tee-Object -Append $Report
"  Audit terminé" | Tee-Object -Append $Report
"  Rapport : $Report" | Tee-Object -Append $Report
"==================================" | Tee-Object -Append $Report
