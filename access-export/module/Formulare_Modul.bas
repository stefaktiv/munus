Option Compare Database
Option Explicit



'---------------------------------------------------------------------------------------
' Prozedur       : Aufrufart_Menü
' Beschreibung   : Aufrufart des Menüs, in dem ein Formular steht (0 = ansehen, 1 = ändern,
'                  2 = erstellen): Steuerelement "Aufrufart" des Formulars selbst oder des
'                  nächsten übergeordneten Formulars, das eines hat; ohne Menü 0.
'                  Gilt zur Laufzeit (Klicks usw.). Im Ereignis "Beim Laden" eines
'                  Unterformulars ist der Merker des Menüs noch nicht gesetzt; dort gilt bis zur
'                  vollständigen Umstellung die globale Variable (intPersonAufrufart usw.), die
'                  Aufruf_...menü vor dem Öffnen setzt.
'---------------------------------------------------------------------------------------
'
Public Function Aufrufart_Menü(ByVal frm As Object) As Integer

Dim i As Integer
Dim varWert As Variant

'Bewusst ohne Fehlermeldung: Formulare ohne Steuerelement "Aufrufart" bzw. ohne
'übergeordnetes Formular melden einen Fehler; dann geht es eine Ebene höher bzw. gilt 0
On Error Resume Next
For i = 1 To 5
    Err.Clear
    varWert = frm.Controls("Aufrufart").Value
    If Err.Number = 0 Then
       Aufrufart_Menü = CInt(Nz(varWert, 0))
       Exit Function
       End If
    Err.Clear
    Set frm = frm.Parent
    If Err.Number <> 0 Then Exit Function
    Next i

End Function







'---------------------------------------------------------------------------------------
' Prozedur       : Voreinstellungen_Benutzer_verwalten
' Autor          : Stefan
' Datum          : 06.02.2015
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Sub Voreinstellungen_Benutzer_verwalten(objFormular As Variant)
On Error GoTo sprFehler



'Die Voreinstellung für das Benutzerrecht Datenänderung durchführen
If objFormular.Benutzer_Datenänderung.Value <> -1 Then
   objFormular.Benutzer_Onlinerecht.enabled = False
   objFormular.Benutzer_Kassierer.enabled = False
   objFormular.Benutzer_Datenlöschung.enabled = False
   objFormular.Benutzer_Datenimport.enabled = False
   objFormular.Benutzer_Vorortanmeldung.enabled = False
   Else
   objFormular.Benutzer_Onlinerecht.enabled = True
   objFormular.Benutzer_Kassierer.enabled = True
   objFormular.Benutzer_Datenlöschung.enabled = True
   objFormular.Benutzer_Datenimport.enabled = True
   objFormular.Benutzer_Vorortanmeldung.enabled = True
   End If

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Formulare_Modul", "Voreinstellungen_Benutzer_verwalten")

End Sub





'---------------------------------------------------------------------------------------
' Prozedur       : Hauptmenü_Grundeinstellungen
' Autor          : Stefan
' Datum          : 30.08.2016
' Beschreibung   : Setzt die Grundeinstellungen des Hauptmenüs - vormaliges Form_Load
'---------------------------------------------------------------------------------------
'
Public Function Hauptmenü_Grundeinstellungen() As Boolean

Dim strSpeicherpfadTemp As String
Dim strBitVersion As String
Dim bGesperrt As Boolean


On Error GoTo sprFehler

'Die Info hinterlegen, ob das Frontend gesperrt ist oder nicht
TempVars("Frontend_gesperrt").Value = DLookup("FE_gesperrt", "Frontendeinstellungen")


'Variablen zurücksetzen
Set varHauptmenüHerkunftsseite = Nothing

'Ticker zurücksetzen
Forms("Hauptmenü").Hinweistext.Caption = " "


'Bit-Version bestimmen
#If Win64 Then
    strBitVersion = "64 bit"
    #Else
    strBitVersion = "32 bit"
    #End If


'Login in das Logfile für Systemereignisse eintragen
If SPAktionsabfrage("Prod_Insert_LogSys", 1, 1, "Benutzeranmeldung", TempVars("VER_ID").Value, TempVars("Benutzer_ID").Value, Benutzername, _
                    "DB Version " & DMax("Versionsnr_Nr", "Versionsnummer") & "; Dateiendung " & Dateiendung_Datenbank & "; Access " & Application.Version & _
                    "; Build " & Application.Build & "; Compiled " & Application.IsCompiled & "; " & strBitVersion) = 0 Then
   End If

'Wenn kein Filter ausgewählt ist, dann wurde die Datenbankanmeldung umgangen -> Seite schließen und neu anmelden!
If IsNull(TempVars("Benutzer_ID").Value) = True Then
   Meldung "Fehler beim Öffnen des Hauptmenüs - es ist eine neue Datenbankanmeldung erforderlich!", vbExclamation
   DoCmd.Close acForm, "Hauptmenü", acSaveNo
   
   'Datengrundlage für das Starmenü erstellen
   If SPRecordsource("Prod_Datenbankanmeldung", "", Environ("Username"), Environ("Userdomain")) = "" Then GoTo sprFehler

   DoCmd.OpenForm "Datenbankanmeldung", acNormal, , , acFormEdit, acWindowNormal
   GoTo sprAusstieg
   End If
  
  
'*** Die Standardpfade / Speicherpfade prüfen und ggf. aktualisieren

'Prüfen, ob der aktuelle Programmpfad passt - falls nicht - neu setzen - zuletzt geändert am: 17.03.2019
If TempVars("Benutzer_Programmpfad").Value <> Application.CurrentProject.Path & "\" Then
   If SPAktionsabfrage("Prod_Update_Benutzer", 1, TempVars("Benutzer_ID").Value, , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , Application.CurrentProject.Path & "\", , , TempVars("Benutzer_ID").Value, 1) = 0 Then GoTo sprFehler
   If Benutzereinstellungen_laden(CLng(TempVars("Benutzer_ID").Value)) = False Then GoTo sprFehler
   Forms("Hauptmenü").Requery
   End If
            

'Prüfen, ob ein Speicherpfad eingetragen ist
If IsNull(TempVars("Benutzer_Speicherpfad").Value) Then
   strSpeicherpfadTemp = Application.CurrentProject.Path & "\"
   GoTo sprLeererPfad
   End If


'Prüfen, ob der Speicherpfad existiert - falls nicht, Datenbankverzeichnis eintragen
If Funktion_DirExists(TempVars("Benutzer_Speicherpfad").Value) = False Then
   
   'Prüfen, ob unter dem Programmpfad ein Unterordner "Anmeldungen" existiert
   strSpeicherpfadTemp = Application.CurrentProject.Path & "\Anmeldungen\"
   
   'Wenn kein Unterordner "Anmeldungen" existiert, dann den Programmpfad übernehmen
   If Funktion_DirExists(strSpeicherpfadTemp) = False Then
      strSpeicherpfadTemp = Application.CurrentProject.Path & "\"
      End If
   
   'Hinweis ausgeben
   Meldung "Der in den Einstellungen angegebene Speicherpfad!" & vbCrLf & vbCrLf & TempVars("Benutzer_Speicherpfad").Value & vbCrLf & vbCrLf & _
          "ist nicht vorhanden - stattdessen wird der Pfad" & vbCrLf & vbCrLf & strSpeicherpfadTemp & vbCrLf & vbCrLf & _
          "verwendet und zurück in die Datenbank geschrieben!", vbExclamation
   
sprLeererPfad:
   
   'Code zuletzt geändert am: 17.03.2019
   If SPAktionsabfrage("Prod_Update_Benutzer", 1, TempVars("Benutzer_ID").Value, , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , strSpeicherpfadTemp, , TempVars("Benutzer_ID").Value, 1) = 0 Then GoTo sprFehler
   If Benutzereinstellungen_laden(CLng(TempVars("Benutzer_ID").Value)) = False Then GoTo sprFehler
   Forms("Hauptmenü").Requery
   End If

  
'*** Berechtigungen prüfen & einstellen ***

'Prüfen, ob der Reiter Jugendring angezeigt werden soll
Forms("Hauptmenü").Hauptmenü_Seite_JUR.visible = TempVars("DE_JUR_anzeigen").Value


'Berechtigung zur Datenänderung setzen
Forms("Hauptmenü").JUR_ändern.visible = TempVars("Benutzer_Datenänderung").Value
Forms("Hauptmenü").JUR_erstellen.visible = TempVars("Benutzer_Datenänderung").Value
Forms("Hauptmenü").FZ_ändern.visible = TempVars("Benutzer_Datenänderung").Value
Forms("Hauptmenü").FZ_erstellen.visible = TempVars("Benutzer_Datenänderung").Value
Forms("Hauptmenü").Gmd_ändern.visible = TempVars("Benutzer_Datenänderung").Value
Forms("Hauptmenü").Gmd_erstellen.visible = TempVars("Benutzer_Datenänderung").Value
Forms("Hauptmenü").Pers_ändern.visible = TempVars("Benutzer_Datenänderung").Value
Forms("Hauptmenü").Pers_erstellen.visible = TempVars("Benutzer_Datenänderung").Value
Forms("Hauptmenü").Hauptmenü_Seite_Recherche.visible = TempVars("Benutzer_Datenänderung").Value


'Berechtigung zum Erzeugen eines Excelexports für den Postversand
Forms("Hauptmenü").Button_NL_Postversand.visible = TempVars("Benutzer_Komplettliste").Value
Forms("Hauptmenü").Button_Komplettliste.visible = TempVars("Benutzer_Komplettliste").Value

'Newsletterberechtigung einstellen
Forms("Hauptmenü").Reiter_Versand.visible = TempVars("Benutzer_Newsletter").Value

'Wenn Outlook nicht installiert ist und auch kein interner Versand erfolgen kann, dann Reiter Newsletter ausblenden
If DLookup("Office_Outlook", "Officeversionen", "Office_ID=1") = 0 Then
   If TempVars("Benutzer_Emailversand_über_DB").Value = 0 Or TempVars("DE_Emailversand_DB").Value = 0 Then
      Forms("Hauptmenü").Reiter_Versand.visible = False
      End If
   End If


'Berechtigung für Datenimport einstellen
Forms("Hauptmenü").Reiter_Import.visible = TempVars("Benutzer_Datenimport").Value



'Wenn es sich um einen FÜZ-schreiben-Mitarbeiter handelt, auf unvollständige Freizeiten hinweisen
If TempVars("Benutzer_Führungszeugnis_schreiben").Value = True Then
   
   'Offensichtlich gibt es Freizeiten, bei denen der Merker noch gesetzt werden muss
   If SPCount("FZ_ID", "Freizeiten", "FZ_Führungszeugnis_erforderlich IS NULL") > 0 Then
      Meldung "Es gibt neue Freizeiten, bei denen noch nicht eingetragen wurde, ob ein Führungszeugnis " & _
             "erforderlich ist oder nicht. Bitte rufen Sie die Liste im Führungszeugnis-Menü auf!", vbInformation, _
             "Freizeiten ohne Aussage zum Führungszeugnis vorhanden"
      End If
   End If



'Für Mitarbeiter, die Buchhaltungsdaten schreiben dürfen die Datengrundlage für die gesperrten Buchungsjahre laden
If TempVars("Benutzer_Buchhaltungsdaten_schreiben").Value = True Then
   If SPRecordsource("Prod_Aufruf_Buchungsjahr", "", 1) = "" Then GoTo sprFehler
   End If


'Reiter je nach Nutzung der Datenbank (Katalog 43: 1 Verband, 2 Gemeinde, 11 Privatperson,
'90 Schulung/Test). Die Sichtbarkeit wird immer ausdrücklich gesetzt.
Select Case Nz(TempVars("DE_DB_Nutzungsart").Value, 1)

       'Datenbanknutzung durch Gemeinden: keine Verbände und Jugendringe
       Case 2
            Forms("Hauptmenü").Hauptmenü_Seite_Freizeiten.visible = True
            Forms("Hauptmenü").Hauptmenü_Seite_Anmeldungen.visible = True
            Forms("Hauptmenü").Hauptmenü_Seite_VER.visible = False
            Forms("Hauptmenü").Hauptmenü_Seite_JUR.visible = False

       'Nutzung durch eine Privatperson - alle nicht benötigten Reiter ausblenden
       Case 11
            Forms("Hauptmenü").Hauptmenü_Seite_Personen.SetFocus
            Forms("Hauptmenü").Pers_Vorname.SetFocus
            Forms("Hauptmenü").Hauptmenü_Seite_Anmeldungen.visible = False
            Forms("Hauptmenü").Hauptmenü_Seite_JUR.visible = False
            Forms("Hauptmenü").Hauptmenü_Seite_Freizeiten.visible = False
            Forms("Hauptmenü").Hauptmenü_Seite_VER.visible = False
            Forms("Hauptmenü").Reiter_Import.visible = False
            GoTo sprAusstieg

       'Verband (1), Schulung/Test (90) und alle übrigen: alle Reiter, Jugendringe nach Einstellung
       Case Else
            Forms("Hauptmenü").Hauptmenü_Seite_Freizeiten.visible = True
            Forms("Hauptmenü").Hauptmenü_Seite_Anmeldungen.visible = True
            Forms("Hauptmenü").Hauptmenü_Seite_VER.visible = True

       End Select




'Berechtigung für Entwickler setzen - aber nur, falls die DB nicht gesperrt ist
bGesperrt = TempVars("Frontend_gesperrt").Value

If TempVars("Benutzer_Entwickler").Value = -1 And bGesperrt = False And Application.CurrentProject.Name <> "Munus.accde" Then
   DoCmd.LockNavigationPane False
   DoCmd.SelectObject acTable, , True
   Application.SetOption "Size of MRU File List", 9
   
   Else
   
   'Berechtigung für Normaluser setzen
   DoCmd.SelectObject acForm, Forms("Hauptmenü").Name, True
   RunCommand acCmdWindowHide
   DoCmd.LockNavigationPane True
   Application.SetOption "Size of MRU File List", 0
  
   Forms("Hauptmenü").ShortcutMenu = True
   Forms("Hauptmenü").ShortcutMenuBar = cstrCmdBar
     
   End If


'Den Standardwert in Feldern mit dem Erwachsenenverband setzen
Forms("Hauptmenü").Unterformular_Gemeinde.Form.Gmd_Erwachsenenverband.Value = TempVars("VER_ID").Value
Forms("Hauptmenü").Unterformular_VER.Form.VER_Name.Value = TempVars("VER_ID").Value


'Aktuelles Jahr bei der Freizeit eintragen
Forms("Hauptmenü").FZ_Beginn.Value = Format(Date, "yyyy")
                                

'Trefferseite ausblenden
Forms("Hauptmenü").Hauptmenü_Seite_Treffer.enabled = False
Forms("Hauptmenü").Hauptmenü_Seite_Treffer.visible = False
                               
                               
                               
'*** Einstellungen im Reiter "Import" aus den Datenbankeinstellungen übernehmen ***

'Prüfen, ob ein Datenimport der eigenen Datenbank erfolgen soll
Forms("Hauptmenü").Import_Anmeldungen.Value = TempVars("DE_Anmeldung").Value

'Prüfen, ob ein Datenimport der bestätigten Emails erfolgen soll
Forms("Hauptmenü").Import_TN_Rückmeldung.Value = TempVars("DE_PersFZ").Value

'Prüfen, ob ein Datenimport der Mitarbeiterrückmeldungen erfolgen soll
Forms("Hauptmenü").Import_MA_Rückmeldung.Value = TempVars("DE_PersGmd").Value
                               
'Prüfen, ob ein Datenimport der Teilnehmerlistenanforderungen erfolgen soll
Forms("Hauptmenü").Import_TLA.Value = TempVars("DE_TLA").Value
                               
'Prüfen, ob ein Datenimport der Newslettersperre erfolgen soll
Forms("Hauptmenü").Import_NLS.Value = TempVars("DE_NLS").Value
                              

'Bestimmen, welcher Reiter zuerst gezeigt wird
Forms("Hauptmenü").Hauptmenü_Seite_Freizeiten.SetFocus
Forms("Hauptmenü").FZ_ID.SetFocus


sprAusstieg:
Hauptmenü_Grundeinstellungen = True



On Error GoTo 0
Exit Function

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume
   
Call Fehler("Formulare_Modul", "Hauptmenü_Grundeinstellungen", 0, Err.Description)



End Function


'---------------------------------------------------------------------------------------
' Prozedur       : Formular_füllen
' Autor          : Stefan
' Datum          : 23.12.2017
' Beschreibung   : Füllt ein Formular anhand der Feldnamen mit den Werten eines Recordsets
'---------------------------------------------------------------------------------------
'
Public Function Formular_füllen(oFormular As Form, strProd_Recordset As String, ParamArray varParameter() As Variant) As Boolean

On Error GoTo sprFehler

Dim rst As DAO.Recordset
'Dim rst As ADODB.Recordset
Dim i As Integer
Dim strFeld As String
Dim strText As String
Dim strHinweis As String


'Den Recordset laden
Set rst = SPRecordset(strProd_Recordset, 1, varParameter())
'Set rst = SPRecordset_ADO(strProd_Recordset, 1, varParameter)



With rst
     
     If .EOF Then GoTo sprFehler
     
     'Bewusst ohne Fehlermeldung: nicht jedes Feld des Recordsets hat ein Steuerelement im Formular
     On Error Resume Next
     
     For i = 0 To .Fields.count - 1
         strFeld = .Fields(i).Name
         If Benutzerfeld(strFeld) = True Then
            'Bearbeiterfelder speichern die Benutzer-ID; angezeigt wird der Name, beim letzten
            'Bearbeiter ergänzt um den Änderungshinweis (z. B. "automatisch durch NLS")
            strText = Benutzer_Klartext(.Fields(i).Value)
            If strFeld Like "*_geändert_durch" Then
               strHinweis = vbNullString
               strHinweis = Nz(.Fields(Left$(strFeld, Len(strFeld) - Len("_geändert_durch")) & "_Änderungshinweis").Value, vbNullString)
               If Len(strHinweis) > 0 Then strText = Trim$(strText & " (" & strHinweis & ")")
               End If
            oFormular.Controls(strFeld).Value = strText
            Else
            oFormular.Controls(strFeld).Value = .Fields(i).Value
            End If
         Next i
     
     End With



Formular_füllen = True

rst.Close
Set rst = Nothing


On Error GoTo 0
Exit Function

sprFehler:


Formular_füllen = False


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Formulare_Modul", "Formular_füllen", 0, Err.Description)


End Function


'---------------------------------------------------------------------------------------
' Prozedur       : Formular_Datenänderung
' Autor          : Stefan
' Datum          : 29.12.2017
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Public Sub Formular_Datenänderung(oFormular As Form, strFeldname As String, Optional intAufrufart As Integer = 1)

On Error GoTo sprFehler


oFormular.Datenänderung.Value = True


Select Case intAufrufart

       Case Is = 1
            oFormular.Controls(strFeldname).ForeColor = 10040879
            oFormular.Controls(strFeldname).BackColor = 13434879

       Case Is = 2
            oFormular.Controls(strFeldname & "_Bez").ForeColor = 10040879
            oFormular.Controls(strFeldname & "_Bez").BackColor = 13434879

       End Select



Set oFormular = Nothing




On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Formulare_Modul", "Formular_Datenänderung", 0, Err.Description)


End Sub


'---------------------------------------------------------------------------------------
' Prozedur       : Formular_zurücksetzen
' Autor          : Stefan
' Datum          : 26.01.2018
' Beschreibung   : Setzt die farblichen Markierungen im Formular wieder zurück
'---------------------------------------------------------------------------------------
'
Public Function Formular_zurücksetzen(oFormular As Form) As Boolean

On Error GoTo sprFehler


Dim oControl As control


For Each oControl In oFormular.Controls

    Select Case oControl.ControlType
    
           'Bezeichnungsfeld, Textfeld, Dropdownfeld
           Case Is = 100, 109, 111
                
                If oControl.ForeColor = 10040879 Then
                   oControl.ForeColor = -2147483615
                   End If
                
                
                If oControl.BackColor = 13434879 Then
                   oControl.BackColor = 16777215
                   End If
    
    
           Case Else
           
           End Select
    
    Next oControl


Set oControl = Nothing


Formular_zurücksetzen = True

Exit Function


sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Formulare_Modul", "Formular_zurücksetzen")
Formular_zurücksetzen = False

End Function




'---------------------------------------------------------------------------------------
' Prozedur       : UFO_nach_HFO_einstellen_Mehrfachtreffer
' Autor          : Stefan
' Datum          : 30.12.2017
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Public Function UFO_nach_HFO_einstellen_Mehrfachtreffer(strHauptformular As String, strUnterformular As String, strZielformular As String, strDatenquelle As String, _
                                                        bAbbruch As Boolean, intAufrufart As Integer, strFilter As String, Optional strAlternativformular As String, _
                                                        Optional strSortierung As String) As Boolean


On Error GoTo sprFehler


'Wenn bereits eine Datenänderung erfolgt ist und abgebrochen werden soll, dann nochmal zur Sicherheit nachfragen
If bAbbruch = True Then
   
   'Auf Abbrüche bei erfolgter Datenänderung reagieren
   If Abbruchwarnung(Forms(strHauptformular).Controls(strUnterformular).Form.Datenänderung.Value) = False Then GoTo sprEnde

   End If




'Je nach Zielmenü das gewünschte Formular einstellen
Select Case strHauptformular

       Case Is = "Hauptmenü"
            Forms(strHauptformular).Controls(strUnterformular).SourceObject = strAlternativformular
            GoTo sprEnde
                        
       Case Is = "Import Menü"
            Forms(strHauptformular).Controls(strUnterformular).SourceObject = strAlternativformular
            GoTo sprEnde
                        
                        
       Case Else
            Forms(strHauptformular).Controls(strUnterformular).SourceObject = strZielformular
                                                
       End Select


'Jetzt noch die passende Datenquelle auswählen
Select Case strHauptformular

       Case Is = "Person Menü"
            Forms(strHauptformular).Controls(strUnterformular).Form.RecordSource = strDatenquelle & "Pers"
       
       Case Is = "Gemeinde Menü"
            Forms(strHauptformular).Controls(strUnterformular).Form.RecordSource = strDatenquelle & "Gmd"
       
       Case Is = "Jugendring Menü"
            Forms(strHauptformular).Controls(strUnterformular).Form.RecordSource = strDatenquelle & "JUR"

       Case Is = "Verband Menü"
            Forms(strHauptformular).Controls(strUnterformular).Form.RecordSource = strDatenquelle & "VER"
            
       Case Is = "Organisation Menü"
            Forms(strHauptformular).Controls(strUnterformular).Form.RecordSource = strDatenquelle & "Org"
       
       Case Is = "Freizeit Menü"
            Forms(strHauptformular).Controls(strUnterformular).Form.RecordSource = strDatenquelle & "FZ"
              
       Case Is = "Datenbankmenü"
            Forms(strHauptformular).Controls(strUnterformular).Form.RecordSource = strDatenquelle & "DE"
                     
       Case Else
                        
       End Select


'Die Beschriftung der Unterformulare anpassen
If UFO_nach_Aufrufart(strHauptformular, strUnterformular, intAufrufart) = False Then GoTo sprEnde

'Die Filter der Unterformulare setzen
Forms(strHauptformular).Controls(strUnterformular).Form.Filter = strFilter & "=0"
Forms(strHauptformular).Controls(strUnterformular).Form.FilterOn = True


'Ggf. noch eine Sortierung einstellen
If Leer(strSortierung) = False Then
   Forms(strHauptformular).Controls(strUnterformular).Form.OrderBy = strSortierung
   Forms(strHauptformular).Controls(strUnterformular).Form.OrderByOn = True
   End If




sprEnde:

UFO_nach_HFO_einstellen_Mehrfachtreffer = True


On Error GoTo 0
Exit Function

sprFehler:

UFO_nach_HFO_einstellen_Mehrfachtreffer = False


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Formulare_Modul", "UFO_nach_HFO_einstellen_Mehrfachtreffer", 0, Err.Description)


End Function



'---------------------------------------------------------------------------------------
' Prozedur       : UFO_nach_HFO_einstellen_Einfachtreffer
' Autor          : Stefan
' Datum          : 30.12.2017
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Public Function UFO_nach_HFO_einstellen_Einfachtreffer(strHauptformular As String, strUnterformular As String, strZielformular As String, strProd As String, intID As Long, intAufrufart As Integer) As Boolean

On Error GoTo sprFehler


'Das Unterformular einstellen
Forms(strHauptformular).Controls(strUnterformular).SourceObject = strZielformular

'Die Felder befüllen lassen
If Formular_füllen(Forms(strHauptformular).Controls(strUnterformular).Form, strProd, intID) = False Then Exit Function

'Anhand der Aufrufart die Buttonbezeichnungen ändern
If intAufrufart = 0 Then
   Forms(strHauptformular).Controls(strUnterformular).Form.Button_Übernehmen.Caption = "Zurück"
   Forms(strHauptformular).Controls(strUnterformular).Form.Button_Abbrechen.visible = False
   If Formular_Felder_sperren(Forms(strHauptformular).Controls(strUnterformular).Form) = False Then GoTo sprFehler
   Else
   Forms(strHauptformular).Controls(strUnterformular).Form.Button_Übernehmen.Caption = "Übernehmen"
   Forms(strHauptformular).Controls(strUnterformular).Form.Button_Abbrechen.visible = True
   End If


'Funktion erfolgreich durchgeführt
UFO_nach_HFO_einstellen_Einfachtreffer = True


On Error GoTo 0
Exit Function

sprFehler:

UFO_nach_HFO_einstellen_Einfachtreffer = False

If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Formulare_Modul", "UFO_nach_HFO_einstellen_Einfachtreffer", 0, Err.Description)


End Function



'---------------------------------------------------------------------------------------
' Prozedur       : UFO_nach_HFO_einstellen_Importmenü
' Autor          : Stefan
' Datum          : 20.03.2018
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Public Function UFO_nach_HFO_einstellen_Importmenü(strUnterformular As String, intID As Long, intVerknüpfungs_ID As Long) As Boolean

On Error GoTo sprFehler


UFO_nach_HFO_einstellen_Importmenü = True


Select Case strUnterformular

       Case Is = "Datenimport_Unterformular_Adresse"
            
            'ID und Farbe der Adresse eintragen
            Forms("Import Menü").Adr_ID.Value = intID
            Forms("Import Menü").PersAdr_ID.Value = intVerknüpfungs_ID
            Call Datenimport_Farbe_Adresse_einstellen(6750105, 6750105)
            
            Call Datenimport_Importmenü_einstellen(True, True, False, False, False, False, False, False, False, False, True, True, True, False, True, False, True)
            If Funktion_Datenimport_Importmenü(Forms("Import Menü").XML_ID.Value) = False Then Exit Function
       
       
       Case Is = "Datenimport_Unterformular_Email"
       
            'ID und Farbe der E-Mailadresse eintragen
            Forms("Import Menü").Email_ID.Value = intID
            Forms("Import Menü").PersEmail_ID.Value = intVerknüpfungs_ID
            Call Datenimport_Farbe_Emailadresse_einstellen(6750105, 6750105)
            
            Call Datenimport_Importmenü_einstellen(True, True, False, False, False, False, False, False, False, False, True, True, True, False, True, False, True)
            If Funktion_Datenimport_Importmenü(Forms("Import Menü").XML_ID.Value) = False Then Exit Function
       
       
       Case Is = "Datenimport_Unterformular_Telefon"
            
            'ID und Farbe der Rufnummer eintragen
            Forms("Import Menü").Tel_ID.Value = intID
            Forms("Import Menü").PersTel_ID.Value = intVerknüpfungs_ID
            Call Datenimport_Farbe_Rufnummer_einstellen(6750105, 6750105)
            
            Call Datenimport_Importmenü_einstellen(True, True, False, False, False, False, False, False, False, False, True, True, True, False, True, False, True)
            If Funktion_Datenimport_Importmenü(Forms("Import Menü").XML_ID.Value) = False Then Exit Function
            
            
       Case Is = "Datenimport_Unterformular_Handy"
    
            'ID und Farbe der Rufnummer eintragen
            Forms("Import Menü").Handy_ID.Value = intID
            Forms("Import Menü").PersHandy_ID.Value = intVerknüpfungs_ID
            Call Datenimport_Farbe_Handynummer_einstellen(6750105, 6750105)
            
            Call Datenimport_Importmenü_einstellen(True, True, False, False, False, False, False, False, False, False, True, True, True, False, True, False, True)
            If Funktion_Datenimport_Importmenü(Forms("Import Menü").XML_ID.Value) = False Then Exit Function
       
       Case Else
            Stop
       
       End Select




On Error GoTo 0
Exit Function

sprFehler:

UFO_nach_HFO_einstellen_Importmenü = False

If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Formulare_Modul", "UFO_nach_HFO_einstellen_Importmenü", 0, Err.Description)


End Function





'---------------------------------------------------------------------------------------
' Prozedur       : UFO_nach_HFO_einstellen_Suchformular
' Autor          : Stefan
' Datum          : 03.01.2018
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Public Function UFO_nach_HFO_einstellen_Suchformular(strHauptformular As String, strUnterformular As String, strZielformular As String, bAbbrechen_anzeigen As Boolean) As Boolean

'Bewusst ohne Fehlermeldung: nicht jedes Suchformular hat "Abbrechen"
On Error Resume Next

'Das gewünschte Suchformular einstellen
Forms(strHauptformular).Controls(strUnterformular).SourceObject = strZielformular

'Den Button "Abbrechen" ggf. ausblenden
Forms(strHauptformular).Controls(strUnterformular).Form.Button_Abbrechen.visible = bAbbrechen_anzeigen



End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Suchtreffer_Verknüpfung_erstellen
' Autor          : Stefan
' Datum          : 05.01.2018
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Public Function Suchtreffer_Verknüpfung_erstellen(strHauptformular As String, strUnterformular As String, strZielformular As String, intEinzelOderMehrfachtreffer As Integer, _
                                                  strDatenquelle As String, strGesuchte_ID As String, strTabelle As String, strVerknüpfung_ID As String, intVerknüpfung_ID As Long, _
                                                  strProd_Insert As String, strFilter As String, strHinweistext As String) As Boolean

On Error GoTo sprFehler


Dim intAnzahl_vorhanden As Long
Dim intID_Neu As Long



'Jetzt noch die passende Datenquelle auswählen - zuletzt geändert am: 01.03.2018
Select Case strHauptformular

       Case Is = "Person Menü"
            intAnzahl_vorhanden = SPCount(strGesuchte_ID, strTabelle, strVerknüpfung_ID & "=" & intVerknüpfung_ID & " AND Pers_ID=" & Forms("Person Menü").Pers_ID.Value)

       Case Is = "Gemeinde Menü"
            intAnzahl_vorhanden = SPCount(strGesuchte_ID, strTabelle, strVerknüpfung_ID & "=" & intVerknüpfung_ID & " AND Gmd_ID=" & Forms("Gemeinde Menü").Gmd_ID.Value)

       Case Is = "Jugendring Menü"
            intAnzahl_vorhanden = SPCount(strGesuchte_ID, strTabelle, strVerknüpfung_ID & "=" & intVerknüpfung_ID & " AND JUR_ID=" & Forms("Jugendring Menü").JUR_ID.Value)

       Case Is = "Verband Menü"
            intAnzahl_vorhanden = SPCount(strGesuchte_ID, strTabelle, strVerknüpfung_ID & "=" & intVerknüpfung_ID & " AND VER_ID=" & Forms("Verband Menü").VER_ID.Value)

       
       Case Is = "Organisation Menü"
            intAnzahl_vorhanden = SPCount(strGesuchte_ID, strTabelle, strVerknüpfung_ID & "=" & intVerknüpfung_ID & " AND Org_ID=" & Forms("Organisation Menü").Org_ID.Value)
       
       Case Is = "Freizeit Menü"
            intAnzahl_vorhanden = SPCount(strGesuchte_ID, strTabelle, strVerknüpfung_ID & "=" & intVerknüpfung_ID & " AND FZ_ID=" & Forms("Freizeit Menü").FZ_ID.Value)
            
       Case Is = "Datenbankmenü"
            intAnzahl_vorhanden = SPCount(strGesuchte_ID, strTabelle, strVerknüpfung_ID & "=" & intVerknüpfung_ID & " AND DE_ID=" & Forms("Datenbankmenü").DE_ID.Value)
            
       Case Is = "Import Menü"
            intAnzahl_vorhanden = SPCount(strGesuchte_ID, strTabelle, strVerknüpfung_ID & "=" & intVerknüpfung_ID & " AND Pers_ID=" & Forms("Import Menü").Pers_ID.Value)
            intEinzelOderMehrfachtreffer = 3
            
       Case Else
                        
       End Select



'Die Verknüpfung zum Datensatz ist bereits vorhanden
If intAnzahl_vorhanden > 0 Then
   Call Erfolgsmeldung(2, "Letzte Aktion: " & Format(Time, "HH:MM") & " Uhr: Verknüpfung zu '" & strHinweistext & "' bereits vorhanden (ggf. Status inaktuell).", 0, True, False)
   
   If strHauptformular = "Import Menü" Then
      intID_Neu = SPLookup("Pers" & strVerknüpfung_ID, strTabelle, strVerknüpfung_ID & "=" & intVerknüpfung_ID & " AND Pers_ID=" & Forms("Import Menü").Pers_ID.Value)
      End If
   
   GoTo sprEnde
   End If


'Jetzt Verknüpfung anlegen  - zuletzt geändert am: 01.03.2018
Select Case strHauptformular

       Case Is = "Person Menü"
            intID_Neu = SPAktionsabfrage(strProd_Insert, 1, Forms("Person Menü").Pers_ID.Value, Null, Null, Null, Null, Null, Null, intVerknüpfung_ID, Null, Null, 0, Null, TempVars("Benutzer_ID").Value, 1)
       
       Case Is = "Gemeinde Menü"
            intID_Neu = SPAktionsabfrage(strProd_Insert, 1, Null, Forms("Gemeinde Menü").Gmd_ID.Value, Null, Null, Null, Null, Null, intVerknüpfung_ID, Null, Null, 0, Null, TempVars("Benutzer_ID").Value, 1)
       
       Case Is = "Jugendring Menü"
            intID_Neu = SPAktionsabfrage(strProd_Insert, 1, Null, Null, Forms("Jugendring Menü").JUR_ID.Value, Null, Null, Null, Null, intVerknüpfung_ID, Null, Null, 0, Null, TempVars("Benutzer_ID").Value, 1)
       
       Case Is = "Verband Menü"
            intID_Neu = SPAktionsabfrage(strProd_Insert, 1, Null, Null, Null, Forms("Verband Menü").VER_ID.Value, Null, Null, Null, intVerknüpfung_ID, Null, Null, 0, Null, TempVars("Benutzer_ID").Value, 1)

       
       Case Is = "Organisation Menü"
            intID_Neu = SPAktionsabfrage(strProd_Insert, 1, Null, Null, Null, Null, Forms("Organisation Menü").Org_ID.Value, Null, Null, intVerknüpfung_ID, Null, Null, 0, Null, TempVars("Benutzer_ID").Value, 1)
       
       Case Is = "Freizeit Menü"
            intID_Neu = SPAktionsabfrage(strProd_Insert, 1, Null, Null, Null, Null, Null, Forms("Freizeit Menü").FZ_ID.Value, Null, intVerknüpfung_ID, Null, Null, 0, Null, TempVars("Benutzer_ID").Value, 1)

       Case Is = "Datenbankmenü"
            intID_Neu = SPAktionsabfrage(strProd_Insert, 1, Null, Null, Null, Null, Null, Null, Forms("Datenbankmenü").DE_ID.Value, intVerknüpfung_ID, Null, Null, 0, Null, TempVars("Benutzer_ID").Value, 1)

       Case Is = "Import Menü"
            intID_Neu = SPAktionsabfrage(strProd_Insert, 1, Forms("Import Menü").Pers_ID.Value, Null, Null, Null, Null, Null, Null, intVerknüpfung_ID, Null, Null, 0, Null, TempVars("Benutzer_ID").Value, 1)

       Case Else
                        
       End Select


'Warnhinweis, wenn die Verknüpfung nicht angelegt werden konnte
If intID_Neu = 0 Then
   Call Erfolgsmeldung(2, "Hinzufügen der Verknüpfung zu '" & strHinweistext & "' NICHT erfolgreich durchgeführt.", 1, True, False)
   GoTo sprEnde
   End If


'Erfolgsmeldung, wenn die Verknüpfung erfolgreich angelegt wurde
If intID_Neu > 0 Then
   Call Erfolgsmeldung(2, "Letzte Aktion: " & Format(Time, "HH:MM") & " Uhr: Verknüpfung zu '" & strHinweistext & "' erfolgreich hinzugefügt.", 0, True, False)
   GoTo sprEnde
   End If
    


sprEnde:


'Soll ein Einzelformular oder ein Mehrfachformular aufgerufen werden
Select Case intEinzelOderMehrfachtreffer
       
       'Das Unterformular mit dem Einzeltreffer einstellen
       Case Is = 1
            If UFO_nach_HFO_einstellen_Einfachtreffer(strHauptformular, strUnterformular, strZielformular, strDatenquelle, intVerknüpfung_ID, 1) = False Then Exit Function

       'Die Liste mit den Mehrfachtreffern einstellen und aktualisieren
       Case Is = 2
            If UFO_nach_HFO_einstellen_Mehrfachtreffer(strHauptformular, strUnterformular, strZielformular, strDatenquelle, False, 1, strFilter, vbNullString) = False Then Exit Function
        
       'Im Importmenü weitermachen
       Case Is = 3
            If UFO_nach_HFO_einstellen_Importmenü(strUnterformular, intVerknüpfung_ID, intID_Neu) = False Then Exit Function
               
       End Select



Suchtreffer_Verknüpfung_erstellen = True



On Error GoTo 0
Exit Function

sprFehler:

Suchtreffer_Verknüpfung_erstellen = False


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Formulare_Modul", "Suchtreffer_Verknüpfung_erstellen", 0, Err.Description)


End Function




'---------------------------------------------------------------------------------------
' Prozedur       : UFO_nach_Aufrufart
' Autor          : Stefan
' Datum          : 31.12.2017
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Public Function UFO_nach_Aufrufart(strHauptformular As String, strUnterformular As String, intAufrufart As Integer) As Boolean

On Error GoTo sprFehler




'Button-Beschriftung anpassen
Select Case intAufrufart

       Case Is = 0
            Forms(strHauptformular).Controls(strUnterformular).Form.Button_Ändern.Caption = "ansehen"
       
       Case Else
            Forms(strHauptformular).Controls(strUnterformular).Form.Button_Ändern.Caption = "ändern"
       
       End Select


'Elemente ein- oder ausblenden
Forms(strHauptformular).Controls(strUnterformular).Form.Button_Neu.visible = CBool(intAufrufart)
Forms(strHauptformular).Controls(strUnterformular).Form.Button_Löschen.visible = CBool(intAufrufart)
Forms(strHauptformular).Controls(strUnterformular).Form.Button_umschalten.visible = CBool(intAufrufart)
Forms(strHauptformular).Controls(strUnterformular).Form.Linie44.visible = CBool(intAufrufart)



UFO_nach_Aufrufart = True



On Error GoTo 0
Exit Function

sprFehler:

UFO_nach_Aufrufart = False


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Formulare_Modul", "UFO_nach_Aufrufart", 0, Err.Description)


End Function



'---------------------------------------------------------------------------------------
' Prozedur       : UFO_Verknüpfungsart
' Autor          : Stefan
' Datum          : 02.03.2018
' Beschreibung   : Bestimmt anhand des übergeordneten Formulars die Verknüpfungsart
'---------------------------------------------------------------------------------------
'
Public Function UFO_Verknüpfungsart_HFO(strHFO As String) As Integer
On Error GoTo sprFehler




Select Case strHFO

       Case Is = "Hauptmenü"
            UFO_Verknüpfungsart_HFO = 0
                        
       Case Is = "Person Menü"
            UFO_Verknüpfungsart_HFO = 1
                        
       Case Is = "Gemeinde Menü"
            UFO_Verknüpfungsart_HFO = 2
                        
       Case Is = "Jugendring Menü"
            UFO_Verknüpfungsart_HFO = 3
                        
       Case Is = "Verband Menü"
            UFO_Verknüpfungsart_HFO = 4
                        
       Case Is = "Organisation Menü"
            UFO_Verknüpfungsart_HFO = 5
                        
       Case Is = "Freizeit Menü"
            UFO_Verknüpfungsart_HFO = 6
                        
       Case Is = "Datenbankmenü"
            UFO_Verknüpfungsart_HFO = 7
                                                
       Case Is = "Import Menü"
            UFO_Verknüpfungsart_HFO = 1
                                                
       Case Else
            UFO_Verknüpfungsart_HFO = -1
                                
       End Select

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Formulare_Modul", "UFO_Verknüpfungsart_HFO")

End Function


'---------------------------------------------------------------------------------------
' Prozedur       : UFO_ID_HFO
' Autor          : Stefan
' Datum          : 07.01.2018
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Public Function UFO_ID_HFO(strHFO As String) As Long
On Error GoTo sprFehler



Select Case strHFO
                       
       Case Is = "Person Menü"
            UFO_ID_HFO = Forms("Person Menü").Pers_ID.Value
       
       Case Is = "Gemeinde Menü"
            UFO_ID_HFO = Forms("Gemeinde Menü").Gmd_ID.Value
       
       Case Is = "Jugendring Menü"
            UFO_ID_HFO = Forms("Jugendring Menü").JUR_ID.Value
                        
       Case Is = "Verband Menü"
            UFO_ID_HFO = Forms("Verband Menü").VER_ID.Value
                        
       
       Case Is = "Freizeit Menü"
            UFO_ID_HFO = Forms("Freizeit Menü").FZ_ID.Value
                                
       Case Is = "Organisation Menü"
            UFO_ID_HFO = Forms("Organisation Menü").Org_ID.Value
                                                                
       Case Is = "Datenbankmenü"
            UFO_ID_HFO = Forms("Datenbankmenü").DE_ID.Value
                                
       Case Is = "Import Menü"
            UFO_ID_HFO = Forms("Import Menü").Pers_ID.Value
                                                                
       Case Else
            UFO_ID_HFO = 0
                                
       End Select

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Formulare_Modul", "UFO_ID_HFO")

End Function


'---------------------------------------------------------------------------------------
' Prozedur       : Abbruchwarnung
' Autor          : Stefan
' Datum          : 15.01.2018
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Public Function Abbruchwarnung(bAbbruch As Boolean, Optional intMeldungsart As Integer = 1, _
                               Optional strGeprüftesFormular As String = vbNullString) As Boolean
On Error GoTo sprFehler



'Wenn gar nicht abgebrochen wurde, dann gleich aussteigen
If bAbbruch = False Then GoTo sprAusstieg


'Regulärer Aufruf - direkt aus einem Menü heraus
If intMeldungsart = 1 Then

   'Rückfrage bei erfolgter Datenänderung und Abbruchoption
   Select Case Meldung("Es wurden Daten im Formular geändert. Wenn die Eingabe abgebrochen wird, dann gehen die Änderungen verloren!" & vbCrLf & vbCrLf & _
                      "Wollen Sie wirklich weitermachen?", vbYesNo + vbQuestion, "Rückfrage vor Abbruch")
                      
          Case vbNo
               Abbruchwarnung = False
               Exit Function
            
          End Select
          
   End If


'Alternativer Aufruf - ein Formular soll neu geöffnet werden und muss dafür noch geschlossen werden
If intMeldungsart = 2 Then

   'Rückfrage bei erfolgter Datenänderung und Abbruchoption
   Select Case Meldung("Das Formular '" & strGeprüftesFormular & "' soll geschlossen oder erneut geöffnet werden. Es wurden aber Daten im Formular geändert. Wenn das Formular geschlossen wird, dann gehen die Änderungen verloren!" & vbCrLf & vbCrLf & _
                      "Wollen Sie wirklich weitermachen?", vbYesNo + vbQuestion, "Rückfrage vor möglichem Datenverlust")
                      
          Case vbNo
               Abbruchwarnung = False
               Exit Function
            
          End Select
          
   End If



'Ein weiterer Datensatz soll aufgerufen werden
If intMeldungsart = 3 Then

   'Rückfrage bei erfolgter Datenänderung und Abbruchoption
   Select Case Meldung("Im Formular '" & strGeprüftesFormular & "' soll ein neuer Datensatz aufgerufen werden. Es wurden aber Daten im Formular geändert. Wenn der neue Datensatz aufgerufen wird, dann gehen die vorherigen Änderungen verloren!" & vbCrLf & vbCrLf & _
                      "Wollen Sie wirklich weitermachen?", vbYesNo + vbQuestion, "Rückfrage vor möglichem Datenverlust")
                      
          Case vbNo
               Abbruchwarnung = False
               Exit Function
            
          End Select
          
   End If




sprAusstieg:
Abbruchwarnung = True


Exit Function

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Abbruchwarnung = False
Call Fehler("Formulare_Modul", "Abbruchwarnung")

End Function




'---------------------------------------------------------------------------------------
' Prozedur       : Formular_Felder_sperren
' Autor          : Stefan
' Datum          : 01.01.2018
' Beschreibung   : Sperrt alle Eingabefelder eines Formulars
'---------------------------------------------------------------------------------------
'
Public Function Formular_Felder_sperren(oFormular As Form) As Boolean

On Error GoTo sprFehler


Dim oControl As control



For Each oControl In oFormular.Controls

    Select Case oControl.ControlType
    
           'Bezeichnungsfeld
           Case Is = 100
    
           'Rechteck
           Case Is = 101
    
           'Linie
           Case Is = 102
           
           'Button
           Case Is = 104
           
           'Checkbox,  Textfeld, Dropdownfeld
           Case Is = 106, 109, 111
                oControl.Locked = True
                oControl.enabled = False
           
           Case Else
           
           End Select
    
    
    Next oControl


Set oControl = Nothing

Formular_Felder_sperren = True


On Error GoTo 0
Exit Function

sprFehler:

Formular_Felder_sperren = False

If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Formulare_Modul", "Formular_Felder_sperren", 0, Err.Description)


End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Formular_Schreibschutz_aktiv
' Autor          : Stefan
' Datum          : 02.01.2018
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Public Function Formular_Buttons_sperren(oFormular As Form) As Boolean


On Error GoTo sprFehler


Dim oControl As control

For Each oControl In oFormular.Controls

    Select Case oControl.Name
    
           Case Is = "Button_Übernehmen"
                oControl.Caption = "Zurück"
                oControl.visible = True
    
           Case Is = "Button_Abbrechen"
                oControl.visible = False
    
           Case Is = "Button_Löschen"
                oControl.visible = False
           
           Case Else
           
           End Select
    
    
    Next oControl



Set oControl = Nothing


Formular_Buttons_sperren = True

On Error GoTo 0
Exit Function

sprFehler:

Formular_Buttons_sperren = False

If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Formulare_Modul", "Formular_Buttons_sperren", 0, Err.Description)


End Function





'---------------------------------------------------------------------------------------
' Prozedur        : Formularsortierung
' Autor           : Stefan
' Datum           : 24.04.2019
' Letzte Änderung :
' Beschreibung    : Sortiert ein Formular anhand des übergebenen Datenfeldes
'---------------------------------------------------------------------------------------
'
Public Sub Formularsortierung(oFormular As Variant, strDatenfeld As String, Optional strSortierung As String, Optional strSortierung_alternativ As String)

Dim strSortierung1 As String
Dim strSortierung2 As String


On Error GoTo sprFehler



'Die Standardsortierung festlegen - entweder anhand des übergebenen Wertes, oder anhand des Datenfeldes
If IsMissing(strSortierung) = False Then
   If Leer(strSortierung) = False Then
      strSortierung1 = strSortierung
      
      'Falls nur eine Standardsortierung, nicht aber die alternative Sortierung eingestellt wurde, dann selbst die alternative Sortierung bestimmen
      If IsMissing(strSortierung_alternativ) = True Then
         strSortierung2 = Funktion_Alternativsortierung(strSortierung)
         End If
      
      Else
      strSortierung1 = strDatenfeld
      End If
   
   Else
   strSortierung1 = strDatenfeld
   End If


'Die alternative Standardsortierung festlegen - entweder anhand des übergebenen Wertes, oder anhand des Datenfeldes
If IsMissing(strSortierung_alternativ) = False Then
   If Leer(strSortierung_alternativ) = False Then
      strSortierung2 = strSortierung_alternativ
      Else
      strSortierung2 = strDatenfeld & " DESC"
      End If
   Else
   strSortierung2 = strDatenfeld & " DESC"
   End If



sprWeiter:


'Jetzt die Sortierung für das Formular festlegen
If oFormular.OrderBy = strSortierung1 Then
   oFormular.OrderBy = strSortierung2
   Else
   oFormular.OrderBy = strSortierung1
   End If


'Falls das Formular noch gar nicht sortiert ist, dann jetzt sortieren
If oFormular.OrderByOn = False Then oFormular.OrderByOn = True




On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Formulare_Modul", "Formularsortierung", 0, Err.Description)


End Sub