Option Compare Database
Option Explicit

'Freizeitvariablen
Public strSucheFreizeitKennung As String
Public strSucheFreizeitNummer As String
Public strSucheFreizeitOrt  As String
Public strSucheFreizeitLand As String
Public strSucheFreizeitBeginn As String

'Aufrufart einer Freizeit - 0 = ansehen // 1 = ändern // 2 = neu erstellen
Public intFreizeitAufrufart As Integer





'---------------------------------------------------------------------------------------
' Prozedur       : Aufruf_Freizeitmenü
' Autor          : Stefan Bauer
' Datum          : 25.10.2014
' Beschreibung   : Ruft das Freizeitmenü anhand der FZ_ID auf
'---------------------------------------------------------------------------------------
'
Public Function Aufruf_Freizeitmenü(intFZ_ID As Long, intAufrufart As Integer) As Boolean

Dim rst As DAO.Recordset


On Error GoTo sprFehler

'Die Unterformulare lesen die Aufrufart beim Laden noch aus der globalen Variable,
'weil der Merker im Menü erst nach dem Öffnen gesetzt wird (siehe Aufrufart_Menü)
intFreizeitAufrufart = intAufrufart


'Fehler abfangen
If SPCount("FZ_ID", "Freizeiten", "FZ_ID=" & intFZ_ID) = 0 Or intFZ_ID = 0 Then
   Call Erfolgsmeldung(2, "Fehler! es wurde keine gültige ID der Freizeit übergeben! Bitte versuchen Sie es noch einmal...", 2, True, False)
   GoTo sprAusstieg
   End If


'Falls das Freizeitmenü noch geöffnet war, jetzt schließen
If isloaded("Freizeit Menü") = True Then
   
   'Vorab noch prüfen, ob im bereits geöffneten Menü Daten geändert wurden, die noch nicht gespeichert sind
   If Abbruchwarnung(Forms("Freizeit Menü").Datenänderung.Value, 2, "Freizeit Menü") = False Then GoTo sprAusstieg

   
   DoCmd.Close acForm, "Freizeit Menü", acSaveYes
   End If



'Die Datengrundlage für die Unterformulare laden - allerdings nur für angezeigte Reiter
Set rst = SPRecordset("Prod_Aufruf_Freizeit_Menü", 1, intFZ_ID, TempVars("Benutzer_ID").Value, intAufrufart, 1)

With rst
     
     If .Fields("Reiter_Buchhaltung").Value = True Then
        If SPRecordsource("Prod_Aufruf_Freizeit_Finanzen_Eckdaten", "", intFZ_ID) = "" Then GoTo sprFehler
        If SPRecordsource("Prod_Aufruf_Buchungen", "_FZ", 2, , intFZ_ID) = "" Then GoTo sprFehler
        End If
     
     
     If .Fields("Reiter_Gruppen").Value = True Then
        If SPRecordsource("Prod_Aufruf_Freizeit_Gruppen", "", intFZ_ID) = "" Then GoTo sprFehler
        End If
     
     If .Fields("Reiter_Konto").Value = True Then
        If SPRecordsource("Prod_Aufruf_PersKto", "_FZ", intFZ_ID, , 6) = "" Then GoTo sprFehler
        End If
     
     If .Fields("Reiter_weitere_Veranstalter").Value = True Then
        If SPRecordsource("Prod_Aufruf_FZVER", "_gebucht", intFZ_ID, TempVars("VER_ID").Value, 1) = "" Then GoTo sprFehler
        If SPRecordsource("Prod_Aufruf_FZVER", "_verfügbar", intFZ_ID, TempVars("VER_ID").Value, 2) = "" Then GoTo sprFehler
        End If
     
     End With



If SPRecordsource("Prod_Aufruf_Freizeit_Dokumente", "", intFZ_ID, 1) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_Freizeit_Mitarbeiter", "", intFZ_ID) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_Freizeit_Teilnehmer_Eckdaten", "", intFZ_ID) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_Freizeit_Teilnehmer", "", intFZ_ID) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_Freizeitoptionen", "_FZM", 1, intFZ_ID, -1) = "" Then GoTo sprFehler



'Datengrundlage für die Art der Freizeit erstellen
If Abfrage_existiert("ptProd_Aufruf_Katalogwerte_2") = False Then
   If SPRecordsource("Prod_Aufruf_Katalogwerte", "_2", 1, 2) = "" Then GoTo sprFehler
   End If

'Datengrundlage für die Bestätigungsart erstellen
If Abfrage_existiert("ptProd_Aufruf_Katalogwerte_5") = False Then
   If SPRecordsource("Prod_Aufruf_Katalogwerte", "_5", 1, 5) = "" Then GoTo sprFehler
   End If

'Status der Freizeit
If Abfrage_existiert("ptProd_Aufruf_Katalogwerte_25") = False Then
   If SPRecordsource("Prod_Aufruf_Katalogwerte", "_25", 1, 25) = "" Then GoTo sprFehler
   End If

'Logo der Freizeit
If Abfrage_existiert("ptProd_Aufruf_Katalogwerte_26") = False Then
   If SPRecordsource("Prod_Aufruf_Katalogwerte", "_26", 1, 26) = "" Then GoTo sprFehler
   End If

'Status der Freizeit
If Abfrage_existiert("ptProd_Aufruf_Katalogwerte_27") = False Then
   If SPRecordsource("Prod_Aufruf_Katalogwerte", "_27", 1, 27) = "" Then GoTo sprFehler
   End If


'Das Freizeitmenü versteckt öffnen
DoCmd.OpenForm "Freizeit Menü", acNormal, , , acFormEdit, acHidden


'Die Aufrufart übergeben
Forms("Freizeit Menü").Aufrufart.Value = intAufrufart

'Die Felder des Formulars mit Daten befüllen lassen
If Formular_füllen(Forms("Freizeit Menü"), "Prod_Aufruf_Freizeit", intFZ_ID) = False Then Exit Function


'Übergangslösung für Nullwert beim Führungszeugnis
If SPAktionsabfrage("Prod_Dlookup_Führungszeugnis", 1, intFZ_ID, 2) = 1 Then Forms("Freizeit Menü").FZ_Führungszeugnis_erforderlich.Value = Null



'Jetzt das Freizeitmenü sperren, falls im Lesemodus geöffnet
If intAufrufart = 0 Then
   If Formular_Felder_sperren(Forms("Freizeit Menü")) = False Then GoTo sprFehler
   End If


'Spezielle Aktionen für den Änderungsmodus
If intAufrufart > 0 Then

   'Bearbeitung der Felder für den Frühbucherrabatt
   Call FZ_Frühbucherrabatt_einstellen

   'Bearbeitung der Felder für den Gruppenrabatt
   Call FZ_Gruppenrabatt_einstellen
   
   End If



'Jetzt die Voreinstellungen des Formulars anwenden
Call Freizeitmenü_Voreinstellungen(intAufrufart, intFZ_ID)


'Jetzt das Formular anzeigen
Forms("Freizeit Menü").visible = True


'Jetzt noch die Freizeitoptionen einstellen
Call Freizeitmenü_FZO_einstellen(intFZ_ID)


'Filter für die Unterformulare setzen
Call Freizeitmenü_aktualisieren("Optionen")
Call Freizeitmenü_aktualisieren("Teilnehmer")
Call Freizeitmenü_aktualisieren("Mitarbeiter")



'Die Vorfilterung und Voreinstellungen für die Reiter einstellen
With rst
          
     
     'Freizeit_Unterformular_Buchhaltung - FZ Buchungen - Freizeit_Unterformular_Buchhaltung_Eckdaten - Freizeit Finanzen Eckdaten
     If .Fields("Reiter_Buchhaltung").Value = True Then
        Forms("Freizeit Menü").Freizeit_Unterformular_Buchhaltung.Form.Freizeit_Unterformular_Buchhaltung_Eckdaten.Form.Filter = "FZ_ID>0"
        Forms("Freizeit Menü").Freizeit_Unterformular_Buchhaltung.Form.Freizeit_Unterformular_Buchhaltung_Eckdaten.Form.FilterOn = True
     
        End If
     
     'Die Filterung für zusätzliche Veranstalter einstellen, soweit dies notwendig ist
     If .Fields("Reiter_weitere_Veranstalter").Value = True Then
        Forms("Freizeit Menü").Freizeit_Unterformular_weitere_Veranstalter.SourceObject = "Freizeit Veranstalter gewählt"
        Forms("Freizeit Menü").Freizeit_Unterformular_verfügbare_Veranstalter.SourceObject = "Freizeit Veranstalter verfügbar"
        Call Freizeit_weitere_Veranstalter_Filter
        Else
        If SPRecordsource("Prod_Aufruf_FZVER", "_gebucht", intFZ_ID, TempVars("VER_ID").Value, 1) = "" Then GoTo sprFehler
        If SPRecordsource("Prod_Aufruf_FZVER", "_verfügbar", intFZ_ID, TempVars("VER_ID").Value, 2) = "" Then GoTo sprFehler
        End If


     'Das Unterformular für das Konto einstellen, falls eines vorhanden ist
     If rst.Fields("Reiter_Konto").Value = True Then
        If UFO_nach_HFO_einstellen_Mehrfachtreffer("Freizeit Menü", "Freizeit_Unterformular_Konto", "Konto Mehrfachtreffer", "ptProd_Aufruf_PersKto_", False, intAufrufart, "PersKto_inaktuell") = False Then Exit Function
        End If
     
     'Das Unterformular für die Buchungen einstellen, falls es geladen wird
     If .Fields("Reiter_Buchhaltung").Value = True Then
        Forms("Freizeit Menü").Freizeit_Unterformular_Buchhaltung.Form.Filter = "BU_ID>0"
        Forms("Freizeit Menü").Freizeit_Unterformular_Buchhaltung.Form.FilterOn = True
        End If
     
     
     'Das Unterformular für die Gruppen einstellen, falls es geladen wird
     If .Fields("Reiter_Gruppen").Value = True Then
        Forms("Freizeit Menü").Freizeit_Unterformular_Gruppen.SourceObject = "FZ Gruppe Mehrfachtreffer"
        Forms("Freizeit Menü").Freizeit_Unterformular_Gruppen.Form.Filter = "Res_ID > 0"
        Forms("Freizeit Menü").Freizeit_Unterformular_Gruppen.Form.FilterOn = True
        Forms("Freizeit Menü").Freizeit_Unterformular_Gruppen.Form.OrderBy = "Res_Titel"
        Forms("Freizeit Menü").Freizeit_Unterformular_Gruppen.Form.OrderByOn = True
        Else
        If SPRecordsource("Prod_Aufruf_Freizeit_Gruppen", "", intFZ_ID) = "" Then GoTo sprFehler
        End If
     
     
     
     'Die Filterung bei den Freizeitdokumenten einstellen
     Forms("Freizeit Menü").Freizeit_Unterformular_Dokumente.Form.Filter = "DS_ID>0"
     Forms("Freizeit Menü").Freizeit_Unterformular_Dokumente.Form.FilterOn = True
        
     'Die Sortierung für die Optionen einstellen
     If DCount("FZO_ID", "ptProd_Aufruf_Freizeitoptionen_FZM") > 0 Then
        Forms("Freizeit Menü").Unterformular_Optionen_Auflistung.Form.OrderBy = "Res_Sortierung , Res_ID"
        Forms("Freizeit Menü").Unterformular_Optionen_Auflistung.Form.OrderByOn = True
        End If
         
     'Die Sortierung für die Freizeitmitarbeiter einstellen
     Forms("Freizeit Menü").Freizeit_Unterformular_Mitarbeiter.Form.OrderBy = "Pers_Nachname, Pers_Vorname"
     Forms("Freizeit Menü").Freizeit_Unterformular_Mitarbeiter.Form.OrderByOn = True
     
     'Die Sortierung für die Freizeitteilnehmer einstellen
     Forms("Freizeit Menü").Freizeit_Unterformular_Teilnehmer.Form.OrderBy = "Pers_Nachname, Pers_Vorname"
     Forms("Freizeit Menü").Freizeit_Unterformular_Teilnehmer.Form.OrderByOn = True
     
     .Close
     End With
     

Set rst = Nothing




sprAusstieg:

'Funktion erfolgreich durchlaufen
Aufruf_Freizeitmenü = True


On Error GoTo 0
Exit Function

sprFehler:


Aufruf_Freizeitmenü = False


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Freizeiten_Modul", "Aufruf_Freizeitmenü", 0, Err.Description)


End Function




'---------------------------------------------------------------------------------------
' Prozedur       : Funktion_Freizeit_prüfen_dann_löschen
' Autor          : Stefan
' Datum          : 17.03.2017
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Sub Funktion_Freizeit_prüfen_dann_löschen(intFZ_ID As Integer)
On Error GoTo sprFehler


Dim intFreizeitverknüpfungen As Integer
Dim strWarnungstextTemp As String


'Freizeitverknüpfungen zählen
intFreizeitverknüpfungen = SPCount("PersFZ_ID", "PersFZ", "FZ_ID=" & CStr(intFZ_ID))

'Es wurden Verknüpfungen zur Freizeit gefunden
If intFreizeitverknüpfungen > 0 Then
   
   'Warnungstext anhand der Anzahl der Treffer zusammenstellen
   If intFreizeitverknüpfungen = 1 Then
      strWarnungstextTemp = "besteht noch " & intFreizeitverknüpfungen & " Verknüpfung mit Freizeitteilnehmern oder Mitarbeitern!"
      Else
      strWarnungstextTemp = "bestehen noch " & intFreizeitverknüpfungen & " Verknüpfungen mit Freizeitteilnehmern oder Mitarbeitern!"
      End If
   
   'Warnen, da noch Verknüpfungen bestehen
   Select Case Meldung("ACHTUNG!" & vbCrLf & vbCrLf & _
                      "Für die zu löschende Freizeit" & vbCrLf & vbCrLf & _
                      "FZ-ID.:       " & intFZ_ID & vbCrLf & _
                      "Ort:          " & strSucheFreizeitOrt & vbCrLf & _
                      "Land:         " & strSucheFreizeitLand & vbCrLf & _
                      "Beginn:       " & strSucheFreizeitBeginn & vbCrLf & _
                      vbCrLf & vbCrLf & strWarnungstextTemp & vbCrLf & vbCrLf & _
                      "Wenn Sie die Freizeit löschen, gehen die Verknüpfungen alle verloren!" & vbCrLf & vbCrLf & _
                      "Wollen Sie trotzdem weitermachen und die Freizeit löschen?", vbYesNo + vbExclamation)
               Case vbNo
                    Exit Sub
               End Select
               
   
   End If


'Entweder es waren keine Verknüpfungen zur Freizeit vorhanden, oder sie sind gelöscht - jetzt Freizeit löschen
If SPAktionsabfrage("Prod_Delete_Freizeit", 1, intFZ_ID, 1) = 0 Then
   Call Erfolgsmeldung(1, "Fehler beim Löschen der Freizeit!", 1, True, False, vbExclamation, "Fehlermeldung")
   Exit Sub
   End If

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Freizeiten_Modul", "Funktion_Freizeit_prüfen_dann_löschen")

End Sub



'---------------------------------------------------------------------------------------
' Prozedur       : Freizeit_Änderungen_speichern
' Autor          : Stefan
' Datum          : 12.03.2018
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Public Function Freizeit_Änderungen_speichern(bMeldung As Boolean) As Boolean

On Error GoTo sprFehler

Dim oForm As Form


If isloaded("Freizeit Menü") = False Then GoTo sprFehler


Set oForm = Forms("Freizeit Menü")


'Code zuletzt geändert am: 14.10.2020
If SPAktionsabfrage("Prod_Update_Freizeit", 1, oForm.FZ_ID.Value, TempVars("VER_ID").Value, oForm.BUK_ID_Einnahmen.Value, oForm.BUK_ID_Ausgaben.Value, CIntNull(oForm.FZ_Profil.Value), CIntNull(oForm.FZ_Art.Value), CIntNull(oForm.QF_Art.Value), CIntNull(oForm.FZ_Status.Value), CIntNull(oForm.FZ_Logo.Value), _
                     CNullString(oForm.FZ_Ort.Value), CNullString(oForm.FZ_Land.Value), CNullString(oForm.FZ_Abfahrtsort.Value), CNullString(oForm.FZ_Anreise.Value), _
                     oForm.FZ_Alter_min.Value, oForm.FZ_Alter_max.Value, SQLDatum(oForm.FZ_Beginn.Value), SQLDatum(oForm.FZ_Ende.Value), SQLDatum(oForm.FZ_Anmeldeschluss.Value), oForm.FZ_Preis.Value, oForm.FZ_Anzahlung.Value, oForm.FZ_Mitarbeiterpreis.Value, CNullString(oForm.FZ_Preis_Info.Value), _
                     CInt(oForm.FZ_Frühbucherrabatt.Value), SQLDatum(oForm.FZ_Frühbucherrabatt_Datum.Value), oForm.FZ_Frühbucherrabatt_Preis.Value, CInt(oForm.FZ_Gruppenrabatt.Value), _
                     oForm.FZ_Gruppenrabatt_Preis.Value, oForm.FZ_TN_max.Value, oForm.FZ_TN_min.Value, CInt(oForm.FZ_TN_Geschlecht_egal.Value), oForm.FZ_TN_max_männlich.Value, _
                     oForm.FZ_TN_max_weiblich.Value, CNullString(oForm.FZ_Titel.Value), CNullString(oForm.FZ_Titel_Geschlecht.Value), CNullString(oForm.FZ_Titel_Zusatz.Value), CNullString(oForm.FZ_Leitung.Value), CNullString(oForm.FZ_Beschreibung.Value), CNullString(oForm.FZ_Leistungen.Value), CNullString(oForm.FZ_Leistungen_extern.Value), oForm.FZ_Bestätigungsart.Value, _
                     CInt(oForm.FZ_Gruppen.Value), CInt(oForm.FZ_Schwimmbadbesuch.Value), CIntOderNull(oForm.FZ_Führungszeugnis_erforderlich.Value), CIntOderNull(oForm.FZ_weitere_Veranstalter.Value), CIntOderNull(oForm.FZ_separates_Konto.Value), _
                     CInt(oForm.FZ_online.Value), SQLDatum(oForm.FZ_online_am.Value), Null, CNullString(oForm.FZ_online_URL.Value), _
                     CInt(oForm.FZ_online_Mail_VER.Value), CInt(oForm.FZ_online_Mail_TN.Value), CInt(oForm.FZ_online_Status_Person.Value), CInt(oForm.FZ_online_Gruppe.Value), CInt(oForm.FZ_online_Pflichtfeldreduzierung.Value), _
                     CInt(oForm.FZ_online_Geschwisterrabatt.Value), CInt(oForm.FZ_online_Optionsfeld_1.Value), CNullString(oForm.FZ_online_Optionsfeld_1_Beschr.Value), CInt(oForm.FZ_online_Optionsfeld_2.Value), CNullString(oForm.FZ_online_Optionsfeld_2_Beschr.Value), CInt(oForm.FZ_online_Optionsfeld_3.Value), _
                     CNullString(oForm.FZ_online_Optionsfeld_3_Beschr.Value), CInt(oForm.FZ_online_Einzelanmeldung.Value), CInt(oForm.FZ_online_Gruppenanmeldung.Value), 0, CNullString(oForm.FZ_online_MA_ZC.Value), CNullString(oForm.FZ_online_Zusatztext_1.Value), _
                     CNullString(oForm.FZ_online_Zusatztext_2.Value), CNullString(oForm.FZ_online_Zusatztext_3.Value), CNullString(oForm.FZ_online_Zusatztext_4.Value), CNullString(oForm.FZ_online_Zusatztext_5.Value), CNullString(oForm.FZ_online_Zusatztext_6.Value), TempVars("Benutzer_ID").Value, 2, _
                     Mitarbeitercode_normalisieren(oForm.FZ_online_MA_Code.Value)) = 0 Then GoTo sprFehler

   


oForm.Datenänderung.Value = False

If Formular_zurücksetzen(Forms("Freizeit Menü")) = False Then GoTo sprFehler


If bMeldung = True Then Call Erfolgsmeldung(2, "Die geänderten Daten der Freizeit wurden gespeichert", 0, True, False)


Freizeit_Änderungen_speichern = True

Set oForm = Nothing

Exit Function


sprFehler:
If Err.Number <> 0 Then
   If Fehler_Entwickler() = True Then Stop: Resume
   Call Fehler("Freizeiten_Modul", "Freizeit_Änderungen_speichern")
   End If
Call Erfolgsmeldung(2, "Fehler beim Updaten der Freizeit!", 3, True, False)
Freizeit_Änderungen_speichern = False
Set oForm = Nothing

Exit Function


End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Funktion_Freizeitbelegung_prüfen
' Autor          : Stefan
' Datum          : 05.05.2018
' Beschreibung   : Funktion zum Prüfen, ob eine Freizeit voll ist
'---------------------------------------------------------------------------------------
'
Public Function Funktion_Freizeitbelegung_prüfen(intPersFZ_ID As Long, intErfolgsmeldung As Integer) As Integer



On Error GoTo sprFehler



Funktion_Freizeitbelegung_prüfen = 0


'Fehler abfangen
If isloaded("Anmeldung Menü") = False Then
   Call Erfolgsmeldung(2, "Fehler! Das Freizeitmenü wurde vor der Prüfung der Warteliste nicht korrekt geladen!", 1, True, False)
   Exit Function
   End If



'Verfügbarkeit der Freizeitbelegung prüfen
Select Case SPAktionsabfrage("Prod_Dlookup_Warteliste", 1, intPersFZ_ID)

       'Fehlermeldung, falls das Geschlecht der Person nicht eingetragen ist
       Case Is = -1
            Call Erfolgsmeldung(intErfolgsmeldung, "Das Geschlecht des Teilnehmers ist nicht eingetragen oder unbekannt. Für die Freizeit gibt es geschlechtsbezogene maximale Teilnehmerzahlen. Bitte manuell prüfen!", 1, True, False)
            Funktion_Freizeitbelegung_prüfen = -1
       
       'Allgemeiner Fehler
       Case Is = 0
            Call Erfolgsmeldung(intErfolgsmeldung, "Fehler bei der Überprüfung der ggf. vorhandenen Warteliste der Freizeit! Bitte wenden Sie sich an Ihren Administrator", 1, True, False)
            Funktion_Freizeitbelegung_prüfen = 0
       
       'Es ist noch ein Platz vorhanden
       Case Is = 1
            Funktion_Freizeitbelegung_prüfen = 1
        
       'Kein Platz mehr frei - geschlechtsunabhängig
       Case Is = 2
            Funktion_Freizeitbelegung_prüfen = 2
            Call Erfolgsmeldung(intErfolgsmeldung, "Die Freizeit ist bereits voll belegt - der Teilnehmer wird auf die Warteliste gesetzt!", 1, True, False)
            GoTo sprAuf_Warteliste_setzen
       
       'Kein Platz mehr frei - männliche Teilnehmer
       Case Is = 3
            Funktion_Freizeitbelegung_prüfen = 3
            Call Erfolgsmeldung(intErfolgsmeldung, "Die Plätze für männliche Teilnehmer sind bereits voll belegt. Der Teilnehmer wird auf die Warteliste gesetzt!", 1, True, False)
            GoTo sprAuf_Warteliste_setzen
       
       'Kein Platz mehr frei - weibliche Teilnehmerinnen
       Case Is = 4
            Funktion_Freizeitbelegung_prüfen = 4
            Call Erfolgsmeldung(intErfolgsmeldung, "Die Plätze für weibliche Teilnehmerinnen sind bereits voll belegt. Die Teilnehmerin wird auf die Warteliste gesetzt!", 1, True, False)
            GoTo sprAuf_Warteliste_setzen
       
       End Select
       



On Error GoTo sprFehler   'zurück zur Fehlerbehandlung (statt GoTo 0)
Exit Function


sprAuf_Warteliste_setzen:
            
            
'Zuerst einmal die Warteliste in der Freizeitanmeldung eintragen - Code zuletzt geändert am: 14.10.2020 (durch: Stefan)
If SPAktionsabfrage("Prod_Update_PersFZ", 1, intPersFZ_ID, , , , , , , , , , , , , , , , , 1, , , , , , , , , , , , , , , , , , , , , , TempVars("Benutzer_ID").Value, 1) = 0 Then GoTo sprFehler

'Im Anmeldemenü den Merker bei der Warteliste setzen
Forms("Anmeldung Menü").PersFZ_Warteliste.Value = True

'Jetzt die Statusänderung anstoßen - fällige Teilnehmer- oder Stornogebühren werden dabei gelöscht
If SPAktionsabfrage("Prod_Update_PersFZ_Statusänderung", 1, intPersFZ_ID, 31, TempVars("Benutzer_ID").Value) = 0 Then Call Erfolgsmeldung(2, "Fehler bei der Abarbeitung der Stornierung - bitte Ergebnis noch einmal kontrollieren!", 2, True, False)

'(((Logfile-Eintrag Freizeitanmeldung)))
If SPAktionsabfrage("Prod_Insert_LogPersFZ", 1, intPersFZ_ID, "Person automatisch auf Warteliste gestellt", 0, _
                    "", TempVars("Benutzer_ID").Value, 1) = 0 Then
   Call Erfolgsmeldung(5, "Fehler beim Erstellen des Logfile-Eintrags!", 1, True, False)
   End If


On Error GoTo 0
Exit Function

sprFehler:
Funktion_Freizeitbelegung_prüfen = 0
Call Fehler("Freizeiten_Modul", "Funktion_Freizeitbelegung_prüfen", 0, Err.Description)

End Function





'**************************************************************
'*** 10.  Frei gewordenen Freizeitplatz prüfen & vergeben   ***
'**************************************************************

Public Function Funktion_frei_gewordenen_Freizeitplatz_prüfen(intFZ_ID As Long, intPers_Geschlecht As Integer, intErfolgsmeldung As Integer, Optional intPersFZ_ID_TN As Integer = 0) As Boolean


Dim intPersFZ_ID As Long
Dim rst As DAO.Recordset



On Error GoTo sprFehler


'Prüfroutine aufrufen
intPersFZ_ID = SPAktionsabfrage("Prod_Dlookup_Warteliste", 1, intPersFZ_ID_TN, intFZ_ID, intPers_Geschlecht)


'Ergebnis auswerten
Select Case intPersFZ_ID

       'Es wurde ein freier Platz gefunden - zur Belegung anbieten
       Case Is > 0
                        
            Set rst = SPRecordset("Prod_Aufruf_Anmeldung_Eckdaten", 1, intPersFZ_ID)
                                    
            Select Case Meldung("Durch das Löschen der Anmeldung, wird auf der Freizeit wieder ein Platz frei!" & vbCrLf & vbCrLf & _
                               "Auf der Warteliste der Freizeit steht auf dem ersten Platz " & vbCrLf & vbCrLf & rst.Fields("Pers_Vorname").Value & _
                               " " & rst.Fields("Pers_Nachname").Value & ", * " & rst.Fields("Pers_Geburtsdatum").Value & vbCrLf & vbCrLf & _
                               "Wollen Sie diese Person auf den freien Platz nachrücken lassen?", vbYesNo)
                   
                   Case vbNo
                        GoTo sprWeiter
                 
                 
                   Case vbYes
                          
                        'Speichern, falls das Anmeldemenü noch geöffnet ist
                        If isloaded("Anmeldung Menü") = True Then
                           Forms("Anmeldung Menü").Requery
                           End If
                          
                        'Aufruf des Anmeldemenüs anhand der Anmelde-ID
                        If Aufruf_Anmeldemenü(intPersFZ_ID, 1) = False Then GoTo sprWeiter
                    
                        'Person von der Warteliste nehmen
                        Forms("Anmeldung Menü").PersFZ_Warteliste.Value = False
                        
                        
                   End Select
       
            Set rst = Nothing
       
       
       'Fehlerbehandlung
       Case Is = 0
            GoTo sprFehler
       
       'Die Warteliste ist leer
       Case Is = -1
            Call Erfolgsmeldung(intErfolgsmeldung, "Es gibt keinen Teilnehmer auf der Warteliste, der nachrücken kann", 0, True, False)
            
       'Niemand kann nachrücken, weil kein Platz mehr frei ist
       Case Is = -2
            Call Erfolgsmeldung(intErfolgsmeldung, "Trotz des frei gewordenen Freizeitplatzes ist die Freizeit voll belegt. Daher rückt keine Person automatisch von der Warteliste nach.", 0, True, False)

       'Es könnte jemand nachrücken - vorher war aber auch schon ein Platz frei
       Case Is = -3
            Call Erfolgsmeldung(intErfolgsmeldung, "Ein Teilnehmer könnte von der Warteliste nachrücken. Allerdings war schon vorher ein Platz frei. Ggf. ist der Teilnehmer absichtlich auf die Warteliste gesetzt worden?", 1, True, False)

       'Es kann kein männlicher Teilnehmer nachrücken, weil kein Platz mehr frei ist
       Case Is = -4
            Call Erfolgsmeldung(intErfolgsmeldung, "Es kann kein männlicher Teilnehmer der Warteliste nachrücken, da die maximale TN-Anzahl bereits erreicht ist. Ggf. war die Zahl vorher bereits überschritten?", 1, True, False)

       'Es könnte ein männlicher Teilnehmer nachrücken - vorher war aber auch schon ein Platz frei
       Case Is = -5
            Call Erfolgsmeldung(intErfolgsmeldung, "Ein männlicher Teilnehmer könnte von der Warteliste nachrücken. Allerdings war schon vorher ein Platz frei. Ggf. ist der Teilnehmer absichtlich auf die Warteliste gesetzt worden?", 1, True, False)

       'Es kann kein weiblicher Teilnehmer nachrücken, weil kein Platz mehr frei ist
       Case Is = -6
            Call Erfolgsmeldung(intErfolgsmeldung, "Es kann keine Teilnehmerin der Warteliste nachrücken, da die maximale TN-Anzahl bereits erreicht ist. Ggf. war die Zahl vorher bereits überschritten?", 1, True, False)

       'Es kann kein weiblicher Teilnehmer nachrücken, weil kein Platz mehr frei ist
       Case Is = -7
            Call Erfolgsmeldung(intErfolgsmeldung, "Eine Teilnehmerin könnte von der Warteliste nachrücken. Allerdings war schon vorher ein Platz frei. Ggf. ist die Teilnehmerin absichtlich auf die Warteliste gesetzt worden?", 1, True, False)

    
       End Select



sprWeiter:

'Falls das Freizeitmenü geöffnet ist, trotzdem TN-Liste erneuern
If isloaded("Freizeit Menü") = True Then
   If Forms("Freizeit Menü").FZ_ID.Value = intFZ_ID Then
      Forms("Freizeit Menü").Freizeit_Unterformular_Teilnehmer.Form.Filter = Forms("Freizeit Menü").Freizeit_Unterformular_Teilnehmer.Form.Filter
      End If
   End If


Funktion_frei_gewordenen_Freizeitplatz_prüfen = True



On Error GoTo 0
Exit Function



sprFehler:

Set rst = Nothing

Funktion_frei_gewordenen_Freizeitplatz_prüfen = False

Call Fehler("Freizeiten_Modul", "Funktion_frei_gewordenen_Freizeitplatz_prüfen", 0, Err.Description)


End Function






'---------------------------------------------------------------------------------------
' Prozedur       : Funktion_Alter_Freizeitteilnehmer_prüfen
' Autor          : Stefan
' Datum          : 19.03.2017
' Beschreibung   : Prüfen, ob eine Person zu jung oder alt für die Freizeit ist
'                  Zuletzt Monat beim Alter mit hinzugefügt
'---------------------------------------------------------------------------------------
'
Public Function Funktion_Alter_Freizeitteilnehmer_prüfen(intAlterMin As Integer, intAlterMax As Integer, strGeburtstagTemp As String, strFreizeitbeginn) As Boolean

Dim intAlterBeiFZ As Integer
Dim intMonatBeiFZ As Integer
Dim intGeburtstagMonat As Integer
Dim intGeburtstagTag As Integer
Dim intFreizeitbeginnMonat As Integer
Dim intFreizeitbeginnTag As Integer

Dim strMonatBeiFZ As String


On Error GoTo sprFehler

'Geburtsmonat und den Tag des Geburtsdatums herausfinden
intGeburtstagMonat = Val(Mid$(strGeburtstagTemp, 4, 2))
intGeburtstagTag = Val(Mid$(strGeburtstagTemp, 1, 2))
intFreizeitbeginnMonat = Val(Mid$(strFreizeitbeginn, 4, 2))
intFreizeitbeginnTag = Val(Mid$(strFreizeitbeginn, 1, 2))


'Alter bei Freizeitbeginn bestimmen
intAlterBeiFZ = DateDiff("yyyy", strGeburtstagTemp, strFreizeitbeginn)
intMonatBeiFZ = DateDiff("m", strGeburtstagTemp, strFreizeitbeginn) Mod 12


Select Case intMonatBeiFZ

       Case Is = 0
            strMonatBeiFZ = ""
            
       Case Is = 1
            strMonatBeiFZ = " und 1 Monat"
       
       Case Is > 1
            strMonatBeiFZ = " und " & intMonatBeiFZ & " Monate"
            
       End Select


'Bereinigung des Alters bei Freizeitbeginn, soweit die Person noch nicht Geburtstag hatte
If ((intGeburtstagMonat = intFreizeitbeginnMonat And intGeburtstagTag > intFreizeitbeginnTag)) Or _
   (intGeburtstagMonat > intFreizeitbeginnMonat) Then
   intAlterBeiFZ = intAlterBeiFZ - 1
   End If



'Prüfen, ob der Teilnehmer zu jung ist
If intAlterBeiFZ < intAlterMin Then
   
   Select Case Meldung("Der Teilnehmer ist zu jung für die Freizeit, das Event oder die Schulung!" & vbCrLf & vbCrLf & _
                      "Das Mindestalter ist " & intAlterMin & " Jahre und der Teilnehmer beim Freizeitbeginn erst " & intAlterBeiFZ & " Jahre" & strMonatBeiFZ & " alt." & vbCrLf & vbCrLf & _
                      "Solle eine Ausnahme gemacht werden und dennoch eine Anmeldung erfolgen?" & vbCrLf & vbCrLf & _
                      "(Dies ist im Hinweistext der Anmeldung entsprechend zu dokumentieren)", vbQuestion + vbYesNo, "Altersprüfung")
                       
          Case vbNo
               Funktion_Alter_Freizeitteilnehmer_prüfen = False
               Exit Function
               
          End Select
   End If



'Prüfen, ob der Teilnehmer zu alt ist
If intAlterBeiFZ > intAlterMax Then
   
   Select Case Meldung("Der Teilnehmer ist zu alt für die Freizeit, das Event oder die Schulung!" & vbCrLf & vbCrLf & _
                       "Das Maximalalter ist " & intAlterMax & " Jahre" & " und der Teilnehmer schon " & intAlterBeiFZ & "." & vbCrLf & vbCrLf & _
                       "Solle eine Ausnahme gemacht werden und dennoch eine Anmeldung erfolgen?" & vbCrLf & vbCrLf & _
                       "(Dies ist im Hinweistext der Anmeldung entsprechend zu dokumentieren)", vbQuestion + vbYesNo, "Altersprüfung")
                       
          Case vbNo
               Funktion_Alter_Freizeitteilnehmer_prüfen = False
               Exit Function
               
          End Select
   End If


'Alterprüfung erfolgreich abgeschlossen
Funktion_Alter_Freizeitteilnehmer_prüfen = True
Exit Function



sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Freizeiten_Modul", "Funktion_Alter_Freizeitteilnehmer_prüfen")

Funktion_Alter_Freizeitteilnehmer_prüfen = False
Exit Function



End Function







'*******************************************************
'*** 15.  Funktionen für die Freizeitbestätigungen   ***
'*******************************************************

'*** 15a Geschlecht der Maßnahme bestimmen ***
Public Function Funktion_Geschlecht_der_Maßnahme(strFZ_Titel_Geschlecht As String) As String
On Error GoTo sprFehler



'Geschlecht des Titels des Events / der Schulung bestimmen
Select Case strFZ_Titel_Geschlecht
       
       Case Is = "die"
            Funktion_Geschlecht_der_Maßnahme = "zur"
       
       Case Is = "der"
            Funktion_Geschlecht_der_Maßnahme = "zum"
       
       Case Is = "das"
            Funktion_Geschlecht_der_Maßnahme = "zum"
       
       Case Else
            Funktion_Geschlecht_der_Maßnahme = "zur/zum"
       
       End Select

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Freizeiten_Modul", "Funktion_Geschlecht_der_Maßnahme")

End Function




'*** 15c Preis der Anmeldung berechnen und Anzahlung abziehen
Function Funktion_Preis_der_Anmeldung(varPersFZ_Anzahlung As Variant, varPersFZ_Reduzierter_Preis As Variant, _
                                      varFZ_Preis As Variant, bPersFZ_Rabattberechtigt As Boolean) As String
On Error GoTo sprFehler



If bPersFZ_Rabattberechtigt = True Then
      
   'Wenn eine Anzahlung geleistet werden muss, dann diese vom noch zu zahlenden Preis abziehen
   If Not IsNull(varPersFZ_Anzahlung) Then
      Funktion_Preis_der_Anmeldung = Format(varPersFZ_Reduzierter_Preis - varPersFZ_Anzahlung, "#0.00")
      Else
      Funktion_Preis_der_Anmeldung = Format(varPersFZ_Reduzierter_Preis, "#0.00")
      End If
  
   Else
 
   'Wenn eine Anzahlung geleistet werden muss, dann diese vom noch zu zahlenden Preis abziehen
   If Not IsNull(varPersFZ_Anzahlung) Then
      Funktion_Preis_der_Anmeldung = Format(varFZ_Preis - varPersFZ_Anzahlung, "#0.00")
      Else
      Funktion_Preis_der_Anmeldung = Format(varFZ_Preis, "#0.00")
      End If
      
   End If

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Freizeiten_Modul", "Funktion_Preis_der_Anmeldung")

End Function




'---------------------------------------------------------------------------------------
' Prozedur        : Freizeit_suchen
' Autor           : Stefan Bauer
' Datum           : 06.10.2018
' Letzte Änderung : 08.10.2019
' Beschreibung    : Funktion um eine Freizeit zu suchen und aufzurufen
'---------------------------------------------------------------------------------------
'
Public Function Freizeit_suchen(intAufrufart As Integer, _
                                strHerkunft As String, _
                                Optional intFZ_ID As Variant = Null, _
                                Optional strFZ_Titel As Variant = Null, _
                                Optional intFZ_Art As Variant = Null, _
                                Optional strFZ_Ort As Variant = Null, _
                                Optional strFZ_Land As Variant = Null, _
                                Optional dFZ_Beginn As Variant = Null, _
                                Optional bFZ_online As Variant = Null) As Boolean

On Error GoTo sprFehler


Dim rst As DAO.Recordset
Dim dFZ_Beginn_von As Variant
Dim dFZ_Beginn_bis As Variant




'Prüfung, ob ein Wert eingetragen wurde
If Leer(intFZ_ID) = True And Leer(strFZ_Titel) = True And Leer(intFZ_Art) = True And Leer(strFZ_Ort) = True And _
   Leer(strFZ_Land) = True And Leer(dFZ_Beginn) = True Then
   Call Erfolgsmeldung(2, "Es muss mindestens ein Wert ausgewählt sein!", 2, True, False)
   GoTo sprAusstieg
   End If



'Zuerst das Datum konvertieren
If IsNull(dFZ_Beginn) = False Then
   If Len(dFZ_Beginn) = 4 Then
      dFZ_Beginn_von = SQLDatum("01.01." & dFZ_Beginn)
      dFZ_Beginn_bis = SQLDatum("31.12." & dFZ_Beginn)
      Else
      dFZ_Beginn_von = SQLDatum(dFZ_Beginn)
      dFZ_Beginn_bis = SQLDatum(dFZ_Beginn)
      End If
   Else
   dFZ_Beginn_von = Null
   dFZ_Beginn_bis = Null
   End If


'Jetzt die Suchabfrage starten - zuletzt geändert am: 08.10.2019
If SPRecordsource("Prod_Suche_Freizeiten", "", CNullLong(intFZ_ID), CNull(strFZ_Titel), CNullInt(intFZ_Art), CNull(strFZ_Ort), CNull(strFZ_Land), _
                  CNull(dFZ_Beginn_von), CNull(dFZ_Beginn_bis), CNull(bFZ_online), TempVars("Benutzer_ID").Value, intAufrufart) = "" Then GoTo sprFehler


'Suchergebnis abrufen
Set rst = CurrentDb.OpenRecordset("ptProd_Suche_Freizeiten", dbOpenDynaset)


'Ergebnis auswerten
Select Case rst.Fields("Ergebnis").Value

       'Kein Treffer
       Case Is = 0
            Call Erfolgsmeldung(2, "Mit den Suchangaben wurde kein Treffer gefunden - auch die Alternativsuche brachte kein Ergebnis.", 1, True, False)
       
       
       'Genau ein Treffer
       Case Is = 1
            
            Select Case strHerkunft
                    
                   Case Is = "Hauptmenü"
                        If Aufruf_Freizeitmenü(CInt(rst.Fields("FZ_ID").Value), intAufrufart) = False Then GoTo sprFehler
                        
                   Case Is = "Person Menü"
                        DoCmd.Close acForm, "Freizeit Suche", acSaveNo
                        If SPRecordsource("Prod_Aufruf_Freizeit", "_ST", rst.Fields("FZ_ID").Value) = "" Then GoTo sprFehler
                        Forms("Person Menü").Person_Unterformular_Freizeiten.SourceObject = "PersFZ Suchtreffer einzeln"
                        Call Erfolgsmeldung(2, "Es wurden eine einzige Freizeit mit den Suchkriterien gefunden. Mit übernehmen wird eine Verknüpfung (Freizeitanmeldung oder Mitarbeit) zwischen der Person und der Freizeit erstellt.", 0, True, False)
                       
                   Case Is = "Barkasse Menü"
                        DoCmd.Close acForm, "Freizeit Suche", acSaveNo
                        Forms("Barkasse Menü").Unterformular_Freizeit.SourceObject = "Freizeit Suchtreffer"
                        Forms("Barkasse Menü").Unterformular_Freizeit.Form.Button_Neu.visible = False
                        Call Erfolgsmeldung(2, "Es wurden eine einzige Freizeit mit den Suchkriterien gefunden. Mit übernehmen wird eine Verknüpfung zwischen der Barkasse und der Freizeit erstellt.", 0, True, False)
                        
                   End Select
                        
       
       'Mehr als ein Treffer
       Case Is = 2
            
            Select Case strHerkunft
                    
                   Case Is = "Hauptmenü"
                        Set varHauptmenüHerkunftsseite = Forms("Hauptmenü").Hauptmenü_Seite_Freizeiten
                        Forms("Hauptmenü").Hauptmenü_Seite_Treffer.enabled = True
                        Forms("Hauptmenü").Hauptmenü_Seite_Treffer.visible = True
                        Forms("Hauptmenü").Hauptmenü_Seite_Treffer.SetFocus
                        Forms("Hauptmenü").Hauptmenü_Unterformular_Suchtreffer.SourceObject = "Freizeit Suchtreffer"
                        Call Erfolgsmeldung(2, "Bitte wählen Sie die gewünschte Freizeit aus der Trefferliste aus", 0, True, False)
                        
                   Case Is = "Person Menü"
                        DoCmd.Close acForm, "Freizeit Suche", acSaveNo
                        Forms("Person Menü").Person_Unterformular_Freizeiten.SourceObject = "PersFZ Suchtreffer"
                        Call Erfolgsmeldung(2, "Es wurden mehrere Freizeiten mit den Suchkriterien gefunden. " & _
                                            "Bitte mit übernehmen die gewünschte Freizeit auswählen. Dann wird eine Verknüpfung (Freizeitanmeldung oder Mitarbeit) zwischen der Person und der Freizeit erstellt.", 0, True, False)
                       
                   Case Is = "Barkasse Menü"
                        DoCmd.Close acForm, "Freizeit Suche", acSaveNo
                        Forms("Barkasse Menü").Unterformular_Freizeit.SourceObject = "Freizeit Suchtreffer"
                        Forms("Barkasse Menü").Unterformular_Freizeit.Form.Button_Neu.visible = False
                        Call Erfolgsmeldung(2, "Es wurden mehrere Freizeiten mit den Suchkriterien gefunden. Mit 'übernehmen' wird eine Verknüpfung zwischen der Barkasse und der jeweiligen Freizeit erstellt.", 0, True, False)
                        
                   End Select
            

       
       'Nur Alternativtreffer vorhanden
       Case Is = 3
            
            Select Case strHerkunft
                    
                   Case Is = "Hauptmenü"
                        Set varHauptmenüHerkunftsseite = Forms("Hauptmenü").Hauptmenü_Seite_Freizeiten
                        Forms("Hauptmenü").Hauptmenü_Seite_Treffer.enabled = True
                        Forms("Hauptmenü").Hauptmenü_Seite_Treffer.visible = True
                        Forms("Hauptmenü").Hauptmenü_Seite_Treffer.SetFocus
                        Forms("Hauptmenü").Hauptmenü_Unterformular_Suchtreffer.SourceObject = "Freizeit Suchtreffer"
                        Call Erfolgsmeldung(2, "Es wurde zwar kein Suchtreffer, aber mehrere Alternativtreffer gefunden!", 1, True, False)
                        
                   Case Is = "Person Menü"
                        DoCmd.Close acForm, "Freizeit Suche", acSaveNo
                        Forms("Person Menü").Person_Unterformular_Freizeiten.SourceObject = "PersFZ Suchtreffer"
                        Call Erfolgsmeldung(2, "Es wurde zwar kein Suchtreffer, aber mehrere Alternativtreffer gefunden. " & _
                                            "Bitte mit übernehmen die gewünschte Freizeit auswählen. Dann wird eine Verknüpfung (Freizeitanmeldung oder Mitarbeit) zwischen der Person und der Freizeit erstellt.", 0, True, False)
                       
                   Case Is = "Barkasse Menü"
                        DoCmd.Close acForm, "Freizeit Suche", acSaveNo
                        Forms("Barkasse Menü").Unterformular_Freizeit.SourceObject = "Freizeit Suchtreffer"
                        Forms("Barkasse Menü").Unterformular_Freizeit.Form.Button_Neu.visible = False
                        Call Erfolgsmeldung(2, "Es wurde zwar kein Suchtreffer, aber mehrere Alternativtreffer gefunden. Mit 'übernehmen' wird eine Verknüpfung zwischen der Barkasse und der jeweiligen Freizeit erstellt.", 0, True, False)
                        
                   End Select
            
       
       'Neuer Datensatz angelegt
       Case Is = 4
            If Aufruf_Freizeitmenü(CInt(rst.Fields("ID_Einzeltreffer").Value), intAufrufart) = False Then GoTo sprFehler
       
       End Select




Set rst = Nothing



sprAusstieg:

Freizeit_suchen = True


On Error GoTo 0
Exit Function

sprFehler:

Freizeit_suchen = False

If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Freizeiten_Modul", "Freizeit_suchen", 0, Err.Description)


End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Freizeitmenü_FZO_einstellen
' Autor          : Stefan
' Datum          : 15.07.2018
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Sub Freizeitmenü_FZO_einstellen(intFZ_ID As Long, Optional FZO_ID_Vorgabe As Long = 0)
On Error GoTo sprFehler



'Aussteigen, wenn es gar keine Freizeitoption gibt
If DCount("FZO_ID", "ptProd_Aufruf_Freizeitoptionen_FZM") = 0 Then
   Forms("Freizeit Menü").Unterformular_Optionen_Auflistung.SourceObject = vbNullString
   Exit Sub
   End If

'Die kleinste FZO-ID bestimmen
FZO_ID_Vorgabe = CIntNull(SPMin("FZO_ID", "Freizeitoptionen", "FZ_ID=" & intFZ_ID))
   
'Die aktive Freizeitoption bestimmen
Forms("Freizeit Menü").Unterformular_Optionen.Form.FZO_aktiv.Value = FZO_ID_Vorgabe
If Freizeitoption_Auswahl_anzeigen(FZO_ID_Vorgabe) = False Then Resume Next


Call Freizeitmenü_FZO_filtern

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Freizeiten_Modul", "Freizeitmenü_FZO_einstellen")

End Sub



'------------------------------------------------------------------------------------------
' Prozedur        : Freizeitmenü_FZO_filtern
' Autor           : Stefan
' Datum           : 17.10.2019
' Letzte Änderung : 17.10.2019
' Beschreibung    :
'------------------------------------------------------------------------------------------
'
Sub Freizeitmenü_FZO_filtern()
On Error GoTo sprFehler



'Unterformular_Optionen_Auflistung = FZ FZO Res Mehrfachtreffer
Forms("Freizeit Menü").Unterformular_Optionen_Auflistung.Form.Filter = "Res_ID>0"
Forms("Freizeit Menü").Unterformular_Optionen_Auflistung.Form.FilterOn = True

Forms("Freizeit Menü").Unterformular_Optionen_Auflistung.Form.OrderBy = "Res_Sortierung, Res_ID"
Forms("Freizeit Menü").Unterformular_Optionen_Auflistung.Form.OrderByOn = True


If Forms("Freizeit Menü").Aufrufart.Value = 0 Then
   Forms("Freizeit Menü").Unterformular_Optionen_Auflistung.Form.Button_Ändern.Caption = "ansehen"
   Forms("Freizeit Menü").Unterformular_Optionen_Auflistung.Form.Button_Löschen.visible = False
   Forms("Freizeit Menü").Unterformular_Optionen_Auflistung.Form.Button_Neu.visible = False
   Else
   Forms("Freizeit Menü").Unterformular_Optionen_Auflistung.Form.Button_Ändern.Caption = "ändern"
   Forms("Freizeit Menü").Unterformular_Optionen_Auflistung.Form.Button_Löschen.visible = True
   Forms("Freizeit Menü").Unterformular_Optionen_Auflistung.Form.Button_Neu.visible = True
   End If


'Sortierung einstellen
Forms("Freizeit Menü").Unterformular_Optionen.Form.OrderBy = "FZO_ID"
Forms("Freizeit Menü").Unterformular_Optionen.Form.OrderByOn = True

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Freizeiten_Modul", "Freizeitmenü_FZO_filtern")

End Sub




Sub FZ_Frühbucherrabatt_einstellen()
On Error GoTo sprFehler



'Felder für den Frühbucherrabatt freischalten, wenn Haken gesetzt
If Forms("Freizeit Menü").FZ_Frühbucherrabatt.Value = True Then
   
   Forms("Freizeit Menü").FZ_Frühbucherrabatt_Datum.enabled = True
   Forms("Freizeit Menü").FZ_Frühbucherrabatt_Preis.enabled = True
   
   Else
   
   Forms("Freizeit Menü").FZ_Frühbucherrabatt_Datum.enabled = False
   Forms("Freizeit Menü").FZ_Frühbucherrabatt_Preis.enabled = False
      
   'Werte löschen, falls versehentlich ein Wert vorhanden ist
   If Forms("Freizeit Menü").FZ_Frühbucherrabatt_Datum.Value <> "" Or IsNull(Forms("Freizeit Menü").FZ_Frühbucherrabatt_Datum.Value) = False Then
      Forms("Freizeit Menü").FZ_Frühbucherrabatt_Datum.Value = ""
      End If
      
   If Forms("Freizeit Menü").FZ_Frühbucherrabatt_Preis.Value > 0 Then
      Forms("Freizeit Menü").FZ_Frühbucherrabatt_Preis.Value = 0
      End If
   
   End If

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Freizeiten_Modul", "FZ_Frühbucherrabatt_einstellen")

End Sub



Sub FZ_Gruppenrabatt_einstellen()
On Error GoTo sprFehler


'Felder für den Frühbucherrabatt freischalten, wenn Haken gesetzt
If Forms("Freizeit Menü").FZ_Gruppenrabatt.Value = True Then
   
   Forms("Freizeit Menü").FZ_Gruppenrabatt_Preis.enabled = True
   
   Else
   
   Forms("Freizeit Menü").FZ_Gruppenrabatt_Preis.enabled = False
   Forms("Freizeit Menü").FZ_Gruppenrabatt_Preis.Value = ""
  
   End If

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Freizeiten_Modul", "FZ_Gruppenrabatt_einstellen")

End Sub



'------------------------------------------------------------------------------------------
' Prozedur        : Freizeit_online_stellen
' Autor           : Stefan
' Datum           : 15.05.2015
' Letzte Änderung : 20.06.2021
' Beschreibung    : Stellt eine Freizeit online oder entfernt sie
'------------------------------------------------------------------------------------------
'
Public Function Freizeit_online_stellen(intFZ_ID As Long, intErfolgsmeldung As Integer, bMeldung As Boolean) As Boolean
On Error GoTo sprFehler


Dim strDomain As String
Dim strParameter As String
Dim rst As DAO.Recordset

Dim xmlDoc As MSXML2.DOMDocument60
Dim xmlKnoten As IXMLDOMNode
Dim oURL As Object
Dim strLink As String


'Vor dem Onlinestellen alle Plausibilitäten prüfen
If Freizeit_Plausibilitäten = False Then Exit Function

'Prüfen, ob zumindest die Anmeldung durch TN oder Gruppenleiter ermöglicht ist
If Forms("Freizeit Menü").FZ_online_Einzelanmeldung.Value = False And Forms("Freizeit Menü").FZ_online_Gruppenanmeldung.Value = False Then
   Call Erfolgsmeldung(2, "Es muss entweder die Anmeldung durch die Teilnehmer oder durch die Gruppenleiter möglich sein! " & _
          "Bitte aktivieren Sie daher mindestens eine der beiden Optionen!", 2, True, False)
   Exit Function
   End If


'Wenn eine Anmeldung durch den Gruppenleiter möglich ist, dann muss das entsprechende Feld "Gruppe" auch vorhanden sein
If Forms("Freizeit Menü").FZ_online_Gruppenanmeldung.Value = True And Forms("Freizeit Menü").FZ_online_Gruppe.Value = False Then
   Call Erfolgsmeldung(2, "Wenn eine Gruppenanmeldung möglich sein soll, dann muss auch das Feld 'Gruppe' online verfügbar sein! " & _
                       "Bitte aktivieren Sie daher die entsprechende Option, oder deaktivieren Sie die Gruppenanmeldung", 2, True, False)
   Exit Function
   End If


'Mitarbeitercode prüfen (leer = keine Mitarbeiteranmeldung über das Onlineformular und die App)
If Nz(Forms("Freizeit Menü").FZ_online_MA_Code.Value, "") <> "" And _
   Mitarbeitercode_normalisieren(Forms("Freizeit Menü").FZ_online_MA_Code.Value) = "" Then
   Call Erfolgsmeldung(2, "Der Mitarbeitercode muss 4 bis 16 Zeichen lang sein und darf nur Buchstaben A-Z und Ziffern enthalten!", 2, True, False)
   Exit Function
   End If


'Prüfen, ob der Onlinecode bereits vorhanden ist - sonst Code erzeugen
If IsNull(Forms("Freizeit Menü").FZ_online_MA_ZC.Value) Or Forms("Freizeit Menü").FZ_online_MA_ZC.Value = "" Then
   Forms("Freizeit Menü").FZ_online_MA_ZC.Value = Zufallscode(16)
   Forms("Freizeit Menü").Datenänderung.Value = True
   If Freizeit_Änderungen_speichern(True) = False Then Exit Function
   End If


'Prüfen, ob die Schlüssel für die signierten Aufrufe der Onlinekomponente hinterlegt sind
If Not Munus_Schluessel_vorhanden() Then
   Call Erfolgsmeldung(2, "Für die Onlineschnittstelle ist kein HMAC-Schlüssel hinterlegt (Datenbankmenü, Reiter Verband)", 2, True, False)
   Exit Function
   End If



'Prüfen, ob die notwendigen Daten hinterlegt sind - Stand: 06.05.2021
If TempVars("DE_Freizeit_URL").Value = vbNullString Or TempVars("DE_VER_URL").Value = vbNullString Or TempVars("DE_Anmeldung_URL_online").Value = vbNullString Then
   Call Erfolgsmeldung(intErfolgsmeldung, "Es sind keine Anmeldedaten hinterlegt, um eine Freizeit online zu hinterlegen!", 1, True, False, vbInformation, "Fehlende Anmeldedaten")
   Exit Function
   End If



'Erst noch einmal rückfragen, ob die Freizeit wirklich online gestellt bzw. entfernt werden soll
If intErfolgsmeldung <> 0 And bMeldung <> False Then
   
   Select Case Meldung("Soll die Freizeit wirklich in die Onlinedatenbank der Seite " & TempVars("DE_VER_URL").Value & _
                      " eingetragen werden? " & vbCrLf & vbCrLf & _
                      "Dadurch werden alle vorher online gestellten Informationen der Freizeit überschrieben!", vbQuestion + vbYesNo, _
                      "Freizeit in die Onlinedatenbank eintragen")
          Case vbNo
               Exit Function
          End Select

   End If


'Geänderte Daten im Formular jetzt speichern
If isloaded("Freizeit Menü") = True Then
   If Forms("Freizeit Menü").Datenänderung.Value = True Then
      If Freizeit_Änderungen_speichern(True) = False Then Exit Function
      End If
   End If


'*** Freizeitoptionen zur Freizeit online stellen ***
If SPCount("FZO_ID", "Freizeitoptionen", "FZ_ID= " & intFZ_ID & " AND FZO_aktuell<>0 AND FZO_Online<>0") > 0 Then
   
   If Freizeitoption_online_stellen(intFZ_ID) = False Then
      Call Erfolgsmeldung(2, "Fehler beim Eintragen der Freizeitoptionen einer Freizeit in die Onlinekomponente!", 2, True)
      End If
   
   End If



Set rst = SPRecordset("Prod_Aufruf_Freizeit", 1, intFZ_ID)

With rst

     If .EOF Then GoTo sprFehler
          
     '*** Sonderbehandlung für Freizeiten mit Gruppenanmeldung ***

     'Wenn Gruppen hochgeladen werden sollen, erst einmal prüfen, ob es überhaupt welche gibt
     If .Fields("FZ_online_Gruppe").Value = True Then

        If SPCount("Res_ID", "Ressourcen", "FZ_ID=" & intFZ_ID & " AND Res_Onlinekomponente_sperren=0 AND Res_Kategorie=100") < 1 Then
           Debug.Print "Es sollen Gruppen in die Onlinekomponente geladen werden - für die Freizeit sind jedoch keine Gruppen vorhanden bzw. alle für die Onlineanmeldung gesperrt!", vbExclamation

           'Falls alles in Ordnung ist, zuerst einmal die Gruppen in die Datenbank eintragen
           Else

           If Ressourcen_online_stellen(5, intFZ_ID, 0, 100, True) = False Then
              Debug.Print "Fehler beim Eintragen der Gruppen einer Freizeit in die Onlinekomponente!"
              End If

           End If
        End If
     
     
     'Wenn zusätzliche Veranstalter hochgeladen werden sollen, erst einmal prüfen, ob es überhaupt welche gibt
     If .Fields("FZ_weitere_Veranstalter").Value = True Then

        If SPCount("FZVER_ID", "FZVER", "FZ_ID=" & intFZ_ID) > 0 Then

           If Weitere_Veranstalter_Online(intFZ_ID) = False Then
              Call Erfolgsmeldung(2, "Fehler beim eintragen der weiteren Veranstalter der Freizeit!", 2, True, False)
              End If

           End If
        End If
     
     
     'Prüfen, ob es Freizeitdokumente gibt
     If SPCount("DS_ID", "Dokumentenspeicher", "FZ_ID=" & intFZ_ID & " AND DS_Verwendungszweck>=300") > 0 Then
        
        'Der Upload kann etwas Zeit in Anspruch nehmen - daher auf Sanduhr umstellen
        DoCmd.Hourglass True
        
        'Freizeitdateien online stellen
        If Freizeitdateien_Online(intFZ_ID) = False Then
           Call Erfolgsmeldung(2, "Die Dateien zur Freizeit konnten nicht hochgeladen werden!", 2, True)
           End If
        
        
        'Mauszeiger zurückstellen
        DoCmd.Hourglass False
        
        End If

     
     'Parameter zusammenstellen
     
     
     'Anhand des gedrückten Buttons die Variablen füllen
     strParameter = strParameter & "Benutzername=" & Benutzername & "&"
     strParameter = strParameter & "VER_ID=" & TempVars("VER_ID").Value & "&"
     strParameter = strParameter & "FZ_ID=" & .Fields("FZ_ID").Value & "&"
    
     'Bezeichnung prüfen
     strParameter = strParameter & "Profil_Art=" & .Fields("FZ_Profil").Value & "&"
     strParameter = strParameter & "FZ_Art=" & .Fields("FZ_Art").Value & "&"
     strParameter = strParameter & "FZ_Ort=" & URLEncode(.Fields("FZ_Ort").Value, False, False, False, 1) & "&"
     strParameter = strParameter & "FZ_Land=" & URLEncode(.Fields("FZ_Land").Value, False, False, False, 1) & "&"
     strParameter = strParameter & "FZ_Alter_min=" & .Fields("FZ_Alter_min").Value & "&"
     strParameter = strParameter & "FZ_Alter_max=" & .Fields("FZ_Alter_max").Value & "&"
     strParameter = strParameter & "FZ_Beginn=" & Format(.Fields("FZ_Beginn").Value, "yyyy-mm-dd") & "&"
     strParameter = strParameter & "FZ_Ende=" & Format(.Fields("FZ_Ende").Value, "yyyy-mm-dd") & "&"
     strParameter = strParameter & "FZ_Preis=" & Replace(.Fields("FZ_Preis").Value, ",", ".") & "&"
     strParameter = strParameter & "FZ_Anzahlung=" & Replace(.Fields("FZ_Anzahlung").Value, ",", ".") & "&"
     strParameter = strParameter & "FZ_Mitarbeiterpreis=" & Replace(.Fields("FZ_Mitarbeiterpreis").Value, ",", ".") & "&"
     strParameter = strParameter & "FZ_Fruehbucherrabatt=" & CInt(.Fields("FZ_Frühbucherrabatt").Value) & "&"
     strParameter = strParameter & "FZ_Fruehbucherrabatt_Datum=" & Format(.Fields("FZ_Frühbucherrabatt_Datum").Value, "yyyy-mm-dd") & "&"
     strParameter = strParameter & "FZ_Fruehbucherrabatt_Preis=" & Replace(.Fields("FZ_Frühbucherrabatt_Preis").Value, ",", ".") & "&"
     strParameter = strParameter & "FZ_TN_max=" & .Fields("FZ_TN_max").Value & "&"
     strParameter = strParameter & "FZ_TN_min=" & .Fields("FZ_TN_min").Value & "&"
     strParameter = strParameter & "FZ_TN_max_maennlich=" & .Fields("FZ_TN_max_männlich").Value & "&"
     strParameter = strParameter & "FZ_TN_max_weiblich=" & .Fields("FZ_TN_max_weiblich").Value & "&"
     strParameter = strParameter & "FZ_online_Status_Person=" & CInt(.Fields("FZ_online_Status_Person").Value) & "&"
     strParameter = strParameter & "FZ_Titel=" & URLEncode(.Fields("FZ_Titel").Value, False, False, False, 1) & "&"
     strParameter = strParameter & "FZ_Titel_Geschlecht=" & .Fields("FZ_Titel_Geschlecht").Value & "&"
     strParameter = strParameter & "FZ_Leitung=" & URLEncode(CNullString(.Fields("FZ_Leitung").Value), False, False, False, 1) & "&"
     strParameter = strParameter & "FZ_Beschreibung=" & URLEncode(CNullString(.Fields("FZ_Beschreibung").Value), False, False, False, 1) & "&"
     strParameter = strParameter & "FZ_online_Mail_VER=" & CInt(.Fields("FZ_online_Mail_VER").Value) & "&"
     strParameter = strParameter & "FZ_online_Mail_TN=" & CInt(.Fields("FZ_online_Mail_TN").Value) & "&"
     strParameter = strParameter & "FZ_online_Gruppe=" & CInt(.Fields("FZ_online_Gruppe").Value) & "&"
     strParameter = strParameter & "FZ_online_Einzelanmeldung=" & CInt(.Fields("FZ_online_Einzelanmeldung").Value) & "&"
     strParameter = strParameter & "FZ_online_Gruppenanmeldung=" & CInt(.Fields("FZ_online_Gruppenanmeldung").Value) & "&"
     strParameter = strParameter & "FZ_online_Geschwisterrabatt=" & CInt(.Fields("FZ_online_Geschwisterrabatt").Value) & "&"
     strParameter = strParameter & "FZ_online_Optionsfeld_1=" & CInt(.Fields("FZ_online_Optionsfeld_1").Value) & "&"
     strParameter = strParameter & "FZ_online_Optionsfeld_1_Beschr=" & URLEncode(CNullString(.Fields("FZ_online_Optionsfeld_1_Beschr").Value), False, False, False, 1) & "&"
     strParameter = strParameter & "FZ_online_Optionsfeld_2=" & CInt(.Fields("FZ_online_Optionsfeld_2").Value) & "&"
     strParameter = strParameter & "FZ_online_Optionsfeld_2_Beschr=" & URLEncode(CNullString(.Fields("FZ_online_Optionsfeld_2_Beschr").Value), False, False, False, 1) & "&"
     strParameter = strParameter & "FZ_online_Optionsfeld_3=" & CInt(.Fields("FZ_online_Optionsfeld_3").Value) & "&"
     strParameter = strParameter & "FZ_online_Optionsfeld_3_Beschr=" & URLEncode(CNullString(.Fields("FZ_online_Optionsfeld_3_Beschr").Value), False, False, False, 1) & "&"
     strParameter = strParameter & "FZ_online_Fahrgemeinschaften=" & CInt(.Fields("FZ_online_Fahrgemeinschaften").Value) & "&"
     strParameter = strParameter & "FZ_online_MA_ZC=" & .Fields("FZ_online_MA_ZC").Value & "&"
     strParameter = strParameter & "FZ_online_MA_Code=" & Mitarbeitercode_normalisieren(.Fields("FZ_online_MA_Code").Value) & "&"
     strParameter = strParameter & "FZ_online_Zusatztext_1=" & URLEncode(.Fields("FZ_online_Zusatztext_1").Value, False, False, False, 1) & "&"
     strParameter = strParameter & "FZ_online_Zusatztext_2=" & URLEncode(.Fields("FZ_online_Zusatztext_2").Value, False, False, False, 1) & "&"
     strParameter = strParameter & "FZ_online_Zusatztext_3=" & URLEncode(.Fields("FZ_online_Zusatztext_3").Value, False, False, False, 1) & "&"
     strParameter = strParameter & "FZ_online_Zusatztext_4=" & URLEncode(.Fields("FZ_online_Zusatztext_4").Value, False, False, False, 1) & "&"
     strParameter = strParameter & "FZ_online_Zusatztext_5=" & URLEncode(.Fields("FZ_online_Zusatztext_5").Value, False, False, False, 1) & "&"
     strParameter = strParameter & "FZ_online_Zusatztext_6=" & URLEncode(.Fields("FZ_online_Zusatztext_6").Value, False, False, False, 1) & "&"
     strParameter = strParameter & "QF_Art=" & .Fields("QF_Art").Value & "&"
     strParameter = strParameter & "FZ_online_Pflichtfeldreduzierung=" & .Fields("FZ_online_Pflichtfeldreduzierung").Value & "&"
     strParameter = strParameter & "FZ_Status=" & .Fields("FZ_Status").Value & "&"
     strParameter = strParameter & "FZ_Titel_Zusatz=" & URLEncode(CNullString(.Fields("FZ_Titel_Zusatz").Value), False, False, False, 1) & "&"
     strParameter = strParameter & "FZ_Anreise=" & URLEncode(CNullString(.Fields("FZ_Anreise").Value), False, False, False, 1) & "&"
     strParameter = strParameter & "FZ_Leistungen=" & URLEncode(CNullString(.Fields("FZ_Leistungen").Value), False, False, False, 1) & "&"
     strParameter = strParameter & "FZ_Leistungen_extern=" & URLEncode(CNullString(.Fields("FZ_Leistungen_extern").Value), False, False, False, 1) & "&"
     strParameter = strParameter & "FZ_Logo=" & .Fields("FZ_Logo").Value & "&"
     strParameter = strParameter & "FZ_Anmeldeschluss=" & Format(.Fields("FZ_Anmeldeschluss").Value, "yyyy-mm-dd") & "&"
     strParameter = strParameter & "FZ_online_URL_extern=" & URLEncode(CNullString(.Fields("FZ_online_URL_extern").Value), False, False, False, 1) & "&"
     strParameter = strParameter & "FZ_weitere_Veranstalter=" & CInt(.Fields("FZ_weitere_Veranstalter").Value) & "&"
     strParameter = strParameter & "FZ_Profil=" & .Fields("FZ_Profil").Value & "&"
     strParameter = strParameter & "FZ_Preis_Info=" & URLEncode(CNullString(.Fields("FZ_Preis_Info").Value), False, False, False, 1) & "&"
     strParameter = strParameter & "FZ_separates_Konto=" & CInt(.Fields("FZ_separates_Konto").Value)
     End With


Set rst = Nothing


'Zeitangabe hinzufügen, um den Internetcache zu umgehen
strParameter = strParameter & "&zz=" & Format(Time, "hhmmss")

'Leerzeichen bereinigen
strParameter = Replace(strParameter, " ", "%20")


'Domainnamen zusammenstellen - letzte Änderung: 06.05.2021
strDomain = TempVars("DE_Online_URL").Value & TempVars("DE_Freizeit_URL").Value & "?"


'Objekt deklarieren
Set xmlDoc = New MSXML2.DOMDocument60


'Signierter Aufruf der Onlinekomponente (Modul MunusZugang)
xmlDoc.loadXML Munus_Senden(strDomain, strParameter)



Set oURL = Nothing


Set xmlKnoten = xmlDoc.selectSingleNode("/Freizeiten/Rueckmeldung")

Select Case CInt(xmlKnoten.text)

       Case -1 To -7
            Set xmlKnoten = xmlDoc.selectSingleNode("/Freizeiten/Rueckmeldung_Klartext")
            Call Erfolgsmeldung(2, "Fehler beim Onlinestellen der Freizeit: " & xmlKnoten.text, 2, True, False)
       
       'Die Freizeit wurde online gestellt oder online aktualisiert
       Case Is = 1, 2
            
            'Link zum Anmeldeformular (gleiche Regel wie SQL-Funktion dbo.Anmelde_URL):
            '"OA URL online" ohne http(s):// bekommt die "Standard URL" vorangestellt,
            'fehlendes "?fz=" wird ergänzt
            strLink = Nz(TempVars("DE_Anmeldung_URL_online").Value, "")
            If LCase$(Left$(strLink, 7)) <> "http://" And LCase$(Left$(strLink, 8)) <> "https://" Then
               strLink = Nz(TempVars("DE_Online_URL").Value, "") & strLink
               End If
            If InStr(strLink, "?") = 0 Then
               strLink = strLink & "?fz="
               ElseIf Right$(strLink, 1) = "?" Then
               strLink = strLink & "fz="
               End If

            'Letzte Änderung: 06.05.2021 - DE_Anmeldung_URL_online angepasst
            If isloaded("Freizeit Menü") = True And intErfolgsmeldung <> 0 Then
               Forms("Freizeit Menü").FZ_online.Value = True
               Forms("Freizeit Menü").FZ_online_URL.Value = strLink & intFZ_ID
               Forms("Freizeit Menü").FZ_online_am.Value = Format(Date, "dd.mm.yyyy")
               Forms("Freizeit Menü").FZ_online_durch.Value = Benutzername
               Forms("Freizeit Menü").Datenänderung.Value = True
               If Freizeit_Änderungen_speichern(True) = False Then Exit Function
         
               Call Erfolgsmeldung(intErfolgsmeldung, "Die Freizeit wurde erfolgreich in die Onlinedatenbank eingetragen!", 0, True, False)
         
               Else
         
               'Code zuletzt geändert am: 06.05.2021
               If SPAktionsabfrage("Prod_Update_Freizeit", 1, intFZ_ID, , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , 1, Datum, TempVars("Benutzer_ID").Value, strLink & intFZ_ID, , , , , , , , , , , , , , , , , , , , , , , TempVars("Benutzer_ID").Value, 1) = 0 Then GoTo sprFehler
         
               End If
            
       
       End Select



sprAusstieg:
   
Set xmlKnoten = Nothing
Set xmlDoc = Nothing
   
   
   
'Funktion erfolgreich ausgeführt
Freizeit_online_stellen = True
   
   
Exit Function
   
   
sprFehler:
DoCmd.Hourglass False
If Err.Number <> 0 Then
   If Fehler_Entwickler() = True Then Stop: Resume
   Call Fehler("Freizeiten_Modul", "Freizeit_online_stellen")
   End If
Freizeit_online_stellen = False
   
   
End Function


'------------------------------------------------------------------------------------------
' Prozedur        : Freizeit_online_entfernen
' Autor           : Stefan
' Datum           : 17.06.2021
' Letzte Änderung : 17.06.2021
' Beschreibung    : Entfernt eine online gespeicherte Freizeit
'------------------------------------------------------------------------------------------
'
Public Function Freizeit_online_entfernen(intFZ_ID As Long, intErfolgsmeldung As Integer, bMeldung As Boolean) As Boolean
On Error GoTo sprFehler


Dim strParameter As String


'Prüfen, ob die Schlüssel für die signierten Aufrufe der Onlinekomponente hinterlegt sind
If Not Munus_Schluessel_vorhanden() Then
   Call Erfolgsmeldung(2, "Für die Onlineschnittstelle ist kein HMAC-Schlüssel hinterlegt (Datenbankmenü, Reiter Verband)", 2, True, False)
   Exit Function
   End If


'Prüfen, ob die notwendigen Daten hinterlegt sind - Stand: 06.05.2021
If Leer(TempVars("DE_Online_URL").Value) = True Then
   Call Erfolgsmeldung(intErfolgsmeldung, "Es sind keine Anmeldedaten hinterlegt, um eine Freizeit online zu entfernen!", 1, True, False, vbInformation, "Fehlende Anmeldedaten")
   Exit Function
   End If


'Erst noch einmal rückfragen, ob die Freizeit wirklich entfernt werden soll
If intErfolgsmeldung <> 0 And bMeldung <> False Then
   
   Select Case Meldung("Soll die Freizeit wirklich aus der Onlinedatenbank der Seite " & TempVars("DE_VER_URL").Value & _
                      " entfernt werden? " & vbCrLf & vbCrLf & _
                      "Anschließend können keine Freizeitanmeldungen mehr über den vorherigen Link erfolgen!", vbQuestion + vbYesNo, _
                      "Freizeit aus der Onlinedatenbank entfernen")
          Case vbNo
               Exit Function
          End Select

   End If


     
'Parameter zusammenstellen
strParameter = strParameter & "FZ_ID=" & intFZ_ID

'Zeitangabe hinzufügen, um den Internetcache zu umgehen
strParameter = strParameter & "&zz=" & Format(Time, "hhmmss")

If Onlineschnittstelle("freizeiten_delete.php", 1, strParameter, "Freizeiten") < 1 Then
   Call Erfolgsmeldung(2, "Fehler beim Entfernen der Freizeit aus der Onlinekomponente!", 2, True, False)
   Exit Function
   End If

 
'Erfolgsmeldung ausgeben
Call Erfolgsmeldung(2, "Die Freizeit wurde erfolgreich aus der Onlinedatenbank entfernt", 1, True, False)

'Onlinedaten nachtragen
If isloaded("Freizeit Menü") = True And intErfolgsmeldung <> 0 Then
   Forms("Freizeit Menü").FZ_online.Value = False
   Forms("Freizeit Menü").FZ_online_URL.Value = vbNullString
   Forms("Freizeit Menü").FZ_online_am.Value = Null
   Forms("Freizeit Menü").FZ_online_durch.Value = vbNullString
   Forms("Freizeit Menü").Datenänderung.Value = True
   If Freizeit_Änderungen_speichern(True) = False Then Exit Function
   
   Else

   'Code zuletzt geändert am: 14.10.2020
   If SPAktionsabfrage("Prod_Update_Freizeit", 1, intFZ_ID, , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , 0, , 0, "", , , , , , , , , , , , , , , , , , , , , , , TempVars("Benutzer_ID").Value, 1) = 0 Then GoTo sprFehler

   End If


'Jetzt die Erfolgsmeldung ausgeben
Call Erfolgsmeldung(intErfolgsmeldung, "Die Freizeit wurde erfolgreich aus der Onlinedatenbank entfernt!", 0, True, False)
 
   
'Funktion erfolgreich ausgeführt
Freizeit_online_entfernen = True
   
   
Exit Function
   
   
sprFehler:
If Err.Number <> 0 Then
   If Fehler_Entwickler() = True Then Stop: Resume
   Call Fehler("Freizeiten_Modul", "Freizeit_online_entfernen")
   End If
Freizeit_online_entfernen = False
   
   
End Function



'------------------------------------------------------------------------------------------
' Prozedur        : Weitere_Veranstalter_Online
' Autor           : Stefan
' Datum           : 01.11.2019
' Letzte Änderung : 06.05.2021
' Beschreibung    :
'------------------------------------------------------------------------------------------
'
Function Weitere_Veranstalter_Online(intFZ_ID As Long) As Boolean

On Error GoTo sprFehler

Dim strParameter As String
Dim strDomain As String
Dim intAnzahl As Integer

Dim xmlDoc As MSXML2.DOMDocument60
Dim xmlKnoten As IXMLDOMNode
Dim oURL As Object
Dim rst As DAO.Recordset


'Die Liste mit den weiteren Veranstaltern laden
Set rst = SPRecordset("Prod_Aufruf_FZVER", 1, intFZ_ID, TempVars("VER_ID").Value, 1)





With rst
     
     If .EOF Then GoTo sprAusstieg
     
     
     'Zuerst müssen alle alten Daten gelöscht werden
     strDomain = TempVars("DE_Online_URL").Value & "fzver_delete.php?"
          
     strParameter = vbNullString
     strParameter = strParameter & "FZ_ID=" & .Fields("FZ_ID").Value & "&"
     strParameter = strParameter & "zz=" & Format(Time, "hhmmss")
          
          
     'Objekt deklarieren
     Set xmlDoc = New MSXML2.DOMDocument60

     'Signierter Aufruf der Onlinekomponente (Modul MunusZugang)
     xmlDoc.loadXML Munus_Senden(strDomain, strParameter)


     Set oURL = Nothing
           
     Set xmlKnoten = xmlDoc.selectSingleNode("/FZVER/Rueckmeldung")
                
     Select Case CInt(xmlKnoten.text)
             
            Case Is = 1
                        
            Case Is = -2
                 GoTo sprAusstieg
               
            End Select
     
     
     Set xmlKnoten = Nothing
     Set xmlDoc = Nothing
     
     
     
     'Jetzt alle zusätzlichen Veranstalter durchlaufen
     strDomain = TempVars("DE_Online_URL").Value & "fzver_insert.php?"
     
     .MoveFirst
     
     
     
     Do Until .EOF
         
        strParameter = vbNullString
        strParameter = strParameter & "FZ_ID=" & .Fields("FZ_ID").Value & "&"
        strParameter = strParameter & "VER_ID=" & .Fields("VER_ID").Value & "&"
        strParameter = strParameter & "Benutzer_ID=" & TempVars("Benutzer_ID").Value & "&"
        strParameter = strParameter & "zz=" & Format(Time, "hhmmss")
        strParameter = Replace(strParameter, " ", "%20")

        'Objekt deklarieren
        Set xmlDoc = New MSXML2.DOMDocument60

        'Signierter Aufruf der Onlinekomponente (Modul MunusZugang)
        xmlDoc.loadXML Munus_Senden(strDomain, strParameter)


        Set oURL = Nothing

        Set xmlKnoten = xmlDoc.selectSingleNode("/FZVER/Rueckmeldung")


        Select Case CInt(xmlKnoten.text)
        
               Case -2 To 0
                    Call Erfolgsmeldung(2, "Fehler beim Eintragen eines zusätzlichen Veranstalters!", 2, True, False)
                        
               Case Is = 1
                    intAnzahl = intAnzahl + 1
               
               End Select
        
             
             
        Set xmlKnoten = Nothing
             
        .MoveNext
        Loop
     
     End With




sprAusstieg:

Weitere_Veranstalter_Online = True

Set oURL = Nothing
Set xmlKnoten = Nothing
Set xmlDoc = Nothing
Set rst = Nothing


On Error GoTo 0
Exit Function

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


Set rst = Nothing

   
Call Fehler("Freizeiten_Modul", "Weitere_Veranstalter_Online", 0, Err.Description)


End Function






'---------------------------------------------------------------------------------------
' Prozedur       : Alte_Freizeiten_online_entfernen
' Autor          : Stefan
' Datum          : 15.05.2015
' Beschreibung   : Entfernt alle abgelaufenen Freizeiten aus der Onlinedatenbank
'---------------------------------------------------------------------------------------
'
Sub Alte_Freizeiten_online_entfernen()

Dim i As Integer
Dim dBeginn As Variant
Dim rst As DAO.Recordset


On Error GoTo sprFehler


dBeginn = Date - 30
dBeginn = Format(dBeginn, "YYYYMMDD")


'Code zuletzt geändert am: 08.10.2019
Set rst = SPRecordset("Prod_Suche_Freizeiten", 1, , , , , , , dBeginn, 1, TempVars("Benutzer_ID").Value, 0)

With rst
     
     If .EOF Then GoTo sprFehler
     
     'Bei Alternativtreffern aussteigen
     If .Fields("Ergebnis").Value = 3 Then
        Meldung "Es gibt keine alten Freizeiten, die Online eingetragen sind", vbInformation, "Keine alten Freizeiten online eingetragen"
        GoTo sprAusstieg
        End If
     
     .MoveFirst
     
     Do Until .EOF
        
        'Zuletzt geändert am 17.06.2021 - eigene Routine für das Entfernen von Freizeiten
        If Freizeit_online_entfernen(.Fields("FZ_ID").Value, 0, False) = False Then GoTo sprWeiter
        
        i = 1 + 1
        
sprWeiter:
        
        .MoveNext
        Loop
     End With
        
     
'Ergebnisfenster anzeigen
Meldung "Es wurden " & i & " alte Freizeiten aus der Onlinedatenbank entfernt", vbInformation, "Alte Freizeiten erfolgreich online entfernt"
     


sprAusstieg:


Set rst = Nothing


On Error GoTo 0
Exit Sub



sprFehler:

Set rst = Nothing

Call Fehler("Freizeiten_Modul", "Alte_Freizeiten_online_entfernen", 0, Err.Description)

End Sub






'---------------------------------------------------------------------------------------
' Prozedur       : Freizeitmenü_aktualisieren
' Autor          : Stefan
' Datum          : 11.05.2017
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Public Sub Freizeitmenü_aktualisieren(strReiter As String)


On Error GoTo sprFehler


'Fehler abfangen
If strReiter = vbNullString Then Exit Sub
If isloaded("Freizeit Menü") = False Then Exit Sub



'Den entsprechenden Reiter des Anmeldemenüs aktualisieren
Select Case strReiter

       Case Is = "Optionen"
         
'            If Forms("Freizeit Menü").Unterformular_Optionen.Form.Filter = vbNullString Then
'               Forms("Freizeit Menü").Unterformular_Optionen.Form.Filter = "FZO_aktuell=-1"
'               Else
'               Forms("Freizeit Menü").Unterformular_Optionen.Form.Filter = Forms("Freizeit Menü").Unterformular_Optionen.Form.Filter
'               End If
'
'            If Forms("Freizeit Menü").Unterformular_Optionen.Form.FilterOn = False Then Forms("Freizeit Menü").Unterformular_Optionen.Form.FilterOn = True
'
            If DCount("FZO_ID", "ptProd_Aufruf_Freizeitoptionen_FZM") = 0 Then GoTo sprAusstieg

            If Forms("Freizeit Menü").Unterformular_Optionen_Auflistung.Form.Filter = vbNullString Then
               Forms("Freizeit Menü").Unterformular_Optionen_Auflistung.Form.Filter = "Res_ID>0"
               Else
               Forms("Freizeit Menü").Unterformular_Optionen_Auflistung.Form.Filter = Forms("Freizeit Menü").Unterformular_Optionen_Auflistung.Form.Filter
               End If
      
            If Forms("Freizeit Menü").Unterformular_Optionen_Auflistung.Form.FilterOn = False Then Forms("Freizeit Menü").Unterformular_Optionen_Auflistung.Form.FilterOn = True


       Case Is = "Teilnehmer"
            
            If Forms("Freizeit Menü").Freizeit_Unterformular_Teilnehmer.Form.FilterOn = True Then
               Forms("Freizeit Menü").Freizeit_Unterformular_Teilnehmer.Form.Filter = Forms("Freizeit Menü").Freizeit_Unterformular_Teilnehmer.Form.Filter
               Else
               Forms("Freizeit Menü").Freizeit_Unterformular_Teilnehmer.Form.Filter = "StorniertOderAbgesagt = 0"
               Forms("Freizeit Menü").Freizeit_Unterformular_Teilnehmer.Form.FilterOn = True
               End If
               
            If Forms("Freizeit Menü").Freizeit_Unterformular_Teilnehmer.Form.Freizeit_Unterformular_Teilnehmer_Eckdaten.Form.FilterOn = True Then
               Forms("Freizeit Menü").Freizeit_Unterformular_Teilnehmer.Form.Freizeit_Unterformular_Teilnehmer_Eckdaten.Form.Filter = Forms("Freizeit Menü").Freizeit_Unterformular_Teilnehmer.Form.Freizeit_Unterformular_Teilnehmer_Eckdaten.Form.Filter
               Else
               Forms("Freizeit Menü").Freizeit_Unterformular_Teilnehmer.Form.Freizeit_Unterformular_Teilnehmer_Eckdaten.Form.Filter = "FZ_ID>0"
               Forms("Freizeit Menü").Freizeit_Unterformular_Teilnehmer.Form.Freizeit_Unterformular_Teilnehmer_Eckdaten.Form.FilterOn = True
               End If

      
       Case Is = "Mitarbeiter"
            
            If Forms("Freizeit Menü").Freizeit_Unterformular_Mitarbeiter.Form.FilterOn = True Then
               Forms("Freizeit Menü").Freizeit_Unterformular_Mitarbeiter.Form.Filter = Forms("Freizeit Menü").Freizeit_Unterformular_Mitarbeiter.Form.Filter
               Else
               Forms("Freizeit Menü").Freizeit_Unterformular_Mitarbeiter.Form.Filter = "StorniertOderAbgesagt = 0"
               Forms("Freizeit Menü").Freizeit_Unterformular_Mitarbeiter.Form.FilterOn = True
               End If


       End Select
       
       

sprAusstieg:


On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume
   
Call Fehler("Freizeiten_Modul", "Freizeitmenü_aktualisieren", 0, Err.Description)


       
End Sub


'------------------------------------------------------------------------------------------
' Prozedur        : Freizeit_Plausibilitäten
' Autor           : Stefan
' Datum           : 21.10.2019
' Letzte Änderung : 21.10.2019
' Beschreibung    :
'------------------------------------------------------------------------------------------
'
Public Function Freizeit_Plausibilitäten() As Boolean
On Error GoTo sprFehler



'Prüfen, ob ein Freizeittitel eingetragen wurde
If Leer(Forms("Freizeit Menü").FZ_Titel.Value) = True Then
   Call Erfolgsmeldung(2, "Bitte tragen Sie einen Freizeittitel ein!", 1, True, False)
   Exit Function
   End If

'Prüfen, ob das Geschlecht des Freizeittitels eingetragen wurde
If Leer(Forms("Freizeit Menü").FZ_Titel_Geschlecht.Value) = True Then
   Call Erfolgsmeldung(2, "Bitte wählen Sie das Geschlecht des Freizeittitels aus!", 1, True, False)
   Exit Function
   End If

'Prüfen, ob eine Art der Freizeit eingetragen wurde
If Leer(Forms("Freizeit Menü").FZ_Art.Value) = True Or Forms("Freizeit Menü").FZ_Art.Value = 0 Then
   Call Erfolgsmeldung(2, "Bitte wählen Sie die Art der Freizeit aus!", 1, True, False)
   Exit Function
   End If

'Prüfen, ob ein Ort eingetragen wurde
If Leer(Forms("Freizeit Menü").FZ_Ort.Value) = True Then
   Call Erfolgsmeldung(2, "Bitte tragen Sie einen Freizeitort ein!", 1, True, False)
   Exit Function
   End If

'Prüfen, ob ein Land eingetragen wurde
If Leer(Forms("Freizeit Menü").FZ_Land.Value) = True Then
   Call Erfolgsmeldung(2, "Bitte wählen Sie das Land der Freizeit aus!", 1, True, False)
   Exit Function
   End If

'Prüfen, ob ein Beginn eingetragen wurde
If Leer(Forms("Freizeit Menü").FZ_Beginn.Value) = True Then
   Call Erfolgsmeldung(2, "Bitte tragen Sie einen Freizeitbeginn ein!", 1, True, False)
   Exit Function
   End If

'Prüfen, ob ein Ende eingetragen wurde
If Leer(Forms("Freizeit Menü").FZ_Ende.Value) = True Then
   Call Erfolgsmeldung(2, "Bitte tragen Sie ein Ende der Freizeit ein (bei Tagesevents ist Beginn und Ende gleich)!", 1, True, False)
   Exit Function
   End If

'Prüfen, ob das Ende vor dem Beginn liegt
If Forms("Freizeit Menü").FZ_Ende.Value < Forms("Freizeit Menü").FZ_Beginn.Value = True Then
   Call Erfolgsmeldung(2, "Das Ende der Freizeit darf nicht vor ihrem Anfang liegen!", 2, True, False)
   Exit Function
   End If

'Prüfen, ob ein Mindestalter eingetragen wurde
If Leer(Forms("Freizeit Menü").FZ_Alter_min.Value) = True Then
   Call Erfolgsmeldung(2, "Bitte tragen Sie ein Mindestalter ein!", 1, True, False)
   Exit Function
   End If

'Prüfen, ob ein Höchstalter eingetragen wurde
If Leer(Forms("Freizeit Menü").FZ_Alter_max.Value) = True Then
   Call Erfolgsmeldung(2, "Bitte tragen Sie ein Höchstalter ein!", 1, True, False)
   Exit Function
   End If

'Prüfen, ob das Höchstalter unter dem Mindestalter liegt
If Forms("Freizeit Menü").FZ_Alter_max.Value < Forms("Freizeit Menü").FZ_Alter_min.Value = True Then
   Call Erfolgsmeldung(2, "Das Höchstalter darf nicht kleiner sein, als das Mindestalter", 1, True, False)
   Exit Function
   End If


'Prüfen, ob eine minimale Teilnehmerzahl eingetragen wurde
If Leer(Forms("Freizeit Menü").FZ_TN_min.Value) = True Then
   Call Erfolgsmeldung(2, "Bitte tragen Sie die minimale Teilnehmerzahl ein!", 1, True, False)
   Exit Function
   End If

'Prüfen, ob eine maximale Teilnehmerzahl eingetragen wurde
If Leer(Forms("Freizeit Menü").FZ_TN_max.Value) = True Then
   Call Erfolgsmeldung(2, "Bitte tragen Sie die maximale Teilnehmerzahl ein!", 1, True, False)
   Exit Function
   End If
      
'Prüfen, ob die maximale Teilnehmerzahl kleiner ist, als die Summe aus männlich und weiblicher Maximalanzahl
If Forms("Freizeit Menü").FZ_TN_Geschlecht_egal.Value = False Then
   If IsNull(Forms("Freizeit Menü").FZ_TN_max_männlich.Value) = True Or IsNull(Forms("Freizeit Menü").FZ_TN_max_weiblich.Value) = True Or IsNull(Forms("Freizeit Menü").FZ_TN_max.Value) = True Then
      Call Erfolgsmeldung(2, "Wenn das Geschlecht nicht egal ist, muss eine maximale Teilnehmerzahl sowie die maximale Verteilung nach " & _
                          "männlichen und weiblichen Teilnehmern eingetragen werden!", 1, True, False)
      Exit Function
      End If
   
   If Forms("Freizeit Menü").FZ_TN_max.Value < (Forms("Freizeit Menü").FZ_TN_max_weiblich.Value + Forms("Freizeit Menü").FZ_TN_max_männlich.Value) Then
      Call Erfolgsmeldung(2, "Die maximale Teilnehmerzahl muß größer gleich der maximalen Anzahl! " & _
                          "weiblicher und männlicher Teilnehmer sein!", 1, True, False)
      Exit Function
      End If
   End If


'Prüfen, ob ein Preis eingetragen wurde
If Leer(Forms("Freizeit Menü").FZ_Preis.Value) = True Then
   Call Erfolgsmeldung(2, "Bitte tragen Sie einen Freizeitpreis ein! (Bei kostenlosen Freizeiten 0 Euro)", 1, True, False)
   Exit Function
   End If

'Prüfen, ob eine Anzahlung eingetragen wurde
If Leer(Forms("Freizeit Menü").FZ_Anzahlung.Value) = True Then
   Call Erfolgsmeldung(2, "Bitte tragen Sie einen Anzahlungsbetrag der Freizeit ein! (Bei kostenlosen Freizeiten 0 Euro)", 1, True, False)
   Exit Function
   End If


'Für das gedruckte Jahresprogramm wird ein Untertitel benötigt
If Forms("Freizeit Menü").FZ_Profil.Value >= 40 Then
   If Leer(Forms("Freizeit Menü").FZ_Titel_Zusatz.Value) = True Then
      Call Erfolgsmeldung(2, "Bitte tragen Sie einen Untertitel der Freizeit ein (wird im gedruckten Jahresprogramm verwendet)!", 1, True, False)
      Exit Function
      End If
   End If



Freizeit_Plausibilitäten = True

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Freizeit_Plausibilitäten = False
Call Fehler("Freizeiten_Modul", "Freizeit_Plausibilitäten")

End Function






'---------------------------------------------------------------------------------------
' Prozedur       : Versand_Freizeitticket
' Autor          : Stefan
' Datum          : 19.07.2018
' Beschreibung   : Versendet das Freizeitticket im Seriendruck
'---------------------------------------------------------------------------------------
'
Public Function Versand_Freizeitticket(intFZ_ID As Long, intAufrufart As Integer) As Boolean

On Error GoTo sprFehler

Dim strZielgruppe As String
Dim intZähler As Integer
Dim rst As DAO.Recordset



If intAufrufart = 1 Then strZielgruppe = "Teilnehmer und Begleitpersonen"
If intAufrufart = 2 Then strZielgruppe = "Mitarbeiter"


'Zuerst einmal zur Sicherheit nachfragen, ob die Aktion wirklich durchgeführt werden soll
Select Case Meldung("Soll wirklich ein Freizeitticket an alle " & strZielgruppe & " verschickt werden?" & vbCrLf & vbCrLf & _
                   "Wichtig: Sie können diesen Vorgang nach dem Start nicht mehr beenden!" & vbCrLf & vbCrLf & _
                   "Tipp: Outlook kann vorab geöffnet und auf 'offline' geschalten werden. Dadurch bleiben die erzeugten E-Mails zuerst im Ordner 'Postausgang' stehen", _
                   vbQuestion + vbYesNo, "Serienversand der Freizeittickets")
                   
       Case vbNo
            Versand_Freizeitticket = True
            Exit Function
              
       End Select
             


Select Case intAufrufart

       'Freizeittickets für Teilnehmer und Begleitpersonen
       Case Is = 1
       
            If Abfrage_existiert("ptProd_Aufruf_Freizeit_Teilnehmer") = False Then
               If SPRecordsource("Prod_Aufruf_Freizeit_Teilnehmer", "", intFZ_ID) = "" Then GoTo sprFehler
               End If
               
            Set rst = CurrentDb.OpenRecordset("SELECT * FROM ptProd_Aufruf_Freizeit_Teilnehmer WHERE StorniertOderAbgesagt=0 ORDER BY PersFZ_ID")
               
      
       Case Is = 2
       
            If Abfrage_existiert("ptProd_Aufruf_Freizeit_Mitarbeiter") = False Then
               If SPRecordsource("Prod_Aufruf_Freizeit_Mitarbeiter", "", intFZ_ID) = "" Then GoTo sprFehler
               End If
               
            Set rst = CurrentDb.OpenRecordset("SELECT * FROM ptProd_Aufruf_Freizeit_Mitarbeiter WHERE StorniertOderAbgesagt=0 ORDER BY PersFZ_ID")
       
       
       Case Else
            Exit Function
       
       
       End Select



'Jetzt die Ausgabe starten
With rst
     .MoveFirst
     
     Do Until .EOF
        If Berichterstellung(224, 5, 2, .Fields("PersFZ_ID").Value, "Freizeitticket", "Freizeitticket Nr. " & .Fields("PersFZ_ID").Value, "", "") = False Then Exit Function
        intZähler = intZähler + 1
        .MoveNext
        Loop
     
     .Close
     End With
             
Set rst = Nothing


'Ergebnis ausgeben
Call Erfolgsmeldung(2, "Es wurden " & intZähler & " Freizeittickets für " & strZielgruppe & " ausgegeben und (soweit eine E-Mailadresse vorhanden war) versandt", 1, True, False)




Versand_Freizeitticket = True


On Error GoTo 0
Exit Function

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Freizeiten_Modul", "Versand_Freizeitticket", 0, Err.Description)


End Function




'---------------------------------------------------------------------------------------
' Prozedur       : Buchungsliste_erstellen
' Autor          : Stefan
' Datum          : 07.12.2018
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Sub Buchungsliste_erstellen(intBericht As Integer, intAusgabeart As Integer, intErfolgsmeldung As Integer, intID As Long, intListenart As Integer, _
                            Optional strBeginn As String = "19000101", Optional strEnde As String = "20991231")


Dim strDateiname As String
Dim strÜberschrift As String
Dim intBUK_ID As Variant


On Error GoTo sprFehler


Select Case intListenart

       'Es handelt sich um eine Einnahmenliste
       Case Is = 1
            strDateiname = "Buchungsliste Einnahmen"
            intBUK_ID = SPLookup("BUK_ID_Einnahmen", "Freizeiten", "FZ_ID=" & intID)
            
            If Leer(intBUK_ID) = False And IsNumeric(intBUK_ID) = True And intBUK_ID <> 0 Then
               strÜberschrift = "Buchungsliste Einnahmen EÜR - Buchungskategorie " & SPLookup("BUK_Nummer", "Buchungskategorien", "BUK_ID=" & intBUK_ID) & " 00-" & intID
               Else
               strÜberschrift = "Buchungsliste Einnahmen EÜR - (noch ohne Buchungskategorie)"
               End If
            
            
       'Es handelt sich um eine Ausgabenliste
       Case Is = 2
            strDateiname = "Buchungsliste Ausgaben"
            intBUK_ID = SPLookup("BUK_ID_Ausgaben", "Freizeiten", "FZ_ID=" & intID)
            
            If Leer(intBUK_ID) = False And IsNumeric(intBUK_ID) = True And intBUK_ID <> 0 Then
               strÜberschrift = "Buchungsliste Ausgaben EÜR - Buchungskategorie " & SPLookup("BUK_Nummer", "Buchungskategorien", "BUK_ID=" & intBUK_ID) & " 00-" & intID
               Else
               strÜberschrift = "Buchungsliste Ausgaben EÜR - (noch ohne Buchungskategorie)"
               End If
       
       End Select



'Jetzt den Bericht erzeugen
If Berichterstellung(intBericht, intAusgabeart, intErfolgsmeldung, intID, strDateiname, strÜberschrift, "", intListenart, strBeginn, strEnde) = False Then Exit Sub



On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Freizeiten_Modul", "Buchungsliste_erstellen", 0, Err.Description)


End Sub



'------------------------------------------------------------------------------------------
' Prozedur        : Freizeit_weitere_Veranstalter_Filter
' Autor           : Stefan
' Datum           : 25.09.2019
' Letzte Änderung : 25.09.2019
' Beschreibung    :
'------------------------------------------------------------------------------------------
'
Public Sub Freizeit_weitere_Veranstalter_Filter()

On Error GoTo sprFehler


If Forms("Freizeit Menü").Freizeit_Unterformular_weitere_Veranstalter.Form.Filter = vbNullString Then
   Forms("Freizeit Menü").Freizeit_Unterformular_weitere_Veranstalter.Form.Filter = "VER_ID>0"
   Else
   Forms("Freizeit Menü").Freizeit_Unterformular_weitere_Veranstalter.Form.Filter = Forms("Freizeit Menü").Freizeit_Unterformular_weitere_Veranstalter.Form.Filter
   End If
   
If Forms("Freizeit Menü").Freizeit_Unterformular_weitere_Veranstalter.Form.FilterOn = False Then Forms("Freizeit Menü").Freizeit_Unterformular_weitere_Veranstalter.Form.FilterOn = True
   
         
If Forms("Freizeit Menü").Freizeit_Unterformular_verfügbare_Veranstalter.Form.Filter = vbNullString Then
   Forms("Freizeit Menü").Freizeit_Unterformular_verfügbare_Veranstalter.Form.Filter = "VER_ID>0"
   Else
   Forms("Freizeit Menü").Freizeit_Unterformular_verfügbare_Veranstalter.Form.Filter = Forms("Freizeit Menü").Freizeit_Unterformular_verfügbare_Veranstalter.Form.Filter
   End If
   
   
If Forms("Freizeit Menü").Freizeit_Unterformular_verfügbare_Veranstalter.Form.FilterOn = False Then Forms("Freizeit Menü").Freizeit_Unterformular_verfügbare_Veranstalter.Form.FilterOn = True





On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Freizeiten_Modul", "Freizeit_weitere_Veranstalter_Filter", 0, Err.Description)


End Sub



'------------------------------------------------------------------------------------------
' Prozedur        : Freizeitmenü_Voreinstellungen
' Autor           : Stefan
' Datum           : 09.10.2019
' Letzte Änderung : 09.10.2019
' Beschreibung    :
'------------------------------------------------------------------------------------------
'
Sub Freizeitmenü_Voreinstellungen(intAufrufart As Integer, intFZ_ID As Long)

On Error GoTo sprFehler


Dim strFeldauswerter() As String
Dim i As Integer
Dim rst As DAO.Recordset



'Zur Sicherheit noch einmal den Ladezustand prüfen
If isloaded("Freizeit Menü") = False Then Exit Sub


'*** Falls etwas geändert wurde, die Änderungen zurückschreiben ***
If Forms("Freizeit Menü").Datenänderung.Value = True Then
   If Freizeit_Änderungen_speichern(False) = False Then Exit Sub
   End If


'Die Vorbelegungen für den Status, das Logo und die Bestätigungsart setzen - zuletzt geändert am: 08.10.2019
Forms("Freizeit Menü").FZ_Profil_Klartext.Value = Forms("Freizeit Menü").FZ_Profil.Value
Forms("Freizeit Menü").Bestätigungsart.Value = Forms("Freizeit Menü").FZ_Bestätigungsart.Value
Forms("Freizeit Menü").FZ_Status_Klartext.Value = Forms("Freizeit Menü").FZ_Status.Value
Forms("Freizeit Menü").FZ_Logo_Klartext.Value = Forms("Freizeit Menü").FZ_Logo.Value
Forms("Freizeit Menü").FZ_Art_Klartext.Value = Forms("Freizeit Menü").FZ_Art.Value
Forms("Freizeit Menü").QF_Art_Klartext.Value = Forms("Freizeit Menü").QF_Art.Value




'Jetzt die Menüeinstellungen laden
Set rst = SPRecordset("Prod_Aufruf_Freizeit_Menü", 1, intFZ_ID, TempVars("Benutzer_ID").Value, intAufrufart, 2)


With rst

     If .EOF Then
        Call Erfolgsmeldung(2, "Fehler beim Aufruf der Menüeinstellungen für das Freizeitmenü", 2, True, False)
        Exit Sub
        End If


     'Durchlaufschleife für die Felder
     For i = 0 To .Fields.count - 1

         Erase strFeldauswerter

         strFeldauswerter = Split(.Fields(i).Name, "#")

         If UBound(strFeldauswerter) = 0 Then


            'Auswertung von Datenfeldern ohne Zusatz
            Select Case .Fields(i).Name

                   Case Is = "Aufrufart"
                        GoTo sprWeiter
                        
                   'Die Buttons zum Erstellen der Berichtsart Finanzübersicht an oder ausschalten
                   Case Is = "Finanzübersicht"
                            
                        If Forms("Freizeit Menü").Finanzübersicht_Bezeichnungsfeld.visible <> .Fields(i).Value Then Forms("Freizeit Menü").Finanzübersicht_Bezeichnungsfeld.visible = .Fields(i).Value
                        If Forms("Freizeit Menü").Finanzübersicht_Drucken.visible <> .Fields(i).Value Then Forms("Freizeit Menü").Finanzübersicht_Drucken.visible = .Fields(i).Value
                        If Forms("Freizeit Menü").Finanzübersicht_Excel.visible <> .Fields(i).Value Then Forms("Freizeit Menü").Finanzübersicht_Excel.visible = .Fields(i).Value
                        If Forms("Freizeit Menü").Finanzübersicht_Mail_PDF.visible <> .Fields(i).Value Then Forms("Freizeit Menü").Finanzübersicht_Mail_PDF.visible = .Fields(i).Value
                        If Forms("Freizeit Menü").Finanzübersicht_Mail_RTF.visible <> .Fields(i).Value Then Forms("Freizeit Menü").Finanzübersicht_Mail_RTF.visible = .Fields(i).Value
                        If Forms("Freizeit Menü").Finanzübersicht_Mail_XLS.visible <> .Fields(i).Value Then Forms("Freizeit Menü").Finanzübersicht_Mail_XLS.visible = .Fields(i).Value
                        If Forms("Freizeit Menü").Finanzübersicht_PDF.visible <> .Fields(i).Value Then Forms("Freizeit Menü").Finanzübersicht_PDF.visible = .Fields(i).Value
                        If Forms("Freizeit Menü").Finanzübersicht_RTF.visible <> .Fields(i).Value Then Forms("Freizeit Menü").Finanzübersicht_RTF.visible = .Fields(i).Value
                        If Forms("Freizeit Menü").Finanzübersicht_Vorschau.visible <> .Fields(i).Value Then Forms("Freizeit Menü").Finanzübersicht_Vorschau.visible = .Fields(i).Value
                        
                        If Forms("Freizeit Menü").Teilnehmerliste_BZ_Vorschau.visible <> .Fields(i).Value Then Forms("Freizeit Menü").Teilnehmerliste_BZ_Vorschau.visible = .Fields(i).Value
                        If Forms("Freizeit Menü").Teilnehmerliste_BZ_Drucken.visible <> .Fields(i).Value Then Forms("Freizeit Menü").Teilnehmerliste_BZ_Drucken.visible = .Fields(i).Value
                        If Forms("Freizeit Menü").Teilnehmerliste_BZ_PDF.visible <> .Fields(i).Value Then Forms("Freizeit Menü").Teilnehmerliste_BZ_PDF.visible = .Fields(i).Value
                        
                        GoTo sprWeiter
                        
                        
                        
                   'Die Buttons zum Erstellen der Berichtsart Finanzübersicht an oder ausschalten
                   Case Is = "Buchungslisten"
                        
                        Forms("Freizeit Menü").Buchungsliste_Bez.visible = .Fields(i).Value
                        Forms("Freizeit Menü").Buchungsliste_Vorschau.visible = .Fields(i).Value
                        Forms("Freizeit Menü").Buchungsliste_Drucken.visible = .Fields(i).Value
                        Forms("Freizeit Menü").Buchungsliste_Excel.visible = .Fields(i).Value
                        Forms("Freizeit Menü").Buchungsliste_Mail_PDF.visible = .Fields(i).Value
                        Forms("Freizeit Menü").Buchungsliste_Mail_RTF.visible = .Fields(i).Value
                        Forms("Freizeit Menü").Buchungsliste_Mail_XLS.visible = .Fields(i).Value
                        Forms("Freizeit Menü").Buchungsliste_PDF.visible = .Fields(i).Value
                        Forms("Freizeit Menü").Buchungsliste_RTF.visible = .Fields(i).Value
                        
                        Forms("Freizeit Menü").Buchungsliste_E_Bez.visible = .Fields(i).Value
                        Forms("Freizeit Menü").Buchungsliste_E_Vorschau.visible = .Fields(i).Value
                        Forms("Freizeit Menü").Buchungsliste_E_Drucken.visible = .Fields(i).Value
                        Forms("Freizeit Menü").Buchungsliste_E_Excel.visible = .Fields(i).Value
                        Forms("Freizeit Menü").Buchungsliste_E_Mail_PDF.visible = .Fields(i).Value
                        Forms("Freizeit Menü").Buchungsliste_E_Mail_RTF.visible = .Fields(i).Value
                        Forms("Freizeit Menü").Buchungsliste_E_Mail_XLS.visible = .Fields(i).Value
                        Forms("Freizeit Menü").Buchungsliste_E_PDF.visible = .Fields(i).Value
                        Forms("Freizeit Menü").Buchungsliste_E_RTF.visible = .Fields(i).Value
                        
                        Forms("Freizeit Menü").Buchungsliste_A_Bez.visible = .Fields(i).Value
                        Forms("Freizeit Menü").Buchungsliste_A_Vorschau.visible = .Fields(i).Value
                        Forms("Freizeit Menü").Buchungsliste_A_Drucken.visible = .Fields(i).Value
                        Forms("Freizeit Menü").Buchungsliste_A_Excel.visible = .Fields(i).Value
                        Forms("Freizeit Menü").Buchungsliste_A_Mail_PDF.visible = .Fields(i).Value
                        Forms("Freizeit Menü").Buchungsliste_A_Mail_RTF.visible = .Fields(i).Value
                        Forms("Freizeit Menü").Buchungsliste_A_Mail_XLS.visible = .Fields(i).Value
                        Forms("Freizeit Menü").Buchungsliste_A_PDF.visible = .Fields(i).Value
                        Forms("Freizeit Menü").Buchungsliste_A_RTF.visible = .Fields(i).Value
                                            
                        GoTo sprWeiter


                   'Die Buttons für Gruppenanmeldungen ein- oder ausblenden
                   Case Is = "Gruppenlisten"

                        Forms("Freizeit Menü").Teilnehmerliste_GL_Bezeichnung.visible = .Fields(i).Value
                        Forms("Freizeit Menü").Teilnehmerliste_GL_Vorschau.visible = .Fields(i).Value
                        Forms("Freizeit Menü").Teilnehmerliste_GL_Drucken.visible = .Fields(i).Value
                        Forms("Freizeit Menü").Teilnehmerliste_GL_PDF.visible = .Fields(i).Value
                        Forms("Freizeit Menü").Teilnehmerliste_GL_Excel.visible = .Fields(i).Value
                        Forms("Freizeit Menü").Teilnehmerliste_GL_Excel_DE.visible = .Fields(i).Value
                        Forms("Freizeit Menü").Teilnehmerliste_GL_RTF.visible = .Fields(i).Value
                        Forms("Freizeit Menü").Teilnehmerliste_GL_Mail_PDF.visible = .Fields(i).Value
                        Forms("Freizeit Menü").Teilnehmerliste_GL_Mail_PDF_oV.visible = .Fields(i).Value
                        Forms("Freizeit Menü").Teilnehmerliste_GL_Mail_XLS.visible = .Fields(i).Value
                        Forms("Freizeit Menü").Teilnehmerliste_GL_Mail_RTF.visible = .Fields(i).Value
                        
                        Forms("Freizeit Menü").Teilnehmerliste_G_Bezeichnung.visible = .Fields(i).Value
                        Forms("Freizeit Menü").Teilnehmerliste_G_Vorschau.visible = .Fields(i).Value
                        Forms("Freizeit Menü").Teilnehmerliste_G_Drucken.visible = .Fields(i).Value
                        Forms("Freizeit Menü").Teilnehmerliste_G_PDF.visible = .Fields(i).Value
                        Forms("Freizeit Menü").Teilnehmerliste_G_Excel.visible = .Fields(i).Value
                        Forms("Freizeit Menü").Teilnehmerliste_G_Excel_DE.visible = .Fields(i).Value
                        Forms("Freizeit Menü").Teilnehmerliste_G_RTF.visible = .Fields(i).Value
                        Forms("Freizeit Menü").Teilnehmerliste_G_Mail_PDF.visible = .Fields(i).Value
                        Forms("Freizeit Menü").Teilnehmerliste_G_Mail_PDF_oV.visible = .Fields(i).Value
                        Forms("Freizeit Menü").Teilnehmerliste_G_Mail_XLS.visible = .Fields(i).Value
                        Forms("Freizeit Menü").Teilnehmerliste_G_Mail_RTF.visible = .Fields(i).Value
                        Forms("Freizeit Menü").Teilnehmerliste_G_Mail_GL_PDF.visible = .Fields(i).Value
                        
                        
                        Forms("Freizeit Menü").Teilnehmerliste_GE_Bezeichnung.visible = .Fields(i).Value
                        Forms("Freizeit Menü").Teilnehmerliste_GE_Drucken.visible = .Fields(i).Value
                        Forms("Freizeit Menü").Teilnehmerliste_GE_PDF.visible = .Fields(i).Value
                        Forms("Freizeit Menü").Teilnehmerliste_GE_Excel.visible = .Fields(i).Value
                        Forms("Freizeit Menü").Teilnehmerliste_GE_Excel_DE.visible = .Fields(i).Value
                        Forms("Freizeit Menü").Teilnehmerliste_GE_RTF.visible = .Fields(i).Value
                        
                        Forms("Freizeit Menü").FZ_online_Gruppe.enabled = Forms("Freizeit Menü").FZ_online_Gruppenanmeldung.Value
                        Forms("Freizeit Menü").FZ_online_Pflichtfeldreduzierung.enabled = Forms("Freizeit Menü").FZ_online_Gruppenanmeldung.Value
    
                        GoTo sprWeiter



                   'Die Einstellungen für die Buttons der Untermenüs
                   Case Is = "Button_Neu_Untermenüs"
                        If Forms("Freizeit Menü").Freizeit_Unterformular_Dokumente.Form.Button_Neu.visible <> .Fields(i).Value Then Forms("Freizeit Menü").Freizeit_Unterformular_Dokumente.Form.Button_Neu.visible = .Fields(i).Value
                        If .Fields("Reiter_Buchhaltung#visible").Value = 1 Then Forms("Freizeit Menü").Freizeit_Unterformular_Buchhaltung.Form.Button_Neu.visible = .Fields(i).Value
                        If .Fields("Reiter_Gruppen#visible").Value = 1 Then Forms("Freizeit Menü").Freizeit_Unterformular_Gruppen.Form.Button_Neu.visible = .Fields(i).Value
                        GoTo sprWeiter
                        
                   
                   Case Is = "Button_Löschen_Untermenüs"
                        If Forms("Freizeit Menü").Unterformular_Optionen.Form.Button_Löschen.visible <> .Fields(i).Value Then Forms("Freizeit Menü").Unterformular_Optionen.Form.Button_Löschen.visible = .Fields(i).Value
                        If Forms("Freizeit Menü").Freizeit_Unterformular_Dokumente.Form.Button_Löschen.visible <> .Fields(i).Value Then Forms("Freizeit Menü").Freizeit_Unterformular_Dokumente.Form.Button_Löschen.visible = .Fields(i).Value
                        If Forms("Freizeit Menü").Freizeit_Unterformular_Mitarbeiter.Form.Button_Löschen.visible <> .Fields(i).Value Then Forms("Freizeit Menü").Freizeit_Unterformular_Mitarbeiter.Form.Button_Löschen.visible = .Fields(i).Value
                        If Forms("Freizeit Menü").Freizeit_Unterformular_Teilnehmer.Form.Button_Löschen.visible <> .Fields(i).Value Then Forms("Freizeit Menü").Freizeit_Unterformular_Teilnehmer.Form.Button_Löschen.visible = .Fields(i).Value
                        If .Fields("Reiter_Buchhaltung#visible").Value = 1 Then Forms("Freizeit Menü").Freizeit_Unterformular_Buchhaltung.Form.Button_Löschen.visible = .Fields(i).Value
                        If .Fields("Reiter_Gruppen#visible").Value = 1 Then Forms("Freizeit Menü").Freizeit_Unterformular_Gruppen.Form.Button_Löschen.visible = .Fields(i).Value
                            
                        GoTo sprWeiter

                   Case Is = "Button_übernehmen_Untermenüs"
                        If Forms("Freizeit Menü").Unterformular_Optionen.Form.Button_Ändern.Caption <> .Fields(i).Value Then Forms("Freizeit Menü").Unterformular_Optionen.Form.Button_Ändern.Caption = .Fields(i).Value
                        If Forms("Freizeit Menü").Freizeit_Unterformular_Mitarbeiter.Form.Button_Ändern.Caption <> .Fields(i).Value Then Forms("Freizeit Menü").Freizeit_Unterformular_Mitarbeiter.Form.Button_Ändern.Caption = .Fields(i).Value
                        If Forms("Freizeit Menü").Freizeit_Unterformular_Teilnehmer.Form.Button_Ändern.Caption <> .Fields(i).Value Then Forms("Freizeit Menü").Freizeit_Unterformular_Teilnehmer.Form.Button_Ändern.Caption = .Fields(i).Value
                        If .Fields("Reiter_Buchhaltung#visible").Value = 1 Then Forms("Freizeit Menü").Freizeit_Unterformular_Buchhaltung.Form.Button_Ändern.Caption = .Fields(i).Value
                        If .Fields("Reiter_Gruppen#visible").Value = 1 Then Forms("Freizeit Menü").Freizeit_Unterformular_Gruppen.Form.Button_Ändern.Caption = .Fields(i).Value
                        
                        GoTo sprWeiter


                   Case Is = "Eingabefelder_Untermenüs_enabled"
                        If Forms("Freizeit Menü").Freizeit_Unterformular_Teilnehmer.Form.PersFZ_TN_anwesend.enabled <> .Fields(i).Value Then Forms("Freizeit Menü").Freizeit_Unterformular_Teilnehmer.Form.PersFZ_TN_anwesend.enabled = .Fields(i).Value
                        GoTo sprWeiter


                   Case Is = "Eingabefelder_Untermenüs_locked"
                        If Forms("Freizeit Menü").Freizeit_Unterformular_Teilnehmer.Form.PersFZ_TN_anwesend.Locked <> .Fields(i).Value Then Forms("Freizeit Menü").Freizeit_Unterformular_Teilnehmer.Form.PersFZ_TN_anwesend.Locked = .Fields(i).Value
                        GoTo sprWeiter



                   Case Else
                        Stop

                   End Select


            End If


         'Hier einzelne Reiter oder Buttons unsichtbar schalten oder deaktivieren
         Select Case strFeldauswerter(1)

                Case Is = "visible"
                     
                     If Forms("Freizeit Menü").Controls(strFeldauswerter(0)).visible <> CBool(.Fields(i).Value) Then
                        Forms("Freizeit Menü").Controls(strFeldauswerter(0)).visible = CBool(.Fields(i).Value)
                        End If
                        
                     GoTo sprWeiter

                Case Is = "enabled"
                
                     If Forms("Freizeit Menü").Controls(strFeldauswerter(0)).enabled <> CBool(.Fields(i).Value) Then
                        Forms("Freizeit Menü").Controls(strFeldauswerter(0)).enabled = CBool(.Fields(i).Value)
                        End If
                                
                     GoTo sprWeiter

                Case Is = "caption"
                     If Forms("Freizeit Menü").Controls(strFeldauswerter(0)).Caption <> CNullString(.Fields(i).Value) Then
                        Forms("Freizeit Menü").Controls(strFeldauswerter(0)).Caption = CNullString(.Fields(i).Value)
                        End If

                Case Else
                     GoTo sprWeiter

                End Select




sprWeiter:

         Next i



     .Close
     End With




'### Prüfen, ob tatsächlich noch benötigt
'Forms("Freizeit Menü").QF_mit_Beschränkung_bis.enabled = False




Set rst = Nothing


On Error GoTo 0
Exit Sub

sprFehler:

Set rst = Nothing


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Freizeiten_Modul", "Freizeitmenü_Voreinstellungen", 0, Err.Description)


End Sub



'------------------------------------------------------------------------------------------
' Prozedur        : Freizeit_Teilnehmer_absagen
' Autor           : Stefan
' Datum           : 03.05.2020
' Letzte Änderung : 03.05.2020
' Beschreibung    : Stellt eine Freizeit auf den Status "abgesagt" und alle Anmeldungen auf "abgesagt"
'------------------------------------------------------------------------------------------
'
Public Sub Freizeit_Teilnehmer_absagen()

On Error GoTo sprFehler

Dim rst As DAO.Recordset

Dim intAnzahl_abgesagte As Integer


If isloaded("Freizeit Menü") = False Then
   Call Erfolgsmeldung(2, "Das Freizeitmenü ist gar nicht mehr geladen!", 2, True)
   Exit Sub
   End If


'Sicherheitsfrage vor Datenänderung
Select Case Meldung("ACHTUNG!" & vbCrLf & vbCrLf & "Sollen wirklich alle Teilnehmeranmeldungen auf 'abgesagt' umgetragen werden?", vbYesNo + vbQuestion, "Sicherheitsfrage vor Datenänderung")
       
       Case vbNo
            Exit Sub
            
       End Select


'Zuerst müssen die Änderungen an der Freizeit gespeichert werden
Forms("Freizeit Menü").FZ_Status.Value = 5
Call Formular_Datenänderung(Forms("Freizeit Menü"), "FZ_Status_Klartext", 1)
If Freizeit_Änderungen_speichern(False) = False Then Exit Sub


'Jetzt die Liste der Teilnehmer holen
Set rst = SPRecordset("Prod_Aufruf_Freizeit_Teilnehmer", 1, Forms("Freizeit Menü").FZ_ID.Value)


With rst
     
     If .EOF Then
        Call Erfolgsmeldung(2, "Es waren gar keine Anmeldungen vorhanden!", 1, True)
        GoTo sprWeiter
        End If
     
     .MoveFirst
     
     Do Until .EOF
                        
        'Weiterspringen, falls die Person anonymisiert wurde oder bereits storniert oder abgesagt ist
        If .Fields("Pers_Status").Value = 300 Then GoTo sprNächster
        If .Fields("StorniertOderAbgesagt").Value = -1 Then GoTo sprNächster
        
        'Code zuletzt geändert am: 14.10.2020 (durch: Stefan)
        If SPAktionsabfrage("Prod_Update_PersFZ", 1, .Fields("PersFZ_ID").Value, , , , , , , , , , , , , , , , , , , , , , , , _
                                                     , , , -1, Datum, "Automatische Absage, da Freizeit abgesagt", 0, , , , _
                                                     , , , , Null, TempVars("Benutzer_ID").Value, 1) = 0 Then GoTo sprNächster
       
        'Jetzt die Statusänderung anstoßen (Alle vorherigen Gebühren und Rabatte werden gelöscht // Zahlungseingänge vom Text umgetragen)
        If SPAktionsabfrage("Prod_Update_PersFZ_Statusänderung", 1, .Fields("PersFZ_ID").Value, 31, TempVars("Benutzer_ID").Value) = 0 Then Call Erfolgsmeldung(2, "Fehler bei der Abarbeitung der Absage der Anmeldung ID " & .Fields("PersFZ_ID").Value & " - bitte Ergebnis noch einmal kontrollieren!", 2, True, False)

        '(((Logfile-Eintrag mit den Änderungen der Freizeitanmeldung erstellen)))
        If SPAktionsabfrage("Prod_Insert_LogPersFZ", 1, .Fields("PersFZ_ID").Value, "Absage eingetragen", 0, _
                            "Absagedatum (ggf. automatisch erstellt): " & Format(Date, "dd.mm.yyyy"), TempVars("Benutzer_ID").Value, 1) = 0 Then
           Call Erfolgsmeldung(5, "Fehler beim Erstellen des Logfile-Eintrags!", 1, True, False)
           End If
        
        'Zähler hochsetzen
        intAnzahl_abgesagte = intAnzahl_abgesagte + 1
        
sprNächster:
        
        .MoveNext
        Loop
     
     End With


'Jetzt das Freizeitmenü filtern und einstellen
Forms("Freizeit Menü").Freizeit_Unterformular_Teilnehmer.Form.Filter_Storno = True
Forms("Freizeit Menü").Freizeit_Unterformular_Teilnehmer.Form.Filter_Nachname.Value = vbNullString
Forms("Freizeit Menü").Freizeit_Unterformular_Teilnehmer.Form.Filter_Vorname.Value = vbNullString
Forms("Freizeit Menü").Freizeit_Unterformular_Teilnehmer.Form.Button_Filter.visible = True
Forms("Freizeit Menü").Freizeit_Unterformular_Teilnehmer.Form.Button_Filter_löschen.visible = False
Forms("Freizeit Menü").Freizeit_Unterformular_Teilnehmer.Form.Filter = "StorniertOderAbgesagt <> NULL"
Forms("Freizeit Menü").Freizeit_Unterformular_Teilnehmer.Form.FilterOn = True



'Erfolgsmeldung ausgeben
Call Erfolgsmeldung(2, "Es wurden " & intAnzahl_abgesagte & " Freizeitanmeldungen auf 'abgesagt' geändert!", 1, True)


sprWeiter:


Set rst = Nothing



On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Set rst = Nothing
   
Call Fehler("Freizeiten_Modul", "Freizeit_Teilnehmer_absagen", 0, Err.Description)


End Sub



'------------------------------------------------------------------------------------------
' Prozedur        : Freizeit_Teilnehmer_Absage_zurücknehmen
' Autor           : Stefan
' Datum           : 04.05.2020
' Letzte Änderung : 04.05.2020
' Beschreibung    :
'------------------------------------------------------------------------------------------
'
Public Sub Freizeit_Teilnehmer_Absage_zurücknehmen()

On Error GoTo sprFehler


Dim rst As DAO.Recordset

Dim intAnzahl_abgesagte As Integer


If isloaded("Freizeit Menü") = False Then
   Call Erfolgsmeldung(2, "Das Freizeitmenü ist gar nicht mehr geladen!", 2, True)
   Exit Sub
   End If


'Sicherheitsfrage vor Datenänderung
Select Case Meldung("ACHTUNG!" & vbCrLf & vbCrLf & "Sollen alle abgesagten Teilnehmeranmeldungen tatsächlich wieder auf 'aktiv' umgetragen werden?", vbYesNo + vbQuestion, "Sicherheitsfrage vor Datenänderung")
       
       Case vbNo
            Exit Sub
            
       End Select


'Zuerst müssen die Änderungen an der Freizeit gespeichert werden
Call Formular_Datenänderung(Forms("Freizeit Menü"), "FZ_Status_Klartext", 1)
Forms("Freizeit Menü").FZ_Status.Value = 1
If Freizeit_Änderungen_speichern(False) = False Then Exit Sub


'Jetzt die Liste der Teilnehmer holen
Set rst = SPRecordset("Prod_Aufruf_Freizeit_Teilnehmer", 1, Forms("Freizeit Menü").FZ_ID.Value)


With rst
     
     If .EOF Then
        Call Erfolgsmeldung(2, "Es waren gar keine Anmeldungen vorhanden!", 1, True)
        GoTo sprWeiter
        End If
     
     .MoveFirst
     
     Do Until .EOF
                        
        'Weiterspringen, falls die Person anonymisiert wurde oder bereits auf aktiv geschalten ist
        If .Fields("Pers_Status").Value = 300 Then GoTo sprNächster
        If .Fields("StorniertOderAbgesagt").Value = 0 Then GoTo sprNächster
        If SPLookup("PersFZ_Absage", "PersFZ", "PersFZ_ID=" & .Fields("PersFZ_ID").Value) = 0 Then GoTo sprNächster
        
        
        'Code zuletzt geändert am: 14.10.2020 (durch: Stefan)
        If SPAktionsabfrage("Prod_Update_PersFZ", 1, .Fields("PersFZ_ID").Value, , , , , , , , , , , , , , , , , , , , , , , , _
                                                     , , , 0, Null, "Automatische Rücnahme der Absage - Freizeit reaktiviert", 0, , , , _
                                                     , , , , Null, TempVars("Benutzer_ID").Value, 1) = 0 Then GoTo sprNächster
       
        'Jetzt die Statusänderung anstoßen (Alle vorherigen Gebühren und Rabatte werden gelöscht // Zahlungseingänge vom Text umgetragen)
        If SPAktionsabfrage("Prod_Update_PersFZ_Statusänderung", 1, .Fields("PersFZ_ID").Value, 12, TempVars("Benutzer_ID").Value) = 0 Then Call Erfolgsmeldung(2, "Fehler bei der Abarbeitung der Rücknahme der Absage der Anmeldung ID " & .Fields("PersFZ_ID").Value & " - bitte Ergebnis noch einmal kontrollieren!", 2, True, False)

        '(((Logfile-Eintrag mit den Änderungen der Freizeitanmeldung erstellen)))
        If SPAktionsabfrage("Prod_Insert_LogPersFZ", 1, .Fields("PersFZ_ID").Value, "Absage zurückgenommen", 0, _
                            "Freizeit wurde auf Status 'Normal' zurückgestellt.", TempVars("Benutzer_ID").Value, 1) = 0 Then
           Call Erfolgsmeldung(5, "Fehler beim Erstellen des Logfile-Eintrags!", 1, True, False)
           End If
        
        'Zähler hochsetzen
        intAnzahl_abgesagte = intAnzahl_abgesagte + 1
        
sprNächster:
        
        .MoveNext
        Loop
     
     End With


'Jetzt das Freizeitmenü filtern und einstellen
Forms("Freizeit Menü").Freizeit_Unterformular_Teilnehmer.Form.Filter_Storno = False
Forms("Freizeit Menü").Freizeit_Unterformular_Teilnehmer.Form.Filter_Nachname.Value = vbNullString
Forms("Freizeit Menü").Freizeit_Unterformular_Teilnehmer.Form.Filter_Vorname.Value = vbNullString
Forms("Freizeit Menü").Freizeit_Unterformular_Teilnehmer.Form.Button_Filter.visible = True
Forms("Freizeit Menü").Freizeit_Unterformular_Teilnehmer.Form.Button_Filter_löschen.visible = False
Forms("Freizeit Menü").Freizeit_Unterformular_Teilnehmer.Form.Filter = "StorniertOderAbgesagt=0"
Forms("Freizeit Menü").Freizeit_Unterformular_Teilnehmer.Form.FilterOn = True


'Erfolgsmeldung ausgeben
Call Erfolgsmeldung(2, "Es wurden " & intAnzahl_abgesagte & " Freizeitanmeldungen auf 'abgesagt' geändert!", 1, True)


sprWeiter:


Set rst = Nothing





On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Freizeiten_Modul", "Freizeit_Teilnehmer_Absage_zurücknehmen", 0, Err.Description)


End Sub



 




'---------------------------------------------------------------------------------------
' Prozedur       : Mitarbeitercode_normalisieren
' Beschreibung   : Code für die Mitarbeiteranmeldung (FZ_online_MA_Code) vereinheitlichen:
'                  Großbuchstaben, ohne Leerzeichen, "-", "_" und ".". Gültig sind 4 bis 16
'                  Zeichen A-Z und 0-9, sonst Rückgabe "" (gleiche Regel wie
'                  Mitarbeitercode_normalisieren in web-online/funktionen.inc.php).
'---------------------------------------------------------------------------------------
'
Public Function Mitarbeitercode_normalisieren(ByVal varCode As Variant) As String

Dim strCode As String
Dim strZeichen As String
Dim i As Integer

strCode = UCase$(Nz(varCode, ""))
For i = 1 To Len(strCode)
    strZeichen = Mid$(strCode, i, 1)
    Select Case AscW(strZeichen)
           Case 48 To 57, 65 To 90
                Mitarbeitercode_normalisieren = Mitarbeitercode_normalisieren & strZeichen
           Case 9, 10, 13, 32, 45, 46, 95, 160
                'Leer- und Trennzeichen entfallen
           Case Else
                Mitarbeitercode_normalisieren = ""
                Exit Function
           End Select
Next i

If Len(Mitarbeitercode_normalisieren) < 4 Or Len(Mitarbeitercode_normalisieren) > 16 Then Mitarbeitercode_normalisieren = ""

End Function




'---------------------------------------------------------------------------------------
' Prozedur       : Verbandsliste_hochladen
' Beschreibung   : Lädt die Verbände der Zentraldatei mit "VER_App_anzeigen" zur zentralen
'                  Onlinekomponente hoch (verbandsliste_insert.php, ersetzt die bisherige
'                  Liste). Die App "Munus Freizeitanmeldung" liest sie über verbandsliste.php.
'                  Nur für Entwickler; die Onlinekomponente braucht in config/verbandinfo.php
'                  $VER_Verbandsliste_zentral = true. Siehe docs/app.md.
'---------------------------------------------------------------------------------------
'
Public Sub Verbandsliste_hochladen()
On Error GoTo sprFehler

Dim rst As DAO.Recordset
Dim xmlDoc As MSXML2.DOMDocument60
Dim xmlKnoten As IXMLDOMNode
Dim strParameter As String
Dim strAdresse As String
Dim intAnzahl As Integer


If Nz(TempVars("Benutzer_Entwickler").Value, 0) <> -1 Then
   Call Meldung("Die Verbandsliste für die App kann nur ein Entwickler hochladen.", vbInformation, "Verbandsliste")
   Exit Sub
   End If

If Not Munus_Schluessel_vorhanden() Then
   Call Meldung("Für die Onlineschnittstelle ist kein HMAC-Schlüssel hinterlegt (Datenbankmenü, Reiter Verband).", vbExclamation, "Verbandsliste")
   Exit Sub
   End If

If Nz(TempVars("DE_Online_URL").Value, "") = "" Then
   Call Meldung("Es ist keine Adresse der Onlinekomponente hinterlegt (Datenbankmenü).", vbExclamation, "Verbandsliste")
   Exit Sub
   End If

If Meldung("Soll die Verbandsliste der App durch alle Verbände der Zentraldatei mit ""In App anzeigen"" ersetzt werden?", _
           vbQuestion + vbYesNo, "Verbandsliste hochladen") = vbNo Then Exit Sub


Set rst = SPRecordset("Prod_Aufruf_Verbandsliste_App", 0)

Do Until rst.EOF
   strAdresse = Adresse_App(rst.Fields("VER_Online_URL").Value)
   If strAdresse <> "" Then
      intAnzahl = intAnzahl + 1
      strParameter = strParameter & "VER_ID_" & intAnzahl & "=" & rst.Fields("VER_ID").Value & "&"
      strParameter = strParameter & "VER_Name_" & intAnzahl & "=" & URLEncode(CNullString(rst.Fields("VER_Name").Value), False, False, False, 1) & "&"
      strParameter = strParameter & "VER_Kuerzel_" & intAnzahl & "=" & URLEncode(CNullString(rst.Fields("VER_Kürzel").Value), False, False, False, 1) & "&"
      strParameter = strParameter & "VER_Webseite_" & intAnzahl & "=" & URLEncode(Adresse_App(rst.Fields("VER_Homepage").Value), False, False, False, 1) & "&"
      strParameter = strParameter & "VER_Online_URL_" & intAnzahl & "=" & URLEncode(strAdresse, False, False, False, 1) & "&"
      End If
   rst.MoveNext
Loop

rst.Close
Set rst = Nothing


strParameter = "Benutzer_ID=" & TempVars("Benutzer_ID").Value & "&Anzahl=" & intAnzahl & "&" & strParameter & "zz=" & Format(Time, "hhmmss")
strParameter = Replace(strParameter, " ", "%20")


'Signierter Aufruf der Onlinekomponente (Modul MunusZugang)
Set xmlDoc = New MSXML2.DOMDocument60
xmlDoc.loadXML Munus_Senden(TempVars("DE_Online_URL").Value & "verbandsliste_insert.php?", strParameter)

Set xmlKnoten = xmlDoc.selectSingleNode("/Verbandsliste/Rueckmeldung")
If xmlKnoten Is Nothing Then
   Call Meldung("Die Onlinekomponente hat nicht wie erwartet geantwortet. Ist verbandsliste_insert.php vorhanden?", vbExclamation, "Verbandsliste")
   ElseIf CLng(xmlKnoten.text) >= 0 Then
   Call Meldung("Die Verbandsliste wurde hochgeladen (" & xmlKnoten.text & " Verbände).", vbInformation, "Verbandsliste")
   Else
   Set xmlKnoten = xmlDoc.selectSingleNode("/Verbandsliste/Rueckmeldung_Klartext")
   Call Meldung("Fehler beim Hochladen der Verbandsliste: " & xmlKnoten.text, vbExclamation, "Verbandsliste")
   End If

Set xmlKnoten = Nothing
Set xmlDoc = Nothing

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Set rst = Nothing
Call Fehler("Freizeiten_Modul", "Verbandsliste_hochladen")

End Sub




'---------------------------------------------------------------------------------------
' Prozedur       : Adresse_App
' Beschreibung   : Adresse für die App vereinheitlichen: ohne Leerzeichen, mit https://,
'                  ohne "/" am Ende. Leer bleibt leer.
'---------------------------------------------------------------------------------------
'
Private Function Adresse_App(ByVal varAdresse As Variant) As String

Adresse_App = Trim$(Nz(varAdresse, ""))
If Adresse_App = "" Then Exit Function
If InStr(Adresse_App, "://") = 0 Then Adresse_App = "https://" & Adresse_App
Do While Right$(Adresse_App, 1) = "/"
   Adresse_App = Left$(Adresse_App, Len(Adresse_App) - 1)
Loop

End Function
