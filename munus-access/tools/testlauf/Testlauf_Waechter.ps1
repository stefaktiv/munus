# Munus Testlauf - Wächter
#
# Startet Access mit dem Makro "Testlauf" (Anmeldung aus Testlauf.ini) und startet es neu,
# wenn Access abstürzt oder der Lauf hängen bleibt. Der Testlauf setzt nach jedem Neustart
# nach dem letzten erledigten Schritt fort und überspringt den Schritt, in dem er abgebrochen
# ist. Der Wächter endet, wenn der Lauf fertig ist (Fertig.txt im Laufordner).
#
# Aufruf (PowerShell, auch aus der Windows-Aufgabenplanung):
#   powershell.exe -ExecutionPolicy Bypass -File Testlauf_Waechter.ps1 -Datenbank "C:\Munus\Munus.accdb"
#
# Achtung: Bei einem Neustart werden alle laufenden Access-Instanzen beendet.

param(
    [Parameter(Mandatory = $true)][string]$Datenbank,
    [int]$Pruefsekunden = 60,          # Abstand der Prüfungen
    [int]$Stillstandminuten = 10       # ohne neuen Schritt so lange -> Access neu starten
)

$ordner = Join-Path (Split-Path $Datenbank -Parent) 'Testlauf'
$beginn = Get-Date
$neustarts = 0

function Laufordner {
    # Laufordner, in den seit dem Start des Wächters geschrieben wurde (neuer oder fortgesetzter Lauf)
    Get-ChildItem $ordner -Directory -Filter 'Lauf_*' -ErrorAction SilentlyContinue |
        Where-Object { (Test-Path (Join-Path $_.FullName 'Protokoll.csv')) -and
                       (Get-Item (Join-Path $_.FullName 'Protokoll.csv')).LastWriteTime -ge $beginn.AddMinutes(-1) } |
        Sort-Object Name | Select-Object -Last 1
}

function Access_starten {
    Get-Process MSACCESS -ErrorAction SilentlyContinue | Stop-Process -Force
    Start-Sleep 5
    Start-Process 'msaccess.exe' -ArgumentList ('"' + $Datenbank + '" /x Testlauf')
    Write-Host ((Get-Date -Format 'HH:mm:ss') + ' Access gestartet')
}

Access_starten
while ($true) {
    Start-Sleep $Pruefsekunden
    $lauf = Laufordner
    if ($lauf -and (Test-Path (Join-Path $lauf.FullName 'Fertig.txt'))) {
        Write-Host ((Get-Date -Format 'HH:mm:ss') + ' Testlauf fertig, Neustarts: ' + $neustarts)
        break
    }
    $access = Get-Process MSACCESS -ErrorAction SilentlyContinue
    $stillstand = $false
    if ($lauf) {
        $laufend = Join-Path $lauf.FullName 'Laufend.txt'
        if ((Test-Path $laufend) -and ((Get-Date) - (Get-Item $laufend).LastWriteTime).TotalMinutes -gt $Stillstandminuten) {
            $stillstand = $true
        }
    }
    elseif (((Get-Date) - $beginn).TotalMinutes -gt $Stillstandminuten) {
        $stillstand = $true      # Lauf hat gar nicht begonnen (z. B. Anmeldung fehlgeschlagen)
    }
    if (-not $access -or $stillstand) {
        $neustarts++
        Write-Host ((Get-Date -Format 'HH:mm:ss') + ' Neustart ' + $neustarts + $(if ($stillstand) { ' (Stillstand)' } else { ' (Access beendet)' }))
        Access_starten
    }
}
