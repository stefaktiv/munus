Option Compare Database
Option Explicit





'---------------------------------------------------------------------------------------
' Prozedur       : Aufruf_Führungszeugnis_Menü
' Autor          : Stefan
' Datum          : 01.06.2018
' Beschreibung   : Ruft das Führungszeugnis-Menü auf
'---------------------------------------------------------------------------------------
'
Sub Aufruf_Führungszeugnis_Menü()

On Error GoTo sprFehler


'Datenbasis für aktuelle Führungszeugnisse erstellen
If SPRecordsource("Prod_Aufruf_FÜZ_aktuelle", "") = "" Then GoTo sprFehler

'Datenbasis für offene Führungszeugnisse für Verbands-Mitarbeiter erstellen
If SPRecordsource("Prod_Aufruf_FÜZ_offene_VER", "", TempVars("VER_ID").Value) = "" Then GoTo sprFehler

'Datenbasis für offene Führungszeugnisse für Freizeit-Mitarbeiter erstellen
If SPRecordsource("Prod_Aufruf_FÜZ_offene_FZ", "", TempVars("VER_ID").Value) = "" Then GoTo sprFehler

'Datenbasis für gesperrte Mitarbeiter erstellen
If SPRecordsource("Prod_Aufruf_FÜZ_gesperrte", "", TempVars("VER_ID").Value) = "" Then GoTo sprFehler

'Datenbasis für unklassifizierte Freizeiten erstellen
If SPRecordsource("Prod_Aufruf_FÜZ_FZ_ohne_Klassifizierung", "", Null) = "" Then GoTo sprFehler


'Jetzt das eigentliche Formular laden
DoCmd.OpenForm "Führungszeugnis Menü", acNormal, , , acFormEdit, acHidden


'Die einzelnen Unterformulare sortieren
Forms("Führungszeugnis Menü").FÜZ_Unterformular_aktuelle.Form.OrderBy = "Pers_Nachname, Pers_Vorname"
Forms("Führungszeugnis Menü").FÜZ_Unterformular_offen_VER.Form.OrderBy = "Pers_Nachname, Pers_Vorname"
Forms("Führungszeugnis Menü").FÜZ_Unterformular_offen_FZ.Form.OrderBy = "FÜZ_Tage_bis_nächste_FZ, Pers_Nachname, Pers_Vorname"
Forms("Führungszeugnis Menü").FÜZ_Unterformular_Unklassifizierte.Form.OrderBy = "FZ_Beginn, FZ_Titel"

Forms("Führungszeugnis Menü").FÜZ_Unterformular_aktuelle.Form.OrderByOn = True
Forms("Führungszeugnis Menü").FÜZ_Unterformular_offen_VER.Form.OrderByOn = True
Forms("Führungszeugnis Menü").FÜZ_Unterformular_offen_FZ.Form.OrderByOn = True

Forms("Führungszeugnis Menü").FÜZ_Unterformular_Unklassifizierte.Form.OrderByOn = True


'Sonderbehandlung für gesperrte Mitarbeiter - den Reiter nur anzeigen, wenn es solche gibt
If DCount("Pers_ID", "ptProd_Aufruf_FÜZ_gesperrte") > 0 Then
   Forms("Führungszeugnis Menü").FÜZ_Seite_Gesperrte.visible = True
   Forms("Führungszeugnis Menü").FÜZ_Unterformular_gesperrte.Form.OrderBy = "Pers_Nachname, Pers_Vorname"
   Forms("Führungszeugnis Menü").FÜZ_Unterformular_gesperrte.Form.OrderByOn = True
   Else
   Forms("Führungszeugnis Menü").FÜZ_Seite_Gesperrte.visible = False
   End If



'Jetzt das Menü anzeigen
Forms("Führungszeugnis Menü").visible = True

'Den Reiter mit den Freizeitmitarbeitern gleich aktivieren
Forms("Führungszeugnis Menü").FÜZ_Seite_Offen_FZ.SetFocus




On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Führungszeugnisse_Modul", "Aufruf_Führungszeugnis_Menü", 0, Err.Description)


End Sub


'---------------------------------------------------------------------------------------
' Prozedur       : Führungszeugnis_erfoderlich
' Autor          : Stefan
' Datum          : 20.07.2018
' Beschreibung   :
'---------------------------------------------------------------------------------------
' 0: Fehler oder Abbruch der Funktion
' 1: Ein FÜZ ist nicht erforderlich
' 2: Ein FÜZ wäre erforderlich. Der Benutzer hat jedoch nicht die Berechtigung zum Versand
' 3: Ein FÜZ wäre erforderlich. Der Versand der E-Mail wurde bei der Abfrage aber abgelehnt
' 4: Ein FÜZ ist erforderlich und die E-Mail wurde erfolgreich erzeugt und versandt
'
Public Function Führungszeugnis_erforderlich(intPersFZ_ID As Long) As Integer

Dim intFÜZ_erforderlich As Integer
Dim strHinweistext As String
Dim rst As DAO.Recordset


On Error GoTo sprFehler


'Prüfung, ob für die Freizeit ein Führungszeugnis erforderlich ist
intFÜZ_erforderlich = SPAktionsabfrage("Prod_Prüfung_FÜZ_benötigt", 1, intPersFZ_ID)

Select Case intFÜZ_erforderlich
       
       Case Is = 1, -1
            strHinweistext = "Der angemeldete Mitarbeiter muss noch ein Führungszeugnis vorlegen."
            
       Case Is = 2
            strHinweistext = "Der angemeldete Mitarbeiter hat zwar bereits ein Führungszeugnis vorgelegt, dieses ist aber schon älter als 4 Jahre. Die Gültigkeit läuft also in einiger Zeit aus."
            
       End Select



If intFÜZ_erforderlich <> 0 Then

   'Prüfen, ob das Schreibrecht für Führungszeugnisse vorhanden ist
   If TempVars("Benutzer_Führungszeugnis_email").Value = True Then
      
      'In der Zentraldatei auf Treffer zum FÜZ prüfen
      Select Case Führungszeugnis_Zentraldatei(0, intPersFZ_ID)
             Case Is = -1
             
             Case Is = 0
                  Call Erfolgsmeldung(2, "Bei der Prüfung, ob in der Zentraldatei Angaben zum Führungszeugnis vorhanden sind, ist ein Fehler aufgetreten!", 2, True, False)
             
             Case Is = 1
                  GoTo sprAusstieg
                  
             Case Is = 2, 3
                  
             Case Else
             
             End Select

      
      'Vor dem Versand der Anforderung nachfragen
      Select Case Meldung(strHinweistext & vbCrLf & vbCrLf & _
                          "Soll nun eine E-Mail mit der Anforderung zur Übersendung des Führungszeugnisses erstellt werden", vbQuestion + vbYesNo, _
                          "Erforderlichkeit eines Führungszeugnisses für die Mitarbeiteranmeldung")
             
             Case vbYes
                  
                  'Eckdaten der Person holen
                  Set rst = SPRecordset("Prod_Aufruf_Person_Eckdaten", 1, intPersFZ_ID, 3)
                  
                  If rst.EOF = True Then
                     Call Erfolgsmeldung(2, "Bei der Prüfung der Erforderlichkeit eines Führungszeugnisses ist ein Fehler aufgetreten. Bitte manuell prüfen!", 2, True, False)
                     GoTo sprAusstieg
                     End If
                  
                  'Funktion zur Erzeugung der Anforderung des Führungszeugnis aufrufen
                  If Funktion_Führungszeugnis_anfordern(rst.Fields("Pers_ID").Value, rst.Fields("Pers_Vorname").Value, _
                                                        rst.Fields("Pers_Nachname").Value, 2) = False Then
                     Call Erfolgsmeldung(2, "Bei der Prüfung der Erforderlichkeit eines Führungszeugnisses ist ein Fehler aufgetreten. Bitte manuell prüfen!", 2, True, False)
                     End If
                         
                  rst.Close
                  Set rst = Nothing

                  Führungszeugnis_erforderlich = 4

             
             Case vbNo
                  Führungszeugnis_erforderlich = 3

             End Select


      'Kein Schreibrecht - dann nur Hinweis anzeigen
      Else
       
      Meldung "Der angemeldete Mitarbeiter muss noch ein Führungszeugnis vorlegen." & vbCrLf & vbCrLf & _
             "Bitte verständigen Sie den Beauftragten für die Anforderung dieser Führungszeugnisse!", vbInformation, _
             "Fehlendes Führungszeugnis für Mitarbeiteranmeldung"
        
      Führungszeugnis_erforderlich = 2
        
      End If
   
   Else
   
   Führungszeugnis_erforderlich = 1
   
   End If



sprAusstieg:


On Error GoTo 0
Exit Function

sprFehler:


Führungszeugnis_erforderlich = 0


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Führungszeugnisse_Modul", "Führungszeugnis_erforderlich", 0, Err.Description)


End Function




'---------------------------------------------------------------------------------------
' Prozedur       : Führungszeugnis_Zentraldatei
' Autor          : Stefan
' Datum          : 12.09.2018
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Public Function Führungszeugnis_Zentraldatei(intPers_ID As Long, intPersFZ_ID As Long) As Integer


On Error GoTo sprFehler


Dim strHinweistext As String


If intPersFZ_ID > 0 Then
   strHinweistext = "Der angemeldete Mitarbeiter muss noch ein Führungszeugnis vorlegen. "
   If intPers_ID = 0 Then
      intPers_ID = SPLookup("Pers_ID", "PersFZ", "PersFZ_ID=" & intPersFZ_ID)
      End If
   End If



'Jetzt in der Zentraldatei nach möglichen Treffern suchen
Select Case SPAktionsabfrage("Prod_Suche_Führungszeugnis", 1, intPers_ID, TempVars("VER_ID").Value, intPersFZ_ID, 1)
            
       
       'Kein Treffer
       Case Is = -1
            Führungszeugnis_Zentraldatei = -1
            Exit Function
       
       
       'Ein eindeutiger Treffer wurde gefunden
       Case Is = 1
            Select Case Meldung(strHinweistext & "In der Zentraldatei wurde ein aktueller Eintrag bei einem anderen Verband " & _
                                "zur Person gefunden (Zuordnung anhand Nachname, Vorname und Geburtsdatum). Soll der Treffer zur möglichen Übernahme angezeigt werden?", vbYesNo + vbQuestion, _
                                "Aktuelles Führungszeugnis zur Person in Zentraldatei gefunden")
                    
                   Case vbNo
                        Führungszeugnis_Zentraldatei = -1
                        GoTo sprAusstieg
                    
                   Case vbYes
                        Führungszeugnis_Zentraldatei = 1
                        
                   End Select
       
       
       'Ein möglicher Treffer wurde gefunden - Nachname plus Geburtsdatum
       Case Is = 2
            Select Case Meldung(strHinweistext & "In der Zentraldatei wurde ein möglicher Eintrag bei einem anderen Verband " & _
                                "zur Person gefunden (Zuordnung anhand Nachname und Geburtsdatum - unrelevante Treffer bei Zwillingsgeschwistern möglich). Soll der Treffer zur Prüfung und möglichen Übernahme angezeigt werden?", vbYesNo + vbQuestion, _
                                "Aktuelles Führungszeugnis zur Person in Zentraldatei gefunden")
                                
                   Case vbNo
                        Führungszeugnis_Zentraldatei = -1
                        GoTo sprAusstieg
                        
                   Case vbYes
                        Führungszeugnis_Zentraldatei = 2
                        
                   End Select
                    
                    
       'Ein möglicher Treffer wurde gefunden - Nachname und Vorname
       Case Is = 3
            Select Case Meldung(strHinweistext & "In der Zentraldatei wurde ein möglicher Eintrag bei einem anderen Verband " & _
                                "zur Person gefunden (Zuordnung anhand Nachname und Vorname - unrelevante Treffer bei Personen mit häufigen Nachnamen möglich). Soll der Treffer zur Prüfung und möglichen Übernahme angezeigt werden?", vbYesNo + vbQuestion, _
                                "Aktuelles Führungszeugnis zur Person in Zentraldatei gefunden")
                                
                   Case vbNo
                        Führungszeugnis_Zentraldatei = -1
                        GoTo sprAusstieg
                        
                   Case vbYes
                        Führungszeugnis_Zentraldatei = 3
                        
                   End Select
                    
                    
       Case Else
            GoTo sprAusstieg
       
       End Select



'Die Datengrundlage erstellen
If SPRecordsource("Prod_Suche_Führungszeugnis", "_zentral", intPers_ID, TempVars("VER_ID").Value, intPersFZ_ID, 2) = "" Then
   Call Erfolgsmeldung(2, "Fehler beim Laden der zentral verfügbaren Daten zum Führungszeugnis!", 3, True, False)
   GoTo sprAusstieg
   End If


'Jetzt das passende Formular einstellen
Forms("Person Menü").Person_Unterformular_Führungszeugnis.SourceObject = "FÜZ Suchtreffer zentral"


'Jetzt das Formular anhand des Trefferergebnisses einstellen
Select Case Führungszeugnis_Zentraldatei

       Case Is = 1
            Forms("Person Menü").Person_Unterformular_Führungszeugnis.Form.Überschrift.Value = "Eindeutige Treffer anhand von Nachname, Vorname und Geburtsdatum"
             
       Case Is = 2
            Forms("Person Menü").Person_Unterformular_Führungszeugnis.Form.Überschrift.Value = "Möglicher Treffer anhand von Nachname und Geburtsdatum. Bitte beim entsprechenden Verband abklären."
            Forms("Person Menü").Person_Unterformular_Führungszeugnis.Form.Button_Abbrechen.SetFocus
            Forms("Person Menü").Person_Unterformular_Führungszeugnis.Form.Button_Übernehmen.visible = False
            Forms("Person Menü").Person_Unterformular_Führungszeugnis.Form.Button_Abbrechen.Caption = "Schließen"
            
       Case Is = 3
            Forms("Person Menü").Person_Unterformular_Führungszeugnis.Form.Überschrift.Value = "Möglicher Treffer anhand von Nachname und Vorname. Bitte beim entsprechenden Verband abklären."
            Forms("Person Menü").Person_Unterformular_Führungszeugnis.Form.Button_Abbrechen.SetFocus
            Forms("Person Menü").Person_Unterformular_Führungszeugnis.Form.Button_Übernehmen.visible = False
            Forms("Person Menü").Person_Unterformular_Führungszeugnis.Form.Button_Abbrechen.Caption = "Schließen"
               
       End Select


'Die Pers-ID übergeben
Forms("Person Menü").Person_Unterformular_Führungszeugnis.Form.Pers_ID.Value = intPers_ID

'Die korrekte Sortierung einstellen
Forms("Person Menü").Person_Unterformular_Führungszeugnis.Form.OrderBy = "FÜZ_Ausstellungsdatum, FÜZ_eingesehen_am"
Forms("Person Menü").Person_Unterformular_Führungszeugnis.Form.OrderByOn = True




sprAusstieg:


On Error GoTo 0
Exit Function

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Führungszeugnisse_Modul", "Führungszeugnis_Zentraldatei", 0, Err.Description)


End Function





'---------------------------------------------------------------------------------------
' Prozedur        : Funktion_Führungszeugnis_anfordern
' Autor           : Stefan Bauer
' Datum           : 09.04.2019
' Letzte Änderung : 26.05.2021
' Beschreibung    : Funktion um ein Führungszeugnis bei einer Person anzufordern
'---------------------------------------------------------------------------------------
'
Function Funktion_Führungszeugnis_anfordern(intPers_ID As Long, strPers_Vorname As String, strPers_Nachname As String, _
                                            intErfolgsmeldung As Integer, Optional intAufrufart As Integer = 5) As Boolean

On Error GoTo sprFehler


Dim strBenutzernameUnterstrich As String
Dim strEmailadresse As Variant




'Die E-Mailadresse der Person holen
strEmailadresse = SPAktionsabfrage_str("Prod_Dlookup_Email", 1, intPers_ID)


'Zuerst einmal prüfen, ob die Person überhaupt eine gültige E-Mailadresse hat
If isEmail(strEmailadresse) = False Then
   Call Erfolgsmeldung(2, "Die Person hat keine gültige E-Mailadresse, damit ein Führungszeugnis angefordert werden kann!", 2, True, False)
   GoTo sprAusstieg
   End If



'Den temporären Dateinamen für die Unterschrift erzeugen
strBenutzernameUnterstrich = Replace(Benutzername, " ", "_")
         

If Dir$(Application.CurrentProject.Path & "\Unterschrift_" & strBenutzernameUnterstrich & ".jpg") = "" Then
   
   Select Case Meldung("Achtung!" & vbCrLf & vbCrLf & "Es soll eine Bestätigung mit Unterschrift verschickt werden - die benötigte " & _
                      "Unterschriftendatei 'Unterschrift_" & strBenutzernameUnterstrich & ".jpg' wurde im Datenbankverzeichnis jedoch nicht gefunden!" & vbCrLf & vbCrLf & _
                      "Soll die Bestätigung ohne Unterschrift erstellt werden?", vbYesNo + vbQuestion, "Unterschrift nicht gefunden!")
                      
          Case vbNo
               Funktion_Führungszeugnis_anfordern = True
               Exit Function
                
          End Select
         
   End If


'Jetzt den Bericht erstellen
If Berichterstellung(304, intAufrufart, 0, intPers_ID, "Anforderung Führungszeugnis für " & _
                     strPers_Vorname & " " & strPers_Nachname, "Führungszeugnis anfordern", "", "") = False Then
   Call Erfolgsmeldung(2, "Fehler bei der Erzeugung des erforderlichen Berichts zur Anforderung des Führungszeugnisses", 2, True, False)
   Exit Function
   End If


'Hinweis anzeigen
Call Erfolgsmeldung(intErfolgsmeldung, "Es wurde ein Führungszeugnis per E-Mail an '" & CStr(strEmailadresse) & "' angefordert.", 1, True, False)


'Logeintrag erzeugen
If Funktion_Logeintrag_Führungszeugnis(intPers_ID, Null, Null, 5, "Führungszeugnis per E-Mail angefordert") = False Then
   Meldung "Fehler beim Erstellen des Logeintrages!", vbExclamation, "Logeintrag konnte nicht erstellt werden"
   End If



sprAusstieg:

Funktion_Führungszeugnis_anfordern = True



On Error GoTo 0
Exit Function


sprFehler:

If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Führungszeugnisse_Modul", "Funktion_Führungszeugnis_anfordern", 0, Err.Description)



End Function



'---------------------------------------------------------------------------------------
' Prozedur       : FÜZ_Log_aufrufen
' Autor          : Stefan
' Datum          : 14.11.2018
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Sub FÜZ_Log_aufrufen(intPers_ID As Long)


On Error GoTo sprFehler


'Prüfen, ob ein Logeintrag vorhanden ist
If SPCount("LogFÜZ_ID", "LogFÜZ", "Pers_ID=" & intPers_ID) = 0 Then
   Meldung "Kein Logeintrag für ein Führungszeugnis von " & Pers_Name_zu_ID(intPers_ID) & " vorhanden!", vbInformation, "Kein Logeintrag"
   Exit Sub
   End If


'Zuerst einmal die Abfrage für den Logaufruf durchführen
If SPRecordsource("Prod_Bericht_Log_Führungszeugnis", "", intPers_ID) = "" Then
   Meldung "Fehler beim Aufruf der Logeinträge des Führungszeugnis!", vbExclamation, "Logeinträge konnten nicht aufgerufen werden"
   Exit Sub
   End If


'Jetzt den Bericht mit den Logeinträgen aufrufen
DoCmd.OpenReport "Bericht Log Führungszeugnis", acViewReport, , , acWindowNormal, intPers_ID



On Error GoTo 0
Exit Sub


sprFehler:

Call Fehler("Führungszeugnisse_Modul", "FÜZ_Log_aufrufen", 0, Err.Description)

End Sub



'---------------------------------------------------------------------------------------
' Prozedur       : Funktion_FÜZ_löschen
' Autor          : Stefan Bauer
' Datum          : 16.08.2014
' Beschreibung   : Löscht einen Eintrag zu einem Führungszeugnis
'---------------------------------------------------------------------------------------
'
Function Funktion_FÜZ_löschen(intFÜZ_ID As Integer, intPers_ID As Long, bFormularSchließen As Boolean, _
                              varFormularSchließen As Variant, bHinweistextAnzeigen As Boolean) As Boolean


On Error GoTo sprFehler



'Sicherheitshalber vor dem Löschen rückfragen
Select Case Meldung("Achtung!" & vbCrLf & vbCrLf & _
                   "Jeder Eintrag zu Führungszeugnissen wird mitprotokolliert." & vbCrLf & vbCrLf & _
                   "Sollen die Angaben zum Führungszeugnis mit der ID " & intFÜZ_ID & " " & _
                   "tatsächlich gelöscht werden?", vbYesNo + vbQuestion, "Eintrag zum Führungszeugnis löschen?")
            
            Case vbNo
                 Funktion_FÜZ_löschen = False
                 Exit Function
            
            End Select



'Das Formular schließen falls gewünscht
If bFormularSchließen = True Then
   DoCmd.Close acForm, varFormularSchließen, acSaveNo
   End If



'Jetzt die gespeicherte Prozedur zum Löschen von Datensätzen aufrufen - zuletzt geändert am: 09.09.2018
If SPAktionsabfrage("Prod_Delete_Führungszeugnis", 0, intFÜZ_ID, intPers_ID, TempVars("VER_ID").Value) = 0 Then
   
   'Jetzt den Hinweistext anzeigen, dass die Verknüpfung zum Führungszeugnis NICHT gelöscht wurde
   If bHinweistextAnzeigen = True Then Call Erfolgsmeldung(2, "Fehler beim Löschen des Eintrags zum Führungszeugnis mit der ID " & intFÜZ_ID, 2, True, False)
   
   Funktion_FÜZ_löschen = False
   Exit Function
   
   Else
   
   'Jetzt den Hinweistext anzeigen, dass der Eintrag zum Führungszeugnis gelöscht wurde
   If bHinweistextAnzeigen = True Then Call Erfolgsmeldung(2, "Letzte Aktion: " & Format(Time, "HH:MM") & " Uhr: Eintrag zum Führungszeugnis mit der ID " & intFÜZ_ID & _
                                                           " gelöscht", 0, True, False)

   End If


'Logeintrag erzeugen
If Funktion_Logeintrag_Führungszeugnis(intPers_ID, intFÜZ_ID, Null, 4, "Die Angaben zum Führungszeugnis mit ID " & intFÜZ_ID & " wurden gelöscht") = False Then
   Call Erfolgsmeldung(2, "Fehler beim Erstellen des Logeintrages! Logeintrag konnte nicht erstellt werden", 2, True, False)
   End If




Funktion_FÜZ_löschen = True


On Error GoTo 0
Exit Function


sprFehler:

Funktion_FÜZ_löschen = False

Call Fehler("Führungszeugnisse_Modul", "Funktion_FÜZ_löschen", 0, Err.Description)

End Function


'---------------------------------------------------------------------------------------
' Prozedur       : Funktion_Logeintrag_Führungszeugnis
' Autor          : Stefan Bauer
' Datum          : 16.08.2014
' Beschreibung   : Fügt einen Logeintrag zum Führungszeugnis hinzu
'---------------------------------------------------------------------------------------
'
'LogFÜZ_Art 0 = Sonstiger Logeintrag
'LogFÜZ_Art 1 = Neuanlage eines Führungszeugnis
'LogFÜZ_Art 2 = Angaben zum Führungszeugnis geändert
'LogFÜZ_Art 3 = Angaben zu § 72a Abs I SGB 8 geändert
'LogFÜZ_Art 4 = Angaben zum Führungszeugnis gelöscht
'LogFÜZ_Art 5 = Führungszeugnis per E-Mail angefordert
'LogFÜZ_Art 6 = Manueller Logeintrag
'LogFÜZ_Art 7 = Manuell für Freizeit befreit
'LogFÜZ_Art 8 = Eintrag aus Zentraldatei übernommen
'
'
Function Funktion_Logeintrag_Führungszeugnis(intPers_ID As Long, Optional intFÜZ_ID As Variant = Null, _
                                             Optional intFZ_ID As Variant = Null, _
                                             Optional intLogFÜZ_Art As Integer = 0, _
                                             Optional strLogFÜZ_Logtext As String = "", _
                                             Optional bManuellerLogeintrag As Boolean = False) As Boolean


On Error GoTo sprFehler


'Falls es sich um einen manuellen Logeintrag handelt, noch einmal rückfragen
If bManuellerLogeintrag = True Then
      
   Select Case Meldung("Achtung!" & vbCrLf & vbCrLf & _
                      "Jeder Eintrag zu Führungszeugnissen wird mitprotokolliert." & vbCrLf & vbCrLf & _
                      "Soll wirklich ein manueller Logeintrag für " & Pers_Name_zu_ID(intPers_ID) & _
                      " erstellt werden?", vbYesNo + vbQuestion, "Rückfrage vor manuellen Logeintrag")
            
            Case vbNo
                 Funktion_Logeintrag_Führungszeugnis = True
                 Exit Function
            
            Case vbYes
                 intLogFÜZ_Art = 6
                 strLogFÜZ_Logtext = Eingabe("Bitte geben Sie den gewünschten Text für den manuellen Logeintrag ein:", "Text für Logeintrag bestimmen")
            
            End Select
   
   End If




'Logeintrag erstellen
If SPAktionsabfrage("Prod_Insert_LogFÜZ", 0, Null, intPers_ID, intFÜZ_ID, intFZ_ID, TempVars("Benutzer_ID").Value, intLogFÜZ_Art, strLogFÜZ_Logtext) > 0 Then
   Funktion_Logeintrag_Führungszeugnis = True
   End If




On Error GoTo 0
Exit Function


sprFehler:

Call Fehler("Führungszeugnisse_Modul", "Funktion_Logeintrag_Führungszeugnis", 0, Err.Description)

End Function