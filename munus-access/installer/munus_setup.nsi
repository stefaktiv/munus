; Munus – Installationsprogramm für das Access-Frontend (NSIS 3)
;
; Übersetzen (im Ordner installer):
;   makensis munus_setup.nsi
; Eigene Fassung, z. B. für einen bestimmten Verband mit eigenem Dateiordner:
;   makensis /DLOKAL=lokal\Beispiel /DVERBAND="Musterjugendverband" /DOUTFILE=Munus-Setup-Beispiel.exe munus_setup.nsi
;
; Welche Dateien wohin gehören, steht in README.md und lokal\LIESMICH.md.
; Datenbankdateien (.accde) und das Treiberpaket kommen nie ins Repository.

Unicode true
ManifestDPIAware true
RequestExecutionLevel admin
SetCompressor /SOLID lzma

;--------------------------------------------------------------------------------------------
; Einstellungen (beim Übersetzen mit /D… änderbar)

!define /ifndef LOKAL        "lokal"
!define /ifndef VERSION      "1"
!define /ifndef OUTFILE      "Munus-Setup.exe"
!define /ifndef HIBISCUS_URL "https://www.willuhn.de/products/hibiscus/"
!define /ifndef ODBC_URL     "https://learn.microsoft.com/de-de/sql/connect/odbc/download-odbc-driver-for-sql-server"

!define UNINST_KEY      "Software\Microsoft\Windows\CurrentVersion\Uninstall\Munus"
!define ACTIVESETUP_KEY "Software\Microsoft\Active Setup\Installed Components\Munus"
!define TRUST_KEY       "Software\Microsoft\Office\16.0\Access\Security\Trusted Locations\Munus"
!define TRUST_KEY_REG   "HKEY_CURRENT_USER\${TRUST_KEY}"
!define FONTS_KEY       "Software\Microsoft\Windows NT\CurrentVersion\Fonts"
!define ODBC_TREIBER    "ODBC Driver 18 for SQL Server"
!define ODBC_KEY        "SOFTWARE\ODBC\ODBCINST.INI\${ODBC_TREIBER}"
!define SCHRIFT_DATEI   "LibreBarcode39-Regular.ttf"
!define SCHRIFT_NAME    "Libre Barcode 39 Regular (TrueType)"
!define BENUTZER_SID    "*S-1-5-32-545"   ; Gruppe „Benutzer“, unabhängig von der Sprache

;--------------------------------------------------------------------------------------------
; Dateien, die beim Übersetzen vorhanden sein müssen bzw. dürfen

!if /FileExists "${LOKAL}\Munus.accde"
!else
  !error "Datei ${LOKAL}\Munus.accde fehlt. Siehe installer\README.md."
!endif

!if /FileExists "${LOKAL}\Update.accde"
  !define MIT_UPDATE
!else
  !warning "${LOKAL}\Update.accde fehlt: Munus kann dann keine Updates einspielen."
!endif

!if /FileExists "${LOKAL}\Schulung\Munus.accde"
  !define MIT_SCHULUNG
!endif

!if /FileExists "${LOKAL}\msodbcsql_x64.msi"
  !define MIT_ODBC_MSI
!endif

;--------------------------------------------------------------------------------------------
; Allgemein

!ifdef VERBAND
  Name "Munus (${VERBAND})"
!else
  Name "Munus"
!endif
OutFile "${OUTFILE}"
InstallDir "C:\Munus"
BrandingText "Munus ${VERSION}"
ShowInstDetails show
ShowUninstDetails show

!include "MUI2.nsh"
!include "LogicLib.nsh"
!include "FileFunc.nsh"
!include "WinMessages.nsh"
!include "x64.nsh"

Var Ersetzen          ; 1 = vorhandene Munus.accde ersetzen
Var AccessExe         ; Pfad zu MSACCESS.EXE, leer wenn nicht gefunden

;--------------------------------------------------------------------------------------------
; Oberfläche

!define MUI_ICON   "munus.ico"
!define MUI_UNICON "munus.ico"
!define MUI_ABORTWARNING
!define MUI_COMPONENTSPAGE_SMALLDESC

!define MUI_WELCOMEPAGE_TEXT "Dieses Programm installiert das Access-Frontend von Munus auf diesem Rechner.$\r$\n$\r$\nVoraussetzung ist Microsoft Access (Microsoft 365 bzw. Office 2016 oder neuer). Die Daten liegen auf einem MS SQL Server; die Verbindung wird nach der Installation in Munus eingetragen.$\r$\n$\r$\nBitte schließen Sie Munus, bevor Sie fortfahren."
!insertmacro MUI_PAGE_WELCOME
; Lizenz von Munus (GNU AGPL 3.0) anzeigen; Fremdbestandteile mit eigener Lizenz nennt der Text darunter
!define MUI_LICENSEPAGE_TEXT_TOP "Munus ist freie Software unter der GNU Affero General Public License, Version 3."
!define MUI_LICENSEPAGE_TEXT_BOTTOM "Mit „Annehmen“ erkennen Sie die Lizenz an. Die Barcode-Schrift steht unter der SIL Open Font License; für den ODBC-Treiber gelten die Lizenzbedingungen von Microsoft, die vor seiner Installation angezeigt werden."
!insertmacro MUI_PAGE_LICENSE "..\LICENSE"
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_COMPONENTS
!insertmacro MUI_PAGE_INSTFILES
!define MUI_FINISHPAGE_TEXT "Munus ist installiert.$\r$\n$\r$\nBeim ersten Start die Verbindung zum SQL Server eintragen (Tabelle „Verbindungseinstellungen“, siehe Dokumentation zur Inbetriebnahme).$\r$\n$\r$\nBenutzer, die sich erst später an diesem Rechner anmelden, erhalten den vertrauenswürdigen Speicherort bei ihrer nächsten Anmeldung."
!insertmacro MUI_PAGE_FINISH

!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES

!insertmacro MUI_LANGUAGE "German"

VIProductVersion "${VERSION}.0.0.0"
VIAddVersionKey /LANG=${LANG_GERMAN} "ProductName"     "Munus"
VIAddVersionKey /LANG=${LANG_GERMAN} "ProductVersion"  "${VERSION}"
VIAddVersionKey /LANG=${LANG_GERMAN} "FileVersion"     "${VERSION}"
VIAddVersionKey /LANG=${LANG_GERMAN} "FileDescription" "Installationsprogramm für Munus"
VIAddVersionKey /LANG=${LANG_GERMAN} "CompanyName"     "Munus"
VIAddVersionKey /LANG=${LANG_GERMAN} "LegalCopyright"  "Munus"

;--------------------------------------------------------------------------------------------
; Hilfsmakros und -funktionen

; Optionale Begleitdatei aus ${LOKAL}\Dateien übernehmen (nur wenn beim Übersetzen vorhanden)
!macro OptionaleDatei NAME
  !if /FileExists "${LOKAL}\Dateien\${NAME}"
    File "${LOKAL}\Dateien\${NAME}"
  !endif
!macroend

; Wie oben, aber eine vorhandene Datei nicht überschreiben (Vorlagen, die angepasst sein können).
; Fehlt die Datei in ${LOKAL}\Dateien, wird die neutrale Vorlage aus ..\vorlagen genommen.
!macro OptionaleVorlage NAME
  !if /FileExists "${LOKAL}\Dateien\${NAME}"
    SetOverwrite off
    File "${LOKAL}\Dateien\${NAME}"
    SetOverwrite on
  !else if /FileExists "..\vorlagen\${NAME}"
    SetOverwrite off
    File "..\vorlagen\${NAME}"
    SetOverwrite on
  !endif
!macroend

!macro OptionaleDateiEntfernen NAME
  !if /FileExists "${LOKAL}\Dateien\${NAME}"
    Delete "$INSTDIR\${NAME}"
  !endif
!macroend

; Warnen, wenn Munus im Ordner geöffnet ist (Sperrdatei von Access vorhanden)
!macro MunusGeschlossen UN
Function ${UN}MunusGeschlossen
  ${While} ${FileExists} "$INSTDIR\Munus.laccdb"
    MessageBox MB_ABORTRETRYIGNORE|MB_ICONEXCLAMATION "Munus scheint noch geöffnet zu sein (Datei Munus.laccdb vorhanden).$\r$\n$\r$\nBitte Munus auf diesem Rechner schließen und „Wiederholen“ wählen. „Ignorieren“ setzt trotzdem fort." /SD IDIGNORE IDRETRY weiter IDIGNORE ende
    Abort
    weiter:
  ${EndWhile}
  ende:
FunctionEnd
!macroend
!insertmacro MunusGeschlossen ""
!insertmacro MunusGeschlossen "un."

; Internetseite mit den Rechten des angemeldeten Benutzers öffnen (nicht als Administrator)
Function InternetseiteOeffnen
  Exch $0
  Exec '"$WINDIR\explorer.exe" "$0"'
  Pop $0
FunctionEnd

; Pfad für eine .reg-Datei aufbereiten: jeden Backslash verdoppeln
Function RegPfad
  Exch $0
  Push $1
  Push $2
  Push $3
  StrCpy $1 ""
  StrCpy $3 0
  ${Do}
    StrCpy $2 $0 1 $3
    ${If} $2 == ""
      ${ExitDo}
    ${EndIf}
    ${If} $2 == "\"
      StrCpy $1 "$1\\"
    ${Else}
      StrCpy $1 "$1$2"
    ${EndIf}
    IntOp $3 $3 + 1
  ${Loop}
  StrCpy $0 $1
  Pop $3
  Pop $2
  Pop $1
  Exch $0
FunctionEnd

; $0 = 1, wenn der ODBC-Treiber installiert ist (auf 64-Bit-Windows in beiden Varianten,
; weil Access als 32- oder 64-Bit-Programm installiert sein kann)
Function OdbcVorhanden
  StrCpy $0 0
  ClearErrors
  ReadRegStr $1 HKLM "${ODBC_KEY}" "Driver"
  ${If} ${Errors}
  ${OrIf} $1 == ""
    Return
  ${EndIf}
  ${If} ${RunningX64}
    SetRegView 32
    ClearErrors
    ReadRegStr $1 HKLM "${ODBC_KEY}" "Driver"
    SetRegView 64
    ${If} ${Errors}
    ${OrIf} $1 == ""
      Return
    ${EndIf}
  ${EndIf}
  StrCpy $0 1
FunctionEnd

Function OdbcHinweis
  MessageBox MB_YESNO|MB_ICONEXCLAMATION "Munus braucht den ${ODBC_TREIBER}. Er ist auf diesem Rechner nicht (vollständig) installiert und liegt diesem Installationsprogramm nicht bei.$\r$\n$\r$\nSoll die Downloadseite von Microsoft geöffnet werden? Auf 64-Bit-Windows das Paket für x64 wählen." /SD IDNO IDNO ende
  Push "${ODBC_URL}"
  Call InternetseiteOeffnen
  ende:
FunctionEnd

; Pfad zu MSACCESS.EXE in $AccessExe (leer, wenn Access nicht gefunden wurde)
Function AccessSuchen
  ReadRegStr $AccessExe HKLM "SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\MSACCESS.EXE" ""
  ${If} $AccessExe == ""
  ${AndIf} ${RunningX64}
    SetRegView 32
    ReadRegStr $AccessExe HKLM "SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\MSACCESS.EXE" ""
    SetRegView 64
  ${EndIf}
  ${If} $AccessExe != ""
  ${AndIfNot} ${FileExists} "$AccessExe"
    StrCpy $AccessExe ""
  ${EndIf}
FunctionEnd

; Vorhandene Datei ersetzen? Ergebnis in $Ersetzen
Function FrontendErsetzen
  Exch $0   ; Pfad der Datei
  StrCpy $Ersetzen 1
  ${If} ${FileExists} "$0"
    MessageBox MB_YESNO|MB_ICONQUESTION "$0 ist bereits vorhanden.$\r$\n$\r$\nSoll die Datei ersetzt werden? Dabei gehen die lokal gespeicherten Verbindungseinstellungen (Server, Login) verloren und müssen neu eingetragen werden.$\r$\n$\r$\n„Nein“ behält die vorhandene Datei." /SD IDNO IDYES ende
    StrCpy $Ersetzen 0
  ${EndIf}
  ende:
  Pop $0
FunctionEnd

;--------------------------------------------------------------------------------------------
; Start

Function .onInit
  SetShellVarContext all
  ${If} ${RunningX64}
    SetRegView 64
  ${EndIf}
  ; Bei erneuter Installation den bisherigen Ordner vorschlagen
  ReadRegStr $0 HKLM "${UNINST_KEY}" "InstallLocation"
  ${If} $0 != ""
    StrCpy $INSTDIR $0
  ${EndIf}
FunctionEnd

Function un.onInit
  SetShellVarContext all
  ${If} ${RunningX64}
    SetRegView 64
  ${EndIf}
FunctionEnd

;--------------------------------------------------------------------------------------------
; Bestandteile

Section "Munus" SecMunus
  SectionIn RO
  Call MunusGeschlossen
  SetOutPath "$INSTDIR"

  DetailPrint "Installiere Munus ..."
  Push "$INSTDIR\Munus.accde"
  Call FrontendErsetzen
  ${If} $Ersetzen == 1
    File "${LOKAL}\Munus.accde"
  ${Else}
    DetailPrint "Vorhandene Munus.accde bleibt erhalten."
  ${EndIf}
!ifdef MIT_UPDATE
  File "${LOKAL}\Update.accde"
!endif
  File "munus.ico"
  File "/oname=LICENSE.txt" "..\LICENSE"

  ; Begleitdateien, soweit beim Übersetzen vorhanden
  !insertmacro OptionaleDatei "Handbuch_Munus.pdf"
  !insertmacro OptionaleDatei "Vertragsunterlagen.pdf"
  !insertmacro OptionaleVorlage "Serienbrief.xltx"
  !insertmacro OptionaleVorlage "Vorlage_Datenimport_Mitarbeiter.xlsx"
  !insertmacro OptionaleVorlage "Verband offizielles Schreiben.dotx"
  !insertmacro OptionaleVorlage "Verband Fahrtkostenabrechnung.dotx"

  CreateDirectory "$INSTDIR\Anmeldungen"
  CreateDirectory "$INSTDIR\Dokumente"
  CreateDirectory "$INSTDIR\Vorlagen"

  ; Access legt im Ordner die Sperrdatei an und speichert Anmeldungen, Dokumente und
  ; Vorlagen: alle Benutzer brauchen Schreibrechte
  DetailPrint "Setze Schreibrechte für alle Benutzer ..."
  nsExec::ExecToLog '"$SYSDIR\icacls.exe" "$INSTDIR" /grant ${BENUTZER_SID}:(OI)(CI)M /T /C /Q'
  Pop $0

  ; Vertrauenswürdiger Speicherort (Office 2016 und neuer, Microsoft 365: Version 16.0).
  ; Für den angemeldeten Benutzer sofort, für alle anderen bei der nächsten Anmeldung
  ; über Active Setup mit derselben .reg-Datei.
  DetailPrint "Richte vertrauenswürdigen Speicherort ein ..."
  WriteRegStr   HKCU "${TRUST_KEY}" "Path" "$INSTDIR\"
  WriteRegDWORD HKCU "${TRUST_KEY}" "AllowSubfolders" 1
  WriteRegStr   HKCU "${TRUST_KEY}" "Description" "Munus"

  Push "$INSTDIR\"
  Call RegPfad
  Pop $1
  FileOpen $0 "$INSTDIR\Munus_Speicherort.reg" w
  FileWriteWord $0 0xFEFF
  FileWriteUTF16LE $0 "Windows Registry Editor Version 5.00$\r$\n$\r$\n"
  FileWriteUTF16LE $0 "[${TRUST_KEY_REG}]$\r$\n"
  FileWriteUTF16LE $0 '"Path"="$1"$\r$\n'
  FileWriteUTF16LE $0 '"AllowSubfolders"=dword:00000001$\r$\n'
  FileWriteUTF16LE $0 '"Description"="Munus"$\r$\n'
  FileClose $0

  WriteRegStr   HKLM "${ACTIVESETUP_KEY}" "" "Munus"
  WriteRegStr   HKLM "${ACTIVESETUP_KEY}" "StubPath" '"$SYSDIR\reg.exe" import "$INSTDIR\Munus_Speicherort.reg"'
  WriteRegStr   HKLM "${ACTIVESETUP_KEY}" "Version" "${VERSION},0,0,0"
  WriteRegDWORD HKLM "${ACTIVESETUP_KEY}" "IsInstalled" 1

  CreateDirectory "$SMPROGRAMS\Munus"
  CreateShortCut "$SMPROGRAMS\Munus\Munus.lnk" "$INSTDIR\Munus.accde" "" "$INSTDIR\munus.ico" 0
SectionEnd

!ifdef MIT_SCHULUNG
Section "Schulungsdatenbank" SecSchulung
  DetailPrint "Installiere Schulungsdatenbank ..."
  SetOutPath "$INSTDIR\Schulung"
  Push "$INSTDIR\Schulung\Munus.accde"
  Call FrontendErsetzen
  ${If} $Ersetzen == 1
    File "${LOKAL}\Schulung\Munus.accde"
  ${EndIf}
  !if /FileExists "${LOKAL}\Schulung\Update.accde"
    File "${LOKAL}\Schulung\Update.accde"
  !endif
  CreateDirectory "$INSTDIR\Schulung\Anmeldungen"
  CreateDirectory "$INSTDIR\Schulung\Dokumente"
  CreateDirectory "$INSTDIR\Schulung\Vorlagen"
  CreateShortCut "$SMPROGRAMS\Munus\Munus (Schulung).lnk" "$INSTDIR\Schulung\Munus.accde" "" "$INSTDIR\munus.ico" 0
SectionEnd
!endif

Section "${ODBC_TREIBER}" SecODBC
  Call OdbcVorhanden
  ${If} $0 == 1
    DetailPrint "${ODBC_TREIBER} ist bereits installiert."
    Return
  ${EndIf}
!ifdef MIT_ODBC_MSI
  ${If} ${IsNativeAMD64}
    DetailPrint "Installiere ${ODBC_TREIBER} ..."
    InitPluginsDir
    File "/oname=$PLUGINSDIR\msodbcsql.msi" "${LOKAL}\msodbcsql_x64.msi"
    ${If} ${Silent}
      ; Stille Installation (/S, z. B. Verteilung durch den Administrator): Wer sie startet,
      ; nimmt die Lizenzbedingungen von Microsoft für den Treiber an.
      ExecWait '"$SYSDIR\msiexec.exe" /i "$PLUGINSDIR\msodbcsql.msi" /quiet /norestart IACCEPTMSODBCSQLLICENSETERMS=YES' $1
    ${Else}
      ; Sonst zeigt das Installationsprogramm von Microsoft seine Lizenzbedingungen selbst an.
      ; Lehnt der Benutzer ab, endet es mit 1602 (abgebrochen).
      ExecWait '"$SYSDIR\msiexec.exe" /i "$PLUGINSDIR\msodbcsql.msi" /norestart' $1
    ${EndIf}
    ${If} $1 = 3010
    ${OrIf} $1 = 1641
      SetRebootFlag true
    ${ElseIf} $1 = 1602
      DetailPrint "Installation des Treibers abgebrochen."
      MessageBox MB_OK|MB_ICONEXCLAMATION "Der ${ODBC_TREIBER} wurde nicht installiert. Munus braucht ihn für die Verbindung zum SQL Server; Sie können ihn später von der Downloadseite von Microsoft installieren." /SD IDOK
    ${ElseIf} $1 <> 0
      DetailPrint "Installation des Treibers fehlgeschlagen (Rückgabewert $1)."
      MessageBox MB_OK|MB_ICONEXCLAMATION "Der ${ODBC_TREIBER} konnte nicht installiert werden (Rückgabewert $1)." /SD IDOK
    ${EndIf}
    Return
  ${EndIf}
!endif
  Call OdbcHinweis
SectionEnd

Section "Barcode-Schrift (Libre Barcode 39)" SecSchrift
  ${If} ${FileExists} "$FONTS\${SCHRIFT_DATEI}"
    DetailPrint "Schrift Libre Barcode 39 ist bereits installiert."
  ${Else}
    DetailPrint "Installiere Schrift Libre Barcode 39 ..."
    SetOutPath "$FONTS"
    File "..\docs\schriften\${SCHRIFT_DATEI}"
    WriteRegStr HKLM "${FONTS_KEY}" "${SCHRIFT_NAME}" "${SCHRIFT_DATEI}"
    System::Call 'gdi32::AddFontResource(t "$FONTS\${SCHRIFT_DATEI}") i .r0'
    SendMessage ${HWND_BROADCAST} ${WM_FONTCHANGE} 0 0 /TIMEOUT=5000
  ${EndIf}
  ; Lizenz der Schrift (SIL Open Font License) gehört zur Weitergabe
  SetOutPath "$INSTDIR"
  File "/oname=Libre_Barcode_39_Lizenz.txt" "..\docs\schriften\OFL.txt"
SectionEnd

Section "Verknüpfung auf dem Desktop" SecDesktop
  CreateShortCut "$DESKTOP\Munus.lnk" "$INSTDIR\Munus.accde" "" "$INSTDIR\munus.ico" 0
SectionEnd

Section "Verknüpfung „Komprimieren und reparieren“" SecWartung
  Call AccessSuchen
  ${If} $AccessExe == ""
    DetailPrint "Access wurde nicht gefunden; keine Verknüpfung zum Komprimieren angelegt."
  ${Else}
    CreateShortCut "$SMPROGRAMS\Munus\Munus komprimieren und reparieren.lnk" "$AccessExe" '"$INSTDIR\Munus.accde" /compact' "$INSTDIR\munus.ico" 0
  ${EndIf}
SectionEnd

Section /o "Hibiscus Online-Banking (Internetseite öffnen)" SecHibiscus
  ; Hibiscus wird nicht mitgeliefert: Es wird mit Jameica installiert und regelmäßig
  ; aktualisiert. Hier nur der Weg zur Internetseite.
  MessageBox MB_YESNO|MB_ICONQUESTION "Hibiscus (Onlinebanking mit Jameica) wird nicht mit Munus installiert.$\r$\n$\r$\nSoll die Internetseite von Hibiscus geöffnet werden, um die aktuelle Version herunterzuladen?" /SD IDNO IDNO ende
  Push "${HIBISCUS_URL}"
  Call InternetseiteOeffnen
  ende:
SectionEnd

; Zum Schluss: Deinstallation eintragen (Größe nach allen Bestandteilen)
Section "-Abschluss"
  SetOutPath "$INSTDIR"
  WriteUninstaller "$INSTDIR\Deinstallieren.exe"
  CreateShortCut "$SMPROGRAMS\Munus\Munus deinstallieren.lnk" "$INSTDIR\Deinstallieren.exe"

  ${GetSize} "$INSTDIR" "/S=0K" $0 $1 $2
  WriteRegStr   HKLM "${UNINST_KEY}" "DisplayName" "Munus"
  WriteRegStr   HKLM "${UNINST_KEY}" "DisplayVersion" "${VERSION}"
  WriteRegStr   HKLM "${UNINST_KEY}" "DisplayIcon" "$INSTDIR\munus.ico"
  WriteRegStr   HKLM "${UNINST_KEY}" "Publisher" "Munus"
  WriteRegStr   HKLM "${UNINST_KEY}" "InstallLocation" "$INSTDIR"
  WriteRegStr   HKLM "${UNINST_KEY}" "UninstallString" '"$INSTDIR\Deinstallieren.exe"'
  WriteRegStr   HKLM "${UNINST_KEY}" "QuietUninstallString" '"$INSTDIR\Deinstallieren.exe" /S'
  WriteRegDWORD HKLM "${UNINST_KEY}" "EstimatedSize" $0
  WriteRegDWORD HKLM "${UNINST_KEY}" "NoModify" 1
  WriteRegDWORD HKLM "${UNINST_KEY}" "NoRepair" 1
SectionEnd

;--------------------------------------------------------------------------------------------
; Beschreibungen auf der Seite „Komponenten auswählen“

!insertmacro MUI_FUNCTION_DESCRIPTION_BEGIN
  !insertmacro MUI_DESCRIPTION_TEXT ${SecMunus}    "Munus (Access-Frontend), Ordner für Anmeldungen, Dokumente und Vorlagen, Schreibrechte für alle Benutzer, vertrauenswürdiger Speicherort und Startmenü."
!ifdef MIT_SCHULUNG
  !insertmacro MUI_DESCRIPTION_TEXT ${SecSchulung} "Zweite Munus-Datei für Schulungen im Unterordner Schulung, mit eigener Verknüpfung im Startmenü."
!endif
  !insertmacro MUI_DESCRIPTION_TEXT ${SecODBC}     "Treiber für die Verbindung zum MS SQL Server. Wird übersprungen, wenn er schon installiert ist."
  !insertmacro MUI_DESCRIPTION_TEXT ${SecSchrift}  "Freie Schrift für die Barcodes in Anmeldungen, Freizeittickets und Teilnehmerlisten (SIL Open Font License)."
  !insertmacro MUI_DESCRIPTION_TEXT ${SecDesktop}  "Verknüpfung zu Munus auf dem Desktop aller Benutzer."
  !insertmacro MUI_DESCRIPTION_TEXT ${SecWartung}  "Verknüpfung im Startmenü, mit der Access die Munus-Datei komprimiert und repariert."
  !insertmacro MUI_DESCRIPTION_TEXT ${SecHibiscus} "Öffnet die Internetseite von Hibiscus (Onlinebanking mit Jameica). Hibiscus wird nicht mitgeliefert."
!insertmacro MUI_FUNCTION_DESCRIPTION_END

;--------------------------------------------------------------------------------------------
; Deinstallation
;
; Entfernt werden die installierten Programmdateien, Verknüpfungen und Registry-Einträge.
; Eigene Daten bleiben stehen: Anmeldungen, Dokumente, Vorlagen und angepasste Vorlagen im
; Programmordner. Die Barcode-Schrift und der ODBC-Treiber bleiben installiert, weil auch
; andere Programme sie nutzen können.

Section "Uninstall"
  Call un.MunusGeschlossen

  Delete "$SMPROGRAMS\Munus\Munus.lnk"
  Delete "$SMPROGRAMS\Munus\Munus (Schulung).lnk"
  Delete "$SMPROGRAMS\Munus\Munus komprimieren und reparieren.lnk"
  Delete "$SMPROGRAMS\Munus\Munus deinstallieren.lnk"
  RMDir  "$SMPROGRAMS\Munus"
  Delete "$DESKTOP\Munus.lnk"

  Delete "$INSTDIR\Munus.accde"
  Delete "$INSTDIR\Munus.laccdb"
  Delete "$INSTDIR\Update.accde"
  Delete "$INSTDIR\munus.ico"
  Delete "$INSTDIR\Munus_Speicherort.reg"
  Delete "$INSTDIR\Libre_Barcode_39_Lizenz.txt"
  Delete "$INSTDIR\LICENSE.txt"
  !insertmacro OptionaleDateiEntfernen "Handbuch_Munus.pdf"
  !insertmacro OptionaleDateiEntfernen "Vertragsunterlagen.pdf"

  Delete "$INSTDIR\Schulung\Munus.accde"
  Delete "$INSTDIR\Schulung\Munus.laccdb"
  Delete "$INSTDIR\Schulung\Update.accde"
  RMDir  "$INSTDIR\Schulung\Anmeldungen"
  RMDir  "$INSTDIR\Schulung\Dokumente"
  RMDir  "$INSTDIR\Schulung\Vorlagen"
  RMDir  "$INSTDIR\Schulung"

  ; Nur leere Ordner entfernen
  RMDir "$INSTDIR\Anmeldungen"
  RMDir "$INSTDIR\Dokumente"
  RMDir "$INSTDIR\Vorlagen"

  DeleteRegKey HKCU "${TRUST_KEY}"
  DeleteRegKey HKLM "${ACTIVESETUP_KEY}"
  DeleteRegKey HKLM "${UNINST_KEY}"

  Delete "$INSTDIR\Deinstallieren.exe"
  RMDir  "$INSTDIR"
  ${If} ${FileExists} "$INSTDIR\*.*"
    DetailPrint "Der Ordner $INSTDIR enthält noch eigene Dateien und bleibt erhalten."
  ${EndIf}
SectionEnd
