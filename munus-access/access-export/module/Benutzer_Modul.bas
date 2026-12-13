Option Compare Database
Option Explicit





'---------------------------------------------------------------------------------------
' Prozedur       : Aufruf_Benutzermenü
' Autor          : Stefan
' Datum          : 31.01.2018
' Beschreibung   : Ruft das Benutzermenü auf
'---------------------------------------------------------------------------------------
'
Public Function Aufruf_Benutzermenü(intBenutzer_ID As Long) As Boolean

On Error GoTo sprFehler

'Das Benutzermenü versteckt öffnen
DoCmd.OpenForm "Benutzer Menü", acNormal, , , acFormEdit, acHidden

'Die Felder des Formulars mit Daten befüllen lassen
If Formular_füllen(Forms("Benutzer Menü"), "Prod_Aufruf_Benutzer", intBenutzer_ID) = False Then Exit Function

'Die Voreinstellung bzgl. der Hinweistöne einstellen
Forms("Benutzer Menü").Benutzer_Hinweiston_Klartext.Value = Forms("Benutzer Menü").Benutzer_Hinweiston.Value


'Wenn der Benutzer andere Benutzer verwalten darf, dann das entsprechende Formular einblenden
If TempVars("Benutzer_Berechtigungen_setzen").Value = -1 Then
   Forms("Benutzer Menü").Button_Übernehmen.SetFocus
   Forms("Benutzer Menü").Benutzer_Seite_Benutzerverwaltung.visible = True
   
   If Benutzer_verwalten_Benutzer_einstellen(intBenutzer_ID) = False Then GoTo sprFehler

   Else
   Forms("Benutzer Menü").Button_Übernehmen.SetFocus
   Forms("Benutzer Menü").Benutzer_Seite_Benutzerverwaltung.visible = False
   End If


'Jetzt das Menü sichtbar schalten
Forms("Benutzer Menü").visible = True


Aufruf_Benutzermenü = True

On Error GoTo 0
Exit Function



sprFehler:

Aufruf_Benutzermenü = False

Call Fehler("Benutzer_Modul", "Aufruf_Benutzermenü", 0, Err.Description)

End Function


'---------------------------------------------------------------------------------------
' Prozedur       : Benutzer_verwalten_Benutzer_einstellen
' Autor          : Stefan
' Datum          : 31.01.2018
' Beschreibung   : Befüllt das Unterformular zur Verwaltung der Benutzer
'---------------------------------------------------------------------------------------
'
Public Function Benutzer_verwalten_Benutzer_einstellen(intBenutzer_ID As Long) As Boolean

On Error GoTo sprFehler


'Prüfen, ob das Formular überhaupt geöffnet ist
If isloaded("Benutzer Menü") = False Then GoTo sprFehler

'Prüfen, ob das Unterformular überhaupt sichtbar ist
If Forms("Benutzer Menü").Benutzer_Seite_Benutzerverwaltung.visible = False Then GoTo sprFehler

'Prüfen, ob Daten geändert wurden und abgebrochen werden soll
If Abbruchwarnung(Forms("Benutzer Menü").Benutzer_Unterformular_Benutzerverwaltung.Form.Datenänderung.Value, 3, "Benutzer verwalten") = False Then GoTo sprWeiter

'Variable für Datenänderung zurücksetzen
If Forms("Benutzer Menü").Benutzer_Unterformular_Benutzerverwaltung.Form.Datenänderung.Value = True Then Forms("Benutzer Menü").Benutzer_Unterformular_Benutzerverwaltung.Form.Datenänderung.Value = False

'Die Formularfelder zurücksetzen
If Formular_zurücksetzen(Forms("Benutzer Menü").Benutzer_Unterformular_Benutzerverwaltung.Form) = False Then Exit Function

'Die Felder des Formulars mit Daten befüllen lassen
If Formular_füllen(Forms("Benutzer Menü").Benutzer_Unterformular_Benutzerverwaltung.Form, "Prod_Aufruf_Benutzer", intBenutzer_ID) = False Then Exit Function
   
'Jetzt noch die Voreinstellungen einstellen
Call Voreinstellungen_Benutzer_verwalten(Forms("Benutzer Menü").Benutzer_Unterformular_Benutzerverwaltung.Form)



sprWeiter:

Benutzer_verwalten_Benutzer_einstellen = True

Exit Function

sprFehler:
If Err.Number <> 0 Then
   If Fehler_Entwickler() = True Then Stop: Resume
   Call Fehler("Benutzer_Modul", "Benutzer_verwalten_Benutzer_einstellen")
   End If
Benutzer_verwalten_Benutzer_einstellen = False

End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Benutzereinstellungen_laden
' Autor          : Stefan
' Datum          : 31.01.2018
' Beschreibung   : Lädt die Benutzereinstellungen in die temporären Variablen
'---------------------------------------------------------------------------------------
'
Public Function Benutzereinstellungen_laden(intBenutzer_ID As Long) As Boolean

On Error GoTo sprFehler

Dim rst As DAO.Recordset
Dim i As Integer



Set rst = SPRecordset("Prod_Aufruf_Datenbankeinstellungen", 1, intBenutzer_ID, 3, DLookup("FE_gesperrt", "Frontendeinstellungen", "FE_ID=1"))


If rst Is Nothing Then GoTo sprFehler


With rst
     
     If .EOF Then GoTo sprFehler
     
     
     For i = 0 To rst.Fields.count - 1
         TempVars.Add rst.Fields(i).Name, rst.Fields(i).Value
         Next i
     
     .Close
     End With



Set rst = Nothing


Benutzereinstellungen_laden = True

On Error GoTo 0
Exit Function

sprFehler:

Benutzereinstellungen_laden = False

Set rst = Nothing



If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Benutzer_Modul", "Benutzereinstellungen_laden", 0, Err.Description)


End Function