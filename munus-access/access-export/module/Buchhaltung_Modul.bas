Option Compare Database
Option Explicit





'---------------------------------------------------------------------------------------
' Prozedur       : Aufruf_Finanzmenü
' Autor          : Stefan
' Datum          : 30.08.2016
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Sub Aufruf_Finanzmenü()




'Datengrundlagen für die einzelnen Reiter erzeugen
On Error GoTo sprFehler


If SPRecordsource("Prod_Aufruf_Buchungskategorien", "", TempVars("VER_ID").Value, 1, Format(Date, "yyyy") & "0101", Format(Date, "yyyy") & "1231") = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_Buchungskonten", "", TempVars("VER_ID").Value, Format(Date, "yyyy") & "0101", Format(Date, "yyyy") & "1231") = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_Buchungsschlagworte", "_FM", 2) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_Konten", "_BKL", 0, 1) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_Umsätze", "", 0, 0, 1) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_Umsätze", "_FK", 0, 0, 5) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_Umsätze", "_FKL", 0, 0, 4, "", AktJahrVon, AktJahrBis) = "" Then GoTo sprFehler


'Jetzt das Finanzmenü öffnen
DoCmd.OpenForm "Finanzmenü", acNormal, , , acFormEdit, acWindowNormal

'Jetzt noch die Filter einstellen
Forms("Finanzmenü").Unterformular_Buchungskonten.Form.Filter = "BK_inaktuell=0"
Forms("Finanzmenü").Unterformular_Buchungskonten.Form.FilterOn = True
Forms("Finanzmenü").Unterformular_Buchungskonten.Form.OrderBy = "BUK_Nummer, BK_Nummer"
Forms("Finanzmenü").Unterformular_Buchungskonten.Form.OrderByOn = True

Forms("Finanzmenü").Unterformular_Buchungskategorien.Form.Filter = "BUK_inaktuell=0"
Forms("Finanzmenü").Unterformular_Buchungskategorien.Form.FilterOn = True
Forms("Finanzmenü").Unterformular_Buchungskategorien.Form.OrderBy = "BUK_Nummer"
Forms("Finanzmenü").Unterformular_Buchungskategorien.Form.OrderByOn = True

Forms("Finanzmenü").Unterformular_Buchungsschlagworte.Form.Filter = "BUS_inaktuell=0"
Forms("Finanzmenü").Unterformular_Buchungsschlagworte.Form.FilterOn = True
Forms("Finanzmenü").Unterformular_Buchungsschlagworte.Form.OrderBy = "BUS_Titel"
Forms("Finanzmenü").Unterformular_Buchungsschlagworte.Form.OrderByOn = True


Forms("Finanzmenü").Unterformular_Finanzkonten.Form.Filter = "Ums_Kontonummer='" & Forms("Finanzmenü").Unterformular_Finanzkonten.Form.Finanzkonten_Unterformular_Auswahl.Form.Finanzkontenauswahl.Value & "'"
Forms("Finanzmenü").Unterformular_Finanzkonten.Form.FilterOn = True


'Buttons ein- oder ausblenden
Forms("Finanzmenü").Jahr_abschließen_Bez.visible = TempVars("Benutzer_Berechtigungen_setzen").Value
Forms("Finanzmenü").Jahr_abschließen.visible = TempVars("Benutzer_Berechtigungen_setzen").Value
Forms("Finanzmenü").Button_Buchungsjahr_abschließen.visible = TempVars("Benutzer_Berechtigungen_setzen").Value




On Error GoTo 0
Exit Sub



sprFehler:

If Fehler_Entwickler() = True Then Stop: Resume
   
Call Fehler("Buchhaltung_Modul", "Aufruf_Finanzmenü", 0, Err.Description)

End Sub



'---------------------------------------------------------------------------------------
' Prozedur       : Aufruf_Finanzen_QS
' Autor          : Stefan
' Datum          : 10.10.2016
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Sub Aufruf_Finanzen_QS()

Dim intKto_ID As Long

On Error GoTo sprFehler


'Liste der Finanzkonten generieren
If SPRecordsource("Prod_Aufruf_Umsätze", "_FKQS", 0, 0, 5) = "" Then GoTo sprFehler
intKto_ID = CIntNull(DLookup("Kto_ID", "ptProd_Aufruf_Umsätze_FKQS"))


'Datengrundlagen für die einzelnen Reiter erzeugen
If SPRecordsource("Prod_Aufruf_Buchungskategorien", "_OFZ", TempVars("VER_ID").Value, 3, Format(Date, "yyyy") & "0101", Format(Date, "yyyy") & "1231") = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_Buchungen", "_SPP", 96, Null, Null, Null, Format(Date, "yyyy") - 1 & "0101", Format(Date, "yyyy") & "1231") = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_Buchungen", "_UMS", 97, Null, Null) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_Buchungen", "_BF", 98, Null, Null) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_Buchungen", "_QS", 99, Null, Null) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_Umsätze", "_QS", Null, Null, 98, Null, Null, Null, Null, intKto_ID) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_Konten", "_QS", Null, 99) = "" Then GoTo sprFehler




'Jetzt das Finanzmenü öffnen
DoCmd.OpenForm "Finanzen QS", acNormal, , , acFormEdit, acWindowNormal

Forms("Finanzen QS").Unterformular_Buchungen_QS.Form.Filter = "BU_ID>0"
Forms("Finanzen QS").Unterformular_Buchungen_QS.Form.FilterOn = True
Forms("Finanzen QS").Unterformular_Buchungen_QS.Form.OrderBy = "BU_ID"
Forms("Finanzen QS").Unterformular_Buchungen_QS.Form.OrderByOn = True

Forms("Finanzen QS").Unterformular_Freizeiten_QS.Form.Filter = "FZ_ID>0"
Forms("Finanzen QS").Unterformular_Freizeiten_QS.Form.FilterOn = True
Forms("Finanzen QS").Unterformular_Freizeiten_QS.Form.OrderBy = "FZ_ID"
Forms("Finanzen QS").Unterformular_Freizeiten_QS.Form.OrderByOn = True

Forms("Finanzen QS").Unterformular_Beleg_fehlt.Form.Filter = "BU_ID>0"
Forms("Finanzen QS").Unterformular_Beleg_fehlt.Form.FilterOn = True
Forms("Finanzen QS").Unterformular_Beleg_fehlt.Form.OrderBy = "BU_ID"
Forms("Finanzen QS").Unterformular_Beleg_fehlt.Form.OrderByOn = True

Forms("Finanzen QS").Unterformular_Spender_fehlt.Form.Filter = "BU_ID>0"
Forms("Finanzen QS").Unterformular_Spender_fehlt.Form.FilterOn = True
Forms("Finanzen QS").Unterformular_Spender_fehlt.Form.OrderBy = "BU_ID"
Forms("Finanzen QS").Unterformular_Spender_fehlt.Form.OrderByOn = True

Forms("Finanzen QS").Unterformular_doppelte_Umsätze.Form.Filter = "Ums_ID>0"
Forms("Finanzen QS").Unterformular_doppelte_Umsätze.Form.FilterOn = True
Forms("Finanzen QS").Unterformular_doppelte_Umsätze.Form.OrderBy = "Ums_Buchungsdatum DESC, Ums_Betrag, Ums_Verwendungszweck, Ums_ID"
Forms("Finanzen QS").Unterformular_doppelte_Umsätze.Form.OrderByOn = True

Forms("Finanzen QS").Unterformular_Konten_ohne_Salden.Form.Filter = "Kto_ID>0"
Forms("Finanzen QS").Unterformular_Konten_ohne_Salden.Form.FilterOn = True






On Error GoTo 0
Exit Sub



sprFehler:

If Fehler_Entwickler() = True Then Stop: Resume
   
Call Fehler("Buchhaltung_Modul", "Aufruf_Finanzen_QS", 0, Err.Description)

End Sub




'---------------------------------------------------------------------------------------
' Prozedur       : Einzelbuchung_aufrufen
' Autor          : Stefan
' Datum          : 28.09.2016
' Beschreibung   : Ruft eine Einzelbuchung im Finanzmenü auf
'---------------------------------------------------------------------------------------
'
Public Sub Einzelbuchung_aufrufen(intBU_ID As Long, intHerkunftsart As Integer, Optional intBU_Betrag As Variant = Null)

On Error GoTo sprFehler


Dim intAusgabe As Variant
Dim intEinnahme As Variant
Dim bBuchung_gesperrt As Boolean

Dim rst As DAO.Recordset




If IsNull(intBU_Betrag) = False And intBU_Betrag > 0 Then intEinnahme = 100
If IsNull(intBU_Betrag) = False And intBU_Betrag < 0 Then intAusgabe = 100



'Jetzt prüfen, ob das Finanzmenü geöffnet ist - falls nicht, dann jetzt öffnen - ansonsten Fokus auf Formular setzen
If isloaded("Finanzmenü") = False Then
   Call Aufruf_Finanzmenü
   Else
   Forms("Finanzmenü").SetFocus
   End If
   


'Die Datengrundlage für das Unterformular laden
If SPRecordsource("Prod_Aufruf_Buchung_Buchungskonto", "", intBU_ID) = "" Then GoTo sprFehler

'Jetzt den Recordset laden, in dem die Eckdaten zur Buchung enthalten sind
Set rst = SPRecordset("Prod_Aufruf_Buchung", 1, intBU_ID, 2)

'Das Formular einstellen
Forms("Finanzmenü").Unterformular_Buchungen.SourceObject = "Buchung Einfachtreffer"

'Die Felder des Formulars mit Daten befüllen lassen
If Formular_füllen(Forms("Finanzmenü").Unterformular_Buchungen.Form, "Prod_Aufruf_Buchung", intBU_ID) = False Then Exit Sub

'Ggf. noch die Felder sperren lassen
If rst.Fields("Aufrufart").Value = 0 Then
   If Formular_Felder_sperren(Forms("Finanzmenü").Unterformular_Buchungen.Form) = False Then GoTo sprFehler
   End If

'Spezialfelder für Person, Organisation oder Gemeinde ein- oder ausblenden
Call Einzelbuchung_Pers_Org_Gmd(Forms("Finanzmenü").Unterformular_Buchungen.Form)



With Forms("Finanzmenü").Unterformular_Buchungen.Form

     'Beschriftungen eintragen
     .Buchungskonto.Value = rst.Fields("BK_Titel").Value
     .BUA_Titel.Value = rst.Fields("BUA_Titel").Value
     .Person.Value = rst.Fields("Person").Value
     .Organisation.Value = rst.Fields("Org_Name").Value
     .Gemeinde.Value = rst.Fields("Gmd_Name").Value
     .Freizeit.Value = rst.Fields("Freizeit").Value
     .BUS_Titel.Value = rst.Fields("BUS_Titel").Value


     'Datenfelder und Buttons ein- oder ausblenden
     .Freizeit.visible = rst.Fields("FZ_anzeigen").Value
     .Button_Freizeit_Aufruf.visible = rst.Fields("FZ_anzeigen").Value
     .Button_Freizeit_löschen.visible = rst.Fields("FZ_anzeigen").Value
     .Button_Freizeit_auswählen.visible = False 'rst.fields("FZ_anzeigen").Value

     .Buchungskonto.visible = rst.Fields("BK_anzeigen").Value
     .Button_Buchungskonto_löschen.visible = rst.Fields("BK_anzeigen").Value
     .Button_Buchungskonto_auswählen.visible = rst.Fields("BK_anzeigen").Value

     'Angaben zum Absender einer Überweisung einblenden oder ausblenden
     If .Form.Ums_ID.Value > 0 Then
        .Button_Ums_Info.visible = True
        .Button_Kontoumsatz_löschen.visible = True
        .Ums_Auftraggeber.Value = .Ums_ID.Value & " " & SPLookup("Ums_Auftraggeber", "Umsätze", "Ums_ID=" & .Ums_ID.Value)
        .Button_Kontoumsatz_auswählen.visible = False
        Else
        .Button_Ums_Info.visible = False
        .Button_Kontoumsatz_löschen.visible = False
        .Button_Kontoumsatz_auswählen.visible = True
        End If


     'Auf gesperrte Buchungen reagieren
     If rst.Fields("BU_gesperrt").Value = -1 Then
        .Button_Kontoumsatz_löschen.visible = False
        .Button_Kontoumsatz_auswählen.visible = False
        .Button_Buchungskonto_löschen.visible = False
        .Button_Buchungskonto_auswählen.visible = False
        .Button_Buchungsart_löschen.visible = False
        .Button_Buchungsart_auswählen.visible = False
        .Button_Person_löschen.visible = False
        .Button_Person_auswählen.visible = False
        .Button_Organisation_löschen.visible = False
        .Button_Organisation_auswählen.visible = False
        .Button_Gemeinde_löschen.visible = False
        .Button_Gemeinde_auswählen.visible = False
        .Button_Freizeit_löschen.visible = False
        .Button_Freizeit_auswählen.visible = False
        .Button_Buchungsschlagwort_löschen.visible = False
        .Button_Buchungsschlagwort_auswählen.visible = False
        .Button_Löschen.visible = False
        bBuchung_gesperrt = True
        Call Erfolgsmeldung(2, "Die aufgerufene Buchung ist gesperrt (z.B. aufgrund eines gesperrten Buchungsjahres). Sie kann daher nicht bearbeitet werden!", 1, True, False)
        End If


     End With



Set rst = Nothing


'Die Herkunftsart des Formulars bestimmen
Forms("Finanzmenü").Unterformular_Buchungen.Form.Herkunftsart.Value = intHerkunftsart

'Den Reiter mit den Buchungen einblenden und Fokus darauf setzen
Forms("Finanzmenü").Reiter_Buchungen.visible = True
Forms("Finanzmenü").Reiter_Buchungen.SetFocus


'Anhand der Herkunftsart ggf. Unterformular anpassen
Select Case intHerkunftsart
           
       'Die Buchung hat den Ursprung im Personenmenü, Freizeitmenü, Gemeindemenü oder Organisationsmenü
       Case Is = 4, 5, 8, 17
            If SPRecordsource("Prod_Aufruf_Buchungsart", "", intBU_ID, 4, intAusgabe, intEinnahme) = "" Then GoTo sprFehler
            Forms("Finanzmenü").Unterformular_Buchungen.Form.Unterformular_Buchungskonten.SourceObject = "Buchung Einfachtreffer BUA"
                       
       'Die Buchung hat den Ursprung aus der Buchungsliste der Umsätze im Finanzmenü // aus dem Barkassen-Menü
       Case Is = 160, 180
            If SPRecordsource("Prod_Aufruf_Buchung_Buchungskonto", "", intBU_ID) = "" Then GoTo sprFehler
            Forms("Finanzmenü").Unterformular_Buchungen.Form.Unterformular_Buchungskonten.SourceObject = "Buchung Einfachtreffer BK"
            Forms("Finanzmenü").Unterformular_Buchungen.Form.Unterformular_Buchungskonten.SetFocus
            Forms("Finanzmenü").Unterformular_Buchungen.Form.Unterformular_Buchungskonten.Form.Filter_BUK_Nummer.SetFocus
            Exit Sub
           
       'Die Buchung hat den Ursprung aus der Buchungsliste der Umsätze im Finanzmenü - es handelt sich um Freizeitkosten
       Case Is = 1601, 1611
            If SPRecordsource("Prod_Aufruf_Buchungsart", "", intBU_ID, 6, intAusgabe, intEinnahme) = "" Then GoTo sprFehler
            Forms("Finanzmenü").Unterformular_Buchungen.Form.Unterformular_Buchungskonten.SourceObject = "Buchung Einfachtreffer BUA"
            Forms("Finanzmenü").Unterformular_Buchungen.Form.BU_Text.SetFocus
            Exit Sub
           
       'Die Buchung hat den Ursprung aus einem Einzelumsatz
       Case Is = 161
            If SPRecordsource("Prod_Aufruf_Buchung_Buchungskonto", "", intBU_ID) = "" Then GoTo sprFehler
            Forms("Finanzmenü").Unterformular_Buchungen.Form.Unterformular_Buchungskonten.SourceObject = "Buchung Einfachtreffer BK"
            Forms("Finanzmenü").Unterformular_Buchungen.Form.Unterformular_Buchungskonten.SetFocus
            Forms("Finanzmenü").Unterformular_Buchungen.Form.Unterformular_Buchungskonten.Form.Filter_BUK_Nummer.SetFocus
            Exit Sub
           
       'Die Buchung hat den Ursprung aus der Buchungsliste im Buchhaltungsmenü
       Case Is = 162
            If SPRecordsource("Prod_Aufruf_Buchung_Buchungskonto", "", intBU_ID) = "" Then GoTo sprFehler
            Forms("Finanzmenü").Unterformular_Buchungen.Form.Unterformular_Buchungskonten.SourceObject = "Buchung Einfachtreffer BK"
           
       
       'Die Buchung stammt aus einem anderen Reiter Buchungskonten
       Case Is = 163
            If SPRecordsource("Prod_Aufruf_Buchungsart", "", intBU_ID, 5, intAusgabe, intEinnahme) = "" Then GoTo sprFehler
            Forms("Finanzmenü").Unterformular_Buchungen.Form.Unterformular_Buchungskonten.SourceObject = "Buchung Einfachtreffer BUA"
             
             
       'Die Buchung stammt aus einem anderen Reiter des Finanzmenüs
       Case 161, 164, 165
            If SPRecordsource("Prod_Aufruf_Buchung_Buchungskonto", "", intBU_ID) = "" Then GoTo sprFehler
            Forms("Finanzmenü").Unterformular_Buchungen.Form.Unterformular_Buchungskonten.SourceObject = "Buchung Einfachtreffer BK"
       
       
       'Die Buchung stammt aus einem Reiter aus dem QS-Menü
       Case 170 To 179
            If SPRecordsource("Prod_Aufruf_Buchung_Buchungskonto", "", intBU_ID) = "" Then GoTo sprFehler
            Forms("Finanzmenü").Unterformular_Buchungen.Form.Unterformular_Buchungskonten.SourceObject = "Buchung Einfachtreffer BK"
       
       
       'Die Buchung hat den Ursprung aus der Buchungsliste der Umsätze im Barkassen-Menü - es handelt sich um Freizeitkosten
       Case Is = 1801
            If SPRecordsource("Prod_Aufruf_Buchungsart", "", intBU_ID, 6, intAusgabe, intEinnahme) = "" Then GoTo sprFehler
            Forms("Finanzmenü").Unterformular_Buchungen.Form.Unterformular_Buchungskonten.SourceObject = "Buchung Einfachtreffer BUA"
            Forms("Finanzmenü").Unterformular_Buchungen.Form.BU_Text.SetFocus
            Exit Sub
       
       
       Case Else
            Forms("Finanzmenü").Reiter_Kontoumsätze.SetFocus
            Forms("Finanzmenü").Reiter_Buchungen.visible = False
            Call Erfolgsmeldung(2, "Fehler beim Aufruf der Einzelbuchung!", 2, True, False)
            
       End Select
   
   
   
'Jetzt zum nächsten zu befüllenden Feld springen
Call Buchung_Einfachtreffer_Feldautomatik(0)
 
 
'Hinweisfenster für gesperrte Buchungen
If bBuchung_gesperrt = True Then
   Forms("Finanzmenü").Unterformular_Buchungen.Form.Unterformular_Buchungskonten.SourceObject = "Buchung gesperrt"
   End If






On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Buchhaltung_Modul", "Einzelbuchung_aufrufen", 0, Err.Description)


End Sub



'---------------------------------------------------------------------------------------
' Prozedur       : Einzelbuchung_Pers_Org_Gmd
' Autor          : Stefan
' Datum          : 11.02.2019
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Public Sub Einzelbuchung_Pers_Org_Gmd(oForm As Access.Form)

On Error GoTo sprFehler

Dim bPerson As Boolean
Dim bOrganisation As Boolean
Dim bGemeinde As Boolean


If oForm.Pers_ID.Value > 0 Then bPerson = True
If oForm.Org_ID.Value > 0 Then bOrganisation = True
If oForm.Gmd_ID.Value > 0 Then bGemeinde = True

If bPerson = False And bOrganisation = False And bGemeinde = False Then
   bPerson = True
   bOrganisation = True
   bGemeinde = True
   End If


'Formularfelder ein- oder ausblenden
oForm.Person.visible = bPerson
oForm.Person.visible = bPerson
oForm.Button_Person_Aufruf.visible = bPerson
oForm.Button_Person_löschen.visible = bPerson
oForm.Button_Person_auswählen.visible = bPerson
oForm.Organisation_Bez.visible = bOrganisation
oForm.Organisation.visible = bOrganisation
oForm.Button_Organisation_Aufruf.visible = bOrganisation
oForm.Button_Organisation_löschen.visible = bOrganisation
oForm.Button_Organisation_auswählen.visible = bOrganisation
oForm.Gemeinde_Bez.visible = bGemeinde
oForm.Gemeinde.visible = bGemeinde
oForm.Button_Gemeinde_Aufruf.visible = bGemeinde
oForm.Button_Gemeinde_löschen.visible = bGemeinde
oForm.Button_Gemeinde_auswählen.visible = bGemeinde
   

On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Buchhaltung_Modul", "Einzelbuchung_Pers_Org_Gmd", 0, Err.Description)


End Sub




'---------------------------------------------------------------------------------------
' Prozedur       : Einzelbuchung_aufrufen_PersFZ
' Autor          : Stefan
' Datum          : 29.10.2016
' Beschreibung   : Ruft die Einzelbuchung im Anmeldung-Menü auf
'---------------------------------------------------------------------------------------
'
Public Sub Einzelbuchung_aufrufen_PersFZ(intBU_ID As Long, intHerkunftsart As Integer, Optional intBuchungsart As Integer = 1)

On Error GoTo sprFehler


'Buchungsarten generieren
If SPRecordsource("Prod_Aufruf_Buchungsart", "", Forms("Anmeldung Menü").PersFZ_ID.Value, intBuchungsart, Null, Null, intBU_ID) = "" Then GoTo sprFehler


'Formular einstellen
Forms("Anmeldung Menü").Unterformular_Buchhaltung.SourceObject = "PersFZ Buchung"

'Die Felder des Formulars mit Daten befüllen lassen
If Formular_füllen(Forms("Anmeldung Menü").Unterformular_Buchhaltung.Form, "Prod_Aufruf_Buchung", intBU_ID) = False Then Exit Sub

'Den berechneten Wert der offenen Restzahlung einfügen - zuletzt geändert am: 31.03.2018
Forms("Anmeldung Menü").Unterformular_Buchhaltung.Form.Offene_Restzahlung.Value = SPAktionsabfrage_dbl("Prod_Dlookup_Offene_Restzahlung", 1, Forms("Anmeldung Menü").PersFZ_ID.Value, 1, Null)


'Das Feld mit der Buchungsart vorbefüllen
If Forms("Anmeldung Menü").Unterformular_Buchhaltung.Form.BUA_ID.Value > 0 Then
   
   Forms("Anmeldung Menü").Unterformular_Buchhaltung.Form.BUA_Titel.Value = DLookup("BUA_Titel", "ptProd_Aufruf_Buchungsart", "BUA_ID=" & Forms("Anmeldung Menü").Unterformular_Buchhaltung.Form.BUA_ID.Value)

   If DCount("BUA_ID", "ptProd_Aufruf_Buchungsart", "BUA_ID=" & Forms("Anmeldung Menü").Unterformular_Buchhaltung.Form.BUA_ID.Value) > 0 Then
      Forms("Anmeldung Menü").Unterformular_Buchhaltung.Form.BU_Text.visible = Not (DLookup("BUA_Titelübernahme", "ptProd_Aufruf_Buchungsart", "BUA_ID=" & Forms("Anmeldung Menü").Unterformular_Buchhaltung.Form.BUA_ID.Value))
      End If
      
   End If


'Den Button mit den Umsätzen anzeigen oder ausblenden
Forms("Anmeldung Menü").Unterformular_Buchhaltung.Form.Button_Ums_Info.visible = (CIntNull(Forms("Anmeldung Menü").Unterformular_Buchhaltung.Form.Ums_ID.Value) > 0)

'Die Herkunftsart festlegen
Forms("Anmeldung Menü").Unterformular_Buchhaltung.Form.Herkunftsart.Value = intHerkunftsart

'Anhand der Buchungsarten Filterungen vornehmen
Select Case Forms("Anmeldung Menü").Unterformular_Buchhaltung.Form.BUA_ID.Value
       
       Case Is = 13, 111, 113
            Forms("Anmeldung Menü").Unterformular_Buchhaltung.Form.Unterformular_Buchungsart.Form.Filter = "BUA_ID<>53"
            Forms("Anmeldung Menü").Unterformular_Buchhaltung.Form.Unterformular_Buchungsart.Form.FilterOn = True
       
       Case Is = 53
            Forms("Anmeldung Menü").Unterformular_Buchhaltung.Form.Unterformular_Buchungsart.Form.Filter = "BUA_ID=53"
            Forms("Anmeldung Menü").Unterformular_Buchhaltung.Form.Unterformular_Buchungsart.Form.FilterOn = True
       
       
       End Select



On Error GoTo 0
Exit Sub



sprFehler:

If Fehler_Entwickler() = True Then Stop: Resume
   
Call Fehler("Buchhaltung_Modul", "Einzelbuchung_aufrufen_PersFZ", 0, Err.Description)
End Sub



'---------------------------------------------------------------------------------------
' Prozedur       : Offene_Restzahlung_ohne_Buchung
' Autor          : Stefan
' Datum          : 31.03.2018
' Beschreibung   : Berechnet die offene Restzahlung einer Freizeitanmeldung ohne eine bestimmte Buchung
'---------------------------------------------------------------------------------------
'
Function Offene_Restzahlung_ohne_Buchung(intPersFZ_ID As Long, intBU_ID As Long, intBUA_ID As Integer, intBU_Betrag As Double) As Double
On Error GoTo sprFehler



Dim intBerechnung As Double


'Die offene Restzahlung ohne die aufgerufene Buchung berechnen - zuletzt geändert am: 31.03.2018
intBerechnung = SPAktionsabfrage_dbl("Prod_Dlookup_Offene_Restzahlung", 1, intPersFZ_ID, 2, intBU_ID)


'Anhand der Buchungsart das Endergebnis berechnen
Select Case intBUA_ID
       
       Case Is = 0
            Offene_Restzahlung_ohne_Buchung = intBerechnung
       
       Case Is = 11, 13, 111, 113
            Offene_Restzahlung_ohne_Buchung = intBerechnung - intBU_Betrag
            
       Case Else
            Offene_Restzahlung_ohne_Buchung = intBerechnung + intBU_Betrag
       
       End Select



Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Buchhaltung_Modul", "Offene_Restzahlung_ohne_Buchung")
Offene_Restzahlung_ohne_Buchung = 0


End Function




'---------------------------------------------------------------------------------------
' Prozedur       : Buchung_neu
' Autor          : Stefan
' Datum          : 05.10.2016
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Function Buchung_neu() As Long

Dim intHerkunftsart As Integer
Dim intBK_ID As Integer
Dim intBU_ID As Long



On Error GoTo sprFehler


'Variable zurücksetzen
intBK_ID = 0



'Zuerst prüfen, ob noch eine vorherige Einzelbuchung offen ist
If Forms("Finanzmenü").Unterformular_Buchungen.SourceObject = "Buchung Einfachtreffer" And Forms("Finanzmenü").Reiter_Buchungen.visible = True Then
   Call Erfolgsmeldung(2, "Bitte schließen Sie erst die aktuell noch geöffnete Buchung, bevor Sie eine neue Buchung erstellen!", 1, True, False)
   Forms("Finanzmenü").Reiter_Buchungen.SetFocus
   Exit Function
   End If


'Den aktiven Reiter übernehmen
intHerkunftsart = 160 + Forms("Finanzmenü").Finanzmenü_Register.Value


'Ggf. die ID eines geöffneten Buchungskontos übernehmen
Select Case intHerkunftsart
       
       Case Is = 162
            If Forms("Finanzmenü").Unterformular_Buchungen.SourceObject = "Buchungen Mehrfachtreffer" Then
               On Error Resume Next
               intBK_ID = CInt(Forms("Finanzmenü").Unterformular_Buchungen.Form.BK_ID.Value)
               End If
            
       End Select



On Error GoTo sprFehler


'Erst einmal die Buchung anlegen - zuletzt geändert am: 24.01.2020
intBU_ID = SPAktionsabfrage("Prod_Insert_Buchung", 1, intBK_ID, Null, Null, Null, _
                            Null, Null, Null, Null, Null, Null, Null, Format(Date, "YYYYMMDD"), 0, "", "", "", TempVars("Benutzer_ID").Value, 1)

'Zur Sicherheit prüfen, ob die Buchung richtig angelegt wurde
If intBU_ID = 0 Then GoTo sprFehler

'Buchungs-ID zurückgeben
Buchung_neu = intBU_ID


On Error GoTo 0
Exit Function


sprFehler:

Buchung_neu = 0

If Fehler_Entwickler() = True Then Stop: Resume
   
Call Fehler("Buchhaltung_Modul", "Buchung_neu", 0, Err.Description)


End Function



'---------------------------------------------------------------------------------------
' Prozedur        : Buchung_löschen
' Autor           : Stefan
' Datum           : 05.10.2016
' Letzte Änderung : 08.10.2021
' Beschreibung    :
'---------------------------------------------------------------------------------------
'
Function Buchung_löschen(intBU_ID As Long, bSicherheitsabfrage As Boolean, intErfolgsmeldung As Integer) As Integer


On Error GoTo sprFehler





'Zur Sicherheit noch einmal nachfragen, falls dies gewünscht ist
If bSicherheitsabfrage = True Then
   
   Select Case Meldung("Soll die ausgewählte Buchung tatsächlich gelöscht werden?", _
                      vbYesNo + vbQuestion, "Sicherheitsabfrage vor Datenlöschung")
                   
          Case vbNo
               GoTo sprAusstieg

          End Select
   End If



'Jetzt die Buchung löschen
Select Case SPAktionsabfrage("Prod_Delete_Buchung", 1, intBU_ID, TempVars("Benutzer_ID").Value)
        
       Case Is = 0
            Call Erfolgsmeldung(2, "Fehler beim Löschen der Buchung!", 2, True, False)
       
       Case Is = -1
            Call Erfolgsmeldung(2, "Die Buchung hat ein Datum in einem gesperrten Buchungsjahr und kann daher nicht gelöscht werden!", 2, True, False)
       
       Case Else
            Call Erfolgsmeldung(intErfolgsmeldung, "Die Buchung wurde erfolgreich gelöscht!", 0, True, False)
       
       End Select




sprAusstieg:

Buchung_löschen = 1

On Error GoTo 0
Exit Function



sprFehler:

Buchung_löschen = 0

If Fehler_Entwickler() = True Then Stop: Resume
   
Call Fehler("Buchhaltung_Modul", "Buchung_löschen", 0, Err.Description)

End Function


'---------------------------------------------------------------------------------------
' Prozedur       : Buchung_aktualisieren
' Autor          : Stefan
' Datum          : 09.04.2018
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Function Buchung_aktualisieren(oFormular As Form) As Boolean


On Error GoTo sprFehler



'Prüfen, ob etwas geändert wurde, falls ja, dann die Änderungen zurückschreiben
If oFormular.Datenänderung.Value = True Then
  
   'Code zuletzt geändert am: 24.01.2020
   If SPAktionsabfrage("Prod_Update_Buchung", 1, oFormular.BU_ID.Value, CIntOderNull(oFormular.BK_ID.Value), CIntOderNull(oFormular.FZ_ID.Value), CIntOderNull(oFormular.PersFZ_ID.Value), CIntOderNull(oFormular.Pers_ID.Value), _
                       CIntOderNull(oFormular.Gmd_ID.Value), Null, Null, CIntOderNull(oFormular.Org_ID.Value), CIntOderNull(oFormular.Res_ID.Value), CIntOderNull(oFormular.BUA_ID.Value), CIntOderNull(oFormular.Ums_ID.Value), _
                       CIntOderNull(oFormular.BUS_ID.Value), SQLDatum(oFormular.BU_Datum.Value), _
                       oFormular.BU_Betrag.Value, CNullString(oFormular.BU_Text.Value), CNullString(oFormular.BU_Belegnummer.Value), CInt(oFormular.BU_Beleg_fehlt.Value), _
                       CNullString(oFormular.BU_Zusatztext.Value), CInt(oFormular.BU_gesperrt.Value), TempVars("Benutzer_ID").Value, 2) = 0 Then
      Call Erfolgsmeldung(2, "Fehler beim Updaten der Buchung!", 3, True, False)
      Buchung_aktualisieren = False
      Exit Function
      End If
   
   End If



Buchung_aktualisieren = True


On Error GoTo 0
Exit Function

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Buchhaltung_Modul", "Buchung_aktualisieren", 0, Err.Description)


End Function


'------------------------------------------------------------------------------------------
' Prozedur        : Buchung_Prüfung_vor_Änderung
' Autor           : Stefan
' Datum           : 16.12.2019
' Letzte Änderung : 16.12.2019
' Beschreibung    :
'------------------------------------------------------------------------------------------
'
Public Function Buchung_Prüfung_vor_Änderung(intBU_ID As Long, intBUA_ID As Integer, intAufrufart As Integer, Optional intPersFZ_ID As Long = 0) As Integer

On Error GoTo sprFehler


Dim intRes_ID As Long




'Sonderbehandlung, falls die Buchungsart -1 ist (= Zusammenfassung)
If intBUA_ID = -1 Then
                   
   'Das Anmeldemenü aufrufen, falls eine gültige ID vorhanden ist
   If intPersFZ_ID > 0 Then
      Call Aufruf_Anmeldemenü(intPersFZ_ID, 1)
      Forms("Anmeldung Menü").Reiter_Buchhaltung.SetFocus
      Buchung_Prüfung_vor_Änderung = -1
      Exit Function
      Else
      Call Erfolgsmeldung(2, "Die Teilnehmergebühren werden automatisch zu einer Buchung zusammengefasst und können nicht geändert oder gelöscht werden!", 2, True, False)
      Buchung_Prüfung_vor_Änderung = -1
      Exit Function
      End If
                   
   End If




'Es handelt sich um eine Buchung einer Anmeldung - diese soll geändert werden
If intAufrufart = 1 Then

   'Anhand der Buchungsarten Ausschlüsse festlegen
   Select Case intBUA_ID
          
          Case Is = 51
               Call Erfolgsmeldung(2, "Die Teilnehmergebühren werden automatisch generiert und können nicht geändert werden!", 2, True, False)
               Buchung_Prüfung_vor_Änderung = -1
               Exit Function
                            
          Case Is = 153
               Call Erfolgsmeldung(2, "Der Frühbucherrabatt wird automatisch generiert und kann nicht geändert werden!", 2, True, False)
               Buchung_Prüfung_vor_Änderung = -1
               Exit Function

          Case Else

            
          End Select


   End If



'Es handelt sich um eine Buchung einer Anmeldung - diese soll gelöscht werden
If intAufrufart = 2 Then

   'Anhand der Buchungsarten Ausschlüsse festlegen
   Select Case intBUA_ID

          Case Is = -1
               Call Erfolgsmeldung(2, "Der angezeigte Wert ist eine Gesamtsumme - diese kann nicht gelöscht werden!", 2, True, False)
               Buchung_Prüfung_vor_Änderung = -1
               Exit Function

          Case Is = 51, 54
               Call Erfolgsmeldung(2, "Die Teilnehmergebühren werden automatisch generiert und können nicht gelöscht werden!", 2, True, False)
               Buchung_Prüfung_vor_Änderung = -1
               Exit Function
            
       'Bei Zusatzkosten prüfen, ob es sich um Kosten einer gebuchten Auswahlmöglichkeit einer Freizeitoption handelt
       Case Is = 52, 55
            intRes_ID = CIntNull(SPLookup("Res_ID", "Buchungen", "BU_ID=" & intBU_ID))
            If intRes_ID > 0 Then Call Erfolgsmeldung(2, "Hinweis: die Buchung steht im Zusammenhang mit einer gebuchten Auswahlmöglichkeit einer Freizeitoption! " & _
                                                      "Die Auswahlmöglichkeit wird NICHT automatisch mit der Buchung gelöscht!", 1, True, False)
            
       Case Is = 53
            Call Erfolgsmeldung(2, "Die Stornogebühren werden automatisch generiert und können nicht gelöscht  werden! " & _
                                   "Die Höhe kann jedoch über 'ändern' angepasst werden", 2, True, False)
               Buchung_Prüfung_vor_Änderung = -1
               Exit Function
            
            
'       Case Is = 153
'            Call Erfolgsmeldung(2, "Der Frühbucherrabatt wird automatisch generiert und kann nicht geändert werden!", 2, True, False)
'            Exit Sub
            
            
       Case Else

            
       End Select


   
   End If





Buchung_Prüfung_vor_Änderung = 1



On Error GoTo 0
Exit Function

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Buchhaltung_Modul", "Buchung_Prüfung_vor_Änderung", 0, Err.Description)


End Function



'------------------------------------------------------------------------------------------
' Prozedur        : Finanzmenü_aktualisieren
' Autor           : Stefan
' Datum           : 05.10.2016
' Letzte Änderung : 06.03.2020
' Beschreibung    :
'------------------------------------------------------------------------------------------
'
Sub Finanzmenü_aktualisieren()
On Error GoTo sprFehler


If isloaded("Finanzmenü") = True Then
   If Forms("Finanzmenü").Unterformular_Buchungen.SourceObject = "Buchungen Mehrfachtreffer" Then
      Forms("Finanzmenü").Unterformular_Buchungen.Form.Filter = Forms("Finanzmenü").Unterformular_Buchungen.Form.Filter
      End If
   
   Forms("Finanzmenü").Unterformular_Kontoumsätze.Form.Filter = Forms("Finanzmenü").Unterformular_Kontoumsätze.Form.Filter
   Forms("Finanzmenü").Unterformular_Buchungskonten.Form.Filter = Forms("Finanzmenü").Unterformular_Buchungskonten.Form.Filter
   Forms("Finanzmenü").Unterformular_Buchungskategorien.Form.Filter = Forms("Finanzmenü").Unterformular_Buchungskategorien.Form.Filter
   End If

If isloaded("Finanzen QS") = True Then
   Forms("Finanzen QS").Unterformular_Buchungen_QS.Form.Filter = Forms("Finanzen QS").Unterformular_Buchungen_QS.Form.Filter
   Forms("Finanzen QS").Unterformular_Freizeiten_QS.Form.Filter = Forms("Finanzen QS").Unterformular_Freizeiten_QS.Form.Filter
   Forms("Finanzen QS").Unterformular_Beleg_fehlt.Form.Filter = Forms("Finanzen QS").Unterformular_Beleg_fehlt.Form.Filter
   Forms("Finanzen QS").Unterformular_Spender_fehlt.Form.Filter = Forms("Finanzen QS").Unterformular_Spender_fehlt.Form.Filter
   End If

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Buchhaltung_Modul", "Finanzmenü_aktualisieren")

End Sub




'---------------------------------------------------------------------------------------
' Prozedur       : Umsatzinfo_aufrufen
' Autor          : Stefan
' Datum          : 03.09.2016
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Sub Umsatzinfo_aufrufen(Ums_ID As Integer)

On Error GoTo sprFehler


If SPRecordsource("Prod_Aufruf_Umsatz", "_Info", Ums_ID, 0, 4) = "" Then GoTo sprFehler

DoCmd.OpenForm "Umsatzinfo", acNormal, , , acFormReadOnly, acWindowNormal


On Error GoTo 0
Exit Sub



sprFehler:

Call Fehler("Buchhaltung_Modul", "Umsatzinfo_aufrufen", 0, Err.Description)

End Sub


'------------------------------------------------------------------------------------------
' Prozedur        : Umsatzabarbeitung_Buchung
' Autor           : Stefan
' Datum           : 31.10.2016
' Letzte Änderung : 10.03.2020
' Beschreibung    :
'------------------------------------------------------------------------------------------
'
Public Sub Umsatzabarbeitung_Buchung(intUms_ID As Long, intUms_Betrag As Double, dUms_Buchungsdatum As Date, _
                                     strUms_Verwendungszweck As String, intAufrufart As Integer)

Dim intBU_ID As Long
Dim intBUA_ID As Integer
Dim intRestbetrag As Currency

On Error GoTo sprFehler



'Bei Ausgaben, die BUA_ID gleich setzen
If intUms_Betrag < 0 Then
   intBUA_ID = 101
   Else
   intBUA_ID = 0
   End If


'Den Restbetrag ermitteln
intRestbetrag = Umsatzbearbeitung_Restbetrag(intUms_ID, CCur(intUms_Betrag))

'Anhand des Restbetrags weitere Rückfragen stellen
Select Case intRestbetrag

       Case Is = 0
            
            Select Case Meldung("Der Umsatz war schon komplett verbucht. Soll wirklich eine zusätzliche Buchung erzeugt werden? ", _
                               vbYesNo + vbQuestion, "Umsatz bereits komplett verbucht")
                               
                   Case vbNo
                        Exit Sub
                        
                   End Select
             
       End Select



'Eine Buchung aus dem Umsatz erstellen - zuletzt geändert am: 24.01.2020
intBU_ID = SPAktionsabfrage("Prod_Insert_Buchung", 1, Null, Null, Null, Null, Null, Null, Null, Null, Null, intBUA_ID, intUms_ID, _
                            Format(dUms_Buchungsdatum, "YYYYMMDD"), _
                            intRestbetrag, strUms_Verwendungszweck, "", "", TempVars("Benutzer_ID").Value, 1)


'Zur Sicherheit prüfen, ob die Buchung richtig angelegt wurde
If intBU_ID = 0 Then GoTo sprFehler


'Jetzt noch die Buchungs-ID in den Umsatz eintragen, damit die Verbindung hergestellt ist  - zuletzt geändert am: 31.01.2020
If SPAktionsabfrage("Prod_Update_Umsatz", 1, intUms_ID, intBU_ID, , , , , , , , , , , , , , , , , , , , 1, TempVars("Benutzer_ID").Value, 1) = 0 Then GoTo sprFehler



'Jetzt die Einzelbuchung mit der entsprechenden Funktion aufrufen
Call Einzelbuchung_aufrufen(intBU_ID, intAufrufart, intUms_Betrag)



On Error GoTo 0
Exit Sub



sprFehler:

If Fehler_Entwickler() = True Then Stop: Resume
   
Call Fehler("Buchhaltung_Modul", "Umsatzabarbeitung_Buchung", 0, Err.Description)

End Sub


'------------------------------------------------------------------------------------------
' Prozedur        : Umsatzbearbeitung_Freizeitanmeldung
' Autor           : Stefan
' Datum           : 31.10.2016
' Letzte Änderung : 03.02.2020
' Beschreibung    :
'------------------------------------------------------------------------------------------
'
Public Sub Umsatzbearbeitung_Freizeitanmeldung(intUms_ID As Long, intUms_Betrag As Double, dUms_Buchungsdatum As Date, _
                                               intAufrufart As Integer, Optional intPersFZ_ID As Long = 0)

On Error GoTo sprFehler


Dim intBU_ID As Long
Dim intBUA_ID As Integer
Dim intFZ_ID As Long
Dim intRestbetrag As Currency

Dim strBU_Text As String
Dim rst As DAO.Recordset


On Error GoTo sprFehler



'Den Restbetrag bei Splitbuchungen ermitteln
intRestbetrag = Umsatzbearbeitung_Restbetrag(intUms_ID, CCur(intUms_Betrag))


'Anhand des Restbetrags weitere Rückfragen stellen
Select Case intRestbetrag

       Case Is = 0
            
            Select Case Meldung("Der Umsatz war schon komplett verbucht. Soll wirklich eine zusätzliche Buchung erzeugt werden? ", _
                               vbYesNo + vbQuestion, "Umsatz bereits komplett verbucht")
                               
                   Case vbNo
                        Exit Sub
                        
                   End Select
             
       End Select



'Jetzt die Prüfung des Betrefftextes anstoßen - hierbei manuelle Zuordnungen berücksichtigen
If SPRecordsource("Prod_Aufruf_Umsatz_Betrefftext", "", intUms_ID, intPersFZ_ID) = "" Then GoTo sprFehler


Set rst = CurrentDb().OpenRecordset("SELECT * FROM ptProd_Aufruf_Umsatz_Betrefftext")


With rst
     If Not .EOF Then
                
        Select Case .Fields("Rückgabeart").Value
               
               Case Is = 1, 2, 3
                    If .Fields("Trefferzahl").Value = 1 Then
                       If SPRecordsource("Prod_Aufruf_Anmeldung_Bezahldaten", "", .Fields("PersFZ_ID").Value, 2) = "" Then GoTo sprFehler
                       
                       intPersFZ_ID = .Fields("PersFZ_ID").Value
                       intBUA_ID = .Fields("Buchungsart").Value
                       strBU_Text = .Fields("BU_Text").Value
                      
                       'Anmeldemenü öffnen und Fokus auf Reiter Bezahlung setzen
                       If Aufruf_Anmeldemenü(intPersFZ_ID, 1) = False Then Exit Sub
                       Forms("Anmeldung Menü").Reiter_Buchhaltung.SetFocus
                         
                       'Die Freizeit-ID übernehmen
                       intFZ_ID = Forms("Anmeldung Menü").Unterformular_Freizeit.Form.FZ_ID.Value
                       
                       'Warnen, falls bei der Freizeit noch Buchungskategorien fehlen
                       If SPLookup("BUK_ID_Einnahmen", "Freizeiten", "FZ_ID=" & intFZ_ID) = 0 Or _
                          SPLookup("BUK_ID_Ausgaben", "Freizeiten", "FZ_ID=" & intFZ_ID) = 0 Then
                              
                          If TempVars("Benutzer_Hinweiston").Value = 1 Then Call Play("a", 600)
                               
                          Select Case Meldung("Bei der eingegebenen Freizeit wurden die Buchungskategorien für Einnahmen und Ausgaben noch nicht vergeben. " & _
                                             "In der EÜR werden daher verbuchte Beträge nicht korrekt berechnet / angezeigt." & vbCrLf & vbCrLf & _
                                             "Wollen Sie zur Freizeit springen um die Kategorien zu vergeben?", vbQuestion + vbYesNo, _
                                             "Fehlende Buchungskategorie")
                                  
                                 Case vbYes
                                      Call Aufruf_Freizeitmenü(intFZ_ID, 1)
                                      Exit Sub
                                  
                                 End Select
                          End If
                         
                         
                       'Jetzt die Buchung anlegen - zuletzt geändert am: 24.01.2020
                       intBU_ID = SPAktionsabfrage("Prod_Insert_Buchung", 1, Null, intFZ_ID, _
                                  Forms("Anmeldung Menü").PersFZ_ID.Value, Forms("Anmeldung Menü").Unterformular_Person.Form.Pers_ID.Value, _
                                  Null, Null, Null, Null, Null, intBUA_ID, intUms_ID, Format(dUms_Buchungsdatum, "YYYYMMDD"), intRestbetrag, _
                                  strBU_Text, "", "", TempVars("Benutzer_ID").Value, 1)

                       'Zur Sicherheit prüfen, ob die Buchung richtig angelegt wurde
                       If intBU_ID = 0 Then GoTo sprFehler

                       '(((Logfile-Eintrag bzgl. der neuen Buchung erstellen)))
                       If SPAktionsabfrage("Prod_Insert_LogPersFZ", 1, Forms("Anmeldung Menü").PersFZ_ID.Value, "Buchung für Freizeitanmeldung erstellt", 0, _
                                           "Geldeingang aus Umsatzliste übernommen", TempVars("Benutzer_ID").Value, 1) = 0 Then
                          Call Erfolgsmeldung(2, "Fehler beim Erstellen des Logfile-Eintrags!", 1, True, False)
                       End If
                          
                       'Jetzt das Formular einstellen
                       Call Einzelbuchung_aufrufen_PersFZ(intBU_ID, intAufrufart, 1)
                        
                       'Den Fokus auf das Feld "Übernehmen" setzen
                       Forms("Anmeldung Menü").Unterformular_Buchhaltung.Form.Button_Übernehmen.SetFocus
                        
                       
                       GoTo sprWeiter
                       
                       Else
                       Call Erfolgsmeldung(2, "Es wurden mehrere mögliche IDs für Treffer gefunden. Daher kann kein automatischer Aufruf des Anmeldungmenüs erfolgen!", 1, True, False)
                       
                       'Die Datensatzquelle für den Herkunftstext erstellen
                       If SPRecordsource("Prod_Aufruf_Umsätze", "_AA", intUms_ID, 0, 2) = "" Then GoTo sprFehler
                       Forms("Finanzmenü").Unterformular_Umsatzabarbeitung.SourceObject = "Umsatzabarbeitung"
                       Forms("Finanzmenü").Unterformular_Umsatzabarbeitung.Form.Filter = "Ums_ID>0"
                       Forms("Finanzmenü").Unterformular_Umsatzabarbeitung.Form.FilterOn = True
                       
                       'Die Treffer anzeigen
                       Forms("Finanzmenü").Unterformular_Treffer.SourceObject = "Finanzmenü Anmeldung Mehrfachtreffer"
                       Forms("Finanzmenü").Unterformular_Treffer.Form.RecordSource = "ptProd_Aufruf_Umsatz_Betrefftext"
                       Forms("Finanzmenü").Unterformular_Treffer.Form.Filter = "PersFZ_ID>0"
                       Forms("Finanzmenü").Unterformular_Treffer.Form.FilterOn = True
                       Forms("Finanzmenü").Reiter_Umsatzabarbeitung.visible = True
                       Forms("Finanzmenü").Reiter_Umsatzabarbeitung.SetFocus
                       
                       End If
               
               'Es wurde keinerlei möglicher Treffer gefunden - manuelle Suche anbieten
               Case Is = 4
                    Call Erfolgsmeldung(2, "Es wurde kein relevanter Treffer gefunden. Daher kann kein automatischer Aufruf des Anmeldungmenüs erfolgen!", 2, True, False)
                    
                    'Die Datensatzquelle für den Herkunftstext erstellen
                    If SPRecordsource("Prod_Aufruf_Umsätze", "_AA", intUms_ID, 0, 2) = "" Then GoTo sprFehler
                    Forms("Finanzmenü").Unterformular_Umsatzabarbeitung.SourceObject = "Umsatzabarbeitung"
                    Forms("Finanzmenü").Unterformular_Umsatzabarbeitung.Form.Filter = "Ums_ID>0"
                    Forms("Finanzmenü").Unterformular_Umsatzabarbeitung.Form.FilterOn = True

                    'Das Suchformular für die manuelle Suche öffnen
                    Forms("Finanzmenü").Unterformular_Treffer.SourceObject = "Finanzmenü Anmeldung Suche"
                    Forms("Finanzmenü").Reiter_Umsatzabarbeitung.visible = True
                    Forms("Finanzmenü").Unterformular_Treffer.Form.Herkunftsart = intAufrufart
                    Forms("Finanzmenü").Reiter_Umsatzabarbeitung.SetFocus
                    Forms("Finanzmenü").SetFocus
               
               End Select
                
        Else
        GoTo sprFehler
        End If
     End With



Exit Sub


sprWeiter:


Select Case intAufrufart

       Case 160

            'Jetzt noch den Umsatz auf erledigt buchen und das Formular erneuern - zuletzt geändert am: 31.01.2020
            If SPAktionsabfrage("Prod_Update_Umsatz", 1, intUms_ID, , , , , , , , , , , , , , , , , , , , , 1, TempVars("Benutzer_ID").Value, 1) = 0 Then
               GoTo sprFehler
               Else
               Call Erfolgsmeldung(2, Format(Time, "HH:MM") & " Uhr: der Status des Umsatzes auf bearbeitet gestellt", True, True, True)
               End If

            Forms("Finanzmenü").Unterformular_Kontoumsätze.Form.Filter = Forms("Finanzmenü").Unterformular_Kontoumsätze.Form.Filter
            Forms("Finanzmenü").Reiter_Kontoumsätze.SetFocus
            Forms("Finanzmenü").Reiter_Umsatzabarbeitung.visible = False
            
            
       Case 161
            
            'Jetzt noch den Umsatz auf erledigt buchen und das Formular erneuern - zuletzt geändert am: 31.01.2020
            If SPAktionsabfrage("Prod_Update_Umsatz", 1, intUms_ID, , , , , , , , , , , , , , , , , , , , , 1, TempVars("Benutzer_ID").Value, 1) = 0 Then
               GoTo sprFehler
               Else
               Call Erfolgsmeldung(2, Format(Time, "HH:MM") & " Uhr: der Status des Umsatzes auf bearbeitet gestellt", True, True, True)
               End If

            Forms("Finanzmenü").Unterformular_Kontoumsätze.Form.Filter = Forms("Finanzmenü").Unterformular_Kontoumsätze.Form.Filter
            Forms("Finanzmenü").Unterformular_Treffer.Form.Filter = Forms("Finanzmenü").Unterformular_Treffer.Form.Filter
            Forms("Finanzmenü").Reiter_Umsatzabarbeitung.SetFocus
       
       
       'Herkunft aus dem Barkasse-Menü
       Case 180

            'Jetzt noch den Umsatz auf erledigt buchen und das Formular erneuern - zuletzt geändert am: 31.01.2020
            If SPAktionsabfrage("Prod_Update_Umsatz", 1, intUms_ID, , , , , , , , , , , , , , , , , , , , , 1, TempVars("Benutzer_ID").Value, 1) = 0 Then
               GoTo sprFehler
               Else
               Call Erfolgsmeldung(2, Format(Time, "HH:MM") & " Uhr: der Status des Umsatzes auf bearbeitet gestellt", True, True, True)
               End If
               
            Forms("Barkasse Menü").Unterformular_Umsätze.Form.Filter = Forms("Barkasse Menü").Unterformular_Umsätze.Form.Filter
            
       
       End Select



On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Buchhaltung_Modul", "Umsatzbearbeitung_Freizeitanmeldung", 0, Err.Description)


End Sub






'---------------------------------------------------------------------------------------
' Prozedur       : Umsatzbearbeitung_Freizeitkosten
' Autor          : Stefan
' Datum          : 31.10.2016
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Public Sub Umsatzbearbeitung_Freizeitkosten(intUms_ID As Long, intUms_Betrag As Double, dUms_Buchungsdatum As Date, _
                                            strUms_Verwendungszweck As String, XXX_löschen_XXX As String, intAufrufart As Integer, _
                                            Optional intFZ_ID As Long = 0)

Dim strFZ_ID As String
Dim intBU_ID As Long
Dim intBuchungsart As Integer
Dim intRestbetrag As Currency


On Error GoTo sprFehler


'Wenn keine FZ-ID übergeben wurde, dann erfragen
If intFZ_ID = 0 Then
   strFZ_ID = Eingabe("Bitte geben Sie die ID für die Freizeit ein, für welche der Betrag gebucht werden soll", "Umsatz auf Freizeit buchen")

   If IsNumeric(strFZ_ID) = False Then
      Call Erfolgsmeldung(2, "Bitte geben Sie eine gültige Freizeit-ID ein (Nummer)", 2, True, False)
      Exit Sub
      End If
      
   Else
   strFZ_ID = CStr(intFZ_ID)
   End If


If SPCount("FZ_ID", "Freizeiten", "FZ_ID=" & strFZ_ID) = 0 Then
   Call Erfolgsmeldung(2, "Die eingegebene Nummer ist keine ID einer existenten Freizeiten (ggf. Schreibfehler?)", 2, True, False)
   Exit Sub
   End If


'Warnen, falls bei der Freizeit noch Buchungskategorien fehlen
If SPLookup("BUK_ID_Einnahmen", "Freizeiten", "FZ_ID=" & strFZ_ID) = 0 Or _
   SPLookup("BUK_ID_Ausgaben", "Freizeiten", "FZ_ID=" & strFZ_ID) = 0 Then
   
   If TempVars("Benutzer_Hinweiston").Value = 1 Then Call Play("a", 600)
   
   Select Case Meldung("Bei der eingegebenen Freizeit wurden die Buchungskategorien für Einnahmen und Ausgaben noch nicht vergeben. " & _
                      "In der EÜR werden daher verbuchte Beträge nicht korrekt berechnet / angezeigt." & vbCrLf & vbCrLf & _
                      "Wollen Sie zur Freizeit springen um die Kategorien zu vergeben?", vbQuestion + vbYesNo, _
                      "Fehlende Buchungskategorie")
                      
          Case vbYes
               Call Aufruf_Freizeitmenü(CInt(strFZ_ID), 1)
               Exit Sub
   
          End Select
   End If


If intUms_Betrag > 0 Then
   intBuchungsart = 1
   Else
   intBuchungsart = 101
   End If


'Den Restbetrag bei Splitbuchungen ermitteln
intRestbetrag = Umsatzbearbeitung_Restbetrag(intUms_ID, CCur(intUms_Betrag))


'Anhand des Restbetrags weitere Rückfragen stellen
Select Case intRestbetrag

       Case Is = 0
            
            Select Case Meldung("Der Umsatz war schon komplett verbucht. Soll wirklich eine zusätzliche Buchung erzeugt werden? ", _
                               vbYesNo + vbQuestion, "Umsatz bereits komplett verbucht")
                               
                   Case vbNo
                        Exit Sub
                        
                   End Select
             
       End Select


'Erst einmal die Buchung anlegen - zuletzt geändert am: 24.01.2020
intBU_ID = SPAktionsabfrage("Prod_Insert_Buchung", 1, Null, CInt(strFZ_ID), Null, Null, _
                            Null, Null, Null, Null, Null, intBuchungsart, intUms_ID, Format(dUms_Buchungsdatum, "YYYYMMDD"), intRestbetrag, _
                            strUms_Verwendungszweck, "", "", TempVars("Benutzer_ID").Value, 1)

'Zur Sicherheit prüfen, ob die Buchung richtig angelegt wurde
If intBU_ID = 0 Then GoTo sprFehler


'Das Freizeitmenü aufrufen
If Aufruf_Freizeitmenü(CInt(strFZ_ID), 1) = False Then GoTo sprFehler

'Jetzt das Buchhaltungsmenü mit der entsprechenden Buchung aufrufen
Call Einzelbuchung_aufrufen(intBU_ID, intAufrufart, intUms_Betrag)

'Den Reiter aktivieren
Forms("Finanzmenü").SetFocus
Forms("Finanzmenü").Reiter_Buchungen.SetFocus


'Dann noch den Umsatz auf erledigt stellen und das Formular aktualisieren - zuletzt geändert am: 31.01.2020
If SPAktionsabfrage("Prod_Update_Umsatz", 1, intUms_ID, , , , , , , , , , , , , , , , , , , , , 1, TempVars("Benutzer_ID").Value, 1) = 0 Then
      GoTo sprFehler
      Else
      Call Erfolgsmeldung(2, Format(Time, "HH:MM") & " Uhr: " & _
                          "Der Umsatzbetrag in Höhe von " & intUms_Betrag & _
                          " € wurde erfolgreich zur Freizeit Nr. " & strFZ_ID & " gebucht. " & _
                          "Der Status des Umsatzes auf bearbeitet gestellt", True, True, True)
      End If

Forms("Finanzmenü").Unterformular_Kontoumsätze.Form.Filter = Forms("Finanzmenü").Unterformular_Kontoumsätze.Form.Filter



On Error GoTo 0
Exit Sub



sprFehler:

If Fehler_Entwickler() = True Then Stop: Resume
   
Call Fehler("Buchhaltung_Modul", "Umsatzbearbeitung_Freizeitkosten", 0, Err.Description)

End Sub



'---------------------------------------------------------------------------------------
' Prozedur       : Umsatzbearbeitung_Restbetrag
' Autor          : Stefan
' Datum          : 15.03.2017
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Function Umsatzbearbeitung_Restbetrag(intUms_ID As Long, intUms_Betrag As Double) As Double
On Error GoTo sprFehler



Dim intRestbetrag As Double



'Den Restbetrag ermitteln
strRückmeldungSQLServer = vbNullString

If SPAktionsabfrage("Prod_Aufruf_Umsatz", 1, intUms_ID, 0, 3) > 0 Then
   If strRückmeldungSQLServer <> vbNullString Then
      intRestbetrag = CCur(strRückmeldungSQLServer)
      Else
      Call Erfolgsmeldung(2, "Fehler bei der Ermittlung des unverbuchten Restbetrags des Umsatzes!", 3, True, False)
      intRestbetrag = CCur(intUms_Betrag)
      End If
   Else
   Call Erfolgsmeldung(2, "Fehler bei der Ermittlung des unverbuchten Restbetrags des Umsatzes!", 3, True, False)
   intRestbetrag = CCur(intUms_Betrag)
   End If


'Ermittelten Wert zurückgeben
Umsatzbearbeitung_Restbetrag = intRestbetrag

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Buchhaltung_Modul", "Umsatzbearbeitung_Restbetrag")

End Function





'---------------------------------------------------------------------------------------
' Prozedur       : Filter_Umsätze_zusammenstellen
' Autor          : Stefan
' Datum          : 26.10.2016
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Sub Filter_Umsätze_zusammenstellen()
On Error GoTo sprFehler


Dim strFilter As String



If Forms("Finanzmenü").Unterformular_Kontoumsätze.Form.Filter_unbearbeitete.Value = True Then
   strFilter = "Ums_bearbeitet<2"
   Else
   strFilter = "Ums_bearbeitet=0"
   End If


If Forms("Finanzmenü").Unterformular_Kontoumsätze.Form.Filter_Absender.Value <> vbNullString And IsNull(Forms("Finanzmenü").Unterformular_Kontoumsätze.Form.Filter_Absender.Value <> vbNullString) = False Then
   strFilter = strFilter & " AND Ums_Auftraggeber LIKE " & SQLSuchstring(Forms("Finanzmenü").Unterformular_Kontoumsätze.Form.Filter_Absender.Value)
   End If


If Forms("Finanzmenü").Unterformular_Kontoumsätze.Form.Filter_Verwendungszweck.Value <> vbNullString And IsNull(Forms("Finanzmenü").Unterformular_Kontoumsätze.Form.Filter_Verwendungszweck.Value <> vbNullString) = False Then
   strFilter = strFilter & " AND Ums_Verwendungszweck LIKE " & SQLSuchstring(Forms("Finanzmenü").Unterformular_Kontoumsätze.Form.Filter_Verwendungszweck.Value)
   End If


If Forms("Finanzmenü").Unterformular_Kontoumsätze.Form.Finanzkontenauswahl.Value <> vbNullString And IsNull(Forms("Finanzmenü").Unterformular_Kontoumsätze.Form.Finanzkontenauswahl.Value <> vbNullString) = False Then
   strFilter = strFilter & " AND Kto_Nr='" & Forms("Finanzmenü").Unterformular_Kontoumsätze.Form.Finanzkontenauswahl.Value & "'"
   End If


'Filter setzen
Forms("Finanzmenü").Unterformular_Kontoumsätze.Form.Filter = strFilter

If Forms("Finanzmenü").Unterformular_Kontoumsätze.Form.FilterOn = False Then Forms("Finanzmenü").Unterformular_Kontoumsätze.Form.FilterOn = True

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Buchhaltung_Modul", "Filter_Umsätze_zusammenstellen")

End Sub



'---------------------------------------------------------------------------------------
' Prozedur       : Filter_Barkasse_Umsätze_zusammenstellen
' Autor          : Stefan
' Datum          : 12.01.2017
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Sub Filter_Barkasse_Umsätze_zusammenstellen()
On Error GoTo sprFehler


Dim bFilter_unbearbeitete As Boolean


bFilter_unbearbeitete = Forms("Barkasse Menü").Unterformular_Umsätze.Form.Filter_unbearbeitete.Value


If bFilter_unbearbeitete = True Then
   Forms("Barkasse Menü").Unterformular_Umsätze.Form.Filter = "Ums_bearbeitet<2"
   Else
   Forms("Barkasse Menü").Unterformular_Umsätze.Form.Filter = "Ums_bearbeitet=0"
   End If


If Forms("Barkasse Menü").Unterformular_Umsätze.Form.Filter_Absender.Value <> vbNullString And IsNull(Forms("Barkasse Menü").Unterformular_Umsätze.Form.Filter_Absender.Value <> vbNullString) = False Then
   Forms("Barkasse Menü").Unterformular_Umsätze.Form.Filter = Forms("Barkasse Menü").Unterformular_Umsätze.Form.Filter & _
                                                                " AND Ums_Auftraggeber LIKE '%" & Forms("Barkasse Menü").Unterformular_Umsätze.Form.Filter_Absender.Value & "%'"
   End If


If Forms("Barkasse Menü").Unterformular_Umsätze.Form.Filter_Verwendungszweck.Value <> vbNullString And IsNull(Forms("Barkasse Menü").Unterformular_Umsätze.Form.Filter_Verwendungszweck.Value <> vbNullString) = False Then
   Forms("Barkasse Menü").Unterformular_Umsätze.Form.Filter = Forms("Barkasse Menü").Unterformular_Umsätze.Form.Filter & _
                                                                " AND Ums_Verwendungszweck LIKE '%" & Forms("Barkasse Menü").Unterformular_Umsätze.Form.Filter_Verwendungszweck.Value & "%'"
   End If

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Buchhaltung_Modul", "Filter_Barkasse_Umsätze_zusammenstellen")

End Sub



'---------------------------------------------------------------------------------------
' Prozedur       : Filter_Finanzkonten_zusammenstellen
' Autor          : Stefan
' Datum          : 26.10.2016
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Sub Filter_Finanzkonten_zusammenstellen(bFilterSetzen As Boolean)
On Error GoTo sprFehler


Dim strFilterTemp As String


If bFilterSetzen = True Then
 
   'Die Kontonummer ist immer gesetzt
   strFilterTemp = "Ums_Kontonummer='" & Forms("Finanzmenü").Unterformular_Finanzkonten.Form.Finanzkonten_Unterformular_Auswahl.Form.Finanzkontenauswahl.Value & "'"
 
   'Sollen alle fertig verbuchten ausgeblendet werden?
   If Forms("Finanzmenü").Unterformular_Finanzkonten.Form.Filter_fertig_verbuchte.Value = True Then
      strFilterTemp = strFilterTemp & " AND Korrekt_verbucht=0"
      End If
   
   'Filter auf den Auftraggeber
   If Forms("Finanzmenü").Unterformular_Finanzkonten.Form.Filter_Absender.Value <> vbNullString And IsNull(Forms("Finanzmenü").Unterformular_Finanzkonten.Form.Filter_Absender.Value <> vbNullString) = False Then
      strFilterTemp = strFilterTemp & " AND Ums_Auftraggeber LIKE " & SQLSuchstring(Forms("Finanzmenü").Unterformular_Finanzkonten.Form.Filter_Absender.Value)
      End If
   
   'Filter auf den Verwendungszweck
   If Forms("Finanzmenü").Unterformular_Finanzkonten.Form.Filter_Verwendungszweck.Value <> vbNullString And IsNull(Forms("Finanzmenü").Unterformular_Finanzkonten.Form.Filter_Verwendungszweck.Value <> vbNullString) = False Then
      strFilterTemp = strFilterTemp & " AND Ums_Verwendungszweck LIKE " & SQLSuchstring(Forms("Finanzmenü").Unterformular_Finanzkonten.Form.Filter_Verwendungszweck.Value)
      End If
   
   'Jetzt filter setzen
   Forms("Finanzmenü").Unterformular_Finanzkonten.Form.Filter = strFilterTemp
   
   
   'Filterbuttons ein- oder ausblenden
   Forms("Finanzmenü").Unterformular_Finanzkonten.Form.Button_Filter_löschen.visible = True
   Forms("Finanzmenü").Unterformular_Finanzkonten.Form.Button_Filter_löschen.SetFocus
   Forms("Finanzmenü").Unterformular_Finanzkonten.Form.Button_Filter.visible = False
   
   
   Else
   
   
   Forms("Finanzmenü").Unterformular_Finanzkonten.Form.Filter = "Ums_Kontonummer='" & Forms("Finanzmenü").Unterformular_Finanzkonten.Form.Finanzkonten_Unterformular_Auswahl.Form.Finanzkontenauswahl.Value & "'"
   
   'Filterbuttons ein- oder ausblenden
   Forms("Finanzmenü").Unterformular_Finanzkonten.Form.Button_Filter.visible = True
   Forms("Finanzmenü").Unterformular_Finanzkonten.Form.Button_Filter.SetFocus
   Forms("Finanzmenü").Unterformular_Finanzkonten.Form.Button_Filter_löschen.visible = False
   
   Forms("Finanzmenü").Unterformular_Finanzkonten.Form.Filter_fertig_verbuchte.Value = False
   
   End If


'Filter aktivieren, falls nicht sowieso aktiviert
If Forms("Finanzmenü").Unterformular_Finanzkonten.Form.FilterOn = False Then Forms("Finanzmenü").Unterformular_Finanzkonten.Form.FilterOn = True

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Buchhaltung_Modul", "Filter_Finanzkonten_zusammenstellen")

End Sub




'---------------------------------------------------------------------------------------
' Prozedur       : Buchungsart_auswählen
' Autor          : Stefan
' Datum          : 27.09.2016
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Sub Buchungsart_auswählen()

Dim varAusgabe As Variant
Dim varEinnahme As Variant




On Error GoTo sprFehler


'Bestimmen, ob es sich um eine Einnahme oder Ausgabe handelt
Select Case Forms("Finanzmenü").Unterformular_Buchungen.Form.BU_Betrag.Value
       
       Case Is > 0
            varEinnahme = 100
            
       Case Is < 0
            varAusgabe = 100
            
       End Select


If Forms("Finanzmenü").Unterformular_Buchungen.Form.Unterformular_Buchungskonten.SourceObject <> "Buchung Einfachtreffer BUA" Then
   
   Select Case Forms("Finanzmenü").Unterformular_Buchungen.Form.Herkunftsart.Value
           
       'Die Buchung hat den Ursprung im Personenmenü
       Case Is = 4
            If SPRecordsource("Prod_Aufruf_Buchungsart", "", Forms("Finanzmenü").Unterformular_Buchungen.Form.BU_ID.Value, 4, varAusgabe, varEinnahme) = "" Then GoTo sprFehler
            
       'Die Buchung hat den Ursprung im Freizeitmenü
       Case Is = 5
            If SPRecordsource("Prod_Aufruf_Buchungsart", "", Forms("Finanzmenü").Unterformular_Buchungen.Form.BU_ID.Value, 5, varAusgabe, varEinnahme) = "" Then GoTo sprFehler
            
       Case Else
            If SPRecordsource("Prod_Aufruf_Buchungsart", "", Forms("Finanzmenü").Unterformular_Buchungen.Form.BU_ID.Value, 2, varAusgabe, varEinnahme) = "" Then GoTo sprFehler
            
       End Select
   
   Forms("Finanzmenü").Unterformular_Buchungen.Form.Unterformular_Buchungskonten.SourceObject = "Buchung Einfachtreffer BUA"
   Forms("Finanzmenü").Unterformular_Buchungen.Form.Unterformular_Buchungskonten.Form.Filter_BUA_ID.SetFocus
   End If




On Error GoTo 0
Exit Sub



sprFehler:

If Fehler_Entwickler() = True Then Stop: Resume
   
Call Fehler("Buchhaltung_Modul", "Buchungsart_auswählen", 0, Err.Description)

End Sub



'---------------------------------------------------------------------------------------
' Prozedur       : Buchungskonto_auswählen
' Autor          : Stefan
' Datum          : 26.10.2016
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Sub Buchungskonto_auswählen()


On Error GoTo sprFehler


If Forms("Finanzmenü").Unterformular_Buchungen.Form.Unterformular_Buchungskonten.SourceObject <> "Buchung Einfachtreffer BK" Then
   If SPRecordsource("Prod_Aufruf_Buchung_Buchungskonto", "", Forms("Finanzmenü").Unterformular_Buchungen.Form.BU_ID.Value) = "" Then GoTo sprFehler
   Forms("Finanzmenü").Unterformular_Buchungen.Form.Unterformular_Buchungskonten.SourceObject = "Buchung Einfachtreffer BK"
   End If


On Error GoTo 0
Exit Sub



sprFehler:

If Fehler_Entwickler() = True Then Stop: Resume
   
Call Fehler("Buchhaltung_Modul", "Buchungskonto_auswählen", 0, Err.Description)

End Sub




'---------------------------------------------------------------------------------------
' Prozedur       : Buchung_Einfachtreffer_Feldautomatik
' Autor          : Stefan
' Datum          : 26.10.2016
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Sub Buchung_Einfachtreffer_Feldautomatik(intReihenfolge As Integer)

On Error GoTo sprFehler


If intReihenfolge <> 1 Then
   If Forms("Finanzmenü").Unterformular_Buchungen.Form.BU_Datum.Value = vbNullString Or _
      IsNull(Forms("Finanzmenü").Unterformular_Buchungen.Form.BU_Datum.Value) = True Then
      Forms("Finanzmenü").Unterformular_Buchungen.Form.BU_Datum.SetFocus
      Exit Sub
      End If
   End If

If intReihenfolge <> 2 Then
   If Leer(Forms("Finanzmenü").Unterformular_Buchungen.Form.BU_Betrag.Value) = True Or _
      Forms("Finanzmenü").Unterformular_Buchungen.Form.BU_Betrag.Value = 0 Then
      Forms("Finanzmenü").Unterformular_Buchungen.Form.BU_Betrag.SetFocus
      Exit Sub
      End If
   End If

If intReihenfolge <> 3 And Forms("Finanzmenü").Unterformular_Buchungen.Form.FZ_ID.Value = 0 And _
   Forms("Finanzmenü").Unterformular_Buchungen.Form.Herkunftsart.Value <> 5 Then
   If Leer(Forms("Finanzmenü").Unterformular_Buchungen.Form.BK_ID.Value) = True Then
      Call Buchungskonto_auswählen
      Exit Sub
      End If
   End If

If intReihenfolge <> 4 Then
   If Leer(Forms("Finanzmenü").Unterformular_Buchungen.Form.BUA_ID.Value) = True Then
      Call Buchungsart_auswählen
      Exit Sub
      End If
   End If


'Den Buchungstext ergänzen
If intReihenfolge <> 5 Then
   
   'Wenn die Herkunftsart aus der Buchungsliste des Finanzmenüs ist, dann sollte der Betreff noch geändert werden
   If Forms("Finanzmenü").Unterformular_Buchungen.Form.Herkunftsart.Value = 160 Or _
      Forms("Finanzmenü").Unterformular_Buchungen.Form.Herkunftsart.Value = 1601 Then
      Forms("Finanzmenü").Unterformular_Buchungen.Form.BU_Text.SetFocus
      Exit Sub
      End If
   
   'Sonst das Feld nur anspringen, wenn es leer ist
   If Forms("Finanzmenü").Unterformular_Buchungen.Form.BU_Text.Value = vbNullString Or _
      IsNull(Forms("Finanzmenü").Unterformular_Buchungen.Form.BU_Text.Value) = True Then
      Forms("Finanzmenü").Unterformular_Buchungen.Form.BU_Text.SetFocus
      Forms("Finanzmenü").Unterformular_Buchungen.Form.BU_Text.SelStart = Len(Forms("Finanzmenü").Unterformular_Buchungen.Form.BU_Text.Value)
      Exit Sub
      End If
   End If


'Offensichtlich ist alles ausgefüllt - dann Fokus auf den Button "Übernehmen"
Forms("Finanzmenü").Unterformular_Buchungen.Form.Button_Übernehmen.SetFocus


On Error GoTo 0
Exit Sub



sprFehler:

If Fehler_Entwickler() = True Then Stop: Resume
   
Call Fehler("Buchhaltung_Modul", "Buchung_Einfachtreffer_Feldautomatik", 0, Err.Description)
End Sub



'------------------------------------------------------------------------------------------
' Prozedur        : Buchung_Einfachtreffer_Feldautomatik_PersFZ
' Autor           : Stefan
' Datum           : 29.10.2016
' Letzte Änderung :
' Beschreibung    :
'------------------------------------------------------------------------------------------
'
Sub Buchung_Einfachtreffer_Feldautomatik_PersFZ(intReihenfolge As Integer)

On Error GoTo sprFehler


'Fehler beim Schließen des Formulars abfangen
If Forms("Anmeldung Menü").Unterformular_Buchhaltung.SourceObject <> "PersFZ Buchung" Then Exit Sub


If intReihenfolge <> 1 Then
   If Forms("Anmeldung Menü").Unterformular_Buchhaltung.Form.BU_Datum.Value = vbNullString Or _
      IsNull(Forms("Anmeldung Menü").Unterformular_Buchhaltung.Form.BU_Datum.Value) = True Then
      Forms("Anmeldung Menü").Unterformular_Buchhaltung.Form.BU_Datum.SetFocus
      Exit Sub
      End If
   End If

If intReihenfolge <> 2 Then
   If Forms("Anmeldung Menü").Unterformular_Buchhaltung.Form.BU_Betrag.Value = vbNullString Or _
      IsNull(Forms("Anmeldung Menü").Unterformular_Buchhaltung.Form.BU_Betrag.Value) = True Then
      Forms("Anmeldung Menü").Unterformular_Buchhaltung.Form.BU_Betrag.SetFocus
      Exit Sub
      End If
   End If

If intReihenfolge <> 3 Then
   If Forms("Anmeldung Menü").Unterformular_Buchhaltung.Form.BUA_ID.Value = 0 Then
      Forms("Anmeldung Menü").Unterformular_Buchhaltung.Form.Unterformular_Buchungsart.SetFocus
      Forms("Anmeldung Menü").Unterformular_Buchhaltung.Form.Unterformular_Buchungsart.Form.Button_Übernehmen.SetFocus
      Exit Sub
      End If
   End If


'Offensichtlich ist alles ausgefüllt - dann Fokus auf den Button "Übernehmen"
Forms("Anmeldung Menü").Unterformular_Buchhaltung.Form.Button_Übernehmen.SetFocus


On Error GoTo 0
Exit Sub



sprFehler:

If Fehler_Entwickler() = True Then Stop: Resume
   
Call Fehler("Buchhaltung_Modul", "Buchung_Einfachtreffer_Feldautomatik_PersFZ", 0, Err.Description)

End Sub



'---------------------------------------------------------------------------------------
' Prozedur       : Umsatzbearbeitung
' Autor          : Stefan
' Datum          : 12.11.2016
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Sub Umsatzbearbeitung(intUms_ID As Long)


On Error GoTo sprFehler



'Datengrundlage erstellen
If SPRecordsource("Prod_Aufruf_Umsatz", "_EA", intUms_ID, 0, 2) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_Buchungen", "_UM", 3, , , intUms_ID) = "" Then GoTo sprFehler

'Den Treffer anzeigen
Forms("Finanzmenü").Unterformular_Umsatzabarbeitung.SourceObject = "Umsatz"
Forms("Finanzmenü").Unterformular_Umsatzabarbeitung.Form.Filter = "Ums_ID>0"
Forms("Finanzmenü").Unterformular_Umsatzabarbeitung.Form.FilterOn = True

Forms("Finanzmenü").Unterformular_Treffer.SourceObject = "Buchungen Mehrfachtreffer Umsatz"
Forms("Finanzmenü").Unterformular_Treffer.Form.Filter = "BU_ID>0"
Forms("Finanzmenü").Unterformular_Treffer.Form.FilterOn = True

Forms("Finanzmenü").Reiter_Umsatzabarbeitung.visible = True
Forms("Finanzmenü").Reiter_Umsatzabarbeitung.SetFocus



On Error GoTo 0
Exit Sub



sprFehler:

If Fehler_Entwickler() = True Then Stop: Resume
   
Call Fehler("Buchhaltung_Modul", "Umsatzbearbeitung", 0, Err.Description)

End Sub




'---------------------------------------------------------------------------------------
' Prozedur       : Umsatzbearbeitung_Barkasse
' Autor          : Stefan
' Datum          : 24.01.2017
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Sub Umsatzbearbeitung_Barkasse(intUms_ID As Long)


On Error GoTo sprFehler


'Datengrundlage erstellen
If SPRecordsource("Prod_Aufruf_Umsatz", "_EA_Bark", intUms_ID, 0, 2) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_Buchungen", "_UM_Bark", 3, , , intUms_ID) = "" Then GoTo sprFehler

'Den Treffer anzeigen
Forms("Barkasse Menü").Unterformular_Umsatzabarbeitung.SourceObject = "Barkasse Umsatz"
Forms("Barkasse Menü").Unterformular_Umsatzabarbeitung.Form.Filter = "Ums_ID>0"
Forms("Barkasse Menü").Unterformular_Umsatzabarbeitung.Form.FilterOn = True

Forms("Barkasse Menü").Unterformular_Treffer.SourceObject = "Buchungen Mehrfachtreffer Umsatz Barkasse"
Forms("Barkasse Menü").Unterformular_Treffer.Form.Filter = "BU_ID>0"
Forms("Barkasse Menü").Unterformular_Treffer.Form.FilterOn = True

Forms("Barkasse Menü").Reiter_Umsatzabarbeitung.visible = True
Forms("Barkasse Menü").Reiter_Umsatzabarbeitung.SetFocus





On Error GoTo 0
Exit Sub



sprFehler:

If Fehler_Entwickler() = True Then Stop: Resume
   
Call Fehler("Buchhaltung_Modul", "Umsatzbearbeitung_Barkasse", 0, Err.Description)

End Sub



'---------------------------------------------------------------------------------------
' Prozedur       : Aufruf_Barkasse_Menü
' Autor          : Stefan
' Datum          : 11.01.2017
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Sub Aufruf_Barkasse_Menü(intKto_ID As Long)


On Error GoTo sprFehler


'Falls das Barkassen-Menü noch geöffnet war, jetzt schließen
If isloaded("Barkasse Menü") = True Then
   
   'Vorab noch prüfen, ob im bereits geöffneten Menü Daten geändert wurden, die noch nicht gespeichert sind
   If Abbruchwarnung(Forms("Barkasse Menü").Datenänderung.Value, 2, "Barkasse Menü") = False Then GoTo sprAusstieg

   DoCmd.Close acForm, "Barkasse Menü", acSaveYes
   End If



'Zuerst einmal die Umsätze der Barkasse laden
If SPRecordsource("Prod_Aufruf_Umsätze", "_Bark", 0, 0, 7, Null, Null, Null, Null, intKto_ID) = "" Then GoTo sprFehler

'Die Liste mit den Freizeiten vorab erstellen - zuletzt geändert am: 08.10.2019
If SPRecordsource("Prod_Suche_Freizeiten", "_Bark", Null, Null, Null, Null, Null, SQLDatum(CDate("01.01." & Format(Date, "yyyy"))), _
                  SQLDatum(CDate("31.12." & Format(Date, "yyyy") + 1)), Null, TempVars("Benutzer_ID").Value, 1) = vbNullString Then GoTo sprFehler


'Das Barkassen-Menü versteckt öffnen
DoCmd.OpenForm "Barkasse Menü", acNormal, , , acFormEdit, acHidden


'Die Felder des Formulars mit Daten befüllen lassen
If Formular_füllen(Forms("Barkasse Menü"), "Prod_Aufruf_Konto", intKto_ID) = False Then Exit Sub

'Die Filterung und Sortierung anpassen
Forms("Barkasse Menü").Unterformular_Umsätze.Form.Filter = "Ums_bearbeitet=0"
Forms("Barkasse Menü").Unterformular_Umsätze.Form.FilterOn = True
Forms("Barkasse Menü").Unterformular_Umsätze.Form.OrderBy = "Ums_ID DESC, Ums_Buchungsdatum, Ums_Betrag"
Forms("Barkasse Menü").Unterformular_Umsätze.Form.OrderByOn = True

'Den Focus auf den Reiter mit den Umsätzen legen
Forms("Barkasse Menü").Reiter_Umsätze.SetFocus
Forms("Barkasse Menü").Unterformular_Umsätze.Form.Button_Neu.SetFocus


'Den Button zum löschen der Freizeitverknüpfung anzeigen oder ausblenden
If Forms("Barkasse Menü").FZ_ID.Value > 0 Then
   Forms("Barkasse Menü").Button_Freizeit_löschen.visible = True
   Forms("Barkasse Menü").Freizeitverknüpfung.Value = Forms("Barkasse Menü").FZ_ID.Value & " " & _
                                                      SPLookup("FZ_Titel", "Freizeiten", "FZ_ID=" & Forms("Barkasse Menü").FZ_ID.Value)
   Else
   Forms("Barkasse Menü").Button_Freizeit_löschen.visible = False
   End If


'Jetzt das Formular anzeigen
Forms("Barkasse Menü").visible = True



sprAusstieg:


On Error GoTo 0
Exit Sub



sprFehler:

If Fehler_Entwickler() = True Then Stop: Resume
   
Call Fehler("Buchhaltung_Modul", "Aufruf_Barkasse_Menü", 0, Err.Description)

End Sub




'-------------------------------------------------------------------------------------------------------------------------
' Prozedur        : Prüfung_gesperrtes_Buchungsjahr
' Autor           : Stefan
' Datum           : 13.11.2018
' Letzte Änderung : 18.11.2021
' Beschreibung    : Letzte Änderung: Ergänzung einer Prüfroutine für die Tabelle mit den gesperrten Buchungsjahren
'-------------------------------------------------------------------------------------------------------------------------
'
Function Prüfung_gesperrtes_Buchungsjahr(intAufrufart As Integer, varUms_Buchungsdatum As Variant) As Integer

On Error GoTo sprFehler


'Prüfen, ob es sich um ein plausibles Datum handelt
If IsDate(varUms_Buchungsdatum) = False Then
   Call Erfolgsmeldung(2, "Das Buchungsdatum ist nicht plausibel!", 2, True, False)
   Prüfung_gesperrtes_Buchungsjahr = -1
   Exit Function
   End If


'Vor der weiteren Prüfung noch einmal sicherstellen, dass die Tabelle mit den gesperrten Buchungsjahren auf jeden Fall vorhanden ist
If Abfrage_vorhanden("ptProd_Aufruf_Buchungsjahr") = False Then
   If SPRecordsource("Prod_Aufruf_Buchungsjahr", "", 1) = "" Then
      Call Erfolgsmeldung(2, "Bei der Prüfung, ob das Buchungsdatum in ein gesperrtes Buchungsjahr fällt ist ein Fehler aufgetreten! " & _
                             "Bitte starten Sie die Datenbank neu. Wenn der Fehler weiterhin auftritt wird um eine Fehlermeldung an den Datenbankentwickler gebeten.", _
                             2, True)
      Prüfung_gesperrtes_Buchungsjahr = -2
      Exit Function
      End If
   End If



'Prüfen, ob das Datum des neuen Umsatzes in einem bereits gesperrten Umsatzjahr liegt
If DCount("BUJ_ID", "ptProd_Aufruf_Buchungsjahr", "BUJ_Buchungsjahr=" & Format(varUms_Buchungsdatum, "yyyy")) > 0 Then
   Call Erfolgsmeldung(2, "Das Buchungsdatum liegt in einem Jahr, dass für die Buchhaltung bereits gesperrt ist!", 2, True, False)
   Prüfung_gesperrtes_Buchungsjahr = -2
   Exit Function
   End If
   

'Das Datum des neuen Umsatzes liegt in keinem gesperrten Umsatzjahr
Prüfung_gesperrtes_Buchungsjahr = 1


On Error GoTo 0
Exit Function

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Buchhaltung_Modul", "Prüfung_gesperrtes_Buchungsjahr", 0, Err.Description)


End Function




'---------------------------------------------------------------------------------------
' Prozedur       : SQ_Ausgabe
' Autor          : Stefan
' Datum          : 18.02.2019
' Beschreibung   : Gibt alle Spendenquittungen eines übergebenen Buchungsjahres aus
'---------------------------------------------------------------------------------------
'
Sub SQ_Ausgabe(intAusgabeart As Integer, intErfolgsmeldung As Integer, strBuchungsjahr As String)

On Error GoTo sprFehler

Dim intTreffer As Integer
Dim rst As DAO.Recordset




'Zuerst einmal die Grunddaten für die Ausgabeliste der Personen laden
Set rst = SPRecordset("Prod_Bericht_Buchhaltung_Listen", 1, 0, 401, "", "", _
                      TempVars("Benutzer_ID").Value, strBuchungsjahr & "0101", strBuchungsjahr & "1231")


With rst
     
     If .EOF Then GoTo sprOrganisation
     .MoveFirst
     
     'Sonderbehandlung für die Voransicht
     If intAusgabeart = 0 Then
        
        If Berichterstellung(402, 0, 0, .Fields("Pers_ID").Value, "Spendenquittung " & .Fields("Pers_Vorname").Value & " " & _
                             .Fields("Pers_Nachname").Value & " - Jahr " & strBuchungsjahr, "Spendenquittung", "", TempVars("Benutzer_ID").Value, _
                             strBuchungsjahr & "0101", strBuchungsjahr & "1231") = False Then Exit Sub
        Set rst = Nothing
        Exit Sub
        End If
     
     Do Until .EOF
        If Berichterstellung(402, intAusgabeart, intErfolgsmeldung, .Fields("Pers_ID").Value, "Spendenquittung " & .Fields("Pers_Vorname").Value & " " & _
                             .Fields("Pers_Nachname").Value & " - Jahr " & strBuchungsjahr, "Spendenquittung", "", TempVars("Benutzer_ID").Value, _
                             strBuchungsjahr & "0101", strBuchungsjahr & "1231") = False Then Exit Sub
        .MoveNext
        Loop
     
     .Close
     
     End With


intTreffer = 1


sprOrganisation:

Set rst = Nothing




'Zuerst einmal die Grunddaten für die Ausgabeliste der Organisationen laden
Set rst = SPRecordset("Prod_Bericht_Buchhaltung_Listen", 1, 0, 420, "", "", _
                      TempVars("Benutzer_ID").Value, strBuchungsjahr & "0101", strBuchungsjahr & "1231")


With rst
     
     If .EOF Then GoTo sprGemeinden
     .MoveFirst
          
     Do Until .EOF
        If Berichterstellung(421, intAusgabeart, intErfolgsmeldung, .Fields("Org_ID").Value, "Spendenquittung " & .Fields("Org_Name").Value & _
                             " - Jahr " & strBuchungsjahr, "Spendenquittung", "", TempVars("Benutzer_ID").Value, _
                             strBuchungsjahr & "0101", strBuchungsjahr & "1231") = False Then Exit Sub
        .MoveNext
        Loop
     
     .Close
     
     End With


intTreffer = 1



sprGemeinden:

Set rst = Nothing



'Zuerst einmal die Grunddaten für die Ausgabeliste der Organisationen laden
Set rst = SPRecordset("Prod_Bericht_Buchhaltung_Listen", 1, 0, 422, "", "", _
                      TempVars("Benutzer_ID").Value, strBuchungsjahr & "0101", strBuchungsjahr & "1231")


With rst
     
     If .EOF Then GoTo sprEnde
     .MoveFirst
          
     Do Until .EOF
        If Berichterstellung(423, intAusgabeart, intErfolgsmeldung, .Fields("Gmd_ID").Value, "Spendenquittung " & .Fields("Gmd_Name").Value & " " & _
                             .Fields("Gmd_Ort").Value & " - Jahr " & strBuchungsjahr, "Spendenquittung", "", TempVars("Benutzer_ID").Value, _
                             strBuchungsjahr & "0101", strBuchungsjahr & "1231") = False Then Exit Sub
        .MoveNext
        Loop
     
     .Close
     
     End With



intTreffer = 1


sprEnde:

Set rst = Nothing


If intTreffer = 0 Then GoTo sprKeinTreffer


On Error GoTo sprFehler   'zurück zur Fehlerbehandlung (statt GoTo 0)
Exit Sub


sprKeinTreffer:
Set rst = Nothing
Call Erfolgsmeldung(2, "Es wurde kein relevanter Treffer für den angegebenen Zeitraum gefunden!", 2, True, False)


On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Buchhaltung_Modul", "SQ_Ausgabe", 0, Err.Description)


End Sub










'---------------------------------------------------------------------------------------
' Prozedur        : Freizeit_Buchungen_schließen
' Autor           : Stefan
' Datum           : 27.05.2019
' Letzte Änderung : 11.10.2021
' Beschreibung    : Schließt alle offenen Teilnehmerbeträge einer Freizeit. Die Buchungen können automatisch auf einen Umsatz verbucht werden.
'---------------------------------------------------------------------------------------
'
Public Function Freizeit_Buchungen_schließen(intFZ_ID As Long, intUms_ID As Variant, bHinweistext As Boolean) As Boolean

On Error GoTo sprFehler

Dim intBU_ID As Long
Dim intAnzahl As Integer
Dim strBuchungstext As String

Dim rst As DAO.Recordset




Set rst = SPRecordset("Prod_Suche_offene_Zahlung", 1, Null, Null, Null, Null, Null, Null, Null, Null, intFZ_ID)
            
            
With rst
     
     'Prüfung, ob überhaupt eine Zahlung offen ist
     If .EOF Then
        Call Erfolgsmeldung(2, "Es gibt keine offenen Teilnehmer- oder Mitarbeiterbeträge für die Freizeit mit ID " & intFZ_ID, 1, True, False)
        .Close
        GoTo sprEnde
        End If
     
     .MoveFirst
          
          
     'Durchlaufschleife für alle offenen Zahlungen
     Do Until .EOF
        
        intBU_ID = 0
        
        
        'Den Buchungstext entsprechend des Status der Person für Teilnehmer und Mitarbeiter festlegen
        Select Case .Fields("PersFZ_Status_Person").Value
        
               Case 100 To 299
                    strBuchungstext = "Teilnehmergebühren Geldeingang"
                             
               Case 300 To 399
                    strBuchungstext = "Mitarbeitergebühren Geldeingang"
               
               Case Else
                    strBuchungstext = "Gebühren Geldeingang"
               
               End Select
                       
        
        'Zuerst die Buchung erstellen und ID übernehmen - zuletzt geändert am: 24.01.2020
        intBU_ID = SPAktionsabfrage("Prod_Insert_Buchung", 1, Null, intFZ_ID, .Fields("PersFZ_ID").Value, .Fields("Pers_ID").Value, _
                            Null, Null, Null, Null, Null, 11, intUms_ID, Format(Date, "YYYYMMDD"), .Fields("Offene_Restzahlung").Value, _
                            strBuchungstext, "", "Automatisch eingetragen", TempVars("Benutzer_ID").Value, 1)
        
        If intBU_ID = 0 Then
           If bHinweistext = True Then Call Erfolgsmeldung(2, "Fehler beim Erzeugen der Buchung!", 2, True, False)
           GoTo sprEnde
           End If
        
        
        '(((Logfile-Eintrag Freizeitanmeldung)))
        If SPAktionsabfrage("Prod_Insert_LogPersFZ", 1, .Fields("PersFZ_ID").Value, "Restzahlung eingetragen", 0, _
                            "Automatischer Abschluss aller TN-Beträge einer Freizeit. Es wurde eingetragen: " & _
                            .Fields("Offene_Restzahlung").Value & " Euro", TempVars("Benutzer_ID").Value, 1) = 0 Then
           Call Erfolgsmeldung(1, "Fehler beim Erstellen des Logfile-Eintrags!", 1, True, False)
           End If
        
        
        intAnzahl = intAnzahl + 1
        
        .MoveNext
        Loop
            
     End With
            
            
            
If intAnzahl > 0 Then
   Call Erfolgsmeldung(2, "Es wurden insgesamt " & intAnzahl & " offene TN-Beträge oder Mitarbeiterbeträge automatisch geschlossen", 1, True, False)
   End If


sprEnde:

Set rst = Nothing

Freizeit_Buchungen_schließen = True

Exit Function





On Error GoTo 0
Exit Function

sprFehler:


Freizeit_Buchungen_schließen = False


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Buchhaltung_Modul", "Freizeit_Buchungen_schließen", 0, Err.Description)


Set rst = Nothing


End Function