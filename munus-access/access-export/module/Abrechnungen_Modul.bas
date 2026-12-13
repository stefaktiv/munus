Option Compare Database




'---------------------------------------------------------------------------------------
' Prozedur       : Aufruf_Datenbankabrechnungsmenü
' Autor          : Stefan
' Datum          : 20.11.2018
' Beschreibung   : Ruft das Menü für die Datenbankabrechnung auf
'---------------------------------------------------------------------------------------
'
Sub Aufruf_Datenbankabrechnungsmenü()

On Error GoTo sprFehler



If CInt(TempVars("Benutzer_Abrechnungsdaten_sehen").Value) = 0 Then
   Call Erfolgsmeldung(2, "Der angemeldete Benutzer hat nicht die nötige Berechtigung um das Datenbankabrechnungsmenü aufzurufen!", 2, True, False, vbExclamation, "Fehlermeldung")
   Exit Sub
   End If


'Die Liste der Abrechnungen laden
If SPRecordsource("Prod_Aufruf_Abrechnungen", "", TempVars("VER_ID").Value, _
                  CInt(TempVars("Benutzer_Abrechnungsdaten_schreiben").Value)) = "" Then GoTo sprFehler

'Die Liste der Aufträge laden
If SPRecordsource("Prod_Aufruf_Aufträge", "", TempVars("VER_ID").Value, _
                  CInt(TempVars("Benutzer_Abrechnungsdaten_schreiben").Value)) = "" Then GoTo sprFehler

'Die Liste der Rechnungen laden
If SPRecordsource("Prod_Aufruf_Rechnungen", "", TempVars("VER_ID").Value, _
                  CInt(TempVars("Benutzer_Abrechnungsdaten_schreiben").Value)) = "" Then GoTo sprFehler

'Die Datengrundlage für die Verbands-Auswahl laden
If SPRecordsource("Prod_Aufruf_Abrechnung_VER", "_Abr", 1) = "" Then GoTo sprFehler

'Die Übersichtsliste erstellen
If CInt(TempVars("Benutzer_Abrechnungsdaten_schreiben").Value) = 0 Then
   If SPRecordsource("Prod_Aufruf_Abrechnungsübersicht", "", TempVars("VER_ID").Value) = "" Then GoTo sprFehler
   Else
   If SPRecordsource("Prod_Aufruf_Abrechnungsübersicht", "", 0) = "" Then GoTo sprFehler
   End If


'Das Datenbankabrechnungsmenü erst versteckt öffnen
DoCmd.OpenForm "Datenbankabrechnungsmenü", acNormal, , , acFormEdit, acHidden


'Jetzt die Buttons entsprechend der Nutzerberechtigung einstellen
With Forms("Datenbankabrechnungsmenü").Unterformular_Abrechnungen.Form
     If CInt(TempVars("Benutzer_Abrechnungsdaten_schreiben").Value) = 0 Then .Platzhalter.SetFocus
     .Button_Neu.visible = CBool(TempVars("Benutzer_Abrechnungsdaten_schreiben").Value)
     .Button_Ändern.visible = CBool(TempVars("Benutzer_Abrechnungsdaten_schreiben").Value)
     .Button_Löschen.visible = CBool(TempVars("Benutzer_Abrechnungsdaten_schreiben").Value)
     .Filter = "Abr_ID>0"
     .FilterOn = True
     .OrderBy = "Abr_Kostenvoranschlag,Abr_Datum DESC,Abr_ID"
     .OrderByOn = True
     End With

With Forms("Datenbankabrechnungsmenü").Unterformular_Aufträge.Form
     If CInt(TempVars("Benutzer_Abrechnungsdaten_schreiben").Value) = 0 Then .Platzhalter.SetFocus
     .Button_Neu.visible = CBool(TempVars("Benutzer_Abrechnungsdaten_schreiben").Value)
     .Button_Ändern.visible = CBool(TempVars("Benutzer_Abrechnungsdaten_schreiben").Value)
     .Button_Löschen.visible = CBool(TempVars("Benutzer_Abrechnungsdaten_schreiben").Value)
     .Filter = "Auf_erledigt=0"
     .FilterOn = True
     End With


With Forms("Datenbankabrechnungsmenü").Unterformular_Rechnungen.Form
     If CInt(TempVars("Benutzer_Abrechnungsdaten_schreiben").Value) = 0 Then .Platzhalter.SetFocus
     .Button_Neu.visible = CBool(TempVars("Benutzer_Abrechnungsdaten_schreiben").Value)
     .Button_Ändern.visible = CBool(TempVars("Benutzer_Abrechnungsdaten_schreiben").Value)
     .Button_Löschen.visible = CBool(TempVars("Benutzer_Abrechnungsdaten_schreiben").Value)
     .Filter = "Re_ID>0"
     .FilterOn = True
     End With


'Den Reiter mit der Schnellerfassung nur bei passender Berechtigung einblenden
Forms("Datenbankabrechnungsmenü").Reiter_Schnellerfassung.visible = CBool(TempVars("Benutzer_Abrechnungsdaten_schreiben").Value)

'Den Reiter mit den Listen nur bei passender Berechtigung einblenden
Forms("Datenbankabrechnungsmenü").Reiter_Listen.visible = CBool(TempVars("Benutzer_Abrechnungsdaten_schreiben").Value)


Forms("Datenbankabrechnungsmenü").Unterformular_Übersicht.Form.Filter = "VER_ID>0"
Forms("Datenbankabrechnungsmenü").Unterformular_Übersicht.Form.FilterOn = True


'Jetzt das Formular noch sichtbar schalten
Forms("Datenbankabrechnungsmenü").visible = True



On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Abrechnungen_Modul", "Aufruf_Datenbankabrechnungsmenü", 0, Err.Description)


End Sub