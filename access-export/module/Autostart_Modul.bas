Option Compare Database
Option Explicit

Public Const cstrCmdBar = "Kontextmenü1"


'---------------------------------------------------------------------------------------
' Prozedur       : Autostart
' Autor          : Stefan
' Datum          : 16.05.2017
' Beschreibung   : Code, der nach dem Start der Datenbank ausgeführt wird
'---------------------------------------------------------------------------------------
'
Sub Autostart()


Dim intBenutzer_ID As Integer
Dim strIP_Nummer As String


On Error GoTo sprFehler


'Connection-String zurücksetzen
strSQLOLEDB = ""

'Auflösung prüfen
Call Bildschirmauflösung_prüfen

'Das Startmodul ausblenden
DoCmd.Close acForm, "Startbildschirm", acSaveNo


'Beim Neustart der Datenbank, die Standardverbindung aktivieren
Call Standardverbindung_aktivieren


'Zuerst einmal die Verbindung mit dem SQL-Server überprüfen
If Verbindungstest = False Then
   
   strIP_Nummer = DLookup("Verb_Server", "Verbindungseinstellungen", "Verb_aktiv=-1")
   
   
   'Rückfragen, ob alternative Verbindungsdaten für die Verbindung verwendet werden sollen
   Select Case Meldung("Es besteht keine Verbindung zum SQL-Server " & strIP_Nummer & vbCrLf & vbCrLf & _
                      "Soll versucht werden mit anderen Verbindungseinstellungen eine Verbindung herzustellen?" & vbCrLf & vbCrLf & _
                      "Anderenfalls wird die Datenbank jetzt geschlossen." & vbCrLf & vbCrLf & _
                      "(Ggf. besteht keine Internetverbindung oder VPN-Verbindung zum Server)", vbYesNo + vbQuestion, _
                      "Keine Verbindung zum Server " & strIP_Nummer)
                      
          'Abbrechen und Datenbank schließen
          Case vbNo
               Application.Quit
               
          End Select
   
   
   'Es soll versucht werden eine alternative Verbindung aufzubauen
   DoCmd.OpenForm "Datenbankverbindung", acNormal, , , acFormEdit, acWindowNormal
   Exit Sub
   
   End If


'15.03.2023 Prüfen, ob nur eine einzige Einstellungsvariante in der Datenbank vorhanden ist
If SPCount("DE_ID", "Datenbankeinstellungen", "DE_ID>0") = 1 Then
          
   'Falls es nur eine Einstellungsvariante gibt, prüfen, ob die Datenbank von einer Privatperson genutzt wird
   If SPLookup("DE_DB_Nutzungsart", "Datenbankeinstellungen", "DE_ID>0") = 11 Then
      
      'Nutzung durch eine Privatperson - Standardbenutzer holen
      If SPRecordsource("Prod_Datenbankanmeldung", "", Environ("Username"), Environ("Userdomain")) = "" Then GoTo sprFehler
      intBenutzer_ID = DLookup("Benutzer_ID", "ptProd_Datenbankanmeldung", "Benutzer_ID>0")
      
      'Jetzt das Hauptmenü schließen, falls es noch geöffnet ist
      If isloaded("Hauptmenü") = True Then DoCmd.Close acForm, "Hauptmenü", acSaveNo
      
      'Jetzt den Code aufrufen, der zum Start der Datenbank ausgeführt werden soll
      Call Datenbankstart(intBenutzer_ID)
      
      Exit Sub
      
      End If
   End If



'Datengrundlage für das Startmenü erstellen
If SPRecordsource("Prod_Datenbankanmeldung", "", Environ("Username"), Environ("Userdomain")) = "" Then GoTo sprFehler


'Das Formular mit der Datenbankanmeldung aufrufen
DoCmd.OpenForm "Datenbankanmeldung", acNormal, , , acFormEdit, acWindowNormal




On Error GoTo 0
Exit Sub

sprFehler:


If TempVars("Benutzer_Entwickler").Value = -1 And TempVars("Frontend_gesperrt").Value = False Then
   Debug.Print Err.Description
   Stop
   Resume Next
   End If
   
Call Fehler("Autostart_Modul", "Autostart", 0, Err.Description)



End Sub




'---------------------------------------------------------------------------------------
' Prozedur        : Datenbankstart
' Autor           : Stefan
' Datum           : 04.03.2021
' Letzte Änderung : 04.03.2021
' Beschreibung    :
'---------------------------------------------------------------------------------------
'
Public Sub Datenbankstart(intBenutzer_ID As Integer)
On Error GoTo sprFehler


Dim strAufrufpfad As String
Dim strVersionDatum As String
Dim strVersionZusatz As String
Dim strBibeltext As String

Dim intVersionsnummer As Integer
Dim intInterneVersionsnummer As Integer




'Die temporären Variablen befüllen
If Benutzereinstellungen_laden(CLng(intBenutzer_ID)) = False Then Exit Sub


'Debug.Print "Fehlerprüfung 3"



'Die Variable übernehmen, ob die Datenbank gesperrt ist
TempVars("Frontend_gesperrt").Value = DLookup("FE_gesperrt", "Frontendeinstellungen", "FE_ID=1")

'Debug.Print "Fehlerprüfung 4"

'Die Datengrundlage für die Liste der Verbände im Hauptmenü erstellen
If SPRecordsource("Prod_Aufruf_VER", "_Liste", TempVars("VER_ID").Value, 2) = "" Then GoTo sprFehler


'Debug.Print "Fehlerprüfung 5"

'Katalogwerte für die Freizeitart erstellen
If SPRecordsource("Prod_Aufruf_Katalogwerte", "_2", 1, 2) = "" Then GoTo sprFehler

'Debug.Print "Fehlerprüfung 6"


'Katalogwerte für den Status der Anmeldung erstellen
If SPRecordsource("Prod_Aufruf_Katalogwerte", "_3", 1, 3) = "" Then GoTo sprFehler

'Katalogwerte für die Arbeitsbereiche und Funktionen in Verbänden sowie die Art der Verbände erstellen
If SPRecordsource("Prod_Aufruf_Katalogwerte", "_6", 1, 6) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_Katalogwerte", "_7", 1, 7) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_Katalogwerte", "_7K", 5, 7) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_Katalogwerte", "_42", 1, 42) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_Katalogwerte", "_43", 1, 43) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_Katalogwerte", "_44", 1, 44) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_Katalogwerte", "_45", 1, 45) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_Katalogwerte", "_46", 1, 46) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_VER", "_Liste", 99, 2) = "" Then GoTo sprFehler

'Debug.Print "Fehlerprüfung 7"

'Katalogwerte für den Gemeindebezirk erstellen
If SPRecordsource("Prod_Aufruf_Katalogwerte", "_9", 1, 9) = "" Then GoTo sprFehler

'Katalogwerte für die Länder der Adressen erstellen
If SPRecordsource("Prod_Aufruf_Katalogwerte", "_10", 1, 10) = "" Then GoTo sprFehler


'Debug.Print "Fehlerprüfung 8"

'Katalogwerte für die Religionen erstellen
If SPRecordsource("Prod_Aufruf_Katalogwerte", "_11", 1, 11) = "" Then GoTo sprFehler

'Katalogwerte für die Konfessionen erstellen
If SPRecordsource("Prod_Aufruf_Katalogwerte", "_12", 1, 12) = "" Then GoTo sprFehler

'Katalogwerte für die Personenprofile erstellen
If SPRecordsource("Prod_Aufruf_Katalogwerte", "_13", 1, 13) = "" Then GoTo sprFehler

'Debug.Print "Fehlerprüfung 9"


'Katalogwerte für den Hinweiston des Benutzerprofils erstellen
If SPRecordsource("Prod_Aufruf_Katalogwerte", "_14", 1, 14) = "" Then GoTo sprFehler

'Katalogwerte für die Art und Rechtsform von Organisationen erstellen
If SPRecordsource("Prod_Aufruf_Katalogwerte", "_15", 1, 15) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_Katalogwerte", "_16", 1, 16) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_Katalogwerte", "_17", 1, 17) = "" Then GoTo sprFehler


'Debug.Print "Fehlerprüfung 10"

'Katalogwerte für die Art der Qualifikation und Stufe erstellen
If SPRecordsource("Prod_Aufruf_Katalogwerte", "_18", 1, 18) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_Katalogwerte", "_19", 1, 19) = "" Then GoTo sprFehler


'Debug.Print "Fehlerprüfung 11"


'Katalogwerte für das Geschlecht von Personen erstellen
If SPRecordsource("Prod_Aufruf_Katalogwerte", "_23", 1, 23) = "" Then GoTo sprFehler

'Katalogwerte für die Bundesländer, Bezirke und Kreise erstellen
If SPRecordsource("Prod_Aufruf_Katalogwerte", "_29", 1, 29) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_Katalogwerte", "_30", 1, 30) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_Katalogwerte", "_31", 1, 31) = "" Then GoTo sprFehler


'Katalogwerte für die Jugendring-Funktionen erstellen, falls diese aktiviert sind
If TempVars("DE_JUR_anzeigen").Value = True Then
   If SPRecordsource("Prod_Aufruf_Katalogwerte", "_37", 1, 37) = "" Then GoTo sprFehler
   If SPRecordsource("Prod_Aufruf_Katalogwerte", "_38", 1, 38) = "" Then GoTo sprFehler
   End If


'Katalogwerte für die Beziehungen zwischen Personen erstellen
If SPRecordsource("Prod_Aufruf_Katalogwerte", "_41", 1, 41) = "" Then GoTo sprFehler


'Debug.Print "Fehlerprüfung 12"

'Datengrundlage für das Importmenü laden
If SPRecordsource("Prod_Aufruf_Anmeldung_Import", "", "Ohne_Parameter") = "" Then Exit Sub


'Datengrundlage für Kalendereinträge laden
If SPRecordsource("Prod_Suche_Kalendereinträge", "", 1, Null, SQLDatum(Format(Date - 21, "yyyy-mm-dd")), SQLDatum(Format(Date + 56, "yyyy-mm-dd"))) = "" Then Exit Sub


'Debug.Print "Fehlerprüfung 13"

'Und jetzt das gecachte Ribbon erneuern
If Not gobjRibbon Is Nothing Then gobjRibbon.Invalidate

'Debug.Print "Fehlerprüfung 14"

'Jetzt das Hauptmenü für den entsprechenden User öffnen
DoCmd.OpenForm "Hauptmenü", acNormal, , , acFormEdit, acWindowNormal

'Debug.Print "Fehlerprüfung 15"

'Die Überschrift des Hauptmenüs anpassen
Call Datenbanktitel_ändern

'Debug.Print "Fehlerprüfung 16"

'Schließen-Button deaktivieren
CloseButtonState False


'Debug.Print "Fehlerprüfung 17"

'Den Standard-Verband setzen
Forms("Hauptmenü").Unterformular_VER.Form.VER_Name.Value = TempVars("VER_ID").Value



'Debug.Print "Fehlerprüfung 18"


'Prüfen, welche Office-Produkte installiert sind
Call Officeversionen

'Debug.Print "Fehlerprüfung 19"

'*** Auf Updates prüfen ***
intVersionsnummer = SPMax("Version_Nr", "Version", "Version_Nr>0")
intInterneVersionsnummer = DMax("Versionsnr_Nr", "Versionsnummer")


Select Case intVersionsnummer
   
       'Die Version des Frontends ist veraltet
       Case Is > intInterneVersionsnummer
                                 
            'Erst einmal prüfen, ob die Update-Datei überhaupt vorhanden ist
            If Dir$(Application.CurrentProject.Path & "\Update.accde") = "" Then
               If Dir$(Application.CurrentProject.Path & "\Update.accdb") = "" Then
                  Meldung "Fehler! Die Update-Datenbank 'Update.accdb' bzw. 'Update.accde' wurde nicht im Hauptverzeichnis gefunden!", vbExclamation
                  Exit Sub
                  End If
               End If
             
            
            'Jetzt das Update anbieten
            Select Case Meldung("Ein Update des Datebank-Frontends ist vorhanden!" & vbCrLf & vbCrLf & _
                   "Soll das aktuelle Frontend geschlossen und das Update heruntergeladen werden?", _
                   vbQuestion + vbYesNo, "Update vorhanden!")
          
                   Case vbYes
                        Meldung "Access wird nun beendet und die Updatedatenbank gestartet..." & vbCrLf & vbCrLf & _
                               "Bitte starten Sie den Updatevorgang dem Button 'Update'.", vbInformation
                         
                        
                        If Dir$(Application.CurrentProject.Path & "\Update.accde") <> "" Then
                           
                           'Aufrufpfad der Updatedatenbank zusammenstellen
                           strAufrufpfad = SysCmd(acSysCmdAccessDir) & "msaccess.exe " & Chr(34) & Application.CurrentProject.Path & "\Update.accde " & Chr(34) & "/cmd " & CStr(intInterneVersionsnummer)
                           
                           Else
                           
                           'Aufrufpfad der Updatedatenbank zusammenstellen
                           strAufrufpfad = SysCmd(acSysCmdAccessDir) & "msaccess.exe " & Chr(34) & Application.CurrentProject.Path & "\Update.accdb " & Chr(34) & "/cmd " & CStr(intInterneVersionsnummer)
                           
                           End If
                         
                         
                        'Jetzt die Updatedatenbank aufrufen
                        Shell strAufrufpfad, vbNormalFocus
              
                        'Access beenden
                        Application.Quit
                   
               
                   Case vbNo
                        Debug.Print "Updatevorgang abgelehnt!"
          
                   End Select
                    
                    
       'Die Version des Frontends entspricht der aktuellen Version
       Case Is = intInterneVersionsnummer
                    
            'Wenn kein Update verfügbar ist, dann prüfen, ob der Update-Hinweis schon angezeigt wurde
            If DLookup("Versionsnr_Gelesen", "Versionsnummer", "Versionsnr_ID=1") <> True Then
                
               'Jetzt die Datenquelle erstellen
               If SPRecordsource("Prod_Aufruf_Version", "", "Ohne_Parameter") = "" Then GoTo sprFehler
                
               'Der Update-Hinweis wurde noch nicht angezeigt - jetzt einblenden
               DoCmd.OpenForm "Infofenster Update", acNormal, , , acFormReadOnly, Fenstermodus()
                
               'Zusätzliche Aktion - Updatedatenbank erneuern - muss anschließend auskommentiert werden
               'Call Updatedatenbank_erneuern
                
               End If
               
               
       'Die Version des Frontends ist sogar aktueller als die aktuelle Version
       Case Is < intInterneVersionsnummer
               
            'Prüfen, ob der angemeldete User Administratorenrechte hat
            If SPLookup("Benutzer_Entwickler", "Benutzer", "Benutzer_ID=" & intBenutzer_ID) = True Then
                              
               'Den Entwickler fragen, ob die Daten des Frontends in die Datenbank übertragen werden sollen
               Select Case Meldung("Das derzeit benutzte Frontend hat eine höhere Versionsnummer als " & _
                                  "in der Datenbank als letzte Versionsnummer eingetragen ist. " & vbCrLf & vbCrLf & _
                                  "Sollen die Angaben dieses Frontends in die Datenbank eingetragen werden?", _
                                  vbQuestion + vbYesNo, "Hinweis an den Administrator: neues Datenbank-Frontend!")
                      
                      Case vbYes
                           
                           'Erst einmal die Werte des Frontends auslesen
                           strVersionDatum = DLookup("Versionsnr_Datum", "Versionsnummer", "Versionsnr_Nr=" & intInterneVersionsnummer)
                           strVersionZusatz = DLookup("Versionsnr_Zusatz", "Versionsnummer", "Versionsnr_Nr=" & intInterneVersionsnummer)
                           
                           'Jetzt Update eintragen
                           If SPAktionsabfrage("Prod_Insert_Version", 1, intInterneVersionsnummer, Format(strVersionDatum, "YYYYMMDD"), strVersionZusatz, TempVars("Benutzer_ID").Value, 1) = 0 Then GoTo sprFehler
                           
                           'Jetzt Erfolgsmeldung ausgeben
                           Meldung "Die Versionsdaten des Frontends wurden erfolgreich in die Datenbank " & _
                                  "eingetragen. Bitte speichern Sie das Frontend in das Updateverzeichnis, " & _
                                  "damit alle anderen Benutzer das Update laden können!", vbInformation, "Neue Versionsnummer eingetragen"
                           
                           
                      End Select
               
               Else
                              
               'Nur einen Hinweis ausgeben, dass etwas nicht stimmt
               Meldung "Sie arbeiten mit einem Datenbank-Frontend, dass eine neuere Versionsnummer " & _
                      "hat, als in der Datenbank eingetragen ist. Es scheint ein Fehler vorzuliegen, " & _
                      "bitte kontaktieren Sie ihren Administrator!", vbExclamation, "Fehlermeldung"
               
               End If
               
       End Select


'Debug.Print "Fehlerprüfung 20"


'Menüband mit dem aktuellen Stand des Codes abgleichen (z. B. nach einem Import)
Call Menüband_abgleichen

'Nach einem Import ggf. das eigene Logo wieder einsetzen (nur Entwickler)
Call Logo_nach_Import_einsetzen

'Jetzt noch den Bibeltext des Tages ausgeben (eigener Text oder Standardtext; leer, wenn keiner vorhanden)
strBibeltext = SPAktionsabfrage_str("Prod_Aufruf_Bibeltext", 1, Datum, 2)
If strBibeltext <> vbNullString Then Call Erfolgsmeldung(2, "Bibeltext des Tages: " & strBibeltext, 1, False, True)



'Debug.Print "Fehlerprüfung 21"

On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Autostart_Modul", "Datenbankstart", 0, Err.Description)




End Sub




'---------------------------------------------------------------------------------------
' Prozedur       : SetProperties
' Autor          : Stefan
' Datum          : 20.06.2018
' Beschreibung   : Verhindert die ByPass-Funktion
'---------------------------------------------------------------------------------------
'
Public Function SetProperties(strPropName As String, varPropType As Variant, varPropValue As Variant) As Integer

On Error GoTo Err_SetProperties

Dim db As DAO.Database
Dim prp As DAO.Property


Set db = CurrentDb

db.Properties(strPropName) = varPropValue
SetProperties = True

Set db = Nothing


Exit_SetProperties:
Exit Function


Err_SetProperties:
'Bewusst ohne Fehlermeldung: fehlende Eigenschaft (3270) wird angelegt
    
If Err = 3270 Then    'Property not found
   Set prp = db.CreateProperty(strPropName, varPropType, varPropValue)
   db.Properties.Append prp
   Resume Next
    
   Else
   
   SetProperties = False
   Meldung "SetProperties", Err.Number, Err.Description
   Resume Exit_SetProperties
   End If

End Function




'---------------------------------------------------------------------------------------
' Prozedur       : Verbindungstest
' Autor          : Stefan
' Datum          : 24.06.2019
' Beschreibung   : Prüft, ob eine Verbindung zum SQL-Server aufgebaut werden kann
'---------------------------------------------------------------------------------------
'
Function Verbindungstest() As Boolean


'Bewusst ohne Fehlermeldung: Test der Verbindung, Ergebnis Wahr/Falsch
On Error Resume Next


Dim db As DAO.Database
Dim qdf As DAO.QueryDef
Dim rst As DAO.Recordset


Set db = CurrentDb
Set qdf = db.CreateQueryDef("")


'Wenn der Connection-String noch unbelegt ist, jetzt holen
If strSQLODBC = vbNullString Then
   strSQLODBC = Funktion_Connection_String("ODBC", "", "")
   End If


With qdf
     .Connect = Funktion_Connection_String("ODBC", "", "") 'ODBC_SQL_Server
     .ReturnsRecords = True
     .ODBCTimeout = 5
     .SQL = "EXEC Prod_Verbindungstest 1"
     Set rst = .OpenRecordset
     
     If Err.Number = 0 Then
        Verbindungstest = True
        Else
        Verbindungstest = False
        End If
     
     End With



rst.Close


Err.Clear

Set rst = Nothing
Set qdf = Nothing
Set db = Nothing



End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Standardverbindung_aktivieren
' Autor          : Stefan
' Datum          : 20.06.2018
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Sub Standardverbindung_aktivieren()


Dim db As DAO.Database
Dim strSQL As String

On Error GoTo sprFehler



'Falls die aktive Verbindung nicht die Standardverbindung ist, jetzt wieder setzen
If DLookup("Verb_Standardverbindung", "Verbindungseinstellungen", "Verb_Aktiv=-1") = False Then
   strSQL = "UPDATE Verbindungseinstellungen SET Verb_Aktiv=0"
   CurrentDb.Execute strSQL, dbSeeChanges + dbFailOnError
                                                 
   strSQL = "UPDATE Verbindungseinstellungen SET Verb_Aktiv=-1 WHERE Verb_Standardverbindung=-1"
   CurrentDb.Execute strSQL, dbSeeChanges + dbFailOnError
   End If



Set db = Nothing


On Error GoTo 0
Exit Sub



sprFehler:

Set db = Nothing

Call Fehler("Autostart_Modul", "Standardverbindung_aktivieren", 0, Err.Description)

End Sub



'---------------------------------------------------------------------------------------
' Prozedur       : Datenbanktitel_ändern
' Autor          : Stefan
' Datum          : 04.09.2015
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Sub Datenbanktitel_ändern()

Dim db As DAO.Database

On Error GoTo sprFehler


Set db = CurrentDb
 
    
db.Properties!AppTitle = "Munus - Angemeldeter Benutzer: " & Benutzername & " (" & TempVars("DE_VER_Bezeichnung_mittel").Value & ")"
Application.RefreshTitleBar



On Error GoTo 0
Exit Sub



sprFehler:

Call Fehler("Autostart_Modul", "Datenbanktitel_ändern", 0, Err.Description)

End Sub